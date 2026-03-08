local QBCore = exports['qb-core']:GetCoreObject()

-- ============================================
-- Auto-generación de contratos
-- ============================================
local function GenerateContract()
    local template = Config.ContractTemplates[math.random(1, #Config.ContractTemplates)]
    local clientName = Config.ClientNames[math.random(1, #Config.ClientNames)]

    local quantity = math.random(template.quantityRange.min, template.quantityRange.max)
    local baseReward = math.random(template.rewardRange.min, template.rewardRange.max)
    local deadline = math.random(template.deadlineRange.min, template.deadlineRange.max)

    local cargoMultiplier = Config.CargoTypes[template.cargoType] and Config.CargoTypes[template.cargoType].rewardMultiplier or 1.0
    local reward = math.floor(baseReward * cargoMultiplier)

    local pickup = template.pickupLocations[math.random(1, #template.pickupLocations)]
    local delivery = template.deliveryLocations[math.random(1, #template.deliveryLocations)]

    local pickupStr = json.encode({ x = pickup.x, y = pickup.y, z = pickup.z })
    local deliveryStr = json.encode({ x = delivery.x, y = delivery.y, z = delivery.z })

    local contractCount = MySQL.scalar.await("SELECT COUNT(*) FROM dr_logistics_contracts WHERE status = 'pending'")
    if contractCount and contractCount >= Config.ContractConfig.maxActiveContracts then
        return
    end

    MySQL.insert('INSERT INTO dr_logistics_contracts (client_name, pickup_coords, delivery_coords, cargo_type, cargo_quantity, reward, deadline_minutes, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)', {
        clientName .. ' - ' .. template.label,
        pickupStr,
        deliveryStr,
        template.cargoType,
        quantity,
        reward,
        deadline,
        'pending',
    })
end

CreateThread(function()
    Wait(5000)
    -- Generate initial contracts
    for i = 1, 5 do
        GenerateContract()
        Wait(100)
    end

    -- Periodic generation
    while true do
        Wait(Config.ContractConfig.generationInterval * 60 * 1000)
        local count = math.random(1, 3)
        for i = 1, count do
            GenerateContract()
            Wait(100)
        end
    end
end)

-- ============================================
-- Limpiar contratos expirados
-- ============================================
CreateThread(function()
    while true do
        Wait(60000) -- cada minuto
        MySQL.update([[
            UPDATE dr_logistics_contracts
            SET status = 'failed'
            WHERE status = 'active'
            AND started_at IS NOT NULL
            AND TIMESTAMPDIFF(MINUTE, started_at, NOW()) > deadline_minutes
        ]])

        -- Eliminar contratos pendientes viejos (más de 2 horas)
        MySQL.update([[
            DELETE FROM dr_logistics_contracts
            WHERE status = 'pending'
            AND company_id IS NULL
            AND id NOT IN (SELECT * FROM (SELECT id FROM dr_logistics_contracts WHERE status = 'pending' ORDER BY id DESC LIMIT 30) AS t)
        ]])
    end
end)

-- ============================================
-- Obtener contratos disponibles
-- ============================================
lib.callback.register('dr-logistics:server:getAvailableContracts', function(source)
    local contracts = MySQL.query.await("SELECT * FROM dr_logistics_contracts WHERE status = 'pending' ORDER BY reward DESC")
    return contracts or {}
end)

-- ============================================
-- Obtener mis contratos activos
-- ============================================
lib.callback.register('dr-logistics:server:getMyActiveContracts', function(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return {} end

    local citizenid = Player.PlayerData.citizenid
    local contracts = MySQL.query.await(
        "SELECT * FROM dr_logistics_contracts WHERE accepted_by_citizenid = ? AND status = 'active'",
        { citizenid }
    )
    return contracts or {}
end)

-- ============================================
-- Aceptar contrato
-- ============================================
lib.callback.register('dr-logistics:server:acceptContract', function(source, contractId)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false, 'Jugador no encontrado' end

    local citizenid = Player.PlayerData.citizenid
    local company = exports['dr-logistics']:GetCompanyByOwner(citizenid)
    if not company then return false, 'Necesitas una empresa para aceptar contratos' end

    -- Check active contract limit
    local activeCount = MySQL.scalar.await(
        "SELECT COUNT(*) FROM dr_logistics_contracts WHERE accepted_by_citizenid = ? AND status = 'active'",
        { citizenid }
    )
    if activeCount and activeCount >= Config.ContractConfig.maxPlayerContracts then
        return false, 'Ya tienes el máximo de contratos activos (' .. Config.ContractConfig.maxPlayerContracts .. ')'
    end

    -- Check contract availability
    local contract = MySQL.query.await('SELECT * FROM dr_logistics_contracts WHERE id = ? AND status = ?', { contractId, 'pending' })
    if not contract or not contract[1] then
        return false, 'El contrato ya no está disponible'
    end

    contract = contract[1]

    -- Check if vehicle has enough capacity
    local availableVehicle = MySQL.query.await(
        'SELECT * FROM dr_logistics_vehicles WHERE company_id = ? AND is_available = 1 AND `condition` >= ? AND fuel >= ? AND cargo_capacity >= ? LIMIT 1',
        { company.id, Config.Maintenance.minConditionForDelivery, Config.Maintenance.minFuelForDelivery, contract.cargo_quantity }
    )
    if not availableVehicle or not availableVehicle[1] then
        return false, 'No tienes un vehículo disponible con suficiente capacidad, condición o combustible'
    end

    -- Apply territory bonus
    local reward = contract.reward
    local levelBonuses = Config.CompanyConfig.levelBonuses[company.level or 1]
    if levelBonuses then
        reward = math.floor(reward * levelBonuses.rewardMultiplier)
    end

    -- Check territory bonus
    local territories = MySQL.query.await('SELECT * FROM dr_logistics_territories WHERE owner_company_id = ?', { company.id })
    if territories then
        local deliveryCoords = json.decode(contract.delivery_coords)
        if deliveryCoords then
            for _, territory in ipairs(territories) do
                local tCoords = json.decode(territory.coords)
                if tCoords then
                    local dist = math.sqrt((deliveryCoords.x - tCoords.x)^2 + (deliveryCoords.y - tCoords.y)^2)
                    if dist <= territory.radius then
                        reward = math.floor(reward * (1 + Config.TerritoryConfig.ownerRewardBonus))
                        break
                    end
                end
            end
        end
    end

    MySQL.update('UPDATE dr_logistics_contracts SET company_id = ?, accepted_by_citizenid = ?, status = ?, reward = ?, started_at = NOW() WHERE id = ?', {
        company.id, citizenid, 'active', reward, contractId
    })

    -- Mark vehicle as in use
    MySQL.update('UPDATE dr_logistics_vehicles SET is_available = 0 WHERE id = ?', { availableVehicle[1].id })

    return true, 'Contrato aceptado', {
        contract = contract,
        vehicle = availableVehicle[1],
        reward = reward,
    }
end)

-- ============================================
-- Completar contrato
-- ============================================
lib.callback.register('dr-logistics:server:completeContract', function(source, contractId, vehicleId)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false, 'Jugador no encontrado' end

    local citizenid = Player.PlayerData.citizenid
    local company = exports['dr-logistics']:GetCompanyByOwner(citizenid)
    if not company then return false, 'No tienes una empresa' end

    local contract = MySQL.query.await(
        "SELECT * FROM dr_logistics_contracts WHERE id = ? AND accepted_by_citizenid = ? AND status = 'active'",
        { contractId, citizenid }
    )
    if not contract or not contract[1] then
        return false, 'Contrato no encontrado o no activo'
    end

    contract = contract[1]

    -- Check if within deadline
    local overtime = MySQL.scalar.await(
        "SELECT TIMESTAMPDIFF(MINUTE, started_at, NOW()) > deadline_minutes FROM dr_logistics_contracts WHERE id = ?",
        { contractId }
    )
    if overtime and overtime == 1 then
        -- Mark as failed
        MySQL.update("UPDATE dr_logistics_contracts SET status = 'failed', completed_at = NOW() WHERE id = ?", { contractId })
        MySQL.update('UPDATE dr_logistics_companies SET reputation = GREATEST(0, reputation - ?) WHERE id = ?', {
            Config.ContractConfig.failedReputationPenalty, company.id
        })

        if vehicleId then
            MySQL.update('UPDATE dr_logistics_vehicles SET is_available = 1 WHERE id = ?', { vehicleId })
        end

        return false, 'El contrato expiró. Reputación perdida.'
    end

    -- Complete the contract
    MySQL.update("UPDATE dr_logistics_contracts SET status = 'completed', completed_at = NOW() WHERE id = ?", { contractId })

    -- Add reward to vault
    MySQL.update('UPDATE dr_logistics_companies SET money_vault = money_vault + ?, reputation = reputation + ? WHERE id = ?', {
        contract.reward, Config.ContractConfig.completedReputationGain, company.id
    })

    -- Free up vehicle
    if vehicleId then
        MySQL.update('UPDATE dr_logistics_vehicles SET is_available = 1 WHERE id = ?', { vehicleId })
    end

    exports['dr-logistics']:AddTransaction(company.id, 'contrato_completado', contract.reward,
        'Contrato completado: ' .. contract.client_name)

    return true, 'Contrato completado. Recompensa: $' .. contract.reward
end)

-- ============================================
-- Fallar contrato
-- ============================================
lib.callback.register('dr-logistics:server:failContract', function(source, contractId, vehicleId)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false, 'Jugador no encontrado' end

    local citizenid = Player.PlayerData.citizenid
    local company = exports['dr-logistics']:GetCompanyByOwner(citizenid)
    if not company then return false end

    MySQL.update("UPDATE dr_logistics_contracts SET status = 'failed', completed_at = NOW() WHERE id = ? AND accepted_by_citizenid = ?", {
        contractId, citizenid
    })

    MySQL.update('UPDATE dr_logistics_companies SET reputation = GREATEST(0, reputation - ?) WHERE id = ?', {
        Config.ContractConfig.failedReputationPenalty, company.id
    })

    if vehicleId then
        MySQL.update('UPDATE dr_logistics_vehicles SET is_available = 1 WHERE id = ?', { vehicleId })
    end

    exports['dr-logistics']:AddTransaction(company.id, 'contrato_fallido', 0,
        'Contrato fallido - Penalización de reputación')

    return true, 'Contrato cancelado. Reputación perdida.'
end)

local QBCore = exports['qb-core']:GetCoreObject()

-- ============================================
-- Comprar Vehículo
-- ============================================
lib.callback.register('dr-logistics:server:purchaseVehicle', function(source, vehicleModel)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false, 'Jugador no encontrado' end

    local citizenid = Player.PlayerData.citizenid
    local company = exports['dr-logistics']:GetCompanyByOwner(citizenid)
    if not company then return false, 'No tienes una empresa' end

    local vehicleConfig = Config.Vehicles[vehicleModel]
    if not vehicleConfig then return false, 'Vehículo no válido' end

    -- Check fleet size
    local currentFleet = MySQL.scalar.await('SELECT COUNT(*) FROM dr_logistics_vehicles WHERE company_id = ?', { company.id })
    local maxFleet = exports['dr-logistics']:GetMaxFleetSize(company.level or 1)
    if currentFleet >= maxFleet then
        return false, 'Flota llena (' .. currentFleet .. '/' .. maxFleet .. '). Mejora tu empresa.'
    end

    -- Check vault balance
    local vaultBalance = MySQL.scalar.await('SELECT money_vault FROM dr_logistics_companies WHERE id = ?', { company.id })
    if not vaultBalance or vaultBalance < vehicleConfig.price then
        return false, 'Fondos insuficientes en la bóveda ($' .. vehicleConfig.price .. ' requeridos)'
    end

    local plate = exports['dr-logistics']:GeneratePlate()

    MySQL.update('UPDATE dr_logistics_companies SET money_vault = money_vault - ?, fleet_size = fleet_size + 1 WHERE id = ?', {
        vehicleConfig.price, company.id
    })

    local vehicleId = MySQL.insert.await('INSERT INTO dr_logistics_vehicles (company_id, model, plate, cargo_capacity) VALUES (?, ?, ?, ?)', {
        company.id, vehicleModel, plate, vehicleConfig.cargoCapacity
    })

    exports['dr-logistics']:AddTransaction(company.id, 'compra_vehiculo', -vehicleConfig.price,
        'Compra de ' .. vehicleConfig.label .. ' [' .. plate .. ']')

    return true, 'Vehículo comprado: ' .. vehicleConfig.label .. ' (' .. plate .. ')'
end)

-- ============================================
-- Vender Vehículo
-- ============================================
lib.callback.register('dr-logistics:server:sellVehicle', function(source, vehicleId)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false, 'Jugador no encontrado' end

    local citizenid = Player.PlayerData.citizenid
    local company = exports['dr-logistics']:GetCompanyByOwner(citizenid)
    if not company then return false, 'No tienes una empresa' end

    local vehicle = MySQL.query.await('SELECT * FROM dr_logistics_vehicles WHERE id = ? AND company_id = ?', { vehicleId, company.id })
    if not vehicle or not vehicle[1] then return false, 'Vehículo no encontrado' end

    vehicle = vehicle[1]
    local vehicleConfig = Config.Vehicles[vehicle.model]
    if not vehicleConfig then return false, 'Modelo no reconocido' end

    if vehicle.is_available == 0 then
        return false, 'No puedes vender un vehículo que está en uso'
    end

    local sellPrice = math.floor(vehicleConfig.price * 0.6 * (vehicle.condition / 100))

    MySQL.update('UPDATE dr_logistics_companies SET money_vault = money_vault + ?, fleet_size = fleet_size - 1 WHERE id = ?', {
        sellPrice, company.id
    })

    MySQL.update('DELETE FROM dr_logistics_vehicles WHERE id = ?', { vehicleId })

    exports['dr-logistics']:AddTransaction(company.id, 'venta_vehiculo', sellPrice,
        'Venta de ' .. vehicleConfig.label .. ' [' .. vehicle.plate .. '] por $' .. sellPrice)

    return true, 'Vehículo vendido por $' .. sellPrice
end)

-- ============================================
-- Obtener Flota
-- ============================================
lib.callback.register('dr-logistics:server:getFleet', function(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return {} end

    local citizenid = Player.PlayerData.citizenid
    local company = exports['dr-logistics']:GetCompanyByOwner(citizenid)
    if not company then return {} end

    local vehicles = MySQL.query.await('SELECT * FROM dr_logistics_vehicles WHERE company_id = ?', { company.id })
    return vehicles or {}
end)

-- ============================================
-- Reparar Vehículo
-- ============================================
lib.callback.register('dr-logistics:server:repairVehicle', function(source, vehicleId)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false, 'Jugador no encontrado' end

    local citizenid = Player.PlayerData.citizenid
    local company = exports['dr-logistics']:GetCompanyByOwner(citizenid)
    if not company then return false, 'No tienes una empresa' end

    local vehicle = MySQL.query.await('SELECT * FROM dr_logistics_vehicles WHERE id = ? AND company_id = ?', { vehicleId, company.id })
    if not vehicle or not vehicle[1] then return false, 'Vehículo no encontrado' end

    vehicle = vehicle[1]
    local repairNeeded = 100 - vehicle.condition
    if repairNeeded <= 0 then return false, 'El vehículo está en perfecto estado' end

    local cost = repairNeeded * Config.Maintenance.repairCostPerPoint

    local vaultBalance = MySQL.scalar.await('SELECT money_vault FROM dr_logistics_companies WHERE id = ?', { company.id })
    if not vaultBalance or vaultBalance < cost then
        return false, 'Fondos insuficientes ($' .. cost .. ' requeridos)'
    end

    MySQL.update('UPDATE dr_logistics_companies SET money_vault = money_vault - ? WHERE id = ?', { cost, company.id })
    MySQL.update('UPDATE dr_logistics_vehicles SET `condition` = 100 WHERE id = ?', { vehicleId })

    exports['dr-logistics']:AddTransaction(company.id, 'reparacion', -cost,
        'Reparación de vehículo [' .. vehicle.plate .. ']')

    return true, 'Vehículo reparado por $' .. cost
end)

-- ============================================
-- Repostar Vehículo
-- ============================================
lib.callback.register('dr-logistics:server:refuelVehicle', function(source, vehicleId)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false, 'Jugador no encontrado' end

    local citizenid = Player.PlayerData.citizenid
    local company = exports['dr-logistics']:GetCompanyByOwner(citizenid)
    if not company then return false, 'No tienes una empresa' end

    local vehicle = MySQL.query.await('SELECT * FROM dr_logistics_vehicles WHERE id = ? AND company_id = ?', { vehicleId, company.id })
    if not vehicle or not vehicle[1] then return false, 'Vehículo no encontrado' end

    vehicle = vehicle[1]
    local fuelNeeded = 100 - vehicle.fuel
    if fuelNeeded <= 0 then return false, 'El tanque está lleno' end

    local cost = fuelNeeded * Config.Maintenance.refuelCostPerPoint

    local vaultBalance = MySQL.scalar.await('SELECT money_vault FROM dr_logistics_companies WHERE id = ?', { company.id })
    if not vaultBalance or vaultBalance < cost then
        return false, 'Fondos insuficientes ($' .. cost .. ' requeridos)'
    end

    MySQL.update('UPDATE dr_logistics_companies SET money_vault = money_vault - ? WHERE id = ?', { cost, company.id })
    MySQL.update('UPDATE dr_logistics_vehicles SET fuel = 100 WHERE id = ?', { vehicleId })

    exports['dr-logistics']:AddTransaction(company.id, 'combustible', -cost,
        'Repostaje de vehículo [' .. vehicle.plate .. ']')

    return true, 'Vehículo repostado por $' .. cost
end)

-- ============================================
-- Marcar vehículo disponible/no disponible
-- ============================================
lib.callback.register('dr-logistics:server:setVehicleAvailability', function(source, vehicleId, available)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false end

    local citizenid = Player.PlayerData.citizenid
    local company = exports['dr-logistics']:GetCompanyByOwner(citizenid)
    if not company then return false end

    MySQL.update('UPDATE dr_logistics_vehicles SET is_available = ? WHERE id = ? AND company_id = ?', {
        available and 1 or 0, vehicleId, company.id
    })

    return true
end)

-- ============================================
-- Actualizar condición y combustible tras entrega
-- ============================================
RegisterNetEvent('dr-logistics:server:updateVehicleStats', function(vehicleId, conditionLoss, fuelLoss)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return end

    MySQL.update([[
        UPDATE dr_logistics_vehicles
        SET `condition` = GREATEST(0, `condition` - ?),
            fuel = GREATEST(0, fuel - ?)
        WHERE id = ?
    ]], { conditionLoss, fuelLoss, vehicleId })
end)

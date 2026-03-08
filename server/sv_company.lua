local QBCore = exports['qb-core']:GetCoreObject()
local Companies = {}

-- ============================================
-- Cargar empresas al iniciar
-- ============================================
local function LoadCompanies()
    local result = MySQL.query.await('SELECT * FROM dr_logistics_companies')
    if result then
        for _, row in ipairs(result) do
            Companies[row.id] = row
        end
    end
    print('^2[dr-logistics]^0 Cargadas ' .. #(result or {}) .. ' empresas de logística')
end

CreateThread(function()
    Wait(1000)
    LoadCompanies()
end)

-- ============================================
-- Utilidades
-- ============================================
local function GetCompanyByOwner(citizenid)
    for id, company in pairs(Companies) do
        if company.owner_citizenid == citizenid then
            return company
        end
    end
    return nil
end

local function GeneratePlate()
    local chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
    local plate = 'DR'
    for i = 1, 3 do
        local idx = math.random(1, #chars)
        plate = plate .. chars:sub(idx, idx)
    end
    plate = plate .. tostring(math.random(10, 99))
    return plate
end

local function AddTransaction(companyId, txType, amount, description)
    MySQL.insert('INSERT INTO dr_logistics_transactions (company_id, type, amount, description) VALUES (?, ?, ?, ?)', {
        companyId, txType, amount, description
    })
end

local function GetMaxFleetSize(level)
    local base = 2
    local bonus = Config.CompanyConfig.levelBonuses[level] and Config.CompanyConfig.levelBonuses[level].fleetBonus or 0
    return base + bonus
end

local function GetMaxWarehouseCapacity(level)
    local base = Config.CompanyConfig.baseWarehouseCapacity
    local bonus = Config.CompanyConfig.levelBonuses[level] and Config.CompanyConfig.levelBonuses[level].warehouseBonus or 0
    return base + bonus
end

-- ============================================
-- Callbacks
-- ============================================
lib.callback.register('dr-logistics:server:createCompany', function(source, name)
    local src = source
    local Player = QBCore.Functions.GetPlayer(src)
    if not Player then return false, 'Jugador no encontrado' end

    local citizenid = Player.PlayerData.citizenid
    local existing = GetCompanyByOwner(citizenid)
    if existing then return false, 'Ya tienes una empresa de logística' end

    local cash = Player.PlayerData.money.bank
    if cash < Config.CompanyConfig.buyPrice then
        return false, 'No tienes suficiente dinero ($' .. Config.CompanyConfig.buyPrice .. ')'
    end

    -- Check name uniqueness
    local nameCheck = MySQL.scalar.await('SELECT COUNT(*) FROM dr_logistics_companies WHERE name = ?', { name })
    if nameCheck and nameCheck > 0 then
        return false, 'Ya existe una empresa con ese nombre'
    end

    Player.Functions.RemoveMoney('bank', Config.CompanyConfig.buyPrice, 'dr-logistics-crear-empresa')

    local id = MySQL.insert.await('INSERT INTO dr_logistics_companies (owner_citizenid, name) VALUES (?, ?)', {
        citizenid, name
    })

    if id then
        local company = MySQL.query.await('SELECT * FROM dr_logistics_companies WHERE id = ?', { id })
        if company and company[1] then
            Companies[id] = company[1]
            AddTransaction(id, 'creacion', -Config.CompanyConfig.buyPrice, 'Creación de empresa: ' .. name)
            return true, 'Empresa creada exitosamente'
        end
    end

    return false, 'Error al crear la empresa'
end)

lib.callback.register('dr-logistics:server:getMyCompany', function(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return nil end

    local citizenid = Player.PlayerData.citizenid
    local company = GetCompanyByOwner(citizenid)
    if not company then return nil end

    -- Refresh from DB
    local fresh = MySQL.query.await('SELECT * FROM dr_logistics_companies WHERE id = ?', { company.id })
    if fresh and fresh[1] then
        Companies[company.id] = fresh[1]
        return fresh[1]
    end

    return company
end)

lib.callback.register('dr-logistics:server:getCompanyDetails', function(source, companyId)
    local result = MySQL.query.await('SELECT * FROM dr_logistics_companies WHERE id = ?', { companyId })
    if result and result[1] then
        return result[1]
    end
    return nil
end)

lib.callback.register('dr-logistics:server:depositVault', function(source, amount)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false, 'Jugador no encontrado' end

    local citizenid = Player.PlayerData.citizenid
    local company = GetCompanyByOwner(citizenid)
    if not company then return false, 'No tienes una empresa' end

    amount = tonumber(amount)
    if not amount or amount <= 0 then return false, 'Cantidad inválida' end

    if Player.PlayerData.money.cash < amount then
        return false, 'No tienes suficiente efectivo'
    end

    Player.Functions.RemoveMoney('cash', amount, 'dr-logistics-deposito')
    MySQL.update('UPDATE dr_logistics_companies SET money_vault = money_vault + ? WHERE id = ?', { amount, company.id })

    Companies[company.id].money_vault = (Companies[company.id].money_vault or 0) + amount
    AddTransaction(company.id, 'deposito', amount, 'Depósito en bóveda')

    return true, 'Depósito realizado: $' .. amount
end)

lib.callback.register('dr-logistics:server:withdrawVault', function(source, amount)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false, 'Jugador no encontrado' end

    local citizenid = Player.PlayerData.citizenid
    local company = GetCompanyByOwner(citizenid)
    if not company then return false, 'No tienes una empresa' end

    amount = tonumber(amount)
    if not amount or amount <= 0 then return false, 'Cantidad inválida' end

    -- Refresh vault balance
    local current = MySQL.scalar.await('SELECT money_vault FROM dr_logistics_companies WHERE id = ?', { company.id })
    if not current or current < amount then
        return false, 'Fondos insuficientes en la bóveda'
    end

    MySQL.update('UPDATE dr_logistics_companies SET money_vault = money_vault - ? WHERE id = ?', { amount, company.id })
    Player.Functions.AddMoney('cash', amount, 'dr-logistics-retiro')

    Companies[company.id].money_vault = current - amount
    AddTransaction(company.id, 'retiro', -amount, 'Retiro de bóveda')

    return true, 'Retiro realizado: $' .. amount
end)

lib.callback.register('dr-logistics:server:levelUpCompany', function(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false, 'Jugador no encontrado' end

    local citizenid = Player.PlayerData.citizenid
    local company = GetCompanyByOwner(citizenid)
    if not company then return false, 'No tienes una empresa' end

    local currentLevel = company.level or 1
    local nextLevel = currentLevel + 1

    if nextLevel > Config.CompanyConfig.maxLevel then
        return false, 'Tu empresa ya está al nivel máximo'
    end

    local cost = Config.CompanyConfig.levelUpCosts[nextLevel]
    if not cost then return false, 'Nivel no disponible' end

    local vaultBalance = MySQL.scalar.await('SELECT money_vault FROM dr_logistics_companies WHERE id = ?', { company.id })
    if not vaultBalance or vaultBalance < cost then
        return false, 'Fondos insuficientes en la bóveda ($' .. cost .. ' requeridos)'
    end

    local newCapacity = GetMaxWarehouseCapacity(nextLevel)

    MySQL.update('UPDATE dr_logistics_companies SET level = ?, money_vault = money_vault - ?, warehouse_capacity = ? WHERE id = ?', {
        nextLevel, cost, newCapacity, company.id
    })

    Companies[company.id].level = nextLevel
    Companies[company.id].money_vault = vaultBalance - cost
    Companies[company.id].warehouse_capacity = newCapacity

    AddTransaction(company.id, 'mejora', -cost, 'Mejora a nivel ' .. nextLevel)

    return true, 'Empresa mejorada a nivel ' .. nextLevel
end)

-- ============================================
-- NUI Dashboard Data
-- ============================================
lib.callback.register('dr-logistics:server:getDashboardData', function(source)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return nil end

    local citizenid = Player.PlayerData.citizenid
    local company = GetCompanyByOwner(citizenid)
    if not company then return nil end

    local vehicles = MySQL.query.await('SELECT * FROM dr_logistics_vehicles WHERE company_id = ?', { company.id })
    local contracts = MySQL.query.await('SELECT * FROM dr_logistics_contracts WHERE company_id = ? ORDER BY id DESC LIMIT 20', { company.id })
    local transactions = MySQL.query.await('SELECT * FROM dr_logistics_transactions WHERE company_id = ? ORDER BY created_at DESC LIMIT 10', { company.id })
    local territories = MySQL.query.await('SELECT * FROM dr_logistics_territories WHERE owner_company_id = ?', { company.id })

    -- Refresh company data
    local freshCompany = MySQL.query.await('SELECT * FROM dr_logistics_companies WHERE id = ?', { company.id })
    if freshCompany and freshCompany[1] then
        company = freshCompany[1]
        Companies[company.id] = company
    end

    return {
        company = company,
        vehicles = vehicles or {},
        contracts = contracts or {},
        transactions = transactions or {},
        territories = territories or {},
    }
end)

-- ============================================
-- Exports
-- ============================================
exports('GetCompany', function(companyId)
    return Companies[companyId]
end)

exports('GetCompanyByOwner', function(citizenid)
    return GetCompanyByOwner(citizenid)
end)

exports('GetMaxFleetSize', function(level)
    return GetMaxFleetSize(level)
end)

exports('GetMaxWarehouseCapacity', function(level)
    return GetMaxWarehouseCapacity(level)
end)

exports('GeneratePlate', function()
    return GeneratePlate()
end)

exports('AddTransaction', function(companyId, txType, amount, description)
    return AddTransaction(companyId, txType, amount, description)
end)

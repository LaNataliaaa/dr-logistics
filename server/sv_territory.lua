local QBCore = exports['qb-core']:GetCoreObject()

-- ============================================
-- Obtener información de territorios
-- ============================================
lib.callback.register('dr-logistics:server:getTerritoriesInfo', function(source)
    local territories = MySQL.query.await([[
        SELECT t.*, c.name as owner_name
        FROM dr_logistics_territories t
        LEFT JOIN dr_logistics_companies c ON t.owner_company_id = c.id
        ORDER BY t.id
    ]])
    return territories or {}
end)

-- ============================================
-- Disputar territorio
-- ============================================
lib.callback.register('dr-logistics:server:contestTerritory', function(source, territoryId)
    local Player = QBCore.Functions.GetPlayer(source)
    if not Player then return false, 'Jugador no encontrado' end

    local citizenid = Player.PlayerData.citizenid
    local company = exports['dr-logistics']:GetCompanyByOwner(citizenid)
    if not company then return false, 'No tienes una empresa' end

    -- Check reputation
    local freshCompany = MySQL.query.await('SELECT * FROM dr_logistics_companies WHERE id = ?', { company.id })
    if not freshCompany or not freshCompany[1] then return false, 'Error al verificar empresa' end
    company = freshCompany[1]

    if (company.reputation or 0) < Config.TerritoryConfig.minReputationToContest then
        return false, 'Necesitas al menos ' .. Config.TerritoryConfig.minReputationToContest .. ' de reputación'
    end

    -- Check vault balance
    if (company.money_vault or 0) < Config.TerritoryConfig.contestCost then
        return false, 'Fondos insuficientes ($' .. Config.TerritoryConfig.contestCost .. ' requeridos)'
    end

    -- Check territory
    local territory = MySQL.query.await('SELECT * FROM dr_logistics_territories WHERE id = ?', { territoryId })
    if not territory or not territory[1] then return false, 'Territorio no encontrado' end
    territory = territory[1]

    -- Can't contest own territory
    if territory.owner_company_id == company.id then
        return false, 'Este territorio ya es tuyo'
    end

    -- Check if already contested
    if territory.contested == 1 and territory.contest_expires then
        return false, 'Este territorio ya está siendo disputado'
    end

    -- Deduct cost
    MySQL.update('UPDATE dr_logistics_companies SET money_vault = money_vault - ? WHERE id = ?', {
        Config.TerritoryConfig.contestCost, company.id
    })

    -- If no owner, claim immediately
    if not territory.owner_company_id or territory.owner_company_id == 0 then
        MySQL.update('UPDATE dr_logistics_territories SET owner_company_id = ?, contested = 0, contest_expires = NULL WHERE id = ?', {
            company.id, territoryId
        })

        MySQL.update('UPDATE dr_logistics_companies SET territory_zone = ? WHERE id = ?', {
            territory.zone_name, company.id
        })

        exports['dr-logistics']:AddTransaction(company.id, 'territorio', -Config.TerritoryConfig.contestCost,
            'Adquisición de territorio: ' .. territory.zone_name)

        return true, '¡Territorio adquirido! ' .. territory.zone_name .. ' es tuyo.'
    end

    -- Contest existing territory
    local expiresAt = os.date('%Y-%m-%d %H:%M:%S', os.time() + Config.TerritoryConfig.contestDurationHours * 3600)
    MySQL.update('UPDATE dr_logistics_territories SET contested = 1, contest_expires = ? WHERE id = ?', {
        expiresAt, territoryId
    })

    exports['dr-logistics']:AddTransaction(company.id, 'disputa_territorio', -Config.TerritoryConfig.contestCost,
        'Disputa de territorio: ' .. territory.zone_name)

    return true, 'Disputa iniciada para ' .. territory.zone_name .. '. Se resolverá en ' .. Config.TerritoryConfig.contestDurationHours .. ' horas.'
end)

-- ============================================
-- Resolver disputas de territorios
-- ============================================
CreateThread(function()
    while true do
        Wait(300000) -- cada 5 minutos

        local contested = MySQL.query.await([[
            SELECT * FROM dr_logistics_territories
            WHERE contested = 1 AND contest_expires IS NOT NULL AND contest_expires <= NOW()
        ]])

        if contested then
            for _, territory in ipairs(contested) do
                -- Find the company with highest reputation that has contested
                local topCompany = MySQL.query.await([[
                    SELECT c.* FROM dr_logistics_companies c
                    INNER JOIN dr_logistics_transactions t ON c.id = t.company_id
                    WHERE t.type = 'disputa_territorio'
                    AND t.description LIKE ?
                    ORDER BY c.reputation DESC
                    LIMIT 1
                ]], { '%' .. territory.zone_name .. '%' })

                if topCompany and topCompany[1] then
                    -- Transfer territory
                    MySQL.update('UPDATE dr_logistics_territories SET owner_company_id = ?, contested = 0, contest_expires = NULL WHERE id = ?', {
                        topCompany[1].id, territory.id
                    })

                    -- Remove old owner's territory reference
                    if territory.owner_company_id then
                        MySQL.update('UPDATE dr_logistics_companies SET territory_zone = NULL WHERE id = ? AND territory_zone = ?', {
                            territory.owner_company_id, territory.zone_name
                        })
                    end

                    -- Set new owner's territory reference
                    MySQL.update('UPDATE dr_logistics_companies SET territory_zone = ? WHERE id = ?', {
                        territory.zone_name, topCompany[1].id
                    })
                else
                    -- No valid contester, clear contest
                    MySQL.update('UPDATE dr_logistics_territories SET contested = 0, contest_expires = NULL WHERE id = ?', {
                        territory.id
                    })
                end
            end
        end
    end
end)

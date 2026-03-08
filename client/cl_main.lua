local QBCore = exports['qb-core']:GetCoreObject()

local ActiveDelivery = nil
local DeliveryBlips = {}
local DeliveryVehicle = nil
local SpawnedNPC = nil
local DashboardOpen = false

-- ============================================
-- Blips
-- ============================================
local function CreateHQBlip()
    local blip = AddBlipForCoord(Config.LogisticsHQ.coords.x, Config.LogisticsHQ.coords.y, Config.LogisticsHQ.coords.z)
    SetBlipSprite(blip, Config.LogisticsHQ.blip.sprite)
    SetBlipDisplay(blip, 4)
    SetBlipScale(blip, Config.LogisticsHQ.blip.scale)
    SetBlipColour(blip, Config.LogisticsHQ.blip.color)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(Config.LogisticsHQ.blip.label)
    EndTextCommandSetBlipName(blip)
end

local function ClearDeliveryBlips()
    for _, blip in ipairs(DeliveryBlips) do
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end
    DeliveryBlips = {}
end

local function AddDeliveryBlip(coords, sprite, color, label)
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, sprite)
    SetBlipDisplay(blip, 4)
    SetBlipScale(blip, 1.0)
    SetBlipColour(blip, color)
    SetBlipRoute(blip, true)
    SetBlipRouteColour(blip, color)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(label)
    EndTextCommandSetBlipName(blip)
    table.insert(DeliveryBlips, blip)
    return blip
end

-- ============================================
-- NPC en HQ
-- ============================================
local function SpawnHQNpc()
    if SpawnedNPC then return end
    local npcConfig = Config.LogisticsHQ.npc
    lib.requestModel(npcConfig.model)
    SpawnedNPC = CreatePed(4, GetHashKey(npcConfig.model), npcConfig.coords.x, npcConfig.coords.y, npcConfig.coords.z - 1.0, npcConfig.coords.w, false, true)
    SetEntityHeading(SpawnedNPC, npcConfig.coords.w)
    FreezeEntityPosition(SpawnedNPC, true)
    SetEntityInvincible(SpawnedNPC, true)
    SetBlockingOfNonTemporaryEvents(SpawnedNPC, true)
    TaskStartScenarioInPlace(SpawnedNPC, npcConfig.scenario, 0, true)
end

-- ============================================
-- Inicialización
-- ============================================
CreateThread(function()
    Wait(2000)
    CreateHQBlip()
    SpawnHQNpc()

    -- qb-target en el NPC
    if SpawnedNPC then
        exports['qb-target']:AddTargetEntity(SpawnedNPC, {
            options = {
                {
                    type = 'client',
                    event = 'dr-logistics:client:openMainMenu',
                    icon = 'fas fa-truck',
                    label = 'Hablar con Logística',
                },
            },
            distance = 3.0,
        })
    end

    -- qb-target en zona HQ
    exports['qb-target']:AddBoxZone('logistics_hq', Config.LogisticsHQ.coords, 2.0, 2.0, {
        name = 'logistics_hq',
        heading = Config.LogisticsHQ.heading,
        debugPoly = false,
        minZ = Config.LogisticsHQ.coords.z - 1.0,
        maxZ = Config.LogisticsHQ.coords.z + 2.0,
    }, {
        options = {
            {
                type = 'client',
                event = 'dr-logistics:client:openMainMenu',
                icon = 'fas fa-building',
                label = 'Central de Logística',
            },
        },
        distance = 3.0,
    })
end)

-- ============================================
-- Menú Principal
-- ============================================
RegisterNetEvent('dr-logistics:client:openMainMenu', function()
    local company = lib.callback.await('dr-logistics:server:getMyCompany', false)

    if not company then
        -- No company, offer to create
        OpenCreateCompanyMenu()
        return
    end

    lib.registerContext({
        id = 'logistics_main_menu',
        title = '🚛 ' .. company.name .. ' | Nv.' .. company.level,
        options = {
            {
                title = '🏢 Mi Empresa',
                description = 'Nivel: ' .. company.level .. ' | Rep: ' .. (company.reputation or 0) .. ' | Bóveda: $' .. (company.money_vault or 0),
                icon = 'building',
                onSelect = function()
                    OpenCompanyMenu(company)
                end,
            },
            {
                title = '🚚 Flota de Vehículos',
                description = 'Gestiona tu flota de transporte',
                icon = 'truck',
                onSelect = function()
                    OpenFleetMenu(company)
                end,
            },
            {
                title = '📋 Contratos',
                description = 'Buscar y gestionar contratos de entrega',
                icon = 'file-contract',
                onSelect = function()
                    OpenContractsMenu()
                end,
            },
            {
                title = '🏭 Almacenes',
                description = 'Gestionar almacenes y mercancía',
                icon = 'warehouse',
                onSelect = function()
                    OpenWarehousesMenu(company)
                end,
            },
            {
                title = '🗺️ Territorios',
                description = 'Disputar y controlar zonas de reparto',
                icon = 'map-marked-alt',
                onSelect = function()
                    OpenTerritoriesMenu(company)
                end,
            },
            {
                title = '📊 Dashboard',
                description = 'Panel de control completo',
                icon = 'chart-line',
                onSelect = function()
                    OpenDashboard()
                end,
            },
        },
    })
    lib.showContext('logistics_main_menu')
end)

-- ============================================
-- Crear Empresa
-- ============================================
function OpenCreateCompanyMenu()
    local input = lib.inputDialog('Crear Empresa de Logística', {
        {
            type = 'input',
            label = 'Nombre de la empresa',
            description = 'Costo: $' .. Config.CompanyConfig.buyPrice,
            required = true,
            min = 3,
            max = 50,
        },
    })

    if not input then return end

    local success, msg = lib.callback.await('dr-logistics:server:createCompany', false, input[1])
    if success then
        lib.notify({ title = 'Logística', description = msg, type = 'success' })
    else
        lib.notify({ title = 'Error', description = msg, type = 'error' })
    end
end

-- ============================================
-- Menú Empresa
-- ============================================
function OpenCompanyMenu(company)
    local nextLevel = (company.level or 1) + 1
    local levelUpCost = Config.CompanyConfig.levelUpCosts[nextLevel] or 'MAX'
    local maxFleet = 2 + (Config.CompanyConfig.levelBonuses[company.level] and Config.CompanyConfig.levelBonuses[company.level].fleetBonus or 0)

    lib.registerContext({
        id = 'logistics_company_menu',
        title = '🏢 ' .. company.name,
        menu = 'logistics_main_menu',
        options = {
            {
                title = '📊 Estadísticas',
                description = string.format(
                    'Nivel: %d | Reputación: %d\nBóveda: $%s | Flota: %d/%d\nAlmacén: %d capacidad',
                    company.level, company.reputation or 0,
                    company.money_vault or 0, company.fleet_size or 0, maxFleet,
                    company.warehouse_capacity or 500
                ),
                icon = 'chart-bar',
            },
            {
                title = '💰 Depositar en Bóveda',
                description = 'Depositar efectivo en la bóveda de la empresa',
                icon = 'money-bill-wave',
                onSelect = function()
                    local input = lib.inputDialog('Depositar', {
                        { type = 'number', label = 'Cantidad ($)', required = true, min = 1 },
                    })
                    if input then
                        local ok, msg = lib.callback.await('dr-logistics:server:depositVault', false, input[1])
                        lib.notify({ title = 'Bóveda', description = msg, type = ok and 'success' or 'error' })
                    end
                end,
            },
            {
                title = '💸 Retirar de Bóveda',
                description = 'Saldo actual: $' .. (company.money_vault or 0),
                icon = 'hand-holding-usd',
                onSelect = function()
                    local input = lib.inputDialog('Retirar', {
                        { type = 'number', label = 'Cantidad ($)', required = true, min = 1 },
                    })
                    if input then
                        local ok, msg = lib.callback.await('dr-logistics:server:withdrawVault', false, input[1])
                        lib.notify({ title = 'Bóveda', description = msg, type = ok and 'success' or 'error' })
                    end
                end,
            },
            {
                title = '⬆️ Mejorar Empresa',
                description = nextLevel <= Config.CompanyConfig.maxLevel
                    and ('Siguiente nivel: ' .. nextLevel .. ' | Costo: $' .. levelUpCost)
                    or '¡Nivel máximo alcanzado!',
                icon = 'arrow-up',
                onSelect = function()
                    if nextLevel > Config.CompanyConfig.maxLevel then
                        lib.notify({ title = 'Empresa', description = 'Ya estás al nivel máximo', type = 'info' })
                        return
                    end
                    local confirm = lib.alertDialog({
                        header = 'Mejorar Empresa',
                        content = '¿Mejorar a nivel ' .. nextLevel .. ' por $' .. levelUpCost .. '?',
                        centered = true,
                        cancel = true,
                    })
                    if confirm == 'confirm' then
                        local ok, msg = lib.callback.await('dr-logistics:server:levelUpCompany', false)
                        lib.notify({ title = 'Empresa', description = msg, type = ok and 'success' or 'error' })
                    end
                end,
            },
        },
    })
    lib.showContext('logistics_company_menu')
end

-- ============================================
-- Menú Flota
-- ============================================
function OpenFleetMenu(company)
    lib.registerContext({
        id = 'logistics_fleet_menu',
        title = '🚚 Gestión de Flota',
        menu = 'logistics_main_menu',
        options = {
            {
                title = '🛒 Comprar Vehículo',
                description = 'Adquirir un nuevo vehículo de transporte',
                icon = 'cart-plus',
                onSelect = function()
                    OpenBuyVehicleMenu()
                end,
            },
            {
                title = '📋 Mi Flota',
                description = 'Ver y gestionar vehículos actuales',
                icon = 'list',
                onSelect = function()
                    OpenMyFleetMenu()
                end,
            },
        },
    })
    lib.showContext('logistics_fleet_menu')
end

function OpenBuyVehicleMenu()
    local options = {}
    for model, veh in pairs(Config.Vehicles) do
        table.insert(options, {
            title = '🚛 ' .. veh.label,
            description = string.format('Precio: $%s | Capacidad: %d | Consumo: %.1f',
                veh.price, veh.cargoCapacity, veh.fuelConsumption),
            icon = 'truck',
            onSelect = function()
                local confirm = lib.alertDialog({
                    header = 'Comprar ' .. veh.label,
                    content = '¿Comprar por $' .. veh.price .. ' de la bóveda?',
                    centered = true,
                    cancel = true,
                })
                if confirm == 'confirm' then
                    local ok, msg = lib.callback.await('dr-logistics:server:purchaseVehicle', false, model)
                    lib.notify({ title = 'Flota', description = msg, type = ok and 'success' or 'error' })
                end
            end,
        })
    end

    lib.registerContext({
        id = 'logistics_buy_vehicle',
        title = '🛒 Comprar Vehículo',
        menu = 'logistics_fleet_menu',
        options = options,
    })
    lib.showContext('logistics_buy_vehicle')
end

function OpenMyFleetMenu()
    local fleet = lib.callback.await('dr-logistics:server:getFleet', false)

    if not fleet or #fleet == 0 then
        lib.notify({ title = 'Flota', description = 'No tienes vehículos', type = 'info' })
        return
    end

    local options = {}
    for _, veh in ipairs(fleet) do
        local vehConfig = Config.Vehicles[veh.model] or { label = veh.model }
        local status = veh.is_available == 1 and '🟢 Disponible' or '🔴 En uso'

        table.insert(options, {
            title = vehConfig.label .. ' [' .. veh.plate .. ']',
            description = string.format('%s | Estado: %d%% | Combustible: %d%%', status, veh.condition, veh.fuel),
            icon = 'truck',
            onSelect = function()
                OpenVehicleActionsMenu(veh, vehConfig)
            end,
        })
    end

    lib.registerContext({
        id = 'logistics_my_fleet',
        title = '📋 Mi Flota',
        menu = 'logistics_fleet_menu',
        options = options,
    })
    lib.showContext('logistics_my_fleet')
end

function OpenVehicleActionsMenu(veh, vehConfig)
    local repairCost = (100 - veh.condition) * Config.Maintenance.repairCostPerPoint
    local fuelCost = (100 - veh.fuel) * Config.Maintenance.refuelCostPerPoint

    lib.registerContext({
        id = 'logistics_vehicle_actions',
        title = vehConfig.label .. ' [' .. veh.plate .. ']',
        menu = 'logistics_my_fleet',
        options = {
            {
                title = '🔧 Reparar',
                description = 'Costo: $' .. repairCost .. ' | Estado actual: ' .. veh.condition .. '%',
                icon = 'wrench',
                disabled = veh.condition >= 100,
                onSelect = function()
                    local ok, msg = lib.callback.await('dr-logistics:server:repairVehicle', false, veh.id)
                    lib.notify({ title = 'Taller', description = msg, type = ok and 'success' or 'error' })
                end,
            },
            {
                title = '⛽ Repostar',
                description = 'Costo: $' .. fuelCost .. ' | Combustible actual: ' .. veh.fuel .. '%',
                icon = 'gas-pump',
                disabled = veh.fuel >= 100,
                onSelect = function()
                    local ok, msg = lib.callback.await('dr-logistics:server:refuelVehicle', false, veh.id)
                    lib.notify({ title = 'Combustible', description = msg, type = ok and 'success' or 'error' })
                end,
            },
            {
                title = '💰 Vender Vehículo',
                description = 'Vender al 60% del valor ajustado por condición',
                icon = 'dollar-sign',
                disabled = veh.is_available == 0,
                onSelect = function()
                    local confirm = lib.alertDialog({
                        header = 'Vender Vehículo',
                        content = '¿Estás seguro de vender ' .. vehConfig.label .. ' [' .. veh.plate .. ']?',
                        centered = true,
                        cancel = true,
                    })
                    if confirm == 'confirm' then
                        local ok, msg = lib.callback.await('dr-logistics:server:sellVehicle', false, veh.id)
                        lib.notify({ title = 'Flota', description = msg, type = ok and 'success' or 'error' })
                    end
                end,
            },
        },
    })
    lib.showContext('logistics_vehicle_actions')
end

-- ============================================
-- Menú Contratos
-- ============================================
function OpenContractsMenu()
    lib.registerContext({
        id = 'logistics_contracts_menu',
        title = '📋 Contratos',
        menu = 'logistics_main_menu',
        options = {
            {
                title = '📄 Contratos Disponibles',
                description = 'Ver contratos de entrega disponibles',
                icon = 'clipboard-list',
                onSelect = function()
                    OpenAvailableContracts()
                end,
            },
            {
                title = '🔄 Mis Contratos Activos',
                description = 'Ver entregas en curso',
                icon = 'spinner',
                onSelect = function()
                    OpenActiveContracts()
                end,
            },
        },
    })
    lib.showContext('logistics_contracts_menu')
end

function OpenAvailableContracts()
    local contracts = lib.callback.await('dr-logistics:server:getAvailableContracts', false)

    if not contracts or #contracts == 0 then
        lib.notify({ title = 'Contratos', description = 'No hay contratos disponibles', type = 'info' })
        return
    end

    local options = {}
    for _, contract in ipairs(contracts) do
        local cargoInfo = Config.CargoTypes[contract.cargo_type] or { label = contract.cargo_type, icon = 'box' }
        table.insert(options, {
            title = contract.client_name,
            description = string.format(
                'Carga: %s x%d | Recompensa: $%s | Plazo: %d min',
                cargoInfo.label, contract.cargo_quantity, contract.reward, contract.deadline_minutes
            ),
            icon = cargoInfo.icon,
            onSelect = function()
                local confirm = lib.alertDialog({
                    header = 'Aceptar Contrato',
                    content = string.format(
                        '📦 %s\n\nCarga: %s x%d\n💰 Recompensa: $%s\n⏱️ Plazo: %d minutos\n\n¿Aceptar este contrato?',
                        contract.client_name, cargoInfo.label, contract.cargo_quantity, contract.reward, contract.deadline_minutes
                    ),
                    centered = true,
                    cancel = true,
                })
                if confirm == 'confirm' then
                    local ok, msg, data = lib.callback.await('dr-logistics:server:acceptContract', false, contract.id)
                    if ok and data then
                        lib.notify({ title = 'Contrato', description = msg, type = 'success' })
                        StartDelivery(contract, data.vehicle, data.reward)
                    else
                        lib.notify({ title = 'Error', description = msg, type = 'error' })
                    end
                end
            end,
        })
    end

    lib.registerContext({
        id = 'logistics_available_contracts',
        title = '📄 Contratos Disponibles (' .. #contracts .. ')',
        menu = 'logistics_contracts_menu',
        options = options,
    })
    lib.showContext('logistics_available_contracts')
end

function OpenActiveContracts()
    local contracts = lib.callback.await('dr-logistics:server:getMyActiveContracts', false)

    if not contracts or #contracts == 0 then
        lib.notify({ title = 'Contratos', description = 'No tienes contratos activos', type = 'info' })
        return
    end

    local options = {}
    for _, contract in ipairs(contracts) do
        local cargoInfo = Config.CargoTypes[contract.cargo_type] or { label = contract.cargo_type, icon = 'box' }
        table.insert(options, {
            title = '🔄 ' .. contract.client_name,
            description = string.format('Recompensa: $%s | Plazo: %d min', contract.reward, contract.deadline_minutes),
            icon = cargoInfo.icon,
            onSelect = function()
                local choice = lib.alertDialog({
                    header = contract.client_name,
                    content = '¿Qué deseas hacer?\n\nSi cancelas perderás reputación.',
                    centered = true,
                    cancel = true,
                    labels = { confirm = 'Ver en mapa', cancel = 'Cancelar contrato' },
                })
                if choice == 'confirm' then
                    local delivery = json.decode(contract.delivery_coords)
                    if delivery then
                        ClearDeliveryBlips()
                        AddDeliveryBlip(vector3(delivery.x, delivery.y, delivery.z), 1, 1, 'Entrega: ' .. contract.client_name)
                    end
                elseif choice == 'cancel' then
                    lib.callback.await('dr-logistics:server:failContract', false, contract.id, nil)
                    lib.notify({ title = 'Contrato', description = 'Contrato cancelado. Reputación perdida.', type = 'error' })
                    ClearDeliveryBlips()
                end
            end,
        })
    end

    lib.registerContext({
        id = 'logistics_active_contracts',
        title = '🔄 Contratos Activos',
        menu = 'logistics_contracts_menu',
        options = options,
    })
    lib.showContext('logistics_active_contracts')
end

-- ============================================
-- Sistema de Entrega
-- ============================================
function StartDelivery(contract, vehicle, reward)
    ActiveDelivery = {
        contractId = contract.id,
        vehicleDbId = vehicle.id,
        vehicleModel = vehicle.model,
        plate = vehicle.plate,
        cargoType = contract.cargo_type,
        cargoQuantity = contract.cargo_quantity,
        reward = reward,
        deadlineMinutes = contract.deadline_minutes,
        pickup = json.decode(contract.pickup_coords),
        delivery = json.decode(contract.delivery_coords),
        phase = 'goto_pickup', -- goto_pickup, loading, goto_delivery, unloading
        startTime = GetGameTimer(),
    }

    lib.notify({ title = 'Entrega', description = 'Dirígete al punto de recogida', type = 'info', duration = 5000 })

    -- Spawn vehicle near HQ
    SpawnDeliveryVehicle(vehicle.model, vehicle.plate)

    -- Set pickup blip
    ClearDeliveryBlips()
    if ActiveDelivery.pickup then
        AddDeliveryBlip(
            vector3(ActiveDelivery.pickup.x, ActiveDelivery.pickup.y, ActiveDelivery.pickup.z),
            501, 5, 'Recogida de Carga'
        )
    end

    -- Start delivery loop
    CreateThread(function()
        while ActiveDelivery do
            Wait(1000)
            local playerCoords = GetEntityCoords(PlayerPedId())

            if ActiveDelivery.phase == 'goto_pickup' then
                local pickupVec = vector3(ActiveDelivery.pickup.x, ActiveDelivery.pickup.y, ActiveDelivery.pickup.z)
                local dist = #(playerCoords - pickupVec)
                if dist < 10.0 then
                    ActiveDelivery.phase = 'loading'
                    ClearDeliveryBlips()
                    lib.notify({ title = 'Carga', description = 'Acércate al punto para cargar la mercancía', type = 'info' })
                    AddDeliveryBlip(pickupVec, 501, 2, 'Cargar Mercancía')
                end
            end

            if ActiveDelivery.phase == 'loading' then
                local pickupVec = vector3(ActiveDelivery.pickup.x, ActiveDelivery.pickup.y, ActiveDelivery.pickup.z)
                local dist = #(playerCoords - pickupVec)
                if dist < 3.0 then
                    -- Loading progress bar
                    ActiveDelivery.phase = 'loading_progress'
                    local cargoInfo = Config.CargoTypes[ActiveDelivery.cargoType] or { label = 'Carga' }
                    if lib.progressBar({
                        duration = 8000,
                        label = 'Cargando ' .. cargoInfo.label .. '...',
                        useWhileDead = false,
                        canCancel = true,
                        disable = { move = true, car = true, combat = true },
                        anim = { dict = 'anim@heists@box_carry@', clip = 'idle' },
                    }) then
                        ActiveDelivery.phase = 'goto_delivery'
                        ClearDeliveryBlips()
                        lib.notify({ title = 'Carga', description = '¡Mercancía cargada! Dirígete al destino', type = 'success' })
                        if ActiveDelivery.delivery then
                            AddDeliveryBlip(
                                vector3(ActiveDelivery.delivery.x, ActiveDelivery.delivery.y, ActiveDelivery.delivery.z),
                                1, 1, 'Punto de Entrega'
                            )
                        end
                    else
                        ActiveDelivery.phase = 'loading'
                        lib.notify({ title = 'Carga', description = 'Carga interrumpida', type = 'error' })
                    end
                end
            end

            if ActiveDelivery and ActiveDelivery.phase == 'goto_delivery' then
                -- Speed limit check for fragile cargo
                if ActiveDelivery.cargoType == 'fragile' then
                    local veh = GetVehiclePedIsIn(PlayerPedId(), false)
                    if veh ~= 0 then
                        local speed = GetEntitySpeed(veh) * 3.6 -- km/h
                        if speed > (Config.CargoTypes.fragile.restrictions.maxSpeed or 80) then
                            lib.notify({ title = '⚠️ Carga Frágil', description = '¡Reduce la velocidad!', type = 'error' })
                        end
                    end
                end

                local deliveryVec = vector3(ActiveDelivery.delivery.x, ActiveDelivery.delivery.y, ActiveDelivery.delivery.z)
                local dist = #(playerCoords - deliveryVec)
                if dist < 10.0 then
                    ActiveDelivery.phase = 'unloading'
                    ClearDeliveryBlips()
                    lib.notify({ title = 'Entrega', description = 'Acércate al punto para descargar', type = 'info' })
                    AddDeliveryBlip(deliveryVec, 1, 2, 'Descargar Mercancía')
                end
            end

            if ActiveDelivery and ActiveDelivery.phase == 'unloading' then
                local deliveryVec = vector3(ActiveDelivery.delivery.x, ActiveDelivery.delivery.y, ActiveDelivery.delivery.z)
                local dist = #(playerCoords - deliveryVec)
                if dist < 3.0 then
                    ActiveDelivery.phase = 'unloading_progress'
                    if lib.progressBar({
                        duration = 6000,
                        label = 'Descargando mercancía...',
                        useWhileDead = false,
                        canCancel = false,
                        disable = { move = true, car = true, combat = true },
                        anim = { dict = 'anim@heists@box_carry@', clip = 'idle' },
                    }) then
                        CompleteDelivery()
                    end
                end
            end

            -- Deadline check
            if ActiveDelivery then
                local elapsed = (GetGameTimer() - ActiveDelivery.startTime) / 60000
                if elapsed >= ActiveDelivery.deadlineMinutes then
                    lib.notify({ title = '⏱️ Tiempo Agotado', description = 'El contrato ha expirado', type = 'error' })
                    FailDelivery()
                end
            end
        end
    end)
end

function CompleteDelivery()
    if not ActiveDelivery then return end

    local ok, msg = lib.callback.await('dr-logistics:server:completeContract', false, ActiveDelivery.contractId, ActiveDelivery.vehicleDbId)

    -- Update vehicle stats
    local conditionLoss = math.random(5, 15)
    local fuelLoss = math.random(15, 35)
    TriggerServerEvent('dr-logistics:server:updateVehicleStats', ActiveDelivery.vehicleDbId, conditionLoss, fuelLoss)

    if ok then
        lib.notify({ title = '✅ Entrega Completada', description = msg, type = 'success', duration = 8000 })
    else
        lib.notify({ title = 'Error', description = msg, type = 'error' })
    end

    CleanupDelivery()
end

function FailDelivery()
    if not ActiveDelivery then return end

    lib.callback.await('dr-logistics:server:failContract', false, ActiveDelivery.contractId, ActiveDelivery.vehicleDbId)
    CleanupDelivery()
end

function CleanupDelivery()
    ClearDeliveryBlips()

    if DeliveryVehicle and DoesEntityExist(DeliveryVehicle) then
        DeleteVehicle(DeliveryVehicle)
        DeliveryVehicle = nil
    end

    ActiveDelivery = nil
end

function SpawnDeliveryVehicle(model, plate)
    lib.requestModel(model)

    local spawnCoords = Config.LogisticsHQ.coords
    local heading = Config.LogisticsHQ.heading

    DeliveryVehicle = CreateVehicle(GetHashKey(model), spawnCoords.x, spawnCoords.y + 5.0, spawnCoords.z, heading, true, false)
    SetVehicleNumberPlateText(DeliveryVehicle, plate)
    SetEntityAsMissionEntity(DeliveryVehicle, true, true)
    SetVehicleFuelLevel(DeliveryVehicle, 100.0)
    SetVehicleEngineOn(DeliveryVehicle, true, true, false)

    lib.notify({ title = 'Vehículo', description = 'Tu vehículo de reparto está listo', type = 'info' })
end

-- ============================================
-- Menú Almacenes
-- ============================================
function OpenWarehousesMenu(company)
    local options = {}
    for id, wh in pairs(Config.Warehouses) do
        table.insert(options, {
            title = '🏭 ' .. wh.label,
            description = string.format('Capacidad: %d | Costo: $%s', wh.capacity, wh.cost),
            icon = 'warehouse',
            onSelect = function()
                SetNewWaypoint(wh.coords.x, wh.coords.y)
                lib.notify({ title = 'Almacén', description = 'Marcado en el mapa: ' .. wh.label, type = 'info' })
            end,
        })
    end

    lib.registerContext({
        id = 'logistics_warehouses',
        title = '🏭 Almacenes',
        menu = 'logistics_main_menu',
        options = options,
    })
    lib.showContext('logistics_warehouses')
end

-- ============================================
-- Menú Territorios
-- ============================================
function OpenTerritoriesMenu(company)
    local territories = lib.callback.await('dr-logistics:server:getTerritoriesInfo', false)

    if not territories or #territories == 0 then
        lib.notify({ title = 'Territorios', description = 'No hay territorios disponibles', type = 'info' })
        return
    end

    local options = {}
    for _, territory in ipairs(territories) do
        local ownerText = territory.owner_name and ('Controlado por: ' .. territory.owner_name) or 'Sin dueño'
        local contested = territory.contested == 1 and ' ⚔️ EN DISPUTA' or ''

        table.insert(options, {
            title = '📍 ' .. territory.zone_name .. contested,
            description = ownerText .. ' | Radio: ' .. territory.radius .. 'm',
            icon = 'map-pin',
            onSelect = function()
                if territory.owner_company_id == company.id then
                    lib.notify({ title = 'Territorio', description = 'Este territorio ya es tuyo', type = 'info' })
                    return
                end
                local confirm = lib.alertDialog({
                    header = 'Disputar Territorio',
                    content = string.format(
                        '📍 %s\n\nCosto: $%s\nReputación mínima: %d\n\n¿Disputar este territorio?',
                        territory.zone_name, Config.TerritoryConfig.contestCost, Config.TerritoryConfig.minReputationToContest
                    ),
                    centered = true,
                    cancel = true,
                })
                if confirm == 'confirm' then
                    local ok, msg = lib.callback.await('dr-logistics:server:contestTerritory', false, territory.id)
                    lib.notify({ title = 'Territorio', description = msg, type = ok and 'success' or 'error' })
                end
            end,
        })
    end

    lib.registerContext({
        id = 'logistics_territories',
        title = '🗺️ Territorios',
        menu = 'logistics_main_menu',
        options = options,
    })
    lib.showContext('logistics_territories')
end

-- ============================================
-- Dashboard NUI
-- ============================================
function OpenDashboard()
    if DashboardOpen then return end

    local data = lib.callback.await('dr-logistics:server:getDashboardData', false)
    if not data then
        lib.notify({ title = 'Dashboard', description = 'No tienes una empresa', type = 'error' })
        return
    end

    DashboardOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'openDashboard',
        data = data,
    })
end

RegisterNUICallback('closeDashboard', function(_, cb)
    DashboardOpen = false
    SetNuiFocus(false, false)
    cb('ok')
end)

-- ESC to close NUI
CreateThread(function()
    while true do
        Wait(0)
        if DashboardOpen then
            DisableControlAction(0, 1, true)
            DisableControlAction(0, 2, true)
            if IsDisabledControlJustReleased(0, 200) then -- ESC
                DashboardOpen = false
                SetNuiFocus(false, false)
                SendNUIMessage({ action = 'closeDashboard' })
            end
        end
    end
end)

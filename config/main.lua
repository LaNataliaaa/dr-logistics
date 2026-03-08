Config = {}

-- ============================================
-- Configuración de Empresa
-- ============================================
Config.CompanyConfig = {
    buyPrice = 200000,
    maxLevel = 10,
    maxVehicles = 8,
    baseWarehouseCapacity = 500,
    levelUpCosts = {
        [2] = 50000,
        [3] = 100000,
        [4] = 175000,
        [5] = 275000,
        [6] = 400000,
        [7] = 600000,
        [8] = 850000,
        [9] = 1200000,
        [10] = 2000000,
    },
    levelBonuses = {
        [1]  = { fleetBonus = 0, warehouseBonus = 0,   rewardMultiplier = 1.0 },
        [2]  = { fleetBonus = 1, warehouseBonus = 100,  rewardMultiplier = 1.05 },
        [3]  = { fleetBonus = 1, warehouseBonus = 200,  rewardMultiplier = 1.10 },
        [4]  = { fleetBonus = 2, warehouseBonus = 300,  rewardMultiplier = 1.15 },
        [5]  = { fleetBonus = 2, warehouseBonus = 500,  rewardMultiplier = 1.20 },
        [6]  = { fleetBonus = 3, warehouseBonus = 700,  rewardMultiplier = 1.30 },
        [7]  = { fleetBonus = 3, warehouseBonus = 1000, rewardMultiplier = 1.40 },
        [8]  = { fleetBonus = 4, warehouseBonus = 1500, rewardMultiplier = 1.50 },
        [9]  = { fleetBonus = 5, warehouseBonus = 2000, rewardMultiplier = 1.65 },
        [10] = { fleetBonus = 6, warehouseBonus = 3000, rewardMultiplier = 1.80 },
    },
}

-- ============================================
-- Vehículos Disponibles
-- ============================================
Config.Vehicles = {
    boxville = {
        label = 'Boxville',
        model = 'boxville',
        price = 30000,
        cargoCapacity = 100,
        fuelConsumption = 1.2,
        speedRating = 3,
    },
    benson = {
        label = 'Benson',
        model = 'benson',
        price = 45000,
        cargoCapacity = 150,
        fuelConsumption = 1.5,
        speedRating = 3,
    },
    mule = {
        label = 'Mule',
        model = 'mule',
        price = 60000,
        cargoCapacity = 200,
        fuelConsumption = 1.8,
        speedRating = 2,
    },
    pounder = {
        label = 'Pounder',
        model = 'pounder',
        price = 120000,
        cargoCapacity = 500,
        fuelConsumption = 2.5,
        speedRating = 2,
    },
    hauler = {
        label = 'Hauler',
        model = 'hauler',
        price = 200000,
        cargoCapacity = 1000,
        fuelConsumption = 3.0,
        speedRating = 1,
    },
}

-- ============================================
-- Almacenes
-- ============================================
Config.Warehouses = {
    [1] = {
        label = 'Almacén del Puerto',
        coords = vector3(-1089.21, -2000.87, 13.16),
        capacity = 600,
        cost = 50000,
    },
    [2] = {
        label = 'Almacén La Mesa',
        coords = vector3(897.23, -1047.89, 32.82),
        capacity = 400,
        cost = 35000,
    },
    [3] = {
        label = 'Almacén Cypress Flats',
        coords = vector3(765.43, -1508.23, 29.29),
        capacity = 500,
        cost = 40000,
    },
    [4] = {
        label = 'Almacén Elysian Island',
        coords = vector3(-495.74, -2776.56, 6.0),
        capacity = 800,
        cost = 70000,
    },
}

-- ============================================
-- Tipos de Carga
-- ============================================
Config.CargoTypes = {
    general = {
        label = 'Carga General',
        icon = 'box',
        rewardMultiplier = 1.0,
        restrictions = {},
    },
    perishable = {
        label = 'Perecederos',
        icon = 'snowflake',
        rewardMultiplier = 1.3,
        restrictions = { timeLimited = true, maxMinutes = 15 },
    },
    fragile = {
        label = 'Frágil',
        icon = 'wine-glass',
        rewardMultiplier = 1.25,
        restrictions = { speedLimited = true, maxSpeed = 80.0 },
    },
    hazardous = {
        label = 'Peligrosa',
        icon = 'radiation',
        rewardMultiplier = 1.5,
        restrictions = { riskFactor = 0.15 },
    },
    luxury = {
        label = 'Lujo',
        icon = 'gem',
        rewardMultiplier = 2.0,
        restrictions = { highValue = true },
    },
}

-- ============================================
-- Territorios
-- ============================================
Config.Territories = {
    [1] = {
        name = 'Puerto de Los Santos',
        coords = vector3(-163.93, -2373.02, 5.0),
        radius = 600.0,
        demandLevel = 5,
        blipColor = 3,
    },
    [2] = {
        name = 'Zona Industrial La Mesa',
        coords = vector3(729.41, -1089.0, 22.0),
        radius = 400.0,
        demandLevel = 4,
        blipColor = 5,
    },
    [3] = {
        name = 'Distrito Comercial Vinewood',
        coords = vector3(325.0, 175.0, 103.0),
        radius = 500.0,
        demandLevel = 3,
        blipColor = 2,
    },
    [4] = {
        name = 'Aeropuerto Internacional',
        coords = vector3(-1037.0, -2963.0, 13.0),
        radius = 700.0,
        demandLevel = 5,
        blipColor = 46,
    },
    [5] = {
        name = 'Polígono Paleto Bay',
        coords = vector3(-219.0, 6208.0, 31.0),
        radius = 400.0,
        demandLevel = 2,
        blipColor = 25,
    },
    [6] = {
        name = 'Centro Logístico Sandy Shores',
        coords = vector3(1392.0, 3614.0, 34.0),
        radius = 450.0,
        demandLevel = 3,
        blipColor = 17,
    },
}

-- ============================================
-- Configuración de Contratos
-- ============================================
Config.ContractConfig = {
    minReward = 500,
    maxReward = 15000,
    generationInterval = 10,  -- minutos
    maxActiveContracts = 20,
    maxPlayerContracts = 3,
    failedReputationPenalty = 50,
    completedReputationGain = 25,
}

-- ============================================
-- Sede Principal (HQ)
-- ============================================
Config.LogisticsHQ = {
    coords = vector3(149.87, -3012.93, 5.9),
    heading = 270.0,
    blip = {
        sprite = 478,
        color = 26,
        scale = 0.8,
        label = 'Logística DiversidadRP',
    },
    npc = {
        model = 's_m_m_dockwork_01',
        coords = vector4(149.87, -3012.93, 5.9, 270.0),
        scenario = 'WORLD_HUMAN_CLIPBOARD',
    },
}

-- ============================================
-- Configuración de Reparación y Combustible
-- ============================================
Config.Maintenance = {
    repairCostPerPoint = 100,
    refuelCostPerPoint = 15,
    conditionDamagePerKm = 0.5,
    fuelConsumptionPerKm = 0.8,
    minConditionForDelivery = 20,
    minFuelForDelivery = 10,
}

-- ============================================
-- Configuración de Territorio
-- ============================================
Config.TerritoryConfig = {
    contestCost = 75000,
    contestDurationHours = 48,
    minReputationToContest = 500,
    ownerRewardBonus = 0.20,
    ownerExclusiveContracts = 2,
}

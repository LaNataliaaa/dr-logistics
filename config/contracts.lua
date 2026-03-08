Config.ContractTemplates = {
    -- 1
    {
        label = 'Entrega de Alimentos',
        cargoType = 'perishable',
        quantityRange = { min = 20, max = 80 },
        rewardRange = { min = 1000, max = 3500 },
        deadlineRange = { min = 10, max = 20 },
        pickupLocations = {
            vector3(-70.68, -1759.49, 29.53),
            vector3(28.67, -1339.43, 29.5),
            vector3(-1222.27, -894.78, 12.32),
        },
        deliveryLocations = {
            vector3(234.59, -23.66, 69.94),
            vector3(-1192.65, -772.99, 17.32),
            vector3(1136.68, -981.67, 46.42),
        },
    },
    -- 2
    {
        label = 'Transporte de Materiales de Construcción',
        cargoType = 'general',
        quantityRange = { min = 50, max = 200 },
        rewardRange = { min = 1500, max = 5000 },
        deadlineRange = { min = 15, max = 30 },
        pickupLocations = {
            vector3(697.25, -1088.15, 22.37),
            vector3(1071.22, -1975.62, 31.47),
        },
        deliveryLocations = {
            vector3(-432.41, -2178.29, 10.32),
            vector3(2683.12, 3264.94, 55.24),
            vector3(-349.58, 6065.62, 31.49),
        },
    },
    -- 3
    {
        label = 'Envío Urgente',
        cargoType = 'general',
        quantityRange = { min = 10, max = 40 },
        rewardRange = { min = 2000, max = 6000 },
        deadlineRange = { min = 5, max = 12 },
        pickupLocations = {
            vector3(149.87, -3012.93, 5.9),
            vector3(-1037.0, -2963.0, 13.0),
        },
        deliveryLocations = {
            vector3(-219.0, 6208.0, 31.0),
            vector3(1392.0, 3614.0, 34.0),
            vector3(2430.0, 4968.0, 46.0),
        },
    },
    -- 4
    {
        label = 'Carga Peligrosa',
        cargoType = 'hazardous',
        quantityRange = { min = 10, max = 50 },
        rewardRange = { min = 3000, max = 8000 },
        deadlineRange = { min = 15, max = 25 },
        pickupLocations = {
            vector3(2683.12, 3264.94, 55.24),
            vector3(1071.22, -1975.62, 31.47),
        },
        deliveryLocations = {
            vector3(-1037.0, -2963.0, 13.0),
            vector3(-163.93, -2373.02, 5.0),
        },
    },
    -- 5
    {
        label = 'Mudanza Residencial',
        cargoType = 'fragile',
        quantityRange = { min = 30, max = 100 },
        rewardRange = { min = 1200, max = 4000 },
        deadlineRange = { min = 15, max = 30 },
        pickupLocations = {
            vector3(-1906.3, -573.3, 11.6),
            vector3(-813.86, 178.58, 72.16),
            vector3(340.36, -1641.66, 32.51),
        },
        deliveryLocations = {
            vector3(-175.27, 497.84, 137.66),
            vector3(1272.37, -1714.19, 54.77),
            vector3(-1523.46, 116.24, 55.86),
        },
    },
    -- 6
    {
        label = 'Reparto de Electrónica',
        cargoType = 'fragile',
        quantityRange = { min = 15, max = 60 },
        rewardRange = { min = 2500, max = 7000 },
        deadlineRange = { min = 10, max = 20 },
        pickupLocations = {
            vector3(897.23, -1047.89, 32.82),
            vector3(-1089.21, -2000.87, 13.16),
        },
        deliveryLocations = {
            vector3(-628.0, -236.0, 38.05),
            vector3(127.69, -211.87, 54.56),
            vector3(-707.71, -904.19, 19.22),
        },
    },
    -- 7
    {
        label = 'Suministros Médicos',
        cargoType = 'perishable',
        quantityRange = { min = 10, max = 40 },
        rewardRange = { min = 2000, max = 5500 },
        deadlineRange = { min = 8, max = 15 },
        pickupLocations = {
            vector3(325.61, -584.67, 43.28),
            vector3(-449.75, -340.8, 34.5),
        },
        deliveryLocations = {
            vector3(356.17, -593.36, 28.79),
            vector3(1839.0, 3672.0, 34.28),
            vector3(-247.76, 6331.33, 32.43),
        },
    },
    -- 8
    {
        label = 'Distribución de Bebidas',
        cargoType = 'general',
        quantityRange = { min = 40, max = 150 },
        rewardRange = { min = 800, max = 3000 },
        deadlineRange = { min = 15, max = 25 },
        pickupLocations = {
            vector3(1243.54, -1625.43, 53.33),
            vector3(-1487.65, -378.19, 40.16),
        },
        deliveryLocations = {
            vector3(-561.76, 291.56, 82.18),
            vector3(234.59, -23.66, 69.94),
            vector3(-1281.81, -1116.83, 6.99),
        },
    },
    -- 9
    {
        label = 'Transporte de Joyas',
        cargoType = 'luxury',
        quantityRange = { min = 5, max = 20 },
        rewardRange = { min = 5000, max = 15000 },
        deadlineRange = { min = 10, max = 20 },
        pickupLocations = {
            vector3(-622.14, -229.84, 38.06),
            vector3(-228.65, -342.67, 30.13),
        },
        deliveryLocations = {
            vector3(-1370.63, -474.49, 33.16),
            vector3(-768.38, 312.49, 85.7),
            vector3(131.38, -1293.81, 29.27),
        },
    },
    -- 10
    {
        label = 'Envío de Ropa y Textiles',
        cargoType = 'general',
        quantityRange = { min = 30, max = 120 },
        rewardRange = { min = 700, max = 2500 },
        deadlineRange = { min = 15, max = 30 },
        pickupLocations = {
            vector3(712.0, -963.0, 30.4),
            vector3(127.8, -223.6, 54.56),
        },
        deliveryLocations = {
            vector3(-703.78, -152.26, 37.42),
            vector3(614.34, 2762.84, 42.09),
            vector3(1190.24, 2714.44, 38.22),
        },
    },
    -- 11
    {
        label = 'Carga de Combustible',
        cargoType = 'hazardous',
        quantityRange = { min = 20, max = 80 },
        rewardRange = { min = 3500, max = 9000 },
        deadlineRange = { min = 12, max = 22 },
        pickupLocations = {
            vector3(-1037.0, -2963.0, 13.0),
            vector3(264.65, -2434.29, 7.58),
        },
        deliveryLocations = {
            vector3(49.41, 2778.79, 58.1),
            vector3(2539.68, 2594.27, 37.95),
            vector3(175.97, 6602.24, 31.87),
        },
    },
    -- 12
    {
        label = 'Paquetería Express',
        cargoType = 'general',
        quantityRange = { min = 10, max = 50 },
        rewardRange = { min = 1000, max = 3000 },
        deadlineRange = { min = 8, max = 15 },
        pickupLocations = {
            vector3(149.87, -3012.93, 5.9),
            vector3(-1089.21, -2000.87, 13.16),
        },
        deliveryLocations = {
            vector3(-1819.63, 794.16, 138.09),
            vector3(2557.35, 382.47, 108.62),
            vector3(-282.78, -853.68, 31.72),
        },
    },
    -- 13
    {
        label = 'Transporte de Maquinaria',
        cargoType = 'general',
        quantityRange = { min = 80, max = 300 },
        rewardRange = { min = 3000, max = 8000 },
        deadlineRange = { min = 20, max = 40 },
        pickupLocations = {
            vector3(697.25, -1088.15, 22.37),
            vector3(-495.74, -2776.56, 6.0),
        },
        deliveryLocations = {
            vector3(2683.12, 3264.94, 55.24),
            vector3(-219.0, 6208.0, 31.0),
            vector3(1392.0, 3614.0, 34.0),
        },
    },
    -- 14
    {
        label = 'Obras de Arte',
        cargoType = 'luxury',
        quantityRange = { min = 3, max = 15 },
        rewardRange = { min = 7000, max = 15000 },
        deadlineRange = { min = 15, max = 25 },
        pickupLocations = {
            vector3(-432.98, 16.02, 46.21),
            vector3(-2199.75, 246.54, 174.6),
        },
        deliveryLocations = {
            vector3(-600.34, -1.14, 39.68),
            vector3(325.0, 175.0, 103.0),
        },
    },
    -- 15
    {
        label = 'Suministros para Restaurantes',
        cargoType = 'perishable',
        quantityRange = { min = 25, max = 90 },
        rewardRange = { min = 1200, max = 4000 },
        deadlineRange = { min = 10, max = 18 },
        pickupLocations = {
            vector3(-70.68, -1759.49, 29.53),
            vector3(-1222.27, -894.78, 12.32),
        },
        deliveryLocations = {
            vector3(-1196.32, -892.56, 13.98),
            vector3(-561.76, 291.56, 82.18),
            vector3(234.59, -23.66, 69.94),
            vector3(1136.68, -981.67, 46.42),
        },
    },
}

Config.ClientNames = {
    'Mercados Los Santos',
    'Constructora Del Valle',
    'Fleeca Logistics',
    'Vangelico Inc.',
    'Post OP Courier',
    'GoPostal Express',
    'Bean Machine Supply',
    'Burger Shot Corp.',
    'Cluckin Bell Dist.',
    'Up-n-Atom Shipping',
    'Globe Oil Transport',
    'LifeInvader Store',
    'Maze Bank Secure',
    'LTD Gasoline',
    'Xero Gas Supply',
    'Ron Alternates',
    'Binco Textiles',
    'Suburban Apparel',
    'Ponsonbys Luxury',
    'Grupo DiversidadRP',
}

-- ============================================
-- dr-logistics - Distribution & Logistics Network
-- DiversidadRP
-- ============================================

CREATE TABLE IF NOT EXISTS `dr_logistics_companies` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `owner_citizenid` VARCHAR(50) NOT NULL,
    `name` VARCHAR(100) NOT NULL,
    `level` INT DEFAULT 1,
    `reputation` INT DEFAULT 0,
    `money_vault` INT DEFAULT 0,
    `fleet_size` INT DEFAULT 0,
    `warehouse_capacity` INT DEFAULT 500,
    `territory_zone` VARCHAR(50) DEFAULT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY `uk_owner` (`owner_citizenid`),
    UNIQUE KEY `uk_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `dr_logistics_vehicles` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `company_id` INT NOT NULL,
    `model` VARCHAR(50) NOT NULL,
    `plate` VARCHAR(10) NOT NULL,
    `condition` INT DEFAULT 100,
    `fuel` INT DEFAULT 100,
    `cargo_capacity` INT DEFAULT 100,
    `is_available` TINYINT(1) DEFAULT 1,
    `purchased_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`company_id`) REFERENCES `dr_logistics_companies`(`id`) ON DELETE CASCADE,
    UNIQUE KEY `uk_plate` (`plate`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `dr_logistics_contracts` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `company_id` INT DEFAULT NULL,
    `client_name` VARCHAR(100) NOT NULL,
    `pickup_coords` TEXT NOT NULL,
    `delivery_coords` TEXT NOT NULL,
    `cargo_type` VARCHAR(50) NOT NULL,
    `cargo_quantity` INT NOT NULL,
    `reward` INT NOT NULL,
    `deadline_minutes` INT NOT NULL,
    `status` ENUM('pending','active','completed','failed') DEFAULT 'pending',
    `accepted_by_citizenid` VARCHAR(50) DEFAULT NULL,
    `started_at` TIMESTAMP NULL DEFAULT NULL,
    `completed_at` TIMESTAMP NULL DEFAULT NULL,
    FOREIGN KEY (`company_id`) REFERENCES `dr_logistics_companies`(`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `dr_logistics_warehouses` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `company_id` INT NOT NULL,
    `location_id` INT NOT NULL,
    `capacity` INT DEFAULT 500,
    `used_capacity` INT DEFAULT 0,
    `items` JSON DEFAULT NULL,
    FOREIGN KEY (`company_id`) REFERENCES `dr_logistics_companies`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `dr_logistics_routes` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `company_id` INT NOT NULL,
    `name` VARCHAR(100) NOT NULL,
    `waypoints` JSON NOT NULL,
    `distance` FLOAT DEFAULT 0,
    `estimated_time` INT DEFAULT 0,
    `efficiency_rating` FLOAT DEFAULT 0,
    FOREIGN KEY (`company_id`) REFERENCES `dr_logistics_companies`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `dr_logistics_territories` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `zone_name` VARCHAR(100) NOT NULL,
    `coords` TEXT NOT NULL,
    `radius` FLOAT DEFAULT 500.0,
    `owner_company_id` INT DEFAULT NULL,
    `contested` TINYINT(1) DEFAULT 0,
    `contest_expires` TIMESTAMP NULL DEFAULT NULL,
    FOREIGN KEY (`owner_company_id`) REFERENCES `dr_logistics_companies`(`id`) ON DELETE SET NULL,
    UNIQUE KEY `uk_zone` (`zone_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `dr_logistics_transactions` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `company_id` INT NOT NULL,
    `type` VARCHAR(50) NOT NULL,
    `amount` INT NOT NULL,
    `description` VARCHAR(255) DEFAULT NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (`company_id`) REFERENCES `dr_logistics_companies`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Seed territories
INSERT INTO `dr_logistics_territories` (`zone_name`, `coords`, `radius`) VALUES
('Puerto de Los Santos', '{"x": -163.93, "y": -2373.02, "z": 5.0}', 600.0),
('Zona Industrial La Mesa', '{"x": 729.41, "y": -1089.0, "z": 22.0}', 400.0),
('Distrito Comercial Vinewood', '{"x": 325.0, "y": 175.0, "z": 103.0}', 500.0),
('Aeropuerto Internacional', '{"x": -1037.0, "y": -2963.0, "z": 13.0}', 700.0),
('Polígono Paleto Bay', '{"x": -219.0, "y": 6208.0, "z": 31.0}', 400.0),
('Centro Logístico Sandy Shores', '{"x": 1392.0, "y": 3614.0, "z": 34.0}', 450.0);

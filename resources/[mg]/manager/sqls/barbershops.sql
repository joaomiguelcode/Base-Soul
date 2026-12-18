CREATE TABLE IF NOT EXISTS `menu_barbershops` (
  `id` int NOT NULL AUTO_INCREMENT,
  `x` decimal(10,2) NOT NULL,
  `y` decimal(10,2) NOT NULL,
  `z` decimal(10,2) NOT NULL,
  `name` varchar(80) DEFAULT NULL,
  `permission` varchar(80) DEFAULT NULL,
  `blip_enabled` tinyint(1) NOT NULL DEFAULT 1,
  `blip_sprite` int NOT NULL DEFAULT 71,
  `blip_color` int NOT NULL DEFAULT 13,
  `blip_scale` decimal(3,2) NOT NULL DEFAULT 0.40,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

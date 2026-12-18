CREATE TABLE IF NOT EXISTS `manager_blockroupa_rules` (
  `id` int NOT NULL AUTO_INCREMENT,
  `gender` enum('male','female','both') NOT NULL DEFAULT 'both',
  `slot` varchar(32) NOT NULL,
  `drawable` int NOT NULL,
  `display_name` varchar(128) DEFAULT NULL COMMENT 'Rótulo opcional (só Manager)',
  `permission` varchar(80) DEFAULT NULL,
  `ids` json DEFAULT NULL COMMENT 'Passports permitidos, ex: [1001,1897]',
  `enabled` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_enabled` (`enabled`),
  KEY `idx_slot_drawable` (`slot`,`drawable`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Opcional: popular regras legadas do blockclothing (resources/[Dev]/blockclothing/config.lua).
-- Rode depois do CREATE acima: source/import blockroupa_migrate_blockclothing.sql

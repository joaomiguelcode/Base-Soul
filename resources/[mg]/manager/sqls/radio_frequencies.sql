CREATE TABLE IF NOT EXISTS `radio_frequencies` (
  `frequency` int NOT NULL,
  `name` varchar(80) NOT NULL DEFAULT '',
  `permissions` json NOT NULL COMMENT '["Group1","Group2"]',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`frequency`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

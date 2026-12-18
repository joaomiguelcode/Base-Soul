CREATE TABLE IF NOT EXISTS `pending_items` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `passport` int(11) NOT NULL,
  `item_data` longtext NOT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_passport` (`passport`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

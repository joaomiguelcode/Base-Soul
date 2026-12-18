CREATE TABLE IF NOT EXISTS `festivalaleluia_gifts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `Passport` int(11) NOT NULL,
  `claimed_at` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `Passport` (`Passport`),
  KEY `idx_passport` (`Passport`)
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------
-- Servidor:                     127.0.0.1
-- Versão do servidor:           12.3.4-MariaDB - MariaDB Server
-- OS do Servidor:               Win64
-- HeidiSQL Versão:              12.23.0.7453
-- --------------------------------------------------------

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET NAMES utf8 */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;


-- Copiando estrutura do banco de dados para soul
CREATE DATABASE IF NOT EXISTS `soul` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;
USE `soul`;

-- Copiando estrutura para tabela soul.accounts
CREATE TABLE IF NOT EXISTS `accounts` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `whitelist` tinyint(1) NOT NULL DEFAULT 0,
  `chars` int(10) NOT NULL DEFAULT 1,
  `gems` int(20) NOT NULL DEFAULT 0,
  `priority` int(20) NOT NULL DEFAULT 0,
  `rolepass` int(20) NOT NULL DEFAULT 0,
  `premium` int(20) NOT NULL DEFAULT 0,
  `discord` varchar(50) NOT NULL DEFAULT '0',
  `license` varchar(50) NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `license` (`license`),
  KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.accounts: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.arena
CREATE TABLE IF NOT EXISTS `arena` (
  `user_id` int(11) DEFAULT NULL,
  `kills` int(11) DEFAULT 0,
  `deaths` int(11) DEFAULT 0,
  `mode` varchar(50) DEFAULT NULL,
  KEY `user_id` (`user_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- Copiando dados para a tabela soul.arena: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.bank_account_cryptos
CREATE TABLE IF NOT EXISTS `bank_account_cryptos` (
  `account_id` bigint(20) NOT NULL,
  `iso` char(3) NOT NULL,
  `balance` decimal(20,8) NOT NULL DEFAULT 0.00000000,
  PRIMARY KEY (`account_id`,`iso`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.bank_account_cryptos: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.bank_account_invites
CREATE TABLE IF NOT EXISTS `bank_account_invites` (
  `account_id` bigint(20) NOT NULL,
  `user_id` varchar(50) NOT NULL,
  `role` varchar(50) NOT NULL,
  `created_at` int(11) NOT NULL DEFAULT unix_timestamp(),
  PRIMARY KEY (`account_id`,`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.bank_account_invites: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.bank_account_members
CREATE TABLE IF NOT EXISTS `bank_account_members` (
  `user_id` varchar(50) NOT NULL,
  `account_id` bigint(20) NOT NULL,
  `role` varchar(50) NOT NULL,
  `created_at` int(11) NOT NULL DEFAULT unix_timestamp(),
  PRIMARY KEY (`user_id`,`account_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.bank_account_members: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.bank_accounts
CREATE TABLE IF NOT EXISTS `bank_accounts` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` varchar(50) DEFAULT NULL,
  `image_url` varchar(255) DEFAULT NULL,
  `is_business` tinyint(4) DEFAULT 0,
  `name` varchar(50) DEFAULT NULL,
  `balance` int(10) unsigned DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `user_id_index` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.bank_accounts: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.bank_charts
CREATE TABLE IF NOT EXISTS `bank_charts` (
  `day` int(11) NOT NULL,
  `account_id` bigint(20) NOT NULL,
  `balance` int(10) unsigned NOT NULL DEFAULT 0,
  PRIMARY KEY (`day`,`account_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.bank_charts: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.bank_fines
CREATE TABLE IF NOT EXISTS `bank_fines` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` varchar(50) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `amount` int(10) unsigned NOT NULL,
  `metadata` text DEFAULT NULL,
  `paid_at` int(11) DEFAULT NULL,
  `expires_at` int(11) DEFAULT NULL,
  `interest` int(10) unsigned DEFAULT NULL,
  `created_at` int(11) NOT NULL DEFAULT unix_timestamp(),
  PRIMARY KEY (`id`),
  KEY `user_id_index` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.bank_fines: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.bank_investments
CREATE TABLE IF NOT EXISTS `bank_investments` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `account_id` bigint(20) NOT NULL,
  `code` varchar(255) DEFAULT NULL,
  `amount` bigint(20) unsigned DEFAULT NULL,
  `revenue` bigint(20) unsigned DEFAULT 0,
  `yield_at` int(10) unsigned DEFAULT NULL,
  `created_at` int(10) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `account_id` (`account_id`,`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.bank_investments: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.bank_pix_keys
CREATE TABLE IF NOT EXISTS `bank_pix_keys` (
  `account_id` bigint(20) DEFAULT NULL,
  `key` varchar(50) NOT NULL,
  `created_at` int(11) NOT NULL DEFAULT unix_timestamp(),
  PRIMARY KEY (`key`),
  KEY `account_id_index` (`account_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.bank_pix_keys: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.bank_transactions
CREATE TABLE IF NOT EXISTS `bank_transactions` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `payer_id` bigint(20) NOT NULL,
  `payee_id` bigint(20) NOT NULL,
  `type` varchar(50) NOT NULL,
  `amount` int(10) unsigned NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `author` varchar(255) NOT NULL,
  `created_at` int(11) NOT NULL DEFAULT unix_timestamp(),
  PRIMARY KEY (`id`),
  KEY `payer_id_index` (`payer_id`),
  KEY `payee_id_index` (`payee_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.bank_transactions: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.banneds
CREATE TABLE IF NOT EXISTS `banneds` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `license` varchar(50) DEFAULT NULL,
  `reason` varchar(255) DEFAULT 'NÃ£o informado',
  `time` int(11) DEFAULT -1,
  `tokens` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `id` (`id`),
  KEY `license` (`license`),
  CONSTRAINT `q_banneds_chk_2` CHECK (json_valid(`tokens`))
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci ROW_FORMAT=DYNAMIC;

-- Copiando dados para a tabela soul.banneds: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.battlepass
CREATE TABLE IF NOT EXISTS `battlepass` (
  `Passport` int(11) NOT NULL DEFAULT 0,
  `Battlepass` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  PRIMARY KEY (`Passport`) USING BTREE,
  KEY `Index 2` (`Passport`) USING BTREE,
  CONSTRAINT `Battlepass` CHECK (json_valid(`Battlepass`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.battlepass: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.blocklist
CREATE TABLE IF NOT EXISTS `blocklist` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `Passport` int(11) DEFAULT NULL,
  `Time` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `Index 1` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.blocklist: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.booster
CREATE TABLE IF NOT EXISTS `booster` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `Passport` int(11) DEFAULT NULL,
  `booster_since` varchar(50) DEFAULT NULL,
  `booster_vehicle` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `Index 1` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.booster: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.calladmin_stats
CREATE TABLE IF NOT EXISTS `calladmin_stats` (
  `id_staff` varchar(20) NOT NULL,
  `quantity` int(11) DEFAULT 0,
  PRIMARY KEY (`id_staff`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.calladmin_stats: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.carnival_highscores
CREATE TABLE IF NOT EXISTS `carnival_highscores` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `player_identifier` varchar(128) NOT NULL,
  `player_name` varchar(128) NOT NULL,
  `game_identifier` varchar(64) NOT NULL,
  `score` int(11) NOT NULL DEFAULT 0,
  `difficulty` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.carnival_highscores: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.centralcart_scheduler
CREATE TABLE IF NOT EXISTS `centralcart_scheduler` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` varchar(255) NOT NULL,
  `command` varchar(255) NOT NULL,
  `params` text DEFAULT NULL,
  `execute_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.centralcart_scheduler: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.cerberus_bans
CREATE TABLE IF NOT EXISTS `cerberus_bans` (
  `id` int(10) NOT NULL AUTO_INCREMENT,
  `license` varchar(50) DEFAULT NULL,
  `reason` varchar(255) DEFAULT 'Não informado',
  `time` int(10) DEFAULT -1,
  `identys` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  KEY `id` (`id`) USING BTREE,
  KEY `license` (`license`) USING BTREE,
  CONSTRAINT `cerberus_bans_chk_2` CHECK (json_valid(`identys`))
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci ROW_FORMAT=DYNAMIC;

-- Copiando dados para a tabela soul.cerberus_bans: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.cerberus_identys
CREATE TABLE IF NOT EXISTS `cerberus_identys` (
  `id` int(10) NOT NULL AUTO_INCREMENT,
  `license` text NOT NULL,
  `identys` longtext NOT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  KEY `license` (`license`(768)) USING BTREE,
  KEY `id` (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.cerberus_identys: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.characters
CREATE TABLE IF NOT EXISTS `characters` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `license` varchar(50) DEFAULT NULL,
  `phone` varchar(10) DEFAULT NULL,
  `name` varchar(50) DEFAULT 'Individuo',
  `name2` varchar(50) DEFAULT 'Indigente',
  `sex` varchar(1) NOT NULL DEFAULT 'M',
  `bank` int(20) NOT NULL DEFAULT 5000,
  `garages` int(11) DEFAULT 5,
  `blood` int(1) NOT NULL DEFAULT 1,
  `fines` int(20) NOT NULL DEFAULT 0,
  `prison` int(11) NOT NULL DEFAULT 0,
  `deleted` int(1) NOT NULL DEFAULT 0,
  `paypal` int(11) DEFAULT 0,
  `age` int(11) NOT NULL DEFAULT 20,
  `played_time` int(11) NOT NULL DEFAULT 0,
  `lastlogin` int(11) DEFAULT 0,
  `linked_image` varchar(250) CHARACTER SET latin1 COLLATE latin1_swedish_ci NOT NULL DEFAULT '',
  `rewards` varchar(50) CHARACTER SET latin1 COLLATE latin1_swedish_ci DEFAULT '[]',
  `crypto` text DEFAULT NULL,
  `iban` text DEFAULT NULL,
  `phone_number` varchar(250) DEFAULT NULL,
  `boosterCar` varchar(255) DEFAULT NULL,
  `boosterSince` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `license` (`license`),
  KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.characters: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.chests
CREATE TABLE IF NOT EXISTS `chests` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `Name` varchar(50) NOT NULL,
  `Weight` int(10) NOT NULL DEFAULT 500,
  `Slots` int(20) NOT NULL DEFAULT 50,
  `Permission` varchar(50) NOT NULL DEFAULT 'Admin',
  `Premium` int(20) NOT NULL DEFAULT 0,
  `Bank` int(20) NOT NULL DEFAULT 0,
  `Logs` tinyint(1) NOT NULL DEFAULT 0,
  `Level` int(1) DEFAULT 1,
  PRIMARY KEY (`id`),
  KEY `id` (`id`),
  KEY `Index 3` (`Name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.chests: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.crafting_production_slots
CREATE TABLE IF NOT EXISTS `crafting_production_slots` (
  `crafting_id` varchar(100) NOT NULL,
  `org_group` varchar(100) NOT NULL,
  `extra_slots` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`crafting_id`,`org_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.crafting_production_slots: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.crafting_time_upgrades
CREATE TABLE IF NOT EXISTS `crafting_time_upgrades` (
  `crafting_id` varchar(100) NOT NULL,
  `org_group` varchar(100) NOT NULL,
  `upgrade_level` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`crafting_id`,`org_group`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.crafting_time_upgrades: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.dnc_collections_badge
CREATE TABLE IF NOT EXISTS `dnc_collections_badge` (
  `user_id` int(10) unsigned NOT NULL,
  `item_key` varchar(64) DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Copiando dados para a tabela soul.dnc_collections_badge: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.dnc_collections_catalog
CREATE TABLE IF NOT EXISTS `dnc_collections_catalog` (
  `item_key` varchar(64) NOT NULL,
  `name` varchar(80) NOT NULL,
  `series` varchar(80) NOT NULL,
  `rarity` varchar(32) NOT NULL,
  `type` enum('collection','badge') NOT NULL,
  `prop` varchar(80) DEFAULT NULL,
  `icon` varchar(120) DEFAULT NULL,
  `tradable` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`item_key`),
  KEY `idx_series` (`series`),
  KEY `idx_rarity` (`rarity`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Copiando dados para a tabela soul.dnc_collections_catalog: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.dnc_collections_locks
CREATE TABLE IF NOT EXISTS `dnc_collections_locks` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `trade_id` bigint(20) unsigned NOT NULL,
  `user_id` int(10) unsigned NOT NULL,
  `item_key` varchar(64) NOT NULL,
  `qty_locked` int(10) unsigned NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_trade` (`trade_id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_item_key` (`item_key`),
  CONSTRAINT `fk_locks_trade` FOREIGN KEY (`trade_id`) REFERENCES `dnc_collections_trades` (`trade_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Copiando dados para a tabela soul.dnc_collections_locks: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.dnc_collections_ownership
CREATE TABLE IF NOT EXISTS `dnc_collections_ownership` (
  `user_id` int(10) unsigned NOT NULL,
  `item_key` varchar(64) NOT NULL,
  `qty` int(10) unsigned NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`user_id`,`item_key`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_item_key` (`item_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Copiando dados para a tabela soul.dnc_collections_ownership: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.dnc_collections_trades
CREATE TABLE IF NOT EXISTS `dnc_collections_trades` (
  `trade_id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `initiator_id` int(10) unsigned NOT NULL,
  `target_id` int(10) unsigned NOT NULL,
  `state` enum('pending','accepted','cancelled','expired') NOT NULL DEFAULT 'pending',
  `initiator_offer` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`initiator_offer`)),
  `target_offer` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`target_offer`)),
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`trade_id`),
  KEY `idx_state` (`state`),
  KEY `idx_initiator` (`initiator_id`),
  KEY `idx_target` (`target_id`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Copiando dados para a tabela soul.dnc_collections_trades: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.dope_bennys
CREATE TABLE IF NOT EXISTS `dope_bennys` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `loc` varchar(255) DEFAULT NULL,
  `perm` varchar(255) DEFAULT NULL,
  `distance` float DEFAULT NULL,
  `marker` tinyint(1) DEFAULT NULL,
  `block` varchar(255) DEFAULT NULL,
  `carroceria` varchar(255) DEFAULT NULL,
  `carroceria2` varchar(255) DEFAULT NULL,
  `carroceria3` varchar(255) DEFAULT NULL,
  `carroceria4` varchar(255) DEFAULT NULL,
  `motor` varchar(255) DEFAULT NULL,
  `rodas` varchar(255) DEFAULT NULL,
  `elevador` varchar(255) DEFAULT NULL,
  `reparo` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- Copiando dados para a tabela soul.dope_bennys: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.ds_homes
CREATE TABLE IF NOT EXISTS `ds_homes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `name` text DEFAULT NULL,
  `building_name` text DEFAULT NULL,
  `apartment_number` int(11) DEFAULT NULL,
  `furniture` text DEFAULT NULL,
  `chest` text DEFAULT NULL,
  `residents` text DEFAULT NULL,
  `iptu` int(11) DEFAULT NULL,
  `chest_storage_upgrade` int(11) DEFAULT 0,
  `has_garage` tinyint(1) DEFAULT 0,
  `garage_position` text DEFAULT NULL,
  `interior` text DEFAULT NULL,
  `max_residents` int(11) DEFAULT NULL,
  `wardrobe_slots` int(11) DEFAULT NULL,
  `is_rented` tinyint(1) DEFAULT 0,
  `rental_id` int(11) DEFAULT NULL,
  `is_financed` tinyint(1) DEFAULT 0,
  `financing_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_building_apartment` (`building_name`(255),`apartment_number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.ds_homes: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.ds_homes_favorites
CREATE TABLE IF NOT EXISTS `ds_homes_favorites` (
  `user_id` int(11) NOT NULL,
  `home_name` varchar(255) NOT NULL,
  PRIMARY KEY (`user_id`,`home_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.ds_homes_favorites: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.ds_homes_financing
CREATE TABLE IF NOT EXISTS `ds_homes_financing` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `home_name` varchar(255) NOT NULL,
  `building_name` varchar(255) DEFAULT NULL,
  `total_price` int(11) NOT NULL,
  `down_payment` int(11) NOT NULL,
  `financed_amount` int(11) NOT NULL,
  `interest_rate` decimal(5,2) NOT NULL,
  `total_installments` int(11) NOT NULL,
  `paid_installments` int(11) NOT NULL DEFAULT 0,
  `installment_value` int(11) NOT NULL,
  `next_payment_due` int(11) NOT NULL,
  `missed_payments` int(11) NOT NULL DEFAULT 0,
  `status` varchar(20) NOT NULL DEFAULT 'active',
  `created_at` int(11) NOT NULL,
  `completed_at` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_user_financing` (`user_id`),
  KEY `idx_financing_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.ds_homes_financing: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.ds_homes_furniture
CREATE TABLE IF NOT EXISTS `ds_homes_furniture` (
  `user_id` int(11) NOT NULL,
  `furniture` text DEFAULT NULL,
  PRIMARY KEY (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.ds_homes_furniture: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.ds_homes_furniture_custom
CREATE TABLE IF NOT EXISTS `ds_homes_furniture_custom` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `prop` varchar(255) NOT NULL,
  `category` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `price` int(11) NOT NULL DEFAULT 0,
  `image` text DEFAULT NULL,
  `stock` int(11) NOT NULL DEFAULT 0,
  `unlimited_stock` tinyint(1) NOT NULL DEFAULT 0,
  `created_by` int(11) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_custom_prop` (`prop`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.ds_homes_furniture_custom: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.ds_homes_furniture_disabled
CREATE TABLE IF NOT EXISTS `ds_homes_furniture_disabled` (
  `furniture_id` int(11) NOT NULL,
  `disabled_by` int(11) DEFAULT NULL,
  `disabled_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`furniture_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.ds_homes_furniture_disabled: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.ds_homes_furniture_overrides
CREATE TABLE IF NOT EXISTS `ds_homes_furniture_overrides` (
  `furniture_id` int(11) NOT NULL,
  `name` varchar(255) DEFAULT NULL,
  `category` varchar(255) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `price` int(11) DEFAULT NULL,
  `image` text DEFAULT NULL,
  `stock` int(11) DEFAULT NULL,
  `unlimited_stock` tinyint(1) DEFAULT NULL,
  PRIMARY KEY (`furniture_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.ds_homes_furniture_overrides: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.ds_homes_furniture_stock
CREATE TABLE IF NOT EXISTS `ds_homes_furniture_stock` (
  `furniture_id` int(11) NOT NULL,
  `current_stock` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`furniture_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.ds_homes_furniture_stock: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.ds_homes_marketplace
CREATE TABLE IF NOT EXISTS `ds_homes_marketplace` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `furniture_prop` text NOT NULL,
  `price` int(11) NOT NULL,
  `created_at` int(11) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.ds_homes_marketplace: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.ds_homes_migrations
CREATE TABLE IF NOT EXISTS `ds_homes_migrations` (
  `name` varchar(255) NOT NULL,
  `executed_at` int(11) NOT NULL,
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.ds_homes_migrations: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.ds_homes_notifications
CREATE TABLE IF NOT EXISTS `ds_homes_notifications` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `type` varchar(50) NOT NULL,
  `message` text NOT NULL,
  `data` text DEFAULT NULL,
  `read_at` int(11) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_user_notifications` (`user_id`,`read_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.ds_homes_notifications: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.ds_homes_outfits
CREATE TABLE IF NOT EXISTS `ds_homes_outfits` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `home_name` varchar(255) NOT NULL,
  `name` varchar(100) NOT NULL DEFAULT 'Outfit',
  `ped_data` text NOT NULL,
  `created_at` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_user_home_outfits` (`user_id`,`home_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.ds_homes_outfits: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.ds_homes_rentals
CREATE TABLE IF NOT EXISTS `ds_homes_rentals` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `home_id` int(11) NOT NULL,
  `owner_id` int(11) NOT NULL,
  `tenant_id` int(11) DEFAULT NULL,
  `rent_price` int(11) NOT NULL,
  `rent_duration_days` int(11) NOT NULL DEFAULT 7,
  `next_payment_due` int(11) DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'available',
  `created_at` int(11) NOT NULL,
  `ended_at` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_home_rental` (`home_id`),
  KEY `idx_tenant` (`tenant_id`),
  KEY `idx_owner_rentals` (`owner_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.ds_homes_rentals: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.ds_homes_sales_balance
CREATE TABLE IF NOT EXISTS `ds_homes_sales_balance` (
  `user_id` int(11) NOT NULL,
  `balance` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.ds_homes_sales_balance: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.entitydata
CREATE TABLE IF NOT EXISTS `entitydata` (
  `dkey` varchar(100) NOT NULL,
  `dvalue` longtext DEFAULT NULL,
  PRIMARY KEY (`dkey`),
  KEY `dkey` (`dkey`),
  KEY `Index 3` (`dvalue`(768))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.entitydata: ~125 rows (aproximadamente)
REPLACE INTO `entitydata` (`dkey`, `dvalue`) VALUES
	('7737346', '{}'),
	('Chest:Cinesoul', '{}'),
	('Chest:Juridico', '{}'),
	('Chest:Minichefs', '{}'),
	('Chest:Paradise', '{}'),
	('Chest:Uwucafe', '{}'),
	('Chest:Vanilla', '{}'),
	('last_random_shop_MercadoDrogas', '{}'),
	('Manager:Juridico', '{}'),
	('P-2', '{}'),
	('Permissions:Admin', '{}'),
	('Permissions:Altocomando', '{}'),
	('Permissions:APH', '{}'),
	('Permissions:Arma01', '{}'),
	('Permissions:Arma02', '{}'),
	('Permissions:Arma03', '{}'),
	('Permissions:Arma04', '{}'),
	('Permissions:Arma05', '{}'),
	('Permissions:Bakeshop', '{}'),
	('Permissions:Bombeiro', '{}'),
	('Permissions:Boost', '{}'),
	('Permissions:Booster', '{}'),
	('Permissions:Cam', '{}'),
	('Permissions:Capivara', '{}'),
	('Permissions:Cinesoul', '{}'),
	('Permissions:Cirurgia', '{}'),
	('Permissions:Clubinho', '{}'),
	('Permissions:COE', '{}'),
	('Permissions:Contrabando01', '{}'),
	('Permissions:Contrabando02', '{}'),
	('Permissions:Contrabando03', '{}'),
	('Permissions:Contrabando04', '{}'),
	('Permissions:Contrabando05', '{}'),
	('Permissions:Contrabando06', '{}'),
	('Permissions:Cupula', '{}'),
	('Permissions:Desmanche01', '{}'),
	('Permissions:Desmanche02', '{}'),
	('Permissions:Diamante', '{}'),
	('Permissions:DIP', '{}'),
	('Permissions:DoadorMec', '{}'),
	('Permissions:Droga01', '{}'),
	('Permissions:Droga02', '{}'),
	('Permissions:Droga03', '{}'),
	('Permissions:Droga04', '{}'),
	('Permissions:Droga05', '{}'),
	('Permissions:Escolinha', '{}'),
	('Permissions:Esmeralda', '{}'),
	('Permissions:GOT', '{}'),
	('Permissions:GRA', '{}'),
	('Permissions:GRR', '{}'),
	('Permissions:Hpi01', '{}'),
	('Permissions:Jornal', '{}'),
	('Permissions:Juridico', '{}'),
	('Permissions:Lavagem01', '{}'),
	('Permissions:Lavagem02', '{}'),
	('Permissions:Lavagem03', '{}'),
	('Permissions:Lavagem04', '{}'),
	('Permissions:Mechanic01', '{}'),
	('Permissions:Mechanic02', '{}'),
	('Permissions:Minichefs', '{}'),
	('Permissions:Muni04', '{}'),
	('Permissions:Muni05', '{}'),
	('Permissions:Obstetra', '{}'),
	('Permissions:Ouro', '{}'),
	('Permissions:Paradise', '{}'),
	('Permissions:Paramedic01', '{}'),
	('Permissions:Paramedic02', '{}'),
	('Permissions:Platina', '{}'),
	('Permissions:Police', '{}'),
	('Permissions:Prata', '{}'),
	('Permissions:preacesso', '{}'),
	('Permissions:ROCAM', '{}'),
	('Permissions:Rubi', '{}'),
	('Permissions:Som', '{}'),
	('Permissions:Soul', '{}'),
	('Permissions:UICR', '{}'),
	('Permissions:Uwucafe', '{}'),
	('Permissions:Vanilla', '{}'),
	('Permissions:Verificado', '{}'),
	('Trunkchest:113:tiptruck', '{}'),
	('Trunkchest:113:UPACESSPRE', '{}'),
	('Trunkchest:116:UPACESSPRE', '{}'),
	('Trunkchest:119:UPACESSPRE', '{}'),
	('Trunkchest:121:UPSOULBOOSTER', '{}'),
	('Trunkchest:129:tiptruck', '{}'),
	('Trunkchest:153:UPACESSPRE', '{}'),
	('Trunkchest:153:UPSOULBOOSTER', '{}'),
	('Trunkchest:159:UPACESSPRE', '{}'),
	('Trunkchest:163:UPACESSPRE', '{}'),
	('Trunkchest:164:g800', '{}'),
	('Trunkchest:172:UPACESSPRE', '{}'),
	('Trunkchest:176:UPACESSPRE', '{}'),
	('Trunkchest:177:UPACESSPRE', '{}'),
	('Trunkchest:177:UPSOULBOOSTER', '{}'),
	('Trunkchest:185:tiptruck', '{}'),
	('Trunkchest:185:UPACESSPRE', '{}'),
	('Trunkchest:187:UPjett', '{}'),
	('Trunkchest:194:UPACESSPRE', '{}'),
	('Trunkchest:198:tiptruck', '{}'),
	('Trunkchest:201:UPSOULBOOSTER', '{}'),
	('Trunkchest:204:UPSOULBOOSTER', '{}'),
	('Trunkchest:206:UPACESSPRE', '{}'),
	('Trunkchest:208:m340', '{}'),
	('Trunkchest:227:UPSOULBOOSTER', '{}'),
	('Trunkchest:239:dinghy3', '{}'),
	('Trunkchest:239:taipan', '{}'),
	('Trunkchest:289:UPSOULBOOSTER', '{}'),
	('Trunkchest:290:UPSOULBOOSTER', '{}'),
	('Trunkchest:301:tiptruck', '{}'),
	('Trunkchest:308:tiptruck', '{}'),
	('Trunkchest:328:UPSOULBOOSTER', '{}'),
	('Trunkchest:32:UPACESSPRE', '{}'),
	('Trunkchest:362:UPSOULBOOSTER', '{}'),
	('Trunkchest:398:tiptruck', '{}'),
	('Trunkchest:399:g800', '{}'),
	('Trunkchest:403:tiptruck', '{}'),
	('Trunkchest:406:tiptruck', '{}'),
	('Trunkchest:409:UPSOULBOOSTER', '{}'),
	('Trunkchest:425:tiptruck', '{}'),
	('Trunkchest:437:UPSOULBOOSTER', '{}'),
	('Trunkchest:483:e34r', '{}'),
	('Trunkchest:483:rabanera', '{}'),
	('Trunkchest:489:lancerisx', '{}'),
	('Trunkchest:554:UPSOULBOOSTER', '{}'),
	('Trunkchest:862:tiptruck', '{}');

-- Copiando estrutura para tabela soul.festivalaleluia_gifts
CREATE TABLE IF NOT EXISTS `festivalaleluia_gifts` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `Passport` int(11) NOT NULL,
  `claimed_at` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `Passport` (`Passport`),
  KEY `idx_passport` (`Passport`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.festivalaleluia_gifts: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_hospital_appointments
CREATE TABLE IF NOT EXISTS `heyy_hospital_appointments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` varchar(50) NOT NULL COMMENT 'Quem foi consultado. Esse campo Ã© um texto para ter compatibilidade com outras bases, como QB-Core',
  `medic_id` varchar(50) NOT NULL COMMENT 'MÃ©dico que fez a consulta. Esse campo Ã© um texto para ter compatibilidade com outras bases, como QB-Core',
  `department` varchar(50) NOT NULL,
  `prescription` varchar(50) DEFAULT NULL,
  `reason` varchar(250) NOT NULL,
  `description` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_hospital_appointments: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_hospital_avatars
CREATE TABLE IF NOT EXISTS `heyy_hospital_avatars` (
  `user_id` int(11) NOT NULL,
  `url` text NOT NULL,
  PRIMARY KEY (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_hospital_avatars: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_hospital_departments
CREATE TABLE IF NOT EXISTS `heyy_hospital_departments` (
  `department` varchar(50) NOT NULL,
  `balance` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`department`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_hospital_departments: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_hospital_duty
CREATE TABLE IF NOT EXISTS `heyy_hospital_duty` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` varchar(50) NOT NULL,
  `started_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `closed_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_hospital_duty: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_hospital_exams
CREATE TABLE IF NOT EXISTS `heyy_hospital_exams` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` varchar(50) NOT NULL COMMENT 'Quem foi examinado. Esse campo Ã© um texto para ter compatibilidade com outras bases, como QB-Core',
  `medic_id` varchar(50) NOT NULL COMMENT 'MÃ©dico que fez o exame. Esse campo Ã© um texto para ter compatibilidade com outras bases, como QB-Core',
  `department` varchar(50) NOT NULL,
  `name` varchar(250) NOT NULL,
  `description` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_hospital_exams: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_hospital_pharmacy_stock
CREATE TABLE IF NOT EXISTS `heyy_hospital_pharmacy_stock` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `department` varchar(50) NOT NULL,
  `item` varchar(50) NOT NULL,
  `amount` int(11) NOT NULL DEFAULT 0,
  `price` int(11) NOT NULL DEFAULT 0,
  `visible` tinyint(4) NOT NULL DEFAULT 1,
  PRIMARY KEY (`department`,`item`) USING BTREE,
  UNIQUE KEY `id` (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_hospital_pharmacy_stock: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_hospital_plasters
CREATE TABLE IF NOT EXISTS `heyy_hospital_plasters` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` varchar(50) NOT NULL,
  `medic_id` varchar(50) NOT NULL,
  `department` varchar(50) NOT NULL,
  `duration` int(11) NOT NULL,
  `body_parts` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `description` text NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE,
  CONSTRAINT `body_parts` CHECK (json_valid(`body_parts`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_hospital_plasters: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_hospital_plasters_time
CREATE TABLE IF NOT EXISTS `heyy_hospital_plasters_time` (
  `user_id` varchar(50) NOT NULL,
  `remaing_time` int(11) NOT NULL,
  PRIMARY KEY (`user_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_hospital_plasters_time: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_hospital_playerdata
CREATE TABLE IF NOT EXISTS `heyy_hospital_playerdata` (
  `user_id` int(11) NOT NULL,
  `key` varchar(50) NOT NULL,
  `value` text NOT NULL,
  PRIMARY KEY (`user_id`,`key`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_hospital_playerdata: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_hospital_schedules
CREATE TABLE IF NOT EXISTS `heyy_hospital_schedules` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` varchar(50) NOT NULL COMMENT 'Quem irÃ¡ ser atendido no agendamento. Esse campo Ã© um texto para ter compatibilidade com outras bases, como QB-Core',
  `medic_id` varchar(50) NOT NULL COMMENT 'MÃ©dico atenderÃ¡ o paciente no agendamento. Esse campo Ã© um texto para ter compatibilidade com outras bases, como QB-Core',
  `author_id` varchar(50) NOT NULL COMMENT 'Quem agendou a consulta. Esse campo Ã© um texto para ter compatibilidade com outras bases, como QB-Core',
  `department` varchar(50) NOT NULL,
  `reason` varchar(250) NOT NULL,
  `description` text NOT NULL,
  `status` enum('PENDING','DONE','CANCELLED','NOT_ATTENDED') NOT NULL DEFAULT 'PENDING',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `scheduled_to` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_hospital_schedules: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_hospital_settings
CREATE TABLE IF NOT EXISTS `heyy_hospital_settings` (
  `user_id` varchar(50) NOT NULL,
  `settings` text NOT NULL,
  PRIMARY KEY (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_hospital_settings: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_hospital_transactions
CREATE TABLE IF NOT EXISTS `heyy_hospital_transactions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `department` varchar(50) NOT NULL,
  `user_id` varchar(15) NOT NULL,
  `type` varchar(20) NOT NULL,
  `amount` int(11) NOT NULL,
  `description` varchar(50) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_hospital_transactions: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_hospital_warnings
CREATE TABLE IF NOT EXISTS `heyy_hospital_warnings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `content` text NOT NULL,
  `author_id` varchar(50) NOT NULL,
  `department` varchar(50) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_hospital_warnings: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_houses_bookmarks
CREATE TABLE IF NOT EXISTS `heyy_houses_bookmarks` (
  `userID` int(11) NOT NULL,
  `label` varchar(50) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_houses_bookmarks: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_houses_presets
CREATE TABLE IF NOT EXISTS `heyy_houses_presets` (
  `userID` int(11) NOT NULL,
  `name` varchar(50) CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL,
  `clothes` longtext CHARACTER SET utf8mb3 COLLATE utf8mb3_general_ci NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_houses_presets: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_houses_propertys
CREATE TABLE IF NOT EXISTS `heyy_houses_propertys` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `label` varchar(50) NOT NULL,
  `internalID` int(11) DEFAULT NULL,
  `interior` varchar(50) NOT NULL,
  `interiorColor` varchar(50) NOT NULL,
  `userID` int(11) NOT NULL,
  `expiresAt` timestamp NOT NULL DEFAULT current_timestamp(),
  `chestLevel` int(11) NOT NULL DEFAULT 1,
  `permissions` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL,
  `unlocked` tinyint(4) NOT NULL DEFAULT 0,
  `garageCoords` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`garageCoords`)),
  `garageIdentifier` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  CONSTRAINT `permissions` CHECK (json_valid(`permissions`))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_houses_propertys: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_houses_settings
CREATE TABLE IF NOT EXISTS `heyy_houses_settings` (
  `userID` int(11) NOT NULL,
  `settings` text NOT NULL,
  PRIMARY KEY (`userID`) USING BTREE,
  UNIQUE KEY `userID` (`userID`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_houses_settings: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_mdt_avatars
CREATE TABLE IF NOT EXISTS `heyy_mdt_avatars` (
  `userID` varchar(11) NOT NULL,
  `url` text DEFAULT NULL,
  PRIMARY KEY (`userID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_mdt_avatars: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_mdt_duty
CREATE TABLE IF NOT EXISTS `heyy_mdt_duty` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `userID` varchar(11) NOT NULL,
  `startedAt` timestamp NOT NULL DEFAULT current_timestamp(),
  `closedAt` timestamp NULL DEFAULT NULL,
  `open` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `id` (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_mdt_duty: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_mdt_history
CREATE TABLE IF NOT EXISTS `heyy_mdt_history` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `officerID` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`officerID`)),
  `suspectID` varchar(11) NOT NULL,
  `arrestTime` int(11) NOT NULL DEFAULT 0,
  `finesValue` int(11) NOT NULL DEFAULT 0,
  `infractions` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`infractions`)),
  `incidentId` int(11) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `appliedAt` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `id` (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_mdt_history: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_mdt_incidents
CREATE TABLE IF NOT EXISTS `heyy_mdt_incidents` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `officerID` varchar(11) NOT NULL,
  `requesterIDs` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`requesterIDs`)),
  `suspectIDs` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`suspectIDs`)),
  `title` text NOT NULL,
  `description` text NOT NULL,
  `createdAt` timestamp NOT NULL DEFAULT current_timestamp(),
  `updatedAt` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `closedAt` timestamp NULL DEFAULT NULL,
  `open` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE KEY `id` (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_mdt_incidents: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_mdt_migrations
CREATE TABLE IF NOT EXISTS `heyy_mdt_migrations` (
  `version` int(11) NOT NULL,
  `name` varchar(50) NOT NULL,
  `changes_made` int(11) NOT NULL DEFAULT 0,
  `executed_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_mdt_migrations: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_mdt_settings
CREATE TABLE IF NOT EXISTS `heyy_mdt_settings` (
  `userID` varchar(11) NOT NULL,
  `settings` text NOT NULL,
  PRIMARY KEY (`userID`) USING BTREE,
  UNIQUE KEY `userID` (`userID`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_mdt_settings: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_mdt_wanted
CREATE TABLE IF NOT EXISTS `heyy_mdt_wanted` (
  `userID` varchar(11) NOT NULL,
  `officerID` varchar(11) NOT NULL,
  `reason` text NOT NULL,
  `startedAt` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`userID`) USING BTREE,
  UNIQUE KEY `userID` (`userID`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_mdt_wanted: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_mdt_wanted_vehicles
CREATE TABLE IF NOT EXISTS `heyy_mdt_wanted_vehicles` (
  `ownerID` varchar(11) NOT NULL,
  `model` varchar(50) NOT NULL,
  `plate` varchar(15) NOT NULL,
  `officerID` varchar(11) NOT NULL,
  `reason` text NOT NULL,
  `startedAt` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_mdt_wanted_vehicles: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.heyy_mdt_warnings
CREATE TABLE IF NOT EXISTS `heyy_mdt_warnings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `authorID` varchar(11) NOT NULL,
  `department` varchar(50) NOT NULL DEFAULT 'DEFAULT',
  `message` text NOT NULL,
  `deleted` tinyint(4) NOT NULL DEFAULT 0,
  `createdAt` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.heyy_mdt_warnings: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.hypee_corridas
CREATE TABLE IF NOT EXISTS `hypee_corridas` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `nome` text DEFAULT NULL,
  `iniciar` text DEFAULT NULL,
  `posicoes` text DEFAULT NULL,
  `checkpoints` text DEFAULT NULL,
  `configuracao` text DEFAULT NULL,
  `ranking` text DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.hypee_corridas: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.hypee_corridas_apelidos
CREATE TABLE IF NOT EXISTS `hypee_corridas_apelidos` (
  `user_id` int(11) NOT NULL,
  `apelido` text DEFAULT NULL,
  PRIMARY KEY (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.hypee_corridas_apelidos: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.ifood_restaurant_employees
CREATE TABLE IF NOT EXISTS `ifood_restaurant_employees` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `restaurant_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `role` enum('owner','manager','employee') NOT NULL DEFAULT 'employee',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `restaurant_user` (`restaurant_id`,`user_id`),
  KEY `restaurant_id` (`restaurant_id`),
  KEY `user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Copiando dados para a tabela soul.ifood_restaurant_employees: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.ifood_totem_logs
CREATE TABLE IF NOT EXISTS `ifood_totem_logs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `restaurant_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `action` enum('deposit','withdraw','purchase') NOT NULL,
  `quantity` int(11) NOT NULL DEFAULT 0,
  `notes` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `restaurant_id` (`restaurant_id`),
  KEY `product_id` (`product_id`),
  KEY `action` (`action`),
  KEY `created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Copiando dados para a tabela soul.ifood_totem_logs: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.ifood_totem_stock
CREATE TABLE IF NOT EXISTS `ifood_totem_stock` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `restaurant_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL DEFAULT 0,
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `restaurant_product` (`restaurant_id`,`product_id`),
  KEY `restaurant_id` (`restaurant_id`),
  KEY `product_id` (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Copiando dados para a tabela soul.ifood_totem_stock: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.insidebots_requests
CREATE TABLE IF NOT EXISTS `insidebots_requests` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `command` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.insidebots_requests: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.lucky_coins
CREATE TABLE IF NOT EXISTS `lucky_coins` (
  `player_id` varchar(64) NOT NULL,
  `coins` int(11) DEFAULT NULL,
  PRIMARY KEY (`player_id`) USING BTREE,
  KEY `player_id` (`player_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.lucky_coins: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.lucky_inventory
CREATE TABLE IF NOT EXISTS `lucky_inventory` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `player_id` varchar(64) NOT NULL,
  `config_id` int(11) DEFAULT NULL,
  `is_rescued` tinyint(1) DEFAULT 0,
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`) USING BTREE,
  KEY `player_id` (`player_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.lucky_inventory: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.lucky_marketplace
CREATE TABLE IF NOT EXISTS `lucky_marketplace` (
  `player_id` varchar(64) NOT NULL,
  `item_id` int(11) DEFAULT NULL,
  `price` int(11) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  KEY `player_Id` (`player_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.lucky_marketplace: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.manager_atms
CREATE TABLE IF NOT EXISTS `manager_atms` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `x` float NOT NULL DEFAULT 0,
  `y` float NOT NULL DEFAULT 0,
  `z` float NOT NULL DEFAULT 0,
  `name` varchar(80) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.manager_atms: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.manager_blockroupa_rules
CREATE TABLE IF NOT EXISTS `manager_blockroupa_rules` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `gender` enum('male','female','both') NOT NULL DEFAULT 'both',
  `slot` varchar(32) NOT NULL,
  `drawable` int(11) NOT NULL,
  `display_name` varchar(128) DEFAULT NULL COMMENT 'Rótulo opcional (só Manager)',
  `permission` varchar(80) DEFAULT NULL,
  `ids` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT 'Passports permitidos, ex: [1001,1897]' CHECK (json_valid(`ids`)),
  `enabled` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_enabled` (`enabled`),
  KEY `idx_slot_drawable` (`slot`,`drawable`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.manager_blockroupa_rules: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.menu_barbershops
CREATE TABLE IF NOT EXISTS `menu_barbershops` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `x` decimal(10,2) NOT NULL,
  `y` decimal(10,2) NOT NULL,
  `z` decimal(10,2) NOT NULL,
  `name` varchar(80) DEFAULT NULL,
  `permission` varchar(80) DEFAULT NULL,
  `blip_enabled` tinyint(1) NOT NULL DEFAULT 1,
  `blip_sprite` int(11) NOT NULL DEFAULT 71,
  `blip_color` int(11) NOT NULL DEFAULT 13,
  `blip_scale` decimal(3,2) NOT NULL DEFAULT 0.40,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.menu_barbershops: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.menu_chest
CREATE TABLE IF NOT EXISTS `menu_chest` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `coords` text NOT NULL,
  `weight` int(11) NOT NULL DEFAULT 100,
  `perm` varchar(100) DEFAULT '',
  `level` int(11) DEFAULT 1,
  `mode` varchar(50) DEFAULT '2',
  `webhook` text DEFAULT '',
  `webhook_lider` text DEFAULT '',
  `id_permission` text DEFAULT '[]',
  `perm_lider` varchar(100) DEFAULT NULL,
  `level_lider` int(11) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Copiando dados para a tabela soul.menu_chest: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.menu_crafting
CREATE TABLE IF NOT EXISTS `menu_crafting` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `coords` text NOT NULL,
  `perm` varchar(100) DEFAULT '',
  `level` int(11) DEFAULT 1,
  `webhook` text DEFAULT '',
  `recipes` longtext DEFAULT '{}',
  `id_permission` text DEFAULT '[]',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Copiando dados para a tabela soul.menu_crafting: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.menu_garages
CREATE TABLE IF NOT EXISTS `menu_garages` (
  `id` varchar(20) NOT NULL,
  `coords` text NOT NULL,
  `spawns` text NOT NULL,
  `name` varchar(100) NOT NULL DEFAULT 'Garage',
  `payment` tinyint(1) DEFAULT 0,
  `level` int(11) DEFAULT 1,
  `perm` varchar(100) DEFAULT '',
  `vehicles` text DEFAULT '[]',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Copiando dados para a tabela soul.menu_garages: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.menu_routes
CREATE TABLE IF NOT EXISTS `menu_routes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `coords` text NOT NULL,
  `perm` varchar(100) DEFAULT '',
  `level` int(11) DEFAULT 1,
  `collect_min` int(11) DEFAULT 25,
  `collect_max` int(11) DEFAULT 30,
  `delivery_item` text DEFAULT '[]',
  `sub_routes` text DEFAULT '["geral","sandy","paleto","norte"]',
  `webhook` text DEFAULT '',
  `is_drug_route` tinyint(1) DEFAULT 0,
  `drug_items` text DEFAULT '[]',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `id_permission` text DEFAULT '[]',
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Copiando dados para a tabela soul.menu_routes: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.menu_skinshops
CREATE TABLE IF NOT EXISTS `menu_skinshops` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `x` decimal(10,2) NOT NULL,
  `y` decimal(10,2) NOT NULL,
  `z` decimal(10,2) NOT NULL,
  `name` varchar(80) DEFAULT NULL,
  `permission` varchar(80) DEFAULT NULL,
  `blip_enabled` tinyint(1) NOT NULL DEFAULT 1,
  `blip_sprite` int(11) NOT NULL DEFAULT 73,
  `blip_color` int(11) NOT NULL DEFAULT 13,
  `blip_scale` decimal(3,2) NOT NULL DEFAULT 0.40,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.menu_skinshops: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.menu_tattooshops
CREATE TABLE IF NOT EXISTS `menu_tattooshops` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `x` decimal(10,2) NOT NULL,
  `y` decimal(10,2) NOT NULL,
  `z` decimal(10,2) NOT NULL,
  `name` varchar(80) DEFAULT NULL,
  `permission` varchar(80) DEFAULT NULL,
  `blip_enabled` tinyint(1) NOT NULL DEFAULT 1,
  `blip_sprite` int(11) NOT NULL DEFAULT 75,
  `blip_color` int(11) NOT NULL DEFAULT 13,
  `blip_scale` decimal(3,2) NOT NULL DEFAULT 0.40,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.menu_tattooshops: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.ox_doorlock
CREATE TABLE IF NOT EXISTS `ox_doorlock` (
  `id` int(11) unsigned NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL,
  `data` longtext NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.ox_doorlock: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.painel_avisos
CREATE TABLE IF NOT EXISTS `painel_avisos` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `org` varchar(64) NOT NULL,
  `title` varchar(80) NOT NULL,
  `text` varchar(500) NOT NULL,
  `author_name` varchar(128) NOT NULL,
  `passport` int(11) NOT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_org_created` (`org`,`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.painel_avisos: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.painel_extract
CREATE TABLE IF NOT EXISTS `painel_extract` (
  `org` varchar(50) DEFAULT NULL,
  `name` varchar(50) DEFAULT NULL,
  `passport` int(11) DEFAULT NULL,
  `action` varchar(50) DEFAULT NULL,
  `amount` int(11) DEFAULT NULL,
  `date` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.painel_extract: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.painel_orgs
CREATE TABLE IF NOT EXISTS `painel_orgs` (
  `org` varchar(50) NOT NULL,
  `value` int(3) DEFAULT 70,
  `bank` int(11) DEFAULT 0,
  PRIMARY KEY (`org`) USING BTREE,
  UNIQUE KEY `idx_painel_orgs_org` (`org`),
  KEY `Index 2` (`org`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.painel_orgs: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.painel_players_peak
CREATE TABLE IF NOT EXISTS `painel_players_peak` (
  `id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `org` varchar(64) NOT NULL,
  `players` smallint(5) unsigned NOT NULL DEFAULT 0,
  `recorded_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_org_recorded_at` (`org`,`recorded_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Copiando dados para a tabela soul.painel_players_peak: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.painel_uniform_pieces
CREATE TABLE IF NOT EXISTS `painel_uniform_pieces` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `uniform_id` int(11) NOT NULL,
  `type` varchar(32) NOT NULL,
  `drawable` int(11) NOT NULL DEFAULT 0,
  `texture` int(11) NOT NULL DEFAULT 0,
  `drawable_female` int(11) DEFAULT 0,
  `texture_female` int(11) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_uniform` (`uniform_id`),
  CONSTRAINT `fk_uniform_pieces_uniform` FOREIGN KEY (`uniform_id`) REFERENCES `painel_uniforms` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.painel_uniform_pieces: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.painel_uniforms
CREATE TABLE IF NOT EXISTS `painel_uniforms` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `org` varchar(64) NOT NULL,
  `name` varchar(80) NOT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_org` (`org`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.painel_uniforms: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.pd_history
CREATE TABLE IF NOT EXISTS `pd_history` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `passport` int(11) NOT NULL,
  `admin_passport` int(11) NOT NULL,
  `inventory_data` text DEFAULT NULL,
  `bank_amount` int(11) DEFAULT 0,
  `vehicles_data` text DEFAULT NULL,
  `additional_data` text DEFAULT NULL,
  `pd_pending` tinyint(1) DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_passport` (`passport`),
  KEY `idx_created_at` (`created_at`),
  KEY `idx_pd_pending` (`pd_pending`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Copiando dados para a tabela soul.pd_history: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.pending_items
CREATE TABLE IF NOT EXISTS `pending_items` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `passport` int(11) NOT NULL,
  `item_data` longtext NOT NULL,
  `reason` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_passport` (`passport`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.pending_items: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.playerdata
CREATE TABLE IF NOT EXISTS `playerdata` (
  `Passport` int(11) NOT NULL,
  `dkey` varchar(100) NOT NULL,
  `dvalue` longtext DEFAULT NULL,
  PRIMARY KEY (`Passport`,`dkey`),
  KEY `Passport` (`Passport`),
  KEY `dkey` (`dkey`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.playerdata: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.playerspet
CREATE TABLE IF NOT EXISTS `playerspet` (
  `user_id` int(11) NOT NULL,
  `petName` varchar(50) NOT NULL,
  `hash` varchar(50) NOT NULL,
  `breed` varchar(50) NOT NULL,
  `size` varchar(50) NOT NULL,
  `strength` int(11) NOT NULL,
  `obedience` int(11) NOT NULL,
  `intelligence` int(11) NOT NULL,
  `colors` varchar(50) NOT NULL,
  `leash` varchar(50) NOT NULL,
  `type` varchar(50) NOT NULL,
  KEY `user_id` (`user_id`) USING BTREE,
  KEY `petName` (`petName`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- Copiando dados para a tabela soul.playerspet: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.police_action_members
CREATE TABLE IF NOT EXISTS `police_action_members` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `action_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `status` varchar(50) NOT NULL DEFAULT 'candidate',
  `responsibility` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `police_action_members_ibfk_1` (`action_id`),
  KEY `idx_pam_user_status_action` (`user_id`,`status`,`action_id`),
  CONSTRAINT `police_action_members_ibfk_1` FOREIGN KEY (`action_id`) REFERENCES `police_actions` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.police_action_members: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.police_actions
CREATE TABLE IF NOT EXISTS `police_actions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `radio` varchar(50) NOT NULL,
  `member_limit` int(11) NOT NULL,
  `status` varchar(50) NOT NULL DEFAULT 'pending',
  `result` varchar(10) DEFAULT NULL,
  `created_by` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_pa_created_by` (`created_by`),
  KEY `idx_pa_status_result` (`status`,`result`),
  KEY `idx_pa_created_at` (`created_at`),
  KEY `idx_pa_name_status` (`name`,`status`,`result`,`created_at`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.police_actions: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.punicoes
CREATE TABLE IF NOT EXISTS `punicoes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `passport` int(11) NOT NULL,
  `tipo` tinyint(4) NOT NULL,
  `applied_at` int(11) NOT NULL,
  `expires_at` int(11) NOT NULL,
  `admin` int(11) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_passport` (`passport`),
  KEY `idx_expires_at` (`expires_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;

-- Copiando dados para a tabela soul.punicoes: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.races
CREATE TABLE IF NOT EXISTS `races` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `creator_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `category` varchar(50) NOT NULL,
  `max_players` int(11) DEFAULT 8,
  `laps` int(11) DEFAULT 1,
  `reward_amount` int(11) DEFAULT 5000,
  `reward_type` enum('clean','dirty') DEFAULT 'clean',
  `start_position` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`start_position`)),
  `start_positions` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`start_positions`)),
  `status` enum('waiting','starting','active','finished','cancelled') DEFAULT 'waiting',
  `checkpoints` text DEFAULT NULL,
  `time_limit` int(11) DEFAULT NULL COMMENT 'Tempo limite em segundos para corridas time_attack/explosive',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_creator_id` (`creator_id`),
  KEY `idx_status` (`status`),
  KEY `idx_category` (`category`),
  KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Copiando dados para a tabela soul.races: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.races_history
CREATE TABLE IF NOT EXISTS `races_history` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `race_number` int(11) DEFAULT NULL COMMENT 'Número sequencial da corrida por usuário',
  `race_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `race_name` varchar(255) NOT NULL,
  `category` varchar(50) NOT NULL,
  `position` int(11) NOT NULL,
  `total_players` int(11) NOT NULL,
  `time` float NOT NULL,
  `prize` int(11) DEFAULT 0,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_race_id` (`race_id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_category` (`category`),
  KEY `idx_position` (`position`),
  KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Copiando dados para a tabela soul.races_history: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.races_participants
CREATE TABLE IF NOT EXISTS `races_participants` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `race_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `position` int(11) DEFAULT NULL,
  `time` float DEFAULT NULL,
  `prize` int(11) DEFAULT 0,
  `joined_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `race_user` (`race_id`,`user_id`),
  KEY `idx_race_id` (`race_id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_position` (`position`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Copiando dados para a tabela soul.races_participants: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.races_player_profiles
CREATE TABLE IF NOT EXISTS `races_player_profiles` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `avatar` text DEFAULT '',
  `banner` varchar(50) DEFAULT 'default',
  `total_races` int(11) DEFAULT 0,
  `wins` int(11) DEFAULT 0,
  `podiums` int(11) DEFAULT 0,
  `total_distance` float DEFAULT 0,
  `best_lap_time` float DEFAULT 0,
  `favorite_category` varchar(50) DEFAULT '',
  `rank` varchar(50) DEFAULT 'Iniciante',
  `rank_icon` varchar(10) DEFAULT '?',
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id` (`user_id`),
  KEY `idx_rank` (`rank`),
  KEY `idx_total_races` (`total_races`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Copiando dados para a tabela soul.races_player_profiles: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.radio_frequencies
CREATE TABLE IF NOT EXISTS `radio_frequencies` (
  `frequency` int(11) NOT NULL,
  `name` varchar(80) NOT NULL DEFAULT '',
  `permissions` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL COMMENT '["Group1","Group2"]' CHECK (json_valid(`permissions`)),
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`frequency`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.radio_frequencies: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.relationship
CREATE TABLE IF NOT EXISTS `relationship` (
  `Passport` int(11) NOT NULL,
  `status` int(11) NOT NULL DEFAULT 0,
  `OtherPassport` int(11) NOT NULL,
  PRIMARY KEY (`Passport`) USING BTREE,
  KEY `Index 2` (`Passport`,`OtherPassport`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.relationship: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.skins
CREATE TABLE IF NOT EXISTS `skins` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `skin_name` varchar(255) DEFAULT 'Sem_Nome',
  `skin_id` int(11) DEFAULT 0,
  `skin_response` varchar(50) DEFAULT '0',
  `skin_size` varchar(50) DEFAULT '0',
  `skin_register` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  KEY `Index 1` (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.skins: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.skins_markets
CREATE TABLE IF NOT EXISTS `skins_markets` (
  `id` int(11) unsigned NOT NULL AUTO_INCREMENT,
  `min_discount` int(11) unsigned NOT NULL,
  `max_discount` int(11) unsigned NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `expires_at` datetime NOT NULL,
  PRIMARY KEY (`id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- Copiando dados para a tabela soul.skins_markets: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.skins_players
CREATE TABLE IF NOT EXISTS `skins_players` (
  `player_id` varchar(64) NOT NULL,
  `skin_id` varchar(64) NOT NULL,
  `owned_at` datetime NOT NULL DEFAULT current_timestamp(),
  `expires_at` datetime DEFAULT NULL,
  PRIMARY KEY (`player_id`,`skin_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- Copiando dados para a tabela soul.skins_players: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.skins_players_markets
CREATE TABLE IF NOT EXISTS `skins_players_markets` (
  `player_id` varchar(64) NOT NULL,
  `market_id` int(11) unsigned NOT NULL,
  `offers` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`player_id`) USING BTREE,
  KEY `FK_skins_players_markets_skins_markets` (`market_id`) USING BTREE,
  CONSTRAINT `FK_skins_players_markets_skins_markets` FOREIGN KEY (`market_id`) REFERENCES `skins_markets` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `offers` CHECK (json_valid(`offers`))
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- Copiando dados para a tabela soul.skins_players_markets: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_bank_invoices
CREATE TABLE IF NOT EXISTS `smartphone_bank_invoices` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `payee_id` int(11) NOT NULL,
  `payer_id` int(11) NOT NULL,
  `reason` varchar(255) NOT NULL DEFAULT '',
  `value` int(11) NOT NULL,
  `paid` tinyint(4) NOT NULL DEFAULT 0,
  `created_at` int(11) NOT NULL,
  `updated_at` int(11) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_bank_invoices: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_bank_statements
CREATE TABLE IF NOT EXISTS `smartphone_bank_statements` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `amount` int(11) NOT NULL,
  `description` varchar(512) NOT NULL,
  `created_at` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `user_id_index` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_bank_statements: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_blocks
CREATE TABLE IF NOT EXISTS `smartphone_blocks` (
  `user_id` int(11) NOT NULL,
  `phone` varchar(32) NOT NULL,
  PRIMARY KEY (`user_id`,`phone`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_blocks: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_calls
CREATE TABLE IF NOT EXISTS `smartphone_calls` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `initiator` varchar(50) NOT NULL,
  `target` varchar(50) NOT NULL,
  `duration` int(11) NOT NULL DEFAULT 0,
  `status` varchar(255) NOT NULL,
  `video` tinyint(4) NOT NULL DEFAULT 0,
  `anonymous` tinyint(4) NOT NULL DEFAULT 0,
  `created_at` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `initiator_index` (`initiator`),
  KEY `target_index` (`target`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_calls: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_casino
CREATE TABLE IF NOT EXISTS `smartphone_casino` (
  `user_id` int(11) NOT NULL,
  `balance` bigint(20) NOT NULL DEFAULT 0,
  `double` bigint(20) NOT NULL DEFAULT 0,
  `crash` bigint(20) NOT NULL DEFAULT 0,
  `mine` bigint(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_casino: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_contacts
CREATE TABLE IF NOT EXISTS `smartphone_contacts` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `owner` varchar(50) NOT NULL,
  `phone` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `owner_index` (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_contacts: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_gallery
CREATE TABLE IF NOT EXISTS `smartphone_gallery` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `folder` varchar(255) NOT NULL DEFAULT '/',
  `url` varchar(255) NOT NULL,
  `created_at` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `user_id_index` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_gallery: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_ifood_orders
CREATE TABLE IF NOT EXISTS `smartphone_ifood_orders` (
  `id` varchar(10) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `worker_id` int(11) DEFAULT NULL,
  `store_id` int(11) DEFAULT NULL,
  `total` int(11) DEFAULT NULL,
  `fee` int(11) DEFAULT NULL,
  `rate` tinyint(4) DEFAULT 0,
  `created_at` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_ifood_orders: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_instagram
CREATE TABLE IF NOT EXISTS `smartphone_instagram` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) DEFAULT NULL,
  `username` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `bio` varchar(255) NOT NULL,
  `avatarURL` varchar(255) DEFAULT NULL,
  `verified` tinyint(4) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `user_id_index` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_instagram: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_instagram_followers
CREATE TABLE IF NOT EXISTS `smartphone_instagram_followers` (
  `follower_id` bigint(20) NOT NULL,
  `profile_id` bigint(20) NOT NULL,
  PRIMARY KEY (`follower_id`,`profile_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_instagram_followers: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_instagram_likes
CREATE TABLE IF NOT EXISTS `smartphone_instagram_likes` (
  `post_id` bigint(20) NOT NULL,
  `profile_id` bigint(20) NOT NULL,
  PRIMARY KEY (`post_id`,`profile_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_instagram_likes: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_instagram_messages
CREATE TABLE IF NOT EXISTS `smartphone_instagram_messages` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `channel_id` varchar(36) NOT NULL,
  `sender` int(11) NOT NULL,
  `target` int(11) NOT NULL,
  `post_id` int(11) DEFAULT NULL,
  `image` varchar(512) DEFAULT NULL,
  `location` varchar(255) DEFAULT NULL,
  `content` varchar(500) DEFAULT NULL,
  `created_at` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `channel_id_index` (`channel_id`),
  KEY `sender_index` (`sender`),
  KEY `target_index` (`target`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_instagram_messages: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_instagram_notifications
CREATE TABLE IF NOT EXISTS `smartphone_instagram_notifications` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `profile_id` int(11) NOT NULL,
  `author_id` int(11) NOT NULL,
  `content` varchar(512) NOT NULL,
  `saw` tinyint(4) NOT NULL DEFAULT 0,
  `created_at` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `profile_id_index` (`profile_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_instagram_notifications: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_instagram_posts
CREATE TABLE IF NOT EXISTS `smartphone_instagram_posts` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `profile_id` bigint(20) NOT NULL,
  `post_id` bigint(20) DEFAULT NULL,
  `image` varchar(255) DEFAULT NULL,
  `content` varchar(255) DEFAULT NULL,
  `created_at` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `profile_id_index` (`profile_id`),
  KEY `post_id_index` (`post_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_instagram_posts: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_lottery
CREATE TABLE IF NOT EXISTS `smartphone_lottery` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `type` varchar(255) NOT NULL,
  `sequence` int(11) NOT NULL,
  `prize` int(10) unsigned NOT NULL,
  `revenue` bigint(20) NOT NULL DEFAULT 0,
  `outcome` varchar(255) DEFAULT NULL,
  `draw_at` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `type` (`type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_lottery: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_lottery_bets
CREATE TABLE IF NOT EXISTS `smartphone_lottery_bets` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `game_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `amount` int(11) NOT NULL,
  `reward` int(11) NOT NULL DEFAULT 0,
  `status` varchar(255) NOT NULL DEFAULT 'PENDING',
  `choices` varchar(8096) NOT NULL,
  `created_at` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `game_id` (`game_id`),
  KEY `user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_lottery_bets: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_olx
CREATE TABLE IF NOT EXISTS `smartphone_olx` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `title` varchar(255) NOT NULL,
  `category` varchar(255) NOT NULL,
  `price` int(11) NOT NULL,
  `description` varchar(1024) NOT NULL,
  `images` varchar(1024) NOT NULL,
  `created_at` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `user_id_index` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_olx: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_paypal_transactions
CREATE TABLE IF NOT EXISTS `smartphone_paypal_transactions` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) NOT NULL,
  `target` bigint(20) NOT NULL,
  `type` varchar(255) NOT NULL DEFAULT 'payment',
  `description` varchar(255) DEFAULT NULL,
  `value` bigint(20) NOT NULL,
  `created_at` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `user_id_index` (`user_id`),
  KEY `target_index` (`target`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_paypal_transactions: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_tinder
CREATE TABLE IF NOT EXISTS `smartphone_tinder` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `image` varchar(255) NOT NULL,
  `bio` varchar(1024) NOT NULL,
  `age` tinyint(4) NOT NULL,
  `gender` varchar(50) NOT NULL,
  `show_gender` tinyint(4) NOT NULL,
  `tags` varchar(255) NOT NULL,
  `show_tags` tinyint(4) NOT NULL,
  `target` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `user_id_index` (`user_id`),
  KEY `gender_index` (`gender`),
  KEY `target_index` (`target`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_tinder: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_tinder_messages
CREATE TABLE IF NOT EXISTS `smartphone_tinder_messages` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `sender` int(11) NOT NULL,
  `target` int(11) NOT NULL,
  `content` varchar(255) NOT NULL,
  `liked` tinyint(4) NOT NULL DEFAULT 0,
  `created_at` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sender_index` (`sender`),
  KEY `target_index` (`target`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_tinder_messages: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_tinder_rating
CREATE TABLE IF NOT EXISTS `smartphone_tinder_rating` (
  `profile_id` int(11) NOT NULL,
  `rated_id` int(11) NOT NULL,
  `rating` tinyint(4) NOT NULL DEFAULT 0,
  PRIMARY KEY (`profile_id`,`rated_id`),
  KEY `profile_id_index` (`profile_id`),
  KEY `rated_id_index` (`rated_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_tinder_rating: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_tor_messages
CREATE TABLE IF NOT EXISTS `smartphone_tor_messages` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `channel` varchar(24) NOT NULL DEFAULT 'geral',
  `sender` varchar(50) NOT NULL,
  `image` varchar(512) DEFAULT NULL,
  `location` varchar(255) DEFAULT NULL,
  `content` varchar(500) DEFAULT NULL,
  `created_at` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `channel_index` (`channel`),
  KEY `sender_index` (`sender`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_tor_messages: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_tor_payments
CREATE TABLE IF NOT EXISTS `smartphone_tor_payments` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `sender` bigint(20) NOT NULL,
  `target` bigint(20) NOT NULL,
  `amount` int(11) NOT NULL,
  `created_at` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sender_index` (`sender`),
  KEY `target_index` (`target`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_tor_payments: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_twitter_followers
CREATE TABLE IF NOT EXISTS `smartphone_twitter_followers` (
  `follower_id` bigint(20) NOT NULL,
  `profile_id` bigint(20) NOT NULL,
  PRIMARY KEY (`follower_id`,`profile_id`),
  KEY `profile_id_index` (`profile_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_twitter_followers: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_twitter_likes
CREATE TABLE IF NOT EXISTS `smartphone_twitter_likes` (
  `tweet_id` bigint(20) NOT NULL,
  `profile_id` bigint(20) NOT NULL,
  PRIMARY KEY (`tweet_id`,`profile_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_twitter_likes: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_twitter_profiles
CREATE TABLE IF NOT EXISTS `smartphone_twitter_profiles` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `username` varchar(255) NOT NULL,
  `avatarURL` varchar(255) NOT NULL,
  `bannerURL` varchar(255) NOT NULL,
  `bio` varchar(255) DEFAULT NULL,
  `verified` tinyint(4) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `user_id_index` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_twitter_profiles: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_twitter_tweets
CREATE TABLE IF NOT EXISTS `smartphone_twitter_tweets` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `profile_id` int(11) NOT NULL,
  `tweet_id` bigint(20) DEFAULT NULL,
  `content` varchar(280) DEFAULT NULL,
  `image` varchar(255) DEFAULT NULL,
  `created_at` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `profile_id_index` (`profile_id`),
  KEY `tweet_id_index` (`tweet_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_twitter_tweets: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_uber_trips
CREATE TABLE IF NOT EXISTS `smartphone_uber_trips` (
  `id` varchar(10) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `driver_id` int(11) DEFAULT NULL,
  `total` int(11) DEFAULT NULL,
  `from` varchar(255) DEFAULT NULL,
  `to` varchar(255) DEFAULT NULL,
  `user_rate` tinyint(4) DEFAULT 0,
  `driver_rate` tinyint(4) DEFAULT 0,
  `created_at` int(11) DEFAULT NULL,
  `finished_at` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_uber_trips: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_weazel
CREATE TABLE IF NOT EXISTS `smartphone_weazel` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `author` varchar(255) NOT NULL,
  `tag` varchar(255) NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` varchar(4096) NOT NULL,
  `imageURL` varchar(255) DEFAULT NULL,
  `videoURL` varchar(255) DEFAULT NULL,
  `views` int(11) NOT NULL DEFAULT 0,
  `created_at` int(11) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_weazel: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_whatsapp
CREATE TABLE IF NOT EXISTS `smartphone_whatsapp` (
  `owner` varchar(32) NOT NULL,
  `avatarURL` varchar(255) DEFAULT NULL,
  `read_receipts` tinyint(4) NOT NULL DEFAULT 1,
  PRIMARY KEY (`owner`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_whatsapp: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_whatsapp_channels
CREATE TABLE IF NOT EXISTS `smartphone_whatsapp_channels` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `sender` varchar(50) NOT NULL,
  `target` varchar(50) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sender_index` (`sender`),
  KEY `target_index` (`target`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_whatsapp_channels: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_whatsapp_groups
CREATE TABLE IF NOT EXISTS `smartphone_whatsapp_groups` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `avatarURL` varchar(255) NOT NULL,
  `owner` varchar(255) NOT NULL,
  `members` varchar(1200) NOT NULL,
  `created_at` bigint(20) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_whatsapp_groups: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.smartphone_whatsapp_messages
CREATE TABLE IF NOT EXISTS `smartphone_whatsapp_messages` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `channel_id` bigint(20) unsigned NOT NULL,
  `sender` varchar(50) NOT NULL,
  `image` varchar(512) DEFAULT NULL,
  `location` varchar(255) DEFAULT NULL,
  `content` varchar(500) DEFAULT NULL,
  `deleted_by` varchar(255) DEFAULT NULL,
  `readed` tinyint(4) NOT NULL DEFAULT 0,
  `saw_at` bigint(20) NOT NULL DEFAULT 0,
  `created_at` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `sender_index` (`sender`),
  KEY `channel_id_index` (`channel_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.smartphone_whatsapp_messages: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.snt_jobs
CREATE TABLE IF NOT EXISTS `snt_jobs` (
  `characterId` int(11) NOT NULL,
  `currentExp` bigint(255) DEFAULT 0,
  `currentLvl` int(11) DEFAULT 0,
  `claimedRewards` longtext DEFAULT '{}',
  `workedHours` float DEFAULT NULL,
  `rewardsResetTime` bigint(255) DEFAULT 0,
  PRIMARY KEY (`characterId`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.snt_jobs: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.snt_totems_balances
CREATE TABLE IF NOT EXISTS `snt_totems_balances` (
  `id` varchar(255) DEFAULT NULL,
  `balance` int(11) DEFAULT NULL,
  `count` int(11) DEFAULT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.snt_totems_balances: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.snt_totems_items
CREATE TABLE IF NOT EXISTS `snt_totems_items` (
  `id` varchar(50) DEFAULT NULL,
  `items` longtext DEFAULT NULL,
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.snt_totems_items: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.taxs
CREATE TABLE IF NOT EXISTS `taxs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `Passport` int(10) NOT NULL DEFAULT 0,
  `Name` varchar(50) NOT NULL,
  `Date` varchar(50) NOT NULL,
  `Hour` varchar(50) NOT NULL,
  `Value` int(11) NOT NULL,
  `Message` longtext DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `Passport` (`Passport`),
  KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.taxs: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.telagem
CREATE TABLE IF NOT EXISTS `telagem` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `Passport` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`) USING BTREE,
  KEY `Index 2` (`Passport`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.telagem: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.tokens
CREATE TABLE IF NOT EXISTS `tokens` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `license` text NOT NULL,
  `tokens` longtext NOT NULL,
  PRIMARY KEY (`id`),
  KEY `license` (`license`(768)),
  KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.tokens: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.totem_bank
CREATE TABLE IF NOT EXISTS `totem_bank` (
  `restaurant_id` int(11) NOT NULL,
  `balance` decimal(15,2) NOT NULL DEFAULT 0.00,
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`restaurant_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Copiando dados para a tabela soul.totem_bank: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.totem_transactions
CREATE TABLE IF NOT EXISTS `totem_transactions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `restaurant_id` int(11) NOT NULL,
  `type` enum('deposit','withdraw','sale') NOT NULL,
  `amount` decimal(15,2) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  `user_id` int(11) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_restaurant_id` (`restaurant_id`),
  KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Copiando dados para a tabela soul.totem_transactions: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.tradeskins_history
CREATE TABLE IF NOT EXISTS `tradeskins_history` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `passport_a` int(11) NOT NULL,
  `passport_b` int(11) NOT NULL,
  `offer_a_json` longtext NOT NULL,
  `offer_b_json` longtext NOT NULL,
  `created_at` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_tradeskins_history_a` (`passport_a`),
  KEY `idx_tradeskins_history_b` (`passport_b`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.tradeskins_history: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.transactions
CREATE TABLE IF NOT EXISTS `transactions` (
  `id` int(20) NOT NULL AUTO_INCREMENT,
  `Passport` int(10) NOT NULL DEFAULT 0,
  `Type` varchar(50) NOT NULL,
  `Date` varchar(50) NOT NULL,
  `Price` int(20) NOT NULL,
  `Value` int(20) NOT NULL,
  `Balance` int(20) NOT NULL,
  `Timeset` int(20) NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `Passport` (`Passport`),
  KEY `id` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.transactions: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.trig_module_data
CREATE TABLE IF NOT EXISTS `trig_module_data` (
  `dkey` varchar(100) NOT NULL,
  `dvalue` text DEFAULT NULL,
  PRIMARY KEY (`dkey`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.trig_module_data: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.urn_candidates
CREATE TABLE IF NOT EXISTS `urn_candidates` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `digit` varchar(2) NOT NULL,
  `name` varchar(100) NOT NULL,
  `image` text NOT NULL,
  `role` enum('mayor','vice') NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_digit_role` (`digit`,`role`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.urn_candidates: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.urn_votes
CREATE TABLE IF NOT EXISTS `urn_votes` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `player_id` int(11) NOT NULL,
  `vote` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`vote`)),
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_player_vote` (`player_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.urn_votes: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.vacinas
CREATE TABLE IF NOT EXISTS `vacinas` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `nome_vacina` varchar(100) NOT NULL,
  `dose` varchar(30) NOT NULL,
  `data_aplicacao` date NOT NULL,
  `aplicado_por` varchar(100) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.vacinas: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.vehicles
CREATE TABLE IF NOT EXISTS `vehicles` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `Passport` int(11) NOT NULL,
  `vehicle` varchar(100) NOT NULL,
  `tax` int(20) NOT NULL DEFAULT 0,
  `plate` varchar(10) DEFAULT NULL,
  `rental` int(20) NOT NULL DEFAULT 0,
  `arrest` int(20) NOT NULL DEFAULT 0,
  `dismantle` int(20) NOT NULL DEFAULT 0,
  `engine` int(4) NOT NULL DEFAULT 1000,
  `body` int(4) NOT NULL DEFAULT 1000,
  `health` int(4) NOT NULL DEFAULT 1000,
  `fuel` int(3) NOT NULL DEFAULT 100,
  `nitro` int(5) NOT NULL DEFAULT 0,
  `work` text NOT NULL,
  `mode` varchar(9) NOT NULL DEFAULT 'normal',
  `doors` longtext NOT NULL,
  `windows` longtext NOT NULL,
  `tyres` longtext NOT NULL,
  `brakes` longtext NOT NULL,
  `mods` longtext DEFAULT '[]',
  `drift` tinyint(1) NOT NULL DEFAULT 0,
  `removed` int(11) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `Passport` (`Passport`),
  KEY `vehicle` (`vehicle`),
  KEY `plate` (`plate`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.vehicles: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.wardrobe_presets
CREATE TABLE IF NOT EXISTS `wardrobe_presets` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `name` varchar(50) NOT NULL,
  `components` longtext NOT NULL,
  `props` longtext NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Copiando dados para a tabela soul.wardrobe_presets: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.wardrobe_slots
CREATE TABLE IF NOT EXISTS `wardrobe_slots` (
  `user_id` int(11) NOT NULL,
  `extra_slots` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Copiando dados para a tabela soul.wardrobe_slots: ~0 rows (aproximadamente)

-- Copiando estrutura para tabela soul.zo_attachs
CREATE TABLE IF NOT EXISTS `zo_attachs` (
  `user_id` int(11) NOT NULL,
  `attachs` text DEFAULT NULL,
  PRIMARY KEY (`user_id`) USING BTREE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Copiando dados para a tabela soul.zo_attachs: ~0 rows (aproximadamente)

-- Copiando estrutura para trigger soul.heyy_hospital_update_balance
SET @OLDTMP_SQL_MODE=@@SQL_MODE, SQL_MODE='IGNORE_SPACE,NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION';
DELIMITER //
CREATE TRIGGER IF NOT EXISTS `heyy_hospital_update_balance` AFTER INSERT ON `heyy_hospital_transactions` FOR EACH ROW BEGIN
			UPDATE heyy_hospital_departments SET balance = balance + NEW.amount WHERE department = NEW.department;
		END//
DELIMITER ;
SET SQL_MODE=@OLDTMP_SQL_MODE;

/*!40103 SET TIME_ZONE=IFNULL(@OLD_TIME_ZONE, 'system') */;
/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IFNULL(@OLD_FOREIGN_KEY_CHECKS, 1) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40111 SET SQL_NOTES=IFNULL(@OLD_SQL_NOTES, 1) */;

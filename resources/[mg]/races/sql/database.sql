CREATE TABLE IF NOT EXISTS `races_player_profiles` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `user_id` INT(11) NOT NULL,
    `name` VARCHAR(100) NOT NULL,
    `avatar` TEXT DEFAULT '',
    `banner` VARCHAR(50) DEFAULT 'default',
    `total_races` INT(11) DEFAULT 0,
    `wins` INT(11) DEFAULT 0,
    `podiums` INT(11) DEFAULT 0,
    `total_distance` FLOAT DEFAULT 0,
    `best_lap_time` FLOAT DEFAULT 0,
    `favorite_category` VARCHAR(50) DEFAULT '',
    `rank` VARCHAR(50) DEFAULT 'Iniciante',
    `rank_icon` VARCHAR(10) DEFAULT '🏁',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `user_id` (`user_id`),
    KEY `idx_rank` (`rank`),
    KEY `idx_total_races` (`total_races`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABELA: Corridas
-- ============================================
CREATE TABLE IF NOT EXISTS `races` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `creator_id` INT(11) NOT NULL,
    `name` VARCHAR(255) NOT NULL,
    `category` VARCHAR(50) NOT NULL,
    `max_players` INT(11) DEFAULT 8,
    `laps` INT(11) DEFAULT 1,
    `reward_amount` INT(11) DEFAULT 5000,
    `reward_type` ENUM('clean', 'dirty') DEFAULT 'clean',
    `start_position` JSON NULL DEFAULT NULL,
    `start_positions` JSON NULL DEFAULT NULL,
    `status` ENUM('waiting', 'starting', 'active', 'finished', 'cancelled') DEFAULT 'waiting',
    `checkpoints` TEXT,
    `time_limit` INT(11) DEFAULT NULL COMMENT 'Tempo limite em segundos para corridas time_attack/explosive',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_creator_id` (`creator_id`),
    KEY `idx_status` (`status`),
    KEY `idx_category` (`category`),
    KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABELA: Participantes de Corridas
-- ============================================
CREATE TABLE IF NOT EXISTS `races_participants` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `race_id` INT(11) NOT NULL,
    `user_id` INT(11) NOT NULL,
    `position` INT(11) DEFAULT NULL,
    `time` FLOAT DEFAULT NULL,
    `prize` INT(11) DEFAULT 0,
    `joined_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `race_user` (`race_id`, `user_id`),
    KEY `idx_race_id` (`race_id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_position` (`position`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- TABELA: Histórico de Corridas
-- ============================================
CREATE TABLE IF NOT EXISTS `races_history` (
    `id` INT(11) NOT NULL AUTO_INCREMENT,
    `race_number` INT(11) DEFAULT NULL COMMENT 'Número sequencial da corrida por usuário',
    `race_id` INT(11) NOT NULL,
    `user_id` INT(11) NOT NULL,
    `race_name` VARCHAR(255) NOT NULL,
    `category` VARCHAR(50) NOT NULL,
    `position` INT(11) NOT NULL,
    `total_players` INT(11) NOT NULL,
    `time` FLOAT NOT NULL,
    `prize` INT(11) DEFAULT 0,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_race_id` (`race_id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_category` (`category`),
    KEY `idx_position` (`position`),
    KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

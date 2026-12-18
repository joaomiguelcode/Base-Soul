CREATE TABLE IF NOT EXISTS `painel_players_peak` (
    `id`          INT UNSIGNED      NOT NULL AUTO_INCREMENT,
    `org`         VARCHAR(64)       NOT NULL,
    `players`     SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    `recorded_at` DATETIME          NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    INDEX `idx_org_recorded_at` (`org`, `recorded_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

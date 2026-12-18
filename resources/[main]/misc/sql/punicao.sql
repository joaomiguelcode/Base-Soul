CREATE TABLE IF NOT EXISTS punicoes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  passport INT NOT NULL,
  tipo TINYINT NOT NULL,
  applied_at INT NOT NULL,
  expires_at INT NOT NULL,
  admin INT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uniq_passport (passport),
  INDEX idx_expires_at (expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

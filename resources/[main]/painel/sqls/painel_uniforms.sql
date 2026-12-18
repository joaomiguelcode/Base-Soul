CREATE TABLE IF NOT EXISTS painel_uniforms (
  id INT AUTO_INCREMENT PRIMARY KEY,
  org VARCHAR(64) NOT NULL,
  name VARCHAR(80) NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_org (org)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS painel_uniform_pieces (
  id INT AUTO_INCREMENT PRIMARY KEY,
  uniform_id INT NOT NULL,
  type VARCHAR(32) NOT NULL,
  drawable INT NOT NULL DEFAULT 0,
  texture INT NOT NULL DEFAULT 0,
  INDEX idx_uniform (uniform_id),
  CONSTRAINT fk_uniform_pieces_uniform FOREIGN KEY (uniform_id) REFERENCES painel_uniforms(id) ON DELETE CASCADE
) ENGINE=InnoDB;


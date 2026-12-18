CREATE TABLE IF NOT EXISTS painel_avisos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  org VARCHAR(64) NOT NULL,
  title VARCHAR(80) NOT NULL,
  text VARCHAR(500) NOT NULL,
  author_name VARCHAR(128) NOT NULL,
  passport INT NOT NULL,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_org_created (org, created_at)
);

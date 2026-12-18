CreateThread(function()
    exports.oxmysql:query([[
        CREATE TABLE IF NOT EXISTS urn_votes (
            id INT AUTO_INCREMENT PRIMARY KEY,
            player_id INT NOT NULL,
            vote JSON NOT NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            UNIQUE KEY unique_player_vote (player_id)
        )
    ]])

    exports.oxmysql:query([[
        CREATE TABLE IF NOT EXISTS urn_candidates (
            id INT AUTO_INCREMENT PRIMARY KEY,
            digit VARCHAR(2) NOT NULL,
            name VARCHAR(100) NOT NULL,
            image TEXT NOT NULL,
            role ENUM('mayor', 'vice') NOT NULL,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            UNIQUE KEY unique_digit_role (digit, role)
        )
    ]])
end)



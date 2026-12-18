CreateThread(function()
  exports.oxmysql:query_async([[
        CREATE TABLE IF NOT EXISTS ds_homes (
            id INT NOT NULL AUTO_INCREMENT,
            user_id INT NOT NULL,
            name TEXT,
            building_name TEXT,
            apartment_number INT,
            furniture TEXT,
            chest TEXT,
            residents TEXT,
            iptu INT,
            chest_storage_upgrade INT DEFAULT 0,
            has_garage BOOLEAN DEFAULT FALSE,
            garage_position TEXT,
            interior TEXT,
            PRIMARY KEY (id),
            INDEX idx_user_id (user_id),
            INDEX idx_building_apartment (building_name(255), apartment_number)
        )
    ]])

  exports.oxmysql:query_async([[
        CREATE TABLE IF NOT EXISTS ds_homes_furniture (
            user_id INT NOT NULL,
            furniture TEXT,
            PRIMARY KEY (user_id)
        )
    ]])

  exports.oxmysql:query_async([[
        CREATE TABLE IF NOT EXISTS ds_homes_marketplace (
            id INT NOT NULL AUTO_INCREMENT,
            user_id INT NOT NULL,
            furniture_prop TEXT NOT NULL,
            price INT NOT NULL,
            created_at INT NOT NULL,
            PRIMARY KEY (id)
        )
    ]])

  exports.oxmysql:query_async([[
        CREATE TABLE IF NOT EXISTS ds_homes_sales_balance (
            user_id INT NOT NULL,
            balance INT NOT NULL DEFAULT 0,
            PRIMARY KEY (user_id)
        )
    ]])

  exports.oxmysql:query_async([[
        CREATE TABLE IF NOT EXISTS ds_homes_furniture_stock (
            furniture_id INT NOT NULL,
            current_stock INT NOT NULL DEFAULT 0,
            PRIMARY KEY (furniture_id)
        )
    ]])

  exports.oxmysql:query_async([[
        CREATE TABLE IF NOT EXISTS ds_homes_furniture_custom (
            id INT NOT NULL,
            name VARCHAR(255) NOT NULL,
            prop VARCHAR(255) NOT NULL,
            category VARCHAR(255) NOT NULL,
            description TEXT,
            price INT NOT NULL DEFAULT 0,
            image TEXT,
            stock INT NOT NULL DEFAULT 0,
            unlimited_stock BOOLEAN NOT NULL DEFAULT FALSE,
            created_by INT,
            created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (id),
            UNIQUE KEY uk_custom_prop (prop)
        )
    ]])

  exports.oxmysql:query_async([[
        CREATE TABLE IF NOT EXISTS ds_homes_furniture_overrides (
            furniture_id INT NOT NULL,
            name VARCHAR(255),
            category VARCHAR(255),
            description TEXT,
            price INT,
            image TEXT,
            stock INT,
            unlimited_stock BOOLEAN,
            PRIMARY KEY (furniture_id)
        )
    ]])

  exports.oxmysql:query_async([[
        CREATE TABLE IF NOT EXISTS ds_homes_furniture_disabled (
            furniture_id INT NOT NULL,
            disabled_by INT,
            disabled_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (furniture_id)
        )
    ]])

  exports.oxmysql:query_async([[
        CREATE TABLE IF NOT EXISTS ds_homes_migrations (
            name VARCHAR(255) NOT NULL,
            executed_at INT NOT NULL,
            PRIMARY KEY (name)
        )
    ]])

  exports.oxmysql:query_async([[
        CREATE TABLE IF NOT EXISTS ds_homes_rentals (
            id INT NOT NULL AUTO_INCREMENT,
            home_id INT NOT NULL,
            owner_id INT NOT NULL,
            tenant_id INT DEFAULT NULL,
            rent_price INT NOT NULL,
            rent_duration_days INT NOT NULL DEFAULT 7,
            next_payment_due INT DEFAULT NULL,
            status VARCHAR(20) NOT NULL DEFAULT 'available',
            created_at INT NOT NULL,
            ended_at INT DEFAULT NULL,
            PRIMARY KEY (id),
            INDEX idx_home_rental (home_id),
            INDEX idx_tenant (tenant_id),
            INDEX idx_owner_rentals (owner_id),
            INDEX idx_status (status)
        )
    ]])

  exports.oxmysql:query_async([[
        CREATE TABLE IF NOT EXISTS ds_homes_financing (
            id INT NOT NULL AUTO_INCREMENT,
            user_id INT NOT NULL,
            home_name VARCHAR(255) NOT NULL,
            building_name VARCHAR(255),
            total_price INT NOT NULL,
            down_payment INT NOT NULL,
            financed_amount INT NOT NULL,
            interest_rate DECIMAL(5,2) NOT NULL,
            total_installments INT NOT NULL,
            paid_installments INT NOT NULL DEFAULT 0,
            installment_value INT NOT NULL,
            next_payment_due INT NOT NULL,
            missed_payments INT NOT NULL DEFAULT 0,
            status VARCHAR(20) NOT NULL DEFAULT 'active',
            created_at INT NOT NULL,
            completed_at INT DEFAULT NULL,
            PRIMARY KEY (id),
            INDEX idx_user_financing (user_id),
            INDEX idx_financing_status (status)
        )
    ]])

  exports.oxmysql:query_async([[
        CREATE TABLE IF NOT EXISTS ds_homes_notifications (
            id INT NOT NULL AUTO_INCREMENT,
            user_id INT NOT NULL,
            type VARCHAR(50) NOT NULL,
            message TEXT NOT NULL,
            data TEXT,
            read_at INT DEFAULT NULL,
            created_at INT NOT NULL,
            PRIMARY KEY (id),
            INDEX idx_user_notifications (user_id, read_at)
        )
    ]])

  exports.oxmysql:query_async([[
        CREATE TABLE IF NOT EXISTS ds_homes_favorites (
            user_id INT NOT NULL,
            home_name VARCHAR(255) NOT NULL,
            PRIMARY KEY (user_id, home_name)
        )
    ]])

  local migrationName = 'fix_duplicated_furniture_v1'
  local migrationCheck = exports.oxmysql:query_async(
    "SELECT name FROM ds_homes_migrations WHERE name = ?",
    { migrationName }
  )

  if not migrationCheck or not migrationCheck[1] then
    DebugPrint("[MIGRATION] Executando migração: " .. migrationName, "info")

    local usersWithMultipleHomes = exports.oxmysql:query_async([[
      SELECT user_id FROM ds_homes GROUP BY user_id HAVING COUNT(*) > 1
    ]])

    local totalMigrated = 0

    if usersWithMultipleHomes and #usersWithMultipleHomes > 0 then
      for _, row in ipairs(usersWithMultipleHomes) do
        local userId = row.user_id

        local homes = exports.oxmysql:query_async(
          "SELECT id, name, furniture FROM ds_homes WHERE user_id = ? ORDER BY id ASC",
          { userId }
        )

        if homes and #homes > 1 then
          local furnitureToReturn = {}

          for i = 2, #homes do
            local home = homes[i]
            if home.furniture and home.furniture ~= "" and home.furniture ~= "[]" then
              local furniture = json.decode(home.furniture) or {}
              for _, item in ipairs(furniture) do
                if item.prop then
                  table.insert(furnitureToReturn, item.prop)
                end
              end

              exports.oxmysql:query_async(
                "UPDATE ds_homes SET furniture = ? WHERE id = ?",
                { json.encode({}), home.id }
              )
            end
          end

          if #furnitureToReturn > 0 then
            local existingInventory = exports.oxmysql:query_async(
              "SELECT furniture FROM ds_homes_furniture WHERE user_id = ?",
              { userId }
            )

            local inventoryList = {}
            if existingInventory and existingInventory[1] and existingInventory[1].furniture then
              inventoryList = json.decode(existingInventory[1].furniture) or {}
            end

            for _, prop in ipairs(furnitureToReturn) do
              table.insert(inventoryList, prop)
            end

            if existingInventory and existingInventory[1] then
              exports.oxmysql:query_async(
                "UPDATE ds_homes_furniture SET furniture = ? WHERE user_id = ?",
                { json.encode(inventoryList), userId }
              )
            else
              exports.oxmysql:query_async(
                "INSERT INTO ds_homes_furniture (user_id, furniture) VALUES (?, ?)",
                { userId, json.encode(inventoryList) }
              )
            end

            totalMigrated = totalMigrated + 1
            DebugPrint(
              string.format("[MIGRATION] User_id %d: %d móveis devolvidos ao inventário de %d casas secundárias",
                userId, #furnitureToReturn, #homes - 1),
              "info"
            )
          end
        end
      end
    end

    exports.oxmysql:query_async(
      "INSERT INTO ds_homes_migrations (name, executed_at) VALUES (?, ?)",
      { migrationName, os.time() }
    )

    DebugPrint(
      string.format("[MIGRATION] Migração '%s' concluída. %d jogadores afetados.", migrationName, totalMigrated),
      "success"
    )
  end

  local migMaxResidents = 'add_max_residents_column_v1'
  local maxResMigCheck = exports.oxmysql:query_async(
    "SELECT name FROM ds_homes_migrations WHERE name = ?",
    { migMaxResidents }
  )

  if not maxResMigCheck or not maxResMigCheck[1] then
    pcall(function()
      exports.oxmysql:query_async("ALTER TABLE ds_homes ADD COLUMN max_residents INT DEFAULT NULL")
    end)
    exports.oxmysql:query_async(
      "INSERT INTO ds_homes_migrations (name, executed_at) VALUES (?, ?)",
      { migMaxResidents, os.time() }
    )
    DebugPrint("[MIGRATION] Migração '" .. migMaxResidents .. "' concluída.", "success")
  end

  exports.oxmysql:query_async([[
    CREATE TABLE IF NOT EXISTS ds_homes_outfits (
      id INT NOT NULL AUTO_INCREMENT,
      user_id INT NOT NULL,
      home_name VARCHAR(255) NOT NULL,
      name VARCHAR(100) NOT NULL DEFAULT 'Outfit',
      ped_data TEXT NOT NULL,
      created_at INT NOT NULL,
      PRIMARY KEY (id),
      INDEX idx_user_home_outfits (user_id, home_name(255))
    )
  ]])

  pcall(function()
    exports.oxmysql:query_async("ALTER TABLE ds_homes_outfits ADD COLUMN home_name VARCHAR(255) NOT NULL DEFAULT ''")
  end)

  local migWardrobe = 'add_wardrobe_slots_v1'
  local wardrobeMigCheck = exports.oxmysql:query_async(
    "SELECT name FROM ds_homes_migrations WHERE name = ?", { migWardrobe }
  )
  if not wardrobeMigCheck or not wardrobeMigCheck[1] then
    pcall(function()
      exports.oxmysql:query_async("ALTER TABLE ds_homes ADD COLUMN wardrobe_slots INT DEFAULT NULL")
    end)
    exports.oxmysql:query_async(
      "INSERT INTO ds_homes_migrations (name, executed_at) VALUES (?, ?)",
      { migWardrobe, os.time() }
    )
  end

  local migrationRentalFinancing = 'add_rental_financing_columns_v1'
  local rentalFinMigCheck = exports.oxmysql:query_async(
    "SELECT name FROM ds_homes_migrations WHERE name = ?",
    { migrationRentalFinancing }
  )

  if not rentalFinMigCheck or not rentalFinMigCheck[1] then
    DebugPrint("[MIGRATION] Executando migração: " .. migrationRentalFinancing, "info")

    pcall(function()
      exports.oxmysql:query_async("ALTER TABLE ds_homes ADD COLUMN is_rented BOOLEAN DEFAULT FALSE")
    end)
    pcall(function()
      exports.oxmysql:query_async("ALTER TABLE ds_homes ADD COLUMN rental_id INT DEFAULT NULL")
    end)
    pcall(function()
      exports.oxmysql:query_async("ALTER TABLE ds_homes ADD COLUMN is_financed BOOLEAN DEFAULT FALSE")
    end)
    pcall(function()
      exports.oxmysql:query_async("ALTER TABLE ds_homes ADD COLUMN financing_id INT DEFAULT NULL")
    end)
    exports.oxmysql:query_async(
      "INSERT INTO ds_homes_migrations (name, executed_at) VALUES (?, ?)",
      { migrationRentalFinancing, os.time() }
    )

    DebugPrint("[MIGRATION] Migração '" .. migrationRentalFinancing .. "' concluída.", "success")
  end
end)

RegisterCommand("homes:migrate", function(source)
  if source ~= 0 then return end

  print("[DS-HOMES] Iniciando migração forçada...")

  local columns = {
    { name = "is_rented", sql = "ALTER TABLE ds_homes ADD COLUMN is_rented BOOLEAN DEFAULT FALSE" },
    { name = "rental_id", sql = "ALTER TABLE ds_homes ADD COLUMN rental_id INT DEFAULT NULL" },
    { name = "is_financed", sql = "ALTER TABLE ds_homes ADD COLUMN is_financed BOOLEAN DEFAULT FALSE" },
    { name = "financing_id", sql = "ALTER TABLE ds_homes ADD COLUMN financing_id INT DEFAULT NULL" },
  }

  for _, col in ipairs(columns) do
    local ok, err = pcall(function()
      exports.oxmysql:query_async(col.sql)
    end)
    if ok then
      print(("[DS-HOMES] Coluna '%s' adicionada com sucesso!"):format(col.name))
    else
      print(("[DS-HOMES] Coluna '%s' já existe ou erro: %s"):format(col.name, tostring(err)))
    end
  end

  local migrationName = 'add_rental_financing_columns_v1'
  pcall(function()
    exports.oxmysql:query_async(
      "INSERT IGNORE INTO ds_homes_migrations (name, executed_at) VALUES (?, ?)",
      { migrationName, os.time() }
    )
  end)

  print("[DS-HOMES] Migração forçada concluída!")
end, true)

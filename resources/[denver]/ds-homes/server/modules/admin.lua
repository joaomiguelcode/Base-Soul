local function isAdmin(source)
    local user_id = Adapter:getUserId(source)
    if not user_id then return false end
    local perm = CFG['preferences'].admin and CFG['preferences'].admin.permission or "admin.casas"
    return Adapter:hasPermission(user_id, perm)
end

local function evictPlayersFromHome(homeName)
    local evicted = 0
    for uid, homeInfo in pairs(playersInsideHomes) do
        if homeInfo.homeName == homeName then
            local chestKey = homeInfo.ownerId .. ":" .. homeInfo.homeName
            if chestsInUse[chestKey] == uid then
                chestsInUse[chestKey] = nil
            end
            local pSource = Adapter:getUserSource(uid)
            if pSource then
                TriggerClientEvent('homes:forceExit', pSource)
                evicted = evicted + 1
            end
            playersInsideHomes[uid] = nil
        end
    end
    return evicted
end

lib.callback.register('homes:admin:checkPermission', function(source)
    return { allowed = isAdmin(source) }
end)

lib.callback.register('homes:admin:getConfigHomes', function(source)
    if not isAdmin(source) then
        return { success = false, message = _L('admin_no_permission') }
    end

    local occupied = exports.oxmysql:query_async(
        "SELECT name, user_id, building_name FROM ds_homes", {}
    )

    local occupiedMap = {}
    if occupied then
        for _, row in ipairs(occupied) do
            local key = row.building_name or row.name
            if not occupiedMap[key] then
                occupiedMap[key] = { count = 0, owners = {} }
            end
            occupiedMap[key].count = occupiedMap[key].count + 1
            table.insert(occupiedMap[key].owners, row.user_id)
        end
    end

    local homes = {}
    for i, home in ipairs(CFG['homes']) do
        local info = occupiedMap[home.name] or { count = 0, owners = {} }
        table.insert(homes, {
            index = i,
            name = home.name,
            type = home.type or 'house',
            price = home.price or 0,
            maxApartments = home.maxApartments,
            occupiedCount = info.count,
            owners = info.owners,
            image = home.image or '',
            slogan = home.slogan or '',
        })
    end

    return { success = true, homes = homes }
end)

lib.callback.register('homes:admin:deleteConfigHome', function(source, data)
    if not isAdmin(source) then
        return { success = false, message = _L('admin_no_permission') }
    end

    local homeName = data.homeName
    if not homeName then
        return { success = false, message = _L('invalid_data') }
    end

    local dbHomes = exports.oxmysql:query_async(
        "SELECT user_id, name FROM ds_homes WHERE building_name = ? OR name = ?",
        { homeName, homeName }
    )

    if dbHomes then
        for _, row in ipairs(dbHomes) do
            evictPlayersFromHome(row.name)
            Cache.invalidateUserHome(row.user_id)
        end
    end

    exports.oxmysql:query_async(
        "DELETE FROM ds_homes WHERE building_name = ? OR name = ?",
        { homeName, homeName }
    )

    for i = #CFG['homes'], 1, -1 do
        if CFG['homes'][i].name == homeName then
            table.remove(CFG['homes'], i)
            break
        end
    end

    Cache.invalidateOccupiedHomes()
    TriggerClientEvent('homes:removeConfigHome', -1, homeName)

    local admin_id = Adapter:getUserId(source)
    DebugPrint(string.format("[ADMIN] Admin %s removeu casa '%s' do config e DB", tostring(admin_id), homeName), "warning")

    Logs.admin("Deletar Casa Config", admin_id, {
      { name = "Casa", value = homeName, inline = true },
    })

    return { success = true, message = _L('admin_home_deleted', homeName) }
end)

lib.callback.register('homes:admin:getPlayerHomes', function(source, data)
    if not isAdmin(source) then
        return { success = false, message = _L('admin_no_permission') }
    end

    local targetId = tonumber(data.targetId)
    if not targetId then
        return { success = false, message = _L('invalid_data') }
    end

    local identity = Adapter:getUserIdentity(targetId)
    local playerName = "ID " .. targetId
    if identity then
        playerName = (identity.name or "") .. " " .. (identity.surname or "")
        if playerName:match("^%s*$") then playerName = "ID " .. targetId end
    end

    local homes = exports.oxmysql:query_async(
        "SELECT id, name, building_name, apartment_number, furniture, chest, residents, has_garage, interior, is_rented, is_financed, max_residents FROM ds_homes WHERE user_id = ?",
        { targetId }
    )

    if not homes then homes = {} end

    local result = {}
    for _, home in ipairs(homes) do
        local residents = {}
        if home.residents and home.residents ~= "" then
            local decoded = json.decode(home.residents)
            if decoded then residents = decoded end
        end

        local furnitureCount = 0
        if home.furniture and home.furniture ~= "" then
            local decoded = json.decode(home.furniture)
            if decoded then furnitureCount = #decoded end
        end

        local chestCount = 0
        if home.chest and home.chest ~= "" then
            local decoded = json.decode(home.chest)
            if decoded then chestCount = #decoded end
        end

        local playersInside = 0
        for _, homeInfo in pairs(playersInsideHomes) do
            if homeInfo.homeName == home.name then
                playersInside = playersInside + 1
            end
        end

        local configImage = ''
        local configSlogan = ''
        local configPrice = 0
        local configMaxResidents = 10
        local lookupName = home.building_name or home.name
        for _, cfgHome in ipairs(CFG['homes']) do
            if cfgHome.name == lookupName then
                configImage = cfgHome.image or ''
                configSlogan = cfgHome.slogan or ''
                configPrice = cfgHome.price or 0
                configMaxResidents = cfgHome.maxResidents or 10
                break
            end
        end

        table.insert(result, {
            id = home.id,
            name = home.name,
            buildingName = home.building_name,
            apartmentNumber = home.apartment_number,
            residentsCount = #residents,
            furnitureCount = furnitureCount,
            chestItemsCount = chestCount,
            hasGarage = home.has_garage,
            interior = home.interior,
            isRented = home.is_rented,
            isFinanced = home.is_financed,
            playersInside = playersInside,
            image = configImage,
            slogan = configSlogan,
            price = configPrice,
            maxResidents = home.max_residents or configMaxResidents,
        })
    end

    return { success = true, playerName = playerName, homes = result }
end)

lib.callback.register('homes:admin:deletePlayerHome', function(source, data)
    if not isAdmin(source) then
        return { success = false, message = _L('admin_no_permission') }
    end

    local targetId = tonumber(data.targetId)
    local homeName = data.homeName
    if not targetId or not homeName then
        return { success = false, message = _L('invalid_data') }
    end

    evictPlayersFromHome(homeName)

    exports.oxmysql:query_async(
        "DELETE FROM ds_homes WHERE user_id = ? AND name = ?",
        { targetId, homeName }
    )

    Cache.invalidateUserHome(targetId)
    Cache.invalidateOccupiedHomes()

    local targetSource = Adapter:getUserSource(targetId)
    if targetSource then
        local allProperties = GetAllUserProperties(targetSource)
        if allProperties and allProperties.success then
            TriggerClientEvent('homes:updatePropertyCache', targetSource, allProperties.properties)
        end
    end

    local admin_id = Adapter:getUserId(source)
    DebugPrint(string.format("[ADMIN] Admin %s deletou casa '%s' do jogador %s", tostring(admin_id), homeName, tostring(targetId)), "warning")

    Logs.admin("Deletar Casa Jogador", admin_id, {
      { name = "Jogador", value = tostring(targetId), inline = true },
      { name = "Casa", value = homeName, inline = true },
    })

    return { success = true, message = _L('admin_player_home_deleted', homeName) }
end)

lib.callback.register('homes:admin:clearFurniture', function(source, data)
    if not isAdmin(source) then
        return { success = false, message = _L('admin_no_permission') }
    end

    local targetId = tonumber(data.targetId)
    local homeName = data.homeName
    if not targetId or not homeName then
        return { success = false, message = _L('invalid_data') }
    end

    exports.oxmysql:query_async(
        "UPDATE ds_homes SET furniture = '[]' WHERE user_id = ? AND name = ?",
        { targetId, homeName }
    )

    Cache.invalidateUserHome(targetId)

    local admin_id = Adapter:getUserId(source)
    DebugPrint(string.format("[ADMIN] Admin %s limpou mobilia de '%s' (jogador %s)", tostring(admin_id), homeName, tostring(targetId)), "warning")

    Logs.admin("Limpar Mobília", admin_id, {
      { name = "Jogador", value = tostring(targetId), inline = true },
      { name = "Casa", value = homeName, inline = true },
    })

    return { success = true, message = _L('admin_furniture_cleared') }
end)

lib.callback.register('homes:admin:clearChest', function(source, data)
    if not isAdmin(source) then
        return { success = false, message = _L('admin_no_permission') }
    end

    local targetId = tonumber(data.targetId)
    local homeName = data.homeName
    if not targetId or not homeName then
        return { success = false, message = _L('invalid_data') }
    end

    exports.oxmysql:query_async(
        "UPDATE ds_homes SET chest = '[]' WHERE user_id = ? AND name = ?",
        { targetId, homeName }
    )

    Cache.invalidateUserHome(targetId)

    local admin_id = Adapter:getUserId(source)
    DebugPrint(string.format("[ADMIN] Admin %s limpou bau de '%s' (jogador %s)", tostring(admin_id), homeName, tostring(targetId)), "warning")

    Logs.admin("Limpar Baú", admin_id, {
      { name = "Jogador", value = tostring(targetId), inline = true },
      { name = "Casa", value = homeName, inline = true },
    })

    return { success = true, message = _L('admin_chest_cleared') }
end)

lib.callback.register('homes:admin:clearResidents', function(source, data)
    if not isAdmin(source) then
        return { success = false, message = _L('admin_no_permission') }
    end

    local targetId = tonumber(data.targetId)
    local homeName = data.homeName
    if not targetId or not homeName then
        return { success = false, message = _L('invalid_data') }
    end

    exports.oxmysql:query_async(
        "UPDATE ds_homes SET residents = '[]' WHERE user_id = ? AND name = ?",
        { targetId, homeName }
    )

    Cache.invalidateUserHome(targetId)

    local admin_id = Adapter:getUserId(source)
    DebugPrint(string.format("[ADMIN] Admin %s removeu moradores de '%s' (jogador %s)", tostring(admin_id), homeName, tostring(targetId)), "warning")

    Logs.admin("Limpar Moradores", admin_id, {
      { name = "Jogador", value = tostring(targetId), inline = true },
      { name = "Casa", value = homeName, inline = true },
    })

    return { success = true, message = _L('admin_residents_cleared') }
end)

lib.callback.register('homes:admin:transferHome', function(source, data)
    if not isAdmin(source) then
        return { success = false, message = _L('admin_no_permission') }
    end

    local targetId = tonumber(data.targetId)
    local homeName = data.homeName
    local newOwnerId = tonumber(data.newOwnerId)
    if not targetId or not homeName or not newOwnerId then
        return { success = false, message = _L('invalid_data') }
    end

    if targetId == newOwnerId then
        return { success = false, message = _L('admin_same_owner') }
    end

    evictPlayersFromHome(homeName)

    exports.oxmysql:query_async(
        "UPDATE ds_homes SET user_id = ?, residents = '[]' WHERE user_id = ? AND name = ?",
        { newOwnerId, targetId, homeName }
    )

    Cache.invalidateUserHome(targetId)
    Cache.invalidateUserHome(newOwnerId)
    Cache.invalidateOccupiedHomes()

    local targetSource = Adapter:getUserSource(targetId)
    if targetSource then
        local allProperties = GetAllUserProperties(targetSource)
        if allProperties and allProperties.success then
            TriggerClientEvent('homes:updatePropertyCache', targetSource, allProperties.properties)
        end
    end

    local newOwnerSource = Adapter:getUserSource(newOwnerId)
    if newOwnerSource then
        local allProperties = GetAllUserProperties(newOwnerSource)
        if allProperties and allProperties.success then
            TriggerClientEvent('homes:updatePropertyCache', newOwnerSource, allProperties.properties)
        end
    end

    local admin_id = Adapter:getUserId(source)
    DebugPrint(string.format("[ADMIN] Admin %s transferiu '%s' de %s para %s", tostring(admin_id), homeName, tostring(targetId), tostring(newOwnerId)), "warning")

    Logs.admin("Transferir Casa", admin_id, {
      { name = "Casa", value = homeName, inline = true },
      { name = "De", value = tostring(targetId), inline = true },
      { name = "Para", value = tostring(newOwnerId), inline = true },
    })

    return { success = true, message = _L('admin_home_transferred', homeName, newOwnerId) }
end)

lib.callback.register('homes:admin:evictPlayers', function(source, data)
    if not isAdmin(source) then
        return { success = false, message = _L('admin_no_permission') }
    end

    local homeName = data.homeName
    if not homeName then
        return { success = false, message = _L('invalid_data') }
    end

    local evicted = evictPlayersFromHome(homeName)

    local admin_id = Adapter:getUserId(source)
    DebugPrint(string.format("[ADMIN] Admin %s expulsou %d jogadores de '%s'", tostring(admin_id), evicted, homeName), "warning")

    Logs.admin("Expulsar Jogadores", admin_id, {
      { name = "Casa", value = homeName, inline = true },
      { name = "Expulsos", value = tostring(evicted), inline = true },
    })

    return { success = true, message = _L('admin_players_evicted', evicted) }
end)

lib.callback.register('homes:admin:deleteNearestHome', function(source, data)
    if not isAdmin(source) then
        return { success = false, message = _L('admin_no_permission') }
    end

    if not data or not data.x or not data.y or not data.z then
        return { success = false, message = _L('invalid_data') }
    end

    local nearestHome = nil
    local nearestDist = math.huge
    local nearestIndex = nil

    for i, home in ipairs(CFG['homes']) do
        if home.coords then
            local dx = home.coords.x - data.x
            local dy = home.coords.y - data.y
            local dz = home.coords.z - data.z
            local dist = dx * dx + dy * dy + dz * dz
            if dist < nearestDist then
                nearestDist = dist
                nearestHome = home
                nearestIndex = i
            end
        end
    end

    if not nearestHome then
        return { success = false, message = _L('admin_no_config_homes') }
    end

    local realDist = math.sqrt(nearestDist)
    if realDist > 50.0 then
        return { success = false, message = _L('admin_too_far') }
    end

    local homeName = nearestHome.name

    local dbHomes = exports.oxmysql:query_async(
        "SELECT user_id, name FROM ds_homes WHERE building_name = ? OR name = ?",
        { homeName, homeName }
    )

    if dbHomes then
        for _, row in ipairs(dbHomes) do
            evictPlayersFromHome(row.name)
            Cache.invalidateUserHome(row.user_id)
        end
    end

    exports.oxmysql:query_async(
        "DELETE FROM ds_homes WHERE building_name = ? OR name = ?",
        { homeName, homeName }
    )

    table.remove(CFG['homes'], nearestIndex)

    Cache.invalidateOccupiedHomes()
    TriggerClientEvent('homes:removeConfigHome', -1, homeName)

    local admin_id = Adapter:getUserId(source)
    DebugPrint(string.format("[ADMIN] Admin %s removeu casa '%s' via /delhome", tostring(admin_id), homeName), "warning")

    Logs.admin("Deletar Casa Próxima", admin_id, {
      { name = "Casa", value = homeName, inline = true },
    })

    return { success = true, message = _L('admin_home_deleted', homeName) }
end)

lib.callback.register('homes:admin:setMaxResidents', function(source, data)
    if not isAdmin(source) then
        return { success = false, message = _L('admin_no_permission') }
    end

    local targetId = tonumber(data.targetId)
    local homeName = data.homeName
    local maxResidents = tonumber(data.maxResidents)

    if not targetId or not homeName or not maxResidents or maxResidents < 0 or maxResidents > 100 then
        return { success = false, message = _L('invalid_data') }
    end

    exports.oxmysql:query_async(
        "UPDATE ds_homes SET max_residents = ? WHERE user_id = ? AND name = ?",
        { maxResidents, targetId, homeName }
    )

    Cache.invalidateUserHome(targetId)

    local admin_id = Adapter:getUserId(source)

    Logs.admin("Alterar Máx Moradores", admin_id, {
      { name = "Jogador", value = tostring(targetId), inline = true },
      { name = "Casa", value = homeName, inline = true },
      { name = "Máximo", value = tostring(maxResidents), inline = true },
    })

    return { success = true, message = string.format("Máximo de moradores alterado para %d", maxResidents) }
end)

lib.callback.register('homes:admin:getFurnitureList', function(source)
    if not isAdmin(source) then
        return { success = false, message = _L('admin_no_permission') }
    end

    if not CFG_FURNITURE_SOURCE then
        return { success = false, message = "Furniture runtime not initialized" }
    end

    local sourceIds = {}
    for _, item in ipairs(CFG_FURNITURE_SOURCE) do
        sourceIds[item.id] = item
    end

    local overridesRows = exports.oxmysql:query_async(
        "SELECT furniture_id FROM ds_homes_furniture_overrides") or {}
    local overriddenIds = {}
    for _, row in ipairs(overridesRows) do
        overriddenIds[row.furniture_id] = true
    end

    local customRows = exports.oxmysql:query_async(
        "SELECT id FROM ds_homes_furniture_custom") or {}
    local customIds = {}
    for _, row in ipairs(customRows) do
        customIds[row.id] = true
    end

    local disabledRows = exports.oxmysql:query_async(
        "SELECT furniture_id, disabled_by, UNIX_TIMESTAMP(disabled_at) AS ts FROM ds_homes_furniture_disabled") or {}

    local stockRows = exports.oxmysql:query_async(
        "SELECT furniture_id, current_stock FROM ds_homes_furniture_stock") or {}
    local stockMap = {}
    for _, row in ipairs(stockRows) do
        stockMap[row.furniture_id] = row.current_stock
    end

    local items = {}
    for _, item in ipairs(CFG['furniture'] or {}) do
        local kind = customIds[item.id] and "custom" or "config"
        items[#items + 1] = {
            id = item.id,
            name = item.name,
            prop = item.prop,
            category = item.category,
            description = item.description,
            price = item.price,
            image = item.image,
            stock = item.stock,
            currentStock = stockMap[item.id] or item.stock or 0,
            unlimited_stock = item.unlimited_stock == true or item.unlimited_stock == 1,
            source = kind,
            isOverridden = kind == "config" and overriddenIds[item.id] or false,
        }
    end

    local disabled = {}
    for _, row in ipairs(disabledRows) do
        local orig = sourceIds[row.furniture_id]
        disabled[#disabled + 1] = {
            id = row.furniture_id,
            name = orig and orig.name or "(desconhecido)",
            prop = orig and orig.prop or "",
            category = orig and orig.category or "",
            image = orig and orig.image or "",
            disabledAt = row.ts,
        }
    end

    return { success = true, items = items, disabled = disabled }
end)

lib.callback.register('homes:admin:updateFurnitureStock', function(source, data)
    if not isAdmin(source) then
        return { success = false, message = _L('admin_no_permission') }
    end

    local furnitureId = tonumber(data and data.furnitureId)
    local currentStock = tonumber(data and data.currentStock)

    if not furnitureId or not currentStock or currentStock < 0 or currentStock > 999999 then
        return { success = false, message = _L('invalid_data') }
    end

    local existsInRuntime = false
    for _, item in ipairs(CFG['furniture'] or {}) do
        if item.id == furnitureId then
            existsInRuntime = true
            break
        end
    end

    if not existsInRuntime then
        return { success = false, message = _L('invalid_data') }
    end

    exports.oxmysql:query_async(
        "INSERT INTO ds_homes_furniture_stock (furniture_id, current_stock) VALUES (?, ?) ON DUPLICATE KEY UPDATE current_stock = VALUES(current_stock)",
        { furnitureId, currentStock })

    TriggerClientEvent('homes:furnitureConfigChanged', -1)

    local admin_id = Adapter:getUserId(source)
    Logs.admin("Estoque Mobília", admin_id, {
        { name = "ID",      value = tostring(furnitureId), inline = true },
        { name = "Estoque", value = tostring(currentStock), inline = true },
    })

    return { success = true, message = "Estoque atualizado" }
end)

local function sanitizeFurnitureFields(fields)
    if type(fields) ~= "table" then return nil, "invalid fields" end
    local allowed = {
        name = "string",
        category = "string",
        description = "string",
        price = "number",
        image = "string",
        stock = "number",
        unlimited_stock = "boolean",
    }
    local clean = {}
    local count = 0
    for k, expected in pairs(allowed) do
        local v = fields[k]
        if v ~= nil then
            if expected == "string" then
                if type(v) ~= "string" then return nil, "field " .. k .. " must be string" end
                if k == "name" and v == "" then return nil, "name cannot be empty" end
                if k == "category" and v == "" then return nil, "category cannot be empty" end
                if k == "image" and v ~= "" and not (v:sub(1, 7) == "http://" or v:sub(1, 8) == "https://") then
                    return nil, "image must be http(s):// URL"
                end
                clean[k] = v
            elseif expected == "number" then
                local n = tonumber(v)
                if not n then return nil, "field " .. k .. " must be number" end
                if k == "price" and (n < 0 or n > 10000000) then return nil, "price out of range" end
                if k == "stock" and (n < 0 or n > 999999) then return nil, "stock out of range" end
                clean[k] = n
            elseif expected == "boolean" then
                clean[k] = v == true or v == 1 or v == "true"
            end
            count = count + 1
        end
    end
    if count == 0 then return nil, "no fields to update" end
    return clean, nil
end

lib.callback.register('homes:admin:updateFurnitureItem', function(source, data)
    if not isAdmin(source) then
        return { success = false, message = _L('admin_no_permission') }
    end

    local furnitureId = tonumber(data and data.furnitureId)
    if not furnitureId then
        return { success = false, message = _L('invalid_data') }
    end

    local fields, err = sanitizeFurnitureFields(data and data.fields)
    if not fields then
        return { success = false, message = err or _L('invalid_data') }
    end

    local isConfig = false
    for _, item in ipairs(CFG_FURNITURE_SOURCE or {}) do
        if item.id == furnitureId then
            isConfig = true
            break
        end
    end

    local isCustom = false
    if not isConfig then
        local rows = exports.oxmysql:query_async(
            "SELECT id FROM ds_homes_furniture_custom WHERE id = ?", { furnitureId })
        isCustom = rows and rows[1] ~= nil
    end

    if not isConfig and not isCustom then
        return { success = false, message = "Item not found" }
    end

    local changedList = {}
    for k, _ in pairs(fields) do changedList[#changedList + 1] = k end

    if isConfig then
        local existing = exports.oxmysql:query_async(
            "SELECT furniture_id FROM ds_homes_furniture_overrides WHERE furniture_id = ?", { furnitureId })
        if existing and existing[1] then
            local setClauses = {}
            local params = {}
            for k, v in pairs(fields) do
                setClauses[#setClauses + 1] = k .. " = ?"
                params[#params + 1] = v
            end
            params[#params + 1] = furnitureId
            exports.oxmysql:query_async(
                "UPDATE ds_homes_furniture_overrides SET " .. table.concat(setClauses, ", ") ..
                " WHERE furniture_id = ?", params)
        else
            local cols = { "furniture_id" }
            local placeholders = { "?" }
            local params = { furnitureId }
            for k, v in pairs(fields) do
                cols[#cols + 1] = k
                placeholders[#placeholders + 1] = "?"
                params[#params + 1] = v
            end
            exports.oxmysql:query_async(
                "INSERT INTO ds_homes_furniture_overrides (" .. table.concat(cols, ", ") ..
                ") VALUES (" .. table.concat(placeholders, ", ") .. ")", params)
        end
    else
        local setClauses = {}
        local params = {}
        for k, v in pairs(fields) do
            setClauses[#setClauses + 1] = k .. " = ?"
            params[#params + 1] = v
        end
        params[#params + 1] = furnitureId
        exports.oxmysql:query_async(
            "UPDATE ds_homes_furniture_custom SET " .. table.concat(setClauses, ", ") ..
            " WHERE id = ?", params)
    end

    rebuildFurnitureRuntime()
    TriggerClientEvent('homes:furnitureConfigChanged', -1)

    local admin_id = Adapter:getUserId(source)
    Logs.admin("Editar Mobília Config", admin_id, {
        { name = "ID",      value = tostring(furnitureId),           inline = true },
        { name = "Tipo",    value = isConfig and "config" or "custom", inline = true },
        { name = "Campos",  value = table.concat(changedList, ", "), inline = false },
    })

    return { success = true, message = "Item atualizado" }
end)

lib.callback.register('homes:admin:deleteFurnitureItem', function(source, data)
    if not isAdmin(source) then
        return { success = false, message = _L('admin_no_permission') }
    end

    local furnitureId = tonumber(data and data.furnitureId)
    if not furnitureId then
        return { success = false, message = _L('invalid_data') }
    end

    local isConfig = false
    local originalName = nil
    local originalProp = nil
    for _, item in ipairs(CFG_FURNITURE_SOURCE or {}) do
        if item.id == furnitureId then
            isConfig = true
            originalName = item.name
            originalProp = item.prop
            break
        end
    end

    local isCustom = false
    if not isConfig then
        local rows = exports.oxmysql:query_async(
            "SELECT id, name, prop FROM ds_homes_furniture_custom WHERE id = ?", { furnitureId })
        if rows and rows[1] then
            isCustom = true
            originalName = rows[1].name
            originalProp = rows[1].prop
        end
    end

    if not isConfig and not isCustom then
        return { success = false, message = "Item not found" }
    end

    local admin_id = Adapter:getUserId(source)

    if isConfig then
        exports.oxmysql:query_async(
            "INSERT INTO ds_homes_furniture_disabled (furniture_id, disabled_by) VALUES (?, ?) ON DUPLICATE KEY UPDATE disabled_by = VALUES(disabled_by), disabled_at = CURRENT_TIMESTAMP",
            { furnitureId, admin_id })
    else
        exports.oxmysql:query_async(
            "DELETE FROM ds_homes_furniture_custom WHERE id = ?", { furnitureId })
        exports.oxmysql:query_async(
            "DELETE FROM ds_homes_furniture_overrides WHERE furniture_id = ?", { furnitureId })
        exports.oxmysql:query_async(
            "DELETE FROM ds_homes_furniture_stock WHERE furniture_id = ?", { furnitureId })
    end

    rebuildFurnitureRuntime()
    TriggerClientEvent('homes:furnitureConfigChanged', -1)

    Logs.admin("Deletar Mobília Config", admin_id, {
        { name = "ID",   value = tostring(furnitureId),                 inline = true },
        { name = "Nome", value = tostring(originalName),                inline = true },
        { name = "Prop", value = tostring(originalProp),                inline = true },
        { name = "Tipo", value = isConfig and "config" or "custom",     inline = true },
    })

    return { success = true, message = "Item removido" }
end)

lib.callback.register('homes:admin:reactivateFurnitureItem', function(source, data)
    if not isAdmin(source) then
        return { success = false, message = _L('admin_no_permission') }
    end

    local furnitureId = tonumber(data and data.furnitureId)
    if not furnitureId then
        return { success = false, message = _L('invalid_data') }
    end

    exports.oxmysql:query_async(
        "DELETE FROM ds_homes_furniture_disabled WHERE furniture_id = ?", { furnitureId })

    rebuildFurnitureRuntime()
    TriggerClientEvent('homes:furnitureConfigChanged', -1)

    local admin_id = Adapter:getUserId(source)
    local originalName = nil
    for _, item in ipairs(CFG_FURNITURE_SOURCE or {}) do
        if item.id == furnitureId then
            originalName = item.name
            break
        end
    end

    Logs.admin("Reativar Mobília Config", admin_id, {
        { name = "ID",   value = tostring(furnitureId), inline = true },
        { name = "Nome", value = tostring(originalName), inline = true },
    })

    return { success = true, message = "Item reativado" }
end)

lib.callback.register('homes:admin:createFurnitureItem', function(source, data)
    if not isAdmin(source) then
        return { success = false, message = _L('admin_no_permission') }
    end

    if type(data) ~= "table" then
        return { success = false, message = _L('invalid_data') }
    end

    local name = data.name
    local prop = data.prop
    local category = data.category
    local description = data.description or ""
    local price = tonumber(data.price)
    local image = data.image or ""
    local stock = tonumber(data.stock)
    local unlimitedStock = data.unlimited_stock == true or data.unlimited_stock == 1 or data.unlimited_stock == "true"

    if type(name) ~= "string" or name == "" then
        return { success = false, message = "name required" }
    end
    if type(prop) ~= "string" or prop == "" or not prop:match("^[%w_]+$") then
        return { success = false, message = "prop must be alphanumeric/underscore, non-empty" }
    end
    if type(category) ~= "string" or category == "" then
        return { success = false, message = "category required" }
    end
    if not price or price < 0 or price > 10000000 then
        return { success = false, message = "price out of range" }
    end
    if not stock or stock < 0 or stock > 999999 then
        return { success = false, message = "stock out of range" }
    end
    if image ~= "" and not (image:sub(1, 7) == "http://" or image:sub(1, 8) == "https://") then
        return { success = false, message = "image must be http(s):// URL" }
    end

    for _, item in ipairs(CFG_FURNITURE_SOURCE or {}) do
        if item.prop == prop then
            return { success = false, message = "prop already exists in config" }
        end
    end

    local existingCustom = exports.oxmysql:query_async(
        "SELECT id FROM ds_homes_furniture_custom WHERE prop = ?", { prop })
    if existingCustom and existingCustom[1] then
        return { success = false, message = "prop already exists in custom" }
    end

    local maxRows = exports.oxmysql:query_async(
        "SELECT COALESCE(MAX(id), 0) AS max_id FROM ds_homes_furniture_custom")
    local maxId = 0
    if maxRows and maxRows[1] then maxId = maxRows[1].max_id or 0 end
    local newId = math.max(10000, maxId + 1)

    local admin_id = Adapter:getUserId(source)

    exports.oxmysql:query_async(
        "INSERT INTO ds_homes_furniture_custom (id, name, prop, category, description, price, image, stock, unlimited_stock, created_by) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
        { newId, name, prop, category, description, price, image, stock, unlimitedStock, admin_id })

    exports.oxmysql:query_async(
        "INSERT INTO ds_homes_furniture_stock (furniture_id, current_stock) VALUES (?, ?) ON DUPLICATE KEY UPDATE current_stock = VALUES(current_stock)",
        { newId, stock })

    rebuildFurnitureRuntime()
    TriggerClientEvent('homes:furnitureConfigChanged', -1)

    Logs.admin("Criar Mobília Config", admin_id, {
        { name = "ID",    value = tostring(newId), inline = true },
        { name = "Nome",  value = name,            inline = true },
        { name = "Prop",  value = prop,            inline = true },
        { name = "Preço", value = tostring(price), inline = true },
    })

    return { success = true, id = newId, message = "Item criado" }
end)

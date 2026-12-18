CFG_FURNITURE_SOURCE = nil

local function snapshotFurnitureSource()
    if CFG_FURNITURE_SOURCE then return end
    if not CFG['furniture'] then
        CFG_FURNITURE_SOURCE = {}
        return
    end
    local snapshot = {}
    for i, item in ipairs(CFG['furniture']) do
        local copy = {}
        for k, v in pairs(item) do
            copy[k] = v
        end
        snapshot[i] = copy
    end
    CFG_FURNITURE_SOURCE = snapshot
end

local function loadDisabledIdsSet()
    local set = {}
    local ok, rows = pcall(function()
        return exports.oxmysql:query_async("SELECT furniture_id FROM ds_homes_furniture_disabled")
    end)
    if not ok then
        DebugPrint("loadDisabledIdsSet: query failed: " .. tostring(rows), "error")
        return set
    end
    if rows then
        for _, row in ipairs(rows) do
            set[row.furniture_id] = true
        end
    end
    return set
end

local function loadOverridesMap()
    local map = {}
    local ok, rows = pcall(function()
        return exports.oxmysql:query_async(
            "SELECT furniture_id, name, category, description, price, image, stock, unlimited_stock FROM ds_homes_furniture_overrides")
    end)
    if not ok then
        DebugPrint("loadOverridesMap: query failed: " .. tostring(rows), "error")
        return map
    end
    if rows then
        for _, row in ipairs(rows) do
            map[row.furniture_id] = row
        end
    end
    return map
end

local function loadCustomItems()
    local list = {}
    local ok, rows = pcall(function()
        return exports.oxmysql:query_async(
            "SELECT id, name, prop, category, description, price, image, stock, unlimited_stock FROM ds_homes_furniture_custom")
    end)
    if not ok then
        DebugPrint("loadCustomItems: query failed: " .. tostring(rows), "error")
        return list
    end
    if rows then
        for _, row in ipairs(rows) do
            list[#list + 1] = {
                id = row.id,
                name = row.name,
                prop = row.prop,
                category = row.category,
                description = row.description,
                price = row.price,
                image = row.image,
                stock = row.stock,
                unlimited_stock = row.unlimited_stock == 1 or row.unlimited_stock == true,
            }
        end
    end
    return list
end

function rebuildFurnitureRuntime()
    snapshotFurnitureSource()

    local disabledIds = loadDisabledIdsSet()
    local overrides = loadOverridesMap()
    local customs = loadCustomItems()

    local result = {}
    local usedIds = {}

    for _, item in ipairs(CFG_FURNITURE_SOURCE) do
        if not disabledIds[item.id] then
            local copy = {}
            for k, v in pairs(item) do
                copy[k] = v
            end
            local ov = overrides[item.id]
            if ov then
                if ov.name ~= nil then copy.name = ov.name end
                if ov.category ~= nil then copy.category = ov.category end
                if ov.description ~= nil then copy.description = ov.description end
                if ov.price ~= nil then copy.price = ov.price end
                if ov.image ~= nil then copy.image = ov.image end
                if ov.stock ~= nil then copy.stock = ov.stock end
                if ov.unlimited_stock ~= nil then
                    copy.unlimited_stock = ov.unlimited_stock == 1 or ov.unlimited_stock == true
                end
            end
            result[#result + 1] = copy
            usedIds[item.id] = true
        end
    end

    local skippedCustom = 0
    for _, custom in ipairs(customs) do
        if usedIds[custom.id] then
            skippedCustom = skippedCustom + 1
            DebugPrint(string.format(
                "rebuildFurnitureRuntime: custom id=%d conflita com config; ignorando custom",
                custom.id), "warning")
        else
            result[#result + 1] = custom
            usedIds[custom.id] = true
        end
    end

    CFG['furniture'] = result

    DebugPrint(string.format(
        "Furniture runtime rebuilt: %d base, %d disabled, %d overrides, %d custom (%d skipped)",
        #CFG_FURNITURE_SOURCE,
        (function()
            local c = 0
            for _ in pairs(disabledIds) do c = c + 1 end
            return c
        end)(),
        (function()
            local c = 0
            for _ in pairs(overrides) do c = c + 1 end
            return c
        end)(),
        #customs,
        skippedCustom), "info")
end

function initFurnitureRuntime()
    snapshotFurnitureSource()
    rebuildFurnitureRuntime()
end

local furnitureLocks = {}

function acquireFurnitureLock(user_id)
    while furnitureLocks[user_id] do
        Wait(50)
    end
    furnitureLocks[user_id] = true
end

function releaseFurnitureLock(user_id)
    furnitureLocks[user_id] = nil
end

function readFurnitureInventory(user_id)
    local cached = Cache.getUserFurniture(user_id)
    if cached then
        local clone = {}
        for i, v in ipairs(cached) do
            clone[i] = v
        end
        return clone
    end

    local result = exports.oxmysql:query_async(
        "SELECT furniture FROM ds_homes_furniture WHERE user_id = ?",
        { user_id })
    local list = {}
    if result and result[1] and result[1].furniture then
        list = json.decode(result[1].furniture) or {}
    end
    Cache.setUserFurniture(user_id, list)
    return list
end

function saveFurnitureInventory(user_id, list)
    local encoded = json.encode(list)
    exports.oxmysql:query_async(
        "INSERT INTO ds_homes_furniture (user_id, furniture) VALUES (?, ?) ON DUPLICATE KEY UPDATE furniture = VALUES(furniture)",
        { user_id, encoded })
    Cache.setUserFurniture(user_id, list)
end

lib.callback.register('homes:saveFurniturePlacement', function(source, data)
    local user_id = Adapter:getUserId(source)

    if not user_id then
        return { success = false, message = _L('user_not_found') }
    end

    local playerHome = playersInsideHomes[user_id]
    if not playerHome or not playerHome.homeName then
        return { success = false, message = _L('not_inside_home') }
    end

    local homeName = playerHome.homeName
    local homeOwnerId = playerHome.ownerId
    local isOwner = (user_id == homeOwnerId)

    if not isOwner and not playerHome.canFurnish then
        return { success = false, message = _L('no_permission_furnish') }
    end

    local furnitureProp = data.prop
    local offset = data.offset

    if not furnitureProp or not offset then
        return { success = false, message = _L('invalid_data') }
    end

    acquireFurnitureLock(user_id)

    local userHome = exports.oxmysql:query_async("SELECT name, furniture FROM ds_homes WHERE user_id = ? AND name = ?", {
        homeOwnerId,
        homeName
    })

    if not userHome or not userHome[1] then
        releaseFurnitureLock(user_id)
        return { success = false, message = _L('home_not_found') }
    end

    local propertyName = userHome[1].name

    local inventoryList = readFurnitureInventory(user_id)

    if #inventoryList == 0 then
        releaseFurnitureLock(user_id)
        return { success = false, message = _L('furniture_not_in_inventory') }
    end

    local foundIndex = nil
    local furniturePropStr = tostring(furnitureProp)

    for i, prop in ipairs(inventoryList) do
        if tostring(prop) == furniturePropStr then
            foundIndex = i
            break
        end
    end

    if not foundIndex then
        releaseFurnitureLock(user_id)
        DebugPrint(string.format("Móvel '%s' não encontrado no inventário. Inventário: %s", furniturePropStr,
            json.encode(inventoryList)), "warning")
        return { success = false, message = _L('furniture_not_in_inventory') }
    end

    table.remove(inventoryList, foundIndex)
    saveFurnitureInventory(user_id, inventoryList)

    local placedFurniture = {}
    if userHome[1].furniture and userHome[1].furniture ~= "" then
        placedFurniture = json.decode(userHome[1].furniture) or {}
    end

    table.insert(placedFurniture, {
        prop = furnitureProp,
        offset = json.decode(offset)
    })

    exports.oxmysql:query_async("UPDATE ds_homes SET furniture = ? WHERE user_id = ? AND name = ?", {
        json.encode(placedFurniture),
        homeOwnerId,
        homeName
    })

    Cache.invalidateUserHome(homeOwnerId)

    releaseFurnitureLock(user_id)

    DebugPrint(string.format("User_id %d posicionou móvel '%s' na propriedade '%s'", user_id, furnitureProp, propertyName),
        "success")

    Logs.furniture("posicionar", user_id, {
      { name = "Móvel", value = furnitureProp, inline = true },
      { name = "Propriedade", value = propertyName, inline = true },
    })

    return {
        success = true,
        message = _L('furniture_placed')
    }
end)

lib.callback.register('homes:getPlacedFurniture', function(source, targetUserId, homeName)
    local user_id = Adapter:getUserId(source)

    if not user_id then
        return {}
    end

    local homeOwnerId = tonumber(targetUserId) or user_id

    if not homeName or homeName == "" then
        local playerHome = playersInsideHomes[user_id]
        if playerHome then
            homeName = playerHome.homeName
        end
    end

    DebugPrint(
        string.format("getPlacedFurniture: user_id=%d, targetUserId=%s, homeOwnerId=%d, homeName=%s",
            user_id, tostring(targetUserId), homeOwnerId, tostring(homeName)),
        "info")

    if not homeName or homeName == "" then
        DebugPrint("homeName não fornecido para getPlacedFurniture", "warning")
        return {}
    end

    local userHome = exports.oxmysql:query_async("SELECT furniture FROM ds_homes WHERE user_id = ? AND name = ?", {
        homeOwnerId,
        homeName
    })

    if not userHome or not userHome[1] then
        DebugPrint(string.format("Nenhuma casa encontrada para user_id %d", homeOwnerId), "warning")
        return {}
    end

    if not userHome[1].furniture or userHome[1].furniture == "" then
        DebugPrint(string.format("Casa de user_id %d não possui móveis posicionados", homeOwnerId), "info")
        return {}
    end

    local furnitureList = json.decode(userHome[1].furniture) or {}

    DebugPrint(
        string.format("Carregados %d móveis para user_id %d (solicitado por user_id %d)", #furnitureList, homeOwnerId,
            user_id),
        "info")

    return furnitureList
end)

lib.callback.register('homes:removeFurniturePlacement', function(source, data)
    local user_id = Adapter:getUserId(source)

    if not user_id then
        return { success = false, message = _L('user_not_found') }
    end

    local playerHome = playersInsideHomes[user_id]
    if not playerHome or not playerHome.homeName then
        return { success = false, message = _L('not_inside_home') }
    end

    local homeName = playerHome.homeName
    local homeOwnerId = playerHome.ownerId
    local isOwner = (user_id == homeOwnerId)

    if not isOwner and not playerHome.canFurnish then
        return { success = false, message = _L('no_permission_remove') }
    end

    local furnitureIndex = data.furnitureIndex

    if not furnitureIndex then
        return { success = false, message = _L('invalid_data') }
    end

    acquireFurnitureLock(user_id)

    local userHome = exports.oxmysql:query_async("SELECT furniture FROM ds_homes WHERE user_id = ? AND name = ?", {
        homeOwnerId,
        homeName
    })

    if not userHome or not userHome[1] then
        releaseFurnitureLock(user_id)
        return { success = false, message = _L('home_not_found') }
    end

    local placedFurniture = {}
    if userHome[1].furniture and userHome[1].furniture ~= "" then
        placedFurniture = json.decode(userHome[1].furniture) or {}
    end

    if furnitureIndex < 1 or furnitureIndex > #placedFurniture then
        releaseFurnitureLock(user_id)
        DebugPrint(string.format("Índice %d inválido. Total de móveis: %d", furnitureIndex, #placedFurniture), "error")
        return { success = false, message = _L('furniture_not_found') }
    end

    local furnitureProp = placedFurniture[furnitureIndex].prop

    DebugPrint(string.format("Removendo móvel índice %d: %s", furnitureIndex, furnitureProp), "info")

    table.remove(placedFurniture, furnitureIndex)

    exports.oxmysql:query_async("UPDATE ds_homes SET furniture = ? WHERE user_id = ? AND name = ?", {
        json.encode(placedFurniture),
        homeOwnerId,
        homeName
    })

    local inventoryList = readFurnitureInventory(user_id)

    table.insert(inventoryList, furnitureProp)

    saveFurnitureInventory(user_id, inventoryList)

    Cache.invalidateUserHome(homeOwnerId)

    releaseFurnitureLock(user_id)

    DebugPrint(string.format("User_id %d removeu móvel '%s'", user_id, furnitureProp), "success")

    Logs.furniture("remover", user_id, {
      { name = "Móvel", value = furnitureProp, inline = true },
      { name = "Propriedade", value = homeName, inline = true },
    })

    return {
        success = true,
        message = _L('furniture_removed_inventory')
    }
end)

local function buildValidFurnitureProps()
    local validProps = {}
    if not CFG['furniture'] then
        return validProps
    end
    for _, item in ipairs(CFG['furniture']) do
        if item.prop then
            validProps[item.prop] = true
        end
    end
    return validProps
end

local function cleanupUserFurnitureInventory(user_id, validProps)
    local inventory = readFurnitureInventory(user_id)
    local cleaned = {}
    local removed = {}

    for _, prop in ipairs(inventory) do
        if validProps[prop] then
            cleaned[#cleaned + 1] = prop
        else
            removed[#removed + 1] = prop
        end
    end

    if #removed > 0 then
        saveFurnitureInventory(user_id, cleaned)
    end

    return cleaned, removed
end

local function cleanupUserPlacedFurniture(user_id, validProps)
    local removedPerHome = {}

    local homes = exports.oxmysql:query_async(
        "SELECT id, name, furniture FROM ds_homes WHERE user_id = ?",
        { user_id })

    if not homes then
        return removedPerHome
    end

    local anyHomeChanged = false

    for _, home in ipairs(homes) do
        if home.furniture and home.furniture ~= "" and home.furniture ~= "[]" then
            local ok, placed = pcall(json.decode, home.furniture)
            if not ok or type(placed) ~= "table" then
                DebugPrint(string.format(
                    "Falha ao decodificar furniture da casa id=%s name=%s; pulando",
                    tostring(home.id), tostring(home.name)), "error")
            else
                local cleaned = {}
                local removed = {}

                for _, entry in ipairs(placed) do
                    if entry and entry.prop and validProps[entry.prop] then
                        cleaned[#cleaned + 1] = entry
                    elseif entry and entry.prop then
                        removed[#removed + 1] = entry.prop
                    end
                end

                if #removed > 0 then
                    exports.oxmysql:query_async(
                        "UPDATE ds_homes SET furniture = ? WHERE id = ?",
                        { json.encode(cleaned), home.id })
                    removedPerHome[home.name] = removed
                    anyHomeChanged = true
                end
            end
        end
    end

    if anyHomeChanged then
        Cache.invalidateUserHome(user_id)
    end

    return removedPerHome
end

lib.callback.register('homes:getUserFurniture', function(source)
    local user_id = Adapter:getUserId(source)

    if not user_id then return {} end

    if not CFG['furniture'] then
        DebugPrint(string.format("CFG['furniture'] indisponível; pulando saneamento para user_id=%d", user_id), "warning")
        return {}
    end

    local validProps = buildValidFurnitureProps()

    acquireFurnitureLock(user_id)

    local ok, cleanedInventory, removedInventory, removedPlaced = pcall(function()
        local cleaned, removed = cleanupUserFurnitureInventory(user_id, validProps)
        local placed = cleanupUserPlacedFurniture(user_id, validProps)
        return cleaned, removed, placed
    end)

    releaseFurnitureLock(user_id)

    if not ok then
        DebugPrint(string.format("Erro no saneamento de mobília para user_id=%d: %s", user_id, tostring(cleanedInventory)), "error")
        return {}
    end

    local inventoryRemovedCount = #removedInventory
    local placedRemovedCount = 0
    for _, removedList in pairs(removedPlaced) do
        placedRemovedCount = placedRemovedCount + #removedList
    end

    if inventoryRemovedCount > 0 or placedRemovedCount > 0 then
        local logFields = {}
        if inventoryRemovedCount > 0 then
            logFields[#logFields + 1] = {
                name = "Inventario",
                value = table.concat(removedInventory, ", "),
                inline = false,
            }
        end
        for homeName, removedList in pairs(removedPlaced) do
            logFields[#logFields + 1] = {
                name = "Casa: " .. tostring(homeName),
                value = table.concat(removedList, ", "),
                inline = false,
            }
        end
        Logs.furniture("limpar_config", user_id, logFields)

        DebugPrint(string.format(
            "Saneamento de config aplicado para user_id=%d: %d removidos do inventário, %d removidos de casas",
            user_id, inventoryRemovedCount, placedRemovedCount), "info")
    end

    local furnitureItems = {}
    for _, prop in ipairs(cleanedInventory) do
        for _, item in ipairs(CFG['furniture']) do
            if item.prop == prop then
                furnitureItems[#furnitureItems + 1] = {
                    prop = item.prop,
                    name = item.name,
                    image = item.image,
                    category = item.category,
                }
                break
            end
        end
    end

    DebugPrint(string.format("User_id %d possui %d móveis no inventário", user_id, #furnitureItems), "info")

    return furnitureItems
end)

lib.callback.register('homes:purchaseFurniture', function(source, data)
    local user_id = Adapter:getUserId(source)

    if not user_id then return { success = false, message = _L('user_not_found') } end

    local furnitureId = tonumber(data.furnitureId)

    if not CFG['furniture'] then
        return { success = false, message = _L('furniture_system_unavailable') }
    end

    local furniture = nil
    for _, item in ipairs(CFG['furniture']) do
        if item.id == furnitureId then
            furniture = item
            break
        end
    end

    if not furniture then
        return { success = false, message = _L('furniture_not_found') }
    end

    if not furniture.unlimited_stock then
        local stockData = exports.oxmysql:query_async(
            "SELECT current_stock FROM ds_homes_furniture_stock WHERE furniture_id = ?",
            { furniture.id }
        )

        local currentStock = 0
        if stockData and stockData[1] then
            currentStock = stockData[1].current_stock
        else
            currentStock = furniture.stock or 0
            exports.oxmysql:query_async(
                "INSERT INTO ds_homes_furniture_stock (furniture_id, current_stock) VALUES (?, ?)",
                { furniture.id, currentStock }
            )
        end

        if currentStock <= 0 then
            return { success = false, message = _L('out_of_stock') }
        end
    end

    if not Payment.process(user_id, furniture.price, Payment.getMethod(data)) then
        return { success = false, message = _L('not_enough_money') }
    end

    acquireFurnitureLock(user_id)

    local furnitureList = readFurnitureInventory(user_id)

    table.insert(furnitureList, furniture.prop)

    saveFurnitureInventory(user_id, furnitureList)

    if not furniture.unlimited_stock then
        exports.oxmysql:query_async(
            "UPDATE ds_homes_furniture_stock SET current_stock = current_stock - 1 WHERE furniture_id = ?",
            { furniture.id }
        )
    end

    releaseFurnitureLock(user_id)

    DebugPrint(
        string.format("User_id %d comprou móvel '%s' (%s) por $%d", user_id, furniture.name, furniture.prop,
            furniture.price),
        "success")

    Logs.furniture("comprar", user_id, {
      { name = "Móvel", value = furniture.name, inline = true },
      { name = "Prop", value = furniture.prop, inline = true },
      { name = "Preço", value = string.format("$%s", furniture.price), inline = true },
    })

    return {
        success = true,
        message = _L('furniture_added_inventory', furniture.name)
    }
end)

lib.callback.register('homes:getFurnitureDetails', function(source, furnitureId)
    local user_id = Adapter:getUserId(source)

    if not user_id then return nil end

    if not CFG['furniture'] then return nil end

    local furniture = nil
    for _, item in ipairs(CFG['furniture']) do
        if item.id == furnitureId then
            furniture = item
            break
        end
    end

    if not furniture then return nil end

    local currentStock = furniture.stock or 0
    local unlimitedStock = furniture.unlimited_stock or false

    if not unlimitedStock then
        local stockData = exports.oxmysql:query_async(
            "SELECT current_stock FROM ds_homes_furniture_stock WHERE furniture_id = ?",
            { furniture.id }
        )

        if stockData and stockData[1] then
            currentStock = stockData[1].current_stock
        else
            exports.oxmysql:query_async(
                "INSERT INTO ds_homes_furniture_stock (furniture_id, current_stock) VALUES (?, ?)",
                { furniture.id, currentStock }
            )
        end
    end

    DebugPrint(string.format("User_id %d visualizando móvel '%s'", user_id, furniture.name), "info")

    return {
        id = furniture.id,
        name = furniture.name,
        image = furniture.image,
        price = furniture.price,
        priceValue = furniture.price,
        category = furniture.category,
        description = furniture.description,
        stock = currentStock,
        unlimited_stock = unlimitedStock,
        features = {
            _L('furniture_feature_exclusive'),
            _L('furniture_feature_quality'),
            _L('furniture_feature_design'),
            _L('furniture_feature_durability')
        }
    }
end)

CreateThread(function()
    Wait(3000)
    initFurnitureRuntime()
end)

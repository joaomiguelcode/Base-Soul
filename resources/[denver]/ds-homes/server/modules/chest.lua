local chestLocks = {}

local function acquireChestLock(key)
  while chestLocks[key] do
    Wait(50)
  end
  chestLocks[key] = true
end

local function releaseChestLock(key)
  chestLocks[key] = nil
end

lib.callback.register('homes:canOpenChest', function(source)
  local user_id = Adapter:getUserId(source)

  if not user_id then
    return { success = false, message = _L('user_not_found') }
  end

  if not playersInsideHomes[user_id] then
    return { success = false, message = _L('not_inside_home') }
  end

  local homeOwnerId = playersInsideHomes[user_id].ownerId
  local currentHomeName = playersInsideHomes[user_id].homeName
  local chestKey = homeOwnerId .. ":" .. currentHomeName

  local userHome = exports.oxmysql:query_async("SELECT name, residents FROM ds_homes WHERE user_id = ? AND name = ?", {
    homeOwnerId, currentHomeName
  })

  if not userHome or not userHome[1] then
    return { success = false, message = _L('home_not_found') }
  end

  local isOwner = (user_id == homeOwnerId)
  local isResident = false

  if not isOwner and userHome[1].residents and userHome[1].residents ~= "" then
    local residents = normalizeResidents(json.decode(userHome[1].residents) or {})
    for _, resident in ipairs(residents) do
      if resident.id == user_id then
        if not resident.canAccessChest then
          return { success = false, message = _L('no_chest_permission') }
        end
        isResident = true
        break
      end
    end
  end

  if not isOwner and not isResident then
    return { success = false, message = _L('no_chest_access') }
  end

  if chestsInUse[chestKey] and chestsInUse[chestKey] ~= user_id then
    return { success = false, message = _L('chest_in_use') }
  end

  chestsInUse[chestKey] = user_id
  DebugPrint(string.format("User_id %d abriu o baú da casa (dono: %d)", user_id, homeOwnerId), "info")

  return { success = true }
end)

RegisterNetEvent('homes:closeChest', function()
  local user_id = Adapter:getUserId(source)
  if not user_id then return end

  if playersInsideHomes[user_id] then
    local homeOwnerId = playersInsideHomes[user_id].ownerId
    local currentHomeName = playersInsideHomes[user_id].homeName
    local chestKey = homeOwnerId .. ":" .. currentHomeName
    if chestsInUse[chestKey] == user_id then
      chestsInUse[chestKey] = nil
      DebugPrint(string.format("User_id %d fechou o baú da casa (dono: %d)", user_id, homeOwnerId), "info")
    end
  end
end)

local function getBuildingName(fullName)
  local buildingName = fullName:match("^(.-)%s*%-%s*Apt%s+%d+$")
  return buildingName or fullName
end

lib.callback.register('homes:getChestItems', function(source)
  local user_id = Adapter:getUserId(source)

  if not user_id then
    return { items = {}, currentWeight = 0, maxWeight = 500 }
  end

  if not playersInsideHomes[user_id] then
    return { items = {}, currentWeight = 0, maxWeight = 500 }
  end

  local homeOwnerId = playersInsideHomes[user_id].ownerId
  local currentHomeName = playersInsideHomes[user_id].homeName

  local userHome = exports.oxmysql:query_async(
    "SELECT name, chest, chest_storage_upgrade FROM ds_homes WHERE user_id = ? AND name = ?", {
      homeOwnerId, currentHomeName
    })

  if not userHome or not userHome[1] then
    return { items = {}, currentWeight = 0, maxWeight = 500 }
  end

  local buildingName = getBuildingName(userHome[1].name)

  local homeConfig = nil
  for _, home in ipairs(CFG['homes']) do
    if home.name == buildingName then
      homeConfig = home
      break
    end
  end

  if not homeConfig then
    return { items = {}, currentWeight = 0, maxWeight = 500 }
  end

  local interiorConfig = CFG['interiors'][homeConfig.interior]
  local baseStorage = interiorConfig and interiorConfig.storage or 500
  local upgradeStorage = userHome[1].chest_storage_upgrade or 0
  local maxWeight = baseStorage + upgradeStorage

  local chestItems = {}
  local currentWeight = 0

  if userHome[1].chest and userHome[1].chest ~= "" then
    chestItems = json.decode(userHome[1].chest) or {}
  end

  local formattedItems = {}
  for item, quantity in pairs(chestItems) do
    if quantity > 0 then
      local itemData = Adapter:getItemDefinition(item)
      local itemName = itemData and itemData.name or item
      local itemWeight = itemData and itemData.weight or 0
      local itemImage = Adapter:getItemImage(item)

      local totalWeight = itemWeight * quantity
      currentWeight = currentWeight + totalWeight

      table.insert(formattedItems, {
        item = item,
        itemName = itemName,
        quantity = quantity,
        weight = itemWeight,
        image = itemImage
      })
    end
  end

  return {
    items = formattedItems,
    currentWeight = currentWeight,
    maxWeight = maxWeight
  }
end)

lib.callback.register('homes:addItemToChest', function(source, data)
  local user_id = Adapter:getUserId(source)

  if not user_id then
    DebugPrint("homes:addItemToChest - user_id not found for source " .. source, "error")
    return { success = false, message = _L('user_not_found') }
  end

  if not playersInsideHomes[user_id] then
    DebugPrint("homes:addItemToChest - user_id " .. user_id .. " not inside any home", "warn")
    return { success = false, message = _L('not_inside_home') }
  end

  local homeOwnerId = playersInsideHomes[user_id].ownerId
  local currentHomeName = playersInsideHomes[user_id].homeName
  local chestKey = homeOwnerId .. ":" .. currentHomeName

  if chestsInUse[chestKey] ~= user_id then
    return { success = false, message = _L('chest_in_use') }
  end

  local item = data.item
  local quantity = tonumber(data.quantity)

  if not item or not quantity or quantity <= 0 or quantity ~= math.floor(quantity) or quantity > 10000000 then
    DebugPrint("homes:addItemToChest - invalid item/quantity from user_id " .. user_id, "warn")
    return { success = false, message = _L('invalid_data') }
  end

  if not Adapter:canStoreItem(user_id, item) then
    DebugPrint("homes:addItemToChest - user_id " .. user_id .. " cannot store item " .. tostring(item), "warn")
    return { success = false, message = _L('cannot_store_item') }
  end

  acquireChestLock(chestKey)

  local userHome = exports.oxmysql:query_async(
    "SELECT name, chest, chest_storage_upgrade FROM ds_homes WHERE user_id = ? AND name = ?", {
      homeOwnerId, currentHomeName
    })

  if not userHome or not userHome[1] then
    releaseChestLock(chestKey)
    DebugPrint("homes:addItemToChest - home not found for owner " .. homeOwnerId, "error")
    return { success = false, message = _L('home_not_found') }
  end

  local buildingName = getBuildingName(userHome[1].name)

  local homeConfig = nil
  for _, home in ipairs(CFG['homes']) do
    if home.name == buildingName then
      homeConfig = home
      break
    end
  end

  if not homeConfig then
    releaseChestLock(chestKey)
    DebugPrint("homes:addItemToChest - homeConfig missing for home " .. buildingName, "error")
    return { success = false, message = _L('home_not_found') }
  end

  local interiorConfig = CFG['interiors'][homeConfig.interior]
  local baseStorage = interiorConfig and interiorConfig.storage or 500
  local upgradeStorage = userHome[1].chest_storage_upgrade or 0
  local maxWeight = baseStorage + upgradeStorage

  local chestItems = {}
  if userHome[1].chest and userHome[1].chest ~= "" then
    chestItems = json.decode(userHome[1].chest) or {}
  end

  local currentWeight = 0
  for chestItem, qty in pairs(chestItems) do
    if qty > 0 then
      local itemData = Adapter:getItemDefinition(chestItem)
      local itemWeight = itemData and itemData.weight or 0
      currentWeight = currentWeight + (itemWeight * qty)
    end
  end

  local itemData = Adapter:getItemDefinition(item)
  local itemWeight = itemData and itemData.weight or 0
  local newWeight = currentWeight + (itemWeight * quantity)

  if newWeight > maxWeight then
    releaseChestLock(chestKey)
    DebugPrint("homes:addItemToChest - weight limit exceeded: " .. newWeight ..
      "/" .. maxWeight .. " for owner " .. homeOwnerId, "warn")
    return { success = false, message = _L('chest_weight_exceeded') }
  end

  local function countItem(uid, itemName)
    local inv = Adapter:getInventory(uid)
    local total = 0
    if inv then
      for _, v in pairs(inv) do
        if v.item == itemName then
          total = total + v.amount
        end
      end
    end
    return total
  end

  local beforeAmount = countItem(user_id, item)
  Adapter:tryGetInventoryItem(user_id, item, quantity)
  local afterAmount = countItem(user_id, item)
  local removed = beforeAmount - afterAmount

  if removed == 0 then
    releaseChestLock(chestKey)
    return { success = false, message = _L('error_remove_from_inventory') }
  end

  chestItems[item] = (chestItems[item] or 0) + removed

  exports.oxmysql:query_async("UPDATE ds_homes SET chest = ? WHERE user_id = ? AND name = ?", {
    json.encode(chestItems),
    homeOwnerId,
    currentHomeName
  })

  Cache.invalidateUserHome(homeOwnerId)
  releaseChestLock(chestKey)

  DebugPrint(
    string.format("User_id %d adicionou %dx %s ao baú da casa (dono: %d)", user_id, removed, item, homeOwnerId),
    "success")

  Logs.chest("guardar_item", user_id, homeOwnerId, currentHomeName, {
    { name = "Item", value = itemData and itemData.name or item, inline = true },
    { name = "Quantidade", value = tostring(removed), inline = true },
  })

  return {
    success = true,
    message = _L('item_added_to_chest', removed, itemData and itemData.name or item)
  }
end)

lib.callback.register('homes:removeItemFromChest', function(source, data)
  local user_id = Adapter:getUserId(source)

  if not user_id then
    return { success = false, message = _L('user_not_found') }
  end

  if not playersInsideHomes[user_id] then
    return { success = false, message = _L('not_inside_home') }
  end

  local homeOwnerId = playersInsideHomes[user_id].ownerId
  local currentHomeName = playersInsideHomes[user_id].homeName
  local chestKey = homeOwnerId .. ":" .. currentHomeName

  if chestsInUse[chestKey] ~= user_id then
    return { success = false, message = _L('chest_in_use') }
  end

  local item = data.item
  local quantity = tonumber(data.quantity)

  if not item or not quantity or quantity <= 0 or quantity ~= math.floor(quantity) or quantity > 10000000 then
    return { success = false, message = _L('invalid_data') }
  end

  acquireChestLock(chestKey)

  local userHome = exports.oxmysql:query_async("SELECT chest FROM ds_homes WHERE user_id = ? AND name = ?", {
    homeOwnerId, currentHomeName
  })

  if not userHome or not userHome[1] then
    releaseChestLock(chestKey)
    return { success = false, message = _L('home_not_found') }
  end

  local chestItems = {}
  if userHome[1].chest and userHome[1].chest ~= "" then
    chestItems = json.decode(userHome[1].chest) or {}
  end

  if not chestItems[item] or chestItems[item] <= 0 then
    releaseChestLock(chestKey)
    return { success = false, message = _L('insufficient_quantity_chest') }
  end

  if quantity > chestItems[item] then
    quantity = chestItems[item]
  end

  local itemWeight = Adapter:getItemWeight(item) or 0
  local totalWeight = itemWeight * quantity

  if not Adapter:computeInvWeight(user_id, totalWeight) then
    releaseChestLock(chestKey)
    return { success = false, message = _L('no_inventory_space') }
  end

  Adapter:giveInventoryItem(user_id, item, quantity)
  chestItems[item] = chestItems[item] - quantity

  if chestItems[item] <= 0 then
    chestItems[item] = nil
  end

  exports.oxmysql:query_async("UPDATE ds_homes SET chest = ? WHERE user_id = ? AND name = ?", {
    json.encode(chestItems),
    homeOwnerId,
    currentHomeName
  })

  Cache.invalidateUserHome(homeOwnerId)
  releaseChestLock(chestKey)

  DebugPrint(
    string.format("User_id %d removeu %dx %s do baú da casa (dono: %d)", user_id, quantity, item, homeOwnerId),
    "success")

  Logs.chest("retirar_item", user_id, homeOwnerId, currentHomeName, {
    { name = "Item", value = item, inline = true },
    { name = "Quantidade", value = tostring(quantity), inline = true },
  })

  return {
    success = true,
    message = _L('item_removed_from_chest', quantity, item)
  }
end)

lib.callback.register('homes:getPlayerInventory', function(source)
  local user_id = Adapter:getUserId(source)

  if not user_id then
    return { success = false, message = _L('user_not_found') }
  end

  local inventory = Adapter:getInventory(user_id)
  local playerInventory = {}
  for k, v in pairs(inventory) do
    table.insert(playerInventory, {
      item = v.item,
      itemName = Adapter:getItemName(v.item),
      quantity = v.amount,
      weight = Adapter:getItemWeight(v.item) or 0,
      image = Adapter:getItemImage(v.item),
    })
  end
  return { success = true, items = playerInventory }
end)

lib.callback.register('homes:upgradeChestStorage', function(source, data)
  local user_id = Adapter:getUserId(source)

  if not user_id then
    return { success = false, message = _L('user_not_found') }
  end

  if not playersInsideHomes[user_id] then
    return { success = false, message = _L('not_inside_home') }
  end

  local currentHomeName = playersInsideHomes[user_id].homeName

  local chestCfg = CFG['preferences'].chestUpgrade or {}
  local upgradeAmount = tonumber(data.upgradeAmount)
  local minUpgrade = chestCfg.minUpgradeKg or 10
  local maxUpgrade = chestCfg.maxUpgradeKg or 500

  if not upgradeAmount or upgradeAmount < minUpgrade then
    return { success = false, message = _L('chest_min_upgrade', minUpgrade) }
  end

  local userHome = exports.oxmysql:query_async(
    "SELECT name, chest_storage_upgrade FROM ds_homes WHERE user_id = ? AND name = ?", {
      user_id, currentHomeName
    })

  if not userHome or not userHome[1] then
    return { success = false, message = _L('no_home_owned') }
  end

  local currentUpgrade = userHome[1].chest_storage_upgrade or 0

  if currentUpgrade >= maxUpgrade then
    return { success = false, message = _L('chest_max_reached', maxUpgrade) }
  end

  if currentUpgrade + upgradeAmount > maxUpgrade then
    upgradeAmount = maxUpgrade - currentUpgrade
  end

  local upgradePrice = chestCfg.pricePerKg or CFG['interiors'].upgradePrice or 1500
  local totalPrice = upgradeAmount * upgradePrice

  if not Payment.process(user_id, totalPrice, Payment.getMethod(data)) then
    return { success = false, message = _L('not_enough_money_required', totalPrice) }
  end

  local newUpgrade = currentUpgrade + upgradeAmount

  exports.oxmysql:query_async("UPDATE ds_homes SET chest_storage_upgrade = ? WHERE user_id = ? AND name = ?", {
    newUpgrade,
    user_id,
    currentHomeName
  })

  Cache.invalidateUserHome(user_id)

  DebugPrint(
    string.format("User_id %d fez upgrade do baú em %dkg por $%d (total: %dkg)", user_id, upgradeAmount, totalPrice,
      newUpgrade),
    "success")

  Logs.chest("upgrade", user_id, user_id, currentHomeName, {
    { name = "Upgrade", value = string.format("+%dkg", upgradeAmount), inline = true },
    { name = "Total", value = string.format("%dkg", newUpgrade), inline = true },
    { name = "Preço", value = string.format("$%s", totalPrice), inline = true },
  })

  return {
    success = true,
    message = _L('chest_expanded', upgradeAmount, newUpgrade)
  }
end)

lib.callback.register('homes:getChestUpgradeInfo', function(source)
  local user_id = Adapter:getUserId(source)

  if not user_id then
    return { success = false, currentUpgrade = 0, upgradePrice = 500 }
  end

  if not playersInsideHomes[user_id] then
    return { success = false, currentUpgrade = 0, upgradePrice = 500 }
  end

  local currentHomeName = playersInsideHomes[user_id].homeName

  local userHome = exports.oxmysql:query_async(
    "SELECT name, chest_storage_upgrade FROM ds_homes WHERE user_id = ? AND name = ?", {
      user_id, currentHomeName
    })

  local currentUpgrade = 0
  if userHome and userHome[1] then
    currentUpgrade = userHome[1].chest_storage_upgrade or 0
  end

  local chestCfg = CFG['preferences'].chestUpgrade or {}
  local upgradePrice = chestCfg.pricePerKg or CFG['interiors'].upgradePrice or 1500
  local maxUpgrade = chestCfg.maxUpgradeKg or 500
  local minUpgrade = chestCfg.minUpgradeKg or 10

  return {
    success = true,
    currentUpgrade = currentUpgrade,
    upgradePrice = upgradePrice,
    maxUpgrade = maxUpgrade,
    minUpgrade = minUpgrade
  }
end)

local registeredStashes = {}

local function buildChestCtx(homeOwnerId, homeName)
    local userHome = exports.oxmysql:query_async(
        "SELECT name, chest_storage_upgrade FROM ds_homes WHERE user_id = ? AND name = ?",
        { homeOwnerId, homeName })

    if not userHome or not userHome[1] then
        return nil
    end

    local buildingName = getBuildingName(userHome[1].name)

    local homeConfig = nil
    for _, home in ipairs(CFG['homes']) do
        if home.name == buildingName then
            homeConfig = home
            break
        end
    end

    if not homeConfig then
        return nil
    end

    local interiorConfig = CFG['interiors'][homeConfig.interior]
    local baseStorage = interiorConfig and interiorConfig.storage or 500
    local upgradeStorage = userHome[1].chest_storage_upgrade or 0

    return {
        stashId      = "dshomes:" .. tostring(homeOwnerId) .. ":" .. homeName,
        ownerId      = homeOwnerId,
        homeName     = homeName,
        buildingName = buildingName,
        maxWeight    = baseStorage + upgradeStorage,
        maxSlots     = CFG['preferences'].defaultChestSlots or 50,
    }
end

lib.callback.register('homes:openChest', function(source)
    local user_id = Adapter:getUserId(source)
    if not user_id then
        return { success = false, message = _L('user_not_found') }
    end

    if not playersInsideHomes[user_id] then
        return { success = false, message = _L('not_inside_home') }
    end

    local homeOwnerId = playersInsideHomes[user_id].ownerId
    local currentHomeName = playersInsideHomes[user_id].homeName
    local chestKey = homeOwnerId .. ":" .. currentHomeName

    local userHome = exports.oxmysql:query_async(
        "SELECT name, residents FROM ds_homes WHERE user_id = ? AND name = ?",
        { homeOwnerId, currentHomeName })

    if not userHome or not userHome[1] then
        return { success = false, message = _L('home_not_found') }
    end

    local isOwner = (user_id == homeOwnerId)
    local isResident = false

    if not isOwner and userHome[1].residents and userHome[1].residents ~= "" then
        local residents = normalizeResidents(json.decode(userHome[1].residents) or {})
        for _, resident in ipairs(residents) do
            if resident.id == user_id then
                if not resident.canAccessChest then
                    return { success = false, message = _L('no_chest_permission') }
                end
                isResident = true
                break
            end
        end
    end

    if not isOwner and not isResident then
        return { success = false, message = _L('no_chest_access') }
    end

    if chestsInUse[chestKey] and chestsInUse[chestKey] ~= user_id then
        return { success = false, message = _L('chest_in_use') }
    end

    local ctx = buildChestCtx(homeOwnerId, currentHomeName)
    if not ctx then
        return { success = false, message = _L('home_not_found') }
    end

    local mode = CFG['preferences'].chestProvider or "builtin"

    if mode ~= "builtin" and mode ~= "external" then
        DebugPrint(string.format("Unknown chestProvider '%s', falling back to builtin", tostring(mode)), "warning")
        mode = "builtin"
    end

    if mode == "external" then
        local hooks = CFG['chestHooks']
        if not hooks or type(hooks.onOpen) ~= "function" then
            DebugPrint("chestProvider=external but CFG['chestHooks'].onOpen is missing", "error")
            return { success = false, message = _L('chest_external_misconfigured') }
        end

        if hooks.onRegisterStash and not registeredStashes[ctx.stashId] then
            local okReg, errReg = pcall(hooks.onRegisterStash, ctx)
            if not okReg then
                DebugPrint("chest_hooks.onRegisterStash error: " .. tostring(errReg), "error")
            end
            registeredStashes[ctx.stashId] = true
        end

        local ok, result = pcall(hooks.onOpen, source, ctx)
        if not ok then
            DebugPrint("chest_hooks.onOpen error: " .. tostring(result), "error")
            return { success = false, message = _L('chest_external_error') }
        end
        result = result or { success = false }
        if result.success then
            chestsInUse[chestKey] = user_id
            DebugPrint(string.format("User_id %d abriu baú externo da casa (dono: %d)", user_id, homeOwnerId), "info")
        end
        result.ui = "external"
        return result
    end

    chestsInUse[chestKey] = user_id
    DebugPrint(string.format("User_id %d abriu baú builtin da casa (dono: %d)", user_id, homeOwnerId), "info")
    return { success = true, ui = "builtin" }
end)

local function dumpBuiltinChest(ctx)
    local row = exports.oxmysql:query_async(
        "SELECT chest FROM ds_homes WHERE user_id = ? AND name = ?",
        { ctx.ownerId, ctx.homeName })
    if not row or not row[1] or not row[1].chest or row[1].chest == "" then
        return { items = {}, source = "builtin" }
    end
    local decoded = json.decode(row[1].chest) or {}
    local items = {}
    for item, quantity in pairs(decoded) do
        if quantity and quantity > 0 then
            items[#items + 1] = { item = item, quantity = quantity }
        end
    end
    return { items = items, source = "builtin" }
end

RegisterCommand('dshomes:chest:export', function(source, args)
    if source ~= 0 then return end
    local ownerId = tonumber(args[1])
    local homeName = args[2]
    if not ownerId or not homeName or homeName == "" then
        print("Uso: dshomes:chest:export <ownerId> <homeName>")
        return
    end

    local ctx = buildChestCtx(ownerId, homeName)
    if not ctx then
        print("Casa nao encontrada para ownerId=" .. tostring(ownerId) .. " homeName=" .. tostring(homeName))
        return
    end

    local mode = CFG['preferences'].chestProvider or "builtin"
    local dump = nil

    if mode == "builtin" then
        dump = dumpBuiltinChest(ctx)
    else
        local hooks = CFG['chestHooks']
        if hooks and type(hooks.onDump) == "function" then
            local ok, result = pcall(hooks.onDump, ctx)
            if ok and result then
                dump = result
            else
                print("chest_hooks.onDump falhou: " .. tostring(result))
            end
        end
    end

    if dump then
        print(json.encode({ ctx = ctx, dump = dump }))
    else
        print("Dump indisponivel para este bau (mode=" .. tostring(mode) .. ")")
    end
end, false)

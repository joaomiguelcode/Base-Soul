local activeRobberies = {}
local robbedLocations = {}
local policeAlerts = {}

local function getOnlinePolice()
  local count = 0
  local police = Adapter:getUsersByPermission(CFG['preferences'].robbery.policePermission)

  for _, user_id in ipairs(police) do
    local source = Adapter:getUserSource(user_id)
    if source then
      count = count + 1
    end
  end

  return count
end

local function notifyPolice(spawnCoords, interior)
  local police = Adapter:getUsersByPermission(CFG['preferences'].robbery.policePermission)
  local interiorData = CFG['interiors'][interior]
  local title = interiorData and interiorData.title or _L('fallback_interior_title')

  for _, user_id in ipairs(police) do
    local source = Adapter:getUserSource(user_id)
    if source then
      TriggerClientEvent('homes:createPoliceAlert', source, spawnCoords, title)
    end
  end
end

local function generateRobberyRewards()
  local rewards = {}
  local robberyConfig = CFG['preferences'].robbery
  local itemCount = 0
  local maxItems = robberyConfig.maxItemsPerRobbery

  local availableItems = {}
  for _, itemData in ipairs(robberyConfig.robbableItems) do
    table.insert(availableItems, itemData)
  end

  while itemCount < maxItems and #availableItems > 0 do
    local randomIndex = math.random(1, #availableItems)
    local itemData = availableItems[randomIndex]

    if math.random(100) <= itemData.chance then
      local quantity = math.random(itemData.min, itemData.max)

      table.insert(rewards, {
        item = itemData.item,
        quantity = quantity
      })

      itemCount = itemCount + 1
    end

    table.remove(availableItems, randomIndex)
  end

  return rewards
end

lib.callback.register('homes:startRobbery', function(source, spawnCoords, locationIndex)
  local user_id = Adapter:getUserId(source)
  if not user_id then
    return { success = false, message = _L('user_not_found') }
  end

  local robberyConfig = CFG['preferences'].robbery

  if not robberyConfig.enabled then
    return { success = false, message = _L('robbery_disabled') }
  end

  if activeRobberies[user_id] then
    return { success = false, message = _L('already_robbing') }
  end

  local lastRobbery = robbedLocations[locationIndex]
  if lastRobbery and (os.time() - lastRobbery) < (robberyConfig.cooldownTime / 1000) then
    local remaining = math.ceil(((robberyConfig.cooldownTime / 1000) - (os.time() - lastRobbery)) / 60)
    return { success = false, message = _L('recently_robbed', remaining) }
  end

  local onlinePolice = getOnlinePolice()
  if onlinePolice < robberyConfig.minPoliceOnline then
    return { success = false, message = _L('insufficient_police', robberyConfig.minPoliceOnline) }
  end

  local hasItem = Adapter:tryGetInventoryItem(user_id, robberyConfig.requiredItem, 1)
  if not hasItem then
    local itemName = Adapter:getItemName(robberyConfig.requiredItem)
    return { success = false, message = _L('required_item', itemName) }
  end

  activeRobberies[user_id] = {
    locationIndex = locationIndex,
    startTime = os.time()
  }

  return { success = true }
end)

lib.callback.register('homes:completeRobbery', function(source, spawnCoords, locationIndex)
  local user_id = Adapter:getUserId(source)
  if not user_id then
    return { success = false, message = _L('user_not_found') }
  end

  local robberyData = activeRobberies[user_id]
  if not robberyData or robberyData.locationIndex ~= locationIndex then
    return { success = false, message = _L('invalid_robbery') }
  end

  activeRobberies[user_id] = nil
  robbedLocations[locationIndex] = os.time()

  local location = CFG['interiors'].robberyLocations[locationIndex]
  if not location then
    return { success = false, message = _L('invalid_location') }
  end

  local alertChance = location.policeAlertChance or CFG['preferences'].robbery.policeAlertChance
  if math.random(100) <= alertChance then
    notifyPolice(spawnCoords, location.interior)
  end

  if CFG['preferences'].notifications and CFG['preferences'].notifications.robberyAlert then
    local interiorData = CFG['interiors'][location.interior]
    local locationName = interiorData and interiorData.title or _L('fallback_interior_title')
    local allHomesWithInterior = exports.oxmysql:query_async(
      "SELECT user_id, name FROM ds_homes WHERE interior = ?",
      { location.interior }
    )
    if allHomesWithInterior then
      for _, home in ipairs(allHomesWithInterior) do
        Notifications.sendToResidents(home.user_id, home.name, 'negado', _L('notification_robbery_attempt', home.name), user_id)
      end
    end
  end

  local rewards = generateRobberyRewards()
  local rewardItems = {}

  for _, reward in ipairs(rewards) do
    Adapter:giveInventoryItem(user_id, reward.item, reward.quantity)
    local itemName = Adapter:getItemName(reward.item)
    table.insert(rewardItems, {
      name = itemName,
      quantity = reward.quantity
    })
  end

  local rewardText = ""
  for _, r in ipairs(rewardItems) do
    rewardText = rewardText .. string.format("%dx %s, ", r.quantity, r.name)
  end

  Logs.send("properties", "Roubo | Casa Roubada", {
    { name = "Ladrão", value = tostring(user_id), inline = true },
    { name = "Interior", value = location.interior, inline = true },
    { name = "Itens Roubados", value = rewardText ~= "" and rewardText or "Nenhum", inline = false },
  }, "red")

  return {
    success = true,
    rewards = rewardItems,
    message = _L('robbery_completed')
  }
end)

lib.callback.register('homes:cancelRobbery', function(source)
  local user_id = Adapter:getUserId(source)
  if user_id then
    activeRobberies[user_id] = nil
  end
  return { success = true }
end)

lib.callback.register('homes:getRobberyLocations', function(source)
  if not CFG['preferences'].robbery.enabled then
    return {}
  end

  local locations = {}
  for i, location in ipairs(CFG['interiors'].robberyLocations) do
    local isOnCooldown = false
    local remainingTime = 0

    local lastRobbery = robbedLocations[i]
    if lastRobbery then
      local elapsed = os.time() - lastRobbery
      local cooldown = CFG['preferences'].robbery.cooldownTime / 1000

      if elapsed < cooldown then
        isOnCooldown = true
        remainingTime = math.ceil((cooldown - elapsed) / 60)
      end
    end

    local isModInterior = location.isModInterior ~= false
    local coords

    if isModInterior then
      coords = location.offset
    else
      coords = location.coords
    end

    local entry = {
      offset = location.offset,
      coords = location.coords,
      interior = location.interior,
      isOnCooldown = isOnCooldown,
      remainingTime = remainingTime,
      isModInterior = isModInterior
    }

    if not isModInterior then
      entry.interiorCoords = location.interiorCoords
      entry.exitCoords = location.exitCoords
      entry.lootSpots = location.lootSpots
    end

    table.insert(locations, entry)
  end

  return locations
end)

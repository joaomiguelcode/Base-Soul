local function getWardrobeSlots(user_id, homeName)
  local cfg = CFG['preferences'].wardrobeUpgrade or {}
  local defaultSlots = cfg.defaultSlots or 5

  local home = exports.oxmysql:query_async(
    "SELECT wardrobe_slots FROM ds_homes WHERE user_id = ? AND name = ?",
    { user_id, homeName }
  )

  if home and home[1] and home[1].wardrobe_slots then
    return home[1].wardrobe_slots
  end

  return defaultSlots
end

lib.callback.register('homes:getOutfits', function(source)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { outfits = {}, maxSlots = 5, currentSlots = 5 } end

  if not playersInsideHomes[user_id] then
    return { outfits = {}, maxSlots = 5, currentSlots = 5 }
  end

  local homeName = playersInsideHomes[user_id].homeName
  local homeOwnerId = playersInsideHomes[user_id].ownerId

  local slots = getWardrobeSlots(homeOwnerId, homeName)
  local cfg = CFG['preferences'].wardrobeUpgrade or {}

  local outfits = exports.oxmysql:query_async(
    "SELECT id, name, created_at FROM ds_homes_outfits WHERE user_id = ? AND home_name = ? ORDER BY created_at DESC",
    { homeOwnerId, homeName }
  )

  return {
    outfits = outfits or {},
    currentSlots = slots,
    maxSlots = cfg.maxSlots or 30,
    pricePerSlot = cfg.pricePerSlot or 2000,
  }
end)

lib.callback.register('homes:saveOutfit', function(source, data)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { success = false, message = _L('user_not_found') } end

  if not playersInsideHomes[user_id] then
    return { success = false, message = _L('not_inside_home') }
  end

  local homeName = playersInsideHomes[user_id].homeName
  local homeOwnerId = playersInsideHomes[user_id].ownerId
  local slots = getWardrobeSlots(homeOwnerId, homeName)

  local count = exports.oxmysql:query_async(
    "SELECT COUNT(*) as total FROM ds_homes_outfits WHERE user_id = ? AND home_name = ?",
    { homeOwnerId, homeName }
  )

  if count and count[1] and count[1].total >= slots then
    return { success = false, message = string.format("Limite de %d slots atingido. Faça upgrade!", slots) }
  end

  local pedData = data and data.pedData
  if not pedData then
    return { success = false, message = "Dados da aparência não recebidos." }
  end

  local outfitName = data and data.name or "Outfit"
  if #outfitName > 100 then outfitName = outfitName:sub(1, 100) end

  exports.oxmysql:query_async(
    "INSERT INTO ds_homes_outfits (user_id, home_name, name, ped_data, created_at) VALUES (?, ?, ?, ?, ?)",
    { homeOwnerId, homeName, outfitName, json.encode(pedData), os.time() }
  )

  return { success = true, message = "Outfit salvo!" }
end)

lib.callback.register('homes:renameOutfit', function(source, data)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { success = false } end

  local outfitId = tonumber(data.outfitId)
  local newName = data.name
  if not outfitId or not newName or newName == "" then
    return { success = false, message = _L('invalid_data') }
  end

  if #newName > 100 then newName = newName:sub(1, 100) end

  exports.oxmysql:query_async(
    "UPDATE ds_homes_outfits SET name = ? WHERE id = ?",
    { newName, outfitId }
  )

  return { success = true, message = "Outfit renomeado!" }
end)

lib.callback.register('homes:deleteOutfit', function(source, data)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { success = false } end

  local outfitId = tonumber(data.outfitId)
  if not outfitId then return { success = false, message = _L('invalid_data') } end

  exports.oxmysql:query_async(
    "DELETE FROM ds_homes_outfits WHERE id = ?",
    { outfitId }
  )

  return { success = true, message = "Outfit deletado!" }
end)

lib.callback.register('homes:updateOutfit', function(source, data)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { success = false } end

  if not playersInsideHomes[user_id] then
    return { success = false, message = _L('not_inside_home') }
  end

  local outfitId = tonumber(data.outfitId)
  if not outfitId then return { success = false, message = _L('invalid_data') } end

  local pedData = data and data.pedData
  if not pedData then
    return { success = false, message = "Dados da aparência não recebidos." }
  end

  exports.oxmysql:query_async(
    "UPDATE ds_homes_outfits SET ped_data = ? WHERE id = ?",
    { json.encode(pedData), outfitId }
  )

  return { success = true, message = "Outfit atualizado!" }
end)

lib.callback.register('homes:applyOutfit', function(source, data)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { success = false } end

  if not playersInsideHomes[user_id] then
    return { success = false, message = _L('not_inside_home') }
  end

  local outfitId = tonumber(data.outfitId)
  if not outfitId then return { success = false, message = _L('invalid_data') } end

  local outfit = exports.oxmysql:query_async(
    "SELECT ped_data FROM ds_homes_outfits WHERE id = ?",
    { outfitId }
  )

  if not outfit or not outfit[1] or not outfit[1].ped_data then
    return { success = false, message = "Outfit não encontrado." }
  end

  local pedData = json.decode(outfit[1].ped_data)
  if not pedData then
    return { success = false, message = "Dados do outfit corrompidos." }
  end

  TriggerClientEvent('homes:applyOutfitClient', source, pedData)

  return { success = true, message = "Outfit aplicado!" }
end)

lib.callback.register('homes:upgradeWardrobeSlots', function(source, data)
  local user_id = Adapter:getUserId(source)
  if not user_id then return { success = false, message = _L('user_not_found') } end

  if not playersInsideHomes[user_id] then
    return { success = false, message = _L('not_inside_home') }
  end

  local homeName = playersInsideHomes[user_id].homeName
  local homeOwnerId = playersInsideHomes[user_id].ownerId

  if user_id ~= homeOwnerId then
    return { success = false, message = "Apenas o dono pode fazer upgrade." }
  end

  local cfg = CFG['preferences'].wardrobeUpgrade or {}
  local maxSlots = cfg.maxSlots or 30
  local pricePerSlot = cfg.pricePerSlot or 2000
  local currentSlots = getWardrobeSlots(user_id, homeName)

  local amount = tonumber(data.amount) or 1
  if amount < 1 then amount = 1 end

  if currentSlots + amount > maxSlots then
    amount = maxSlots - currentSlots
  end

  if amount <= 0 then
    return { success = false, message = string.format("Máximo de %d slots atingido.", maxSlots) }
  end

  local totalPrice = amount * pricePerSlot

  if not Payment.process(user_id, totalPrice, Payment.getMethod(data)) then
    return { success = false, message = _L('not_enough_money') }
  end

  local newSlots = currentSlots + amount

  exports.oxmysql:query_async(
    "UPDATE ds_homes SET wardrobe_slots = ? WHERE user_id = ? AND name = ?",
    { newSlots, user_id, homeName }
  )

  Cache.invalidateUserHome(user_id)

  return {
    success = true,
    message = string.format("Upgrade de +%d slots! Total: %d", amount, newSlots),
    newSlots = newSlots,
  }
end)

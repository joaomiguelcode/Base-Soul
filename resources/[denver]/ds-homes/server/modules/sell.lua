lib.callback.register('homes:sellToGovernment', function(source, propertyName)
  local user_id = Adapter:getUserId(source)

  if not user_id then
    return { success = false, message = _L('user_not_found') }
  end

  if not propertyName or propertyName == "" then
    return { success = false, message = _L('invalid_property_name') }
  end

  local userHome = exports.oxmysql:query_async(
    "SELECT name, building_name, is_rented, is_financed FROM ds_homes WHERE user_id = ? AND name = ?", {
      user_id,
      propertyName
    })

  if not userHome or not userHome[1] then
    DebugPrint(string.format("User_id %d tentou vender '%s' mas não possui essa casa", user_id, propertyName), "warning")
    return { success = false, message = _L('property_not_yours') }
  end

  local homeData = userHome[1]

  if homeData.is_rented == true or homeData.is_rented == 1 then
    return { success = false, message = _L('cannot_sell_rented') }
  end

  if homeData.is_financed == true or homeData.is_financed == 1 then
    return { success = false, message = _L('cannot_sell_financed') }
  end

  local buildingName = homeData.building_name or homeData.name

  local homeConfig = nil
  for _, configHome in ipairs(CFG['homes']) do
    if configHome.name == buildingName then
      homeConfig = configHome
      break
    end
  end

  if not homeConfig then
    DebugPrint(
      string.format("Configuração não encontrada para: buildingName='%s', propertyName='%s'", buildingName, propertyName),
      "error")
    return { success = false, message = _L('home_config_not_found') }
  end

  local sellPercentage = CFG['preferences'] and CFG['preferences'].governmentSellPercentage or 0.7
  local sellValue = math.floor(homeConfig.price * sellPercentage)

  exports.oxmysql:query_async("DELETE FROM ds_homes WHERE user_id = ? AND name = ?", {
    user_id,
    propertyName
  })

  Cache.invalidateUserHome(user_id)
  Cache.invalidateOccupiedHomes()

  Adapter:giveBankMoney(user_id, sellValue)

  DebugPrint(
    string.format("User_id %d vendeu '%s' para governo por $%d (%.0f%%)", user_id, propertyName, sellValue,
      sellPercentage * 100),
    "success"
  )

  Logs.property("venda_governo", user_id, propertyName, {
    { name = "Valor Recebido", value = string.format("$%s", sellValue), inline = true },
    { name = "Valor Original", value = string.format("$%s", homeConfig.price), inline = true },
    { name = "Percentual", value = string.format("%.0f%%", sellPercentage * 100), inline = true },
  })

  local allProperties = GetAllUserProperties(source)
  if allProperties and allProperties.success then
    TriggerClientEvent('homes:updatePropertyCache', source, allProperties.properties)
  end

  return {
    success = true,
    message = _L('home_sold_gov', sellValue)
  }
end)

lib.callback.register('homes:sellToPlayer', function(source, propertyName, targetId, sellPrice)
  local user_id = Adapter:getUserId(source)

  if not user_id then
    return { success = false, message = _L('user_not_found') }
  end

  if not propertyName or propertyName == "" then
    return { success = false, message = _L('invalid_property_name') }
  end

  local targetPlayerId = tonumber(targetId)
  local price = tonumber(sellPrice)

  if not targetPlayerId or targetPlayerId <= 0 then
    return { success = false, message = _L('invalid_player_id') }
  end

  if not price or price <= 0 then
    return { success = false, message = _L('invalid_sell_value') }
  end

  if targetPlayerId == user_id then
    return { success = false, message = _L('cannot_sell_to_self') }
  end

  local targetSource = Adapter:getUserSource(targetPlayerId)
  if not targetSource then
    return { success = false, message = _L('player_not_online') }
  end

  local userHome = exports.oxmysql:query_async(
    "SELECT name, building_name, furniture, is_rented, is_financed FROM ds_homes WHERE user_id = ? AND name = ?", {
      user_id,
      propertyName
    })

  if not userHome or not userHome[1] then
    DebugPrint(string.format("User_id %d tentou vender '%s' mas não possui essa casa", user_id, propertyName), "warning")
    return { success = false, message = _L('property_not_yours') }
  end

  local homeData = userHome[1]

  if homeData.is_rented == true or homeData.is_rented == 1 then
    return { success = false, message = _L('cannot_sell_rented') }
  end

  if homeData.is_financed == true or homeData.is_financed == 1 then
    return { success = false, message = _L('cannot_sell_financed') }
  end

  local buildingName = homeData.building_name or homeData.name

  local homeConfig = nil
  for _, configHome in ipairs(CFG['homes']) do
    if configHome.name == buildingName then
      homeConfig = configHome
      break
    end
  end

  if not homeConfig then
    DebugPrint(
      string.format("Configuração não encontrada para: buildingName='%s', propertyName='%s'", buildingName, propertyName),
      "error")
    return { success = false, message = _L('home_config_not_found') }
  end

  local targetProperties = exports.oxmysql:query_async("SELECT name FROM ds_homes WHERE user_id = ?", {
    targetPlayerId
  })

  local maxProperties = getMaxProperties()
  if targetProperties and #targetProperties >= maxProperties then
    return {
      success = false,
      message = _L('buyer_max_properties')
    }
  end

  local targetIdentity = Adapter:getUserIdentity(targetPlayerId)
  local targetName = targetIdentity and (targetIdentity.name .. " " .. targetIdentity.surname) or "ID " .. targetPlayerId

  local sellerIdentity = Adapter:getUserIdentity(user_id)
  local sellerName = sellerIdentity and (sellerIdentity.name .. " " .. sellerIdentity.surname) or "Vendedor"

  local propertyLabel = homeConfig.slogan or propertyName

  local accepted = Adapter:request(
    targetSource,
    _L('sell_offer_prompt', sellerName, propertyLabel, price),
    30
  )

  if not accepted then
    DebugPrint(string.format("User_id %d recusou compra de '%s' de user_id %d", targetPlayerId, propertyName, user_id),
      "info")
    TriggerClientEvent("Notify", source, "negado", _L('sell_offer_declined', targetName), 5000)
    return { success = false, message = _L('sell_offer_declined', targetName) }
  end

  if not Payment.process(targetPlayerId, price, Payment.getMethod(nil)) then
    DebugPrint(string.format("User_id %d não tem dinheiro para comprar '%s'", targetPlayerId, propertyName), "warning")
    TriggerClientEvent("Notify", source, "negado", _L('not_enough_money'), 5000)
    TriggerClientEvent("Notify", targetSource, "negado", _L('not_enough_money'), 5000)
    return { success = false, message = _L('not_enough_money') }
  end

  local furnitureData = homeData.furniture or ""

  DebugPrint(
    string.format("Transferindo casa '%s' de user_id %d para user_id %d com %d móveis",
      propertyName, user_id, targetPlayerId,
      (furnitureData and furnitureData ~= "" and #(json.decode(furnitureData) or {}) or 0)),
    "info"
  )

  local updateResult = exports.oxmysql:query_async("UPDATE ds_homes SET user_id = ?, residents = '[]' WHERE user_id = ? AND name = ?",
    {
      targetPlayerId,
      user_id,
      propertyName
    })

  local verifyTransfer = exports.oxmysql:query_async(
    "SELECT furniture FROM ds_homes WHERE user_id = ? AND name = ?", {
      targetPlayerId,
      propertyName
    })

  if verifyTransfer and verifyTransfer[1] then
    local transferredFurniture = verifyTransfer[1].furniture or ""
    local furnitureCount = (transferredFurniture ~= "" and #(json.decode(transferredFurniture) or {}) or 0)
    DebugPrint(
      string.format("Verificado: %d móveis transferidos para user_id %d", furnitureCount, targetPlayerId),
      furnitureCount > 0 and "success" or "warning"
    )
  end

  Adapter:giveBankMoney(user_id, price)

  Cache.invalidateUserHome(user_id)
  Cache.invalidateUserHome(targetPlayerId)
  Cache.invalidateUserFurniture(user_id)
  Cache.invalidateUserFurniture(targetPlayerId)
  Cache.invalidateOccupiedHomes()

  DebugPrint(
    string.format("User_id %d vendeu '%s' para user_id %d por $%d", user_id, propertyName, targetPlayerId, price),
    "success"
  )

  Logs.property("venda_jogador", user_id, propertyName, {
    { name = "Comprador", value = targetName .. " (ID: " .. targetPlayerId .. ")", inline = true },
    { name = "Preço", value = string.format("$%s", price), inline = true },
  })

  TriggerClientEvent("Notify", source, "sucesso",
    _L('home_sold_player', propertyLabel, targetName, price), 5000)
  TriggerClientEvent("Notify", targetSource, "sucesso",
    _L('home_sold_player', propertyLabel, sellerName, price), 5000)

  local sellerProperties = GetAllUserProperties(source)
  if sellerProperties and sellerProperties.success then
    TriggerClientEvent('homes:updatePropertyCache', source, sellerProperties.properties)
  end

  local buyerProperties = GetAllUserProperties(targetSource)
  if buyerProperties and buyerProperties.success then
    TriggerClientEvent('homes:updatePropertyCache', targetSource, buyerProperties.properties)
  end

  return {
    success = true,
    message = _L('home_sold_player', propertyLabel, targetName, price)
  }
end)

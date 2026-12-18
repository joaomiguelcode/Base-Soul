lib.callback.register('homes:payIptu', function(source, data)
  local user_id = Adapter:getUserId(source)

  if not user_id then return { success = false, message = _L('user_not_found') } end

  local propertyName = data.propertyName

  if not propertyName then
    return { success = false, message = _L('invalid_data') }
  end

  local userHome = exports.oxmysql:query_async(
    "SELECT name, building_name, iptu FROM ds_homes WHERE user_id = ? AND name = ?", {
      user_id,
      propertyName
    })

  if not userHome or not userHome[1] then
    return { success = false, message = _L('property_not_found') }
  end

  local buildingName = userHome[1].building_name or userHome[1].name

  local homeConfig = nil
  for _, configHome in ipairs(CFG['homes']) do
    if configHome.name == buildingName then
      homeConfig = configHome
      break
    end
  end

  local needsIptu = homeConfig and (homeConfig.needsIptu or homeConfig.needsTax) or false
  if not homeConfig or not needsIptu then
    return { success = false, message = _L('iptu_no_iptu') }
  end

  local iptuPercentage = CFG['preferences'] and CFG['preferences'].iptuPercentage or 0.15
  local iptuValue = math.floor(homeConfig.price * iptuPercentage)

  if not Payment.process(user_id, iptuValue, Payment.getMethod(data)) then
    return { success = false, message = _L('not_enough_money') }
  end

  local currentIptu = userHome[1].iptu or os.time()
  local maxAdvanceMonths = CFG['preferences'].iptuMaxAdvanceMonths or 3
  local maxAdvanceSeconds = maxAdvanceMonths * 2 * (15 * 24 * 60 * 60)
  local maxAllowedIptu = os.time() + maxAdvanceSeconds

  if currentIptu >= maxAllowedIptu then
    return { success = false, message = _L('iptu_max_advance') }
  end

  local newIptu = currentIptu + (15 * 24 * 60 * 60)

  exports.oxmysql:query_async("UPDATE ds_homes SET iptu = ? WHERE user_id = ? AND name = ?", {
    newIptu,
    user_id,
    propertyName
  })

  Cache.invalidateUserHome(user_id)

  DebugPrint(string.format("User_id %d pagou IPTU de $%d da propriedade '%s'", user_id, iptuValue, propertyName),
    "success")

  Logs.financial("pagar_iptu", user_id, propertyName, {
    { name = "Valor", value = string.format("$%s", iptuValue), inline = true },
    { name = "Próximo Vencimento", value = os.date("%d/%m/%Y", newIptu), inline = true },
  })

  return {
    success = true,
    message = _L('iptu_paid', os.date("%d/%m/%Y", newIptu))
  }
end)

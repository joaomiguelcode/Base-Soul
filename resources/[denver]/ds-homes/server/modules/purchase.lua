lib.callback.register('homes:purchaseProperty', function(source, propertyData)
  local user_id = Adapter:getUserId(source)

  if not user_id then return { success = false, message = _L('user_not_found') } end

  local homeData = nil
  for i, home in ipairs(CFG['homes']) do
    if home.name == propertyData.property.name then
      homeData = home
      break
    end
  end

  if not homeData then
    return { success = false, message = _L('home_not_found') }
  end

  local userProperties = exports.oxmysql:query_async("SELECT name FROM ds_homes WHERE user_id = ?", {
    user_id
  })

  local maxProperties = getMaxProperties()
  if userProperties and #userProperties >= maxProperties then
    return {
      success = false,
      message = _L('max_properties_reached', maxProperties)
    }
  end

  local propertyName = homeData.name
  local intercomNumber = nil

  if homeData.type == 'apartment' then
    local apartmentsInBuilding = exports.oxmysql:query_async(
      "SELECT name FROM ds_homes WHERE name LIKE ? ORDER BY name ASC",
      {
        homeData.name .. ' - Apt %'
      })

    local apartmentCount = apartmentsInBuilding and #apartmentsInBuilding or 0
    local maxApartments = homeData.maxApartments or 50

    if apartmentCount >= maxApartments then
      return { success = false, message = _L('all_apartments_occupied') }
    end

    local usedNumbers = {}
    if apartmentsInBuilding then
      for _, apt in ipairs(apartmentsInBuilding) do
        local num = apt.name:match("Apt (%d+)")
        if num then
          usedNumbers[tonumber(num)] = true
        end
      end
    end

    for i = 101, 100 + maxApartments do
      if not usedNumbers[i] then
        intercomNumber = i
        break
      end
    end

    if not intercomNumber then
      return { success = false, message = _L('error_generating_apartment_number') }
    end

    propertyName = string.format("%s - Apt %d", homeData.name, intercomNumber)
  else
    local homeOccupied = exports.oxmysql:query_async("SELECT user_id FROM ds_homes WHERE name = ?", {
      homeData.name
    })

    if homeOccupied and homeOccupied[1] then
      return { success = false, message = _L('home_already_owned') }
    end
  end

  local allowedMethods = homeData.paymentMethod or (CFG['preferences'].coins and CFG['preferences'].coins.enabled and "both" or "money")
  local chosenMethod = Payment.getMethod(propertyData)

  DebugPrint(string.format("[PURCHASE DEBUG] allowedMethods=%s | chosenMethod=%s | propertyData.paymentMethod=%s | homeData.paymentMethod=%s",
    tostring(allowedMethods), tostring(chosenMethod), tostring(propertyData and propertyData.paymentMethod), tostring(homeData.paymentMethod)), "info")

  local forceMethod = false
  if allowedMethods == "coins" then
    chosenMethod = "coins"
    forceMethod = true
  elseif allowedMethods == "money" then
    chosenMethod = "money"
  end

  local finalPrice = chosenMethod == "coins" and (homeData.coinsPrice or homeData.price) or homeData.price

  if Payment.process(user_id, finalPrice, chosenMethod, forceMethod) then
    local iptuDueDate = nil
    if homeData.needsIptu then
      iptuDueDate = os.time() + (15 * 24 * 60 * 60)
    end

    exports.oxmysql:query_async(
      "INSERT INTO ds_homes (user_id, name, building_name, apartment_number, furniture, chest, residents, iptu) VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
      {
        user_id,
        propertyName,
        homeData.name,
        intercomNumber,
        json.encode({}),
        json.encode({}),
        json.encode({}),
        iptuDueDate
      })

    local newHomeData = {
      name = propertyName,
      building_name = homeData.name,
      apartment_number = intercomNumber,
      furniture = json.encode({}),
      chest = json.encode({}),
      residents = json.encode({}),
      iptu = iptuDueDate
    }
    Cache.setUserHome(user_id, newHomeData)
    Cache.invalidateOccupiedHomes()

    local successMessage = homeData.type == 'apartment' and
        _L('apartment_purchased', intercomNumber) or
        _L('home_purchased')

    DebugPrint(
      string.format("User_id %d comprou '%s' por $%d (IPTU: %s)", user_id, propertyName, homeData.price,
        homeData.needsIptu and "Sim" or "Não"), "success")

    Logs.property("compra", user_id, propertyName, {
      { name = "Preço", value = string.format("$%s", homeData.price), inline = true },
      { name = "Tipo", value = homeData.type or "house", inline = true },
      { name = "IPTU", value = homeData.needsIptu and "Sim" or "Não", inline = true },
    })

    local allProperties = GetAllUserProperties(source)
    if allProperties and allProperties.success then
      TriggerClientEvent('homes:updatePropertyCache', source, allProperties.properties)
    end

    return { success = true, message = successMessage }
  end

  return { success = false, message = _L('not_enough_money') }
end)

print("^2[DS-HOMES] Módulo interior.lua carregado!^0")

RPC.register('homes:getAvailableInteriors', function(source, homeName)
  local user_id = Adapter:getUserId(source)

  if not user_id then
    return { success = false, message = _L('user_not_found') }
  end

  local userHome
  if homeName and homeName ~= "" then
    userHome = exports.oxmysql:query_async(
      "SELECT name, interior FROM ds_homes WHERE user_id = ? AND (name = ? OR building_name = ?)", {
        user_id,
        homeName,
        homeName
      })
  else
    userHome = exports.oxmysql:query_async(
      "SELECT name, interior FROM ds_homes WHERE user_id = ?", {
        user_id
      })
  end

  if not userHome or not userHome[1] then
    return { success = false, message = _L('no_home_owned') }
  end

  local currentInterior = userHome[1].interior

  local interiors = {}
  for interiorId, interiorConfig in pairs(CFG['interiors']) do
    if type(interiorConfig) == "table" and interiorConfig.title then
      table.insert(interiors, {
        id = interiorId,
        title = interiorConfig.title or _L('interior_no_name'),
        price = interiorConfig.price or 0,
        images = interiorConfig.images or {},
        bedrooms = interiorConfig.bedrooms or 0,
        bathrooms = interiorConfig.bathrooms or 0,
        storage = interiorConfig.storage or 0
      })
    end
  end

  table.sort(interiors, function(a, b)
    return a.price < b.price
  end)

  DebugPrint(string.format("User_id %d solicitou lista de interiores (%d encontrados)", user_id, #interiors), "info")

  return {
    success = true,
    interiors = interiors,
    currentInterior = currentInterior
  }
end)

RPC.register('homes:upgradeInterior', function(source, data)
  local user_id = Adapter:getUserId(source)

  if not user_id then
    return { success = false, message = _L('user_not_found') }
  end

  local playerHome = playersInsideHomes[user_id]
  if not playerHome or not playerHome.homeName then
    return { success = false, message = _L('not_inside_home') }
  end

  local interiorId = data.interiorId
  local homeName = playerHome.homeName

  if not interiorId or not CFG['interiors'][interiorId] then
    return { success = false, message = _L('invalid_interior') }
  end

  local userHome = exports.oxmysql:query_async(
    "SELECT name, interior, furniture FROM ds_homes WHERE user_id = ? AND (name = ? OR building_name = ?)", {
      user_id,
      homeName,
      homeName
    })

  if not userHome or not userHome[1] then
    return { success = false, message = _L('no_home_owned') }
  end

  local targetHomeName = userHome[1].name
  local currentInterior = userHome[1].interior
  if currentInterior == interiorId then
    return { success = false, message = _L('already_has_interior') }
  end

  local interiorConfig = CFG['interiors'][interiorId]
  local price = interiorConfig.price or 0

  if not Payment.process(user_id, price, Payment.getMethod(data)) then
    return {
      success = false,
      message = _L('not_enough_money_required', price)
    }
  end

  local furniture = {}
  if userHome[1].furniture and userHome[1].furniture ~= "" then
    furniture = json.decode(userHome[1].furniture) or {}
  end

  acquireFurnitureLock(user_id)

  local inventoryFurniture = readFurnitureInventory(user_id)

  for _, furnitureItem in ipairs(furniture) do
    table.insert(inventoryFurniture, furnitureItem.prop)
  end

  exports.oxmysql:query_async(
    "UPDATE ds_homes SET interior = ?, furniture = ? WHERE user_id = ? AND name = ?", {
      interiorId,
      json.encode({}),
      user_id,
      targetHomeName
    })

  saveFurnitureInventory(user_id, inventoryFurniture)

  releaseFurnitureLock(user_id)

  Cache.invalidateUserHome(user_id)

  DebugPrint(
    string.format("User_id %d trocou o interior para '%s' por $%d", user_id, interiorId, price),
    "success")

  Logs.interior("upgrade", user_id, targetHomeName, {
    { name = "Novo Interior", value = interiorConfig.title or interiorId, inline = true },
    { name = "Preço", value = string.format("$%s", price), inline = true },
  })

  return {
    success = true,
    message = _L('interior_updated', interiorConfig.title)
  }
end)

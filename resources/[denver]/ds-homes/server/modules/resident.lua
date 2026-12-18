function normalizeResidents(rawResidents)
  if not rawResidents then return {} end
  local normalized = {}
  for _, entry in ipairs(rawResidents) do
    if type(entry) == "table" and entry.id then
      table.insert(normalized, {
        id = tonumber(entry.id),
        canFurnish = entry.canFurnish == true,
        canAccessChest = entry.canAccessChest ~= false
      })
    elseif type(entry) == "number" then
      table.insert(normalized, {
        id = entry,
        canFurnish = false,
        canAccessChest = true
      })
    end
  end
  return normalized
end

function findResident(residents, targetId)
  for i, resident in ipairs(residents) do
    if resident.id == targetId then
      return i, resident
    end
  end
  return nil, nil
end

lib.callback.register('homes:addResident', function(source, data)
  local user_id = Adapter:getUserId(source)
  if not user_id then
    return { success = false, message = _L('user_not_found') }
  end

  local residentUserId = tonumber(data.residentId)
  local propertyName = data.propertyName

  if not propertyName or propertyName == "" then
    return { success = false, message = _L('property_not_specified') }
  end

  if not residentUserId and not Adapter:getUserSource(residentUserId) then
    return { success = false, message = _L('player_not_online') }
  end

  if residentUserId == user_id then
    return { success = false, message = _L('cannot_add_self_as_resident') }
  end

  local userHome = exports.oxmysql:query_async(
    "SELECT name, building_name, residents, max_residents FROM ds_homes WHERE user_id = ? AND name = ?", {
      user_id, propertyName
    })

  if not userHome or not userHome[1] then
    return { success = false, message = _L('you_dont_own_this_home') }
  end

  local homeConfig = nil
  local buildingName = userHome[1].building_name or userHome[1].name
  for _, home in ipairs(CFG['homes']) do
    if home.name == buildingName then
      homeConfig = home
      break
    end
  end

  local residents = normalizeResidents(
    userHome[1].residents and userHome[1].residents ~= "" and json.decode(userHome[1].residents) or {}
  )

  local maxResidents = userHome[1].max_residents or (homeConfig and homeConfig.maxResidents) or 10
  if #residents >= maxResidents then
    return { success = false, message = _L('max_residents_reached', maxResidents) }
  end

  local _, existing = findResident(residents, residentUserId)
  if existing then
    return { success = false, message = _L('already_resident') }
  end

  table.insert(residents, { id = residentUserId, canFurnish = false, canAccessChest = true })

  exports.oxmysql:query_async("UPDATE ds_homes SET residents = ? WHERE user_id = ? AND name = ?", {
    json.encode(residents),
    user_id,
    propertyName
  })

  Cache.invalidateUserHome(user_id)

  DebugPrint(
    string.format("User_id %d adicionou user_id %d como morador", user_id, residentUserId),
    "success")

  Logs.resident("adicionar", user_id, residentUserId, propertyName)

  local residentSource = Adapter:getUserSource(residentUserId)
  if residentSource then
    local allProperties = GetAllUserProperties(residentSource)
    if allProperties and allProperties.success then
      TriggerClientEvent('homes:updatePropertyCache', residentSource, allProperties.properties)
    end
  end

  return {
    success = true,
    message = _L('resident_added')
  }
end)

lib.callback.register('homes:removeResident', function(source, data)
  local user_id = Adapter:getUserId(source)

  if not user_id then
    return { success = false, message = _L('user_not_found') }
  end

  local residentId = tonumber(data.residentId)
  local propertyName = data.propertyName

  if not residentId then
    return { success = false, message = _L('invalid_resident_id') }
  end

  if not propertyName or propertyName == "" then
    return { success = false, message = _L('property_not_specified') }
  end

  local userHome = exports.oxmysql:query_async("SELECT name, residents FROM ds_homes WHERE user_id = ? AND name = ?", {
    user_id, propertyName
  })

  if not userHome or not userHome[1] then
    return { success = false, message = _L('you_dont_own_this_home') }
  end

  local residents = normalizeResidents(
    userHome[1].residents and userHome[1].residents ~= "" and json.decode(userHome[1].residents) or {}
  )

  local idx = findResident(residents, residentId)
  if not idx then
    return { success = false, message = _L('not_a_resident') }
  end

  table.remove(residents, idx)

  exports.oxmysql:query_async("UPDATE ds_homes SET residents = ? WHERE user_id = ? AND name = ?", {
    json.encode(residents),
    user_id,
    propertyName
  })

  Cache.invalidateUserHome(user_id)

  DebugPrint(string.format("User_id %d removeu user_id %d dos moradores", user_id, residentId), "warning")

  Logs.resident("remover", user_id, residentId, propertyName)

  local residentSource = Adapter:getUserSource(residentId)
  if residentSource then
    local allProperties = GetAllUserProperties(residentSource)
    if allProperties and allProperties.success then
      TriggerClientEvent('homes:updatePropertyCache', residentSource, allProperties.properties)
    end
  end

  return {
    success = true,
    message = _L('resident_removed')
  }
end)

lib.callback.register('homes:getResidents', function(source, propertyName)
  local user_id = Adapter:getUserId(source)

  if not user_id then
    return { residents = {} }
  end

  if not propertyName or propertyName == "" then
    return { residents = {} }
  end

  local userHome = exports.oxmysql:query_async("SELECT name, residents FROM ds_homes WHERE user_id = ? AND name = ?", {
    user_id, propertyName
  })

  if not userHome or not userHome[1] then
    return { residents = {} }
  end

  local residents = {}
  if userHome[1].residents and userHome[1].residents ~= "" then
    local normalized = normalizeResidents(json.decode(userHome[1].residents) or {})

    for _, resident in ipairs(normalized) do
      local identity = Adapter:getUserIdentity(resident.id)
      local residentName = identity and (identity.name .. " " .. identity.surname) or _L('unknown')

      table.insert(residents, {
        id = resident.id,
        name = residentName,
        canFurnish = resident.canFurnish,
        canAccessChest = resident.canAccessChest,
        avatar = "https://r2.fivemanage.com/zuNP8M3OTJiHHAE1o628U/9d164e4e074d11ce4de0a508914537a8.jpg"
      })
    end
  end

  return { residents = residents }
end)

lib.callback.register('homes:updateResidentPermission', function(source, data)
  local user_id = Adapter:getUserId(source)

  if not user_id then
    return { success = false, message = _L('user_not_found') }
  end

  local residentId = tonumber(data.residentId)
  local propertyName = data.propertyName
  local permission = data.permission
  local value = data.value == true

  if not residentId then
    return { success = false, message = _L('invalid_resident_id') }
  end

  if not propertyName or propertyName == "" then
    return { success = false, message = _L('property_not_specified') }
  end

  if permission ~= "canFurnish" and permission ~= "canAccessChest" then
    return { success = false, message = _L('invalid_permission') }
  end

  local userHome = exports.oxmysql:query_async("SELECT name, residents FROM ds_homes WHERE user_id = ? AND name = ?", {
    user_id, propertyName
  })

  if not userHome or not userHome[1] then
    return { success = false, message = _L('you_dont_own_this_home') }
  end

  local residents = normalizeResidents(
    userHome[1].residents and userHome[1].residents ~= "" and json.decode(userHome[1].residents) or {}
  )

  local idx, resident = findResident(residents, residentId)
  if not idx then
    return { success = false, message = _L('not_a_resident') }
  end

  residents[idx][permission] = value

  exports.oxmysql:query_async("UPDATE ds_homes SET residents = ? WHERE user_id = ? AND name = ?", {
    json.encode(residents),
    user_id,
    propertyName
  })

  Cache.invalidateUserHome(user_id)

  local permissionLabels = {
    canFurnish = _L('permission_furnish'),
    canAccessChest = _L('permission_access_chest')
  }

  DebugPrint(
    string.format("User_id %d %s permissão de %s para user_id %d",
      user_id, value and "ativou" or "desativou", permissionLabels[permission], residentId),
    "success")

  Logs.resident("permissao", user_id, residentId, propertyName, {
    { name = "Permissão", value = permissionLabels[permission], inline = true },
    { name = "Status", value = value and "Ativada" or "Desativada", inline = true },
  })

  return {
    success = true,
    message = value
      and _L('permission_activated', permissionLabels[permission])
      or _L('permission_deactivated', permissionLabels[permission])
  }
end)

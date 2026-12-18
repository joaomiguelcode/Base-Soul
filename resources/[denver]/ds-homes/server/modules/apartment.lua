lib.callback.register('homes:requestApartmentEntry', function(source, intercomNumber, buildingName)
  local user_id = Adapter:getUserId(source)

  if not user_id then
    return { success = false, message = _L('user_not_found') }
  end

  if not intercomNumber then
    return { success = false, message = _L('invalid_intercom_number') }
  end

  local building = nil
  for _, home in ipairs(CFG['homes']) do
    if home.type == 'apartment' and home.name == buildingName then
      building = home
      break
    end
  end

  if not building then
    return { success = false, message = _L('building_not_found') }
  end

  local propertyData = exports.oxmysql:query_async(
    "SELECT user_id, name FROM ds_homes WHERE building_name = ? AND apartment_number = ?",
    {
      buildingName,
      intercomNumber
    })

  if not propertyData or not propertyData[1] then
    return { success = false, message = _L('apartment_no_owner') }
  end

  local owner_id = propertyData[1].user_id
  local apartmentName = propertyData[1].name

  if owner_id == user_id then
    local homeConfig = nil
    for _, configHome in ipairs(CFG['homes']) do
      if configHome.name == buildingName then
        homeConfig = configHome
        break
      end
    end

    local apartmentFullData = exports.oxmysql:query_async(
      "SELECT iptu FROM ds_homes WHERE building_name = ? AND apartment_number = ?",
      {
        buildingName,
        intercomNumber
      })

    if homeConfig and homeConfig.needsIptu and apartmentFullData and apartmentFullData[1] and apartmentFullData[1].iptu then
      if os.time() > apartmentFullData[1].iptu then
        return {
          success = false,
          message = _L('iptu_overdue_apartment')
        }
      end
    end

    DebugPrint(
      string.format("User_id %d é dono do apartamento %d em '%s', entrando direto", user_id, intercomNumber, buildingName),
      "success")
    return {
      success = true,
      message = _L('welcome_apartment'),
      allowEntry = true,
      ownerId = nil,
      isOwner = true,
      apartmentName = apartmentName,
      buildingName = buildingName,
      intercomNumber = intercomNumber
    }
  end

  local apartmentData = exports.oxmysql:query_async(
    "SELECT residents FROM ds_homes WHERE building_name = ? AND apartment_number = ?",
    {
      buildingName,
      intercomNumber
    })

  if apartmentData and apartmentData[1] and apartmentData[1].residents then
    local residents = normalizeResidents(json.decode(apartmentData[1].residents) or {})
    for _, resident in ipairs(residents) do
      if resident.id == user_id then
        DebugPrint(
          string.format("User_id %d é morador do apartamento %d em '%s', entrando direto", user_id, intercomNumber,
            buildingName), "success")
        return {
          success = true,
          message = _L('welcome_back'),
          allowEntry = true,
          ownerId = owner_id,
          isResident = true,
          canFurnish = resident.canFurnish,
          apartmentName = apartmentName,
          buildingName = buildingName,
          intercomNumber = intercomNumber
        }
      end
    end
  end

  local ownerSource = Adapter:getUserSource(owner_id)
  if not ownerSource then
    return { success = false, message = _L('owner_not_online') }
  end

  local requesterIdentity = Adapter:getUserIdentity(user_id)
  local requesterName = requesterIdentity and (requesterIdentity.name .. " " .. requesterIdentity.surname) or
      _L('unknown')

  local authorized = Adapter:request(ownerSource,
    _L('intercom_request_prompt', requesterName, intercomNumber),
    30)

  if authorized then
    DebugPrint(
      string.format("User_id %d autorizou user_id %d a entrar no apartamento %d em '%s'", owner_id, user_id,
        intercomNumber, buildingName), "success")
    return {
      success = true,
      message = _L('entry_authorized_by_owner'),
      allowEntry = true,
      ownerId = owner_id,
      apartmentName = propertyData[1].name,
      buildingName = buildingName,
      intercomNumber = intercomNumber
    }
  else
    DebugPrint(
      string.format("User_id %d negou entrada de user_id %d no apartamento %d em '%s'", owner_id, user_id,
        intercomNumber, buildingName), "warning")
    return {
      success = true,
      message = _L('entry_denied_by_owner'),
      allowEntry = false
    }
  end
end)

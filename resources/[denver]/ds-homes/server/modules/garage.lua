local garageCache = {}

RegisterNetEvent('ds-homes:storeVehicle', function(plate, model, netId, propertyName)
  local user_id = Adapter:getUserId(source)
  if not user_id then return end

  local stored = Adapter:storePlayerVehicle(source, plate, model, netId)

  if stored then
    TriggerClientEvent("Notify", source, "sucesso", "Veículo guardado na garagem!", 3000)
  end

  DebugPrint(string.format("User_id %d guardando veículo (placa: %s, modelo: %s) na garagem de '%s'",
    user_id, tostring(plate), tostring(model), tostring(propertyName)), "info")

  Logs.garage("guardar", user_id, propertyName, {
    { name = "Placa", value = tostring(plate), inline = true },
    { name = "Modelo", value = tostring(model), inline = true },
  })
end)

local function getUserProperty(user_id, propertyName)
    if propertyName then
        local result = exports.oxmysql:query_async('SELECT * FROM ds_homes WHERE user_id = ? AND name = ?',
            { user_id, propertyName })
        return result and result[1]
    else
        local result = exports.oxmysql:query_async('SELECT * FROM ds_homes WHERE user_id = ?', { user_id })
        return result and result[1]
    end
end

local function getHomeConfig(propertyName)
    for _, home in ipairs(CFG['homes']) do
        if home.name == propertyName then
            return home
        end
    end
    return nil
end

local function updateGarageInDatabase(user_id, garageData)
    local garageJson = json.encode(garageData)
    exports.oxmysql:execute('UPDATE ds_homes SET has_garage = ?, garage_position = ? WHERE user_id = ?', {
        true,
        garageJson,
        user_id
    })
end

local function loadGarageCache(user_id)
    local property = getUserProperty(user_id)
    if property and property.has_garage and property.garage_position then
        local garageData = json.decode(property.garage_position)
        garageCache[user_id] = garageData
        return garageData
    end
    return nil
end

lib.callback.register('homes:purchaseGarage', function(source, data)
    local propertyData = data and data.propertyId or data
    if CFG['preferences'].garageEnabled == false then
        return { success = false, message = _L('garage_disabled') }
    end

    local user_id = Adapter:getUserId(source)

    if not user_id then
        return { success = false, message = _L('user_not_found') }
    end

    local allProperties = GetAllUserProperties(source)
    if not allProperties.success or not allProperties.properties then
        return { success = false, message = _L('no_property') }
    end

    local targetProperty = nil
    for _, prop in ipairs(allProperties.properties) do
        if prop.id == propertyData then
            targetProperty = prop
            break
        end
    end

    if not targetProperty then
        return { success = false, message = _L('property_not_found') }
    end

    if targetProperty.garageData then
        return { success = false, message = _L('garage_already_exists') }
    end

    local property = getUserProperty(user_id, targetProperty.name)

    if not property then
        return { success = false, message = _L('property_not_found_db') }
    end

    local homeConfig = getHomeConfig(property.building_name or property.name)

    if not homeConfig then
        return { success = false, message = _L('home_config_not_found') }
    end

    local garagePrice = homeConfig.garagePrice or 50000

    if not Payment.process(user_id, garagePrice, Payment.getMethod(data)) then
        return { success = false, message = _L('insufficient_money') }
    end

    exports.oxmysql:execute('UPDATE ds_homes SET has_garage = ? WHERE user_id = ? AND name = ?', {
        true,
        user_id,
        targetProperty.name
    })

    Logs.garage("compra", user_id, targetProperty.name, {
      { name = "Preço", value = string.format("$%s", garagePrice), inline = true },
    })

    TriggerEvent('ds-homes:garagePurchased', source, user_id, targetProperty.name, homeConfig.coords)

    local placementResult = Adapter:requestGaragePlacement(source, GetHashKey('panto'))
    if placementResult then
      exports.oxmysql:execute('UPDATE ds_homes SET garage_position = ? WHERE user_id = ? AND name = ?', {
          json.encode({ x = placementResult.x, y = placementResult.y, z = placementResult.z, heading = placementResult.heading }),
          user_id,
          targetProperty.name
      })
      garageCache[user_id] = nil
      Cache.invalidateUserHome(user_id)

      local allProperties = GetAllUserProperties(source)
      if allProperties and allProperties.success then
          TriggerClientEvent('homes:updatePropertyCache', source, allProperties.properties)
      end
    else
      TriggerClientEvent('homes:startGaragePlacement', source, homeConfig.coords, propertyData)
    end

    return { success = true, message = _L('garage_purchased') }
end)

lib.callback.register('homes:setGaragePosition', function(source, garageData)
    local user_id = Adapter:getUserId(source)

    if not user_id then
        return { success = false, message = _L('user_not_found') }
    end

    local propertyId = garageData.propertyId
    if not propertyId then
        return { success = false, message = _L('property_id_not_provided') }
    end

    local allProperties = GetAllUserProperties(source)
    if not allProperties.success or not allProperties.properties then
        return { success = false, message = _L('no_property') }
    end

    local targetProperty = nil
    for _, prop in ipairs(allProperties.properties) do
        if prop.id == propertyId then
            targetProperty = prop
            break
        end
    end

    if not targetProperty then
        return { success = false, message = _L('property_not_found') }
    end

    local property = getUserProperty(user_id, targetProperty.name)

    if not property then
        return { success = false, message = _L('property_not_found_db') }
    end

    if not property.has_garage then
        TriggerEvent("Notify", source, "negado", _L('no_garage'), 5000)
        return { success = false, message = _L('no_garage') }
    end

    local garagePosition = {
        x = garageData.x,
        y = garageData.y,
        z = garageData.z,
        heading = garageData.heading
    }

    local garageJson = json.encode(garagePosition)
    exports.oxmysql:execute('UPDATE ds_homes SET garage_position = ? WHERE user_id = ? AND name = ?', {
        garageJson,
        user_id,
        property.name
    })

    garageCache[user_id] = garagePosition

    TriggerEvent("Notify", source, "sucesso", _L('garage_position_set'), 5000)

    local propertyName = property.name or _L('fallback_property_name')

    TriggerEvent('ds-homes:garagePositionUpdated', source, user_id, propertyName, garagePosition)

    return {
        success = true,
        propertyId = propertyId,
        propertyName = propertyName,
        message = _L('garage_position_set')
    }
end)

lib.callback.register('homes:editGaragePosition', function(source, propertyId)
    local user_id = Adapter:getUserId(source)

    if not user_id then
        return { success = false, message = _L('user_not_found') }
    end

    local allProperties = GetAllUserProperties(source)
    if not allProperties.success or not allProperties.properties then
        return { success = false, message = _L('no_property') }
    end

    local targetProperty = nil
    for _, prop in ipairs(allProperties.properties) do
        if prop.id == propertyId then
            targetProperty = prop
            break
        end
    end

    if not targetProperty then
        return { success = false, message = _L('property_not_found') }
    end

    local property = getUserProperty(user_id, targetProperty.name)

    if not property then
        return { success = false, message = _L('property_not_found_db') }
    end

    if not property.has_garage then
        return { success = false, message = _L('no_garage') }
    end

    local homeConfig = getHomeConfig(property.building_name or property.name)

    if not homeConfig then
        return { success = false, message = _L('home_config_not_found') }
    end

    local placementResult = Adapter:requestGaragePlacement(source, GetHashKey('panto'))
    if placementResult then
      exports.oxmysql:execute('UPDATE ds_homes SET garage_position = ? WHERE user_id = ? AND name = ?', {
          json.encode({ x = placementResult.x, y = placementResult.y, z = placementResult.z, heading = placementResult.heading }),
          user_id,
          property.name
      })
      garageCache[user_id] = nil
      Cache.invalidateUserHome(user_id)

      local allProperties = GetAllUserProperties(source)
      if allProperties and allProperties.success then
          TriggerClientEvent('homes:updatePropertyCache', source, allProperties.properties)
      end

      TriggerEvent('ds-homes:garagePositionUpdated', source, user_id, property.name, placementResult)

      return { success = true, message = _L('garage_position_updated') }
    end

    return { success = true, coords = homeConfig.coords }
end)

function GetGaragePosition(user_id)
    if garageCache[user_id] then
        return garageCache[user_id]
    end

    return loadGarageCache(user_id)
end

exports('GetGaragePosition', GetGaragePosition)

lib.callback.register('homes:getMyGarage', function(source)
    local user_id = Adapter:getUserId(source)

    if not user_id then
        return { success = false, message = _L('user_not_found') }
    end

    local property = getUserProperty(user_id)

    if not property then
        return { success = false, message = _L('no_property') }
    end

    if not property.has_garage then
        return { success = false, message = _L('no_garage_owned') }
    end

    if not property.garage_position then
        return { success = false, message = _L('garage_no_position') }
    end

    local garageData = json.decode(property.garage_position)
    return { success = true, data = garageData }
end)

lib.callback.register('homes:getMyUserId', function(source)
    return Adapter:getUserId(source)
end)

lib.callback.register('homes:enterGarageDimensionSync', function(source)
    local user_id = Adapter:getUserId(source)
    if not user_id then
        DebugPrint(string.format('[DEBUG SERVER] ERRO: user_id não encontrado para source: %s', tostring(source)))
        return 0
    end

    local uniqueBucket = 1000 + user_id

    DebugPrint('[DEBUG SERVER] === INÍCIO MUDANÇA DE BUCKET ===')
    DebugPrint(string.format('[DEBUG SERVER] Source: %s | User_id: %s', tostring(source), tostring(user_id)))
    DebugPrint(string.format('[DEBUG SERVER] Bucket atual ANTES: %s', tostring(GetPlayerRoutingBucket(source))))
    DebugPrint(string.format('[DEBUG SERVER] Bucket destino: %s', tostring(uniqueBucket)))

    SetRoutingBucketPopulationEnabled(uniqueBucket, false)

    SetPlayerRoutingBucket(tostring(source), uniqueBucket)

    local attempts = 0
    local maxAttempts = 5
    local success = false

    while attempts < maxAttempts do
        Wait(200)
        local currentBucket = GetPlayerRoutingBucket(source)
        DebugPrint(string.format('[DEBUG SERVER] Tentativa %s - Bucket verificado: %s', tostring(attempts + 1), tostring(currentBucket)))

        if currentBucket == uniqueBucket then
            success = true
            DebugPrint('[DEBUG SERVER] ✓ Bucket aplicado com sucesso!')
            break
        end

        SetPlayerRoutingBucket(tostring(source), uniqueBucket)
        attempts = attempts + 1
    end

    if not success then
        DebugPrint(string.format('[DEBUG SERVER] ✗ FALHA: Não foi possível mudar o bucket após %s tentativas', tostring(maxAttempts)))
    end

    DebugPrint(string.format('[DEBUG SERVER] Bucket FINAL: %s', tostring(GetPlayerRoutingBucket(source))))
    DebugPrint('[DEBUG SERVER] === FIM MUDANÇA DE BUCKET ===')

    return uniqueBucket
end)

RegisterNetEvent('homes:deleteVehicleBeforeEnterGarage', function(vehicleNetId)
    local source = source

    if not vehicleNetId then
        return
    end

    local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)

    if vehicle and DoesEntityExist(vehicle) then
        DebugPrint(string.format('[DEBUG SERVER] Deletando veículo antes de entrar na garagem - NetId: %s Handle: %s', tostring(vehicleNetId), tostring(vehicle)))
        DeleteEntity(vehicle)
    else
        DebugPrint(string.format('[DEBUG SERVER] Veículo não encontrado para deletar - NetId: %s', tostring(vehicleNetId)))
    end
end)

lib.callback.register('homes:exitGarageDimension', function(source)
    SetPlayerRoutingBucket(tostring(source), 0)
    DebugPrint(string.format('[DEBUG SERVER] Jogador %s saiu do bucket privado', tostring(source)))
    return true
end)

lib.callback.register('homes:getUserVehicles', function(source)
    local user_id = Adapter:getUserId(source)

    if not user_id then
        return { success = false, vehicles = {} }
    end

    local vehicles = Adapter:getUserVehicles(user_id)

    return { success = true, vehicles = vehicles }
end)

lib.callback.register('ds-homes:createVehicle', function(source, vehicleData)
    return Adapter:spawnPlayerVehicle(source, vehicleData)
end)

function GetAllUserProperties(source)
    local user_id = Adapter:getUserId(source)

    if not user_id then
        return { success = false, message = _L('user_not_found') }
    end

    local properties = {}

    local ownedHomes = exports.oxmysql:query_async(
        'SELECT user_id, name, building_name, apartment_number, has_garage, garage_position FROM ds_homes WHERE user_id = ?',
        { user_id }
    )

    if ownedHomes then
        for _, home in ipairs(ownedHomes) do
            local homeConfig = nil
            local searchName = home.building_name or home.name

            for _, configHome in ipairs(CFG['homes']) do
                if configHome.name == searchName then
                    homeConfig = configHome
                    break
                end
            end

            if homeConfig then
                local propertyData = {
                    id = #properties + 1,
                    name = home.name,
                    houseCoords = homeConfig.coords,
                    isOwner = true
                }

                if home.has_garage and home.garage_position then
                    local garageData = json.decode(home.garage_position)
                    propertyData.garageData = garageData
                end

                table.insert(properties, propertyData)
            end
        end
    end

    local allHomes = exports.oxmysql:query_async(
        'SELECT user_id, name, building_name, apartment_number, residents, has_garage, garage_position FROM ds_homes'
    )

    if allHomes then
        for _, home in ipairs(allHomes) do
            if home.user_id ~= user_id and home.residents and home.residents ~= "" then
                local residents = normalizeResidents(json.decode(home.residents) or {})

                local isResident = false
                for _, resident in ipairs(residents) do
                    if resident.id == user_id then
                        isResident = true
                        break
                    end
                end

                if isResident then
                    local homeConfig = nil
                    local searchName = home.building_name or home.name

                    for _, configHome in ipairs(CFG['homes']) do
                        if configHome.name == searchName then
                            homeConfig = configHome
                            break
                        end
                    end

                    if homeConfig then
                        local propertyData = {
                            id = #properties + 1,
                            name = home.name,
                            houseCoords = homeConfig.coords,
                            isOwner = false
                        }

                        if home.has_garage and home.garage_position then
                            local garageData = json.decode(home.garage_position)
                            propertyData.garageData = garageData
                        end

                        table.insert(properties, propertyData)
                    end
                end
            end
        end
    end

    return { success = true, properties = properties }
end

lib.callback.register('homes:getAllUserProperties', function(source)
    return GetAllUserProperties(source)
end)

CreateThread(function()
    Wait(5000)
    local players = GetPlayers()
    for _, playerId in ipairs(players) do
        local src = tonumber(playerId)
        if src then
            local allProperties = GetAllUserProperties(src)
            if allProperties and allProperties.success then
                TriggerClientEvent('homes:updatePropertyCache', src, allProperties.properties)
            end
        end
    end
end)


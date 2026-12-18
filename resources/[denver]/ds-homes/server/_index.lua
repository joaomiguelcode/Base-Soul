RPC = lib.callback

playersInsideHomes = {}
chestsInUse = {}
routingBuckets = {}
nextRoutingBucket = 1000

function DebugPrint(message, type)
  if not CFG['preferences'] or not CFG['preferences'].debug then return end

  local colors = {
    info = "^4[INFO]^0",
    success = "^2[SUCCESS]^0",
    warning = "^3[WARNING]^0",
    error = "^1[ERROR]^0"
  }

  local prefix = colors[type] or colors.info
  print(string.format("^5[DS-HOMES]^0 %s %s", prefix, message))
end

CreateThread(function()
  while true do
    Wait(3600000)

    if CFG['preferences'] and CFG['preferences'].removeHomeOnOverdueIptu then
      local overdueDays = CFG['preferences'].iptuOverdueDaysToRemove or 7
      local overdueThreshold = os.time() - (overdueDays * 24 * 60 * 60)

      local overdueHomes = exports.oxmysql:query_async(
        "SELECT user_id, name FROM ds_homes WHERE iptu < ? AND iptu IS NOT NULL",
        { overdueThreshold }
      )

      if overdueHomes then
        for _, home in ipairs(overdueHomes) do
          local homeConfig = nil
          for _, configHome in ipairs(CFG['homes']) do
            if configHome.name == home.name then
              homeConfig = configHome
              break
            end
          end

          if homeConfig and homeConfig.needsIptu then
            exports.oxmysql:query_async("DELETE FROM ds_homes WHERE user_id = ?", {
              home.user_id
            })
            Cache.invalidateUserHome(home.user_id)
            Cache.invalidateOccupiedHomes()
            DebugPrint(string.format("Casa '%s' do user_id %d foi removida por IPTU atrasado.", home.name, home.user_id),
              "warning")

            Logs.send("properties", "IPTU | Casa Removida por Atraso", {
              { name = "Jogador", value = tostring(home.user_id), inline = true },
              { name = "Casa", value = home.name, inline = true },
              { name = "Dias Atrasados", value = tostring(overdueDays), inline = true },
            }, "red")
          end
        end
      end
    end

    if CFG['preferences'].notifications and CFG['preferences'].notifications.enabled and CFG['preferences'].notifications.iptuWarningDays then
      local warningDays = CFG['preferences'].notifications.iptuWarningDays
      local warningThreshold = os.time() + (warningDays * 24 * 60 * 60)

      local soonDueHomes = exports.oxmysql:query_async(
        "SELECT user_id, name, iptu FROM ds_homes WHERE iptu IS NOT NULL AND iptu > ? AND iptu < ?",
        { os.time(), warningThreshold }
      )

      if soonDueHomes then
        for _, home in ipairs(soonDueHomes) do
          local homeConfig = nil
          for _, configHome in ipairs(CFG['homes']) do
            if configHome.name == home.name or configHome.name == (home.name:match("(.+) %- Apt %d+") or home.name) then
              homeConfig = configHome
              break
            end
          end

          if homeConfig and homeConfig.needsIptu then
            local daysRemaining = math.ceil((home.iptu - os.time()) / (24 * 60 * 60))
            if daysRemaining > 0 then
              Notifications.sendToOwner(home.user_id, 'aviso', _L('notification_iptu_warning', daysRemaining, home.name))
            end
          end
        end
      end
    end
  end
end)

RegisterNetEvent('homes:playerEnteredHome', function(homeName, homeOwnerId)
  if not true then return end
  local user_id = Adapter:getUserId(source)
  if not user_id then return end

  local ownerId = homeOwnerId or user_id
  local canFurnish = false
  local canAccessChest = true

  if user_id ~= ownerId then
    local homeData = exports.oxmysql:query_async("SELECT residents FROM ds_homes WHERE user_id = ? AND name = ?", {
      ownerId, homeName
    })
    if homeData and homeData[1] and homeData[1].residents and homeData[1].residents ~= "" then
      local residents = normalizeResidents(json.decode(homeData[1].residents) or {})
      local _, resident = findResident(residents, user_id)
      if resident then
        canFurnish = resident.canFurnish
        canAccessChest = resident.canAccessChest
      end
    end
  end

  playersInsideHomes[user_id] = {
    homeName = homeName,
    ownerId = ownerId,
    canFurnish = canFurnish,
    canAccessChest = canAccessChest
  }

  DebugPrint(
    string.format("User_id %d entrou na casa '%s' (dono: %d, canFurnish: %s, canAccessChest: %s)", user_id, homeName,
      ownerId, tostring(canFurnish), tostring(canAccessChest)),
    "info")

  if user_id ~= ownerId and CFG['preferences'].notifications and CFG['preferences'].notifications.entryAlert then
    local identity = Adapter:getUserIdentity(user_id)
    local visitorName = identity and (identity.name .. " " .. identity.surname) or _L('unknown')
    Notifications.sendToOwner(ownerId, 'aviso', _L('notification_someone_entered', visitorName, homeName))
  end
end)

RegisterNetEvent('homes:playerExitedHome', function()
  if not true then return end
  local user_id = Adapter:getUserId(source)
  if not user_id then return end

  if playersInsideHomes[user_id] then
    local homeOwnerId = playersInsideHomes[user_id].ownerId
    local homeName = playersInsideHomes[user_id].homeName
    local chestKey = homeOwnerId .. ":" .. homeName
    if chestsInUse[chestKey] == user_id then
      chestsInUse[chestKey] = nil
    end
    DebugPrint(string.format("User_id %d saiu da casa '%s'", user_id, playersInsideHomes[user_id].homeName), "info")
    playersInsideHomes[user_id] = nil
  end
end)

lib.callback.register('homes:getOrCreateRoutingBucket', function(source, homeName, ownerId)
  if not true then return nil end
  local user_id = Adapter:getUserId(source)
  if not user_id then return nil end

  local effectiveOwnerId = ownerId or user_id

  local buildingName = homeName
  if homeName:match(" %- Apt %d+") then
    buildingName = homeName:match("(.+) %- Apt %d+")
  end

  DebugPrint(string.format("getOrCreateRoutingBucket - homeName: %s, buildingName: %s", homeName, buildingName), "info")

  local isRobbery = homeName:match("^robbery_") ~= nil

  local homeConfig = nil
  if not isRobbery then
    for _, home in ipairs(CFG['homes']) do
      if home.name == buildingName then
        homeConfig = home
        break
      end
    end

    if not homeConfig then
      DebugPrint(string.format("Casa '%s' (buildingName: %s) não encontrada no config!", homeName, buildingName), "error")
      return nil
    end
  end

  local bucketKey = string.format("%s_%d", homeName, effectiveOwnerId)

  if not isRobbery and homeConfig.type == 'apartment' then
    if not routingBuckets[bucketKey] then
      routingBuckets[bucketKey] = {
        bucket = nextRoutingBucket,
        players = {}
      }
      nextRoutingBucket = nextRoutingBucket + 1
      DebugPrint(
        string.format("Criado novo routing bucket %d para apartamento '%s' (dono: %d)", routingBuckets[bucketKey].bucket,
          homeName, effectiveOwnerId), "success")
    end

    table.insert(routingBuckets[bucketKey].players, user_id)
    DebugPrint(
      string.format("User_id %d adicionado ao routing bucket %d do apartamento '%s'", user_id,
        routingBuckets[bucketKey].bucket, homeName), "info")

    SetPlayerRoutingBucket(tostring(source), routingBuckets[bucketKey].bucket)
    return routingBuckets[bucketKey].bucket
  else
    if not routingBuckets[bucketKey] then
      routingBuckets[bucketKey] = {
        bucket = nextRoutingBucket,
        players = {}
      }
      nextRoutingBucket = nextRoutingBucket + 1
      DebugPrint(
        string.format("Criado novo routing bucket %d para casa '%s' (dono: %d)", routingBuckets[bucketKey].bucket,
          homeName,
          effectiveOwnerId), "success")
    end

    table.insert(routingBuckets[bucketKey].players, user_id)
    DebugPrint(
      string.format("User_id %d adicionado ao routing bucket %d da casa '%s'", user_id, routingBuckets[bucketKey].bucket,
        homeName), "info")

    SetPlayerRoutingBucket(tostring(source), routingBuckets[bucketKey].bucket)
    return routingBuckets[bucketKey].bucket
  end
end)

lib.callback.register('homes:resetRoutingBucket', function(source)
  if not true then return false end
  local user_id = Adapter:getUserId(source)
  if not user_id then return false end

  SetPlayerRoutingBucket(tostring(source), 0)
  DebugPrint(string.format("User_id %d resetado para routing bucket 0", user_id), "info")

  return true
end)

lib.callback.register('homes:checkOwnership', function(source, homeName)
  local user_id = Adapter:getUserId(source)

  if not user_id then return { owned = false, available = false, iptuOverdue = false } end

  local homeConfig = nil
  for _, home in ipairs(CFG['homes']) do
    if home.name == homeName then
      homeConfig = home
      break
    end
  end

  if homeConfig and homeConfig.type == 'apartment' then
    local userApartments = exports.oxmysql:query_async(
      "SELECT name, building_name, apartment_number, iptu FROM ds_homes WHERE user_id = ? AND building_name = ?",
      {
        user_id,
        homeName
      })

    if userApartments and userApartments[1] then
      local apartmentData = userApartments[1]
      local iptuOverdue = false

      if homeConfig.needsIptu and apartmentData.iptu then
        iptuOverdue = os.time() > apartmentData.iptu
      end

      return {
        owned = true,
        available = false,
        iptuOverdue = iptuOverdue,
        apartmentName = apartmentData.name
      }
    end

    local apartmentsInBuilding = exports.oxmysql:query_async(
      "SELECT name, user_id, residents FROM ds_homes WHERE building_name = ?",
      {
        homeName
      })

    if apartmentsInBuilding then
      for _, apt in ipairs(apartmentsInBuilding) do
        if apt.residents and apt.residents ~= "" then
          local residents = normalizeResidents(json.decode(apt.residents) or {})
          for _, resident in ipairs(residents) do
            if resident.id == user_id then
              return {
                owned = false,
                available = false,
                iptuOverdue = false,
                isResident = true,
                canFurnish = resident.canFurnish,
                owner_id = apt.user_id,
                apartmentName = apt.name
              }
            end
          end
        end
      end
    end

    return { owned = false, available = true, iptuOverdue = false }
  else
    local dbResult = exports.oxmysql:query_async(
      "SELECT name, iptu FROM ds_homes WHERE user_id = ? AND name = ?",
      {
        user_id,
        homeName
      })

    if dbResult and dbResult[1] then
      local userHomeData = dbResult[1]
      local iptuOverdue = false

      if homeConfig and homeConfig.needsIptu and userHomeData.iptu then
        iptuOverdue = os.time() > userHomeData.iptu
      end

      return { owned = true, available = false, iptuOverdue = iptuOverdue }
    end

    local homeOccupied = exports.oxmysql:query_async("SELECT user_id, residents FROM ds_homes WHERE name = ?", {
      homeName
    })

    if homeOccupied and homeOccupied[1] then
      if homeOccupied[1].residents and homeOccupied[1].residents ~= "" then
        local residents = normalizeResidents(json.decode(homeOccupied[1].residents) or {})

        for _, resident in ipairs(residents) do
          if resident.id == user_id then
            return {
              owned = false,
              available = false,
              iptuOverdue = false,
              isResident = true,
              canFurnish = resident.canFurnish,
              owner_id = homeOccupied[1].user_id
            }
          end
        end
      end

      return { owned = false, available = false, iptuOverdue = false, owner_id = homeOccupied[1].user_id }
    end

    return { owned = false, available = true, iptuOverdue = false }
  end
end)

lib.callback.register('homes:requestEntry', function(source, homeName, ownerId)
  if not true then return { success = false, message = _L('script_not_authenticated') } end
  local user_id = Adapter:getUserId(source)

  if not user_id or not ownerId then
    return { success = false, message = _L('invalid_data') }
  end

  local ownerSource = Adapter:getUserSource(ownerId)

  if not ownerSource then
    return { success = false, message = _L('owner_not_online') }
  end

  local identity = Adapter:getUserIdentity(user_id)
  local visitorName = identity and (identity.name .. " " .. identity.surname) or _L('unknown')

  local authorized = Adapter:request(ownerSource,
    _L('entry_request_prompt', visitorName, source), 30)

  if authorized then
    DebugPrint(string.format("User_id %d autorizou user_id %d a entrar na casa '%s'", ownerId, user_id, homeName), "info")
    return { success = true, message = _L('authorized_to_enter'), ownerId = ownerId }
  else
    DebugPrint(string.format("User_id %d negou entrada de user_id %d na casa '%s'", ownerId, user_id, homeName),
      "warning")
    return { success = false, message = _L('owner_denied_entry') }
  end
end)

lib.callback.register('homes:getAvailableHomes', function(source, page, limit, filters)
  if not true then return { items = {}, total = 0, pages = 0 } end

  page = page or 1
  limit = limit or 50
  local offset = (page - 1) * limit
  filters = filters or {}

  local occupiedNames = Cache.getOccupiedHomes()
  if not occupiedNames then
    local occupiedHomes = exports.oxmysql:query_async("SELECT name FROM ds_homes")
    occupiedNames = {}
    if occupiedHomes then
      for _, home in ipairs(occupiedHomes) do
        occupiedNames[home.name] = true
      end
    end
    Cache.setOccupiedHomes(occupiedNames)
  end

  local filteredHomes = {}
  for i, home in ipairs(CFG['homes']) do
    if not occupiedNames[home.name] then
      local matchesPrice = true
      if filters.minPrice and home.price < filters.minPrice then
        matchesPrice = false
      end
      if filters.maxPrice and home.price > filters.maxPrice then
        matchesPrice = false
      end

      local matchesType = not filters.type or filters.type == "" or home.type == filters.type

      local matchesSearch = not filters.search or filters.search == "" or
          string.find(string.lower(home.name), string.lower(filters.search)) or
          (home.slogan and string.find(string.lower(home.slogan), string.lower(filters.search)))

      if matchesPrice and matchesType and matchesSearch then
        local interiorConfig = nil
        if home.isModInterior ~= false and home.interior then
          interiorConfig = CFG['interiors'][home.interior]
        end
        local iptuValue = nil
        if home.needsIptu then
          local iptuPercentage = CFG['preferences'] and CFG['preferences'].iptuPercentage or 0.15
          iptuValue = math.floor(home.price * iptuPercentage)
        end
        table.insert(filteredHomes, {
          id = i,
          name = home.name,
          slogan = home.slogan,
          price = home.price,
          bedrooms = interiorConfig and interiorConfig.bedrooms or 0,
          bathrooms = interiorConfig and interiorConfig.bathrooms or 0,
          storage = interiorConfig and interiorConfig.storage or 0,
          iptu = iptuValue,
          image = home.image,
          type = home.type,
          coinsPrice = home.coinsPrice or home.price,
          paymentMethods = home.paymentMethod or (CFG['preferences'].coins and CFG['preferences'].coins.enabled and "both" or "money")
        })
      end
    end
  end

  local total = #filteredHomes
  local pages = math.ceil(total / limit)

  local paginatedHomes = {}
  local startIdx = offset + 1
  local endIdx = math.min(offset + limit, total)

  for i = startIdx, endIdx do
    table.insert(paginatedHomes, filteredHomes[i])
  end

  return {
    items = paginatedHomes,
    total = total,
    page = page,
    pages = pages,
    limit = limit
  }
end)

lib.callback.register('homes:getPropertyDetails', function(source, propertyName)
  if not true then return nil end
  local formattedName = propertyName:gsub("-", " "):gsub("(%a)([%w_']*)", function(first, rest)
    return first:upper() .. rest:lower()
  end)

  local homeData = nil
  local homeIndex = nil

  for i, home in ipairs(CFG['homes']) do
    if home.name:lower() == formattedName:lower() then
      homeData = home
      homeIndex = i
      break
    end
  end

  if not homeData then return nil end

  local interiorConfig = nil
  if homeData.isModInterior ~= false and homeData.interior then
    interiorConfig = CFG['interiors'][homeData.interior]
  end

  local iptuValue = 0
  if homeData.needsIptu then
    local iptuPercentage = CFG['preferences'] and CFG['preferences'].iptuPercentage or 0.15
    iptuValue = math.floor(homeData.price * iptuPercentage)
  end

  local images = { homeData.image }
  if interiorConfig and interiorConfig.images then
    images = interiorConfig.images
  elseif homeData.images then
    images = homeData.images
  end

  return {
    id = homeIndex,
    name = homeData.name,
    slogan = homeData.slogan,
    price = homeData.price,
    bedrooms = interiorConfig and interiorConfig.bedrooms or 0,
    bathrooms = interiorConfig and interiorConfig.bathrooms or 0,
    storage = interiorConfig and interiorConfig.storage or 0,
    iptu = iptuValue,
    description = homeData.description or _L('default_description'),
    images = images,
    interior = homeData.interior,
    coinsPrice = homeData.coinsPrice or homeData.price,
    paymentMethods = homeData.paymentMethod or (CFG['preferences'].coins and CFG['preferences'].coins.enabled and "both" or "money")
  }
end)


RegisterCommand('dshomes:debug', function(source, args)
  if source ~= 0 then return end
  CFG['preferences'].debug = not CFG['preferences'].debug
  print(string.format("^5[DS-HOMES]^0 Debug %s", CFG['preferences'].debug and "^2ATIVADO^0" or "^1DESATIVADO^0"))
end, false)

RegisterCommand('dshomes:cache:stats', function(source, args)
  if source ~= 0 then
    return
  end
  Cache.printStats()
end, false)

RegisterCommand('dshomes:cache:clear', function(source, args)
  if source ~= 0 then
    return
  end

  Cache.clearAll()
  DebugPrint("Todos os caches foram limpos!", "success")
end, false)

RegisterCommand('dshomes:cache:invalidate', function(source, args)
  if source ~= 0 then
    return
  end

  local cacheType = args[1]
  local targetUserId = tonumber(args[2])

  if not cacheType then
    DebugPrint("Tipo de cache inválido!", "error")
    DebugPrint("Tipos: user, furniture, homes, marketplace, balance", "info")
    return
  end

  if cacheType == "user" and targetUserId then
    Cache.invalidateUser(targetUserId)
    DebugPrint(string.format("Cache do user_id %d invalidado!", targetUserId), "success")
  elseif cacheType == "furniture" and targetUserId then
    Cache.invalidateUserFurniture(targetUserId)
    DebugPrint(string.format("Cache de móveis do user_id %d invalidado!", targetUserId), "success")
  elseif cacheType == "homes" then
    Cache.invalidateOccupiedHomes()
    DebugPrint("Cache de casas ocupadas invalidado!", "success")
  elseif cacheType == "marketplace" then
    Cache.invalidateMarketplace()
    DebugPrint("Cache do marketplace invalidado!", "success")
  elseif cacheType == "balance" and targetUserId then
    Cache.invalidateSalesBalance(targetUserId)
    DebugPrint(string.format("Cache de saldo do user_id %d invalidado!", targetUserId), "success")
  else
    DebugPrint("Tipo de cache inválido ou user_id não fornecido!", "error")
    DebugPrint("Tipos: user, furniture, homes, marketplace, balance", "info")
  end
end, false)

exports('isPlayerInHome', function(user_id)
  if playersInsideHomes[user_id] then
    return {
      inHome = true,
      homeName = playersInsideHomes[user_id].homeName,
      ownerId = playersInsideHomes[user_id].ownerId
    }
  end
  return { inHome = false }
end)

exports('isUserInsideHome', function(source, houseId)
  local user_id = Adapter:getUserId(source)
  if not user_id then return false end
  local state = playersInsideHomes[user_id]
  if not state then return false end
  if houseId and state.homeName ~= houseId then return false end
  return true
end)

exports('getAllHomes', function()
  return CFG['homes'] or {}
end)

exports('getPlayerResidences', function(user_id)
  if not user_id then
    return { success = false, properties = {} }
  end

  local properties = exports.oxmysql:query_async(
    [[
      SELECT
        id,
        user_id,
        name,
        building_name,
        apartment_number,
        iptu,
        residents,
        has_garage,
        garage_position
      FROM ds_homes
      WHERE user_id = ?
    ]],
    { user_id }
  )

  if not properties then
    return { success = false, properties = {} }
  end

  local result = {}
  for _, property in ipairs(properties) do
    local homeConfig = nil
    local propertyName = property.building_name or property.name

    for _, home in ipairs(CFG['homes']) do
      if home.name == propertyName then
        homeConfig = home
        break
      end
    end

    local propertyData = {
      id = property.id,
      name = property.name,
      buildingName = property.building_name,
      apartmentNumber = property.apartment_number,
      iptu = property.iptu,
      residents = property.residents and json.decode(property.residents) or {},
      houseCoords = homeConfig and homeConfig.coords or nil,
      type = homeConfig and homeConfig.type or nil,
      interior = homeConfig and homeConfig.interior or nil,
      price = homeConfig and homeConfig.price or nil,
      needsIptu = homeConfig and homeConfig.needsIptu or false
    }

    if property.has_garage and property.garage_position then
      local garageData = json.decode(property.garage_position)
      if garageData and garageData.x then
        propertyData.garageData = {
          x = garageData.x,
          y = garageData.y,
          z = garageData.z,
          heading = garageData.heading
        }
      end
    end

    table.insert(result, propertyData)
  end

  return {
    success = true,
    properties = result
  }
end)

local SERVER = IsDuplicityVersion()
Adapter = {}

if SERVER then
  local Tunnel = module("vrp", "lib/Tunnel")
  local Proxy = module("vrp", "lib/Proxy")
  vRP = Proxy.getInterface("vRP")
  vRPclient = Tunnel.getInterface("vRP")

  src = {}
  Tunnel.bindInterface(GetCurrentResourceName(), src)
  vCLIENT = Tunnel.getInterface(GetCurrentResourceName())

  function Adapter:getUserId(source)
    return vRP.Passport(source)
  end

  function Adapter:getUserSource(user_id)
    return vRP.Source(user_id)
  end

  function Adapter:getUserIdentity(user_id)
    local identity = vRP.Identity(user_id)
    if not identity then return { name = "Desconhecido", surname = "" } end
    return {
      name = identity.name or "Desconhecido",
      surname = identity.name2 or "",
    }
  end

  function Adapter:hasPermission(user_id, permission)
    return vRP.HasPermission(user_id, permission)
  end

  function Adapter:getUsersByPermission(permission)
    return vRP.NumPermission(permission)
  end

  function Adapter:tryFullPayment(user_id, amount)
    return vRP.PaymentFull(user_id, amount)
  end

  function Adapter:giveMoney(user_id, amount)
    return vRP.GiveBank(user_id, amount)
  end

    function Adapter:giveBankMoney(user_id, amount)
    return vRP.GiveBank(user_id, amount)
  end

  function Adapter:request(source, message, timeout)
    return vRP.Request(source, message)
  end

  function Adapter:getInventory(user_id)
    return vRP.Inventory(user_id)
  end

  function Adapter:getItemDefinition(item)
    local body = itemBody(item)
    if body then
      return { name = body["Name"], weight = body["Weight"], index = body["Index"] }
    end
    return nil
  end

  function Adapter:getItemName(item)
    return itemName(item)
  end

  function Adapter:getItemWeight(item)
    return itemWeight(item)
  end

  function Adapter:canStoreItem(user_id, item)
    return true
  end

  function Adapter:getItemImage(item)
    local index = itemIndex(item)
    local imageIndex = index or item
    return string.format(CFG['preferences'].imagesDirectory, imageIndex)
  end

  function Adapter:computeInvWeight(user_id, weight)
    return (vRP.InventoryWeight(user_id) + weight) <= vRP.GetWeight(user_id)
  end

  function Adapter:tryGetInventoryItem(user_id, item, quantity)
    return vRP.TakeItem(user_id, item, quantity)
  end

  function Adapter:giveInventoryItem(user_id, item, quantity)
    return vRP.GiveItem(user_id, item, quantity)
  end


  function Adapter:getUserVehicles(user_id)
    local vehicles = exports["oxmysql"]:query_async(
      "SELECT vehicle, plate, engine, body, fuel, nitro, doors, windows, tyres, snt_mods FROM vehicles WHERE Passport = ? AND work = 'false' AND arrest = 0",
      { user_id }
    )

    if not vehicles then return {} end

    local result = {}
    for _, v in ipairs(vehicles) do
      local isSpawned = false
      if GetResourceState('garages') == 'started' then
        isSpawned = exports['garages']:isVehicleSpawnedByPlate(v.plate)
      end

      if not isSpawned then
        table.insert(result, {
          model = v.vehicle,
          plate = v.plate,
          engine = v.engine,
          body = v.body,
          fuel = v.fuel,
          nitro = v.nitro,
          doors = v.doors,
          windows = v.windows,
          tyres = v.tyres,
          mods = v.snt_mods
        })
      end
    end

    return result
  end

  function Adapter:createVehicle(vehicleData, coords)
    local modelHash = GetHashKey(vehicleData.model)

    local vehicle = CreateVehicle(modelHash, coords.x, coords.y, coords.z, coords.w or 0.0, true, true)

    if not vehicle or vehicle == 0 then
      return nil
    end

    local timeout = 0
    while not DoesEntityExist(vehicle) and timeout < 50 do
      Wait(10)
      timeout = timeout + 1
    end

    if not DoesEntityExist(vehicle) then
      return nil
    end

    if vehicleData.plate then
      SetVehicleNumberPlateText(vehicle, vehicleData.plate)
    end

    if vehicleData.body then
      SetVehicleBodyHealth(vehicle, vehicleData.body + 0.0)
    end

    if vehicleData.doors then
      local doors = type(vehicleData.doors) == 'string' and json.decode(vehicleData.doors) or vehicleData.doors
      if doors then
        for number, status in pairs(doors) do
          if status then
            SetVehicleDoorBroken(vehicle, parseInt(number), true)
          end
        end
      end
    end

    return vehicle
  end

  function Adapter:spawnPlayerVehicle(source, vehicleData)
    local user_id = self:getUserId(source)
    if not user_id then return false end

    local ped = GetPlayerPed(source)
    if not ped or ped == 0 then return false end

    local playerCoords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)

    local rad = math.rad(heading)
    local spawnX = playerCoords.x - math.sin(rad) * 3.0
    local spawnY = playerCoords.y + math.cos(rad) * 3.0
    local spawnZ = playerCoords.z

    local modelHash = GetHashKey(vehicleData.model)
    local vehicle = CreateVehicle(modelHash, spawnX, spawnY, spawnZ, heading, true, true)

    local timeout = 0
    while not DoesEntityExist(vehicle) and timeout < 50 do
      Wait(100)
      timeout = timeout + 1
    end

    if not DoesEntityExist(vehicle) then
      return false
    end

    local netId = NetworkGetNetworkIdFromEntity(vehicle)

    if vehicleData.plate then
      SetVehicleNumberPlateText(vehicle, vehicleData.plate)

      local tries = 0
      while GetVehicleNumberPlateText(vehicle) ~= vehicleData.plate and tries < 50 do
        Wait(100)
        tries = tries + 1
      end
    end

    if vehicleData.body then
      SetVehicleBodyHealth(vehicle, vehicleData.body + 0.0)
    end

    SetVehicleDoorsLocked(vehicle, 2)

    local nitro = vehicleData.nitro and parseInt(vehicleData.nitro) or 0
    if nitro > 0 then
      Entity(vehicle).state:set("Nitro", nitro, true)
    end

    Entity(vehicle).state:set("bHotwired", 1, true)
    Entity(vehicle).state.plate = user_id

    if vehicleData.doors then
      local doors = type(vehicleData.doors) == 'string' and json.decode(vehicleData.doors) or vehicleData.doors
      if doors then
        for number, status in pairs(doors) do
          if status then
            SetVehicleDoorBroken(vehicle, parseInt(number), true)
          end
        end
      end
    end

    TriggerClientEvent("garages:createVehicle", source, vehicle, netId,
      vehicleData.engine, nil,
      vehicleData.windows, vehicleData.tyres, false
    )

    if vehicleData.plate then
      TriggerEvent("engine:tryFuel", vehicleData.plate, vehicleData.fuel or 100)
    end

    if vehicleData.mods then
      CreateThread(function()
        if GetResourceState('snt-mechanic') == 'started' then
          local vehMods = type(vehicleData.mods) == 'string' and json.decode(vehicleData.mods) or vehicleData.mods
          if type(vehMods) == 'table' then
            exports['snt-mechanic']:applyVehicleMods(netId, vehicleData.plate, vehicleData.model, vehMods)
          end
        end
      end)
    end

    if GetResourceState('garages') == 'started' and vehicleData.plate then
      exports['garages']:addVehiclePlateToCache(vehicleData.plate, user_id, vehicleData.model, netId)
    end

    SetPedIntoVehicle(ped, vehicle, -1)

    return true
  end
else
  RegisterCommand('testinterior', function(source, args)
    local interiorName = args[1]

    if not interiorName then
      TriggerEvent("Notify", "negado", "Use: /testinterior [nome_do_interior]", 5000)
      return
    end

    local interiorConfig = CFG['interiors'][interiorName]

    if not interiorConfig then
      TriggerEvent("Notify", "negado", "Interior não encontrado! Verifique o nome no config.", 5000)
      return
    end

    if currentHome and currentHome.homeObject and DoesEntityExist(currentHome.homeObject) then
      DeleteObject(currentHome.homeObject)
      DeleteEntity(currentHome.homeObject)
    end
    if currentHome and currentHome.furnitureObjects then
      for _, obj in ipairs(currentHome.furnitureObjects) do
        if DoesEntityExist(obj) then
          DeleteObject(obj)
          DeleteEntity(obj)
        end
      end
    end
    insideHome = false
    currentHome = nil

    local ped = PlayerPedId()
    local testCoords = vector3(0.0, 0.0, 1500.0)

    local existingObjects = GetGamePool('CObject')
    for _, obj in ipairs(existingObjects) do
      local objCoords = GetEntityCoords(obj)
      if #(objCoords - testCoords) < 50.0 then
        if DoesEntityExist(obj) then
          DeleteObject(obj)
          DeleteEntity(obj)
        end
      end
    end

    Wait(100)

    DoScreenFadeOut(600)
    Wait(600)

    local homeObject = CreateObjectNoOffset(GetHashKey(interiorName), testCoords.x, testCoords.y, testCoords.z, false,
      false, false)

    local timeout = GetGameTimer() + 10000
    while not DoesEntityExist(homeObject) and GetGameTimer() < timeout do
      Wait(10)
    end

    if DoesEntityExist(homeObject) then
      FreezeEntityPosition(homeObject, true)
      SetEntityHeading(homeObject, interiorConfig.spawnHeading)
      SetEntityAsMissionEntity(homeObject, true, true)

      local exitCoords = vector3(
        testCoords.x + interiorConfig.exitOffsets[1],
        testCoords.y + interiorConfig.exitOffsets[2],
        testCoords.z + interiorConfig.exitOffsets[3]
      )

      SetEntityCoords(ped, exitCoords.x, exitCoords.y, exitCoords.z, 1, 0, 0, 0)

      RequestCollisionAtCoord(testCoords.x, testCoords.y, testCoords.z)
      local collisionTimeout = GetGameTimer() + 10000
      while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < collisionTimeout do
        Wait(10)
      end

      Wait(500)
      DoScreenFadeIn(600)

      TriggerEvent("Notify", "sucesso",
        string.format("Interior '%s' carregado! Use /getoffset para pegar coordenadas.", interiorName), 10000)

      if not insideHome then
        insideHome = true
        currentHome = {
          homeObject = homeObject,
          exitCoords = vector3(0, 0, 0),
          chestCoords = vector3(0, 0, 0),
          homeData = { coords = vector3(0, 0, 0), interior = interiorName, name = "Test" },
          furnitureObjects = {},
          isVisitor = false,
          isResident = false
        }
      end
    else
      DoScreenFadeIn(600)
      TriggerEvent("Notify", "negado", "Erro ao carregar interior!", 5000)
    end
  end)

  RegisterCommand('getoffset', function()
    -- if not insideHome or not currentHome or not currentHome.homeData then
    --   TriggerEvent("Notify", "negado", "Você precisa estar dentro de um interior! Use /testinterior primeiro.", 5000)
    --   return
    -- end

    local ped = PlayerPedId()
    local playerCoords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)

    -- local isModInterior = currentHome.homeData.isModInterior ~= false
    -- local interiorName = currentHome.homeData.interior or "Interior Nativo"
    local baseCoords

    if isModInterior then
      baseCoords = vector3(currentHome.homeData.coords.x, currentHome.homeData.coords.y, 1500.0)
    else
      baseCoords = currentHome.homeData.interiorCoords
    end

    print("^5[DS-HOMES]^0 ^2Coordenadas copiadas!^0")
    print("^5Heading:^0 " .. string.format("%.2f", heading))
    print("^5Base coords:^0 " .. string.format("%.2f, %.2f, %.2f", baseCoords.x, baseCoords.y, baseCoords.z))
    print("^5Coordenadas absolutas:^0 " ..
      string.format("vector3(%.2f, %.2f, %.2f)", playerCoords.x, playerCoords.y, playerCoords.z))

    if isModInterior then
      local offsetX = playerCoords.x - baseCoords.x
      local offsetY = playerCoords.y - baseCoords.y
      local offsetZ = playerCoords.z - baseCoords.z
      local offsetString = string.format("{ %.2f, %.2f, %.2f }", offsetX, offsetY, offsetZ)
      print("^5Offset (para config):^0 " .. offsetString)
      TriggerEvent("Notify", "sucesso", "Offset: " .. offsetString, 8000)
    else
      local coordsString = string.format("vector3(%.2f, %.2f, %.2f)", playerCoords.x, playerCoords.y, playerCoords.z)
      print("^5Para config (coordenada):^0 " .. coordsString)
      TriggerEvent("Notify", "sucesso", coordsString, 8000)
    end

    TriggerEvent("Notify", "sucesso", "Coordenadas copiadas para o console F8!", 5000)
  end)
end


function getMaxProperties()
  return 5
end

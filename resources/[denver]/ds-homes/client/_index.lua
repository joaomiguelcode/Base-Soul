RPC = lib.callback

insideHome = false
currentHome = nil
isUsingChest = false
currentPhoneProp = nil
currentBuildingName = nil
robberyLocations = robberyLocations or {}
playerFrozen = false
playerUnfrozenTime = 0
enteringHome = false
local cachedIsAdmin = nil

local function checkAdminOnly()
  if not CFG['preferences'].adminOnly then return true end
  if cachedIsAdmin == nil then
    local result = lib.callback.await('homes:admin:checkPermission', false)
    cachedIsAdmin = result and result.allowed or false
  end
  return cachedIsAdmin
end

local usingPhone = false
local availableHomesBlips = {}
local blipsVisible = false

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

AddEventHandler('onResourceStop', function(resourceName)
  if GetCurrentResourceName() ~= resourceName then return end

  if isUsingChest then
    isUsingChest = false
  end

  if insideHome and currentHome and currentHome.exitCoords then
    TriggerServerEvent('homes:playerExitedHome')

    local ped = PlayerPedId()
    SetEntityCoords(ped, currentHome.exitCoords.x, currentHome.exitCoords.y, currentHome.exitCoords.z, 1, 0, 0, 0)

    if currentHome.homeObject and DoesEntityExist(currentHome.homeObject) then
      DeleteObject(currentHome.homeObject)
    end
  end

  for _, blip in ipairs(availableHomesBlips) do
    if DoesBlipExist(blip) then
      RemoveBlip(blip)
    end
  end
  availableHomesBlips = {}
end)

function DrawText3D(x, y, z, text)
  local onScreen, _x, _y = GetScreenCoordFromWorldCoord(x, y, z)
  if onScreen then
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(text)
    SetTextColour(255, 255, 255, 255)
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextOutline()
    SetTextCentre(1)
    EndTextCommandDisplayText(_x, _y)
  end
end

function CreatePhoneProp()
  if currentPhoneProp and DoesEntityExist(currentPhoneProp) then
    DeleteEntity(currentPhoneProp)
  end

  local ped = PlayerPedId()
  local phoneModel = GetHashKey("prop_npc_phone_02")

  RequestModel(phoneModel)
  local timeout = 0
  while not HasModelLoaded(phoneModel) and timeout < 5000 do
    Citizen.Wait(10)
    timeout = timeout + 10
  end

  if HasModelLoaded(phoneModel) then
    currentPhoneProp = CreateObject(phoneModel, 0.0, 0.0, 0.0, true, true, false)
    local boneIndex = GetPedBoneIndex(ped, 28422)
    AttachEntityToEntity(currentPhoneProp, ped, boneIndex, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(phoneModel)
  end
end

function DeletePhoneProp()
  if currentPhoneProp and DoesEntityExist(currentPhoneProp) then
    DeleteEntity(currentPhoneProp)
    currentPhoneProp = nil
  end
end

RegisterCommand("casas", function(_, args, rawCommand)
  if not checkAdminOnly() then return end

  SendNUIMessage({ action = 'open' })
  SetNuiFocus(true, true)

  if CFG['preferences'].usePhoneAnimation and not IsPedInAnyVehicle(PlayerPedId(), false) then
    local ped = PlayerPedId()
    RequestAnimDict("cellphone@")
    while not HasAnimDictLoaded("cellphone@") do
      Citizen.Wait(0)
    end
    TaskStartScenarioInPlace(ped, "WORLD_HUMAN_STAND_MOBILE", 0, true)
  end
end)

RegisterNetEvent('homes:removeConfigHome', function(homeName)
  for i = #CFG['homes'], 1, -1 do
    if CFG['homes'][i].name == homeName then
      table.remove(CFG['homes'], i)
      break
    end
  end

  if blipsVisible then
    for _, blip in ipairs(availableHomesBlips) do
      if DoesBlipExist(blip) then
        RemoveBlip(blip)
      end
    end
    availableHomesBlips = {}
    blipsVisible = false
  end
end)

RegisterCommand("casas2", function()
  if not checkAdminOnly() then return end

  if blipsVisible then
    for _, blip in ipairs(availableHomesBlips) do
      if DoesBlipExist(blip) then
        RemoveBlip(blip)
      end
    end
    availableHomesBlips = {}
    blipsVisible = false
    TriggerEvent("Notify", "sucesso", _L('blips_sale_removed'), 3000)
  else
    local availableHomes = lib.callback.await('homes:getAvailableHomes', false, 1, 10000, nil)

    if not availableHomes or not availableHomes.items or #availableHomes.items == 0 then
      TriggerEvent("Notify", "negado", _L('no_homes_for_sale'), 5000)
      return
    end

    for _, home in ipairs(availableHomes.items) do
      local homeConfig = nil
      for _, configHome in ipairs(CFG['homes']) do
        if configHome.name == home.name then
          homeConfig = configHome
          break
        end
      end

      if homeConfig and homeConfig.coords then
        local blip = AddBlipForCoord(homeConfig.coords.x, homeConfig.coords.y, homeConfig.coords.z)
        SetBlipSprite(blip, 375)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, 0.8)
        SetBlipColour(blip, 2)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(home.name)
        EndTextCommandSetBlipName(blip)
        table.insert(availableHomesBlips, blip)
      end
    end

    blipsVisible = true
    TriggerEvent("Notify", "sucesso", _L('homes_marked_on_map'), 5000)
  end
end)


RegisterCommand('+enterHome', function()
  print(string.format("[DS-HOMES DEBUG] +enterHome fired | nearGarage=%s | nearGarageInVehicle=%s | pendingStore=%s | insideHome=%s",
    tostring(nearGarage), tostring(nearGarageInVehicle), tostring(pendingStoreVehicle ~= nil), tostring(insideHome)))
  if nearGarageInVehicle and pendingStoreVehicle then
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    if vehicle and vehicle ~= 0 then
      local plate = GetVehicleNumberPlateText(vehicle)
      local model = GetEntityModel(vehicle)
      local netId = NetworkGetNetworkIdFromEntity(vehicle)
      TriggerServerEvent('ds-homes:storeVehicle', plate, model, netId, pendingStoreVehicle.name)
    end
    return
  end

  if nearGarage and not insideHome and not IsPedInAnyVehicle(PlayerPedId(), false) then
    EnterGarageInterior()
    return
  end

  if not insideHome and not checkAdminOnly() then return end

  if insideHome then
    if not currentHome or not currentHome.homeData then
      DebugPrint("Tentou sair mas currentHome é nil, resetando estado", "error")
      insideHome = false
      currentHome = nil
      return
    end

    local ped = PlayerPedId()
    local playerCoords = GetEntityCoords(ped)

    local exitDistance = #(playerCoords - currentHome.interiorExitCoords)

    if exitDistance < 2.0 then
      exitHome()
    end
    return
  end

  local ped = PlayerPedId()
  local playerCoords = GetEntityCoords(ped)
  local closestHome = nil
  local closestDistance = 3.0

  for i, home in ipairs(CFG['homes']) do
    local distance = #(playerCoords - home.coords)
    if distance < closestDistance then
      closestDistance = distance
      closestHome = home
      closestHome.index = i
    end
  end

  if closestHome then
    local result = lib.callback.await('homes:checkOwnership', false, closestHome.name)

    if closestHome.type == 'apartment' and not result.available then
      TriggerEvent("Notify", "aviso", _L('use_intercom_key'), 5000)
      return
    end
    if result.owned then
      if result.iptuOverdue then
        TriggerEvent("Notify", "negado", _L('iptu_overdue_cannot_enter'), 5000)
      else
        local homeDataWithInterior = lib.callback.await('homes:getHomeDataWithInterior', false, closestHome.name, nil)
        enterHome(homeDataWithInterior or closestHome, nil, false)
      end
    elseif result.isResident then
      TriggerEvent("Notify", "sucesso", _L('entering_as_resident'), 3000)
      local homeDataWithInterior = lib.callback.await('homes:getHomeDataWithInterior', false, closestHome.name,
        result.owner_id)
      enterHome(homeDataWithInterior or closestHome, result.owner_id, true, nil, result.canFurnish)
    elseif result.available then
      SendNUIMessage({
        action = 'open',
        data = {
          route = '/property/' .. closestHome.name
        }
      })
      SetNuiFocus(true, true)

      if CFG['preferences'].usePhoneAnimation and not IsPedInAnyVehicle(PlayerPedId(), false) then
        local ped = PlayerPedId()
        RequestAnimDict("cellphone@")
        while not HasAnimDictLoaded("cellphone@") do
          Citizen.Wait(0)
        end
        TaskStartScenarioInPlace(ped, "WORLD_HUMAN_STAND_MOBILE", 0, true)
      end
    else
      TriggerEvent("Notify", "sucesso", _L('requesting_owner_authorization'), 5000)
      local requestResult = lib.callback.await('homes:requestEntry', false, closestHome.name, result.owner_id)

      if requestResult and requestResult.success then
        TriggerEvent("Notify", "sucesso", _L('authorized_to_enter_client'), 5000)
        local homeDataWithInterior = lib.callback.await('homes:getHomeDataWithInterior', false, closestHome.name,
          requestResult.ownerId)
        enterHome(homeDataWithInterior or closestHome, requestResult.ownerId, false)
      else
        TriggerEvent("Notify", "negado", requestResult and requestResult.message or _L('entry_denied'), 5000)
      end
    end
  end
end, false)

RegisterCommand('-enterHome', function() end, false)

RegisterKeyMapping('+enterHome', _L('keymapping_enter_exit'), 'keyboard', 'E')

RegisterCommand('+useIntercom', function()
  if insideHome then return end
  if not checkAdminOnly() then return end

  local ped = PlayerPedId()
  local playerCoords = GetEntityCoords(ped)
  local closestHome = nil
  local closestDistance = 3.0

  for i, home in ipairs(CFG['homes']) do
    local distance = #(playerCoords - home.coords)
    if distance < closestDistance then
      closestDistance = distance
      closestHome = home
      closestHome.index = i
    end
  end

  if not closestHome then
    return
  end

  if closestHome and closestHome.type == 'apartment' then
    currentBuildingName = closestHome.name
    DebugPrint(string.format("Abrindo interfone para edifício '%s'", closestHome.name), "info")
    SendNUIMessage({
      action = 'open:intercom',
      data = { buildingName = closestHome.name }
    })
    SetNuiFocus(true, true)

    -- RequestAnimDict("cellphone@")
    -- while not HasAnimDictLoaded("cellphone@") do
    --   Citizen.Wait(0)
    -- end

    -- CreatePhoneProp()
    -- TaskPlayAnim(ped, "cellphone@", "cellphone_text_in", 2.0, 3.0, -1, 48)
    -- if not IsEntityPlayingAnim(ped, "cellphone@", "cellphone_text_read_base", 3) and not IsEntityPlayingAnim(ped, "cellphone@", "cellphone_swipe_screen", 3) then
    --   TaskPlayAnim(ped, "cellphone@", "cellphone_text_read_base", 2.0, 3.0, -1, 49, 0, 0, 0, 0)
    -- end
  end
end, false)

RegisterCommand('-useIntercom', function() end, false)

RegisterKeyMapping('+useIntercom', _L('keymapping_intercom'), 'keyboard', 'H')

function enterHome(homeData, ownerId, isResident, apartmentName, canFurnish)
  local isModInterior = homeData.isModInterior ~= false
  local interior = homeData.interior
  local propertyCoords = homeData.coords
  local interiorConfig = nil

  if isModInterior then
    interiorConfig = CFG['interiors'][interior]
    if not interiorConfig then
      DebugPrint(string.format("Interior '%s' não encontrado no config!", interior), "error")
      return
    end
  else
    if not homeData.interiorCoords then
      DebugPrint("Interior nativo requer o parâmetro 'interiorCoords'!", "error")
      return
    end
    if not homeData.exitCoords or not homeData.chestCoords then
      DebugPrint("Interior nativo requer os parâmetros 'exitCoords' e 'chestCoords' como vector3!", "error")
      return
    end
    interiorConfig = {
      spawnHeading = homeData.spawnHeading or 0.0
    }
  end

  local propertyName = apartmentName or homeData.name

  local isVisitor = ownerId ~= nil and not isResident
  local isResidentUser = isResident == true
  DebugPrint(
    string.format(
      "Entrando na propriedade '%s' %s (Visitante: %s, Morador: %s)",
      propertyName,
      isModInterior and string.format("com interior MOD '%s'", interior) or "com interior nativo do GTA",
      tostring(isVisitor),
      tostring(isResidentUser)
    ),
    "info"
  )

  local ped = PlayerPedId()
  local previousCoords = GetEntityCoords(ped)

  local routingBucket = lib.callback.await('homes:getOrCreateRoutingBucket', false, propertyName, ownerId)

  if not routingBucket then
    DebugPrint("Erro ao obter routing bucket!", "error")
    TriggerEvent("Notify", "negado", _L('error_entering_home'), 5000)
    return
  end

  DebugPrint(string.format("Jogador setado na dimensão %d para propriedade '%s'", routingBucket, propertyName), "info")

  local spawnCoords
  if isModInterior then
    spawnCoords = vector3(propertyCoords.x, propertyCoords.y, 1500.0)
  else
    spawnCoords = homeData.interiorCoords
  end

  if homeData.type == 'apartment' then
    local clonedPed = ClonePed(ped, false, false, true)
    startCutscene(clonedPed)
  else
    DoScreenFadeOut(600)
    Wait(600)
  end


  local spawnHeading = interiorConfig.spawnHeading
  local exitCoords, chestCoords, wardrobeCoords

  if isModInterior then
    local exitOffsets = interiorConfig.exitOffsets
    local chestOffsets = interiorConfig.chestOffsets
    local wardrobeOffsets = interiorConfig.wardrobeOffsets

    exitCoords = vector3(
      spawnCoords.x + exitOffsets[1],
      spawnCoords.y + exitOffsets[2],
      spawnCoords.z + exitOffsets[3]
    )

    chestCoords = vector3(
      spawnCoords.x + chestOffsets[1],
      spawnCoords.y + chestOffsets[2],
      spawnCoords.z + chestOffsets[3]
    )

    if wardrobeOffsets then
      wardrobeCoords = vector3(
        spawnCoords.x + wardrobeOffsets[1],
        spawnCoords.y + wardrobeOffsets[2],
        spawnCoords.z + wardrobeOffsets[3]
      )
    end
  else
    exitCoords = homeData.exitCoords
    chestCoords = homeData.chestCoords
    wardrobeCoords = homeData.wardrobeCoords
  end

  local homeObject = nil

  if isModInterior then
    local existingObjects = GetGamePool('CObject')
    for _, obj in ipairs(existingObjects) do
      local objCoords = GetEntityCoords(obj)
      if #(objCoords - spawnCoords) < 50.0 then
        if DoesEntityExist(obj) then
          DeleteEntity(obj)
        end
      end
    end

    Wait(100)

    DebugPrint("Criando interior MOD...", "info")
    homeObject = CreateObjectNoOffset(GetHashKey(interior), spawnCoords.x, spawnCoords.y, spawnCoords.z, false, false,
      false)

    local loadTimeout = GetGameTimer() + 15000
    local objectLoaded = false
    while GetGameTimer() < loadTimeout do
      if DoesEntityExist(homeObject) then
        objectLoaded = true
        DebugPrint("Interior MOD criado com sucesso!", "success")
        break
      end
      Wait(100)
    end

    if not objectLoaded then
      DebugPrint("Timeout ao carregar interior MOD!", "error")
      if DoesEntityExist(homeObject) then
        DeleteEntity(homeObject)
      end
      SetEntityCoords(ped, previousCoords.x, previousCoords.y, previousCoords.z, 1, 0, 0, 0)
      Wait(500)
      DoScreenFadeIn(600)
      TriggerEvent("Notify", "negado", _L('failed_load_interior'), 5000)
      return
    end

    DebugPrint("Validando carregamento do interior MOD...", "info")
    FreezeEntityPosition(homeObject, true)
    SetEntityHeading(homeObject, spawnHeading)
    SetEntityAsMissionEntity(homeObject, true, true)

    Wait(1000)
  else
    DebugPrint("Usando interior nativo do GTA...", "info")
  end

  DebugPrint("Congelando jogador e requisitando colisão do interior...", "info")
  playerFrozen = true
  enteringHome = true
  FreezeEntityPosition(ped, true)

  if isModInterior then
    local interiorHash = GetHashKey(interior)
    RequestCollisionForModel(interiorHash)
  end
  RequestCollisionAtCoord(spawnCoords.x, spawnCoords.y, spawnCoords.z)
  RequestCollisionAtCoord(exitCoords.x, exitCoords.y, exitCoords.z)
  RequestCollisionAtCoord(chestCoords.x, chestCoords.y, chestCoords.z)

  local collisionTimeout = GetGameTimer() + 20000
  local collisionLoaded = false

  DebugPrint("Aguardando carregamento de colisão antes de teleportar...", "info")

  while GetGameTimer() < collisionTimeout do
    if isModInterior then
      local interiorHash = GetHashKey(interior)
      RequestCollisionForModel(interiorHash)
    end
    RequestCollisionAtCoord(exitCoords.x, exitCoords.y, exitCoords.z)
    RequestCollisionAtCoord(chestCoords.x, chestCoords.y, chestCoords.z)
    RequestCollisionAtCoord(spawnCoords.x, spawnCoords.y, spawnCoords.z)

    if HasCollisionLoadedAroundEntity(ped) then
      Wait(500)
      if HasCollisionLoadedAroundEntity(ped) then
        collisionLoaded = true
        DebugPrint("Colisão carregada e verificada!", "success")
        break
      end
    end

    Wait(100)
  end

  if not collisionLoaded then
    DebugPrint("Timeout ao carregar colisão!", "error")
    if isModInterior and homeObject and DoesEntityExist(homeObject) then
      DeleteEntity(homeObject)
    end
    playerFrozen = false
    enteringHome = false
    FreezeEntityPosition(ped, false)
    SetEntityCoords(ped, previousCoords.x, previousCoords.y, previousCoords.z, 1, 0, 0, 0)
    Wait(500)
    if homeData.type ~= 'apartment' then
      DoScreenFadeIn(600)
    end
    TriggerEvent("Notify", "negado", _L('failed_load_interior'), 5000)
    return
  end

  DebugPrint("Teleportando jogador para o interior...", "info")
  SetEntityCoords(ped, exitCoords.x, exitCoords.y, exitCoords.z + 0.5, 1, 0, 0, 0)

  Wait(200)

  if not HasCollisionLoadedAroundEntity(ped) then
    DebugPrint("Colisão perdida após teleporte, requisitando novamente...", "warning")
    local retryTimeout = GetGameTimer() + 5000
    while GetGameTimer() < retryTimeout do
      RequestCollisionAtCoord(exitCoords.x, exitCoords.y, exitCoords.z)
      if HasCollisionLoadedAroundEntity(ped) then
        break
      end
      Wait(100)
    end
  end

  DebugPrint(isModInterior and "Interior MOD carregado com sucesso!" or "Interior nativo carregado com sucesso!",
    "success")

  insideHome = true
  currentHome = {
    homeObject = homeObject,
    exitCoords = propertyCoords,
    interiorExitCoords = exitCoords,
    chestCoords = chestCoords,
    wardrobeCoords = wardrobeCoords,
    homeData = homeData,
    furnitureObjects = {},
    isVisitor = isVisitor,
    isResident = isResidentUser,
    canFurnish = canFurnish == true,
    ownerId = ownerId,
    spawnCoords = spawnCoords
  }

  TriggerServerEvent('homes:playerEnteredHome', propertyName, ownerId)


  DebugPrint(string.format("Estado inicial: furnitureObjects tem %d objetos", #currentHome.furnitureObjects), "info")
  DebugPrint("Carregando móveis posicionados...", "info")

  local furnitureOk, furnitureErr = pcall(function()
    local placedFurniture = lib.callback.await('homes:getPlacedFurniture', false, ownerId, propertyName)
    DebugPrint(string.format("Servidor retornou %d móveis", placedFurniture and #placedFurniture or 0), "info")

    if placedFurniture and #placedFurniture > 0 then
      for index, furniture in ipairs(placedFurniture) do
        if furniture.offset and furniture.offset.x and furniture.offset.y and furniture.offset.z then
          local furnitureCoords = vector3(
            spawnCoords.x + furniture.offset.x,
            spawnCoords.y + furniture.offset.y,
            spawnCoords.z + furniture.offset.z
          )

          local furnitureHash = GetHashKey(furniture.prop)
          RequestModel(furnitureHash)
          local attempts = 0
          while not HasModelLoaded(furnitureHash) and attempts < 1000 do
            attempts = attempts + 1
            Wait(10)
          end

          if HasModelLoaded(furnitureHash) then
            local furnitureObj = CreateObject(furnitureHash, furnitureCoords.x, furnitureCoords.y, furnitureCoords.z, false,
              false, false)
            if DoesEntityExist(furnitureObj) then
              Wait(50)
              FreezeEntityPosition(furnitureObj, true)
              SetEntityCoordsNoOffset(furnitureObj, furnitureCoords.x, furnitureCoords.y, furnitureCoords.z, true, true,
                true)
              SetEntityHeading(furnitureObj, furniture.offset.h or 0.0)
              SetEntityCollision(furnitureObj, true, true)
              SetEntityAsMissionEntity(furnitureObj, true, true)
              table.insert(currentHome.furnitureObjects, furnitureObj)
            end
            SetModelAsNoLongerNeeded(furnitureHash)
          end
        end
      end
    end
  end)

  if not furnitureOk then
    DebugPrint(string.format("Erro ao carregar móveis: %s", tostring(furnitureErr)), "error")
  end

  DebugPrint(string.format("Carregados %d móveis na casa '%s'", #currentHome.furnitureObjects, homeData.name), "info")

  Wait(1000)
  if homeData.type ~= 'apartment' then
    DoScreenFadeIn(600)
  end

  Wait(2000)

  playerFrozen = false
  enteringHome = false
  playerUnfrozenTime = GetGameTimer()
  FreezeEntityPosition(ped, false)

  DebugPrint("Jogador descongelado, pode se mover livremente!", "success")
end

function exitHome()
  if not currentHome then
    playerFrozen = false
    enteringHome = false
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, false)
    return
  end

  playerUnfrozenTime = 0
  playerFrozen = false
  enteringHome = false

  DebugPrint(string.format("Saindo da casa '%s'", currentHome.homeData.name), "info")

  if isUsingChest then
    isUsingChest = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
  end

  TriggerServerEvent('homes:playerExitedHome')


  DoScreenFadeOut(600)
  Wait(600)

  local ped = PlayerPedId()

  lib.callback.await('homes:resetRoutingBucket', false)
  DebugPrint("Jogador resetado para dimensão 0", "info")

  DebugPrint("Congelando jogador e requisitando colisão da saída...", "info")
  playerFrozen = true
  FreezeEntityPosition(ped, true)

  local exitCoords = currentHome.exitCoords
  RequestCollisionAtCoord(exitCoords.x, exitCoords.y, exitCoords.z)

  local collisionTimeout = GetGameTimer() + 10000
  local collisionLoaded = false

  while GetGameTimer() < collisionTimeout do
    RequestCollisionAtCoord(exitCoords.x, exitCoords.y, exitCoords.z)
    if HasCollisionLoadedAroundEntity(ped) then
      Wait(300)
      if HasCollisionLoadedAroundEntity(ped) then
        collisionLoaded = true
        DebugPrint("Colisão da saída carregada!", "success")
        break
      end
    end
    Wait(100)
  end

  if not collisionLoaded then
    DebugPrint("Aviso: Timeout ao carregar colisão da saída, teleportando mesmo assim...", "warning")
  end

  DebugPrint("Teleportando jogador para fora...", "info")
  SetEntityCoords(ped, exitCoords.x, exitCoords.y, exitCoords.z, 1, 0, 0, 0)

  Wait(200)

  if not HasCollisionLoadedAroundEntity(ped) then
    DebugPrint("Colisão perdida após teleporte, requisitando novamente...", "warning")
    local retryTimeout = GetGameTimer() + 5000
    while GetGameTimer() < retryTimeout do
      RequestCollisionAtCoord(exitCoords.x, exitCoords.y, exitCoords.z)
      if HasCollisionLoadedAroundEntity(ped) then
        break
      end
      Wait(100)
    end
  end

  playerFrozen = false
  FreezeEntityPosition(ped, false)

  if currentHome and currentHome.homeObject and DoesEntityExist(currentHome.homeObject) then
    DeleteObject(currentHome.homeObject)
    DebugPrint("Interior MOD deletado", "info")
  end

  if currentHome.furnitureObjects then
    local furnitureCount = #currentHome.furnitureObjects
    DebugPrint(string.format("Deletando %d móveis...", furnitureCount), "info")

    for i, furnitureObj in ipairs(currentHome.furnitureObjects) do
      if furnitureObj and DoesEntityExist(furnitureObj) then
        DeleteObject(furnitureObj)
        DeleteEntity(furnitureObj)
        DebugPrint(string.format("Móvel %d/%d deletado", i, furnitureCount), "info")
      end
    end
  end

  insideHome = false
  currentHome = nil

  Wait(500)

  playerFrozen = false
  FreezeEntityPosition(ped, false)

  Wait(500)
  DoScreenFadeIn(600)

  DebugPrint("Saída da casa completa", "info")
end

local lastFallingCheck = 0
local fallingStartTime = 0
local wasFalling = false

Citizen.CreateThread(function()
  while true do
    local sleep = 1000

    if insideHome and currentHome then
      sleep = 0
      local ped = PlayerPedId()
      local playerCoords = GetEntityCoords(ped)

      -- SetEntityInvincible(ped, true)
      -- SetPlayerInvincible(PlayerId(), true)

      if IsPedDeadOrDying(ped, true) then
        DebugPrint("Jogador morreu dentro da casa, limpando estado...", "error")

        if isUsingChest then
          isUsingChest = false
          SetNuiFocus(false, false)
          SendNUIMessage({ action = 'close' })
        end

        TriggerServerEvent('homes:playerExitedHome')
        lib.callback.await('homes:resetRoutingBucket', false)

        if currentHome.homeObject and DoesEntityExist(currentHome.homeObject) then
          DeleteObject(currentHome.homeObject)
        end

        if currentHome.furnitureObjects then
          for _, furnitureObj in ipairs(currentHome.furnitureObjects) do
            if furnitureObj and DoesEntityExist(furnitureObj) then
              DeleteObject(furnitureObj)
              DeleteEntity(furnitureObj)
            end
          end
        end

        insideHome = false
        currentHome = nil
        playerFrozen = false
        enteringHome = false
        wasFalling = false
        fallingStartTime = 0
        goto continue
      end

      if playerFrozen or enteringHome then
        wasFalling = false
        fallingStartTime = 0
        goto continue
      end

      if not currentHome or not currentHome.interiorExitCoords then
        goto continue
      end

      local velocity = GetEntityVelocity(ped)
      local isFallingFast = velocity.z < -3.0
      local isFallingCritical = velocity.z < -10.0
      local currentTime = GetGameTimer()

      local chestZ = currentHome.chestCoords and currentHome.chestCoords.z or currentHome.interiorExitCoords.z
      local minZ = math.min(currentHome.interiorExitCoords.z, chestZ) - 10.0
      local isBelowFloor = playerCoords.z < minZ

      local timeSinceUnfrozen = currentTime - playerUnfrozenTime
      local canDetectFall = timeSinceUnfrozen > 1500

      if canDetectFall and (isFallingCritical or isBelowFloor) then
        if not currentHome or not currentHome.exitCoords then
          goto continue
        end
        DebugPrint("Queda crítica detectada! Resgate imediato.", "error")
        TriggerEvent("Notify", "aviso", _L('fall_detected_returning'), 5000)

        DoScreenFadeOut(200)
        Wait(200)

        FreezeEntityPosition(ped, true)
        SetEntityCoords(ped, currentHome.exitCoords.x, currentHome.exitCoords.y, currentHome.exitCoords.z, 1, 0, 0, 0)
        SetEntityVelocity(ped, 0.0, 0.0, 0.0)

        Wait(300)

        RequestCollisionAtCoord(currentHome.exitCoords.x, currentHome.exitCoords.y, currentHome.exitCoords.z)
        local retryTimeout = GetGameTimer() + 2000
        while GetGameTimer() < retryTimeout do
          RequestCollisionAtCoord(currentHome.exitCoords.x, currentHome.exitCoords.y, currentHome.exitCoords.z)
          if HasCollisionLoadedAroundEntity(ped) then
            break
          end
          Wait(50)
        end

        FreezeEntityPosition(ped, false)
        DoScreenFadeIn(200)

        exitHome()
        wasFalling = false
        fallingStartTime = 0
        goto continue
      elseif canDetectFall and isFallingFast then
        if not wasFalling then
          fallingStartTime = currentTime
          wasFalling = true
          DebugPrint("Jogador está caindo dentro da casa!", "warning")
        elseif (currentTime - fallingStartTime) > 800 then
          DebugPrint("Jogador caindo por muito tempo! Forçando retorno à entrada da casa.", "error")
          TriggerEvent("Notify", "aviso", _L('fall_detected_returning'), 5000)

          DoScreenFadeOut(200)
          Wait(200)

          FreezeEntityPosition(ped, true)
          SetEntityCoords(ped, currentHome.exitCoords.x, currentHome.exitCoords.y, currentHome.exitCoords.z, 1, 0, 0, 0)
          SetEntityVelocity(ped, 0.0, 0.0, 0.0)

          Wait(300)

          RequestCollisionAtCoord(currentHome.exitCoords.x, currentHome.exitCoords.y, currentHome.exitCoords.z)
          local retryTimeout = GetGameTimer() + 2000
          while GetGameTimer() < retryTimeout do
            RequestCollisionAtCoord(currentHome.exitCoords.x, currentHome.exitCoords.y, currentHome.exitCoords.z)
            if HasCollisionLoadedAroundEntity(ped) then
              break
            end
            Wait(50)
          end

          FreezeEntityPosition(ped, false)
          DoScreenFadeIn(200)

          exitHome()
          wasFalling = false
          fallingStartTime = 0
          goto continue
        end
      else
        wasFalling = false
        fallingStartTime = 0
      end

      if not currentHome or not currentHome.homeData then
        goto continue
      end

      local isModInterior = currentHome.homeData.isModInterior ~= false
      if isModInterior and currentHome.homeObject and not DoesEntityExist(currentHome.homeObject) then
        DebugPrint("Interior MOD foi deletado, recriando...", "warning")

        local interior = currentHome.homeData.interior
        local interiorConfig = CFG['interiors'][interior]

        local homeObject = CreateObjectNoOffset(GetHashKey(interior), currentHome.spawnCoords, false, false, false)
        local attempts = 0
        while not DoesEntityExist(homeObject) and attempts < 1000 do
          attempts = attempts + 1
          Wait(1)
        end

        if DoesEntityExist(homeObject) then
          FreezeEntityPosition(homeObject, true)
          SetEntityHeading(homeObject, interiorConfig.spawnHeading)
          SetEntityAsMissionEntity(homeObject, true, true)
          SetEntityAsNoLongerNeeded(homeObject)
          currentHome.homeObject = homeObject
          DebugPrint("Interior MOD recriado com sucesso!", "success")
        end
      end

      if currentHome.furnitureObjects then
        local cleanedObjects = {}
        for _, furnitureObj in ipairs(currentHome.furnitureObjects) do
          if furnitureObj and DoesEntityExist(furnitureObj) then
            table.insert(cleanedObjects, furnitureObj)
          end
        end
        currentHome.furnitureObjects = cleanedObjects
      end

      local exitDistance = #(playerCoords - currentHome.interiorExitCoords)

      if exitDistance < 2.0 then
        DrawText3D(
          currentHome.interiorExitCoords.x,
          currentHome.interiorExitCoords.y,
          currentHome.interiorExitCoords.z,
          _L('text3d_exit')
        )
      end

      if currentHome.chestCoords then
        local chestDistance = #(playerCoords - currentHome.chestCoords)
        if chestDistance < 2.0 then
          DrawText3D(
            currentHome.chestCoords.x,
            currentHome.chestCoords.y,
            currentHome.chestCoords.z,
            _L('text3d_chest')
          )

          if IsControlJustPressed(0, 38) then
            local result = lib.callback.await('homes:openChest', false)
            if result and result.success then
              if result.ui == "builtin" then
                isUsingChest = true
                SendNUIMessage({ action = 'open:chest' })
                SetNuiFocus(true, true)
              end
            else
              TriggerEvent("Notify", "negado", result and result.message or _L('cannot_access_chest'), 5000)
            end
          end
        end
      end

      nearWardrobe = false
      if currentHome.wardrobeCoords then
        local wardrobeDistance = #(playerCoords - currentHome.wardrobeCoords)
        if wardrobeDistance < 2.0 then
          nearWardrobe = true
          DrawText3D(
            currentHome.wardrobeCoords.x,
            currentHome.wardrobeCoords.y,
            currentHome.wardrobeCoords.z,
            _L('text3d_wardrobe')
          )

          if IsControlJustPressed(0, 38) then
            SendNUIMessage({ action = 'open:wardrobe' })
            SetNuiFocus(true, true)
          end
        end
      end
    elseif not CFG['preferences'].adminOnly or cachedIsAdmin then
      local ped = PlayerPedId()
      local playerCoords = GetEntityCoords(ped)

      for i, home in ipairs(CFG['homes']) do
        local distance = #(playerCoords - home.coords)
        if distance < 3.0 then
          sleep = 0
          local text = _L('text3d_enter')
          if home.type == 'apartment' then
            text = _L('text3d_intercom')
          end

          local robberyText = ""
          if robberyLocations and #robberyLocations > 0 then
            for _, location in ipairs(robberyLocations) do
              local robberyDistance = #(home.coords - location.coords)
              if robberyDistance < 5.0 then
                if location.isOnCooldown then
                  robberyText = _L('text3d_cooldown', location.remainingTime)
                else
                  robberyText = _L('text3d_rob')
                end
                break
              end
            end
          end

          DrawText3D(home.coords.x, home.coords.y, home.coords.z, "[" .. home.name .. "] " .. text .. robberyText)
          break
        end
      end
    end

    ::continue::
    Citizen.Wait(sleep)
  end
end)

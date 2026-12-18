robberyLocations = robberyLocations or {}
local robberyBlips = {}
local isRobbing = false
local currentRobberyIndex = nil
local policeAlertBlips = {}

CreateThread(function()
  Wait(2000)

  local locations = RPC.await('homes:getRobberyLocations', false)

  if locations and #locations > 0 then
    for i, location in ipairs(locations) do
      local isModInterior = location.isModInterior ~= false
      local spawnCoords = vector3(0.0, 0.0, 1500.0)

      local entry = {
        coords = location.coords,
        spawnCoords = spawnCoords,
        interior = location.interior,
        isOnCooldown = location.isOnCooldown,
        remainingTime = location.remainingTime,
        isModInterior = isModInterior,
        locationIndex = i
      }

      if not isModInterior then
        entry.interiorCoords = location.interiorCoords
        entry.exitCoords = location.exitCoords
        entry.lootSpots = location.lootSpots
      end

      table.insert(robberyLocations, entry)

      -- local blip = AddBlipForCoord(location.coords.x, location.coords.y, location.coords.z)
      -- SetBlipSprite(blip, 40)
      -- SetBlipDisplay(blip, 4)
      -- SetBlipScale(blip, 0.6)
      -- SetBlipColour(blip, 1)
      -- SetBlipAsShortRange(blip, true)
      -- BeginTextCommandSetBlipName("STRING")
      -- AddTextComponentString("Residência Roubável")
      -- EndTextCommandSetBlipName(blip)
      -- table.insert(robberyBlips, blip)
    end
  end
end)

RegisterNetEvent('homes:createPoliceAlert', function(coords, title)
  local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
  SetBlipSprite(blip, CFG['preferences'].robbery.blipConfig.sprite)
  SetBlipDisplay(blip, 4)
  SetBlipScale(blip, CFG['preferences'].robbery.blipConfig.scale)
  SetBlipColour(blip, CFG['preferences'].robbery.blipConfig.color)
  SetBlipAsShortRange(blip, false)
  SetBlipFlashes(blip, true)
  BeginTextCommandSetBlipName("STRING")
  AddTextComponentString(_L('blip_robbery_prefix', title))
  EndTextCommandSetBlipName(blip)

  table.insert(policeAlertBlips, blip)

  TriggerEvent("Notify", "importante", _L('alert_robbery_in_progress', title), 8000)

  CreateThread(function()
    Wait(CFG['preferences'].robbery.blipConfig.duration)
    if DoesBlipExist(blip) then
      RemoveBlip(blip)
    end
  end)
end)

local function cleanupRobberyInterior(robberyObject, previousCoords)
  DoScreenFadeOut(600)
  Wait(600)

  local ped = PlayerPedId()

  lib.callback.await('homes:resetRoutingBucket', false)

  FreezeEntityPosition(ped, true)
  RequestCollisionAtCoord(previousCoords.x, previousCoords.y, previousCoords.z)

  local collisionTimeout = GetGameTimer() + 10000
  while GetGameTimer() < collisionTimeout do
    RequestCollisionAtCoord(previousCoords.x, previousCoords.y, previousCoords.z)
    if HasCollisionLoadedAroundEntity(ped) then
      Wait(300)
      if HasCollisionLoadedAroundEntity(ped) then
        break
      end
    end
    Wait(100)
  end

  SetEntityCoords(ped, previousCoords.x, previousCoords.y, previousCoords.z, 1, 0, 0, 0)

  if robberyObject and DoesEntityExist(robberyObject) then
    DeleteObject(robberyObject)
    DeleteEntity(robberyObject)
  end

  FreezeEntityPosition(ped, false)
  Wait(500)
  DoScreenFadeIn(600)
end

local function enterRobberyInterior(location)
  local isModInterior = location.isModInterior ~= false
  local interiorConfig = nil

  if isModInterior then
    interiorConfig = CFG['interiors'][location.interior]
    if not interiorConfig then
      return false, nil, nil
    end
  end

  local ped = PlayerPedId()
  local previousCoords = GetEntityCoords(ped)

  DoScreenFadeOut(600)
  Wait(600)

  local robberyName = "robbery_" .. location.locationIndex
  local routingBucket = lib.callback.await('homes:getOrCreateRoutingBucket', false, robberyName, nil)
  if not routingBucket then
    DoScreenFadeIn(600)
    return false, nil, nil
  end

  local robberyObject = nil
  local spawnCoords, interiorCoords

  if isModInterior then
    spawnCoords = vector3(location.coords.x, location.coords.y, 1500.0)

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

    robberyObject = CreateObjectNoOffset(GetHashKey(location.interior), spawnCoords.x, spawnCoords.y, spawnCoords.z,
      false, false, false)

    local loadTimeout = GetGameTimer() + 15000
    local objectLoaded = false
    while GetGameTimer() < loadTimeout do
      if DoesEntityExist(robberyObject) then
        objectLoaded = true
        break
      end
      Wait(100)
    end

    if not objectLoaded then
      if DoesEntityExist(robberyObject) then
        DeleteEntity(robberyObject)
      end
      lib.callback.await('homes:resetRoutingBucket', false)
      SetEntityCoords(ped, previousCoords.x, previousCoords.y, previousCoords.z, 1, 0, 0, 0)
      DoScreenFadeIn(600)
      return false, nil, nil
    end

    FreezeEntityPosition(robberyObject, true)
    SetEntityHeading(robberyObject, interiorConfig.spawnHeading or 0.0)
    SetEntityAsMissionEntity(robberyObject, true, true)

    Wait(1000)

    local exitOffsets = interiorConfig.exitOffsets
    interiorCoords = vector3(
      spawnCoords.x + exitOffsets[1],
      spawnCoords.y + exitOffsets[2],
      spawnCoords.z + exitOffsets[3]
    )
  else
    interiorCoords = location.interiorCoords
    spawnCoords = interiorCoords
  end

  FreezeEntityPosition(ped, true)

  if isModInterior then
    local interiorHash = GetHashKey(location.interior)
    RequestCollisionForModel(interiorHash)
  end
  RequestCollisionAtCoord(spawnCoords.x, spawnCoords.y, spawnCoords.z)
  RequestCollisionAtCoord(interiorCoords.x, interiorCoords.y, interiorCoords.z)

  local collisionTimeout2 = GetGameTimer() + 20000
  local collisionLoaded = false
  while GetGameTimer() < collisionTimeout2 do
    if isModInterior then
      RequestCollisionForModel(GetHashKey(location.interior))
    end
    RequestCollisionAtCoord(interiorCoords.x, interiorCoords.y, interiorCoords.z)
    RequestCollisionAtCoord(spawnCoords.x, spawnCoords.y, spawnCoords.z)

    if HasCollisionLoadedAroundEntity(ped) then
      Wait(500)
      if HasCollisionLoadedAroundEntity(ped) then
        collisionLoaded = true
        break
      end
    end
    Wait(100)
  end

  if not collisionLoaded then
    if robberyObject and DoesEntityExist(robberyObject) then
      DeleteObject(robberyObject)
      DeleteEntity(robberyObject)
    end
    lib.callback.await('homes:resetRoutingBucket', false)
    FreezeEntityPosition(ped, false)
    SetEntityCoords(ped, previousCoords.x, previousCoords.y, previousCoords.z, 1, 0, 0, 0)
    DoScreenFadeIn(600)
    return false, nil, nil
  end

  SetEntityCoords(ped, interiorCoords.x, interiorCoords.y, interiorCoords.z + 0.5, 1, 0, 0, 0)

  Wait(200)

  if not HasCollisionLoadedAroundEntity(ped) then
    local retryTimeout = GetGameTimer() + 5000
    while GetGameTimer() < retryTimeout do
      RequestCollisionAtCoord(interiorCoords.x, interiorCoords.y, interiorCoords.z)
      if HasCollisionLoadedAroundEntity(ped) then
        break
      end
      Wait(100)
    end
  end

  Wait(1000)
  DoScreenFadeIn(600)
  Wait(2000)
  FreezeEntityPosition(ped, false)

  return true, robberyObject, previousCoords
end

local function robberyLootLoop(spawnCoords, interiorConfig, location, robberyObject, previousCoords)
  local isModInterior = location.isModInterior ~= false
  local lootSpots = location.lootSpots or (interiorConfig and interiorConfig.lootSpots)
  if not lootSpots or #lootSpots == 0 then
    local progressSuccess = lib.progressCircle({
      duration = CFG['preferences'].robbery.robberyTime,
      position = 'bottom',
      label = _L('progress_robbing'),
      useWhileDead = false,
      canCancel = true,
      disable = { car = true, combat = true },
      anim = {
        dict = "anim@amb@clubhouse@tutorial@bkr_tut_ig3@",
        clip = "machinic_loop_mechandplayer"
      }
    })
    ClearPedTasks(PlayerPedId())
    return progressSuccess
  end

  local searchedSpots = {}
  for i = 1, #lootSpots do
    searchedSpots[i] = false
  end

  local exitCoords
  if isModInterior and interiorConfig then
    exitCoords = vector3(
      spawnCoords.x + interiorConfig.exitOffsets[1],
      spawnCoords.y + interiorConfig.exitOffsets[2],
      spawnCoords.z + interiorConfig.exitOffsets[3]
    )
  else
    exitCoords = location.exitCoords or spawnCoords
  end

  local spotsWorldCoords = {}
  for i, spot in ipairs(lootSpots) do
    if spot.coords then
      spotsWorldCoords[i] = spot.coords
    else
      spotsWorldCoords[i] = vector3(
        spawnCoords.x + spot.offset[1],
        spawnCoords.y + spot.offset[2],
        spawnCoords.z + spot.offset[3]
      )
    end
  end

  local allSearched = false
  local searchingSpot = false
  local cancelled = false

  while not allSearched and not cancelled do
    Wait(0)
    local ped = PlayerPedId()
    local playerCoords = GetEntityCoords(ped)

    local exitDistance = #(playerCoords - exitCoords)
    if exitDistance < 2.0 then
      DrawText3D(exitCoords.x, exitCoords.y, exitCoords.z, "~r~[E]~w~ Sair")
      if IsControlJustPressed(0, 38) then
        cancelled = true
        break
      end
    end

    for i, spotCoords in ipairs(spotsWorldCoords) do
      if not searchedSpots[i] then
        local distance = #(playerCoords - spotCoords)
        if distance < 5.0 then
          local label = lootSpots[i].label or ("Local " .. i)
          if distance < 1.5 then
            DrawText3D(spotCoords.x, spotCoords.y, spotCoords.z, "[~g~E~w~] ~w~Revistar " .. label)

            if IsControlJustPressed(0, 38) and not searchingSpot then
              searchingSpot = true

              local durationPerSpot = math.floor(CFG['preferences'].robbery.robberyTime / #lootSpots)
              if durationPerSpot < 5000 then durationPerSpot = 5000 end

              local progressSuccess = lib.progressCircle({
                duration = durationPerSpot,
                position = 'bottom',
                label = "Revistando " .. label .. "...",
                useWhileDead = false,
                canCancel = true,
                disable = { car = true, combat = true, move = true },
                anim = {
                  dict = "anim@amb@clubhouse@tutorial@bkr_tut_ig3@",
                  clip = "machinic_loop_mechandplayer"
                }
              })
              ClearPedTasks(PlayerPedId())

              if progressSuccess then
                searchedSpots[i] = true
                TriggerEvent("Notify", "sucesso", label .. " revistado!", 3000)
              end

              searchingSpot = false
            end
          else
            DrawText3D(spotCoords.x, spotCoords.y, spotCoords.z, "~y~" .. (lootSpots[i].label or ("Local " .. i)))
          end
        end
      end
    end

    allSearched = true
    for i = 1, #lootSpots do
      if not searchedSpots[i] then
        allSearched = false
        break
      end
    end
  end

  local searchedCount = 0
  for i = 1, #lootSpots do
    if searchedSpots[i] then
      searchedCount = searchedCount + 1
    end
  end

  return searchedCount > 0, searchedCount, #lootSpots
end

local function startRobberyMinigame(location)
  local ped = PlayerPedId()

  TriggerEvent("Notify", "aviso", _L('starting_break_in'), 2000)

  local skillCheckSuccess = lib.skillCheck({ 'easy', 'easy', { areaSize = 60, speedMultiplier = 1 }, 'medium' },
    { 'w', 'a', 's', 'd' })

  if not skillCheckSuccess then
    TriggerEvent("Notify", "negado", _L('failed_break_in_door'), 5000)
    return false
  end

  TriggerEvent("Notify", "sucesso", _L('door_broken_searching'), 3000)

  RequestAnimDict("anim@amb@clubhouse@tutorial@bkr_tut_ig3@")
  while not HasAnimDictLoaded("anim@amb@clubhouse@tutorial@bkr_tut_ig3@") do
    Wait(0)
  end

  TaskPlayAnim(ped, "anim@amb@clubhouse@tutorial@bkr_tut_ig3@", "machinic_loop_mechandplayer", 8.0, -8.0, -1, 1, 0, false,
    false, false)

  local success = RPC.await('homes:startRobbery', false, location.coords, location.locationIndex)

  if not success or not success.success then
    ClearPedTasks(ped)
    TriggerEvent("Notify", "negado", success and success.message or _L('failed_start_robbery'), 5000)
    return false
  end

  ClearPedTasks(ped)

  local entered, robberyObject, previousCoords = enterRobberyInterior(location)
  if not entered then
    RPC.await('homes:cancelRobbery', false)
    TriggerEvent("Notify", "negado", _L('failed_load_interior'), 5000)
    return false
  end

  local isModInterior = location.isModInterior ~= false
  local interiorConfig = isModInterior and CFG['interiors'][location.interior] or nil
  local spawnCoords = isModInterior and vector3(location.coords.x, location.coords.y, 1500.0) or location.interiorCoords

  local lootSuccess, searchedCount, totalSpots = robberyLootLoop(spawnCoords, interiorConfig, location, robberyObject, previousCoords)

  if not lootSuccess then
    RPC.await('homes:cancelRobbery', false)
    cleanupRobberyInterior(robberyObject, previousCoords)
    TriggerEvent("Notify", "negado", _L('robbery_cancelled'), 3000)
    return false
  end

  local result = RPC.await('homes:completeRobbery', false, location.coords, location.locationIndex)

  cleanupRobberyInterior(robberyObject, previousCoords)

  if result and result.success then
    if result.rewards and #result.rewards > 0 then
      local rewardText = _L('robbery_reward_header')
      for _, reward in ipairs(result.rewards) do
        rewardText = rewardText .. string.format("• %dx %s\n", reward.quantity, reward.name)
      end
      TriggerEvent("Notify", "sucesso", rewardText, 8000)
    else
      TriggerEvent("Notify", "aviso", _L('nothing_of_value'), 5000)
    end
    return true
  else
    TriggerEvent("Notify", "negado", result and result.message or _L('failed_complete_robbery'), 5000)
    return false
  end
end

CreateThread(function()
  while true do
    local sleep = 1000

    if not isRobbing and not insideHome then
      local ped = PlayerPedId()
      local playerCoords = GetEntityCoords(ped)

      for i, location in ipairs(robberyLocations) do
        local distance = #(playerCoords - location.coords)

        if distance < 3.0 then
          sleep = 0

          if distance < 2.0 and not location.isOnCooldown then
            if IsControlJustPressed(0, 73) then
              isRobbing = true
              currentRobberyIndex = i

              local success = startRobberyMinigame(location)

              if success then
                local updatedLocations = RPC.await('homes:getRobberyLocations', false)
                if updatedLocations then
                  robberyLocations = {}
                  for idx, loc in ipairs(updatedLocations) do
                    local isModInterior = loc.isModInterior ~= false
                    local spawnCoords = vector3(0.0, 0.0, 1500.0)

                    local updEntry = {
                      coords = loc.coords,
                      spawnCoords = spawnCoords,
                      interior = loc.interior,
                      isOnCooldown = loc.isOnCooldown,
                      remainingTime = loc.remainingTime,
                      isModInterior = isModInterior,
                      locationIndex = idx
                    }

                    if not isModInterior then
                      updEntry.interiorCoords = loc.interiorCoords
                      updEntry.exitCoords = loc.exitCoords
                      updEntry.lootSpots = loc.lootSpots
                    end

                    table.insert(robberyLocations, updEntry)
                  end
                end
              end

              isRobbing = false
              currentRobberyIndex = nil
            end
            break
          end
        end
      end
    end

    Wait(sleep)
  end
end)

AddEventHandler('onResourceStop', function(resourceName)
  if GetCurrentResourceName() ~= resourceName then return end

  for _, blip in ipairs(robberyBlips) do
    if DoesBlipExist(blip) then
      RemoveBlip(blip)
    end
  end

  for _, blip in ipairs(policeAlertBlips) do
    if DoesBlipExist(blip) then
      RemoveBlip(blip)
    end
  end
end)

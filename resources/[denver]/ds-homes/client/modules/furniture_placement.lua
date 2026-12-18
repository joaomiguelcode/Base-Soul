local function RotationToDirection(rotation)
  local adjustedRotation = vector3(
    (math.pi / 180) * rotation.x,
    (math.pi / 180) * rotation.y,
    (math.pi / 180) * rotation.z
  )
  local direction = vector3(
    -math.sin(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
    math.cos(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
    math.sin(adjustedRotation.x)
  )
  return direction
end

local function PerformRaycast()
  local playerPed = PlayerPedId()
  local camCoords = GetGameplayCamCoord()
  local camRot = GetGameplayCamRot(2)

  local distance = 10.0
  local direction = RotationToDirection(camRot)
  local destination = vector3(
    camCoords.x + direction.x * distance,
    camCoords.y + direction.y * distance,
    camCoords.z + direction.z * distance
  )

  local rayHandle = StartShapeTestRay(camCoords.x, camCoords.y, camCoords.z, destination.x, destination.y, destination.z, -1, playerPed, 0)
  local _, hit, endCoords, _, _ = GetShapeTestResult(rayHandle)

  if hit == 1 then
    return endCoords
  else
    local defaultDistance = 3.0
    return vector3(
      camCoords.x + direction.x * defaultDistance,
      camCoords.y + direction.y * defaultDistance,
      camCoords.z + direction.z * defaultDistance
    )
  end
end

function SelectSpawnPosition(propModel)
  local ped = PlayerPedId()

  ClearPedTasks(ped)

  local props = {
    GetHashKey("prop_npc_phone_02"),
    GetHashKey("prop_amb_phone"),
    GetHashKey("prop_phone_ing"),
    GetHashKey("p_amb_phone_01")
  }

  for _, propHash in ipairs(props) do
    local prop = GetClosestObjectOfType(GetEntityCoords(ped), 2.0, propHash, false, false, false)
    if DoesEntityExist(prop) then
      DeleteEntity(prop)
    end
  end

  local propHash = GetHashKey(propModel)
  RequestModel(propHash)
  local attempts = 0
  while not HasModelLoaded(propHash) and attempts < 1000 do
    attempts = attempts + 1
    Wait(10)
  end

  if not HasModelLoaded(propHash) then
    return false, nil
  end

  local obj = CreateObject(propHash, 0, 0, 0, false, false, false)

  if not DoesEntityExist(obj) then
    SetModelAsNoLongerNeeded(propHash)
    return false, nil
  end

  SetEntityCollision(obj, false, false)
  SetEntityAlpha(obj, 200, false)
  SetEntityCompletelyDisableCollision(obj, false, true)
  SetNuiFocus(false, false)

  local currentHeading = 0.0
  local placing = true
  local confirmed = false

  lib.showTextUI(_L('textui_placement_controls'), {
    position = "left-center",
    icon = 'fa-solid fa-couch'
  })

  CreateThread(function()
    while placing do
      Wait(0)

      DisableControlAction(0, 14, true)
      DisableControlAction(0, 15, true)
      DisableControlAction(0, 191, true)
      DisableControlAction(0, 194, true)
      DisableControlAction(0, 37, true)

      local hitCoords = PerformRaycast()

      SetEntityCoords(obj, hitCoords.x, hitCoords.y, hitCoords.z, false, false, false, false)
      SetEntityHeading(obj, currentHeading)

      DrawMarker(28, hitCoords.x, hitCoords.y, hitCoords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.1, 0.1, 0.1, 0, 255, 0, 100, false, false, 2, false, nil, nil, false)

      if IsDisabledControlJustPressed(0, 14) then
        currentHeading = currentHeading - 5.0
        if currentHeading < 0 then currentHeading = 360.0 end
      end

      if IsDisabledControlJustPressed(0, 15) then
        currentHeading = currentHeading + 5.0
        if currentHeading > 360 then currentHeading = 0.0 end
      end

      if IsDisabledControlJustPressed(0, 191) then
        confirmed = true
        placing = false
      end

      if IsDisabledControlJustPressed(0, 194) then
        confirmed = false
        placing = false
      end
    end
  end)

  while placing do
    Wait(100)
  end

  lib.hideTextUI()

  if confirmed and DoesEntityExist(obj) then
    local objCoords = GetEntityCoords(obj)
    local objHeading = GetEntityHeading(obj)

    DeleteEntity(obj)
    SetModelAsNoLongerNeeded(propHash)

    return true, json.encode({
      x = objCoords.x,
      y = objCoords.y,
      z = objCoords.z,
      h = objHeading
    })
  else
    if DoesEntityExist(obj) then
      DeleteEntity(obj)
    end
    SetModelAsNoLongerNeeded(propHash)
    return false, nil
  end
end

RegisterNUICallback('homes:placeFurniture', function(data, cb)
  local prop = data.prop

  if not prop then
    cb({ success = false, message = _L('invalid_furniture_placement') })
    return
  end

  if not currentHome or not currentHome.homeData then
    TriggerEvent("Notify", "negado", _L('must_be_inside_home_place'), 5000)
    cb({ success = false, message = _L('must_be_inside_home') })
    return
  end

  if currentHome.isVisitor then
    TriggerEvent("Notify", "negado", _L('cannot_place_other_home'), 5000)
    cb({ success = false, message = _L('you_are_visitor') })
    return
  end

  if currentHome.isResident and not currentHome.canFurnish then
    TriggerEvent("Notify", "negado", _L('no_permission_place'), 5000)
    cb({ success = false, message = _L('no_permission_furnish') })
    return
  end


  SetNuiFocus(false, false)
  SendNUIMessage({ action = 'close' })

  local success, coords = SelectSpawnPosition(prop)


  if success and coords then
    local coordsData = json.decode(coords)
    local spawnCoords = currentHome.spawnCoords or vector3(currentHome.homeData.coords.x, currentHome.homeData.coords.y, 1500.0)

    local offset = {
      x = coordsData.x - spawnCoords.x,
      y = coordsData.y - spawnCoords.y,
      z = coordsData.z - spawnCoords.z,
      h = coordsData.h
    }

    local result = lib.callback.await('homes:saveFurniturePlacement', false, {
      prop = prop,
      offset = json.encode(offset)
    })

    if result and result.success then
      TriggerEvent("Notify", "sucesso", result.message or _L('furniture_placed'), 5000)

      local furnitureHash = GetHashKey(prop)
      RequestModel(furnitureHash)
      local attempts = 0
      while not HasModelLoaded(furnitureHash) and attempts < 1000 do
        attempts = attempts + 1
        Citizen.Wait(10)
      end

      if HasModelLoaded(furnitureHash) and currentHome and currentHome.furnitureObjects then
        Wait(100)

        local furnitureObj = CreateObject(furnitureHash, coordsData.x, coordsData.y, coordsData.z, false, false, false)

        if DoesEntityExist(furnitureObj) then
          Wait(50)
          SetEntityCoordsNoOffset(furnitureObj, coordsData.x, coordsData.y, coordsData.z, true, true, true)
          SetEntityHeading(furnitureObj, coordsData.h or 0.0)
          SetEntityAlpha(furnitureObj, 255, false)
          SetEntityAsMissionEntity(furnitureObj, true, true)
          SetEntityVisible(furnitureObj, true, false)
          SetEntityCollision(furnitureObj, true, true)
          FreezeEntityPosition(furnitureObj, true)

          table.insert(currentHome.furnitureObjects, furnitureObj)
        end
        SetModelAsNoLongerNeeded(furnitureHash)
      end

      cb({ success = true, message = result.message })
    else
      TriggerEvent("Notify", "negado", result and result.message or _L('error_saving_position'), 5000)
      cb({ success = false, message = result and result.message or _L('error_saving_position_short') })
    end
  else
    TriggerEvent("Notify", "negado", _L('placement_cancelled'), 5000)
    cb({ success = false, message = _L('placement_cancelled') })
  end

  SetNuiFocus(true, true)
  SendNUIMessage({ action = 'open' })
end)

local selectedFurniture = nil
local isRemovalMode = false

function DrawCrosshair()
  local centerX = 0.5
  local centerY = 0.5
  local size = 0.015
  local thickness = 0.002

  DrawRect(centerX, centerY, thickness, size, 255, 255, 255, 200)
  DrawRect(centerX, centerY, size, thickness, 255, 255, 255, 200)

  DrawRect(centerX, centerY, size * 1.5, thickness * 0.5, 255, 255, 255, 100)
  DrawRect(centerX, centerY, thickness * 0.5, size * 1.5, 255, 255, 255, 100)

  local circleSegments = 20
  local radius = 0.008
  for i = 0, circleSegments do
    local angle1 = (i / circleSegments) * 2 * math.pi
    local angle2 = ((i + 1) / circleSegments) * 2 * math.pi

    local x1 = centerX + math.cos(angle1) * radius
    local y1 = centerY + math.sin(angle1) * radius
    local x2 = centerX + math.cos(angle2) * radius
    local y2 = centerY + math.sin(angle2) * radius

    DrawLine(x1, y1, 0.5, x2, y2, 0.5, 255, 0, 0, 200)
  end
end

function SelectFurnitureToRemove()
  if not currentHome or not currentHome.furnitureObjects then
    return nil
  end

  isRemovalMode = true
  selectedFurniture = nil
  local confirmed = false
  local cancelled = false

  for _, furnitureObj in ipairs(currentHome.furnitureObjects) do
    if furnitureObj and DoesEntityExist(furnitureObj) then
      SetEntityAlpha(furnitureObj, 100, false)
    end
  end

  lib.showTextUI(_L('textui_removal_controls'))

  while isRemovalMode and not confirmed and not cancelled do
    local ped = PlayerPedId()

    DrawCrosshair()

    local camCoords = GetGameplayCamCoord()
    local camRot = GetGameplayCamRot(0)

    local rotX = math.rad(camRot.x)
    local rotZ = math.rad(camRot.z)

    local dirX = -math.sin(rotZ) * math.cos(rotX)
    local dirY = math.cos(rotZ) * math.cos(rotX)
    local dirZ = math.sin(rotX)

    local distance = 10.0
    local targetPos = vector3(
      camCoords.x + dirX * distance,
      camCoords.y + dirY * distance,
      camCoords.z + dirZ * distance
    )

    local rayHandle = StartExpensiveSynchronousShapeTestLosProbe(
      camCoords.x, camCoords.y, camCoords.z,
      targetPos.x, targetPos.y, targetPos.z,
      -1, ped, 4
    )

    local _, hit, _, _, entityHit = GetShapeTestResult(rayHandle)

    if hit == 1 and entityHit and entityHit ~= 0 then
      local isValidFurniture = false
      local furnitureIndex = nil

      for i, furnitureObj in ipairs(currentHome.furnitureObjects) do
        if furnitureObj and DoesEntityExist(furnitureObj) and furnitureObj == entityHit then
          isValidFurniture = true
          furnitureIndex = i

          if selectedFurniture ~= furnitureObj then
            if selectedFurniture and DoesEntityExist(selectedFurniture) then
              SetEntityAlpha(selectedFurniture, 100, false)
              SetEntityDrawOutline(selectedFurniture, false)
            end

            selectedFurniture = furnitureObj
            SetEntityAlpha(selectedFurniture, 255, false)
            SetEntityDrawOutline(selectedFurniture, true)
            SetEntityDrawOutlineColor(255, 0, 0, 255)
            SetEntityDrawOutlineShader(1)
          end
          break
        end
      end

      if not isValidFurniture then
        if selectedFurniture and DoesEntityExist(selectedFurniture) then
          SetEntityAlpha(selectedFurniture, 100, false)
          SetEntityDrawOutline(selectedFurniture, false)
        end
        selectedFurniture = nil
      end
    else
      if selectedFurniture and DoesEntityExist(selectedFurniture) then
        SetEntityAlpha(selectedFurniture, 100, false)
        SetEntityDrawOutline(selectedFurniture, false)
      end
      selectedFurniture = nil
    end

    if selectedFurniture and IsControlJustPressed(1, 38) then
      confirmed = true
    end

    if IsControlJustPressed(1, 49) then
      cancelled = true
    end

    DisableControlAction(0, 24, true)
    DisableControlAction(0, 25, true)
    DisableControlAction(0, 140, true)
    DisableControlAction(0, 141, true)
    DisableControlAction(0, 142, true)
    DisableControlAction(0, 257, true)
    DisableControlAction(0, 263, true)

    Citizen.Wait(0)
  end

  for _, furnitureObj in ipairs(currentHome.furnitureObjects) do
    if furnitureObj and DoesEntityExist(furnitureObj) then
      SetEntityAlpha(furnitureObj, 255, false)
      SetEntityDrawOutline(furnitureObj, false)
    end
  end

  isRemovalMode = false

  if confirmed and selectedFurniture then
    lib.hideTextUI()
    return selectedFurniture
  else
    return nil
  end
end

RegisterNUICallback('homes:removeFurniture', function(data, cb)
  if not currentHome or not currentHome.homeData then
    TriggerEvent("Notify", "negado", _L('must_be_inside_home_remove'), 5000)
    cb({ success = false, message = _L('must_be_inside_home') })
    return
  end

  if currentHome.isVisitor then
    TriggerEvent("Notify", "negado", _L('cannot_remove_other_home'), 5000)
    cb({ success = false, message = _L('you_are_visitor') })
    return
  end

  if currentHome.isResident and not currentHome.canFurnish then
    TriggerEvent("Notify", "negado", _L('no_permission_remove'), 5000)
    cb({ success = false, message = _L('no_permission_furnish') })
    return
  end

  SetNuiFocus(false, false)
  SendNUIMessage({ action = 'close' })

  local furnitureToRemove = SelectFurnitureToRemove()

  if furnitureToRemove and DoesEntityExist(furnitureToRemove) then
    local furnitureIndex = nil
    local furnitureProp = nil

    for i, furnitureObj in ipairs(currentHome.furnitureObjects) do
      if furnitureObj == furnitureToRemove then
        furnitureIndex = i
        furnitureProp = GetEntityModel(furnitureObj)
        break
      end
    end

    if furnitureIndex then
      local result = lib.callback.await('homes:removeFurniturePlacement', false, {
        furnitureIndex = furnitureIndex
      })

      if result and result.success then
        DeleteEntity(furnitureToRemove)
        table.remove(currentHome.furnitureObjects, furnitureIndex)

        TriggerEvent("Notify", "sucesso", result.message or _L('furniture_removed_success'), 5000)
        SendNUIMessage({ action = 'update', data = 'homes:getPlacedFurniture' })
        cb({ success = true, message = result.message })
      else
        TriggerEvent("Notify", "negado", result and result.message or _L('error_removing_furniture'), 5000)
        cb({ success = false, message = result and result.message or _L('error_removing_furniture') })
      end
    else
      TriggerEvent("Notify", "negado", _L('furniture_not_found'), 5000)
      cb({ success = false, message = _L('furniture_not_found') })
    end
  else
    TriggerEvent("Notify", "negado", _L('removal_cancelled'), 5000)
    lib.hideTextUI()
    cb({ success = false, message = _L('removal_cancelled') })
  end

  SetNuiFocus(true, true)
  SendNUIMessage({ action = 'open' })
end)

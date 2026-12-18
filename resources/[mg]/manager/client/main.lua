local nuiOpen = false

local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
local vRP = Proxy.getInterface("vRP")
local managerAPI = Tunnel.getInterface("manager")

-----------------------------------------------------------------------------------------------------------------------------------------
-- ATM
-----------------------------------------------------------------------------------------------------------------------------------------
local Atm = {}
local atmReady = false
local atmHoverfyRegistered = {}

local function RegisterAtmHoverfy(id, x, y, z)
  if not atmHoverfyRegistered[id] then
    TriggerEvent("hoverfy:Insert", {{ x, y, z, 2.5, "E", "Banco", "Pressione para abrir" }})
    atmHoverfyRegistered[id] = true
  end
end

RegisterNetEvent("manager:clearAtms")
AddEventHandler("manager:clearAtms", function()
  Atm = {}
  atmReady = false
end)

RegisterNetEvent("manager:loadAtmChunk")
AddEventHandler("manager:loadAtmChunk", function(chunk, isLast)
  for _, v in ipairs(chunk or {}) do
    if v.id then
      local key = tostring(v.id)
      Atm[key] = vec3(v.x, v.y, v.z)
      RegisterAtmHoverfy(key, v.x, v.y, v.z)
    end
  end
  if isLast then atmReady = true end
end)

AddEventHandler("onClientResourceStart", function(resourceName)
  if resourceName == GetCurrentResourceName() then
    atmReady = false
    Atm = {}
    TriggerServerEvent("manager:requestAtmList")
  end
end)

CreateThread(function()
  local timeout = 0
  while not atmReady and timeout < 100 do
    Wait(200)
    timeout = timeout + 1
  end
  while true do
    local wait = 999
    local Coords = GetEntityCoords(PlayerPedId())
    for _, v in pairs(Atm) do
      if #(Coords - v) <= 1.0 then
        wait = 10
        if IsControlJustPressed(0, 38) then
          exports["bank"]:open()
        end
      end
    end
    Wait(wait)
  end
end)

local function OpenManager()
  nuiOpen = true
  SetNuiFocus(true, true)
  SendNUIMessage({ action = 'setVisible', payload = true })
  vRP.CreateObjects("amb@code_human_in_bus_passenger_idles@female@tablet@base", "base", "prop_cs_tablet", 49, 28422)
end

local function CloseManager()
  nuiOpen = false
  SetNuiFocus(false, false)
  SendNUIMessage({ action = 'setVisible', payload = false })
  vRP.Destroy()
end

local barbershopPoints = {}
local skinshopPoints = {}
local tattooPoints = {}
local barbershopBlips = {}
local skinshopBlips = {}
local tattooBlips = {}

local function removeBlipById(blipCache, id)
  local b = blipCache[id]
  if b and DoesBlipExist(b) then
    RemoveBlip(b)
  end
  blipCache[id] = nil
end

local function upsertPoint(pointType, point)
  local id = point and point.id and tonumber(point.id)
  if not id then return end
  local cache = pointType == "barbershop" and barbershopPoints or (pointType == "skinshop" and skinshopPoints or tattooPoints)
  local blipCache = pointType == "barbershop" and barbershopBlips or (pointType == "skinshop" and skinshopBlips or tattooBlips)
  cache[id] = point

  removeBlipById(blipCache, id)
end

local function deletePoint(pointType, id)
  id = tonumber(id)
  if not id then return end
  if pointType == "barbershop" then
    barbershopPoints[id] = nil
    removeBlipById(barbershopBlips, id)
  elseif pointType == "skinshop" then
    skinshopPoints[id] = nil
    removeBlipById(skinshopBlips, id)
  else
    tattooPoints[id] = nil
    removeBlipById(tattooBlips, id)
  end
end

local function clearPoints(pointType)
  if pointType == "barbershop" then
    for id, _ in pairs(barbershopBlips) do
      removeBlipById(barbershopBlips, id)
    end
    barbershopPoints = {}
  elseif pointType == "skinshop" then
    for id, _ in pairs(skinshopBlips) do
      removeBlipById(skinshopBlips, id)
    end
    skinshopPoints = {}
  else
    for id, _ in pairs(tattooBlips) do
      removeBlipById(tattooBlips, id)
    end
    tattooPoints = {}
  end
end

RegisterNetEvent("manager:clearBarbershopPoints", function()
  clearPoints("barbershop")
end)

RegisterNetEvent("manager:loadBarbershopChunk", function(chunk)
  for _, point in ipairs(chunk or {}) do
    upsertPoint("barbershop", point)
  end
end)

RegisterNetEvent("manager:upsertBarbershopPoint", function(point)
  upsertPoint("barbershop", point)
end)

RegisterNetEvent("manager:deleteBarbershopPoint", function(id)
  deletePoint("barbershop", id)
end)

RegisterNetEvent("manager:clearSkinshopPoints", function()
  clearPoints("skinshop")
end)

RegisterNetEvent("manager:loadSkinshopChunk", function(chunk)
  for _, point in ipairs(chunk or {}) do
    upsertPoint("skinshop", point)
  end
end)

RegisterNetEvent("manager:upsertSkinshopPoint", function(point)
  upsertPoint("skinshop", point)
end)

RegisterNetEvent("manager:deleteSkinshopPoint", function(id)
  deletePoint("skinshop", id)
end)

RegisterNetEvent("manager:clearTattooPoints", function()
  clearPoints("tattooshop")
end)

RegisterNetEvent("manager:loadTattooChunk", function(chunk)
  for _, point in ipairs(chunk or {}) do
    upsertPoint("tattooshop", point)
  end
end)

RegisterNetEvent("manager:upsertTattooPoint", function(point)
  upsertPoint("tattooshop", point)
end)

RegisterNetEvent("manager:deleteTattooPoint", function(id)
  deletePoint("tattooshop", id)
end)

CreateThread(function()
  Wait(2500)
  TriggerServerEvent("manager:requestShopPoints")
end)

AddEventHandler("playerSpawned", function()
  Wait(3000)
  TriggerServerEvent("manager:requestShopPoints")
end)

CreateThread(function()
  while true do
    local sleep = 900
    if not nuiOpen then
      local ped = PlayerPedId()
      local coords = GetEntityCoords(ped)

      for _, point in pairs(barbershopPoints) do
        local dist = #(coords - vector3(point.x + 0.0, point.y + 0.0, point.z + 0.0))
        if dist <= 25.0 then
          sleep = 0
          DrawMarker(0,point.x,point.y,point.z +0.5,0,0,0,0,0,0,0.25,0.25,0.25,86,196,242,100,1,1,1,1)
          if dist <= 1.6 then
            if IsControlJustPressed(0, 38) then
              TriggerEvent("nation_barbershop:openById", point.id)
            end
          end
        end
      end

      for _, point in pairs(skinshopPoints) do
        local dist = #(coords - vector3(point.x + 0.0, point.y + 0.0, point.z + 0.0))
        if dist <= 25.0 then
          sleep = 0
          DrawMarker(23, point.x, point.y, point.z - 0.95, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.9, 0.9, 0.6, 86, 196, 242, 100, false, false, 2, false, nil, nil, false)
          if dist <= 1.6 then
            if IsControlJustPressed(0, 38) then
              TriggerEvent("skinshop:openShop")
            end
          end
        end
      end

      for _, point in pairs(tattooPoints) do
        local dist = #(coords - vector3(point.x + 0.0, point.y + 0.0, point.z + 0.0))
        if dist <= 25.0 then
          sleep = 0
          DrawMarker(23, point.x, point.y, point.z - 0.95, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.9, 0.9, 0.6, 86, 196, 242, 100, false, false, 2, false, nil, nil, false)
          if dist <= 1.6 then
            if IsControlJustPressed(0, 38) then
              TriggerEvent("nation_tattoos:openAdmin")
            end
          end
        end
      end
    end
    Wait(sleep)
  end
end)

CreateThread(function()
  while true do
    if nuiOpen then
      if IsDisabledControlJustReleased(0, 322) then
        CloseManager()
      end
      Wait(0)
    else
      Wait(500)
    end
  end
end)

RegisterNUICallback('closeNUI', function(_, cb)
  CloseManager()
  cb('ok')
end)

RegisterNetEvent('manager:close', function()
  CloseManager()
end)

RegisterNetEvent('manager:open', function()
  OpenManager()
end)

RegisterNUICallback('manager:createChest', function(data, cb)
  TriggerServerEvent('manager:createChest', data)
  cb('ok')
end)

RegisterNUICallback('manager:createCrafting', function(data, cb)
  TriggerServerEvent('manager:createCrafting', data)
  cb('ok')
end)

RegisterNUICallback('manager:getCraftings', function(_, cb)
  TriggerServerEvent('manager:getCraftings')
  cb('ok')
end)

RegisterNUICallback('manager:deleteCrafting', function(name, cb)
  TriggerServerEvent('manager:deleteCrafting', name)
  cb('ok')
end)

RegisterNUICallback('manager:updateCrafting', function(data, cb)
  TriggerServerEvent('manager:updateCrafting', data)
  cb('ok')
end)

RegisterNetEvent('manager:receiveCraftings', function(list)
  SendNUIMessage({ action = 'receiveCraftings', payload = list })
end)

RegisterNetEvent('manager:craftingDeleted', function(name)
  SendNUIMessage({ action = 'craftingDeleted', payload = name })
end)

RegisterNetEvent('manager:craftingUpdated', function(data)
  SendNUIMessage({ action = 'craftingUpdated', payload = data })
end)

RegisterNUICallback('manager:getAvailableStations', function(_, cb)
  TriggerServerEvent('manager:getAvailableStations')
  cb('ok')
end)

RegisterNetEvent('manager:receiveAvailableStations', function(list)
  SendNUIMessage({ action = 'receiveAvailableStations', payload = list })
end)

RegisterNUICallback('manager:createRoute', function(data, cb)
  TriggerServerEvent('manager:createRoute', data)
  cb('ok')
end)

RegisterNUICallback('manager:createGarage', function(data, cb)
  TriggerServerEvent('manager:createGarage', data)
  cb('ok')
end)

RegisterNUICallback('manager:getGarages', function(_, cb)
  TriggerServerEvent('manager:getGarages')
  cb('ok')
end)

RegisterNUICallback('manager:deleteGarage', function(id, cb)
  TriggerServerEvent('manager:deleteGarage', id)
  cb('ok')
end)

RegisterNUICallback('manager:updateGarage', function(data, cb)
  TriggerServerEvent('manager:updateGarage', data)
  cb('ok')
end)

RegisterNUICallback('manager:createRadio', function(data, cb)
  TriggerServerEvent('manager:createRadio', data)
  cb('ok')
end)

RegisterNUICallback('manager:getRadios', function(_, cb)
  TriggerServerEvent('manager:getRadios')
  cb('ok')
end)

RegisterNUICallback('manager:deleteRadio', function(data, cb)
  local freq = type(data) == 'table' and data.frequency or data
  TriggerServerEvent('manager:deleteRadio', freq)
  cb('ok')
end)

RegisterNUICallback('manager:updateRadio', function(data, cb)
  TriggerServerEvent('manager:updateRadio', data)
  cb('ok')
end)

RegisterNetEvent('manager:receiveRadios', function(list)
  SendNUIMessage({ action = 'receiveRadios', payload = list })
end)

RegisterNetEvent('manager:radioDeleted', function(frequency)
  SendNUIMessage({ action = 'radioDeleted', payload = frequency })
end)

RegisterNetEvent('manager:radioUpdated', function(data)
  SendNUIMessage({ action = 'radioUpdated', payload = data })
end)

RegisterNUICallback('manager:getVagas', function(_, cb)
  TriggerServerEvent('manager:getVagas')
  cb('ok')
end)

RegisterNUICallback('manager:updateVaga', function(data, cb)
  TriggerServerEvent('manager:updateVaga', data or {})
  cb('ok')
end)

RegisterNetEvent('manager:receiveVagas', function(list)
  SendNUIMessage({ action = 'receiveVagas', payload = list })
end)

RegisterNetEvent('manager:vagaUpdated', function(data)
  SendNUIMessage({ action = 'vagaUpdated', payload = data })
end)

RegisterNUICallback('manager:getBarbershops', function(_, cb)
  TriggerServerEvent('manager:getBarbershops')
  cb('ok')
end)

RegisterNUICallback('manager:createBarbershop', function(data, cb)
  local ped = PlayerPedId()
  local coords = GetEntityCoords(ped)
  local payload = data or {}
  payload.x = coords.x
  payload.y = coords.y
  payload.z = coords.z
  TriggerServerEvent('manager:createBarbershop', payload)
  cb('ok')
end)

RegisterNUICallback('manager:deleteBarbershop', function(id, cb)
  TriggerServerEvent('manager:deleteBarbershop', id)
  cb('ok')
end)

RegisterNUICallback('manager:updateBarbershopName', function(data, cb)
  TriggerServerEvent('manager:updateBarbershopName', data or {})
  cb('ok')
end)

RegisterNetEvent('manager:receiveBarbershops', function(list)
  SendNUIMessage({ action = 'receiveBarbershops', payload = list })
end)

RegisterNUICallback('manager:getSkinshops', function(_, cb)
  TriggerServerEvent('manager:getSkinshops')
  cb('ok')
end)
RegisterNUICallback('manager:createSkinshop', function(data, cb)
  local ped = PlayerPedId()
  local coords = GetEntityCoords(ped)
  local payload = data or {}
  payload.x = coords.x
  payload.y = coords.y
  payload.z = coords.z
  TriggerServerEvent('manager:createSkinshop', payload)
  cb('ok')
end)
RegisterNUICallback('manager:deleteSkinshop', function(id, cb)
  TriggerServerEvent('manager:deleteSkinshop', id)
  cb('ok')
end)

RegisterNUICallback('manager:updateSkinshopName', function(data, cb)
  TriggerServerEvent('manager:updateSkinshopName', data or {})
  cb('ok')
end)

RegisterNetEvent('manager:receiveSkinshops', function(list)
  SendNUIMessage({ action = 'receiveSkinshops', payload = list })
end)
RegisterNetEvent('manager:skinshopDeleted', function(id)
  SendNUIMessage({ action = 'skinshopDeleted', payload = id })
end)

RegisterNUICallback('manager:getTattooShops', function(_, cb)
  TriggerServerEvent('manager:getTattooShops')
  cb('ok')
end)

RegisterNUICallback('manager:createTattooShop', function(data, cb)
  local ped = PlayerPedId()
  local coords = GetEntityCoords(ped)
  local payload = data or {}
  payload.x = coords.x
  payload.y = coords.y
  payload.z = coords.z
  TriggerServerEvent('manager:createTattooShop', payload)
  cb('ok')
end)

RegisterNUICallback('manager:updateTattooShopName', function(data, cb)
  TriggerServerEvent('manager:updateTattooShopName', data or {})
  cb('ok')
end)

RegisterNUICallback('manager:deleteTattooShop', function(id, cb)
  TriggerServerEvent('manager:deleteTattooShop', id)
  cb('ok')
end)

RegisterNetEvent('manager:receiveTattooShops', function(list)
  SendNUIMessage({ action = 'receiveTattooShops', payload = list })
end)

RegisterNetEvent('manager:tattooShopDeleted', function(id)
  SendNUIMessage({ action = 'tattooShopDeleted', payload = id })
end)

RegisterNetEvent('manager:receiveGarages', function(list)
  SendNUIMessage({ action = 'receiveGarages', payload = list })
end)

RegisterNetEvent('manager:garageDeleted', function(id)
  SendNUIMessage({ action = 'garageDeleted', payload = id })
end)

RegisterNetEvent('manager:garageUpdated', function(data)
  SendNUIMessage({ action = 'garageUpdated', payload = data })
end)

RegisterNUICallback('manager:getChests', function(_, cb)
  TriggerServerEvent('manager:getChests')
  cb('ok')
end)

RegisterNUICallback('manager:deleteChest', function(name, cb)
  TriggerServerEvent('manager:deleteChest', name)
  cb('ok')
end)

RegisterNUICallback('manager:updateChest', function(data, cb)
  TriggerServerEvent('manager:updateChest', data)
  cb('ok')
end)

RegisterNetEvent('manager:receiveChests', function(list)
  SendNUIMessage({ action = 'receiveChests', payload = list })
end)

RegisterNetEvent('manager:chestDeleted', function(name)
  SendNUIMessage({ action = 'chestDeleted', payload = name })
end)

RegisterNetEvent('manager:chestUpdated', function(data)
  SendNUIMessage({ action = 'chestUpdated', payload = data })
end)

RegisterNUICallback('manager:getRoutes', function(_, cb)
  TriggerServerEvent('manager:getRoutes')
  cb('ok')
end)

RegisterNUICallback('manager:deleteRoute', function(name, cb)
  TriggerServerEvent('manager:deleteRoute', name)
  cb('ok')
end)

RegisterNUICallback('manager:updateRoute', function(data, cb)
  TriggerServerEvent('manager:updateRoute', data)
  cb('ok')
end)

RegisterNUICallback('manager:teleportTo', function(data, cb)
  TriggerServerEvent('manager:teleportTo', data)
  cb('ok')
end)

RegisterNetEvent('manager:doTeleport', function(coords)
  if not coords or not coords.x or not coords.y or not coords.z then return end
  CloseManager()
  local ped = PlayerPedId()
  DoScreenFadeOut(300)
  Wait(350)
  SetEntityCoords(ped, coords.x, coords.y, coords.z + 1.0, false, false, false, false)
  Wait(100)
  DoScreenFadeIn(300)
end)

RegisterNUICallback('manager:getAvailableSubRoutes', function(_, cb)
  TriggerServerEvent('manager:getAvailableSubRoutes')
  cb('ok')
end)

RegisterNetEvent('manager:receiveRoutes', function(list)
  SendNUIMessage({ action = 'receiveRoutes', payload = list })
end)

RegisterNetEvent('manager:routeDeleted', function(name)
  SendNUIMessage({ action = 'routeDeleted', payload = name })
end)

RegisterNetEvent('manager:routeUpdated', function(data)
  SendNUIMessage({ action = 'routeUpdated', payload = data })
end)

RegisterNetEvent('manager:receiveAvailableSubRoutes', function(list)
  SendNUIMessage({ action = 'receiveAvailableSubRoutes', payload = list })
end)

RegisterNUICallback('manager:getAtms', function(_, cb)
  TriggerServerEvent('manager:getAtms')
  cb('ok')
end)

RegisterNUICallback('manager:createAtm', function(data, cb)
  local ped = PlayerPedId()
  local coords = GetEntityCoords(ped)
  TriggerServerEvent('manager:createAtm', { x = coords.x, y = coords.y, z = coords.z })
  cb('ok')
end)

RegisterNUICallback('manager:deleteAtm', function(id, cb)
  TriggerServerEvent('manager:deleteAtm', id)
  cb('ok')
end)

RegisterNUICallback('manager:updateAtmName', function(data, cb)
  TriggerServerEvent('manager:updateAtmName', data or {})
  cb('ok')
end)

RegisterNetEvent('manager:receiveAtms', function(list)
  SendNUIMessage({ action = 'receiveAtms', payload = list })
end)

RegisterNetEvent('manager:atmCreated', function(data)
  SendNUIMessage({ action = 'atmCreated', payload = data })
end)

RegisterNetEvent('manager:atmDeleted', function(id)
  SendNUIMessage({ action = 'atmDeleted', payload = id })
end)

RegisterNetEvent('manager:atmNameUpdated', function(data)
  SendNUIMessage({ action = 'atmNameUpdated', payload = data })
end)

RegisterNUICallback('manager:checkPhone', function(data, cb)
  TriggerServerEvent('manager:checkPhone', data and data.phone or "")
  cb('ok')
end)

RegisterNUICallback('manager:updatePlayerPhone', function(data, cb)
  TriggerServerEvent('manager:updatePlayerPhone', data or {})
  cb('ok')
end)

RegisterNetEvent('manager:phoneCheckResult', function(data)
  SendNUIMessage({ action = 'phoneCheckResult', payload = data })
end)

RegisterNetEvent('manager:phoneUpdateResult', function(data)
  SendNUIMessage({ action = 'phoneUpdateResult', payload = data })
end)

RegisterNUICallback('manager:getBlockRoupas', function(_, cb)
  TriggerServerEvent('manager:getBlockRoupas')
  cb('ok')
end)

RegisterNUICallback('manager:createBlockRoupa', function(data, cb)
  TriggerServerEvent('manager:createBlockRoupa', data or {})
  cb('ok')
end)

RegisterNUICallback('manager:updateBlockRoupa', function(data, cb)
  TriggerServerEvent('manager:updateBlockRoupa', data or {})
  cb('ok')
end)

RegisterNUICallback('manager:deleteBlockRoupa', function(id, cb)
  TriggerServerEvent('manager:deleteBlockRoupa', id)
  cb('ok')
end)

RegisterNetEvent('manager:receiveBlockRoupas', function(list)
  SendNUIMessage({ action = 'receiveBlockRoupas', payload = list })
end)

RegisterCommand('manager', function()
  if nuiOpen then
    CloseManager()
  else
    TriggerServerEvent('manager:requestOpen')
  end
end, false)

-- ============================================
-- POSICIONAMENTO DE SPAWNS DE GARAGEM
-- ============================================

local isPositioningSpawns = false
local spawnPositioningVehicles = {}
local currentDrivableVehicle = nil
local savedGarageFormState = nil

local function GetGroundZ(coords)
  local rayHandle = StartShapeTestRay(coords.x, coords.y, coords.z + 2.0, coords.x, coords.y, coords.z - 100.0, 1 + 16 + 256, 0, 0)
  local _, hit, hitCoords = GetShapeTestResult(rayHandle)
  if hit == 1 and hitCoords then
    return vector3(coords.x, coords.y, hitCoords.z)
  end
  local found, groundZ = GetGroundZFor_3dCoord(coords.x, coords.y, coords.z + 10.0, false)
  return found and vector3(coords.x, coords.y, groundZ) or coords
end

local function CreateGhostVehicle(coords, heading, freeze)
  local model = GetHashKey("adder")
  RequestModel(model)
  local timeout = 0
  while not HasModelLoaded(model) and timeout < 100 do
    Wait(10)
    timeout = timeout + 1
  end
  if not HasModelLoaded(model) then return nil end
  local vehicle = CreateVehicle(model, coords.x, coords.y, coords.z, heading or 0.0, false, false)
  SetEntityAlpha(vehicle, 150, false)
  SetEntityInvincible(vehicle, true)
  SetModelAsNoLongerNeeded(model)
  if freeze then
    SetEntityCollision(vehicle, false, false)
    FreezeEntityPosition(vehicle, true)
    SetVehicleDoorsLocked(vehicle, 2)
    SetVehicleEngineOn(vehicle, false, true, false)
    SetVehicleUndriveable(vehicle, true)
  else
    SetEntityCollision(vehicle, true, true)
    SetVehicleDoorsLocked(vehicle, 0)
  end
  return vehicle
end

local function DrawText2D(text)
  SetTextFont(4)
  SetTextScale(0.0, 0.4)
  SetTextColour(255, 255, 255, 255)
  SetTextDropshadow(0, 0, 0, 0, 255)
  SetTextEdge(2, 0, 0, 0, 150)
  SetTextDropShadow()
  SetTextOutline()
  SetTextCentre(true)
  SetTextEntry("STRING")
  AddTextComponentString(text)
  DrawText(0.5, 0.88)
end

local function CleanupSpawnVehicles()
  for _, v in ipairs(spawnPositioningVehicles) do
    if v and DoesEntityExist(v) then
      DeleteEntity(v)
    end
  end
  spawnPositioningVehicles = {}
  currentDrivableVehicle = nil
end

local function FinishSpawnPositioning(collectedSpawns, cancelled)
  isPositioningSpawns = false
  CleanupSpawnVehicles()
  local payload = {
    spawns = cancelled and {} or collectedSpawns,
    formState = savedGarageFormState or {},
    activeTab = 'garage',
    sectionMode = 'create'
  }
  SendNUIMessage({ action = 'spawnsCollected', payload = payload })
  OpenManager()
  savedGarageFormState = nil
end

RegisterNUICallback('manager:startSpawnPositioning', function(data, cb)
  cb('ok')
  if isPositioningSpawns then return end
  savedGarageFormState = data and data.formState or nil
  isPositioningSpawns = true
  CleanupSpawnVehicles()
  CloseManager()
  local collectedSpawns = {}
  local ped = PlayerPedId()
  local coords = GetEntityCoords(ped)
  local ground = GetGroundZ(coords)
  local heading = GetEntityHeading(ped)
  currentDrivableVehicle = CreateGhostVehicle(ground, heading, true)
  if currentDrivableVehicle then
    table.insert(spawnPositioningVehicles, currentDrivableVehicle)
  end
  local MOVE_SPEED = 0.25
  local MOVE_SPEED_SLOW = 0.05
  local ROT_SPEED = 2.0
  local ROT_SPEED_SLOW = 0.4
  CreateThread(function()
    while isPositioningSpawns do
      Wait(0)
      local altHeld = IsControlPressed(0, 19)
      DrawText2D("SETAS/WASD = mover | ALT = lento | F2 = adicionar | ENTER = finalizar | ESC = cancelar")
      local vehicle = currentDrivableVehicle
      if vehicle and DoesEntityExist(vehicle) then
        local moveSpeed = altHeld and MOVE_SPEED_SLOW or MOVE_SPEED
        local rotSpeed = altHeld and ROT_SPEED_SLOW or ROT_SPEED
        local vCoords = GetEntityCoords(vehicle)
        local vHeading = GetEntityHeading(vehicle)
        local rad = math.rad(vHeading)
        local fx = -math.sin(rad)
        local fy = math.cos(rad)
        local moved = false
        if IsControlPressed(0, 32) or IsControlPressed(0, 172) then
          vCoords = vCoords + vector3(fx * moveSpeed, fy * moveSpeed, 0)
          moved = true
        end
        if IsControlPressed(0, 33) or IsControlPressed(0, 173) then
          vCoords = vCoords - vector3(fx * moveSpeed, fy * moveSpeed, 0)
          moved = true
        end
        if IsControlPressed(0, 34) or IsControlPressed(0, 174) then
          vHeading = vHeading + rotSpeed
          moved = true
        end
        if IsControlPressed(0, 35) or IsControlPressed(0, 175) then
          vHeading = vHeading - rotSpeed
          moved = true
        end
        if moved then
          local groundV = GetGroundZ(vCoords)
          SetEntityCoords(vehicle, groundV.x, groundV.y, groundV.z, false, false, false, false)
          SetEntityHeading(vehicle, vHeading)
        end
      end
      if IsControlJustPressed(0, 289) then
        if vehicle and DoesEntityExist(vehicle) then
          local vCoords = GetEntityCoords(vehicle)
          local groundV = GetGroundZ(vCoords)
          table.insert(collectedSpawns, {
            x = groundV.x,
            y = groundV.y,
            z = groundV.z,
            heading = GetEntityHeading(vehicle),
          })
          local pedCoords = GetEntityCoords(ped)
          local pedGround = GetGroundZ(pedCoords)
          currentDrivableVehicle = CreateGhostVehicle(pedGround, GetEntityHeading(ped), true)
          if currentDrivableVehicle then
            table.insert(spawnPositioningVehicles, currentDrivableVehicle)
          end
          TriggerEvent("Notify", "sucesso", "Spawn " .. #collectedSpawns .. " adicionado!", 2000)
        end
      elseif IsControlJustPressed(0, 191) then
        if vehicle and DoesEntityExist(vehicle) and #collectedSpawns == 0 then
          local vCoords = GetEntityCoords(vehicle)
          local groundV = GetGroundZ(vCoords)
          table.insert(collectedSpawns, {
            x = groundV.x,
            y = groundV.y,
            z = groundV.z,
            heading = GetEntityHeading(vehicle),
          })
        end
        FinishSpawnPositioning(collectedSpawns, false)
        break
      elseif IsControlJustPressed(0, 322) then
        FinishSpawnPositioning({}, true)
        break
      end
    end
  end)
end)

-- ============================================
-- DEBUG MODE 
-- ============================================

local debugMode = {
    garage   = { active = false, items = {} },
    chest    = { active = false, items = {} },
    crafting = { active = false, items = {} },
    route    = { active = false, items = {} },
}

local DEBUG_RENDER_DIST = 30.0

local debugTypeLabel = {
    garage   = "[Garagem]",
    chest    = "[Bau]",
    crafting = "[Craft]",
    route    = "[Rota]",
}

local function Draw3DDebugText(x, y, z, text)
    local onScreen, sx, sy = World3dToScreen2d(x, y, z)
    if not onScreen then return end
    local cam = GetGameplayCamCoords()
    local dist = #(vector3(x, y, z) - cam)
    local fov = (1 / GetGameplayCamFov()) * 100.0
    local scale = math.min((2.5 / dist) * fov, 0.52)
    if scale < 0.04 then return end
    SetTextScale(0.0, scale)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(86, 196, 242, 230)
    SetTextDropShadow()
    SetTextEdge(2, 0, 0, 0, 150)
    SetTextOutline()
    SetTextCentre(true)
    SetTextEntry("STRING")
    AddTextComponentString(text)
    DrawText(sx, sy)
end

local function AnyDebugActive()
    for _, state in pairs(debugMode) do
        if state.active then return true end
    end
    return false
end

RegisterNUICallback('manager:setDebugMode', function(data, cb)
    local dtype = data and data.type
    local active = data and data.active == true
    local items = data and data.items or {}
    if dtype and debugMode[dtype] then
        debugMode[dtype].active = active
        debugMode[dtype].items = active and items or {}
    end
    cb('ok')
end)

CreateThread(function()
    while true do
        if not AnyDebugActive() then
            Wait(500)
        else
            local playerCoords = GetEntityCoords(PlayerPedId())
            local drewAny = false

            for dtype, state in pairs(debugMode) do
                if state.active then
                    local prefix = debugTypeLabel[dtype] or ""
                    for _, item in ipairs(state.items) do
                        local ix = item.cx or 0.0
                        local iy = item.cy or 0.0
                        local iz = item.cz or 0.0
                        local dist = #(playerCoords - vector3(ix, iy, iz))
                        if dist <= DEBUG_RENDER_DIST then
                            local text = prefix .. " " .. (item.label or "?")
                            if item.perm and item.perm ~= "" then
                                text = text .. "~n~Perm: " .. item.perm
                            end
                            Draw3DDebugText(ix, iy, iz + 1.5, text)
                            drewAny = true
                        end
                    end
                end
            end

            Wait(drewAny and 0 or 200)
        end
    end
end)
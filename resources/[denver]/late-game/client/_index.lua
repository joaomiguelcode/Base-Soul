if not lib then
  lib = {}
end

if not warn then
  function warn(msg)
    print('^3[WARNING] ' .. tostring(msg) .. '^0')
  end
end

if not promise then
  promise = {}
  function promise.new()
    local prom = {}
    prom.thread = coroutine.running()

    function prom:resolve(value)
      if self.thread and coroutine.status(self.thread) == "suspended" then
        coroutine.resume(self.thread, value)
      end
    end

    function prom:reject(reason)
      if self.thread and coroutine.status(self.thread) == "suspended" then
        coroutine.resume(self.thread, nil, reason)
      end
    end

    return prom
  end
end

local cache = {
  resource = GetCurrentResourceName()
}

local pendingCallbacks = {}
local timers = {}
local cbEvent = '__ox_cb_%s'
local callbackTimeout = GetConvarInt('ox:callbackTimeout', 300000)

RegisterNetEvent(cbEvent:format(cache.resource), function(key, ...)
  local cb = pendingCallbacks[key]
  pendingCallbacks[key] = nil

  return cb and cb(...)
end)


function eventTimer(event, delay)
  if delay and type(delay) == 'number' and delay > 0 then
    local time = GetGameTimer()

    if (timers[event] or 0) > time then
      return false
    end

    timers[event] = time + delay
  end

  return true
end

---@param _ any
---@param event string
---@param delay number | false | nil
---@param cb function | false
---@param ... any
---@return ...
function triggerServerCallback(_, event, delay, cb, ...)
  if not eventTimer(event, delay) then return end

  local key

  repeat
    key = ('%s:%s'):format(event, math.random(0, 100000))
  until not pendingCallbacks[key]

  TriggerServerEvent(cbEvent:format(event), cache.resource, key, ...)

  ---@type promise | false
  local promise = not cb and promise.new()

  pendingCallbacks[key] = function(response, ...)
    response = { response, ... }

    if promise then
      return promise:resolve(response)
    end

    if cb then
      cb(table.unpack(response))
    end
  end

  if promise then
    SetTimeout(callbackTimeout, function() promise:reject(("callback event '%s' timed out"):format(key)) end)

    return table.unpack(Citizen.Await(promise))
  end
end

---@overload fun(event: string, delay: number | false, cb: function, ...)
lib.callback = setmetatable({}, {
  __call = function(_, event, delay, cb, ...)
    if not cb then
      warn(("callback event '%s' does not have a function to callback to and will instead await\nuse lib.callback.await or a regular event to remove this warning")
        :format(event))
    else
      local cbType = type(cb)

      if cbType == 'table' then
        local mt = getmetatable(cb)
        if mt and mt.__call then
          cbType = 'function'
        end
      end

      assert(cbType == 'function', ("expected argument 3 to have type 'function' (received %s)"):format(cbType))
    end

    return triggerServerCallback(_, event, delay, cb, ...)
  end
})

---@param event string
---@param delay? number | false prevent the event from being called for the given time.
---Sends an event to the server and halts the current thread until a response is returned.
---@diagnostic disable-next-line: duplicate-set-field
function lib.callback.await(event, delay, ...)
  return triggerServerCallback(nil, event, delay, false, ...)
end

function callbackResponse(success, result, ...)
  if not success then
    if result then
      return print(('^1SCRIPT ERROR: %s^0\n%s'):format(result,
        Citizen.InvokeNative(`FORMAT_STACK_TRACE` & 0xFFFFFFFF, nil, 0, Citizen.ResultAsString()) or ''))
    end

    return false
  end

  return result, ...
end

local pcall = pcall

---@param name string
---@param cb function
---@diagnostic disable-next-line: duplicate-set-field
function lib.callback.register(name, cb)
  RegisterNetEvent(cbEvent:format(name), function(resource, key, ...)
    TriggerServerEvent(cbEvent:format(resource), key, callbackResponse(pcall(cb, ...)))
  end)
end

Radius = 0
SafeReducing = false
Blip = nil
NextBlip = nil
GameStarted = false
ParachuteForced = false
CurrentSafeZone = nil
NextSafeZone = nil
SafeZonePhases = {}
TeamPositions = {}
TeamBlips = {}
CachedTeamData = {}
AllySources = {}
AllyNames = {}
GroundedPlayer = false
AntiTKEnabled = false
TeamPlayerIds = {}
LocalTeamIndex = 1
isActive = false
isSpecting = false
spectateOriginalBucket = 0
spectateOriginalCoords = nil
spectateTargetSource = nil
spectateGamePlayers = {}
spectateConfigName = nil
spectateCurrentUserData = nil
TitanPlane = nil
TitanPilot = nil
PlayerAttachedToPlane = false
PlayerInvisible = false
PlaneSpawned = false
PlaneCamera = nil
CameraActive = false
BlackScreenActive = false
BlackScreenStartTime = 0

KillCount = 0
TeamsAlive = 0
PlayersAlive = 0
CurrentGameType = nil
ReportedDeath = false
USE_CINEMATIC_PLANE_CAMERA = ClientSettings.Plane.USE_CINEMATIC_CAMERA
LOCK_VEHICLE_VIEW_MODE = ClientSettings.Plane.LOCK_VEHICLE_VIEW
PLANE_FIXED_VIEW_MODE = ClientSettings.Plane.FIXED_VIEW_MODE
MANUAL_JUMP_ONLY = ClientSettings.Plane.MANUAL_JUMP_ONLY
_LastPlaneSeatIndex = nil

function GenerateSafeZonePhases(InitialRadius)
  local Phases = {}
  local NumPhases = ClientSettings.SafeZone.NUM_PHASES
  local MinRadius = ClientSettings.SafeZone.MIN_RADIUS
  for I = 1, NumPhases do
    local Progress = (I - 1) / (NumPhases - 1)
    local RadiusProgress = 1 - (Progress * Progress)
    local CurrentRadius = math.max(MinRadius, InitialRadius * RadiusProgress)
    local RadiusRatio = CurrentRadius / InitialRadius
    local BaseDuration = ClientSettings.SafeZone.BASE_DURATION
    local MaxDuration = ClientSettings.SafeZone.MAX_DURATION
    local Duration = BaseDuration + (MaxDuration - BaseDuration) * RadiusRatio
    Phases[I] = { Radius = math.floor(CurrentRadius), Duration = math.floor(Duration) }
  end
  return Phases
end

local CurrentPhase = 1
local CurrentWaitTime = nil
local CurrentMoveTime = nil

function DegreesToRadians(Value) return (Value * math.pi) / 180 end

function Clamp(Number, Min, Max) return math.min(math.max(Number, Min), Max) end

function Lerp(A, B, T) return (1 - T) * A + T * B end

function GetNextSafeZone(CurrentSafeZone, NextRadius)
  if not CurrentSafeZone or not CurrentSafeZone.center or not CurrentSafeZone.radius then return nil end
  if not CurrentSafeZone.center.x or not CurrentSafeZone.center.y or not CurrentSafeZone.center.z then return nil end
  if CurrentSafeZone.radius <= NextRadius then return CurrentSafeZone end
  local Aux = { center = CurrentSafeZone.center, radius = CurrentSafeZone.radius - NextRadius }
  local Deg = math.random(0, 360)
  local X = Aux.center.x + math.cos(DegreesToRadians(Deg)) * Aux.radius
  local Y = Aux.center.y + math.sin(DegreesToRadians(Deg)) * Aux.radius
  return { center = vector3(X, Y, CurrentSafeZone.center.z), radius = NextRadius }
end

function FormatTimeMMSS(ms)
  local s = math.floor((ms or 0) / 1000); if s < 0 then s = 0 end
  return string.format("%02d:%02d", math.floor(s / 60), s % 60)
end

function isPlayerAlly(playerId) return TeamPlayerIds[playerId] == true end

function blockWeaponForAlly(targetPed)
  if not targetPed or not DoesEntityExist(targetPed) then return false end
  local targetPlayer = NetworkGetPlayerIndexFromPed(targetPed); if targetPlayer == -1 then return false end
  return isPlayerAlly(GetPlayerServerId(targetPlayer))
end

local teamRelationshipGroup = nil
local playerRelationshipGroup = nil

function createRelationshipGroups()
  NetworkSetFriendlyFireOption(false)
  teamRelationshipGroup = GetHashKey("LATE_GAME_TEAM1")
  playerRelationshipGroup = GetHashKey("LATE_GAME_TEAM2")
  AddRelationshipGroup("LATE_GAME_TEAM1")
  AddRelationshipGroup("LATE_GAME_TEAM2")
  SetRelationshipBetweenGroups(5, teamRelationshipGroup, playerRelationshipGroup)
  SetRelationshipBetweenGroups(5, playerRelationshipGroup, teamRelationshipGroup)
end

function applyTeamRelationship()
  if not teamRelationshipGroup then return end

  local ped = PlayerPedId()
  local localPlayerId = GetPlayerServerId(PlayerId())
  SetPedRelationshipGroupHash(ped, teamRelationshipGroup)
  for playerId, _ in pairs(TeamPlayerIds) do
    if playerId ~= localPlayerId then
      local targetPlayer = GetPlayerFromServerId(playerId)
      if targetPlayer ~= -1 then
        local targetPed = GetPlayerPed(targetPlayer)
        if targetPed and targetPed ~= 0 and DoesEntityExist(targetPed) then
          SetPedRelationshipGroupHash(targetPed, teamRelationshipGroup)
        end
      end
    end
  end
end

function cleanupRelationshipGroups()
  local ped = PlayerPedId()
  local playerHash = GetHashKey("PLAYER")
  SetPedRelationshipGroupHash(ped, playerHash)
  NetworkSetFriendlyFireOption(true)
  if teamRelationshipGroup and DoesRelationshipGroupExist(teamRelationshipGroup) then
    RemoveRelationshipGroup(teamRelationshipGroup)
    teamRelationshipGroup = nil
  end
  if playerRelationshipGroup and DoesRelationshipGroupExist(playerRelationshipGroup) then
    RemoveRelationshipGroup(playerRelationshipGroup)
    playerRelationshipGroup = nil
  end
end

function removeRelationshipGroup()
  if relationships then
    RemoveRelationshipGroup(relationships)
    relationships = nil
  end
end

function setupAntiTK()
  isActive = true
end

function ShowBlackScreen()
  BlackScreenActive = true
  BlackScreenStartTime = GetGameTimer()
  DoScreenFadeOut(0)

  Citizen.CreateThread(function()
    Wait(ClientSettings.BlackScreen.DURATION)
    if BlackScreenActive then
      DoScreenFadeIn(500)
      BlackScreenActive = false
    end
  end)
end

function RemovePlaneCamera()
  if not CameraActive then return end
  RenderScriptCams(false, true, 1000, true, true)
  DestroyCam(PlaneCamera, false)
  PlaneCamera = nil
  CameraActive = false
end

function CleanupTitanPlane()
  RemovePlaneCamera()

  if TitanPlane and DoesEntityExist(TitanPlane) then
    DeleteEntity(TitanPlane)
    TitanPlane = nil
  end

  if TitanPilot and DoesEntityExist(TitanPilot) then
    DeleteEntity(TitanPilot)
    TitanPilot = nil
  end

  PlayerAttachedToPlane = false
  PlayerInvisible = false
  PlaneSpawned = false
end

function JumpFromPlane()
  if not PlayerAttachedToPlane then return end

  local playerPed = PlayerPedId()
  local planeCoords = GetEntityCoords(TitanPlane)
  local planeVelocity = GetEntityVelocity(TitanPlane)

  PlayerAttachedToPlane = false
  PlayerInvisible = false

  RemovePlaneCamera()
  ClearPedTasksImmediately(playerPed)

  SetEntityCoords(playerPed, planeCoords.x, planeCoords.y, planeCoords.z - 10.0, false, false, false, false)
  SetEntityVisible(playerPed, true, false)
  SetEntityCollision(playerPed, true, true)
  FreezeEntityPosition(playerPed, false)
  SetEntityVelocity(playerPed, planeVelocity.x, planeVelocity.y, -10.0)

  GiveWeaponToPed(playerPed, GetHashKey("GADGET_PARACHUTE"), 1000, true, true)

  Wait(100)
  CleanupTitanPlane()

  Citizen.CreateThread(function()
    local attempts = 0
    while attempts < 10 and not GroundedPlayer do
      Wait(500)
      local ped = PlayerPedId()
      if not HasPedGotWeapon(ped, GetHashKey("GADGET_PARACHUTE"), false) and not GroundedPlayer then
        GiveWeaponToPed(ped, GetHashKey("GADGET_PARACHUTE"), 1000, true, true)
      end
      attempts = attempts + 1
    end
  end)

  Citizen.CreateThread(function()
    local lastParachuteForce = 0
    local parachuteForceInterval = ClientSettings.Parachute.CHECK_INTERVAL

    while LocalPlayer.state.lateGame and not GroundedPlayer do
      local ped = PlayerPedId()
      local currentTime = GetGameTimer()

      if IsPedFalling(ped) or IsPedInParachuteFreeFall(ped) then
        local hag = GetEntityHeightAboveGround(ped)
        local pState = GetPedParachuteState(ped) or 0

        if not HasPedGotWeapon(ped, GetHashKey("GADGET_PARACHUTE"), false) then
          GiveWeaponToPed(ped, GetHashKey("GADGET_PARACHUTE"), 1000, true, true)
        end

        if (currentTime - lastParachuteForce) >= parachuteForceInterval then
          if hag <= ClientSettings.Parachute.FORCE_OPEN_HEIGHT and pState ~= 2 and pState ~= 3 then
            ForcePedToOpenParachute(ped)
            ParachuteForced = true
            lastParachuteForce = currentTime
          end
        end
      end
      Wait(50)
    end
  end)
end

function FindFreePassengerSeat(vehicle)
  if not DoesEntityExist(vehicle) then return 0 end
  if IsVehicleSeatFree(vehicle, 0) then return 0 end
  local seats = GetVehicleModelNumberOfSeats(GetEntityModel(vehicle)) or 2
  for seat = 1, seats - 1 do
    if IsVehicleSeatFree(vehicle, seat) then
      return seat
    end
  end
  return 0
end

function CreatePlaneCamera(destX, destY, destZ)
  if CameraActive then return end

  PlaneCamera = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
  local offset = ClientSettings.Plane.CAMERA_OFFSET
  local cameraOffset = GetOffsetFromEntityInWorldCoords(TitanPlane, offset.x, offset.y, offset.z)
  SetCamCoord(PlaneCamera, cameraOffset.x, cameraOffset.y, cameraOffset.z)

  PointCamAtEntity(PlaneCamera, TitanPlane, 0.0, 0.0, 0.0, true)
  SetCamActive(PlaneCamera, true)
  RenderScriptCams(true, true, 1000, true, true)

  CameraActive = true

  Citizen.CreateThread(function()
    while CameraActive and DoesEntityExist(TitanPlane) do
      local cameraOffset = GetOffsetFromEntityInWorldCoords(TitanPlane, offset.x, offset.y, offset.z)
      SetCamCoord(PlaneCamera, cameraOffset.x, cameraOffset.y, cameraOffset.z)
      PointCamAtEntity(PlaneCamera, TitanPlane, 0.0, 0.0, 0.0, true)
      Wait(0)
    end
  end)
end

function CreateTitanPlane(gameCoords, spawnHeight, planeRoute)
  if PlaneSpawned then return end
  if not planeRoute or not planeRoute.start or not planeRoute.final then
    return
  end

  local spawnX = planeRoute.start[1]
  local spawnY = planeRoute.start[2]
  local spawnZBase = planeRoute.start[3]
  local spawnZ = spawnZBase + (type(spawnHeight) == "number" and spawnHeight or 0)
  local spawnHeading = planeRoute.start[4]

  local destX = planeRoute.final[1]
  local destY = planeRoute.final[2]
  local destZBase = planeRoute.final[3] or planeRoute.start[3]
  local destZ = destZBase + (type(spawnHeight) == "number" and spawnHeight or 0)
  local destHeading = planeRoute.final[4]

  local planeModel = GetHashKey("titan")
  RequestModel(planeModel)
  while not HasModelLoaded(planeModel) do
    Wait(1)
  end

  TitanPlane = CreateVehicle(planeModel, spawnX, spawnY, spawnZ, spawnHeading, false, false)
  SetVehicleEngineOn(TitanPlane, true, true, false)
  SetVehicleUndriveable(TitanPlane, false)

  local pilotModel = GetHashKey("s_m_m_pilot_01")
  RequestModel(pilotModel)
  while not HasModelLoaded(pilotModel) do
    Wait(1)
  end

  TitanPilot = CreatePedInsideVehicle(TitanPlane, 4, pilotModel, -1, false, false)
  SetEntityInvincible(TitanPilot, true)
  SetPedCanBeDraggedOut(TitanPilot, false)

  Citizen.CreateThread(function()
    while DoesEntityExist(TitanPlane) and DoesEntityExist(TitanPilot) do
      local planeCoords = GetEntityCoords(TitanPlane)
      local distanceToDest = #(vector3(destX, destY, destZ) - planeCoords)
      if distanceToDest < ClientSettings.Plane.STOP_DISTANCE then
        SetVehicleForwardSpeed(TitanPlane, 0.0)
        SetVehicleEngineOn(TitanPlane, false, true, false)
        break
      end
      local currentDirection = vector3(destX - planeCoords.x, destY - planeCoords.y, destZ - planeCoords.z)
      local currentNormalizedDirection = currentDirection / #currentDirection
      local targetHeading = math.deg(math.atan2(currentNormalizedDirection.y, currentNormalizedDirection.x)) - 90.0
      if targetHeading < 0 then targetHeading = targetHeading + 360.0 end
      SetVehicleForwardSpeed(TitanPlane, ClientSettings.Plane.FORWARD_SPEED)
      SetEntityHeading(TitanPlane, targetHeading)
      ApplyForceToEntity(TitanPlane, 1, currentNormalizedDirection.x * 1.5, currentNormalizedDirection.y * 1.5, 0.0, 0.0,
        0.0, 0.0, false, true, true, true, false, true)
      Wait(50)
    end
  end)

  local playerPed = PlayerPedId()

  TriggerServerEvent('game:ensureBypassBeforeVehicleWarp')
  Wait(150)

  local px, py, pz = table.unpack(GetEntityCoords(TitanPlane))
  SetEntityCoords(playerPed, px + 2.0, py, pz)
  SetEntityCollision(playerPed, true, true)
  SetEntityVisible(playerPed, true, false)
  FreezeEntityPosition(playerPed, false)
  ClearPedTasksImmediately(playerPed)
  RemoveWeaponFromPed(playerPed, GetHashKey("GADGET_PARACHUTE"))

  local seatIndex = FindFreePassengerSeat(TitanPlane)
  TaskWarpPedIntoVehicle(playerPed, TitanPlane, seatIndex)
  local t0 = GetGameTimer()
  while not IsPedInVehicle(playerPed, TitanPlane, false) and (GetGameTimer() - t0) < 3000 do
    if DoesEntityExist(TitanPlane) then
      TaskWarpPedIntoVehicle(playerPed, TitanPlane, seatIndex)
    end
    Wait(50)
  end

  if not IsPedInVehicle(playerPed, TitanPlane, false) and DoesEntityExist(TitanPlane) then
    SetEntityCoords(playerPed, GetEntityCoords(TitanPlane))
    TaskWarpPedIntoVehicle(playerPed, TitanPlane, seatIndex)
    Wait(500)
  end

  PlayerAttachedToPlane = true
  PlayerInvisible = false
  PlaneSpawned = true
  _LastPlaneSeatIndex = seatIndex

  SetModelAsNoLongerNeeded(pilotModel)
  SetModelAsNoLongerNeeded(planeModel)

  Wait(100)
  if USE_CINEMATIC_PLANE_CAMERA then
    CreatePlaneCamera(destX, destY, destZ)
  end

  Citizen.CreateThread(function()
    while PlayerAttachedToPlane and DoesEntityExist(TitanPlane) do
      local ped = PlayerPedId()
      if PlayerAttachedToPlane and not IsPedInVehicle(ped, TitanPlane, false) then
        local seat = _LastPlaneSeatIndex or FindFreePassengerSeat(TitanPlane)
        TaskWarpPedIntoVehicle(ped, TitanPlane, seat)
        SetEntityVisible(ped, true, false)
        SetEntityCollision(ped, true, true)
        FreezeEntityPosition(ped, false)
      end
      Wait(100)
    end
  end)

  Citizen.CreateThread(function()
    local startTime = GetGameTimer()
    local maxFlightTime = ClientSettings.Plane.MAX_FLIGHT_TIME
    local playerEjected = false

    while DoesEntityExist(TitanPlane) do
      local currentTime = GetGameTimer()
      local planeCoords = GetEntityCoords(TitanPlane)
      local distanceToDest = #(vector3(destX, destY, destZ) - planeCoords)

      if (not MANUAL_JUMP_ONLY) and distanceToDest < ClientSettings.Plane.AUTO_EJECT_DISTANCE and PlayerAttachedToPlane and not playerEjected then
        playerEjected = true
        JumpFromPlane()
      end

      if distanceToDest < ClientSettings.Plane.CLEANUP_DISTANCE then
        CleanupTitanPlane()
        break
      end

      if (currentTime - startTime) > maxFlightTime then
        CleanupTitanPlane()
        break
      end

      Wait(100)
    end
  end)
end

function disableAntiTK()
  isActive = false
  removeRelationshipGroup()
  markers = {}
  playerMarkers = {}
  markerCooldown = {}
end

function DrawText3D(x, y, z, text)
  local onScreen, _x, _y = World3dToScreen2d(x, y, z)
  if onScreen then
    local px, py, pz = table.unpack(GetGameplayCamCoords())
    local dist = GetDistanceBetweenCoords(px, py, pz, x, y, z, 1)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextScale(0.3, 0.32)
    SetTextColour(255, 255, 255, 255)
    SetTextDropshadow(0, 0, 0, 0, 255)
    SetTextEdge(1, 0, 0, 0, 150)
    SetTextDropshadow()
    SetTextOutline()
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(_x, _y)
  end
end

RegisterNetEvent('game:prepare', function()
  ShowBlackScreen()
end)

RegisterNetEvent('game:countdown', function(count)
  -- Citizen.CreateThread(function()
  --   local startTime = GetGameTimer()
  --   while (GetGameTimer() - startTime) < 1000 do
  --     DrawRect(0.5, 0.5, 1.0, 1.0, 0, 0, 0, 200)
  --     SetTextFont(7)
  --     SetTextProportional(1)
  --     SetTextScale(2.0, 2.0)
  --     SetTextColour(255, 255, 255, 255)
  --     SetTextDropshadow(0, 0, 0, 0, 255)
  --     SetTextEdge(1, 0, 0, 0, 150)
  --     SetTextDropshadow()
  --     SetTextOutline()
  --     SetTextEntry("STRING")
  --     SetTextCentre(1)
  --     AddTextComponentString(tostring(count))
  --     DrawText(0.5, 0.4)
  --     Wait(0)
  --   end
  -- end)
end)

RegisterNetEvent('game:newSafeZone', function(data)
  if not GameStarted and not isSpecting then
    return
  end

  if not data then
    return
  end

  if not data.current then
    return
  end

  if data.current and data.current.center and data.current.radius then
    if type(data.current.center) == "vector3" then
      CurrentSafeZone = {
        center = data.current.center,
        radius = data.current.radius
      }
    elseif type(data.current.center) == "table" and data.current.center.x then
      CurrentSafeZone = {
        center = vector3(
          data.current.center.x,
          data.current.center.y,
          data.current.center.z
        ),
        radius = data.current.radius
      }
    else
      return
    end
  end

  if data.next and data.next.center and data.next.radius then
    if type(data.next.center) == "vector3" then
      NextSafeZone = {
        center = data.next.center,
        radius = data.next.radius
      }
    elseif type(data.next.center) == "table" and data.next.center.x then
      NextSafeZone = {
        center = vector3(
          data.next.center.x,
          data.next.center.y,
          data.next.center.z
        ),
        radius = data.next.radius
      }
    end

    TriggerEvent('Notify', 'importante', 'Nova zona segura marcada no mapa!')
    PlaySoundFrontend(-1, "CONFIRM_BEEP", "HUD_MINI_GAME_SOUNDSET", 1)
  else
    NextSafeZone = nil
  end

  CurrentPhase = data.phase or CurrentPhase

  if data.waitTime and data.moveTime then
    CurrentWaitTime = data.waitTime
    CurrentMoveTime = data.moveTime
  end

  Citizen.CreateThread(function()
    Wait(100)

    if DoesBlipExist(Blip) then
      RemoveBlip(Blip)
      Blip = nil
    end
    if DoesBlipExist(NextBlip) then
      RemoveBlip(NextBlip)
      NextBlip = nil
    end

    if CurrentSafeZone and
        CurrentSafeZone.center and
        CurrentSafeZone.radius and
        type(CurrentSafeZone.center) == "vector3" then
      Blip = AddBlipForRadius(
        CurrentSafeZone.center.x,
        CurrentSafeZone.center.y,
        CurrentSafeZone.center.z,
        CurrentSafeZone.radius + 0.0
      )
      SetBlipSprite(Blip, 9)
      SetBlipColour(Blip, 1)
      SetBlipAlpha(Blip, 200)
    end

    if NextSafeZone and
        NextSafeZone.center and
        NextSafeZone.radius and
        type(NextSafeZone.center) == "vector3" then
      NextBlip = AddBlipForRadius(
        NextSafeZone.center.x,
        NextSafeZone.center.y,
        NextSafeZone.center.z,
        NextSafeZone.radius + 0.0
      )
      SetBlipSprite(NextBlip, 9)
      SetBlipColour(NextBlip, 3)
      SetBlipAlpha(NextBlip, 180)
    end
  end)
end)

RegisterNetEvent('game:updateSafeZone', function(data)
  if not GameStarted and not isSpecting then return end

  CurrentSafeZone = data.current
  NextSafeZone = data.next
  CurrentPhase = data.phase

  if data.current and data.current.radius ~= CurrentSafeZone.radius then
    TriggerEvent('Notify', 'aviso', 'A zona segura está se movendo!')
  end
end)

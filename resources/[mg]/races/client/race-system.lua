-- ============================================
-- RACE SYSTEM 
-- ============================================

local currentRace = nil
local raceBlip = nil
local raceCheckpoints = {}
local currentCheckpoint = 1
raceStartTime = 0
local raceLaps = 1
local currentLap = 1
local checkpointsPassed = 0
local bestLapTime = nil
local racePosition = 1
local totalPlayers = 1
local isInRace = false
local top3Data = {}
local lastServerPositionRequest = 0
local SERVER_REQUEST_COOLDOWN = Config.ServerRequestCooldown
local MAX_DISTANCE_FOR_LOCAL_CALC = Config.MaxDistanceForLocalCalc
local raceStartPosition = nil
local raceStartPositions = {}
local lastCheckpointPassed = 0 
local scoreboardThread = nil 
local raceCamera = nil 
local cameraThread = nil 
local raceCheckpointParticles = {} 
local raceCheckpointBlips = {} 
local flagNPC = nil 
local raceWaypointDUI = nil 
local raceWaypointHandle = nil
local raceWaypointDict = nil
local raceWaypointTex = nil
local currentWaypointCheckpoint = nil
local countdownStarted = false
local isWaitingForRace = false
local activeRaces = {}
local isEliminating = false
local wasEliminatedByExplosion = false
local isInitializingRace = false
local lastJoinTime = 0
local JOIN_COOLDOWN = 2000
local originalWaypointColor = {164, 76, 242, 255}

-- ============================================
-- WAYPOINT COLOR MANAGEMENT
-- ============================================

function SetRaceWaypointColor()
    ReplaceHudColourWithRgba(142, 137, 243, 54, 255)
end

function RestoreOriginalWaypointColor()
    ReplaceHudColourWithRgba(142, originalWaypointColor[1], originalWaypointColor[2], originalWaypointColor[3], originalWaypointColor[4])
end

-- ============================================
-- RACE STATE MANAGER
-- ============================================

local RaceStateManager = {
    isLeaving = false,
    isResetting = false,
    isFinishing = false,
    resetInProgress = false,
    cleanupInProgress = false,
    lastLeaveTime = 0
}

function RaceStateManager:CanLeave()
    local now = GetGameTimer()
    if now - self.lastLeaveTime < 1000 then
        return false
    end
    
    return not self.isLeaving and not self.isResetting and not self.isFinishing and not self.resetInProgress
end

function RaceStateManager:CanReset()
    return not self.resetInProgress and not self.cleanupInProgress
end

function RaceStateManager:SetLeaving(value)
    self.isLeaving = value == true
    if value then
        self.lastLeaveTime = GetGameTimer()
    end
end

function RaceStateManager:SetResetting(value)
    self.isResetting = value == true
    self.resetInProgress = value == true
end

function RaceStateManager:SetFinishing(value)
    self.isFinishing = value == true
end

function RaceStateManager:SetCleanupInProgress(value)
    self.cleanupInProgress = value == true
end

function RaceStateManager:Reset()
    self.isLeaving = false
    self.isResetting = false
    self.isFinishing = false
    self.resetInProgress = false
    self.cleanupInProgress = false
end

-- ============================================
-- PARTICLE SYSTEM 
-- ============================================

local function requestParticle(dict)
    RequestNamedPtfxAsset(dict)
    while not HasNamedPtfxAssetLoaded(dict) do
        RequestNamedPtfxAsset(dict)
        Wait(50)
    end
    UseParticleFxAssetNextCall(dict)
end

local function drawParticle(x, y, z, particleDict, particleName, scale, r, g, b, a)
    requestParticle(particleDict)
    local particleScale = scale or 2.0
    local particleId = StartParticleFxLoopedAtCoord(particleName, x, y, z, 0.0, 0.0, 0.0, particleScale, false, false, false, false)
    
    if particleId and r and g and b then
        SetParticleFxLoopedColour(particleId, r, g, b, false)
        if a then
            SetParticleFxLoopedAlpha(particleId, a)
        end
    end
    
    return particleId
end

-- ============================================
-- HELPER FUNCTIONS
-- ============================================

function table.count(t)
    local count = 0
    for _ in pairs(t) do
        count = count + 1
    end
    return count
end

local checkpointZCache = {}
local CACHE_DURATION = 1000

function GetCorrectCheckpointZ(checkpointX, checkpointY, checkpointZ, playerCoords)
    local cacheKey = string.format("%.0f_%.0f", checkpointX, checkpointY)
    local currentTime = GetGameTimer()
    
    if checkpointZCache[cacheKey] and (currentTime - checkpointZCache[cacheKey].time) < CACHE_DURATION then
        return checkpointZCache[cacheKey].z
    end
    
    local finalZ = checkpointZ
    local distance = #(playerCoords - vector3(checkpointX, checkpointY, checkpointZ))
    
    if distance < 100.0 then
        local startZ = playerCoords.z + 2.0
        local endZ = playerCoords.z - 100.0
        
        local rayHandle = StartShapeTestRay(playerCoords.x, playerCoords.y, startZ, playerCoords.x, playerCoords.y, endZ, 1 + 16 + 256, 0, 0)
        local retval, hit, hitCoords, surfaceNormal, entityHit = GetShapeTestResult(rayHandle)
        
        if hit == 1 and hitCoords then
            local playerGroundZ = hitCoords.z
            
            local heightDiff = math.abs(checkpointZ - playerGroundZ)
            
            if heightDiff > 5.0 then
                finalZ = playerGroundZ
            end
        end
    else
        local startZ = checkpointZ + 50.0
        local endZ = checkpointZ - 100.0
        
        local rayHandle = StartShapeTestRay(checkpointX, checkpointY, startZ, checkpointX, checkpointY, endZ, 1 + 16 + 256, 0, 0)
        local retval, hit, hitCoords, surfaceNormal, entityHit = GetShapeTestResult(rayHandle)
        
        if hit == 1 and hitCoords then
            local heightDiff = math.abs(checkpointZ - hitCoords.z)
            
            if heightDiff < 5.0 then
                finalZ = hitCoords.z
            end
        end
    end
    
    checkpointZCache[cacheKey] = {
        z = finalZ,
        time = currentTime
    }
    
    return finalZ
end

function RemoveRaceBlip()
    if raceBlip then
        if DoesBlipExist(raceBlip) then
            RemoveBlip(raceBlip)
        end
        raceBlip = nil
    end
end

-- ============================================
-- SAFE BLIP REMOVAL
-- ============================================

local function SafeRemoveBlip(blip)
    if blip and DoesBlipExist(blip) then
        RemoveBlip(blip)
        return true
    end
    return false
end

-- ============================================
-- CLEANUP ALL RACE BLIPS
-- ============================================

function CleanupAllRaceBlips()      
    if raceBlip then
        SafeRemoveBlip(raceBlip)
        raceBlip = nil
    end
    
    if raceCheckpointBlips then
        for i, blip in pairs(raceCheckpointBlips) do
            SafeRemoveBlip(blip)
            raceCheckpointBlips[i] = nil
        end
        raceCheckpointBlips = {}
    end
    
    if currentRace and currentRace.id and policeRaceBlips then
        local raceId = tonumber(currentRace.id)
        if raceId and policeRaceBlips[raceId] then
            SafeRemoveBlip(policeRaceBlips[raceId])
            policeRaceBlips[raceId] = nil
        end
    end
    
end

-- ============================================
-- VEHICLE UNFREEZE WITH RETRY
-- ============================================

local function UnfreezeVehicleWithRetry(vehicle, maxAttempts)
    maxAttempts = maxAttempts or 5
    
    if not vehicle or vehicle == 0 then
        return false
    end
    
    if not DoesEntityExist(vehicle) then
        return false
    end
    
    for i = 1, maxAttempts do
        pcall(function()
            FreezeEntityPosition(vehicle, false)
            SetEntityInvincible(vehicle, false)
            SetVehicleEngineOn(vehicle, true, true, false)
        end)
        
        Wait(50)
        
        local isFrozen = IsEntityPositionFrozen(vehicle)
        if not isFrozen then
            return true
        end
        
        if i == maxAttempts then
            pcall(function()
                FreezeEntityPosition(vehicle, false)
                SetEntityInvincible(vehicle, false)
                SetVehicleEngineOn(vehicle, true, true, false)
                SetEntityCollision(vehicle, true, true)
            end)
        end
    end
    
    return not IsEntityPositionFrozen(vehicle)
end

function CreateRaceBlip(coords, raceName, status, raceId, category)
    if not coords or not coords.x or not coords.y or not coords.z then
        return nil
    end
    
    if raceId and activeRaces[raceId] and activeRaces[raceId].blip then
        RemoveBlip(activeRaces[raceId].blip)
    end
    
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    if not blip or blip == 0 then
        return nil
    end
    

    local blipConfig = Config.Blips.Categories.default
    if category and Config.Blips.Categories[category] then
        blipConfig = Config.Blips.Categories[category]
    end
    
    SetBlipSprite(blip, blipConfig.sprite)
    SetBlipColour(blip, Config.Blips.Race.color)
    SetBlipScale(blip, Config.Blips.Race.scale)
    SetBlipAsShortRange(blip, true)
    SetBlipDisplay(blip, 4)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(blipConfig.name)
    EndTextCommandSetBlipName(blip)
    
    return blip
end

function DestroyRaceCamera()
    if raceCamera then
        SetCamActive(raceCamera, false)
        RenderScriptCams(false, true, 1000, true, true)
        DestroyCam(raceCamera, false)
        raceCamera = nil
    end
    if cameraThread then
        cameraThread = nil
    end
    RemoveFlagNPC()
end

function RemoveFlagNPC()
    if flagNPC and DoesEntityExist(flagNPC) then
        DeleteEntity(flagNPC)
        flagNPC = nil
    end
end


function RemoveRaceWaypointDUI()
    if raceWaypointDUI then
        DestroyDui(raceWaypointDUI)
        raceWaypointDUI = nil
        raceWaypointHandle = nil
        raceWaypointDict = nil
        raceWaypointTex = nil
        currentWaypointCheckpoint = nil
    end
end

function UpdateRaceWaypointDUI(checkpoint, distance, cpNumber)
    if not checkpoint then
        return
    end

    currentWaypointCheckpoint = checkpoint

    if not raceWaypointDUI then
        local resourceName = GetCurrentResourceName()
        raceWaypointDUI = CreateDui('nui://' .. resourceName .. '/web-side/waypoint.html', 512, 512)
        if raceWaypointDUI then
            raceWaypointHandle = GetDuiHandle(raceWaypointDUI)
            if not raceWaypointDict or not raceWaypointTex then
                raceWaypointDict = 'racewaypoint' .. GetGameTimer()
                raceWaypointTex = 'racewaypoint' .. GetGameTimer()
                local dict = CreateRuntimeTxd(raceWaypointDict)
                CreateRuntimeTextureFromDuiHandle(dict, raceWaypointTex, raceWaypointHandle)
                RequestStreamedTextureDict(raceWaypointDict, true)
            end
        end
    end

    if raceWaypointDUI and raceWaypointHandle then
        SendDuiMessage(raceWaypointDUI, json.encode({
            action = 'updateWaypoint',
            distance = math.floor(distance),
            checkpointNumber = cpNumber
        }))
    end
end

function CreateFlagNPC(vehicle)
    if not vehicle or vehicle == 0 then
        return
    end

    if flagNPC and DoesEntityExist(flagNPC) then
        return
    end
    
    RemoveFlagNPC()
    
    local vehCoords = GetEntityCoords(vehicle)
    local vehHeading = GetEntityHeading(vehicle)
    
    local headingRad = math.rad(vehHeading)
    local forwardX = math.sin(headingRad) * -1.0
    local forwardY = math.cos(headingRad) * 1.0
    
    local npcX = vehCoords.x + forwardX * 6.0
    local npcY = vehCoords.y + forwardY * 6.0
    local npcZ = vehCoords.z
    
    local npcModel = GetHashKey("mp_f_deadhooker")
    
    RequestModel(npcModel)
    while not HasModelLoaded(npcModel) do
        Wait(10)
    end
    
    local npcHeading = vehHeading + 180.0
    if npcHeading >= 360.0 then
        npcHeading = npcHeading - 360.0
    end
    
    flagNPC = CreatePed(4, npcModel, npcX, npcY, npcZ, npcHeading, true, false)
    
    if flagNPC and flagNPC ~= 0 then
        local netId = NetworkGetNetworkIdFromEntity(flagNPC)
        SetNetworkIdCanMigrate(netId, false)
        SetEntityAsMissionEntity(flagNPC, true, true)
        SetEntityInvincible(flagNPC, true)
        SetBlockingOfNonTemporaryEvents(flagNPC, true)
        SetPedCanRagdoll(flagNPC, false)
        SetPedFleeAttributes(flagNPC, 0, false)
        SetPedCombatAttributes(flagNPC, 17, true)
    end
    
    SetEntityInvincible(flagNPC, true)
    SetBlockingOfNonTemporaryEvents(flagNPC, true)
    SetPedCanRagdoll(flagNPC, false)
    SetPedFleeAttributes(flagNPC, 0, false)
    SetPedCombatAttributes(flagNPC, 17, true)
    
    local flagAnimDict = "random@street_race"
    local flagAnimName = "grid_girl_race_start"
    
    RequestAnimDict(flagAnimDict)
    local animLoaded = false
    local attempts = 0
    while not HasAnimDictLoaded(flagAnimDict) and attempts < 100 do
        Wait(10)
        attempts = attempts + 1
    end
    
    if HasAnimDictLoaded(flagAnimDict) then
        animLoaded = true
    else
        flagAnimDict = "amb@world_human_cheering"
        flagAnimName = "base"
        RequestAnimDict(flagAnimDict)
        attempts = 0
        while not HasAnimDictLoaded(flagAnimDict) and attempts < 100 do
            Wait(10)
            attempts = attempts + 1
        end
        if HasAnimDictLoaded(flagAnimDict) then
            animLoaded = true
        end
    end
    
    if animLoaded then
        Wait(100)
        
        ClearPedTasksImmediately(flagNPC)
        Wait(50)
        
        TaskPlayAnim(flagNPC, flagAnimDict, flagAnimName, 8.0, -8.0, -1, 1, 0, false, false, false)
        
        Wait(300)
        
        if not IsEntityPlayingAnim(flagNPC, flagAnimDict, flagAnimName, 3) then
            ClearPedTasksImmediately(flagNPC)
            Wait(50)
            TaskPlayAnim(flagNPC, flagAnimDict, flagAnimName, 8.0, -8.0, -1, 1, 0, false, false, false)
        end
        
        FreezeEntityPosition(flagNPC, true)
    end
    
    CreateThread(function()
        while flagNPC and DoesEntityExist(flagNPC) and raceCamera do
            if vehicle and DoesEntityExist(vehicle) then
                local currentVehCoords = GetEntityCoords(vehicle)
                local currentVehHeading = GetEntityHeading(vehicle)
                
                local headingRad = math.rad(currentVehHeading)
                local forwardX = math.sin(headingRad) * -1.0
                local forwardY = math.cos(headingRad) * 1.0
                
                local npcX = currentVehCoords.x + forwardX * 6.0
                local npcY = currentVehCoords.y + forwardY * 6.0
                local npcZ = currentVehCoords.z
                
                SetEntityCoords(flagNPC, npcX, npcY, npcZ, false, false, false, true)
                
                local npcHeading = currentVehHeading + 180.0
                if npcHeading >= 360.0 then
                    npcHeading = npcHeading - 360.0
                end
                SetEntityHeading(flagNPC, npcHeading)
                
                local currentAnimDict = "random@street_race"
                local currentAnimName = "grid_girl_race_start"
                
                if not IsEntityPlayingAnim(flagNPC, currentAnimDict, currentAnimName, 3) then
                    if HasAnimDictLoaded(currentAnimDict) then
                        TaskPlayAnim(flagNPC, currentAnimDict, currentAnimName, 8.0, -8.0, -1, 1, 0, false, false, false)
                    else
                        currentAnimDict = "amb@world_human_cheering"
                        currentAnimName = "base"
                        if HasAnimDictLoaded(currentAnimDict) then
                            TaskPlayAnim(flagNPC, currentAnimDict, currentAnimName, 8.0, -8.0, -1, 1, 0, false, false, false)
                        end
                    end
                end
            end
            Wait(100)
        end
    end)
    
    SetModelAsNoLongerNeeded(npcModel)
end

function RemoveRaceCheckpointParticles()
    if raceCheckpointParticles then
        for i, particleId in pairs(raceCheckpointParticles) do
            if particleId then
                StopParticleFxLooped(particleId, false)
            end
        end
    end
    raceCheckpointParticles = {}
end

function RemoveRaceCheckpointBlips()
    local removedCount = 0
    for i, blip in pairs(raceCheckpointBlips) do
        if blip then
            if DoesBlipExist(blip) then
                RemoveBlip(blip)
                removedCount = removedCount + 1
            end
            raceCheckpointBlips[i] = nil
        end
    end
    raceCheckpointBlips = {}
end

function CreateCheckpointBlip(checkpoint, index, cpNumber, isCurrent, isNext, isPassed)
    if raceCheckpointBlips[index] and DoesBlipExist(raceCheckpointBlips[index]) then
        RemoveBlip(raceCheckpointBlips[index])
    end
    
    local blip = AddBlipForCoord(checkpoint.x, checkpoint.y, checkpoint.z)
    SetBlipSprite(blip, 1)
    SetBlipScale(blip, 0.85)
    SetBlipAsShortRange(blip, false)
    SetBlipDisplay(blip, 4)
    
    ShowNumberOnBlip(blip, cpNumber)
    
    if isPassed then
        SetBlipColour(blip, Config.CheckpointBlipColors.passed)
        SetBlipRoute(blip, false)
    elseif isCurrent then
        SetBlipColour(blip, Config.CheckpointBlipColors.current)
        SetBlipRoute(blip, true)
    elseif isNext then
        SetBlipColour(blip, Config.CheckpointBlipColors.next)
        SetBlipRoute(blip, false)
    else
        SetBlipColour(blip, Config.CheckpointBlipColors.future)
        SetBlipRoute(blip, false)
    end
    
    raceCheckpointBlips[index] = blip
    return blip
end

function UpdateCheckpointBlips()
    if not isInRace or not currentRace or #raceCheckpoints == 0 then
        return
    end
    
    local hasStartCheckpoint = raceCheckpoints[1] and raceCheckpoints[1].index == 0
    local startOffset = hasStartCheckpoint and 1 or 0
    local minVisible = math.max(1, currentCheckpoint - 1)
    local maxVisible = currentCheckpoint + 3
    
    for i = 1, #raceCheckpoints do
        local checkpoint = raceCheckpoints[i]
        if checkpoint and not (i == 1 and hasStartCheckpoint) then
            local cpNumber = i - startOffset
            local blip = raceCheckpointBlips[i]
            local isPassed = (cpNumber < currentCheckpoint)
            local isCurrent = (cpNumber == currentCheckpoint)
            local isNext = (cpNumber == currentCheckpoint + 1)
            
            if cpNumber >= minVisible and cpNumber <= maxVisible then
                if isPassed then
                    if cpNumber == currentCheckpoint - 1 then
                        if not blip or not DoesBlipExist(blip) then
                            blip = CreateCheckpointBlip(checkpoint, i, cpNumber, false, false, true)
                        else
                            SetBlipColour(blip, Config.CheckpointBlipColors.passed)
                            SetBlipRoute(blip, false)
                        end
                        if raceCheckpointParticles[i] then
                            StopParticleFxLooped(raceCheckpointParticles[i], false)
                            raceCheckpointParticles[i] = nil
                        end
                    else
                        if blip and DoesBlipExist(blip) then
                            RemoveBlip(blip)
                            raceCheckpointBlips[i] = nil
                        end
                        if raceCheckpointParticles[i] then
                            StopParticleFxLooped(raceCheckpointParticles[i], false)
                            raceCheckpointParticles[i] = nil
                        end
                    end
                elseif isCurrent then
                    if not blip or not DoesBlipExist(blip) then
                        blip = CreateCheckpointBlip(checkpoint, i, cpNumber, true, false, false)
                    else
                        SetBlipColour(blip, Config.CheckpointBlipColors.current)
                        SetBlipRoute(blip, true)
                    end
                else
                    if not blip or not DoesBlipExist(blip) then
                        blip = CreateCheckpointBlip(checkpoint, i, cpNumber, false, isNext, false)
                    else
                        if isNext then
                            SetBlipColour(blip, Config.CheckpointBlipColors.next)
                            SetBlipRoute(blip, false)
                        else
                            SetBlipColour(blip, Config.CheckpointBlipColors.future)
                            SetBlipRoute(blip, false)
                        end
                    end
                end
            else
                if blip and DoesBlipExist(blip) then
                    RemoveBlip(blip)
                    raceCheckpointBlips[i] = nil
                end
                if raceCheckpointParticles[i] then
                    StopParticleFxLooped(raceCheckpointParticles[i], false)
                    raceCheckpointParticles[i] = nil
                end
            end
        end
    end
end


function CreateRaceCamera(shouldCreateNPC)
    if not Config.CameraRotacionando then
        return
    end
    
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    
    if not vehicle or vehicle == 0 then
        return
    end
    
    DestroyRaceCamera()
    
    Wait(200)
    
    local vehCoords = GetEntityCoords(vehicle)
    local vehHeading = GetEntityHeading(vehicle)

    raceCamera = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    
    SetCamFov(raceCamera, 70.0)
    
    SetCamActive(raceCamera, true)
    RenderScriptCams(true, true, 1000, true, true)
    
    cameraThread = CreateThread(function()
        local startTime = GetGameTimer()
        local distance = 8.0
        local height = 2.5
        local startAngle = 0.0
        local lastUpdate = GetGameTimer()
        local angleSpeed = 30.0
        
        while raceCamera and not isInRace and not (countdownVisible and countdownNumber ~= nil) do
            if not DoesCamExist(raceCamera) then
                break
            end
            
            local currentVehCoords = GetEntityCoords(vehicle)
            local currentVehHeading = GetEntityHeading(vehicle)
        
            
            local currentTime = GetGameTimer()
            local deltaTime = (currentTime - lastUpdate) / 1000.0
            lastUpdate = currentTime
            
            startAngle = startAngle + (angleSpeed * deltaTime)
            if startAngle >= 360.0 then
                startAngle = startAngle - 360.0
            end
            
            local angleRad = math.rad(startAngle)
            
            local vehHeadingRad = math.rad(currentVehHeading)
            local forwardX = math.cos(angleRad)
            local forwardY = math.sin(angleRad)
            local rotatedX = forwardX * math.cos(vehHeadingRad) - forwardY * math.sin(vehHeadingRad)
            local rotatedY = forwardX * math.sin(vehHeadingRad) + forwardY * math.cos(vehHeadingRad)
            
            local camX = currentVehCoords.x + rotatedX * distance
            local camY = currentVehCoords.y + rotatedY * distance
            local camZ = currentVehCoords.z + height
            
            SetCamCoord(raceCamera, camX, camY, camZ)
            
            local lookAtX = currentVehCoords.x
            local lookAtY = currentVehCoords.y
            local lookAtZ = currentVehCoords.z + 1.0
            
            PointCamAtCoord(raceCamera, lookAtX, lookAtY, lookAtZ)
            
            Wait(0)
        end
        
        DestroyRaceCamera()
    end)
end


CreateThread(function()
    while true do
        local waitTime = 500
        
        if not isInRace then
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            local inVehicle = IsPedInAnyVehicle(ped, false)
            local closestRace = nil
            local closestDistance = 999999.0
            
            for raceId, raceData in pairs(activeRaces) do
                if raceData.startPosition and raceData.startPosition.x and raceData.startPosition.y and raceData.startPosition.z then
                    local distance = #(coords - vector3(raceData.startPosition.x, raceData.startPosition.y, raceData.startPosition.z))
                    
                    if distance < 50.0 then
                        waitTime = 0
                        
                        local raceStatus = raceData.race.status or 'waiting'
                        
                        if raceStatus ~= 'starting' and raceStatus ~= 'active' then
                            local color = Config.Markers.Start.color
                            DrawMarker(1, raceData.startPosition.x, raceData.startPosition.y, raceData.startPosition.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 8.0, 8.0, 0.5, color[1], color[2], color[3], color[4], false, true, 2, false, nil, nil, false)
                            DrawMarker(4, raceData.startPosition.x, raceData.startPosition.y, raceData.startPosition.z + 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.5, 1.5, 1.5, color[1], color[2], color[3], color[4], false, true, 2, false, nil, nil, false)
                        end
                        
                        if distance < closestDistance then
                            closestDistance = distance
                            closestRace = raceData
                        end
                    end
                end
            end
            
            if closestRace and closestDistance < 5.0 then
                waitTime = 0
                local raceStatus = closestRace.race.status or 'waiting'
                
                if raceStatus == 'starting' or raceStatus == 'active' then
                    DrawText3D(closestRace.startPosition.x, closestRace.startPosition.y, closestRace.startPosition.z + 4.0, "~r~Corrida em andamento~w~", 0.5)
                elseif inVehicle then   
                    if IsControlJustPressed(0, 38) then
                        lastJoinTime = GetGameTimer()
                        local result = lib.callback.await('races:joinRace', false, {raceId = closestRace.race.id})
                        
                        if result and result.success then
     
        
                            local vehicle = GetVehiclePedIsIn(ped, false)
                            if result.startPosition then
                                local startPos = result.startPosition
                                
                                if vehicle and vehicle ~= 0 then
                                    SetEntityCoords(vehicle, startPos.x, startPos.y, startPos.z, false, false, false, true)
                                    if startPos.heading then
                                        SetEntityHeading(vehicle, startPos.heading)
                                    end
                                    FreezeEntityPosition(vehicle, true)
                                    SetVehicleEngineOn(vehicle, false, true, false)
                                    
                                    Wait(200)
                                    
                                    CreateRaceCamera(false)
                                    
                                    Wait(300)
                                    
                                else
                                    SetEntityCoords(ped, startPos.x, startPos.y, startPos.z, false, false, false, true)
                                    if startPos.heading then
                                        SetEntityHeading(ped, startPos.heading)
                                    end
                                    
                                    Wait(200)
                                end
                            end
                        else
                            PlaySoundFrontend(-1, "ERROR", "HUD_FRONTEND_DEFAULT_SOUNDSET", 1)
                        end
                    end
                end
            end
        end
        
        Wait(waitTime)
    end
end)



CreateThread(function()
    Wait(1000)
    local resourceName = GetCurrentResourceName()
    raceWaypointDUI = CreateDui('nui://' .. resourceName .. '/web-side/waypoint.html', 512, 512)
    raceWaypointHandle = GetDuiHandle(raceWaypointDUI)
    raceWaypointDict = 'racewaypoint' .. GetGameTimer()
    raceWaypointTex = 'racewaypoint' .. GetGameTimer()
    
    local dict = CreateRuntimeTxd(raceWaypointDict)
    CreateRuntimeTextureFromDuiHandle(dict, raceWaypointTex, raceWaypointHandle)
    RequestStreamedTextureDict(raceWaypointDict, true)
end)

CreateThread(function()
    Wait(1000)
    
    while true do
        local waitTime = 1000
        
        if isInRace and raceStartTime > 0 and currentWaypointCheckpoint then
            if raceWaypointDUI and raceWaypointDict and raceWaypointTex then
                if not HasStreamedTextureDictLoaded(raceWaypointDict) then
                    RequestStreamedTextureDict(raceWaypointDict, true)
                    Wait(10)
                else
                    waitTime = 0
                    
                    local checkpoint = currentWaypointCheckpoint
                    
                    if checkpoint and checkpoint.x and checkpoint.y and checkpoint.z then
                        local ped = PlayerPedId()
                        local playerCoords = GetEntityCoords(ped)
                        
                        local correctedZ = GetCorrectCheckpointZ(checkpoint.x, checkpoint.y, checkpoint.z, playerCoords)
                        
                        local checkpointCoords = vector3(checkpoint.x, checkpoint.y, correctedZ)
                        local distance = #(playerCoords - checkpointCoords)
                        
                        local minScale = 3.0
                        local maxScale = 50.0
                        local scale = math.min(maxScale, math.max(minScale, distance / 10))
                        
                        local minHeight = 3.0
                        local maxHeight = 400.0
                        local markerHeight = math.min(maxHeight, math.max(minHeight, distance / 5))
                        
                        local markerPos = vector3(checkpoint.x, checkpoint.y, correctedZ)
                        local lineLength = markerHeight * 0.4
                        local lineStartZ = markerPos.z
                        local lineEndZ = markerPos.z + lineLength
                        DrawLine(markerPos.x, markerPos.y, lineStartZ, markerPos.x, markerPos.y, lineEndZ, 255, 255, 255, 200)
                        
                        DrawMarker(8, markerPos.x, markerPos.y, markerPos.z + markerHeight / 2, 0.0, 0.0, 0.0, 120.0, 0.0, 100.0, scale, scale, markerHeight, 255, 255, 255, 255, true, true, 0, false, raceWaypointDict, raceWaypointTex, false)
                    end
                end
            end
        end
        
        Wait(waitTime)
    end
end)

local policeRaceBlips = {} 

CreateThread(function()
    while true do
        Wait(5000)

        if Config.Police.enabled and policeRaceBlips then
            for blipKey, blip in pairs(policeRaceBlips) do
                if not DoesBlipExist(blip) then
                    policeRaceBlips[blipKey] = nil
                end
            end
        end
    end
end)


RegisterNetEvent('races:updatePoliceBlip', function(data)
    if not Config.Police.enabled then return end
    if not data or not data.raceId or not data.source then return end
    if not data.x or not data.y or not data.z then return end

    local raceId = tonumber(data.raceId)
    if not raceId then return end

    local blipKey = raceId .. "_" .. data.source

    if not policeRaceBlips[blipKey] or not DoesBlipExist(policeRaceBlips[blipKey]) then
        local blip = AddBlipForCoord(data.x, data.y, data.z)
        SetBlipSprite(blip, Config.Police.blipSprite)
        SetBlipColour(blip, Config.Police.blipColor)
        SetBlipScale(blip, 0.4)
        SetBlipAsShortRange(blip, false)
        SetBlipDisplay(blip, 4)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("Corredor Ilegal")
        EndTextCommandSetBlipName(blip)

        policeRaceBlips[blipKey] = blip
    else
        local blip = policeRaceBlips[blipKey]
        if DoesBlipExist(blip) then
            SetBlipCoords(blip, data.x, data.y, data.z)
        end
    end
end)

RegisterNetEvent('races:removePoliceBlipsForRace', function(raceId)
    if not Config.Police.enabled or not policeRaceBlips then return end
    local raceIdStr = tostring(raceId)
    local prefix = raceIdStr .. "_"
    local toRemove = {}
    for blipKey, blip in pairs(policeRaceBlips) do
        local keyStr = tostring(blipKey)
        if string.sub(keyStr, 1, #prefix) == prefix then
            toRemove[blipKey] = blip
        end
    end
    for blipKey, blip in pairs(toRemove) do
        if blip and DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
        policeRaceBlips[blipKey] = nil
    end
end)

-- ============================================
-- THREAD PRINCIPAL DA CORRIDA
-- ============================================

CreateThread(function()
    local wasInVehicle = false
    local lastRaceStartTime = 0
    
    while true do
        local waitTime = 500
        
        if isInRace and currentRace and currentRace.id and raceStartTime > 0 and #raceCheckpoints > 0 then
            waitTime = 0
            
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            local vehicle = GetVehiclePedIsIn(ped, false)
            local inVehicle = vehicle and vehicle ~= 0
            
            if raceStartTime ~= lastRaceStartTime then
                lastRaceStartTime = raceStartTime
                wasInVehicle = inVehicle
            end
            
            if wasInVehicle and not inVehicle then
                if not wasEliminatedByExplosion and not isEliminating then
                    if currentRace and currentRace.category == 'explosive' then
                        TriggerEvent('races:explosiveVehicleExit')
                    else
                        EliminatePlayer()
                    end
                end
            end
            
            wasInVehicle = inVehicle
            
            local hasStartCheckpoint = raceCheckpoints[1] and raceCheckpoints[1].index == 0
            local checkpointIndex = currentCheckpoint
            if hasStartCheckpoint then
                checkpointIndex = currentCheckpoint + 1
            end
            
            if checkpointIndex < 1 then checkpointIndex = 1 end
            if checkpointIndex > #raceCheckpoints then checkpointIndex = #raceCheckpoints end
            
            local checkpoint = raceCheckpoints[checkpointIndex]
            
            if checkpoint and checkpoint.x and checkpoint.y and checkpoint.z then
                local correctedZ = GetCorrectCheckpointZ(checkpoint.x, checkpoint.y, checkpoint.z, coords)
                
                local distance = #(coords - vector3(checkpoint.x, checkpoint.y, correctedZ))
                local checkpointDistance = checkpoint.Distance or 15.0
                
                local cpNumber = hasStartCheckpoint and (checkpointIndex - 1) or checkpointIndex
                
                if not raceCheckpointParticles[checkpointIndex] then
                    local particleId = drawParticle(checkpoint.x, checkpoint.y, correctedZ, 'scr_agencyheistb', 'scr_agency3b_blding_smoke', 0.8, 0.337, 0.769, 0.949, 1.0)
                    if particleId then
                        raceCheckpointParticles[checkpointIndex] = particleId
                    end
                end
                
                local nextIndex = checkpointIndex + 1
                if nextIndex <= #raceCheckpoints then
                    local nextCheckpoint = raceCheckpoints[nextIndex]
                    if nextCheckpoint and not raceCheckpointParticles[nextIndex] then
                        local nextCorrectedZ = GetCorrectCheckpointZ(nextCheckpoint.x, nextCheckpoint.y, nextCheckpoint.z, coords)
                        local nextParticleId = drawParticle(nextCheckpoint.x, nextCheckpoint.y, nextCorrectedZ, 'scr_agencyheistb', 'scr_agency3b_blding_smoke', 0.8, 0.337, 0.769, 0.949, 1.0)
                        if nextParticleId then
                            raceCheckpointParticles[nextIndex] = nextParticleId
                        end
                    end
                end

                UpdateRaceWaypointDUI(checkpoint, distance, cpNumber)

                DrawText3D(checkpoint.x, checkpoint.y, correctedZ + 4.0, "CP " .. cpNumber, 1.2)
                

                if distance < checkpointDistance and lastCheckpointPassed ~= checkpointIndex then
                    lastCheckpointPassed = checkpointIndex
                    checkpointsPassed = checkpointsPassed + 1
                    if raceCheckpointParticles[checkpointIndex] then
                        StopParticleFxLooped(raceCheckpointParticles[checkpointIndex], false)
                        raceCheckpointParticles[checkpointIndex] = nil
                    end
                    
                    PlaySoundFrontend(-1, "CHECKPOINT_NORMAL", "HUD_MINI_GAME_SOUNDSET", 1)
                    
                    local totalRealCheckpoints = hasStartCheckpoint and (#raceCheckpoints - 1) or #raceCheckpoints
                    
                    if currentCheckpoint < totalRealCheckpoints then
                        if raceCheckpointBlips[checkpointIndex] and DoesBlipExist(raceCheckpointBlips[checkpointIndex]) then
                            SetBlipColour(raceCheckpointBlips[checkpointIndex], Config.CheckpointBlipColors.passed)
                            SetBlipRoute(raceCheckpointBlips[checkpointIndex], false)
                        end
                        
                        currentCheckpoint = currentCheckpoint + 1
                        
                        UpdateCheckpointBlips()
                    else
                        if currentLap < raceLaps then
                            local lapTime = GetGameTimer() - raceStartTime
                            if not bestLapTime or lapTime < bestLapTime then
                                bestLapTime = lapTime
                            end
                            
                            currentLap = currentLap + 1
                            currentCheckpoint = 1
                            checkpointsPassed = 0
                            lastCheckpointPassed = -1
                            
                            RemoveRaceCheckpointParticles()
                            RemoveRaceCheckpointBlips()
                            raceCheckpointParticles = {}
                            raceCheckpointBlips = {}
                            
                            local hasStartCheckpoint = raceCheckpoints[1] and raceCheckpoints[1].index == 0
                            for i = 1, #raceCheckpoints do
                                local checkpoint = raceCheckpoints[i]
                                if checkpoint and checkpoint.x and checkpoint.y and checkpoint.z then
                                    if not (i == 1 and hasStartCheckpoint) then
                                        local particleId = drawParticle(checkpoint.x, checkpoint.y, checkpoint.z, 'scr_agencyheistb', 'scr_agency3b_blding_smoke', 0.5, 0.337, 0.769, 0.949, 1.0)
                                        if particleId then
                                            raceCheckpointParticles[i] = particleId
                                        end
                                    end
                                end
                            end
                            
                            UpdateCheckpointBlips()

                            TriggerEvent('Notify', 'success', 'Volta ' .. currentLap .. ' de ' .. raceLaps .. '!', 3000)
                        else
                            if isInRace and currentRace then
                                FinishRace()
                            end
                        end
                    end
                    
                    if currentRace and currentRace.id then
                        lib.callback.await('races:passCheckpoint', false, {
                            raceId = currentRace.id,
                            checkpoint = currentCheckpoint,
                            lap = currentLap
                        })
                    end
                end
            end
        else
            wasInVehicle = false
            lastRaceStartTime = 0
            
            if #raceCheckpointBlips > 0 then
                RemoveRaceCheckpointBlips()
                raceCheckpointBlips = {}
                currentWaypointCheckpoint = nil
            end
        end
        
        Wait(waitTime)
    end
end)

-- ============================================
-- INIT RACE CIRCUIT
-- ============================================

function InitRaceCircuit()
    if not currentRace or not currentRace.id or #raceCheckpoints == 0 then
        return
    end
    
    RemoveRaceCheckpointParticles()
    RemoveRaceCheckpointBlips()
    
    local hasStartCheckpoint = raceCheckpoints[1] and raceCheckpoints[1].index == 0
    local startOffset = hasStartCheckpoint and 1 or 0
    
    for i = 1, #raceCheckpoints do
        local checkpoint = raceCheckpoints[i]
        if checkpoint and checkpoint.x and checkpoint.y and checkpoint.z then
            if not (i == 1 and hasStartCheckpoint) then
                local cpNumber = i - startOffset
                local isCurrent = (cpNumber == 1)
                local isNext = (cpNumber == 2)

                if cpNumber <= 4 then
                    local blip = AddBlipForCoord(checkpoint.x, checkpoint.y, checkpoint.z)
                    
                    SetBlipSprite(blip, 1)
                    SetBlipScale(blip, 0.85)
                    SetBlipAsShortRange(blip, false)
                    SetBlipDisplay(blip, 4)
                    ShowNumberOnBlip(blip, cpNumber)
                    
                    if isCurrent then
                        SetBlipColour(blip, Config.CheckpointBlipColors.current)
                        SetBlipRoute(blip, true)
                    elseif isNext then
                        SetBlipColour(blip, Config.CheckpointBlipColors.next)
                        SetBlipRoute(blip, false)
                    else
                        SetBlipColour(blip, Config.CheckpointBlipColors.future)
                        SetBlipRoute(blip, false)
                    end
                    
                    raceCheckpointBlips[i] = blip
                end
            end
        end
    end
    
    local firstCheckpointIndex = hasStartCheckpoint and 2 or 1
    if raceCheckpointBlips[firstCheckpointIndex] then
        SetBlipRoute(raceCheckpointBlips[firstCheckpointIndex], true)
    end
    
    if firstCheckpointIndex <= #raceCheckpoints then
        local firstCheckpoint = raceCheckpoints[firstCheckpointIndex]
        if firstCheckpoint then
            local ped = PlayerPedId()
            local playerCoords = GetEntityCoords(ped)
            local distance = #(playerCoords - vector3(firstCheckpoint.x, firstCheckpoint.y, firstCheckpoint.z))
            UpdateRaceWaypointDUI(firstCheckpoint, distance, 1)
        end
    end
end

-- ============================================
-- START RACE
-- ============================================

function StartRace(raceData)
    if not raceData or not raceData.id then
        return
    end
    
    RemoveRaceCheckpointParticles()
    RemoveRaceCheckpointBlips()
    RemoveRaceBlip()
    RemoveRaceWaypointDUI()
    
    Wait(100)
    
    raceCheckpoints = {}
    currentCheckpoint = 1
    currentLap = 1
    checkpointsPassed = 0
    bestLapTime = nil
    lastCheckpointPassed = -1
    currentWaypointCheckpoint = nil
    raceCheckpointParticles = {}
    raceCheckpointBlips = {}
    
    currentRace = {
        id = raceData.id,
        name = raceData.name,
        category = raceData.category,
        laps = raceData.laps or 1,
        timeLimit = tonumber(raceData.timeLimit) or tonumber(raceData.time_limit) or nil
    }
    
    isInRace = true
    raceLaps = currentRace.laps
    
    SetRaceWaypointColor()

    if currentRace.category ~= 'training' and Config.Police.enabled then
        TriggerServerEvent('races:notifyPoliceIllegalRace', {
            raceId = currentRace.id,
            raceName = currentRace.name,
            category = currentRace.category
        })
    end

    if raceData.checkpoints then
        if type(raceData.checkpoints) == "string" then
            local success, decoded = pcall(json.decode, raceData.checkpoints)
            if success and decoded then
                for i, cp in ipairs(decoded) do
                    if cp and cp.x and cp.y and cp.z then
                        raceCheckpoints[i] = {
                            x = cp.x,
                            y = cp.y,
                            z = cp.z,
                            index = cp.index or i,
                            Distance = cp.Distance or 15.0
                        }
                    end
                end
            end
        elseif type(raceData.checkpoints) == "table" then
            for i, cp in ipairs(raceData.checkpoints) do
                if cp and cp.x and cp.y and cp.z then
                    raceCheckpoints[i] = {
                        x = cp.x,
                        y = cp.y,
                        z = cp.z,
                        index = cp.index or i,
                        Distance = cp.Distance or 15.0
                    }
                end
            end
        end
    end
    
    if #raceCheckpoints > 0 then
        Wait(50)
        InitRaceCircuit()
        
        local totalRealCheckpoints = #raceCheckpoints
        if raceCheckpoints[1] and raceCheckpoints[1].index == 0 then
            totalRealCheckpoints = totalRealCheckpoints - 1
        end
        
        SendNUIMessage({action = "showRaceScoreboard", raceData = {totalCheckpoints = totalRealCheckpoints, totalLaps = raceLaps}})
        
        top3Data = {}
        lastServerPositionRequest = 0
        
        if not scoreboardThread then
            scoreboardThread = CreateThread(function()

                local totalRealCheckpoints = #raceCheckpoints
                if raceCheckpoints[1] and raceCheckpoints[1].index == 0 then
                    totalRealCheckpoints = totalRealCheckpoints - 1
                end
                
                while isInRace do
                    local currentTime = 0
                    local isTimeAttack = currentRace and (currentRace.category == 'time_attack' or currentRace.category == 'explosive')
                    
                    if raceStartTime > 0 then
                        local gameTimer = GetGameTimer()
                        if isTimeAttack then
                            local timeLimitValue = tonumber(currentRace.timeLimit) or tonumber(currentRace.time_limit) or nil
                            
                            if timeLimitValue and timeLimitValue > 0 then
                                local elapsedTime = (gameTimer - raceStartTime) / 1000
                                local remainingTime = timeLimitValue - elapsedTime
                                currentTime = math.max(0, remainingTime)
                            else
                                currentTime = (gameTimer - raceStartTime) / 1000
                                currentTime = math.max(0, currentTime)
                            end
                        else
                            currentTime = (gameTimer - raceStartTime) / 1000
                            currentTime = math.max(0, currentTime)
                        end
                    else
                        Wait(100)
                    end
                    
                    SendNUIMessage({action = "updateRaceScoreboard", data = {currentTime = currentTime, checkpointsPassed = checkpointsPassed, totalCheckpoints = totalRealCheckpoints, position = racePosition, totalPlayers = totalPlayers, bestLapTime = bestLapTime and (bestLapTime / 1000) or nil, currentLap = currentLap, totalLaps = raceLaps, isTimeAttack = isTimeAttack, timeLimit = isTimeAttack and (tonumber(currentRace.timeLimit) or nil) or nil}})
                    Wait(50) 
                end
                scoreboardThread = nil  
            end)
        end
    end
end

function FinishRace()
    if RaceStateManager.isFinishing then
        return
    end
    
    if not isInRace or not currentRace then
        return
    end
    
    RaceStateManager:SetFinishing(true)
    
    local finishTime = 0
    if raceStartTime and raceStartTime > 0 then
        finishTime = GetGameTimer() - raceStartTime
    end
    
    if currentRace and currentRace.id then
        local success, result = pcall(function()
            return lib.callback.await('races:finishRace', false, {
                raceId = currentRace.id,
                time = finishTime,
                position = racePosition
            })
        end)
    end
    
    ResetRace()
    
    if finishTime > 0 then
        TriggerEvent('Notify', 'success', 'Corrida finalizada! Tempo: ' .. math.floor(finishTime / 1000) .. 's', 5000)
    else
        TriggerEvent('Notify', 'success', 'Corrida finalizada!', 5000)
    end
    
    CreateThread(function()
        Wait(500)
        RaceStateManager:SetFinishing(false)
    end)
end

function EliminatePlayer(reason, eliminationReason)
    if isEliminating then
        return
    end
    
    if RaceStateManager.isResetting or RaceStateManager.isFinishing then
        return
    end
    
    isEliminating = true
    
    if not isInRace or not currentRace then
        isEliminating = false
        if not RaceStateManager.isResetting then
            ResetRace()
        end
        return
    end

    PlaySoundFrontend(-1, "CHECKPOINT_MISSED", "HUD_MINI_GAME_SOUNDSET", 1)
    Wait(100)
    PlaySoundFrontend(-1, "CHECKPOINT_MISSED", "HUD_MINI_GAME_SOUNDSET", 1)
    
    local finishTime = 0
    if raceStartTime and raceStartTime > 0 then
        finishTime = GetGameTimer() - raceStartTime
    end
    
    local raceId = currentRace and currentRace.id or nil
    
    if raceId then
        local success, result = pcall(function()
            return lib.callback.await('races:eliminatePlayer', false, {
                raceId = raceId,
                time = finishTime,
                position = racePosition,
                eliminationReason = eliminationReason or 'vehicle_exit'
            })
        end)
    end
    
    if not RaceStateManager.isResetting then
        ResetRace()
    end
    
    isEliminating = false
    
    local message = reason or 'Você foi eliminado!'
    TriggerEvent('Notify', 'negado', message, 5000)
end

RegisterNetEvent('races:eliminateByTime', function()
    EliminatePlayer('Você foi eliminado!', 'time_expired')
end)

RegisterNetEvent('races:eliminateByExplosion', function()
    wasEliminatedByExplosion = true
    EliminatePlayer('Você foi eliminado!', 'explosion')
end)

-- ============================================
-- CLEANUP RACE RESOURCES
-- ============================================

function CleanupRaceResources(forceCleanup)
    if RaceStateManager.cleanupInProgress and not forceCleanup then
        return
    end
    
    RaceStateManager:SetCleanupInProgress(true)
    
    if scoreboardThread then
        Wait(100)
        scoreboardThread = nil
    end
    
    if cameraThread then
        cameraThread = nil
    end
    
    Wait(50)    
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    if vehicle and vehicle ~= 0 and DoesEntityExist(vehicle) then
        UnfreezeVehicleWithRetry(vehicle, 5)
    end
    
    Wait(50)
    
    pcall(function()
        DestroyRaceCamera()
    end)
    
    pcall(function()
        RemoveFlagNPC()
    end)
    
    Wait(50)
    
    CleanupAllRaceBlips()
    
    if currentRace and currentRace.id and policeRaceBlips then
        local raceId = tonumber(currentRace.id)
        if raceId then
            local raceIdStr = tostring(raceId)
            for blipKey, blip in pairs(policeRaceBlips) do
                local keyStr = tostring(blipKey)
                if string.find(keyStr, raceIdStr .. "_", 1, true) == 1 then
                    if DoesBlipExist(blip) then
                        RemoveBlip(blip)
                    end
                    policeRaceBlips[blipKey] = nil
                end
            end
        end
    end
    
    Wait(50)
    
    pcall(function()
        RemoveRaceCheckpointParticles()
    end)
    
    Wait(50)
    
    pcall(function()
        RemoveRaceWaypointDUI()
    end)
    
    Wait(50)
    
    RestoreOriginalWaypointColor()
    
    TriggerEvent("hud:Active", true)
    DisplayRadar(true)
        
    countdownStarted = false
    isWaitingForRace = false
    isInitializingRace = false
    
    SendNUIMessage({action = "hideRaceScoreboard"})
    SendNUIMessage({action = "hideRacePositions"})
    SendNUIMessage({action = "hideRaceWaiting"})
    
    raceCheckpoints = {}
    raceCheckpointParticles = {}
    raceCheckpointBlips = {}
    currentCheckpoint = 1
    raceStartTime = 0
    raceLaps = 1
    currentLap = 1
    checkpointsPassed = 0
    bestLapTime = nil
    racePosition = 1
    totalPlayers = 1
    raceStartPosition = nil
    raceStartPositions = {}
    lastCheckpointPassed = -1
    currentWaypointCheckpoint = nil
    top3Data = {}
    wasEliminatedByExplosion = false
    
    currentRace = nil
    
    Wait(50)
    
    RaceStateManager:SetCleanupInProgress(false)
end

function ResetRace(forceReset)
    if not RaceStateManager:CanReset() and not forceReset then
        return
    end
    
    RaceStateManager:SetResetting(true)
    
    local wasInRace = isInRace
    isInRace = false
    
    TriggerEvent('races:stopRaceType')
    StopGridGhostMode()
    
    CleanupRaceResources(forceReset)
    
    CreateThread(function()
        Wait(50)
        SendNUIMessage({action = "hideRaceScoreboard"})
        SendNUIMessage({action = "hideRacePositions"})
        SendNUIMessage({action = "hideRaceWaiting"})
        
        Wait(100)
        SendNUIMessage({action = "hideRaceScoreboard"})
        SendNUIMessage({action = "hideRacePositions"})
        SendNUIMessage({action = "hideRaceWaiting"})
        
        Wait(100)
        SendNUIMessage({action = "hideRaceScoreboard"})
        
        Wait(100)
        RaceStateManager:SetResetting(false)
        RaceStateManager:Reset()
    end)
end

function DrawText3D(x, y, z, text, scale)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    local camCoords = GetGameplayCamCoord()
    local distance = #(camCoords - vector3(x, y, z))
    
    local scale = (1 / distance) * 2
    local fov = (1 / GetGameplayCamFov()) * 100
    scale = scale * fov * (scale or 0.5)
    
    if onScreen then
        SetTextScale(0.0 * scale, 0.35 * scale)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextDropshadow(0, 0, 0, 0, 255)
        SetTextEdge(2, 0, 0, 0, 150)
        SetTextDropShadow()
        SetTextOutline()
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end

-- ============================================
-- EVENTS
-- ============================================

RegisterNetEvent('races:raceCreated', function(raceData)
    if not raceData or not raceData.id then
        return
    end
    
    local raceId = tostring(raceData.id)
    
    local startPos = raceData.startPosition or raceData.start_position
    
    if startPos and type(startPos) == "string" then
        local success, decoded = pcall(json.decode, startPos)
        if success then
            startPos = decoded
        else
            startPos = nil
        end
    end
    
    if not startPos or not startPos.x or not startPos.y or not startPos.z then
        return
    end
    
    local status = raceData.status or 'waiting'
    
    if not activeRaces[raceId] then
        activeRaces[raceId] = {}
    end
    
    local positionChanged = false
    if activeRaces[raceId].startPosition then
        local oldPos = activeRaces[raceId].startPosition
        if oldPos.x ~= startPos.x or oldPos.y ~= startPos.y or oldPos.z ~= startPos.z then
            positionChanged = true
        end
    else
        positionChanged = true
    end
    
    activeRaces[raceId].race = raceData
    activeRaces[raceId].startPosition = startPos
    
    local needsNewBlip = positionChanged or not activeRaces[raceId].blip or not DoesBlipExist(activeRaces[raceId].blip)
    
    if needsNewBlip then
        if activeRaces[raceId].blip then
            SafeRemoveBlip(activeRaces[raceId].blip)
            activeRaces[raceId].blip = nil
        end
        
        Wait(0)
        
        local blip = CreateRaceBlip(startPos, raceData.name or "Corrida", status, raceId, raceData.category)
        if blip and DoesBlipExist(blip) then
            activeRaces[raceId].blip = blip
        else
            Wait(100)
            blip = CreateRaceBlip(startPos, raceData.name or "Corrida", status, raceId, raceData.category)
            if blip and DoesBlipExist(blip) then
                activeRaces[raceId].blip = blip
            end
        end
    end
    
    if not isInRace and currentRace and tostring(currentRace.id) == raceId then
        raceStartPosition = startPos
        currentRace = raceData
    end
    
    if not isInRace and not currentRace then
        raceStartPosition = startPos
        currentRace = raceData
    end
end)

RegisterNetEvent('races:raceStatusChanged', function(raceId, status)
    local raceIdStr = tostring(raceId)
    
    if not raceId or not status then
        return
    end
    
    if status == 'finished' or status == 'cancelled' then
        if policeRaceBlips then
            local raceIdStr = tostring(raceId)
            for blipKey, blip in pairs(policeRaceBlips) do
                local keyStr = tostring(blipKey)
                if string.find(keyStr, raceIdStr .. "_", 1, true) == 1 then
                    if DoesBlipExist(blip) then
                        RemoveBlip(blip)
                    end
                    policeRaceBlips[blipKey] = nil
                end
            end
        end
    end
    
    if activeRaces[raceIdStr] then
        activeRaces[raceIdStr].race.status = status
    end
    
    if currentRace and tostring(currentRace.id) == raceIdStr then
        if status == 'finished' then
            if not isInRace then
                RemoveRaceBlip()
                raceStartPosition = nil
                currentRace = nil
            end
        else
            currentRace.status = status
        end
    end
end)

RegisterNetEvent('races:raceDeleted', function(raceId)
    local raceIdStr = tostring(raceId)
    
    if activeRaces[raceIdStr] then
        if activeRaces[raceIdStr].blip and DoesBlipExist(activeRaces[raceIdStr].blip) then
            RemoveBlip(activeRaces[raceIdStr].blip)
            activeRaces[raceIdStr].blip = nil
        end
        activeRaces[raceIdStr] = nil
        
        if currentRace and tostring(currentRace.id) == raceIdStr then
            RemoveRaceBlip()
            raceStartPosition = nil
            currentRace = nil
        end
    end
end)

RegisterNetEvent('races:raceJoined', function(raceData, assignedStartPosition, isGrid1)
    if not raceData or not raceData.id then
        return
    end
    
    if isInRace and currentRace and tostring(currentRace.id) ~= tostring(raceData.id) then
        RemoveRaceCheckpointParticles()
        RemoveRaceCheckpointBlips()
    end
    
    currentRace = raceData
    isWaitingForRace = true
    countdownStarted = false
    
    StartGridGhostMode()
    
    raceStartPosition = nil
    
    if assignedStartPosition then
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)
        
        isGrid1 = isGrid1 or false
        
        if vehicle and vehicle ~= 0 then
            SetEntityCoords(vehicle, assignedStartPosition.x, assignedStartPosition.y, assignedStartPosition.z, false, false, false, true)
            if assignedStartPosition.heading then
                SetEntityHeading(vehicle, assignedStartPosition.heading)
            end
            FreezeEntityPosition(vehicle, true)
            SetVehicleEngineOn(vehicle, false, true, false)
            
            Wait(200)
            
            CreateRaceCamera(isGrid1)
            
            Wait(300)
            
            if IsScreenFadedOut() then
                DoScreenFadeIn(800)
            end
        else
            SetEntityCoords(ped, assignedStartPosition.x, assignedStartPosition.y, assignedStartPosition.z, false, false, false, true)
            if assignedStartPosition.heading then
                SetEntityHeading(ped, assignedStartPosition.heading)
            end
            
            Wait(200)
            if IsScreenFadedOut() then
                DoScreenFadeIn(800)
            end
        end
    end
    
end)

RegisterNetEvent('races:raceUpdated', function(raceData)
    if not raceData or not raceData.id then
        return
    end
    
    if currentRace and tostring(currentRace.id) == tostring(raceData.id) then
        currentRace.name = raceData.name
        currentRace.category = raceData.category
        currentRace.maxPlayers = raceData.maxPlayers
        currentRace.laps = raceData.laps
        currentRace.rewardAmount = raceData.rewardAmount
        currentRace.rewardType = raceData.rewardType
        
        if isInRace then
            raceLaps = raceData.laps or 1
        end
    end
end)

local countdownNumber = nil
local countdownVisible = false

RegisterNetEvent('races:raceCountdown', function(number)
    countdownNumber = number
    countdownVisible = true
    isWaitingForRace = false 
    
    if number == 3 then
        countdownStarted = true
        DestroyRaceCamera()
        StopGridGhostMode()
    end
    
    SendNUIMessage({action = "hideRaceWaiting"})
    
    TriggerEvent("hud:Active", true)
    DisplayRadar(true)
    
    if number > 0 then
        PlaySoundFrontend(-1, "CHECKPOINT_NORMAL", "HUD_MINI_GAME_SOUNDSET", 1)
    else
        PlaySoundFrontend(-1, "CHECKPOINT_PERFECT", "HUD_MINI_GAME_SOUNDSET", 1)
        CreateThread(function()
            Wait(1000)
            countdownVisible = false
            countdownNumber = nil
        end)
    end
end)

CreateThread(function()
    while true do
        local waitTime = 500
        
        if countdownVisible and countdownNumber ~= nil then
            waitTime = 0
            
            local x = 0.5
            local y = 0.3
            
            if countdownNumber > 0 then
                SetTextScale(5.0, 5.0)
                SetTextFont(4)
                SetTextProportional(1)
                SetTextColour(255, 255, 255, 255)
                SetTextDropshadow(0, 0, 0, 0, 255)
                SetTextEdge(2, 0, 0, 0, 150)
                SetTextDropShadow()
                SetTextOutline()
                SetTextEntry("STRING")
                SetTextCentre(true)
                AddTextComponentString(tostring(countdownNumber))
                DrawText(x, y)
            else
                SetTextScale(4.5, 4.5)
                SetTextFont(4)
                SetTextProportional(1)
                SetTextColour(255, 255, 255, 255)
                SetTextDropshadow(0, 0, 0, 0, 255)
                SetTextEdge(2, 0, 0, 0, 150)
                SetTextDropShadow()
                SetTextOutline()
                SetTextEntry("STRING")
                SetTextCentre(true)
                AddTextComponentString("GO!")
                DrawText(x, y)
            end
        end
        
        Wait(waitTime)
    end
end)

RegisterNUICallback('playCountdownSound', function(data, cb)
    local number = data.number or 0
    
    if number > 0 then
        PlaySoundFrontend(-1, "CHECKPOINT_NORMAL", "HUD_MINI_GAME_SOUNDSET", 1)
    else
        PlaySoundFrontend(-1, "CHECKPOINT_PERFECT", "HUD_MINI_GAME_SOUNDSET", 1)
    end
    
    cb('ok')
end)

RegisterNetEvent('races:raceActive', function(raceData, startTimestamp, participantSources)
    if not raceData or not raceData.id then
        return
    end

    StopGridGhostMode()

    if currentRace and currentRace.id == raceData.id then
        if raceData.timeLimit or raceData.time_limit then
            currentRace.timeLimit = tonumber(raceData.timeLimit) or tonumber(raceData.time_limit) or nil
        end
    elseif not currentRace then
        currentRace = {
            id = raceData.id,
            name = raceData.name,
            category = raceData.category,
            laps = raceData.laps or 1,
            timeLimit = tonumber(raceData.timeLimit) or tonumber(raceData.time_limit) or nil
        }
    end

    RemoveRaceCheckpointParticles()
    RemoveRaceCheckpointBlips()
    raceCheckpointParticles = {}
    raceCheckpointBlips = {}
    
    currentCheckpoint = 1
    lastCheckpointPassed = -1
    checkpointsPassed = 0
    currentWaypointCheckpoint = nil
    
    Wait(100)
    
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    
    DestroyRaceCamera()
    
    if vehicle and vehicle ~= 0 then
        FreezeEntityPosition(vehicle, false)
        SetVehicleEngineOn(vehicle, true, true, false)

        local vehicleCoords = GetEntityCoords(vehicle)
        CreateThread(function()
            local function LoadPtfxAsset(asset)
                RequestNamedPtfxAsset(asset)
                while not HasNamedPtfxAssetLoaded(asset) do
                    Wait(10)
                end
                return true
            end
            
            if LoadPtfxAsset("scr_indep_fireworks") then
                Wait(100)
                
                local explosive = 10
                local offsets = {
                    {x = 0.0, y = 0.0, z = 8.0},
                    {x = 3.0, y = 0.0, z = 10.0},
                    {x = -3.0, y = 0.0, z = 10.0},
                    {x = 0.0, y = 3.0, z = 10.0},
                    {x = 0.0, y = -3.0, z = 10.0},
                    {x = 4.0, y = 4.0, z = 12.0},
                    {x = -4.0, y = -4.0, z = 12.0},
                }
                
                repeat
                    Wait(200)
                    explosive = explosive - 1
                    
                    local offset = offsets[(explosive % #offsets) + 1]
                    local _, groundZ = GetGroundZFor_3dCoord(vehicleCoords.x + offset.x, vehicleCoords.y + offset.y, vehicleCoords.z + 100.0, 0)
                    local finalZ = (groundZ or vehicleCoords.z) + offset.z
                    
                    UseParticleFxAssetNextCall("scr_indep_fireworks")
                    StartParticleFxNonLoopedAtCoord("scr_indep_firework_trailburst", vehicleCoords.x + offset.x, vehicleCoords.y + offset.y, finalZ, 0.0, 0.0, 0.0, 2.5, false, false, false)
                until explosive <= 0
            end
        end)
    end
    
    SendNUIMessage({action = "hideRaceWaiting"})
    
    raceStartTime = GetGameTimer()
    
        StartRace(raceData)
    
    Wait(150)
    
    isInitializingRace = false
    
    Wait(100)
    if isInRace and raceStartTime > 0 and currentRace then
        local gameTimer = GetGameTimer()
        local isTimeAttack = currentRace.category == 'time_attack' or currentRace.category == 'explosive'
        local currentTime = 0

        local totalRealCheckpoints = #raceCheckpoints
        if raceCheckpoints[1] and raceCheckpoints[1].index == 0 then
            totalRealCheckpoints = totalRealCheckpoints - 1
        end
        
        if isTimeAttack then
            local timeLimitValue = tonumber(currentRace.timeLimit) or tonumber(currentRace.time_limit) or nil
            
            if timeLimitValue and timeLimitValue > 0 then
                local elapsedTime = (gameTimer - raceStartTime) / 1000
                local remainingTime = timeLimitValue - elapsedTime
                currentTime = math.max(0, remainingTime)
            else
                currentTime = (gameTimer - raceStartTime) / 1000
                currentTime = math.max(0, currentTime)
            end
        else
            currentTime = (gameTimer - raceStartTime) / 1000
            currentTime = math.max(0, currentTime)
        end
        
        SendNUIMessage({action = "updateRaceScoreboard",data = {currentTime = currentTime, checkpointsPassed = checkpointsPassed, totalCheckpoints = totalRealCheckpoints, position = racePosition, totalPlayers = totalPlayers, bestLapTime = bestLapTime and (bestLapTime / 1000) or nil, currentLap = currentLap, totalLaps = raceLaps, isTimeAttack = isTimeAttack, timeLimit = isTimeAttack and (tonumber(currentRace.timeLimit) or nil) or nil}})
    end
end)

RegisterNetEvent('races:raceWaiting', function(timeLeft, playersCount, maxPlayers)
    countdownStarted = false 
    isWaitingForRace = true
    TriggerEvent("hud:Active", false)
    DisplayRadar(false)
    
    StartGridGhostMode()
    
    SendNUIMessage({action = "showRaceWaiting",timeLeft = timeLeft,playersCount = playersCount,maxPlayers = maxPlayers,canLeave = true})
    
    CreateThread(function()
        local timeout = (Config.WaitingTime + 10) * 1000
        local startTime = GetGameTimer()
        
        while isWaitingForRace and not countdownStarted do
            Wait(1000)
            
            if GetGameTimer() - startTime > timeout then
                ResetRace(true)
                TriggerEvent('Notify', 'negado', 'Tempo limite de espera excedido!', 5000)
                break
            end
        end
    end)
end)

CreateThread(function()
    while true do
        local waitTime = 500
        
        if isWaitingForRace and currentRace and not countdownStarted then
            waitTime = 1
            
            if IsControlJustPressed(0, 38) then 
                LeaveRace()
            end
        end
        
        Wait(waitTime)
    end
end)

CreateThread(function()
    local wasInVehicle = false
    local lastVehicle = nil
    
    while true do
        local waitTime = 500
        
        if isWaitingForRace and currentRace and not countdownStarted then
            waitTime = 100
            
            local ped = PlayerPedId()
            local vehicle = GetVehiclePedIsIn(ped, false)
            local inVehicle = vehicle and vehicle ~= 0
            
            if inVehicle then
                lastVehicle = vehicle
            end
            
            if wasInVehicle and not inVehicle then
                if currentRace and currentRace.id then
                    PlaySoundFrontend(-1, "ERROR", "HUD_FRONTEND_DEFAULT_SOUNDSET", 1)
                    
                    if lastVehicle and lastVehicle ~= 0 and DoesEntityExist(lastVehicle) then
                        UnfreezeVehicleWithRetry(lastVehicle, 3)
                    end
                    
                    local success, result = pcall(function()
                        return lib.callback.await('races:removeFromRaceOnVehicleExit', false, {raceId = currentRace.id})
                    end)
                    
                    if success and result and result.success then
                        TriggerEvent('Notify', 'negado', 'Você foi removido da corrida por sair do veículo!', 5000)
                        ResetRace(true)
                    end
                end
            end
            
            wasInVehicle = inVehicle
        else
            wasInVehicle = false
            lastVehicle = nil
        end
        
        Wait(waitTime)
    end
end)

function LeaveRace()
    if not RaceStateManager:CanLeave() then
        return
    end
    
    if not currentRace or not currentRace.id then
        return
    end
    
    local timeSinceJoin = GetGameTimer() - lastJoinTime
    if timeSinceJoin < JOIN_COOLDOWN then
        local remainingTime = math.ceil((JOIN_COOLDOWN - timeSinceJoin) / 1000)
        TriggerEvent('Notify', 'negado', 'Aguarde ' .. remainingTime .. 's para sair da corrida!', 2000)
        return
    end
    
    if countdownStarted then
        TriggerEvent('Notify', 'negado', 'Não é possível sair após o countdown começar!', 3000)
        return
    end
    
    if isInRace then
        TriggerEvent('Notify', 'negado', 'Não é possível sair durante a corrida!', 3000)
        return
    end
    
    local raceId = currentRace.id
    
    RaceStateManager:SetLeaving(true)
        
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    if vehicle and vehicle ~= 0 and DoesEntityExist(vehicle) then
        UnfreezeVehicleWithRetry(vehicle, 3)
    end
    
    local success, result = pcall(function()
        return lib.callback.await('races:leaveRace', false, {raceId = raceId})
    end)
    
    if success and result and result.success then
        TriggerEvent('Notify', 'success', 'Você saiu da corrida!', 3000)
        ResetRace(true)
    else
        local message = (success and result and result.message) or 'Erro ao sair da corrida'
        TriggerEvent('Notify', 'negado', message, 3000)
    end
    
    CreateThread(function()
        Wait(100)
        RaceStateManager:SetLeaving(false)
    end)
end

RegisterNetEvent('races:raceCancelled', function()
    ResetRace(true)
    TriggerEvent('Notify', 'important', 'Corrida cancelada!', 3000)
end)

RegisterNetEvent('races:forceResetRace', function()
    ResetRace(true)
end)

RegisterNetEvent('races:clearCheckpointParticles', function()
    RemoveRaceCheckpointParticles()
    RemoveRaceCheckpointBlips()
    raceCheckpointParticles = {}
    raceCheckpointBlips = {}
end)

RegisterNetEvent('races:forceResyncRaces', function(races)
    if not races then
        return
    end
    
    local receivedRaceIds = {}
    for _, race in ipairs(races) do
        if race and race.id then
            receivedRaceIds[tostring(race.id)] = true
        end
    end
    
    for raceId, raceInfo in pairs(activeRaces) do
        if not receivedRaceIds[raceId] then
            if raceInfo and raceInfo.blip then
                SafeRemoveBlip(raceInfo.blip)
            end
            activeRaces[raceId] = nil
        end
    end
    
    for _, race in ipairs(races) do
        if race and race.id then
            TriggerEvent('races:raceCreated', race)
        end
    end
end)

RegisterNetEvent('races:updateRacePosition', function(position, total, top3, top5)
    racePosition = position
    totalPlayers = total

    if top3 then
        top3Data = top3
        SendNUIMessage({action = "updateRaceTop3", top3 = top3})
    end
    
    if top5 and #top5 > 0 then
        local currentPlayer = nil
        local isInTop5 = false
        
        for _, player in ipairs(top5) do
            if player.position == racePosition then
                isInTop5 = true
                break
            end
        end
        
        if not isInTop5 and racePosition > 0 then
            local playerName = GetPlayerName(PlayerId())
            currentPlayer = {
                position = racePosition,
                name = playerName
            }
        end
        
        SendNUIMessage({
            action = "updateRacePositions",
            top5 = top5,
            currentPlayer = currentPlayer,
            totalPlayers = totalPlayers
        })
    end
end)

RegisterNetEvent('races:raceFinished', function(data)
    if data then
        local finishTime = 0
        if data.finishTime then
            finishTime = data.finishTime / 1000
        end
        
        SendNUIMessage({
            action = "showRaceFinish",
            finishTime = finishTime,
            position = data.position or 1,
            top3 = data.top3 or {},
            eliminated = data.eliminated or false,
            eliminationReason = data.eliminationReason or 'vehicle_exit'
        })
    end
end)

RegisterNetEvent('races:updateRaceScoreboard', function(data)
    SendNUIMessage({action = "updateRaceScoreboard",data = data})
end)

RegisterNetEvent('races:raceStartedNotification')
AddEventHandler('races:raceStartedNotification', function(data)
    if not data or not data.startPosition then return end
    
    if isInRace and currentRace and currentRace.id == data.raceId then
        return
    end
    
    TriggerEvent('Notify', 'importante', 'Uma corrida foi iniciada: ' .. (data.raceName or 'Corrida'), 5000)
    
    local blip = AddBlipForCoord(data.startPosition.x, data.startPosition.y, data.startPosition.z)
    SetBlipSprite(blip, 10)
    SetBlipColour(blip, 0)
    SetBlipScale(blip, 0.6)
    SetBlipAsShortRange(blip, false)
    SetBlipDisplay(blip, 4)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Corrida Iniciada")
    EndTextCommandSetBlipName(blip)
    
    SetTimeout((data.waitingTime or Config.WaitingTime) * 1000, function()
        if DoesBlipExist(blip) then
            RemoveBlip(blip)
        end
    end)
end)


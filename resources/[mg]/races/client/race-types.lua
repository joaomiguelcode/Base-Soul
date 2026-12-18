-- ============================================
-- RACE TYPES SYSTEM
-- ============================================

local activeRaceType = nil
local timeAttackThread = nil
local explosiveThread = nil
local ghostThread = nil
local timeLimit = nil
local isProcessingExplosiveExpired = false
local explosionCountdownActive = false
local gridGhostModeActive = false
local gridGhostThread = nil

-- ============================================
-- GHOST MODE 
-- ============================================

function EnumerateVehicles()
    return coroutine.wrap(function()
        local handle, vehicle = FindFirstVehicle()
        if not handle or handle == -1 then return end
        local enum = {handle = handle, destructor = EndFindVehicle}
        local next = true
        repeat
            coroutine.yield(vehicle)
            next, vehicle = FindNextVehicle(handle)
        until not next
        enum.destructor, enum.handle = nil, nil
        EndFindVehicle(handle)
    end)
end

function NearVehicles(radius)
    local vehicles = {}
    local ped = PlayerPedId()
    local myCoords = GetEntityCoords(ped)
    for vehicle in EnumerateVehicles() do
        if DoesEntityExist(vehicle) then
            local dtc = #(myCoords - GetEntityCoords(vehicle))
            if dtc <= (radius or 15.0) then
                table.insert(vehicles, vehicle)
            end
        end
    end
    return vehicles
end

function StartGhostMode(raceData, startTimestamp)
    local useGhost = raceData and (raceData.category == 'ghost' or (Config.AllRacesGhost == true))
    if not useGhost then
        StopRaceType()
        return
    end
    
    activeRaceType = 'ghost'
    
    if ghostThread then
        return
    end
    
    ghostThread = CreateThread(function()
        while activeRaceType == 'ghost' do
            local ped = PlayerPedId()
            
            if IsPedInAnyVehicle(ped, false) then
                local myVeh = GetVehiclePedIsIn(ped, false)

                if not IsEntityGhostedToLocalPlayer(ped) then
                    SetLocalPlayerAsGhost(true)
                end
                SetGhostedEntityAlpha(255) -- Opacidade total (sem efeito de transparência)
                if myVeh and DoesEntityExist(myVeh) then
                    local nearVehs = NearVehicles(15.0)
                    for _, vehicle in pairs(nearVehs) do
                        if vehicle ~= myVeh then
                            SetEntityNoCollisionEntity(myVeh, vehicle, true)
                            SetEntityNoCollisionEntity(vehicle, myVeh, true)
                        end
                    end
                end
            else
                if IsEntityGhostedToLocalPlayer(ped) then
                    SetLocalPlayerAsGhost(false)
                end
            end
            
            Wait(0)
        end
        
        local ped = PlayerPedId()
        if IsEntityGhostedToLocalPlayer(ped) then
            SetLocalPlayerAsGhost(false)
        end
        
        ghostThread = nil
    end)
end

function StopRaceType()
    local ped = PlayerPedId()

    local vehicle = GetVehiclePedIsIn(ped, true)
    if vehicle and DoesEntityExist(vehicle) then
        SetEntityAlpha(vehicle, 255, false)
    end
        
    if IsEntityGhostedToLocalPlayer(ped) then
        SetLocalPlayerAsGhost(false)
    end
    
    if timeAttackThread then
        timeAttackThread = nil
    end
    
    if explosiveThread then
        explosiveThread = nil
    end
    
    if ghostThread then
        ghostThread = nil
    end
    
    StopGridGhostMode()
    
    activeRaceType = nil
    timeLimit = nil
    isProcessingExplosiveExpired = false
    explosionCountdownActive = false
end

-- ============================================
-- GRID GHOST MODE 
-- ============================================

function StartGridGhostMode()
    if gridGhostModeActive then
        return
    end
    
    gridGhostModeActive = true
    
    if gridGhostThread then
        return
    end
    
    gridGhostThread = CreateThread(function()
        while gridGhostModeActive do
            local ped = PlayerPedId()
            
            if IsPedInAnyVehicle(ped, false) then
                local myVeh = GetVehiclePedIsIn(ped, false)
                
                if not IsEntityGhostedToLocalPlayer(ped) then
                    SetLocalPlayerAsGhost(true)
                end
                SetGhostedEntityAlpha(255) -- Opacidade total (sem efeito de transparência)
                
                if myVeh and DoesEntityExist(myVeh) then
                    local nearVehs = NearVehicles(15.0)
                    for _, vehicle in pairs(nearVehs) do
                        if vehicle ~= myVeh then
                            SetEntityNoCollisionEntity(myVeh, vehicle, true)
                            SetEntityNoCollisionEntity(vehicle, myVeh, true)
                        end
                    end
                end
            else
                if IsEntityGhostedToLocalPlayer(ped) then
                    SetLocalPlayerAsGhost(false)
                end
            end
            
            Wait(0)
        end
        
        local ped = PlayerPedId()
        if IsEntityGhostedToLocalPlayer(ped) then
            SetLocalPlayerAsGhost(false)
        end
        
        gridGhostThread = nil
    end)
end

function StopGridGhostMode()
    if not gridGhostModeActive then
        return
    end
    
    gridGhostModeActive = false
    
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, true)
    
    if vehicle and DoesEntityExist(vehicle) then
        SetEntityAlpha(vehicle, 255, false)
    end
    
    if IsEntityGhostedToLocalPlayer(ped) then
        SetLocalPlayerAsGhost(false)
    end
    
    if gridGhostThread then
        gridGhostThread = nil
    end
end

-- ============================================
-- TIME ATTACK 
-- ============================================

function StartTimeAttack(raceData, startTimestamp)
    if not raceData or raceData.category ~= 'time_attack' then
        StopRaceType()
        return
    end
    
    local newTimeLimit = tonumber(raceData.timeLimit) or tonumber(raceData.time_limit) or nil
    
    if not newTimeLimit or newTimeLimit <= 0 then
        StopRaceType()
        return
    end
    
    timeLimit = newTimeLimit
    activeRaceType = 'time_attack'
    
    if timeAttackThread then
        return
    end
    
    timeAttackThread = CreateThread(function()
        local waitCount = 0
        while (not raceStartTime or raceStartTime == 0) and waitCount < 100 do
            Wait(100)
            waitCount = waitCount + 1
        end
        
        if not raceStartTime or raceStartTime == 0 then
            timeAttackThread = nil
            activeRaceType = nil
            timeLimit = nil
            return
        end
        
        local actualStartTime = raceStartTime
        local actualTimeLimit = timeLimit
        
        if not actualStartTime or not actualTimeLimit or actualTimeLimit <= 0 then
            timeAttackThread = nil
            activeRaceType = nil
            return
        end
        
        while activeRaceType == 'time_attack' and timeLimit and actualStartTime do
            Wait(100)
            
            if not timeLimit or not actualTimeLimit or not actualStartTime then
                break
            end
            
            local currentTime = GetGameTimer()
            local elapsedTime = (currentTime - actualStartTime) / 1000
            
            local remainingTime = actualTimeLimit - elapsedTime
            
            if remainingTime <= 0 then
                TriggerEvent('races:timeAttackExpired')
                break
            end
        end
        
        timeAttackThread = nil
    end)
end

-- ============================================
-- EXPLOSIVE 
-- ============================================

function TriggerExplosionCountdown(reason)
    if explosionCountdownActive then
        return
    end
    
    explosionCountdownActive = true
    
    CreateThread(function()

        TriggerEvent('races:eliminateByExplosion')
        Wait(100)

        for i = 10, 1, -1 do
            PlaySoundFrontend(-1, "CHECKPOINT_MISSED", "HUD_MINI_GAME_SOUNDSET", 1)
            Wait(1000)
        end
 
        PlaySoundFrontend(-1, "CHECKPOINT_PERFECT", "HUD_MINI_GAME_SOUNDSET", 1)
        Wait(200)

        local ped = PlayerPedId()
        if ped and DoesEntityExist(ped) then
            local vehicle = GetVehiclePedIsIn(ped, true)
            
            if vehicle and vehicle ~= 0 and DoesEntityExist(vehicle) then
                local vehicleCoords = GetEntityCoords(vehicle)
                pcall(function()
                    AddExplosion(vehicleCoords.x, vehicleCoords.y, vehicleCoords.z, 1, 100.0, true, false, true)
                end)
            else
                local pedCoords = GetEntityCoords(ped)
                pcall(function()
                    AddExplosion(pedCoords.x, pedCoords.y, pedCoords.z, 1, 100.0, true, false, true)
                end)
            end
        end
        
        explosionCountdownActive = false
    end)
end

function StartExplosive(raceData, startTimestamp)
    if not raceData or raceData.category ~= 'explosive' then
        StopRaceType()
        return
    end
    
    local newTimeLimit = tonumber(raceData.timeLimit) or tonumber(raceData.time_limit) or nil
    
    if not newTimeLimit or newTimeLimit <= 0 then
        StopRaceType()
        return
    end
    
    timeLimit = newTimeLimit
    activeRaceType = 'explosive'
    
    if explosiveThread then
        return
    end
    
    explosiveThread = CreateThread(function()
        local waitCount = 0
        while (not raceStartTime or raceStartTime == 0) and waitCount < 100 do
            Wait(100)
            waitCount = waitCount + 1
        end
        
        if not raceStartTime or raceStartTime == 0 then
            explosiveThread = nil
            activeRaceType = nil
            timeLimit = nil
            return
        end
        
        local actualStartTime = raceStartTime
        local actualTimeLimit = timeLimit
        
        if not actualStartTime or not actualTimeLimit or actualTimeLimit <= 0 then
            explosiveThread = nil
            activeRaceType = nil
            return
        end
        
        while activeRaceType == 'explosive' and timeLimit and actualStartTime do
            Wait(100)
            
            if activeRaceType ~= 'explosive' or not timeLimit or not actualTimeLimit or not actualStartTime then
                break
            end
            
            local currentTime = GetGameTimer()
            local elapsedTime = (currentTime - actualStartTime) / 1000
            
            local remainingTime = actualTimeLimit - elapsedTime
            
            if remainingTime <= 0 then
                activeRaceType = nil
                
                CreateThread(function()
                    Wait(50)
                    TriggerExplosionCountdown('time_expired')
                end)
                
                break
            end
        end
        
        explosiveThread = nil
    end)
end

-- ============================================
-- EVENTS
-- ============================================

RegisterNetEvent('races:raceActive', function(raceData, startTimestamp, participantSources)
    if raceData and raceData.category == 'time_attack' then 
        StartTimeAttack(raceData, nil)
        if Config.AllRacesGhost == true then StartGhostMode(raceData, nil) end
    elseif raceData and raceData.category == 'explosive' then
        StartExplosive(raceData, nil)
        if Config.AllRacesGhost == true then StartGhostMode(raceData, nil) end
    elseif raceData and (raceData.category == 'ghost' or (Config.AllRacesGhost == true)) then
        StartGhostMode(raceData, nil)
    else
        if Config.AllRacesGhost == true and raceData then
            StartGhostMode(raceData, nil)
        elseif activeRaceType == 'time_attack' or activeRaceType == 'explosive' or activeRaceType == 'ghost' then
            StopRaceType()
        end
    end
end)

RegisterNetEvent('races:timeAttackExpired', function()
    if activeRaceType == 'time_attack' then
        activeRaceType = nil
        TriggerEvent('races:eliminateByTime')
    end
end)

RegisterNetEvent('races:explosiveExpired', function()
    if isProcessingExplosiveExpired then
        return
    end
    
    if activeRaceType == 'explosive' then
        isProcessingExplosiveExpired = true
        activeRaceType = nil
        
        CreateThread(function()
            TriggerEvent('races:clearCheckpointParticles')
            Wait(50)
            TriggerEvent('races:eliminateByExplosion')
            Wait(100)
            isProcessingExplosiveExpired = false
        end)
    else
        isProcessingExplosiveExpired = false
    end
end)

RegisterNetEvent('races:explosiveVehicleExit', function()
    if explosionCountdownActive then
        return
    end
    
    if activeRaceType == 'explosive' then
        activeRaceType = nil
        TriggerExplosionCountdown('vehicle_exit')
    end
end)

RegisterNetEvent('races:raceFinished', function(data)
    StopRaceType()
end)

RegisterNetEvent('races:raceCancelled', function()
    StopRaceType()
end)

RegisterNetEvent('races:stopRaceType', function()
    StopRaceType()
end)
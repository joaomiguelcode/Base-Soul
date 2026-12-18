-- ============================================
-- RACE CREATION SYSTEM
-- ============================================

local isCreatingRace = false
local creationStep = 0 
local startBlip = nil
local startPosition = nil
local startPositions = {} 
local startPositionVehicles = {} 
local checkpoints = {}
local checkpointBlips = {}
local checkpointParticles = {}
local previewHeading = 0.0
local previewSpacing = Config.DefaultStartSpacing
local lastPreviewUpdate = 0
local currentRaceData = nil
local isEditingGrid = false
local editingRaceId = nil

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

local function drawParticle(x, y, z, particleDict, particleName)
    requestParticle(particleDict)
    return StartParticleFxLoopedAtCoord(particleName, x, y, z, 0.0, 0.0, 0.0, 2.0, false, false, false, false)
end
-- ============================================
-- HELPER FUNCTIONS
-- ============================================

function GetGroundZ(coords)
    local startZ = coords.z + 2.0
    local endZ = coords.z - 100.0
    
    local rayHandle = StartShapeTestRay(coords.x, coords.y, startZ, coords.x, coords.y, endZ, 1 + 16 + 256, 0, 0)
    local retval, hit, hitCoords, surfaceNormal, entityHit = GetShapeTestResult(rayHandle)
    
    if hit == 1 and hitCoords then
        local heightDiff = math.abs(coords.z - hitCoords.z)
        if heightDiff < 50.0 then
            return vector3(coords.x, coords.y, hitCoords.z)
        end
    end
    
    local found, groundZ = GetGroundZFor_3dCoord(coords.x, coords.y, coords.z + 10.0, false)
    if found then
        return vector3(coords.x, coords.y, groundZ)
    end
    
    return coords
end

function RemoveAllBlips()
    local tempStartBlip = startBlip
    local tempCheckpointBlips = {}
    for i, blip in ipairs(checkpointBlips) do
        tempCheckpointBlips[i] = blip
    end
    
    if tempStartBlip then
        if DoesBlipExist(tempStartBlip) then
            RemoveBlip(tempStartBlip)
        end
        startBlip = nil
    end
    
    for i, blip in ipairs(tempCheckpointBlips) do
        if blip then
            if DoesBlipExist(blip) then
                RemoveBlip(blip)
            end
        end
    end
    checkpointBlips = {}
    
    CreateThread(function()
        Wait(100)
        if tempStartBlip and DoesBlipExist(tempStartBlip) then
            RemoveBlip(tempStartBlip)
        end
        for i, blip in ipairs(tempCheckpointBlips) do
            if blip and DoesBlipExist(blip) then
                RemoveBlip(blip)
            end
        end
    end)
end

function RemoveAllParticles()
    for i, particleId in pairs(checkpointParticles) do
        if particleId then
            StopParticleFxLooped(particleId, false)
        end
    end
    checkpointParticles = {}
end

function RemoveAllVehicles()
    for i, vehicle in ipairs(startPositionVehicles) do
        if vehicle and DoesEntityExist(vehicle) then
            DeleteEntity(vehicle)
        end
    end
    startPositionVehicles = {}
end

function CreateGhostVehicle(coords, heading, index)
    local model = GetHashKey("adder") 
    
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(10)
    end
    
    local vehicle = CreateVehicle(model, coords.x, coords.y, coords.z, heading or 0.0, false, false)
    
    SetEntityAlpha(vehicle, 150, false) 
    SetEntityCollision(vehicle, false, false)
    FreezeEntityPosition(vehicle, true)
    SetEntityInvincible(vehicle, true)
    SetVehicleDoorsLocked(vehicle, 2)
    SetVehicleEngineOn(vehicle, false, true, false)
    SetVehicleUndriveable(vehicle, true)

    SetVehicleCustomPrimaryColour(vehicle, 0, 188, 125)
    SetVehicleCustomSecondaryColour(vehicle, 0, 188, 125)
    
    SetModelAsNoLongerNeeded(model)
    
    return vehicle
end

function RemoveLastStartPosition()
    if #startPositions > 0 then
        local lastIndex = #startPositions
        table.remove(startPositions, lastIndex)
        
        if startPositionVehicles[lastIndex] and DoesEntityExist(startPositionVehicles[lastIndex]) then
            DeleteEntity(startPositionVehicles[lastIndex])
            table.remove(startPositionVehicles, lastIndex)
        end
    end
end

function RemoveLastCheckpoint()
    if #checkpoints > 0 then
        local lastIndex = #checkpoints
        table.remove(checkpoints, lastIndex)
        
        if checkpointBlips[lastIndex] then
            RemoveBlip(checkpointBlips[lastIndex])
            table.remove(checkpointBlips, lastIndex)
        end
        
        if checkpointParticles[lastIndex] then
            StopParticleFxLooped(checkpointParticles[lastIndex], false)
            checkpointParticles[lastIndex] = nil
        end
    end
end

function CreateStartBlip(coords)
    if startBlip then
        RemoveBlip(startBlip)
    end
    
    startBlip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(startBlip, 1)
    SetBlipColour(startBlip, 2)
    SetBlipScale(startBlip, 0.8)
    SetBlipAsShortRange(startBlip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Início da Corrida")
    EndTextCommandSetBlipName(startBlip)
end

function CreateCheckpointBlip(coords, index)
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, 1)
    SetBlipColour(blip, 0)
    SetBlipScale(blip, 1.2)
    SetBlipAsShortRange(blip, false)
    SetBlipDisplay(blip, 4)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Checkpoint " .. index)
    EndTextCommandSetBlipName(blip)
    
    local success = pcall(function()
        SetBlipSprite(blip, 38)
    end)
    
    if not success then
        SetBlipSprite(blip, 1)
        SetBlipColour(blip, 5)
    end
    
    table.insert(checkpointBlips, blip)
end

-- ============================================
-- MARKER DRAWING
-- ============================================

CreateThread(function()
    while true do
        local waitTime = 500
        
        if isCreatingRace then
            waitTime = 0
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            
            if startPosition then
                local color = Config.Markers.Creation.color
                DrawMarker(1, startPosition.x, startPosition.y, startPosition.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 8.0, 8.0, 0.5, color[1], color[2], color[3], color[4], false, true, 2, false, nil, nil, false)
                DrawMarker(4, startPosition.x, startPosition.y, startPosition.z + 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.5, 1.5, 1.5, color[1], color[2], color[3], color[4], false, true, 2, false, nil, nil, false)
            end

            if #checkpoints > 0 then
                for i, checkpoint in ipairs(checkpoints) do
                    if checkpoint and checkpoint.x and checkpoint.y and checkpoint.z then
                        if not checkpointParticles[i] then
                            local particleId = drawParticle(checkpoint.x, checkpoint.y, checkpoint.z, 'core', 'exp_grd_flare')
                            checkpointParticles[i] = particleId
                        end
                    end
                    end
                end
            end
            
        Wait(waitTime)
    end
end)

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
-- CONTROLS
-- ============================================

CreateThread(function()
    while true do
        local waitTime = 500
        
        if isCreatingRace then
            waitTime = 5
            
            SetNuiFocus(false, false)
            SetNuiFocusKeepInput(false)
            
            DisableControlAction(0, 24, true) 
            DisablePlayerFiring(PlayerId(), true)
            
            if IsControlJustPressed(0, 38) then 
                local ped = PlayerPedId()
                local coords = GetEntityCoords(ped)
                local groundCoords = GetGroundZ(coords)
                local heading = GetEntityHeading(ped)
                
                if creationStep == 0 then
                    startPosition = groundCoords
                    CreateStartBlip(startPosition)
                    TriggerEvent('Notify', 'success', 'Blip de início definido! Pressione F2 para avançar.', 3000)
                elseif creationStep == 1 then
                    local maxPlayers = currentRaceData and currentRaceData.maxPlayers or 8
                    if #startPositions < maxPlayers then
                        table.insert(startPositions, {x = groundCoords.x, y = groundCoords.y, z = groundCoords.z, heading = heading})
                        local vehicle = CreateGhostVehicle(groundCoords, heading, #startPositions)
                        table.insert(startPositionVehicles, vehicle)
                        
                        TriggerEvent('Notify', 'success', 'Posição de largada ' .. #startPositions .. ' adicionada! (' .. #startPositions .. '/' .. maxPlayers .. ')', 3000)
                    else
                        TriggerEvent('Notify', 'negado', 'Todas as posições de largada foram definidas! (' .. maxPlayers .. ')', 3000)
                    end
                elseif creationStep == 2 then
                    local checkpointIndex = #checkpoints + 1
                    local center = groundCoords
                    
                    local finalHeading = previewHeading ~= 0.0 and previewHeading or heading
                    local finalSpacing = previewSpacing
                    
                    if #checkpoints > 0 then
                        local lastCheckpoint = checkpoints[#checkpoints]
                        if lastCheckpoint.heading then
                            finalHeading = lastCheckpoint.heading
                            previewHeading = finalHeading
                        end
                        if lastCheckpoint.spacing then
                            finalSpacing = lastCheckpoint.spacing
                            previewSpacing = finalSpacing
                        end
                    end
                    
                    local checkpointData = {x = center.x, y = center.y, z = center.z, heading = finalHeading, spacing = finalSpacing, index = checkpointIndex, Distance = Config.CheckpointDistance}
                    table.insert(checkpoints, checkpointData)
                    CreateCheckpointBlip(center, checkpointIndex)
                    
                    local particleId = drawParticle(center.x, center.y, center.z, 'core', 'exp_grd_flare')
                    checkpointParticles[checkpointIndex] = particleId
                    
                    previewHeading = 0.0
                    previewSpacing = Config.DefaultStartSpacing
                    
                    TriggerEvent('Notify', 'success', 'Checkpoint ' .. checkpointIndex .. ' adicionado!', 3000)
                end
            end
            
            if IsControlJustPressed(0, 178) then 
                if creationStep == 0 and startPosition then
                    startPosition = nil
                    if startBlip then
                        RemoveBlip(startBlip)
                        startBlip = nil
                    end
                    TriggerEvent('Notify', 'important', 'Blip de início removido!', 3000)
                elseif creationStep == 1 then
                    RemoveLastStartPosition()
                    TriggerEvent('Notify', 'important', 'Última posição de largada removida!', 3000)
                elseif creationStep == 2 then
                    RemoveLastCheckpoint()
                    TriggerEvent('Notify', 'important', 'Último checkpoint removido!', 3000)
                end
            end
            
            if IsControlJustPressed(0, 289) then 
                if creationStep == 0 then
                    if startPosition then
                        creationStep = 1
                        local maxPlayers = currentRaceData and currentRaceData.maxPlayers or 8
                        SendNUIMessage({action = "updateRaceCreation",step = 1,message = "Pressione E para adicionar posição de largada (" .. maxPlayers .. " necessárias)"})
                        TriggerEvent('Notify', 'success', 'Agora defina as posições de largada! Pressione E para cada uma (' .. maxPlayers .. ' necessárias).', 5000)
                    else
                        TriggerEvent('Notify', 'negado', 'Defina o blip de início primeiro!', 3000)
                    end
                elseif creationStep == 1 then
                    local maxPlayers = currentRaceData and currentRaceData.maxPlayers or 8
                    if #startPositions >= maxPlayers then
                        if isEditingGrid then
                            FinishRaceCreation()
                        else
                            creationStep = 2
                            SendNUIMessage({action = "updateRaceCreation",step = 2,message = "Pressione E para adicionar checkpoint"})
                            TriggerEvent('Notify', 'success', 'Agora adicione os checkpoints! Pressione E para cada um.', 5000)
                        end
                    else
                        TriggerEvent('Notify', 'negado', 'Defina todas as posições de largada primeiro! (' .. #startPositions .. '/' .. maxPlayers .. ')', 3000)
                    end
                elseif creationStep == 2 then
                    if #checkpoints > 0 then
                        FinishRaceCreation()
                    else
                        TriggerEvent('Notify', 'negado', 'Adicione pelo menos um checkpoint!', 3000)
                    end
                end
            end
            
            if IsControlJustPressed(0, 322) then 
                CancelRaceCreation()
            end
            
            if creationStep == 2 then
                local ped = PlayerPedId()
                local currentHeading = GetEntityHeading(ped)
                local needsUpdate = false
                
                if IsControlPressed(0, 21) then
                    if IsControlPressed(0, 44) then
                        previewHeading = previewHeading - 2.0
                        if previewHeading < 0 then previewHeading = previewHeading + 360.0 end
                        needsUpdate = true
                    elseif IsControlPressed(0, 20) then
                        previewHeading = previewHeading + 2.0
                        if previewHeading >= 360.0 then previewHeading = previewHeading - 360.0 end
                        needsUpdate = true
                    end
                end
                
                if IsControlJustPressed(0, 10) then
                    previewSpacing = math.min(10.0, previewSpacing + 0.5)
                    needsUpdate = true
                    TriggerEvent('Notify', 'important', 'Espaçamento: ' .. string.format("%.1f", previewSpacing) .. 'm', 2000)
                elseif IsControlJustPressed(0, 11) then
                    previewSpacing = math.max(1.0, previewSpacing - 0.5)
                    needsUpdate = true
                    TriggerEvent('Notify', 'important', 'Espaçamento: ' .. string.format("%.1f", previewSpacing) .. 'm', 2000)
                end
            end
        end
        
        Wait(waitTime)
    end
end)

-- ============================================
-- RACE CREATION FUNCTIONS
-- ============================================

function StartRaceCreation(raceData)
    isCreatingRace = true
    creationStep = 0
    startPosition = nil
    startPositions = {}
    checkpoints = {}
    RemoveAllBlips()
    RemoveAllVehicles()
    RemoveAllParticles()
    
    currentRaceData = raceData
    isEditingGrid = false
    editingRaceId = nil
    
    SendNUIMessage({action = "showRaceCreation", step = 0, message = "Pressione E para definir o blip de início"})
    
    TriggerEvent('Notify', 'success', 'Modo de criação de corrida ativado! Pressione E para definir o blip de início.', 5000)
end

function StartGridEdit(raceData)
    isCreatingRace = true
    isEditingGrid = true
    editingRaceId = raceData.raceId
    creationStep = 1
    startPosition = raceData.startPosition
    startPositions = {}
    checkpoints = {}
    RemoveAllBlips()
    RemoveAllVehicles()
    RemoveAllParticles()
    
    currentRaceData = raceData
    
    if startPosition then
        CreateStartBlip(startPosition)
    end
    
    local maxPlayers = currentRaceData.maxPlayers or 8
    SendNUIMessage({action = "showRaceCreation", step = 1, message = "Pressione E para adicionar posição de largada (" .. maxPlayers .. " necessárias)"})
    
    TriggerEvent('Notify', 'success', 'Modo de edição de grid ativado! Pressione E para definir as posições de largada (' .. maxPlayers .. ' necessárias).', 5000)
end

function FinishRaceCreation()
    if not currentRaceData then
        CancelRaceCreation()
        return
    end
    
    if isEditingGrid then
        local finalData = {
            raceId = editingRaceId,
            startPositions = startPositions
        }
        
        local result = lib.callback.await('races:updateGridPositions', false, finalData)
        
        if result and result.success then
            TriggerEvent('Notify', 'success', 'Posições de grid atualizadas com sucesso!', 5000)
            CleanupRaceCreation(false)
        else
            TriggerEvent('Notify', 'negado', result.message or 'Erro ao atualizar grid', 5000)
            CancelRaceCreation()
        end
    else
        local finalData = {
            name = currentRaceData.name,
            category = currentRaceData.category,
            maxPlayers = currentRaceData.maxPlayers,
            laps = currentRaceData.laps,
            rewardAmount = currentRaceData.rewardAmount,
            rewardType = currentRaceData.rewardType,
            startPosition = startPosition, 
            startPositions = startPositions, 
            checkpoints = checkpoints,
            timeLimit = currentRaceData.timeLimit
        }
        
        local result = lib.callback.await('races:createRace', false, finalData)
        
        if result and result.success then
            TriggerEvent('Notify', 'success', 'Corrida criada com sucesso!', 5000)
            CleanupRaceCreation(false)
        else
            TriggerEvent('Notify', 'negado', result.message or 'Erro ao criar corrida', 5000)
            CancelRaceCreation()
        end
    end
end

function CleanupRaceCreation(showNotification)
    RemoveAllBlips()
    
    isCreatingRace = false
    isEditingGrid = false
    editingRaceId = nil
    creationStep = 0
    startPosition = nil
    startPositions = {}
    checkpoints = {}
    currentRaceData = nil
    RemoveAllVehicles()
    RemoveAllParticles()
    previewHeading = 0.0
    previewSpacing = Config.DefaultStartSpacing
    lastPreviewUpdate = 0
    
    SendNUIMessage({action = "hideRaceCreation"})
    
    if showNotification then
        local message = isEditingGrid and 'Edição de grid cancelada!' or 'Criação de corrida cancelada!'
        TriggerEvent('Notify', 'important', message, 3000)
    end
end

function CancelRaceCreation()
    CleanupRaceCreation(true)
end

-- ============================================
-- EVENTS
-- ============================================

RegisterNetEvent('races:startCreation')
AddEventHandler('races:startCreation', function(raceData)
    StartRaceCreation(raceData)
end)

RegisterNetEvent('races:cancelCreation')
AddEventHandler('races:cancelCreation', function()
    CancelRaceCreation()
end)

RegisterNetEvent('races:startGridEdit')
AddEventHandler('races:startGridEdit', function(raceData)
    StartGridEdit(raceData)
end)

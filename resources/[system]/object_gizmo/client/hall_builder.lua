-----------------------------------------------------------------------------------------------------------------------------------------
-- HALL BUILDER - Integrado ao object_gizmo
-----------------------------------------------------------------------------------------------------------------------------------------
local vRP = nil
if module and module("vrp","lib/Proxy") then
    local Proxy = module("vrp","lib/Proxy")
    vRP = Proxy.getInterface("vRP")
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local isBuildingHall = false
local PlacementActive = false
local PlacementObject = nil
local PlacedObjects = {}

local SPEAKER_OFFSET_DISTANCE = 2.5

local DEFAULT_AREA_RANGE = 50.0

-----------------------------------------------------------------------------------------------------------------------------------------
-- OBJECT TYPES
-----------------------------------------------------------------------------------------------------------------------------------------
local ObjectTypes = {
    ['telao'] = 'prop_huge_display_01',
    ['caixa_som'] = 'ba_prop_battle_club_speaker_small', 
    ['telao_pequeno'] = 'prop_huge_display_02'
}

-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNCTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
local function HallBuilderAllowed()
    return lib.callback.await("object_gizmo:hallBuilderAccess", false) == true
end

function AutoPlaceSpeakers(screenPosition, screenRotation)
    local speakerHash = GetHashKey(ObjectTypes['caixa_som'])
    
    lib.requestModel(speakerHash)
    
    local headingRad = math.rad(screenRotation.z)   
    
    local rightOffsetX = math.cos(headingRad + math.pi/2) * SPEAKER_OFFSET_DISTANCE
    local rightOffsetY = math.sin(headingRad + math.pi/2) * SPEAKER_OFFSET_DISTANCE
    
    local leftOffsetX = math.cos(headingRad - math.pi/2) * SPEAKER_OFFSET_DISTANCE
    local leftOffsetY = math.sin(headingRad - math.pi/2) * SPEAKER_OFFSET_DISTANCE
    
    local rightSpeakerPos = vector3(
        screenPosition.x + rightOffsetX,
        screenPosition.y + rightOffsetY,
        screenPosition.z
    )
    
    local leftSpeakerPos = vector3(
        screenPosition.x + leftOffsetX,
        screenPosition.y + leftOffsetY,
        screenPosition.z
    )
    
    local rightSpeakerObj = CreateObject(speakerHash, rightSpeakerPos.x, rightSpeakerPos.y, rightSpeakerPos.z, false, false, false)
    local leftSpeakerObj = CreateObject(speakerHash, leftSpeakerPos.x, leftSpeakerPos.y, leftSpeakerPos.z, false, false, false)
    
    SetEntityRotation(rightSpeakerObj, screenRotation.x, screenRotation.y, screenRotation.z, 2, true)
    SetEntityRotation(leftSpeakerObj, screenRotation.x, screenRotation.y, screenRotation.z, 2, true)
    SetEntityAsMissionEntity(rightSpeakerObj, true, true)
    SetEntityAsMissionEntity(leftSpeakerObj, true, true)
    
    table.insert(PlacedObjects, {
        type = 'caixa_som',
        coords = rightSpeakerPos,
        rotation = screenRotation,
        object = rightSpeakerObj
    })
    
    table.insert(PlacedObjects, {
        type = 'caixa_som',
        coords = leftSpeakerPos,
        rotation = screenRotation,
        object = leftSpeakerObj
    })
        
    TriggerServerEvent("hallbuilder:addObject", 'caixa_som', rightSpeakerPos, screenRotation)
    TriggerServerEvent("hallbuilder:addObject", 'caixa_som', leftSpeakerPos, screenRotation)
    
    TriggerEvent("Notify", "success", "2 caixas de som criadas automaticamente ao lado da tela!", 3000)
end

function PlaceScreen(screenType)
    if PlacementActive then
        TriggerEvent("Notify", "importante", "Finalize o posicionamento atual antes de iniciar outro.", 5000)
        return
    end
    
    local Ped = PlayerPedId()
    if IsPedInAnyVehicle(Ped, false) then
        TriggerEvent("Notify", "negado", "Saia do veículo para posicionar a tela.", 5000)
        return
    end
    
    local objectType = 'telao'
    if screenType == 2 then
        objectType = 'telao_pequeno'
    end
    
    local Model = ObjectTypes[objectType]
    local modelHash = GetHashKey(Model)
    local offset = GetEntityCoords(Ped) + GetEntityForwardVector(Ped) * 3
    
    lib.requestModel(modelHash)
    
    PlacementActive = true
    PlacementObject = CreateObject(modelHash, offset.x, offset.y, offset.z, false, false, false)
    
    TriggerEvent("Notify", "importante", "Use o gizmo para posicionar a tela. ENTER para confirmar, ESC para cancelar.", 5000)
    
    local result = exports.object_gizmo:useGizmo(PlacementObject)
    
    if result and result.position and not result.cancelled then
        local finalCoords = result.position
        local finalRotation = result.rotation
        
        table.insert(PlacedObjects, {
            type = objectType,
            coords = finalCoords,
            rotation = finalRotation,
            object = PlacementObject
        })
        
        TriggerServerEvent("hallbuilder:addObject", objectType, finalCoords, finalRotation)
        
        TriggerServerEvent("hallbuilder:setArea", finalCoords, DEFAULT_AREA_RANGE)
        
        Citizen.Wait(500)
        AutoPlaceSpeakers(finalCoords, finalRotation)
        
        PlacementObject = nil
        TriggerEvent("Notify", "success", "Tela posicionada! Use /finalizarhall para concluir.", 5000)
    elseif result and result.cancelled then
        TriggerEvent("Notify", "importante", "Posicionamento cancelado.", 5000)
        if DoesEntityExist(PlacementObject) then
            DeleteEntity(PlacementObject)
        end
        PlacementObject = nil
        
        if #PlacedObjects == 0 then
            isBuildingHall = false
        end
    else
        TriggerEvent("Notify", "negado", "Posicionamento falhou.", 5000)
        if DoesEntityExist(PlacementObject) then
            DeleteEntity(PlacementObject)
        end
        PlacementObject = nil
        
        if #PlacedObjects == 0 then
            isBuildingHall = false
        end
    end
    
    PlacementActive = false
end

function SetHallArea()
    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)
    
    local input = nil
    if vRP and vRP.prompt then
        input = vRP.prompt("Raio da área do hall:", "50")
    else
        input = "50"
    end
    
    if input and tonumber(input) then
        local range = tonumber(input)
        TriggerServerEvent("hallbuilder:setArea", playerCoords, range)
    else
        TriggerEvent("Notify", "negado", "Valor inválido para o raio!", 5000)
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- COMMANDS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand('criarhall', function(source, args, rawCommand)
    if not HallBuilderAllowed() then
        TriggerEvent("Notify", "negado", "Sem permissão para usar o construtor de hall.", 5000)
        return
    end

    if isBuildingHall then
        TriggerEvent("Notify", "negado", "Você já está construindo um hall!", 5000)
        return
    end
    
    local screenType = 1
    if args[1] and tonumber(args[1]) then
        screenType = tonumber(args[1])
        if screenType ~= 1 and screenType ~= 2 then
            TriggerEvent("Notify", "negado", "Use: /criarhall 1 (telão normal) ou /criarhall 2 (telão pequeno)", 5000)
            return
        end
    end
    
    isBuildingHall = true
    TriggerServerEvent("hallbuilder:start")
    Citizen.Wait(100)
    PlaceScreen(screenType)
end)

RegisterCommand('setarea', function(source, args, rawCommand)
    if not HallBuilderAllowed() then
        TriggerEvent("Notify", "negado", "Sem permissão para usar o construtor de hall.", 5000)
        return
    end

    if not isBuildingHall then
        TriggerEvent("Notify", "negado", "Você precisa iniciar a construção de um hall primeiro! Use /criarhall", 5000)
        return
    end
    
    SetHallArea()
end)

RegisterCommand('finalizarhall', function(source, args, rawCommand)
    if not HallBuilderAllowed() then
        TriggerEvent("Notify", "negado", "Sem permissão para usar o construtor de hall.", 5000)
        return
    end

    if not isBuildingHall then
        TriggerEvent("Notify", "negado", "Você precisa iniciar a construção de um hall primeiro! Use /criarhall", 5000)
        return
    end
    
    if #PlacedObjects == 0 then
        TriggerEvent("Notify", "negado", "Nenhum objeto foi posicionado ainda!", 5000)
        return
    end
    
    for _, obj in pairs(PlacedObjects) do
        TriggerServerEvent("hallbuilder:addObject", obj.type, obj.coords, obj.rotation)
    end
    
    TriggerServerEvent("hallbuilder:finalize")
    
    for _, obj in pairs(PlacedObjects) do
        if DoesEntityExist(obj.object) then
            DeleteEntity(obj.object)
        end
    end
        
    isBuildingHall = false
    PlacedObjects = {}
end)

RegisterCommand('cancelarhall', function(source, args, rawCommand)
    if not HallBuilderAllowed() then
        TriggerEvent("Notify", "negado", "Sem permissão para usar o construtor de hall.", 5000)
        return
    end

    if PlacementActive and DoesEntityExist(PlacementObject) then
        DeleteEntity(PlacementObject)
        PlacementObject = nil
        PlacementActive = false
    end
    
    for _, obj in pairs(PlacedObjects) do
        if DoesEntityExist(obj.object) then
            DeleteEntity(obj.object)
        end
    end
    
    isBuildingHall = false
    PlacedObjects = {}
    TriggerEvent("Notify", "importante", "Construção de hall cancelada!", 5000)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- EVENTS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("hallbuilder:start")
AddEventHandler("hallbuilder:start", function()
    if not HallBuilderAllowed() then
        return
    end

    isBuildingHall = true
    PlacedObjects = {}
    
    TriggerEvent("Notify", "sucesso", "Sistema de construção de hall iniciado!", 5000)
    Citizen.Wait(1000)
        PlaceScreen(1)
end)

RegisterNetEvent("hallbuilder:stop")
AddEventHandler("hallbuilder:stop", function()
    if PlacementActive and DoesEntityExist(PlacementObject) then
        DeleteEntity(PlacementObject)
        PlacementObject = nil
        PlacementActive = false
    end
    
    for _, obj in pairs(PlacedObjects) do
        if DoesEntityExist(obj.object) then
            DeleteEntity(obj.object)
        end
    end
    
    isBuildingHall = false
    PlacedObjects = {}
end)

RegisterNetEvent("hallbuilder:receiveCode")
AddEventHandler("hallbuilder:receiveCode", function(hallName, luaCode)
    print("")
    print("===========================================")
    print("=== CONFIGURAÇÃO DO HALL: " .. hallName .. " ===")
    print("===========================================")
    print(luaCode)
    print("===========================================")
    print("=== FIM DA CONFIGURAÇÃO ===")
    print("===========================================")
    print("")
    
    TriggerEvent("Notify", "success", "Código do hall '" .. hallName .. "' copiado para seu console F8!", 8000)
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() == resourceName then
        if DoesEntityExist(PlacementObject) then
            DeleteEntity(PlacementObject)
        end
    end
end)


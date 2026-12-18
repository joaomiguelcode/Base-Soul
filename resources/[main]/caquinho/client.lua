-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Soul = {}
Tunnel.bindInterface("caquinho",Soul)

local object, animDict = nil, nil


local variations = {
    [1] = {
        bone = 24818,
        pos = {x = 0.280, y = -0.0948, z = 0.022},
        rot = {x = -0.78, y = 90.0, z = 180.0},
        clip = "noombro_clip"
    },
    [2] = {
        bone = 18905,
        pos = {x = 0.702, y = -0.13155, z = -0.0102},
        rot = {x = 180.0, y = 67.81, z = 0.48},
        clip = "segurando2_clip"
    },
    [3] = {
        bone = 51826,
        pos = {x = 0.267, y = 0, z = 0.138},
        rot = {x = 0, y = -86.95, z = 167.49},
        clip = "naperna_clip"
    },
    [4] = {
        bone = 18905,
        pos = {x = 0.653, y = -0.086, z = 0.0176},
        rot = {x = 180.0, y = 67.45, z = -3.52},
        clip = "segurando_clip"
    },
    [5] = {
        bone = 24818,
        pos = {x = -0.094, y = 0.164, z = 0.0},
        rot = {x = 180.0, y = -90.0, z = 0.42},
        clip = "nocolo_clip"
    },
    [6] = {
        bone = 24818,
        pos = {x = 0.2, y = -0.12, z = -0.1},
        rot = {x = 0.0, y = 90.0, z = 180.0},
        clip = "nascostas_clip"
    }
}

local function createCaquinho(variation)
    DeleteEntity(object)
    RemoveAnimDict(animDict)
    
    if not variation or not variations[variation] then
        return
    end
    
    local config = variations[variation]
    local model = "chimpamzesoul_by_joao"

    while not HasModelLoaded(model) do
        RequestModel(model)
        Citizen.Wait(10)
    end

    local ped, coords = PlayerPedId(), GetEntityCoords(PlayerPedId())

    object = CreateObject(model, coords.x, coords.y, coords.z, true, true, true)
    SetModelAsNoLongerNeeded(model)
    AttachEntityToEntity(object, ped, GetPedBoneIndex(ped, config.bone), config.pos.x, config.pos.y, config.pos.z, config.rot.x, config.rot.y, config.rot.z, true, true, false, true, 1, true)
    
    local clip = config.clip
    animDict = "chimapamzesoul@joao"
    
    while not HasAnimDictLoaded(animDict) do
        RequestAnimDict(animDict)
        Citizen.Wait(10)
    end

    PlayEntityAnim(object, clip, animDict, 1000.0, true, true, true, 0.0, false)
end

function Soul.createCaquinho(variation)
    createCaquinho(variation)
end

function Soul.deleteCaquinho()
    DeleteEntity(object)
    RemoveAnimDict(animDict)
end

-- Compatibilidade com função antiga
function Soul.addProp(model, attachmentBone, x, y, z, rotX, rotY, rotZ, animDict, animName)
    -- Esta função não será mais usada, mas mantida para compatibilidade
    -- O servidor agora chama createCaquinho diretamente
end

function Soul.removeAllProps()
    Soul.deleteCaquinho()
end

RegisterCommand("caquinhox", function()
    TriggerServerEvent("caquinho:CheckPermission", "remove")
end)

RegisterCommand("caquinho1", function()
    TriggerServerEvent("caquinho:CheckPermission", 1)
end)

RegisterCommand("caquinho2", function()
    TriggerServerEvent("caquinho:CheckPermission", 2)
end)

RegisterCommand("caquinho3", function()
    TriggerServerEvent("caquinho:CheckPermission", 3)
end)

RegisterCommand("caquinho4", function()
    TriggerServerEvent("caquinho:CheckPermission", 4)
end)

RegisterCommand("caquinho5", function()
    TriggerServerEvent("caquinho:CheckPermission", 5)
end)

RegisterCommand("caquinho6", function()
    TriggerServerEvent("caquinho:CheckPermission", 6)
end)

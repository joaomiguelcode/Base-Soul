local object = nil
local currentLeque = {
    fan1 = 1,
    fan2 = 1,
    fan3 = 1,
    fan4 = 1,
    fan5 = 1
}

-- Função para resetar a ordem das animações
function ResetAnimationOrder()
    currentLeque.fan1 = 1
    currentLeque.fan2 = 1
    currentLeque.fan3 = 1
    currentLeque.fan4 = 1
    currentLeque.fan5 = 1
end

function CreateAndPlayAnim(model, animDict, animName)
    if object then
        DeleteEntity(object)
        object = nil
    end

    while not HasModelLoaded(model) do
        RequestModel(model)
        Citizen.Wait(10)
    end

    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)

    object = CreateObject(model, coords.x, coords.y, coords.z, true, true, true)
    SetModelAsNoLongerNeeded(model)
    AttachEntityToEntity(object, ped, GetPedBoneIndex(ped, 28422), 0.11, 0.0, -0.04, 58.0, -4.5, -100.0, true, true, false, true, 1, true)

    RequestAnimDict(animDict)
    while not HasAnimDictLoaded(animDict) do
        Citizen.Wait(10)
    end

    TaskPlayAnim(ped, animDict, animName, 8.0, -8.0, -1, 49, 0, false, false, false)
end

-- Função genérica para tocar qualquer fan
function PlayFanCommand(fanType, model)
    local lequeModels = {
        {model = model, dict = "vf@batefan", name = "batefan1_clip"},
        {model = model, dict = "vf@batefan", name = "batefan2_clip"},
        {model = model, dict = "vf@batefan", name = "batefan3_clip"},
        {model = model, dict = "vf@batefan", name = "batefan4_clip"},
        {model = model, dict = "vf@batefan", name = "batefan5_clip"},
    }

    local leque = lequeModels[currentLeque[fanType]]
    CreateAndPlayAnim(leque.model, leque.dict, leque.name)

    currentLeque[fanType] = (currentLeque[fanType] % #lequeModels) + 1
end

-- Funções para tocar os comandos de cada fan
RegisterCommand("leque1", function()
    PlayFanCommand("fan1", "vfyearfan1")
end)

RegisterCommand("leque2", function()
    PlayFanCommand("fan2", "vfyearfan2")
end)

RegisterCommand("leque3", function()
    PlayFanCommand("fan3", "vfyearfan3")
end)

RegisterCommand("leque4", function()
    PlayFanCommand("fan4", "vfyearfan4")
end)

RegisterCommand("leque5", function()
    PlayFanCommand("fan5", "vfyearfan5")
end)

-- Comando fanoff para remover o objeto e limpar as animações, com reset da ordem
RegisterCommand("fanoff", function()
    if object then
        DeleteEntity(object)
        object = nil
    end

    ResetAnimationOrder()

    local ped = PlayerPedId()
    ClearPedTasks(ped)
end)


AddEventHandler("inventory:Cancel", function()
    if object then
        DeleteEntity(object)
        object = nil
    end

    ResetAnimationOrder()

    local ped = PlayerPedId()
    ClearPedTasks(ped)
end)
-- Listener para F6 (tecla 167), reseta a animação ao pressionar
-- Citizen.CreateThread(function()
--     while true do
--         Citizen.Wait(10)
--         if IsControlJustPressed(1, 167) then -- Tecla F6
--             if object then
--                 DeleteEntity(object)
--                 object = nil
--             end

--             ResetAnimationOrder()

--             local ped = PlayerPedId()
--             ClearPedTasks(ped)
--         end
--     end
-- end)

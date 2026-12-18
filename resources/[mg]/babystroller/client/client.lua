------------------------------------------------------------------------
-- VRP
------------------------------------------------------------------------
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

------------------------------------------------------------------------
-- CONFIG
------------------------------------------------------------------------
local INTERACT_DIST = 2.0
local MODEL         = `carrinhodebebe_by_joao`

local HOLD_BONE    = 28422
local HOLD_OX, HOLD_OY, HOLD_OZ = 0.764, 0.1973, -1.107
local HOLD_RX, HOLD_RY, HOLD_RZ = 24.95, -34.568, 66.18
local HOLD_DICT    = "carrybbystroller@joao"
local HOLD_CLIP    = "carrybbystroller_clip"

local SIT_OX, SIT_OY, SIT_OZ = 0.0, 0.14, 1.2
local SIT_RX, SIT_RY, SIT_RZ = -180.0, 5.0, 180.0
local SIT_DICT  = "amb@incar@male@patrol@ps@base"
local SIT_CLIP  = "base"

local StrollerNetIds = {}
local StrollerState  = {}
local NearbyId       = nil
local MyHeldId       = nil
local MySitId        = nil

------------------------------------------------------------------------
-- HELPERS
------------------------------------------------------------------------
local ADULT_MODELS = {
    [GetHashKey("mp_m_freemode_01")] = true,
    [GetHashKey("mp_f_freemode_01")] = true,
}

local function IsChildModel()
    return not ADULT_MODELS[GetEntityModel(PlayerPedId())]
end

local function LoadModel(hash)
    if HasModelLoaded(hash) then return true end
    RequestModel(hash)
    local t = 0
    while not HasModelLoaded(hash) and t < 60 do Wait(50); t = t + 1 end
    return HasModelLoaded(hash)
end

local function LoadAnimDict(dict)
    if HasAnimDictLoaded(dict) then return true end
    RequestAnimDict(dict)
    local t = 0
    while not HasAnimDictLoaded(dict) and t < 60 do Wait(50); t = t + 1 end
    return HasAnimDictLoaded(dict)
end

local function GetStrollerObj(id)
    local netId = StrollerNetIds[id]
    if not netId then return nil end
    if not NetworkDoesNetworkIdExist(netId) then return nil end
    local obj = NetworkGetEntityFromNetworkId(netId)
    return DoesEntityExist(obj) and obj or nil
end

local function ClearStroller(id)
    if MySitId == id then
        DetachEntity(PlayerPedId(), true, true)
        FreezeEntityPosition(PlayerPedId(), false)
        ClearPedTasks(PlayerPedId())
        MySitId = nil
    end
    if MyHeldId == id then
        ClearPedTasks(PlayerPedId())
        MyHeldId = nil
    end
    StrollerNetIds[id] = nil
    StrollerState[id]  = nil
    if NearbyId == id then
        NearbyId = nil
        UpdateUI(nil)
    end
end

------------------------------------------------------------------------
-- NUI
------------------------------------------------------------------------
local LastUI = {}

function UpdateUI(id)
    if not id then
        if LastUI.v then SendNUIMessage({ action = "hide" }); LastUI = {} end
        return
    end

    local state        = StrollerState[id] or {}
    local isHeld       = state.isHeld
    local hasPassenger = state.hasPassenger
    local isChild      = IsChildModel()

    local amHolder     = MyHeldId == id
    local amPassenger  = MySitId  == id

    local data = {
        v           = true,
        isChild     = isChild,
        amHolder    = amHolder,
        amPassenger = amPassenger,
        canHold     = not isHeld   and not amPassenger,
        canSit      = isChild and isHeld and not amHolder and not hasPassenger and not amPassenger,
        canStore    = not amPassenger and (amHolder or not isHeld),
    }

    if data.v == LastUI.v and data.amHolder == LastUI.amHolder
    and data.amPassenger == LastUI.amPassenger and data.canHold == LastUI.canHold
    and data.canSit == LastUI.canSit and data.canStore == LastUI.canStore
    and data.isChild == LastUI.isChild
    then return end

    LastUI = data
    SendNUIMessage({
        action      = "show",
        isChild     = data.isChild,
        amHolder    = data.amHolder,
        amPassenger = data.amPassenger,
        canHold     = data.canHold,
        canSit      = data.canSit,
        canStore    = data.canStore,
    })
end

------------------------------------------------------------------------
-- SPAWN
------------------------------------------------------------------------
RegisterNetEvent("babystroller:doSpawn")
AddEventHandler("babystroller:doSpawn", function(id, cx, cy, cz, heading)
    Citizen.CreateThread(function()
        if not LoadModel(MODEL) then return end

        local ped = PlayerPedId()
        local rad = math.rad(heading)
        local sx  = cx - math.sin(rad) * 1.5
        local sy  = cy + math.cos(rad) * 1.5

        local obj = CreateObject(MODEL, sx, sy, cz, true, true, true)
        if not DoesEntityExist(obj) then
            SetModelAsNoLongerNeeded(MODEL)
            return
        end

        PlaceObjectOnGroundProperly(obj)
        SetEntityHeading(obj, (heading + 180.0) % 360.0)
        FreezeEntityPosition(obj, true)
        SetModelAsNoLongerNeeded(MODEL)

        TriggerServerEvent("babystroller:spawned", id, ObjToNet(obj))
    end)
end)

------------------------------------------------------------------------
-- REGISTER  
------------------------------------------------------------------------
RegisterNetEvent("babystroller:register")
AddEventHandler("babystroller:register", function(id, netId)
    StrollerNetIds[id] = netId
end)

------------------------------------------------------------------------
-- STATE UPDATE  
------------------------------------------------------------------------
RegisterNetEvent("babystroller:stateUpdate")
AddEventHandler("babystroller:stateUpdate", function(id, isHeld, hasPassenger)
    StrollerState[id] = { isHeld = isHeld, hasPassenger = hasPassenger }
    if NearbyId == id then
        UpdateUI(id)
    end
end)

------------------------------------------------------------------------
-- HOLD
------------------------------------------------------------------------
RegisterNetEvent("babystroller:doHold")
AddEventHandler("babystroller:doHold", function(id, netId)
    Citizen.CreateThread(function()
        local timeout = 0
        while not NetworkDoesNetworkIdExist(netId) and timeout < 50 do
            Wait(100); timeout = timeout + 1
        end
        if not NetworkDoesNetworkIdExist(netId) then return end

        local obj = NetworkGetEntityFromNetworkId(netId)
        if not DoesEntityExist(obj) then return end

        local ped = PlayerPedId()

        NetworkRequestControlOfEntity(obj)
        local t = 0
        while not NetworkHasControlOfEntity(obj) and t < 50 do
            Wait(10); t = t + 1
        end

        FreezeEntityPosition(obj, false)
        AttachEntityToEntity(
            obj, ped, GetPedBoneIndex(ped, HOLD_BONE),
            HOLD_OX, HOLD_OY, HOLD_OZ,
            HOLD_RX, HOLD_RY, HOLD_RZ,
            true, true, false, true, 1, true
        )

        if LoadAnimDict(HOLD_DICT) then
            TaskPlayAnim(ped, HOLD_DICT, HOLD_CLIP, 8.0, -8.0, -1, 49, 0, false, false, false)
        end

        MyHeldId = id
        UpdateUI(NearbyId)
    end)
end)

------------------------------------------------------------------------
-- RELEASE
------------------------------------------------------------------------
RegisterNetEvent("babystroller:doRelease")
AddEventHandler("babystroller:doRelease", function(id)
    local obj = GetStrollerObj(id)
    if obj then
        Citizen.CreateThread(function()
            DetachEntity(obj, false, false)
            Wait(100)
            PlaceObjectOnGroundProperly(obj)
            FreezeEntityPosition(obj, true)
        end)
    end

    ClearPedTasks(PlayerPedId())
    MyHeldId = nil
    UpdateUI(NearbyId)
end)

------------------------------------------------------------------------
-- SIT
------------------------------------------------------------------------
RegisterNetEvent("babystroller:doSit")
AddEventHandler("babystroller:doSit", function(id, netId)
    Citizen.CreateThread(function()
        local timeout = 0
        while not NetworkDoesNetworkIdExist(netId) and timeout < 50 do
            Wait(100); timeout = timeout + 1
        end
        if not NetworkDoesNetworkIdExist(netId) then return end

        local obj = NetworkGetEntityFromNetworkId(netId)
        if not DoesEntityExist(obj) then return end

        local ped = PlayerPedId()
        AttachEntityToEntity(
            ped, obj, 0,
            SIT_OX, SIT_OY, SIT_OZ,
            SIT_RX, SIT_RY, SIT_RZ,
            false, false, false, false, 0, false
        )

        if LoadAnimDict(SIT_DICT) then
            TaskPlayAnim(ped, SIT_DICT, SIT_CLIP, 8.0, -8.0, -1, 1, 0, false, false, false)
        end

        MySitId = id
        UpdateUI(NearbyId)
    end)
end)

------------------------------------------------------------------------
-- LEAVE
------------------------------------------------------------------------
RegisterNetEvent("babystroller:doLeave")
AddEventHandler("babystroller:doLeave", function(id)
    local ped = PlayerPedId()
    DetachEntity(ped, true, true)
    FreezeEntityPosition(ped, false)
    ClearPedTasks(ped)
    MySitId = nil
    UpdateUI(NearbyId)
end)

------------------------------------------------------------------------
-- STORE
------------------------------------------------------------------------
RegisterNetEvent("babystroller:doStore")
AddEventHandler("babystroller:doStore", function(id)
    local obj = GetStrollerObj(id)
    if obj then
        NetworkRequestControlOfEntity(obj)
        local t = 0
        while not NetworkHasControlOfEntity(obj) and t < 30 do
            Wait(10); t = t + 1
        end
        SetEntityAsMissionEntity(obj, false, true)
        DeleteEntity(obj)
    end
    ClearStroller(id)
end)

------------------------------------------------------------------------
-- UNREGISTER
------------------------------------------------------------------------
RegisterNetEvent("babystroller:unregister")
AddEventHandler("babystroller:unregister", function(id)
    ClearStroller(id)
end)

------------------------------------------------------------------------
-- KEY BINDINGS
------------------------------------------------------------------------
RegisterCommand("+bstroller_store", function()
    if IsPedInAnyVehicle(PlayerPedId(), false) then return end
    local id = NearbyId
    if not id then return end
    local state    = StrollerState[id] or {}
    local amHolder = MyHeldId == id
    if MySitId == id then return end
    if state.isHeld and not amHolder then return end
    if exports["cerberus"]:SetCooldown("babystroller:store", 2000) then return end
    TriggerServerEvent("babystroller:store", id)
end, false)
RegisterCommand("-bstroller_store", function() end, false)

RegisterCommand("+bstroller_sit", function()
    if IsPedInAnyVehicle(PlayerPedId(), false) then return end
    if MySitId then
        if exports["cerberus"]:SetCooldown("babystroller:leave", 2000) then return end
        TriggerServerEvent("babystroller:leave", MySitId)
        return
    end
    if not IsChildModel() then return end
    local id = NearbyId
    if not id then return end
    if MyHeldId == id then return end
    local state = StrollerState[id] or {}
    if not state.isHeld or state.hasPassenger then return end
    if exports["cerberus"]:SetCooldown("babystroller:sit", 2000) then return end
    TriggerServerEvent("babystroller:sit", id)
end, false)
RegisterCommand("-bstroller_sit", function() end, false)

RegisterCommand("+bstroller_hold", function()
    if IsPedInAnyVehicle(PlayerPedId(), false) then return end
    if MyHeldId then
        if exports["cerberus"]:SetCooldown("babystroller:release", 2000) then return end
        TriggerServerEvent("babystroller:releaseRequest", MyHeldId)
        return
    end
    local id = NearbyId
    if not id then return end
    if MySitId == id then return end
    local state = StrollerState[id] or {}
    if state.isHeld then return end
    if exports["cerberus"]:SetCooldown("babystroller:hold", 2000) then return end
    TriggerServerEvent("babystroller:hold", id)
end, false)
RegisterCommand("-bstroller_hold", function() end, false)

------------------------------------------------------------------------
-- DEFAULT KEY MAPPING
------------------------------------------------------------------------
Citizen.CreateThread(function()
    RegisterKeyMapping("+bstroller_store", "Stroller: Guardar Carrinho", "keyboard", "y")
    RegisterKeyMapping("+bstroller_sit",   "Stroller: Sentar / Sair",    "keyboard", "u")
    RegisterKeyMapping("+bstroller_hold",  "Stroller: Segurar / Largar", "keyboard", "o")
end)

------------------------------------------------------------------------
-- PROXIMITY LOOP
------------------------------------------------------------------------
Citizen.CreateThread(function()
    while true do
        local ped   = PlayerPedId()
        local myPos = GetEntityCoords(ped)

        local nearest  = MySitId
        local nearDist = INTERACT_DIST + 1.0

        if IsPedInAnyVehicle(ped, false) then
            nearest = nil
        elseif not nearest then
            local child = IsChildModel()
            for id, netId in pairs(StrollerNetIds) do
                if NetworkDoesNetworkIdExist(netId) then
                    local obj = NetworkGetEntityFromNetworkId(netId)
                    if DoesEntityExist(obj) then
                        local state = StrollerState[id] or {}
                        if state.isHeld and id ~= MyHeldId and not child then
                        else
                            local dist = #(myPos - GetEntityCoords(obj))
                            if dist < nearDist or id == MyHeldId then
                                nearDist = dist
                                nearest  = id
                            end
                        end
                    end
                end
            end
        end

        if nearest ~= NearbyId then
            NearbyId = nearest
            UpdateUI(nearest)
        end

        Citizen.Wait(250)
    end
end)

------------------------------------------------------------------------
-- VALIDAÇÕES
------------------------------------------------------------------------
Citizen.CreateThread(function()
    while true do
        if MyHeldId or MySitId then
            LocalPlayer.state:set("Cancel", true, true)

            if MyHeldId then
                DisableControlAction(0, 23, true)   
                DisableControlAction(0, 75, true)   
            end

            Wait(0)
        else
            if LocalPlayer.state["Cancel"] then
                LocalPlayer.state:set("Cancel", false, true)
            end
            Wait(500)
        end
    end
end)

AddEventHandler("onClientResourceStart", function(res)
    if GetCurrentResourceName() == res then
        SetNuiFocus(false, false)
    end
end)

AddEventHandler("onResourceStop", function(res)
    if GetCurrentResourceName() ~= res then return end

    local ped = PlayerPedId()
    if MySitId then
        DetachEntity(ped, true, true)
        FreezeEntityPosition(ped, false)
        ClearPedTasks(ped)
    end
    if MyHeldId then ClearPedTasks(ped) end

    LocalPlayer.state:set("Cancel", false, true)
    SendNUIMessage({ action = "hide" })
end)

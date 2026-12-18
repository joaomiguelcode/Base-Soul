local Tunnel = module("vrp", "lib/Tunnel")
local Proxy  = module("vrp", "lib/Proxy")
vRPS = Tunnel.getInterface("vRP")
vRP  = Proxy.getInterface("vRP")

local INTERACT_KEY = 38

local zones = {}

local state = {
    active         = false,
    activeZoneId  = nil,
    inZone        = false,
    nuiOpen       = false,
}

local function registerZoneEntry(id, x, y, z, radius, dynamic)
    if dynamic and id >= 2 and zones[id] and zones[id].pos then
        local o = zones[id]
        TriggerEvent("hoverfy:Remove", { {
            o.pos.x,
            o.pos.y,
            o.pos.z,
            o.radius,
            "E",
            "",
            ""
        } })
    end
    zones[id] = {
        pos     = vector3(x, y, z),
        radius  = radius,
        dynamic = dynamic and true or false,
    }
    if dynamic and id >= 2 then
        TriggerEvent("hoverfy:Insert", { {
            x,
            y,
            z,
            radius,
            "E",
            Config.DynamicBlipName or "Dominação (evento)",
            "Pressione para dominar o ponto"
        } })
    end
end

local function initFixedZone()
    registerZoneEntry(
        1,
        Config.DominationPoint.x,
        Config.DominationPoint.y,
        Config.DominationPoint.z,
        Config.DominationRadius,
        false
    )
end

initFixedZone()

local function getBestZone(pos)
    local bestId, bestDist
    for id, z in pairs(zones) do
        if z and z.pos then
            local d = #(pos - z.pos)
            if d < z.radius then
                if not bestDist or d < bestDist then
                    bestId   = id
                    bestDist = d
                end
            end
        end
    end
    return bestId
end

-- =====================================================================
-- Animação
-- =====================================================================
local function loadAnimDict(dict)
    RequestAnimDict(dict)
    local t = 0
    while not HasAnimDictLoaded(dict) and t < 200 do
        Wait(5)
        t = t + 1
    end
end

local function playDominationAnim()
    local ped = PlayerPedId()
    loadAnimDict("amb@prop_human_parking_meter@male@base")
    TaskPlayAnim(ped, "amb@prop_human_parking_meter@male@base", "base", 8.0, -8.0, -1, 1, 0, false, false, false)
end

local function stopDominationAnim()
    ClearPedTasksImmediately(PlayerPedId())
end

-- =====================================================================
-- Cancelamento
-- =====================================================================
local function localCancelNuiOnly()
    state.active        = false
    state.nuiOpen       = false
    state.activeZoneId  = nil
    FreezeEntityPosition(PlayerPedId(), false)
    stopDominationAnim()
    SendNUIMessage({ action = "cancel" })
end

local function cancelDomination()
    if not state.active then
        return
    end
    local zid = state.activeZoneId
    state.active        = false
    state.nuiOpen       = false
    state.activeZoneId  = nil

    FreezeEntityPosition(PlayerPedId(), false)
    stopDominationAnim()
    SendNUIMessage({ action = "cancel" })
    TriggerServerEvent("totemdomination:Cancel", zid)
end

CreateThread(function()
    TriggerEvent("hoverfy:Remove", { {
        Config.DominationPoint.x,
        Config.DominationPoint.y,
        Config.DominationPoint.z,
        Config.DominationRadius,
        "E",
        "",
        ""
    } })
    Wait(0)
    TriggerEvent("hoverfy:Insert", { {
        Config.DominationPoint.x,
        Config.DominationPoint.y,
        Config.DominationPoint.z,
        Config.DominationRadius,
        "E",
        "Ponto de Dominação",
        "Pressione para dominar o ponto"
    } })
end)

CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)
        local best = getBestZone(pos)

        if best then
            state.inZone = true
            if not state.active and IsControlJustReleased(0, INTERACT_KEY) then
                TriggerServerEvent("totemdomination:TryStart", best)
            end
            Wait(0)
        else
            state.inZone = false
            if state.active then
                cancelDomination()
            end
            Wait(600)
        end
    end
end)

CreateThread(function()
    while true do
        Wait(600)
        if state.active and state.activeZoneId then
            local z = zones[state.activeZoneId]
            if not z then
                localCancelNuiOnly()
            else
                local ped  = PlayerPedId()
                local ppos = GetEntityCoords(ped)
                local dist = #(ppos - z.pos)

                if IsEntityDead(ped) or GetEntityHealth(ped) <= 100 then
                    cancelDomination()
                elseif dist > z.radius + 1.5 then
                    cancelDomination()
                else
                    DisableControlAction(0, 166, true)
                end
            end
        end
    end
end)

CreateThread(function()
    while true do
        Wait(1800)
        if state.active then
            local ped = PlayerPedId()
            if not IsEntityPlayingAnim(ped, "amb@prop_human_parking_meter@male@base", "base", 3) then
                playDominationAnim()
            end
        end
    end
end)

CreateThread(function()
    Wait(1500)
    TriggerServerEvent("totemdomination:RequestSync")
end)

-- =====================================================================
-- Eventos
-- =====================================================================
RegisterNetEvent("totemdomination:Started", function(groupName, duration, zoneId)
    state.active        = true
    state.nuiOpen       = true
    state.activeZoneId  = zoneId

    local ped = PlayerPedId()
    FreezeEntityPosition(ped, true)
    playDominationAnim()

    SendNUIMessage({
        action    = "start",
        groupName = groupName,
        duration  = duration,
    })
end)

RegisterNetEvent("totemdomination:Cancel", function(zid, adminStop)
    if not state.active then
        return
    end
    if zid and state.activeZoneId and zid ~= state.activeZoneId and not adminStop then
        return
    end
    state.active        = false
    state.nuiOpen       = false
    state.activeZoneId  = nil

    FreezeEntityPosition(PlayerPedId(), false)
    stopDominationAnim()
    SendNUIMessage({ action = "cancel" })
end)

RegisterNetEvent("totemdomination:Complete", function(zoneId)
    if zoneId and state.activeZoneId and zoneId ~= state.activeZoneId then
        return
    end
    state.active        = false
    state.nuiOpen       = false
    state.activeZoneId  = nil

    FreezeEntityPosition(PlayerPedId(), false)
    stopDominationAnim()
    SendNUIMessage({ action = "complete" })
end)

RegisterNetEvent("totemdomination:ZoneAdd", function(data)
    if not data or not data.id then
        return
    end
    registerZoneEntry(data.id, data.x, data.y, data.z, data.radius, true)
end)

RegisterNetEvent("totemdomination:SyncZones", function(list)
    if not list then
        return
    end
    for _, row in ipairs(list) do
        if row and row.id and row.id >= 2 then
            registerZoneEntry(row.id, row.x, row.y, row.z, row.radius, true)
        end
    end
end)

RegisterNetEvent("totemdomination:ZoneRemove", function(id)
    id = tonumber(id)
    if not id then
        return
    end
    local z = zones[id]
    if z and z.dynamic and z.pos then
        TriggerEvent("hoverfy:Remove", { {
            z.pos.x,
            z.pos.y,
            z.pos.z,
            z.radius,
            "E",
            "",
            ""
        } })
    end
    if state.active and state.activeZoneId == id then
        state.active        = false
        state.nuiOpen       = false
        state.activeZoneId  = nil
        FreezeEntityPosition(PlayerPedId(), false)
        stopDominationAnim()
        SendNUIMessage({ action = "cancel" })
    end
    zones[id] = nil
end)

AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() then
        return
    end
    if state.active then
        FreezeEntityPosition(PlayerPedId(), false)
        ClearPedTasksImmediately(PlayerPedId())
        SendNUIMessage({ action = "cancel" })
    end
    for nid, z in pairs(zones) do
        if z and z.dynamic and z.pos and nid >= 2 then
            TriggerEvent("hoverfy:Remove", { {
                z.pos.x,
                z.pos.y,
                z.pos.z,
                z.radius,
                "E",
                "",
                ""
            } })
        end
    end
    zones = {}
end)

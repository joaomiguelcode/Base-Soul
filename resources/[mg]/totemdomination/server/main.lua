local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

local dominationEnabled = false

local zones = {}
local dynamicOrder = {}
local nextZoneId = 2

local capture = {}

local sourceZone = {}

local function getZoneLabel(zoneId)
    local z = zones[zoneId]
    if not z then
        return "Totem"
    end
    if z.dynamic then
        return (Config.DynamicBlipName or "Ponto de dominação")
    end
    return "Totem"
end

local function getPlayerGroup(passport)
    for _, g in ipairs(Config.AllowedGroups) do
        if vRP.HasGroup(passport, g.permission) then
            return g.name
        end
    end
    return nil
end

local function countDynamicZones()
    local n = 0
    for id, z in pairs(zones) do
        if z.dynamic and id >= 2 then
            n = n + 1
        end
    end
    return n
end

local function resetCapture(zoneId)
    local c = capture[zoneId]
    if not c then
        return
    end
    if c.active and c.source and sourceZone[c.source] == zoneId then
        sourceZone[c.source] = nil
    end
    c.active    = false
    c.source    = nil
    c.groupName = nil
    c.sessionId = (c.sessionId or 0) + 1
end

local function ensureCaptureRow(zoneId)
    if not capture[zoneId] then
        capture[zoneId] = { active = false, source = nil, groupName = nil, sessionId = 0 }
    end
    return capture[zoneId]
end

local function playerInsideZone(src, zoneId)
    local z = zones[zoneId]
    if not z then
        return false
    end
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then
        return false
    end
    local p = GetEntityCoords(ped)
    if not p or (p.x == 0.0 and p.y == 0.0 and p.z == 0.0) then
        return false
    end
    local d = #(p - vector3(z.x, z.y, z.z))
    return d <= z.radius + 3.0
end

local function notifyAll(notifyType, msg, duration)
    TriggerClientEvent("Notify", -1, notifyType, msg, duration or 8000)
end

local function initFixedZone()
    zones[1] = {
        x = Config.DominationPoint.x,
        y = Config.DominationPoint.y,
        z = Config.DominationPoint.z,
        radius = Config.DominationRadius,
        dynamic = false,
    }
    ensureCaptureRow(1)
end

-- =====================================================================
-- Sincronizar zonas dinâmicas para um client
-- =====================================================================
local function buildDynamicList()
    local list = {}
    for id, z in pairs(zones) do
        if z.dynamic and id >= 2 then
            list[#list + 1] = { id = id, x = z.x, y = z.y, z = z.z, radius = z.radius }
        end
    end
    return list
end

local function sendSyncToSource(src)
    TriggerClientEvent("totemdomination:SyncZones", src, buildDynamicList())
end

-- =====================================================================
-- Início
-- =====================================================================
AddEventHandler("onResourceStart", function(res)
    if res == GetCurrentResourceName() then
        initFixedZone()
    end
end)

if not zones[1] then
    initFixedZone()
end

RegisterNetEvent("totemdomination:RequestSync", function()
    local src = source
    if src then
        sendSyncToSource(src)
    end
end)

RegisterNetEvent("totemdomination:TryStart", function(zoneId)
    local src      = source
    local passport = vRP.Passport(src)
    if not passport then
        return
    end

    zoneId = tonumber(zoneId) or 1
    if not zones[zoneId] then
        return
    end

    if not dominationEnabled then
        TriggerClientEvent("Notify", src, "negado", "A dominação não está disponível no momento.", 4000)
        return
    end

    if not playerInsideZone(src, zoneId) then
        return
    end

    local cap = ensureCaptureRow(zoneId)
    if cap.active then
        TriggerClientEvent("Notify", src, "negado", "Já existe alguém dominando este ponto.", 4000)
        return
    end

    local groupName = getPlayerGroup(passport)
    if not groupName then
        TriggerClientEvent("Notify", src, "negado", "Você não tem permissão para dominar este ponto.", 4000)
        return
    end

    cap.active     = true
    cap.source     = src
    cap.groupName  = groupName
    cap.sessionId  = (cap.sessionId or 0) + 1
    local localSession = cap.sessionId
    sourceZone[src] = zoneId

    local mins  = math.floor(Config.DominationTime / 60)
    local label = getZoneLabel(zoneId)

    TriggerClientEvent("totemdomination:Started", src, groupName, Config.DominationTime, zoneId)

    notifyAll(
        "important",
        "A facção <b>" .. groupName .. "</b> está tentando dominar o <b>" .. label .. "</b>! Resistam por <b>" .. mins .. " minuto(s)</b>!",
        10000
    )

    Citizen.CreateThread(function()
        local elapsed = 0
        while true do
            Wait(1000)
            local c = ensureCaptureRow(zoneId)
            if not c.active or c.sessionId ~= localSession then
                break
            end

            elapsed = elapsed + 1
            if elapsed >= Config.DominationTime then
                local winner = c.groupName
                local winSrc = c.source
                resetCapture(zoneId)
                if winSrc then
                    TriggerClientEvent("totemdomination:Complete", winSrc, zoneId)
                end
                notifyAll("sucesso", "A facção <b>" .. winner .. "</b> dominou o <b>" .. label .. "</b> com sucesso!", 12000)
                break
            end
        end
    end)
end)

-- =====================================================================
-- Cancel
-- =====================================================================
RegisterNetEvent("totemdomination:Cancel", function(requestZoneId)
    local src         = source
    requestZoneId     = tonumber(requestZoneId)
    local fromZone   = sourceZone[src]

    if fromZone and requestZoneId and fromZone ~= requestZoneId then
        return
    end

    local zid = requestZoneId or fromZone
    if not zid or not ensureCaptureRow(zid).active then
        return
    end
    if capture[zid].source ~= src then
        return
    end

    local lostGroup = capture[zid].groupName
    local label     = getZoneLabel(zid)
    resetCapture(zid)
    notifyAll("negado", "A facção <b>" .. lostGroup .. "</b> <b>perdeu o domínio</b> de <b>" .. label .. "</b>! O ponto está livre novamente.", 9000)
end)

-- =====================================================================
-- Desconexão
-- =====================================================================
AddEventHandler("playerDropped", function()
    local src = source
    local zid = sourceZone[src]
    if not zid or not capture[zid] or not capture[zid].active or capture[zid].source ~= src then
        return
    end

    local lostGroup = capture[zid].groupName
    local label     = getZoneLabel(zid)
    resetCapture(zid)
    notifyAll("negado", "A facção <b>" .. lostGroup .. "</b> <b>perdeu o domínio</b> de <b>" .. label .. "</b>! O ponto está livre novamente.", 9000)
end)

-- =====================================================================
-- Comandos admin
-- =====================================================================
local function isAdmin(src)
    local passport = vRP.Passport(src)
    if not passport then
        return false
    end
    return vRP.HasGroup(passport, "Cupula")
end

RegisterCommand("totemd", function(src, args)
    if not isAdmin(src) then
        TriggerClientEvent("Notify", src, "negado", "Sem permissão.", 3000)
        return
    end

    local action = args[1]

    if action == "start" then
        dominationEnabled = true
        TriggerClientEvent("Notify", src, "sucesso", "Dominação <b>liberada</b>.", 4000)
    elseif action == "stop" then
        dominationEnabled = false
        local any = false
        for zid, c in pairs(capture) do
            if c and c.active and c.source then
                any   = true
                local s = c.source
                local g = c.groupName
                local lbl = getZoneLabel(zid)
                TriggerClientEvent("totemdomination:Cancel", s, zid, true)
                resetCapture(zid)
                notifyAll("negado", "A administração encerrou a dominação de <b>" .. lbl .. "</b>. A facção <b>" .. (g or "?") .. "</b> perdeu o domínio!", 9000)
            end
        end
        if not any then
            TriggerClientEvent("Notify", src, "sucesso", "Dominação <b>desativada</b>.", 4000)
        end
    else
        TriggerClientEvent("Notify", src, "negado", "Uso: /totemd start | /totemd stop", 4000)
    end
end, false)

RegisterCommand("criardominacao", function(src, _args, _r)
    if not isAdmin(src) then
        TriggerClientEvent("Notify", src, "negado", "Sem permissão.", 3000)
        return
    end

    local maxD = tonumber(Config.MaxDynamicZones) or 5
    if countDynamicZones() >= maxD then
        TriggerClientEvent("Notify", src, "negado", "Limite de zonas dinâmicas atingido (" .. maxD .. ").", 5000)
        return
    end

    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then
        return
    end
    local p    = GetEntityCoords(ped)
    local r    = Config.DynamicRadius or Config.DominationRadius
    local id   = nextZoneId
    nextZoneId = nextZoneId + 1

    zones[id] = {
        x = p.x,
        y = p.y,
        z = p.z,
        radius = r,
        dynamic = true,
    }
    ensureCaptureRow(id)
    dynamicOrder[#dynamicOrder + 1] = id

    TriggerClientEvent("totemdomination:ZoneAdd", -1, { id = id, x = p.x, y = p.y, z = p.z, radius = r })
    TriggerClientEvent("Notify", src, "sucesso", "Ponto de dominação <b>#" .. id .. "</b> criado na sua posição.", 6000)
end, false)

RegisterCommand("removerdominacao", function(src, args, _r)
    if not isAdmin(src) then
        TriggerClientEvent("Notify", src, "negado", "Sem permissão.", 3000)
        return
    end

    local id = tonumber(args[1])
    if not id then
        id = dynamicOrder[#dynamicOrder]
    end
    if not id or id == 1 or not zones[id] or not zones[id].dynamic then
        TriggerClientEvent("Notify", src, "negado", "Zona inválida. Use: /removerdominacao [id] ou /removerdominacao (última).", 5000)
        return
    end

    local c = capture[id]
    if c and c.active and c.source then
        local g   = c.groupName
        local s   = c.source
        local lbl = getZoneLabel(id)
        TriggerClientEvent("totemdomination:Cancel", s, id, true)
        resetCapture(id)
        notifyAll("negado", "A facção <b>" .. (g or "?") .. "</b> perdeu o domínio de <b>" .. lbl .. "</b> (zona removida).", 9000)
    end

    for i, v in ipairs(dynamicOrder) do
        if v == id then
            table.remove(dynamicOrder, i)
            break
        end
    end

    zones[id]  = nil
    capture[id] = nil
    TriggerClientEvent("totemdomination:ZoneRemove", -1, id)
    TriggerClientEvent("Notify", src, "sucesso", "Zona de dominação <b>#" .. id .. "</b> removida.", 5000)
end, false)

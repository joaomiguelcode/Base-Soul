------------------------------------------------------------------------
-- VRP
------------------------------------------------------------------------
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

------------------------------------------------------------------------
-- STATE
------------------------------------------------------------------------
local Strollers       = {}
local StrollerCounter = 0

------------------------------------------------------------------------
-- BROADCAST HELPER
------------------------------------------------------------------------
local CHUNK_SIZE = 50

local function BroadcastAll(event, ...)
    local args  = { ... }
    local count = 0
    for _, playerSrc in pairs(GetPlayers()) do
        TriggerClientEvent(event, tonumber(playerSrc), table.unpack(args))
        count = count + 1
        if count % CHUNK_SIZE == 0 then
            Wait(0)
        end
    end
end

local function BroadcastAllExcept(event, exceptSrc, ...)
    local args  = { ... }
    local count = 0
    for _, playerSrc in pairs(GetPlayers()) do
        local src = tonumber(playerSrc)
        if src ~= exceptSrc then
            TriggerClientEvent(event, src, table.unpack(args))
            count = count + 1
            if count % CHUNK_SIZE == 0 then
                Wait(0)
            end
        end
    end
end

local function BroadcastState(id)
    local s = Strollers[id]
    if not s then return end
    BroadcastAll("babystroller:stateUpdate", id, s.holderSource ~= nil, s.passengerSource ~= nil)
end

------------------------------------------------------------------------
-- SPAWN
------------------------------------------------------------------------
AddEventHandler("babystroller:spawnForPlayer", function(source, Passport)
    local ped     = GetPlayerPed(source)
    local coords  = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    if not coords then return end

    StrollerCounter = StrollerCounter + 1
    local id = StrollerCounter

    Strollers[id] = {
        id              = id,
        ownerPassport   = Passport,
        ownerSource     = source,
        holderSource    = nil,
        passengerSource = nil,
        netId           = nil,
    }

    TriggerClientEvent("babystroller:doSpawn", source, id, coords.x, coords.y, coords.z, heading)
end)

------------------------------------------------------------------------
-- SPAWNED
------------------------------------------------------------------------
RegisterNetEvent("babystroller:spawned")
AddEventHandler("babystroller:spawned", function(id, netId)
    local source = source
    local s = Strollers[id]
    if not s or s.ownerSource ~= source then return end
    s.netId = netId
    BroadcastAll("babystroller:register", id, netId)
    BroadcastState(id)
end)

------------------------------------------------------------------------
-- HOLD
------------------------------------------------------------------------
RegisterNetEvent("babystroller:hold")
AddEventHandler("babystroller:hold", function(id)
    local source = source
    if exports["cerberus"]:SafeEvent(source, "babystroller:hold", { time = 2 }) then return end

    local s = Strollers[id]
    if not s or not s.netId then return end

    if s.holderSource then
        TriggerClientEvent("Notify", source, "negado", "O carrinho já está sendo segurado.", 3000)
        return
    end
    if s.passengerSource == source then
        TriggerClientEvent("Notify", source, "negado", "Você está sentado no carrinho.", 3000)
        return
    end

    s.holderSource = source
    TriggerClientEvent("babystroller:doHold", source, id, s.netId)
    BroadcastState(id)
end)

------------------------------------------------------------------------
-- RELEASE REQUEST
------------------------------------------------------------------------
RegisterNetEvent("babystroller:releaseRequest")
AddEventHandler("babystroller:releaseRequest", function(id)
    local source = source
    local s = Strollers[id]
    if not s or s.holderSource ~= source then return end

    s.holderSource = nil
    TriggerClientEvent("babystroller:doRelease", source, id)
    BroadcastState(id)
end)

------------------------------------------------------------------------
-- SIT
------------------------------------------------------------------------
RegisterNetEvent("babystroller:sit")
AddEventHandler("babystroller:sit", function(id)
    local source = source
    if exports["cerberus"]:SafeEvent(source, "babystroller:sit", { time = 2 }) then return end

    local s = Strollers[id]
    if not s then return end

    local model = GetEntityModel(GetPlayerPed(source))
    if model == GetHashKey("mp_m_freemode_01") or model == GetHashKey("mp_f_freemode_01") then
        TriggerClientEvent("Notify", source, "negado", "Apenas crianças podem sentar no carrinho.", 3000)
        return
    end

    if s.passengerSource then
        TriggerClientEvent("Notify", source, "negado", "O carrinho já está ocupado.", 3000)
        return
    end
    if s.holderSource == source then
        TriggerClientEvent("Notify", source, "negado", "Você está segurando o carrinho.", 3000)
        return
    end
    if not s.holderSource then
        TriggerClientEvent("Notify", source, "negado", "O carrinho precisa estar sendo segurado.", 3000)
        return
    end

    s.passengerSource = source
    TriggerClientEvent("babystroller:doSit", source, id, s.netId)
    BroadcastState(id)
end)

------------------------------------------------------------------------
-- LEAVE
------------------------------------------------------------------------
RegisterNetEvent("babystroller:leave")
AddEventHandler("babystroller:leave", function(id)
    local source = source
    local s = Strollers[id]
    if not s or s.passengerSource ~= source then return end

    s.passengerSource = nil
    TriggerClientEvent("babystroller:doLeave", source, id)
    BroadcastState(id)
end)

------------------------------------------------------------------------
-- STORE
------------------------------------------------------------------------
RegisterNetEvent("babystroller:store")
AddEventHandler("babystroller:store", function(id)
    local source = source
    if exports["cerberus"]:SafeEvent(source, "babystroller:store", { time = 3 }) then return end

    local s = Strollers[id]
    if not s then return end

    if s.ownerSource ~= source then
        TriggerClientEvent("Notify", source, "negado", "Este carrinho não é seu.", 3000)
        return
    end
    if s.holderSource and s.holderSource ~= source then
        TriggerClientEvent("Notify", source, "negado", "Outra pessoa está segurando o carrinho.", 3000)
        return
    end
    if s.passengerSource then
        TriggerClientEvent("Notify", source, "negado", "Alguém está sentado no carrinho.", 3000)
        return
    end

    local Passport = vRP.Passport(source)
    if not Passport then return end

    TriggerClientEvent("babystroller:doStore", source, id)
    BroadcastAllExcept("babystroller:unregister", source, id)

    vRP.GiveItem(Passport, "carrinhobebe", 1, true)
    TriggerClientEvent("inventory:Update", source, "Backpack")
    Strollers[id] = nil
end)

------------------------------------------------------------------------
-- CLEANUP ON DISCONNECT
------------------------------------------------------------------------
AddEventHandler("Disconnect", function(Passport, source)
    for id, s in pairs(Strollers) do
        if s.holderSource == source then
            s.holderSource = nil
            BroadcastState(id)
        end
        if s.passengerSource == source then
            s.passengerSource = nil
            BroadcastState(id)
        end
        if s.ownerSource == source and not s.holderSource and not s.passengerSource then
            BroadcastAll("babystroller:unregister", id)
            Strollers[id] = nil
        end
    end
end)

AddEventHandler("Connect", function(Passport, src)
    Citizen.Wait(3000)
    for id, s in pairs(Strollers) do
        if s.netId then
            TriggerClientEvent("babystroller:register", src, id, s.netId)
            TriggerClientEvent("babystroller:stateUpdate", src, id, s.holderSource ~= nil, s.passengerSource ~= nil)
        end
    end
end)

local Proxy  = module("vrp", "lib/Proxy")
local Tunnel = module("vrp", "lib/Tunnel")
vRP  = Proxy.getInterface("vRP")
vRPC = Tunnel.getInterface("vRP")

local spikes   = {}
local spikeSeq = 0

RegisterNetEvent("spike:placed")
AddEventHandler("spike:placed", function(x, y, z, heading)
    local source = source

    -- if not exports["cerberus"]:SafeEvent(source, "spike:placed", { time = 5 }) then
    --     return
    -- end

    local Passport = vRP.Passport(source)
    if not Passport then return end
    for _, s in pairs(spikes) do
        if s.passport == Passport then
            TriggerClientEvent("spike:deployFailed", source)
            return
        end
    end

    local took = vRP.TakeItem(Passport, Config.Item, 1, false)
    if not took then
        TriggerClientEvent("spike:deployFailed", source)
        return
    end

    spikeSeq = spikeSeq + 1
    local id = spikeSeq

    spikes[id] = { passport = Passport, source = source }
    TriggerClientEvent("spike:created", -1, id, x, y, z, heading, source)
end)

-- Player pressionou E para recolher
RegisterNetEvent("spike:pickup")
AddEventHandler("spike:pickup", function(id)
    local source = source

    if not exports["cerberus"]:SafeEvent(source, "spike:pickup", { time = 8 }) then
        return
    end

    local Passport = vRP.Passport(source)
    if not Passport then return end

    local spike = spikes[id]
    if not spike then
        return
    end
    if spike.passport ~= Passport then
        return
    end

    spikes[id] = nil
    vRP.GiveItem(Passport, Config.Item, 1, true)
    TriggerClientEvent("spike:destroyed", -1, id)
    TriggerClientEvent("Notify", source, "success", "Faixa de espinhos recolhida.", 3000)
end)

AddEventHandler("Disconnect", function(Passport, src)
    for id, spike in pairs(spikes) do
        if spike.source == src then
            spikes[id] = nil
            TriggerClientEvent("spike:destroyed", -1, id)
        end
    end
end)

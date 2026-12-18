local Tunnel = module("vrp", "lib/Tunnel")
local Proxy  = module("vrp", "lib/Proxy")
vRP       = Proxy.getInterface("vRP")
vKEYBOARD = Tunnel.getInterface("keyboard")

local TactGlasses = {}
Proxy.addInterface("tacticalglasses", TactGlasses)
Tunnel.bindInterface("tacticalglasses", TactGlasses)

local Frequencies = {}
local PlayerFreq  = {}


local function cleanup(source)
    local freq = PlayerFreq[source]
    if not freq then return end
    if Frequencies[freq] then
        Frequencies[freq][source] = nil
        if not next(Frequencies[freq]) then
            Frequencies[freq] = nil
        end
    end
    PlayerFreq[source] = nil
end


function TactGlasses.Activate(source, freq)
    freq = tonumber(freq)

    if not freq or freq < 1 or freq > Config.FREQUENCIES then
        TriggerClientEvent("Notify", source, "negado", "Frequência inválida. Use entre 1 e " .. Config.FREQUENCIES .. ".", 5000)
        return false
    end

    local Passport = vRP.Passport(source)
    if not Passport then return false end

    if not vRP.ConsultItem(Passport, Config.ITEM, 1) then
        TriggerClientEvent("Notify", source, "negado", "Você não possui os óculos táticos.", 5000)
        return false
    end

    cleanup(source)

    Frequencies[freq]         = Frequencies[freq] or {}
    Frequencies[freq][source] = true
    PlayerFreq[source]        = freq

    TriggerClientEvent("tacticalglasses:activated", source, freq)
    TriggerClientEvent("tacticalglasses:equipCinematic", source)
    TriggerClientEvent("Notify", source, "success", "Óculos ativados — Freq. " .. freq .. ".", 5000)
    return true
end

function TactGlasses.IsActive(source)
    return PlayerFreq[source] ~= nil
end

function TactGlasses.Deactivate(source)
    if not PlayerFreq[source] then return false end
    cleanup(source)
    TriggerClientEvent("tacticalglasses:deactivated", source)
    TriggerClientEvent("Notify", source, "important", "Óculos táticos desativados.", 5000)
    return true
end

RegisterNetEvent("tacticalglasses:requestDeactivate")
AddEventHandler("tacticalglasses:requestDeactivate", function()
    TactGlasses.Deactivate(source)
end)

RegisterNetEvent("tacticalglasses:ping")
AddEventHandler("tacticalglasses:ping", function(coords)
    local source = source

    local freq = PlayerFreq[source]
    if not freq or not Frequencies[freq] then return end
    if type(coords) ~= "vector3" then return end

    for s in pairs(Frequencies[freq]) do
        local ped = GetPlayerPed(s)
        if ped and ped ~= 0 then
            local playerCoords = GetEntityCoords(ped)
            if #(playerCoords - coords) <= Config.PING.MAX_RECEIVE_DIST then
                TriggerClientEvent("tacticalglasses:receivePing", s, coords, source)
            end
        end
    end
end)

AddEventHandler("Disconnect", function(Passport, Source)
    cleanup(Source)
end)

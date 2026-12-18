local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Tunnel.getInterface("vRP")
src = Tunnel.getInterface("booster")

func = {}
Tunnel.bindInterface("booster_client", func)

function func.getPosition()
	local x,y,z = table.unpack(GetEntityCoords(PlayerPedId(),true))
	return x,y,z
end

RegisterNetEvent("OpenBoostNui")
AddEventHandler("OpenBoostNui", function(boostState, lang, boostSince)
    nomesCarros = {}
    for carro, info in pairs(cfg.carros) do
        table.insert(nomesCarros, carro)
    end
    TransitionToBlurred(1000)
    SetNuiFocus(true,true)
    SendNUIMessage({
        setDisplay = true,
        cars = nomesCarros,
        state = boostState,
        boostSince = boostSince,
        titulo = lang.titulo,
        texto = lang.texto,
        logo = lang.logo
    })
end)

RegisterNUICallback("CloseBoostNui", function(data, cb)
    if data.action == "close" then
        TriggerScreenblurFadeOut(0)
        SetNuiFocus(false,false)
    end
end)

RegisterNUICallback("GetOptions", function(data, cb)
    local kid = false
    local car = ""
    
    for k,v in pairs(data.ped) do
        if v == "CRIANÇA" then kid = true end
    end

    for k,v in pairs(data.vehicle) do
        for a, b in pairs(cfg.carros) do
            if string.lower(a) == string.lower(v) then
                if kid then car = b.kidName else car = b.normalName end
                src.giveBoosterRewards(car, kid)
                break
            end
        end
    end
    
   
end)
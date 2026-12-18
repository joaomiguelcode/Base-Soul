local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

vCLIENT = {}
Tunnel.bindInterface(GetCurrentResourceName(), vCLIENT)

vSERVER = Tunnel.getInterface(GetCurrentResourceName())

local notify = true
local count = false
local countSeconds = 0

function vCLIENT.updateCalls()
    SendNUIMessage({update = vSERVER.getCalls()})
end

function vCLIENT.countTime()
    count = true
end

function vCLIENT.getTime()
    return config["Timeout"] - countSeconds
end

function vCLIENT.getNotify()
    return Notify
end

CreateThread(function()
    while true do
        local wait = 1000

        if count then
            countSeconds = countSeconds + 1
            wait = 1000

            if countSeconds >= config["Timeout"] then
                count = false
                countSeconds = 0
                wait = 1
            end
        end
        
        Wait(wait)
    end
end)

RegisterCommand("+openCall", function()
    if vSERVER.checkPermission() then
        SetNuiFocus(true, true)
        SendNUIMessage({open = true, update = vSERVER.getCalls()})
    end
end)

RegisterNUICallback("notify", function(data, cb)
    notify = not notify
    cb({notify = notify})

    if notify then
        TriggerEvent("Notify","sucess","Você ativou as notificações!","Sucesso",5000)
    else
        TriggerEvent("Notify","sucess","Você desativou as notificações!","important",5000)
    end
end)

RegisterNUICallback("accept", function(data)
    vSERVER._accept(data.id)
end)

RegisterNUICallback("close", function()
    SetNuiFocus(false, false)
end)

RegisterKeyMapping("+openCall", "", "keyboard", config["Bind"])
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRPC = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")

nuiOpen = false
currentTotemStation = nil

function OpenTotemInterface(payload)
    nuiOpen = true
    currentTotemStation = payload
    SetNuiFocus(true, true)
    SendNUIMessage({action = "setVisible", payload = true})
    SendNUIMessage({action = "openTotem", payload = payload})
end

function CloseTotemInterface()
    nuiOpen = false
    
    if currentTotemStation and currentTotemStation.restaurantId then
        TriggerServerEvent('ifood:releaseTotem', currentTotemStation.restaurantId)
    end
    
    currentTotemStation = nil
    SetNuiFocus(false, false)
    SendNUIMessage({action = "setVisible",payload = false})
    vRP.Destroy()

    local ped = PlayerPedId()
    ClearPedTasksImmediately(ped)
end

CreateThread(function()
    while true do
        Wait(100)
        if nuiOpen then
            if IsDisabledControlJustReleased(0, 322) then
                CloseTotemInterface()
            end
        end
    end
end)

RegisterNUICallback('closeNUI', function(data, cb)
    CloseTotemInterface()
    cb('ok')
end)

RegisterNUICallback('getTotemStock', function(data, cb)
    local result = lib.callback.await('ifood:getTotemStock', false, data)
    cb(result)
end)

RegisterNUICallback('getTotemStockStaff', function(data, cb)
    local result = lib.callback.await('ifood:getTotemStockStaff', false, data)
    cb(result)
end)

RegisterNUICallback('purchaseTotemItem', function(data, cb)
    local result = lib.callback.await('ifood:purchaseTotemItem', false, data)
    cb(result)
end)

RegisterNUICallback('totemDeposit', function(data, cb)
    local result = lib.callback.await('ifood:totemDeposit', false, data)
    cb(result)
end)

RegisterNUICallback('totemWithdraw', function(data, cb)
    local result = lib.callback.await('ifood:totemWithdraw', false, data)
    cb(result)
end)

RegisterNUICallback('canManageTotem', function(data, cb)
    local result = lib.callback.await('ifood:canManageTotem', false, data)
    cb(result)
end)

RegisterNUICallback('getTotemBank', function(data, cb)
    local result = lib.callback.await('ifood:getTotemBank', false, data)
    cb(result)
end)

RegisterNUICallback('totemBankAction', function(data, cb)
    local result = lib.callback.await('ifood:totemBankAction', false, data)
    cb(result)
end)

RegisterNUICallback('setMapWaypoint', function(data, cb)
    if not data.coordinates then 
        cb({success = false, message = "Coordenadas inválidas"})
        return 
    end
    
    local coords = data.coordinates
    
    if coords.x and coords.y and coords.x ~= 0 and coords.y ~= 0 then
        SetNewWaypoint(coords.x, coords.y)
        
        TriggerEvent('Notify', 'success', 'Localização marcada no mapa!', 3000)
        
        cb({success = true, message = "Localização marcada no mapa!"})
    else
        cb({success = false, message = "Coordenadas inválidas"})
    end
end)

RegisterNUICallback('getImagesURL', function(data, cb)
    local imageUrl = Config.TotemSettings.imageBaseUrl or "https://images.soulrpgg.com.br/soulimages/newImages"
    cb({ url = imageUrl })
end)



-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRPC = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")

local nuiOpen = false

function OpenPoliceActions()
    nuiOpen = true
    SetNuiFocus(true, true) 
    SendNUIMessage({action = 'setVisible',payload = true})
    
    TriggerServerEvent('police:requestData')
end

function ClosePoliceActions()
    nuiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({action = 'setVisible',payload = false})
    vRP._Destroy()
end

CreateThread(function()
    while true do
        wait = 999
        if nuiOpen then
            wait = 100
            if IsDisabledControlJustReleased(0, 322) then
                ClosePoliceActions()
            end
        end
        Wait(wait)
    end
end)

RegisterCommand('escalacao', function(source)
    if nuiOpen then
        ClosePoliceActions()
    else
        local hasPermission = lib.callback.await('police:checkPermission', false, {})
        
        if hasPermission then
            OpenPoliceActions()
            vRP._CreateObjects("amb@code_human_in_bus_passenger_idles@female@tablet@base","base","prop_cs_tablet",49,28422)
        else
            TriggerEvent("Notify","negado","Você não tem permissão para acessar o Painel de Escalação!")
        end
    end
end, false)

RegisterNetEvent("police:openEscalationSystem",function()
    if nuiOpen then
        ClosePoliceActions()
    else
        local hasPermission = lib.callback.await('police:checkPermission', false, {})
        
        if hasPermission then
            OpenPoliceActions()
            vRP._CreateObjects("amb@code_human_in_bus_passenger_idles@female@tablet@base","base","prop_cs_tablet",49,28422)
        else
            TriggerEvent("Notify","negado","Você não tem permissão para acessar o Painel de Escalação!")
        end
    end
end)

RegisterNetEvent('police:syncActions', function(actions)
    SendNUIMessage({
        action = 'syncActions',
        payload = actions
    })
end)

RegisterNetEvent('police:syncCurrentUser', function(userData)
    SendNUIMessage({
        action = 'syncCurrentUser',
        payload = userData
    })
end)

RegisterNetEvent('police:syncRobberyActions', function(robberyActions)
    SendNUIMessage({
        action = 'syncRobberyActions',
        payload = robberyActions
    })
end)

RegisterNUICallback('closeNUI', function(_, cb)
    ClosePoliceActions()
    cb({ ok = true })
end)

RegisterNUICallback('police:createAction', function(data, cb)
    local result = lib.callback.await('police:createAction', false, data)
    cb({ ok = result })
end)

RegisterNUICallback('police:applyToAction', function(data, cb)
    local result = lib.callback.await('police:applyToAction', false, data)
    cb({ ok = result })
end)

RegisterNUICallback('police:escalateUser', function(data, cb)
    local result = lib.callback.await('police:escalateUser', false, data)
    cb({ ok = result })
end)

RegisterNUICallback('police:removeUser', function(data, cb)
    local result = lib.callback.await('police:removeUser', false, data)
    cb({ ok = result })
end)

RegisterNUICallback('police:updateActionStatus', function(data, cb)
    local result = lib.callback.await('police:updateActionStatus', false, data)
    cb({ ok = result })
end)

RegisterNetEvent('police:connectToRadio')
AddEventHandler('police:connectToRadio', function(frequency)
    local freq = tonumber(frequency)
    if not freq then
        TriggerEvent("Notify","negado","Frequência inválida!")
        return
    end

    if GetResourceState("trig_radio") == "started" then
        local success = pcall(function()
            exports["trig_radio"]:JoinFrequency(freq,{ notify = false })
        end)

        if success then
            return
        end

        print('[actionmenu] Falha ao integrar com trig_radio, usando pma-voice como fallback.')
    end

    local pmaVoiceState = GetResourceState("pma-voice")

    if pmaVoiceState == "started" then
        exports["pma-voice"]:setRadioChannel(freq)
        TriggerEvent("hud:Radio", freq)
    else
        print('[actionmenu] Sistema de rádio não disponível!')
    end
end)

RegisterNUICallback('checkAdminPermission', function(data, cb)
    local result = lib.callback.await('checkAdminPermission', false, data)
    cb(result)
end)

RegisterNUICallback('checkFinalizePermission', function(data, cb)
    local result = lib.callback.await('checkFinalizePermission', false, data)
    cb(result)
end)

RegisterNUICallback('checkManageAnyActionPermission', function(data, cb)
    local result = lib.callback.await('checkManageAnyActionPermission', false, data)
    cb(result)
end)

RegisterNUICallback('police:notifyActionAvailable', function(data, cb)
    local result = lib.callback.await('police:notifyActionAvailable', false, data)
    cb(result)
end)

RegisterNUICallback('testCallback', function(data, cb)
    local result = lib.callback.await('testCallback', false, data)
    cb(result)
end)

RegisterNUICallback('blockID', function(data, cb)
    local result = lib.callback.await('blockID', false, data)
    cb(result)
end)

RegisterNUICallback('unblockID', function(data, cb)
    local result = lib.callback.await('unblockID', false, data)
    cb(result)
end)

RegisterNUICallback('getBlockedIDs', function(data, cb)
    local result = lib.callback.await('getBlockedIDs', false, data)
    cb(result)
end)

RegisterNUICallback('police:finalizeRobbery', function(data, cb)
    local result = lib.callback.await('police:finalizeRobbery', false, data)
    cb({ ok = result })
end)

RegisterNUICallback('police:updateMemberResponsibility', function(data, cb)
    local result = lib.callback.await('police:updateMemberResponsibility', false, data)
    cb({ ok = result })
end)

RegisterNUICallback('police:getUserStats', function(data, cb)
    local result = lib.callback.await('police:getUserStats', false, data)
    cb(result)
end)

RegisterNUICallback('police:getGlobalStats', function(data, cb)
    local result = lib.callback.await('police:getGlobalStats', false, data)
    cb(result)
end)

RegisterNUICallback('checkGraficsPermission', function(data, cb)
    local result = lib.callback.await('checkGraficsPermission', false, data)
    cb(result)
end)

RegisterNUICallback('getActionTypes', function(data, cb)
    local result = lib.callback.await('getActionTypes', false, data)
    cb(result)
end)

RegisterNUICallback('police:getActionStats', function(data, cb)
    local result = lib.callback.await('police:getActionStats', false, data)
    cb(result)
end)

RegisterNUICallback('police:requestDataUpdate', function(_, cb)
    TriggerServerEvent('police:requestData')
    cb({ ok = true })
end)


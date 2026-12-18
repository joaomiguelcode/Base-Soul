local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRPC = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")

local nuiOpen = false

-- ============================================
-- UI FUNCTIONS
-- ============================================

function OpenRacesTablet()
    if nuiOpen then return end
    
    nuiOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({action = "setVisible", payload = true})
    
    vRP.CreateObjects("amb@code_human_in_bus_passenger_idles@female@tablet@base","base","prop_cs_tablet",49,28422)
end

function CloseRacesTablet()
    if not nuiOpen then return end
    
    nuiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({action = "setVisible", payload = false})

    vRP.Destroy()
end

-- ============================================
-- ESC KEY HANDLER
-- ============================================

CreateThread(function()
    while true do
        Wait(100)
        if nuiOpen then
            if IsDisabledControlJustReleased(0, 322) then
                CloseRacesTablet()
            end
        end
    end
end)

-- ============================================
-- NUI CALLBACKS
-- ============================================

RegisterNUICallback('closeNUI', function(data, cb)
    CloseRacesTablet()
    cb('ok')
end)

RegisterNUICallback('getPlayerData', function(data, cb)
    local result = lib.callback.await('races:getPlayerData', false, {})
    cb(result)
end)

RegisterNUICallback('updateProfile', function(data, cb)
    local result = lib.callback.await('races:updateProfile', false, data)
    cb(result)
end)

RegisterNUICallback('getShopVehicles', function(data, cb)
    local result = lib.callback.await('races:getShopVehicles', false, {})
    cb(result)
end)

RegisterNUICallback('buyShopVehicle', function(data, cb)
    local index = type(data) == "table" and data.index or nil
    if type(index) ~= "number" then index = nil end
    local result = lib.callback.await('races:buyShopVehicle', false, index)
    cb(result)
end)

RegisterNUICallback('getActiveRaces', function(data, cb)
    local result = lib.callback.await('races:getActiveRaces', false, {})
    cb(result)
end)

RegisterNUICallback('getRaceHistory', function(data, cb)
    local result = lib.callback.await('races:getRaceHistory', false, {})
    cb(result)
end)

RegisterNUICallback('getLeaderboard', function(data, cb)
    local result = lib.callback.await('races:getLeaderboard', false, data or {})
    cb(result)
end)

RegisterNUICallback('startRaceCreation', function(data, cb)
    CloseRacesTablet()
    TriggerEvent('races:startCreation', data)
    cb({success = true})
end)

RegisterNUICallback('startGridEdit', function(data, cb)
    CloseRacesTablet()
    TriggerEvent('races:startGridEdit', data)
    cb({success = true})
end)

RegisterNUICallback('createRace', function(data, cb)
    local result = lib.callback.await('races:createRace', false, data)
    cb(result)
end)

RegisterNUICallback('getUserRaces', function(data, cb)
    local result = lib.callback.await('races:getUserRaces', false, data or {})
    cb(result)
end)

RegisterNUICallback('updateRace', function(data, cb)
    local result = lib.callback.await('races:updateRace', false, data)
    cb(result)
end)

RegisterNUICallback('deleteRace', function(data, cb)
    local wasOpen = nuiOpen
    if wasOpen then
        CloseRacesTablet()
        SetNuiFocus(false, false)
        Wait(100)
    end
    
    local confirmResult = lib.callback.await('races:requestConfirmation', false, "Tem certeza que deseja apagar esta corrida?")
    
    if confirmResult then
        local result = lib.callback.await('races:deleteRace', false, data)
        
        if wasOpen then
            Wait(100)
            OpenRacesTablet()
        end
        
        cb(result)
    else
        if wasOpen then
            Wait(100)
            OpenRacesTablet()
        end
        
        cb({success = false, message = "Operação cancelada"})
    end
end)

RegisterNUICallback('getRaceTopPlayers', function(data, cb)
    local result = lib.callback.await('races:getRaceTopPlayers', false, data)
    cb(result)
end)

RegisterNUICallback('markRaceOnMap', function(data, cb)
    local result = lib.callback.await('races:getActiveRaces', false, {})
    if result and result.success and result.races then
        local targetRace = nil
        for _, race in ipairs(result.races) do
            if race.id == data.raceId then
                targetRace = race
                break
            end
        end
        
        if targetRace then
            local startPos = targetRace.startPosition
            if type(startPos) == 'string' then
                startPos = json.decode(startPos)
            end
            
            if not startPos or not startPos.x then
                local startPositions = targetRace.startPositions
                if type(startPositions) == 'string' then
                    startPositions = json.decode(startPositions)
                end
                
                if startPositions and type(startPositions) == 'table' and #startPositions > 0 then
                    startPos = startPositions[1]
                end
            end
            
            if startPos and startPos.x and startPos.y then
                SetNewWaypoint(startPos.x, startPos.y)
                TriggerEvent('Notify', 'sucesso', 'Corrida "' .. targetRace.name .. '" marcada no mapa!', 5000)
                cb({success = true})
            else
                TriggerEvent('Notify', 'negado', 'Não foi possível marcar a corrida no mapa', 3000)
                cb({success = false, message = 'Posição inválida'})
            end
        else
            TriggerEvent('Notify', 'negado', 'Corrida não encontrada', 3000)
            cb({success = false, message = 'Corrida não encontrada'})
        end
    else
        TriggerEvent('Notify', 'negado', 'Erro ao buscar corridas', 3000)
        cb({success = false, message = 'Erro ao buscar corridas'})
    end
end)

RegisterNUICallback('joinRace', function(data, cb)
    local result = lib.callback.await('races:joinRace', false, data)
    cb(result)
end)

RegisterNUICallback('leaveRace', function(data, cb)
    LeaveRace()
    cb({success = true})
end)

RegisterNUICallback('startRace', function(data, cb)
    local result = lib.callback.await('races:startRace', false, data)
    cb(result)
end)

RegisterNUICallback('cancelRace', function(data, cb)
    local result = lib.callback.await('races:cancelRace', false, data)
    cb(result)
end)

-- ============================================
-- COMMANDS
-- ============================================

-- RegisterCommand('races', function()
--     if nuiOpen then
--         CloseRacesTablet()
--     else
--         local hasTablet = lib.callback.await('races:hasTabletItem', false)
--         if hasTablet then
--             OpenRacesTablet()
--         else
--             TriggerEvent('Notify', 'negado', 'Você precisa de um tablet de corrida para usar isso!', 5000)
--         end
--     end
-- end, false)

-- ============================================
-- EVENTS
-- ============================================

RegisterNetEvent('races:openTablet')
AddEventHandler('races:openTablet', function()
    local hasTablet = lib.callback.await('races:hasTabletItem', false)
    if hasTablet then
        OpenRacesTablet()
    else
        TriggerEvent('Notify', 'negado', 'Você precisa de um tablet de corrida para usar isso!', 5000)
    end
end)

RegisterNetEvent('races:closeTablet')
AddEventHandler('races:closeTablet', function()
    CloseRacesTablet()
end)

-- ============================================
-- INSUFFICIENT PLAYERS HANDLER
-- ============================================

RegisterNetEvent('races:insufficientPlayers')
AddEventHandler('races:insufficientPlayers', function()
    PlaySoundFrontend(-1, "CHECKPOINT_MISSED", "HUD_MINI_GAME_SOUNDSET", true)
    TriggerEvent('races:forceResetRace')
end)

-- ============================================
-- CLEANUP
-- ============================================

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    if nuiOpen then
        CloseRacesTablet()
    end
end)

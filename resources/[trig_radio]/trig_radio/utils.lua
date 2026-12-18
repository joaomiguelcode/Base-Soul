local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

if not IsDuplicityVersion() then
    src = {}
    Tunnel.bindInterface("trig_radio",src)
    local activeFrequency = 0
    local isTalking = false
    local talkingPlayers = {}
    local showRadioList = false

    function createObjects(dict,anim,prop,r,bone)
        vRP.createObjects(dict,anim,prop,r,bone) 
    end

    function removeObjects()
        vRP.removeObjects() 
    end
    
    RegisterNetEvent('activeFrequency',function(frequency)
        if frequency ~= 0 then
            exports["pma-voice"]:removePlayerFromRadio()
            exports["pma-voice"]:setRadioChannel(frequency)
            exports["pma-voice"]:setVoiceProperty('radioEnabled',true)
            TriggerServerEvent("trig_radio:joinedRadio", frequency)
        else
            exports["pma-voice"]:removePlayerFromRadio()
            exports["pma-voice"]:setVoiceProperty('radioEnabled',false)
            TriggerServerEvent("trig_radio:leftRadio", activeFrequency)
        end
        TriggerEvent("hud:Radio",parseInt(frequency))
        activeFrequency = frequency
    end)
    
    RegisterNetEvent('disconnectAllFrequencies',function()
        if activeFrequency > 0 then
            exports["pma-voice"]:removePlayerFromRadio()
            exports["pma-voice"]:setVoiceProperty('radioEnabled',false)
            TriggerServerEvent("trig_radio:leftRadio", activeFrequency)
            TriggerEvent("hud:Radio", 0)
            activeFrequency = 0
        end
    end)
    
    RegisterNetEvent('handleVolume',function(volume)
        exports["pma-voice"]:setRadioVolume(tonumber(volume))
        --MumbleSetVolumeOverride
    end)
    
    function src.GetAllFrequencys()
        return radioFrequencies
    end

    RegisterNetEvent("trig_radio:showTalking")
    AddEventHandler("trig_radio:showTalking", function(talking, userId, playerName)
        if talking then
            talkingPlayers[tostring(userId)] = {
                name = playerName,
                talking = true
            }
        else
            talkingPlayers[tostring(userId)] = nil
        end
    end)

    AddEventHandler('pma-voice:radioActive', function(talking)
        local ply = PlayerId()
        local userId = GetPlayerServerId(ply)
        
        if not talking then
            talkingPlayers[tostring(userId)] = nil
        end
        
        isTalking = talking
        TriggerServerEvent("trig_radio:playerTalking", talking, activeFrequency)
    end)

    RegisterCommand("list", function()
        if activeFrequency <= 0 then
            TriggerEvent("Notify", "error", "Você não está conectado a nenhuma frequência de rádio!")
            return
        end
        
        showRadioList = not showRadioList
        if showRadioList then
            TriggerEvent("Notify", "success", "Lista de usuários do rádio ativada")
        else
            TriggerEvent("Notify", "importante", "Lista de usuários do rádio desativada")
        end
    end, false)

    Citizen.CreateThread(function()
        while true do
            local sleep = 999
            
            if showRadioList and activeFrequency > 0 then
                local hasActiveSpeakers = false
                local yPos = 0.15


                    -- descomentar apenas caso queira testar como fica visualmente na tela
                -- for i = 1, 70 do
                --     local idTeste = "teste_" .. i
                --     talkingPlayers[idTeste] = {
                --         name = "Teste Jogador " .. i,
                --         talking = true
                --     }
                -- end
                
                for userId, data in pairs(talkingPlayers) do
                    if data.talking then
                        sleep = 0
                        hasActiveSpeakers = true
                        
                        SetTextScale(0.35, 0.35)
                        SetTextFont(4)
                        SetTextProportional(1)
                        SetTextColour(255, 255, 255, 255)
                        SetTextDropshadow(0, 0, 0, 0, 255)
                        SetTextEdge(2, 0, 0, 0, 150)
                        SetTextDropShadow()
                        SetTextOutline()
                        SetTextEntry("STRING")
                        SetTextCentre(0)
                        
                        local displayText = data.name == "Agente Dip" and "Agente Dip" or ("#" .. userId .. " " .. data.name)
                        AddTextComponentString(displayText)
                        DrawText(0.91, yPos)
                        
                        yPos = yPos + 0.035
                    end
                end
            end
            
            Wait(sleep)
        end
    end)

    Citizen.CreateThread(function()
        while true do
            Wait(1000)
            if GetEntityHealth(PlayerPedId()) <= 101 and activeFrequency > 0 then
                exports["pma-voice"]:removePlayerFromRadio()
                activeFrequency = 0
            end
        end    
    end)
else
    local radioUsers = {}

    RegisterServerEvent("trig_radio:playerTalking")
    AddEventHandler("trig_radio:playerTalking", function(talking, frequency)
        local source = source
        local user_id = vRP.getUserId(source)
        local identity = vRP.getUserIdentity(user_id)
        local VoiceName = ""
        
        if frequency > 0 then
            local players = exports["pma-voice"]:getPlayersInRadioChannel(frequency)

            if identity then
                if identity["name3"] and identity["name3"] ~= "" then
                    VoiceName = VoiceName .. identity["name3"]
                else
                    VoiceName = VoiceName .. identity.name.." "..identity.name2
                end

                if vRP.HasGroup(user_id, "DIP", 1) then
                    VoiceName = "Agente Dip"
                    user_id = -1
                end

                for playerSource, _ in pairs(players) do
                    TriggerClientEvent("trig_radio:showTalking", playerSource, talking, user_id, VoiceName)
                end
            end
        end
    end)

    RegisterServerEvent("trig_radio:leftRadio")
    AddEventHandler("trig_radio:leftRadio", function(frequency)
        local source = source
        local user_id = vRP.getUserId(source)
        
        if radioUsers[frequency] then
            radioUsers[frequency][user_id] = nil
            if next(radioUsers[frequency]) == nil then
                radioUsers[frequency] = nil
            end
        end
    end)

    RegisterServerEvent("trig_radio:joinedRadio")
    AddEventHandler("trig_radio:joinedRadio", function(frequency)
        local source = source
        local user_id = vRP.getUserId(source)
        local identity = vRP.getUserIdentity(user_id)
        
        if not radioUsers[frequency] then
            radioUsers[frequency] = {}
        end
        
        local VoiceName = ""
        if identity then
            if identity["name3"] and identity["name3"] ~= "" then
                VoiceName = VoiceName .. identity["name3"]
            else
                VoiceName = VoiceName .. identity.name.." "..identity.name2
            end
            
            radioUsers[frequency][user_id] = {
                source = source,
                name = VoiceName,
                talking = false
            }
        end
    end)

    -- RegisterCommand('radio',function(source)
    --     TriggerEvent('openRadio',source)
    -- end)

    local allowedGroups = {
        "Admin",
    }

    function canAcess(user_id)
        if user_id then
            for t,v in pairs(allowedGroups) do
                if vRP.hasPermission(user_id,v) then
                    return true
                end
            end
        end
        return false
    end
end

Framework = 'creativeNetwork' -- vrpex,creative

FrameworkCommands = { -- FAZER PREPARE TAMBEM
    ['vrpex'] = {
        getUserId = vRP.getUserId,
        getInventoryItemAmount = vRP.getInventoryItemAmount,
        createObjects = vRP.CarregarObjeto,
        removeObjects = vRP.removeObjects,
        hasPermission = vRP.hasPermission,
        getUserIdentity = vRP.getUserIdentity,
    },
    ['creativeNetwork'] = {
        getUserId = vRP.Passport,
        getInventoryItemAmount = vRP.InventoryItemAmount,
        createObjects = vRP.createObjects,
        removeObjects = removeObjects,
        hasPermission = vRP.hasGroup,
        getUserIdentity = vRP.Identity,
    },
    ['creativev3'] = {
        getUserId = vRP.getUserId,
        getInventoryItemAmount = vRP.getInventoryItemAmount,
        createObjects = vRP.createObjects,
        removeObjects = vRP.removeObjects,
    },
}

-- pma-voice > server > module > radio.lua
--[[ 
    function getPlayersInChannel(channel)
        if channel > 0 then
            return radioData[channel]
        end
    end
    exports("getPlayersInChannel",getPlayersInChannel) 
]]
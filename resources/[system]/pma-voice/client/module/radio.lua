local radioChannel = 0
local radioNames = {}

function syncRadioData(radioTable,localPlyRadioName)
    radioData = radioTable

    for tgt,enabled in pairs(radioTable) do
        if tgt ~= playerServerId then
            toggleVoice(tgt,enabled,"radio")
        end
    end

    radioNames[playerServerId] = localPlyRadioName
end

RegisterNetEvent("pma-voice:syncRadioData",syncRadioData)

function setTalkingOnRadio(plySource,enabled)
    toggleVoice(plySource,enabled,"radio")
    radioData[plySource] = enabled
end

RegisterNetEvent("pma-voice:setTalkingOnRadio",setTalkingOnRadio)

function addPlayerToRadio(plySource,plyRadioName)
    radioData[plySource] = false
    radioNames[plySource] = plyRadioName
    if radioPressed then
        playerTargets(radioData,MumbleIsPlayerTalking(PlayerId()) and callData or {})
    end
end

RegisterNetEvent("pma-voice:addPlayerToRadio",addPlayerToRadio)

function removePlayerFromRadio(plySource)
    if plySource == playerServerId then
        for tgt,_ in pairs(radioData) do
            if tgt ~= playerServerId then
                toggleVoice(tgt,false,"radio")
            end
        end

        radioNames = {}
        radioData = {}
        playerTargets(MumbleIsPlayerTalking(PlayerId()) and callData or {})
    else
        toggleVoice(plySource,false ,"radio")

        if radioPressed then
            playerTargets(radioData,MumbleIsPlayerTalking(PlayerId()) and callData or {})
        end

        radioData[plySource] = nil
        radioNames[plySource] = nil
    end
end

RegisterNetEvent("pma-voice:removePlayerFromRadio",removePlayerFromRadio)

function setRadioChannel(channel)
    radioEnabled = true
    type_check({ channel,"number" })
    TriggerServerEvent("pma-voice:setPlayerRadio",channel)
    radioChannel = tonumber(channel)

    sendUIMessage({ radioChannel = channel, radioEnabled = radioEnabled })
end

exports("setRadioChannel",setRadioChannel)
exports("SetRadioChannel",setRadioChannel)

exports("removePlayerFromRadio",function()
    radioEnabled = false
    setRadioChannel(0)
end)

exports("addPlayerToRadio",function(_radio)
    local radio = tonumber(_radio)
    if radio then
        setRadioChannel(radio)
    end
end)

-- ⭐ FUNÇÃO DE ANIMAÇÃO OTIMIZADA (verifica se já está carregada)
function LoadAnim(dict)
    if HasAnimDictLoaded(dict) then
        return true 
    end
    
    RequestAnimDict(dict)
    local timeout = 0
    while not HasAnimDictLoaded(dict) do
        Citizen.Wait(100)
        timeout = timeout + 100
        if timeout > 5000 then
            return false
        end
    end
    return true
end

local radioProp = nil
local radioPressed = false

local radioanim = "1"


RegisterNetEvent("wnRadio:GetRadio")
AddEventHandler("wnRadio:GetRadio",function()
	radioanim = exports["wnRadio"]:pmaradioanim()
end)

RegisterNetEvent("wnRadio:setAnimacao")
AddEventHandler("wnRadio:setAnimacao",function(animacao)
	radioanim = tostring(animacao)
end)


local radioAnims = {
    ["1"] = {
        dict = "random@arrests",
        anim = "generic_radio_chatter",
        blendIn = 8.0, blendOut = 0.0
    },
    -- ["2"] = {
    --     dict = "anim@male@holding_radio",
    --     anim = "holding_radio_clip",
    --     blendIn = 8.0, blendOut = 0.0,
    --     prop = { model = "prop_cs_hand_radio", bone = 28422, offset = {0.0750, 0.0230, -0.0230}, rot = {-90.0, 0.0, -59.9999} }
    -- },
    ["3"] = {
        dict = "pazeee@radiog@animations",
        anim = "pazeee@radiog@clip",
        blendIn = 8.0, blendOut = 0.0
    },
    ["4"] = {
        dict = "pazeee@radioh@animations",
        anim = "pazeee@radioh@clip",
        blendIn = 8.0, blendOut = 0.0
    },
    ["5"] = {
        dict = "pazeee@radiok@animations",
        anim = "pazeee@radiok@clip",
        blendIn = 8.0, blendOut = 0.0
    },
    ["6"] = {
        dict = "pazeee@radiol@animations",
        anim = "pazeee@radiol@clip",
        blendIn = 8.0, blendOut = 0.0
    },
    ["7"] = {
        dict = "pazeee@radiom@animations",
        anim = "pazeee@radiom@clip",
        blendIn = 8.0, blendOut = 0.0
    },
    ["8"] = {
        dict = "pazeee@radion@animations",
        anim = "pazeee@radion@clip",
        blendIn = 8.0, blendOut = 0.0
    },
    ["9"] = {
        dict = "pazeee@radioo@animations",
        anim = "pazeee@radioo@clip",
        blendIn = 8.0, blendOut = 0.0
    },
    -- ["10"] = {
    --     dict = "pazeee@radioa@animations",
    --     anim = "pazeee@radioa@clip",
    --     blendIn = 4.0, blendOut = 4.0,
    --     prop = { model = "prop_cs_hand_radio", bone = 57005, offset = {0.160, 0.060, -0.010}, rot = {-119.52, -157.824, 46.041} }
    -- },
    -- ["11"] = {
    --     dict = "pazeee@radiob@animations",
    --     anim = "pazeee@radiob@clip",
    --     blendIn = 4.0, blendOut = 4.0,
    --     prop = { model = "prop_cs_hand_radio", bone = 18905, offset = {0.141, 0.066, 0.0110}, rot = {-120.8, -33.752, -32.259} }
    -- },
    ["12"] = {
        dict = "pazeee@radioc@animations",
        anim = "pazeee@radioc@clip",
        blendIn = 4.0, blendOut = 4.0,
        prop = { model = "prop_cs_hand_radio", bone = 57005, offset = {0.160, 0.060, 0.0}, rot = {-119.52, -157.824, 46.041} }
    },
    ["13"] = {
        dict = "pazeee@radiod@animations",
        anim = "pazeee@radiod@clip",
        blendIn = 4.0, blendOut = 4.0,
        prop = { model = "prop_cs_hand_radio", bone = 18905, offset = {0.154, 0.067, 0.010}, rot = {-120.8, -33.752, -32.259} }
    },
    -- ["14"] = {
    --     dict = "pazeee@radioe@animations",
    --     anim = "pazeee@radioe@clip",
    --     blendIn = 4.0, blendOut = 4.0,
    --     prop = { model = "prop_cs_hand_radio", bone = 57005, offset = {0.160, 0.060, 0.0}, rot = {-119.52, -157.824, 46.041} }
    -- },
    -- ["15"] = {
    --     dict = "pazeee@radiof@animations",
    --     anim = "pazeee@radiof@clip",
    --     blendIn = 4.0, blendOut = 4.0,
    --     prop = { model = "prop_cs_hand_radio", bone = 18905, offset = {0.154, 0.067, 0.010}, rot = {-120.8, -33.752, -32.259} }
    -- },
    ["16"] = {
        dict = "pazeee@radioi@animations",
        anim = "pazeee@radioi@clip",
        blendIn = 4.0, blendOut = 4.0,
        prop = { model = "prop_cs_hand_radio", bone = 57005, offset = {0.160, 0.060, 0.0}, rot = {-119.52, -157.824, 46.041} }
    },
    ["17"] = {
        dict = "pazeee@radioj@animations",
        anim = "pazeee@radioj@clip",
        blendIn = 4.0, blendOut = 4.0,
        prop = { model = "prop_cs_hand_radio", bone = 57005, offset = {0.160, 0.060, 0.0}, rot = {-119.52, -157.824, 46.041} }
    },
    -- ["18"] = {
    --     dict = "pazeee@radiop@animations",
    --     anim = "pazeee@radiop@clip",
    --     blendIn = 4.0, blendOut = 4.0,
    --     prop = { model = "prop_cs_hand_radio", bone = 60309, offset = {0.120, 0.050, 0.190}, rot = {-59.618, -30.381, -72.701} }
    -- }
}
-- ⭐ PTT COM PROP + CONTROLES BLOQUEADOS
RegisterCommand("+radiotalk", function()
    local ped = PlayerPedId()
    local Ped = PlayerPedId()

    if IsPedSwimming(Ped) or LocalPlayer["state"]["Handcuff"] or IsPlayerFreeAiming(PlayerId()) then
        return
    end

    if not radioPressed and radioEnabled then
        if radioChannel > 0 then
            -- Sistema de voz
            playerTargets(radioData, MumbleIsPlayerTalking(PlayerId()) and callData or {})
            TriggerServerEvent("pma-voice:setTalkingOnRadio", true)
            radioPressed = true 
            playMicClicks(true)

            -- ⭐ EVENT PARA INTEGRAÇÕES (HUD, ETC)
            TriggerEvent("pma-voice:radioActive", true)

            -- ⭐ ANIMAÇÃO COM PROP (USANDO TABELA)
            local animData = radioAnims[radioanim] or radioAnims["1"]
            if animData then
                if LoadAnim(animData.dict) then
                    TaskPlayAnim(ped, animData.dict, animData.anim, animData.blendIn, animData.blendOut, -1, 49, 0, 0, 0, 0)
                    
                    if animData.prop then
                        local p = animData.prop
                        radioProp = CreateObject(p.model, 1.0, 1.0, 1.0, 1, 1, 0)
                        AttachEntityToEntity(radioProp, ped, GetPedBoneIndex(ped, p.bone), 
                            p.offset[1], p.offset[2], p.offset[3], 
                            p.rot[1], p.rot[2], p.rot[3], 
                            1, 0, 0, 0, 1, 1)
                    end
                end
            end

            -- ⭐ THREAD DE CONTROLE (SISTEMA DO SEGUNDO)
            CreateThread(function()
                while radioPressed do
                    Wait(0)
                    
                    -- Mantém controle do rádio ativo
                    SetControlNormal(0,249,1.0)
                    SetControlNormal(1,249,1.0)
                    SetControlNormal(2,249,1.0)
                    
                    -- Bloqueia ataques
                    DisableControlAction(0,24,true)   -- Attack
                    DisableControlAction(0,25,true)   -- Aim
                    DisableControlAction(0,257,true)  -- Attack 2
                    DisableControlAction(0,140,true)  -- Melee Light
                    DisableControlAction(0,142,true)  -- Melee Heavy
                end
            end)
        end
    end
end, false)

RegisterCommand("-radiotalk", function()
    local Ped = PlayerPedId()

    local ped = PlayerPedId()
    
    if IsPedSwimming(Ped) or LocalPlayer["state"]["Handcuff"] or IsPlayerFreeAiming(PlayerId()) then
        return
    end

    if (radioChannel > 0 or radioEnabled) and radioPressed then
        radioPressed = false 
        MumbleClearVoiceTargetPlayers(voiceTarget)
        playerTargets(MumbleIsPlayerTalking(PlayerId()) and callData or {})
        
        -- ⭐ EVENT DE DESATIVAÇÃO
        TriggerEvent("pma-voice:radioActive", false)
        
        playMicClicks(false)

        -- Para animação (usando tabela)
        local animData = radioAnims[radioanim] or radioAnims["1"]
        if animData then
            StopAnimTask(ped, animData.dict, animData.anim, -4.0)
        end


        TriggerServerEvent("pma-voice:setTalkingOnRadio", false)

        -- Deleta o prop
        if DoesEntityExist(radioProp) then
            DeleteObject(radioProp)
            radioProp = nil
        end
    end
end, false)

RegisterKeyMapping("+radiotalk", "Dialogar no rádio", "keyboard", "CAPITAL")

function syncRadio(Channel)
    radioChannel = tonumber(Channel)
end

RegisterNetEvent("pma-voice:clSetPlayerRadio", syncRadio)

local uiReady = promise.new()
function sendUIMessage(message)
    Citizen.Await(uiReady)
    SendNUIMessage(message)
end

RegisterNUICallback("uiReady", function(Data, Callback)
    uiReady:resolve(true)
    Callback("Ok")
end)
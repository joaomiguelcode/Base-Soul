local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")

local VSERVER = Tunnel.getInterface("trig_radio")
local Src = {}
Tunnel.bindInterface("trig_radio",Src)

local RadioFrequencies = {}
local PrivateFrequencys = {}
local IsUIOpen = false
local DefaultVolume = Config.defaultVolume

local SelectedAnimation = "random@arrests"

local AnimationDicts = {
    {name = "Padrão", dict = "random@arrests", clip = "generic_radio_chatter", bone = 28422, prop = false},
    {name = "Radio A", dict = "pazeee@radioa@animations", clip = "pazeee@radioa@clip", bone = 36029, prop = true},
    {name = "Radio B", dict = "pazeee@radiob@animations", clip = "pazeee@radiob@clip", bone = 36029, prop = true},
    {name = "Radio C", dict = "pazeee@radioc@animations", clip = "pazeee@radioc@clip", bone = 36029, prop = true},
    {name = "Radio D", dict = "pazeee@radiod@animations", clip = "pazeee@radiod@clip", bone = 36029, prop = true},
    {name = "Radio E", dict = "pazeee@radioe@animations", clip = "pazeee@radioe@clip", bone = 36029, prop = true},
    {name = "Radio F", dict = "pazeee@radiof@animations", clip = "pazeee@radiof@clip", bone = 36029, prop = true},
    {name = "Radio G", dict = "pazeee@radiog@animations", clip = "pazeee@radiog@clip", bone = 36029, prop = true},
    {name = "Radio H", dict = "pazeee@radioh@animations", clip = "pazeee@radioh@clip", bone = 36029, prop = true},
    {name = "Radio I", dict = "pazeee@radioi@animations", clip = "pazeee@radioi@clip", bone = 36029, prop = true},
    {name = "Radio J", dict = "pazeee@radioj@animations", clip = "pazeee@radioj@clip", bone = 36029, prop = true},
    {name = "Radio K", dict = "pazeee@radiok@animations", clip = "pazeee@radiok@clip", bone = 36029, prop = true},
    {name = "Radio L", dict = "pazeee@radiol@animations", clip = "pazeee@radiol@clip", bone = 36029, prop = true},
    {name = "Radio M", dict = "pazeee@radiom@animations", clip = "pazeee@radiom@clip", bone = 36029, prop = false},
    {name = "Radio N", dict = "pazeee@radion@animations", clip = "pazeee@radion@clip", bone = 36029, prop = false},
    {name = "Radio O", dict = "pazeee@radioo@animations", clip = "pazeee@radioo@clip", bone = 36029, prop = true},
    {name = "Radio P", dict = "pazeee@radiop@animations", clip = "pazeee@radiop@clip", bone = 36029, prop = true},
    {name = "Radio Q", dict = "radioflow@zacfreitas", clip = "radioflow_clip", bone = 36029, prop = true},
    {name = "Radio R", dict = "radioflow2@zacfreitas", clip = "radioflow2_clip", bone = 36029, prop = true},
    {name = "Radio S", dict = "anim@male@holding_radio", clip = "holding_radio_clip", bone = 28422, prop = true},
}

local SelectedClip = "generic_radio_chatter"
local SelectedBone = 28422
local SelectedProp = false

local DictToPmaId = {
    ["random@arrests"] = "1",
    ["anim@male@holding_radio"] = "2",
    ["pazeee@radiog@animations"] = "3",
    ["pazeee@radioh@animations"] = "4",
    ["pazeee@radiok@animations"] = "5",
    ["pazeee@radiol@animations"] = "6",
    ["pazeee@radiom@animations"] = "7",
    ["pazeee@radion@animations"] = "8",
    ["pazeee@radioo@animations"] = "9",
    ["pazeee@radioa@animations"] = "10",
    ["pazeee@radiob@animations"] = "11",
    ["pazeee@radioc@animations"] = "12",
    ["pazeee@radiod@animations"] = "13",
    ["pazeee@radioe@animations"] = "14",
    ["pazeee@radiof@animations"] = "15",
    ["pazeee@radioi@animations"] = "16",
    ["pazeee@radioj@animations"] = "17",
    ["pazeee@radiop@animations"] = "18",
    ["radioflow@zacfreitas"] = "19",
    ["radioflow2@zacfreitas"] = "20",
}

local function GetAnimData(dict)
    for _, anim in ipairs(AnimationDicts) do
        if anim.dict == dict then
            return anim.clip, anim.bone, anim.prop
        end
    end
    return "idle", 28422, false
end

local function ApplyPrivateFrequenciesList(list)
	PrivateFrequencys = {}
	if type(list) ~= "table" then return end
	for _, item in ipairs(list) do
		local f = tonumber(item.frequency)
		if f then PrivateFrequencys[f] = true end
	end
end

local function SetPrimaryFrequency(freq)
  local Frequencies = { freq }

  for _, frequency in ipairs(RadioFrequencies) do
    if tonumber(frequency) ~= freq then
      Frequencies[#Frequencies + 1] = frequency
    end
  end

  RadioFrequencies = Frequencies
end

local function JoinFrequency(frequency, options)
  local freq = tonumber(frequency)
  if type(options) ~= "table" then
    options = { notify = options == true }
  end

  if not freq or freq <= 0 then
    TriggerEvent("Notify",Notify.erro,"Frequência inválida!")
    return false
  end

  if PrivateFrequencys[freq] and not VSERVER.checkPrivate(freq) then
    TriggerEvent("Notify",Notify.aviso,"Frequência privada")
    return false
  end

  SetPrimaryFrequency(freq)
  TriggerEvent("activeFrequency",freq)
  AtualizeFrequencys()

  if options.notify then
    TriggerEvent("Notify","success","Você entrou na frequência "..freq)
  end

  return true
end

exports("JoinFrequency",JoinFrequency)

RegisterNetEvent("trig_radio:joinFrequency")
AddEventHandler("trig_radio:joinFrequency",function(frequency,options)
  JoinFrequency(frequency,options)
end)

RegisterNetEvent("trig_radio:privateFrequencies")
AddEventHandler("trig_radio:privateFrequencies", function(list)
	ApplyPrivateFrequenciesList(list)
end)

RegisterNetEvent("trig_radio:privateFrequenciesChunk")
AddEventHandler("trig_radio:privateFrequenciesChunk", function(chunk)
	if type(chunk) ~= "table" or not chunk.action then return end
	local action, freq, oldFreq, name = chunk.action, tonumber(chunk.frequency), tonumber(chunk.oldFrequency), chunk.name
	if action == "add" and freq then
		PrivateFrequencys[freq] = true
	elseif action == "update" then
		if oldFreq then PrivateFrequencys[oldFreq] = nil end
		if freq then PrivateFrequencys[freq] = true end
	elseif action == "delete" and freq then
		PrivateFrequencys[freq] = nil
	end
end)

CreateThread(function()
	Wait(500)
	TriggerServerEvent("trig_radio:requestPrivateFrequencies")
end)

AddEventHandler("gameEventTriggered",function(event,args)
    if event ~= "CEventNetworkEntityDamage" then return end

    local ped = args[1]
    if ped == PlayerPedId() and GetEntityHealth(ped) <= 101 then
        ForceCloseRadio()
    end
end)

RegisterNetEvent("radio:outServers")
AddEventHandler("radio:outServers", function()
    ForceCloseRadio()
    TriggerEvent("disconnectAllFrequencies")
end)

function ForceCloseRadio()
  if #RadioFrequencies > 0 or IsUIOpen then
    RadioFrequencies = {}

    if IsUIOpen then
      IsUIOpen = false
      SetNuiFocus(false,false)
    end

    SendNUIMessage({ "handleUI",false })
    AtualizeFrequencys()
    RemoveRadioAnimation()

    TriggerEvent("Notify",Notify.aviso,"Você foi desconectado de todas as frequências")
    TriggerEvent("activeFrequency",0)
  end
end

RegisterNUICallback("addFrequency",function(data,cb)
  local freq = parseInt(data.frequency)

  if #RadioFrequencies >= Config.maxFrequencys and not VSERVER.checkAcess() then
    return TriggerEvent("Notify",Notify.aviso,"Você atingiu o limite máximo de frequências")
  end

  if PrivateFrequencys[freq] and not VSERVER.checkPrivate(freq) then
    return TriggerEvent("Notify",Notify.aviso,"Frequência privada")
  end

  TriggerEvent("activeFrequency",freq)
  TriggerEvent("Notify","success","Você entrou na frequência "..freq)

  table.insert(RadioFrequencies,freq)
  cb(true)
end)

RegisterNUICallback("atualizeFrequencys",function(data,cb)
  if data.direction and #RadioFrequencies > 0 then
    HandlePosition(data.direction)
  else
    RadioFrequencies = data.frequencys
    TriggerEvent("activeFrequency",0)
  end
  cb(true)
end)

RegisterNUICallback("handleVolume",function(data,_)
  local volume = parseInt(data.volume)
  DefaultVolume = volume
  TriggerEvent("handleVolume",volume)
end)

RegisterNUICallback("closeUI",function(data,cb)
  HandleUI(false)
  cb(true)
end)

RegisterNUICallback("muteSound",function(data,_)
  local volume = data.mute and 0 or DefaultVolume
  TriggerEvent("handleVolume",volume)

  if not data.mute then
    SendNUIMessage({ "resetCacheVolume",DefaultVolume })
  end
end)

local RadioProp = nil
local AnimationPending = false

function ApplyRadioAnimation()
    AnimationPending = true
    Citizen.CreateThread(function()
        local ped = PlayerPedId()

        ClearPedTasks(ped)
        if RadioProp and DoesEntityExist(RadioProp) then
            DeleteEntity(RadioProp)
            RadioProp = nil
        end

        RequestAnimDict(SelectedAnimation)
        while not HasAnimDictLoaded(SelectedAnimation) do
            if not AnimationPending then return end
            Citizen.Wait(0)
        end

        if not AnimationPending then return end
        TaskPlayAnim(ped, SelectedAnimation, SelectedClip, 8.0, 0.0, -1, 49, 1.0, false, false, false)

        if SelectedProp then
            local model = GetHashKey("prop_cs_hand_radio")
            RequestModel(model)
            while not HasModelLoaded(model) do
                if not AnimationPending then return end
                Citizen.Wait(0)
            end

            if not AnimationPending then return end
            local bone = GetPedBoneIndex(ped, SelectedBone)
            RadioProp = CreateObject(model, 0.0, 0.0, 0.0, true, true, false)
            AttachEntityToEntity(RadioProp, ped, bone, 0.0950, 0.0430, 0.0230, -90.0, 0.0, -60.0, true, true, false, true, 1, true)
        end
    end)
end

function RemoveRadioAnimation()
    AnimationPending = false
    local ped = PlayerPedId()
    ClearPedTasks(ped)
    if RadioProp and DoesEntityExist(RadioProp) then
        DeleteEntity(RadioProp)
        RadioProp = nil
    end
end

RegisterNUICallback("selectAnimation", function(data, cb)
    if data.animation then
        SelectedAnimation = data.animation
        SelectedClip, SelectedBone, SelectedProp = GetAnimData(data.animation)

        local pmaId = DictToPmaId[data.animation] or "1"
        TriggerEvent("wnRadio:setAnimacao", pmaId)

        if IsUIOpen and not IsPedInAnyVehicle(PlayerPedId()) then
            ApplyRadioAnimation()
        end
    end
    cb(true)
end)

function HandleUI(state)
  IsUIOpen = state
  SetNuiFocus(state,state)

  if state then
    SendNUIMessage({ "handleUI",state,RadioFrequencies })
    SendNUIMessage({ "setAnimations",AnimationDicts,SelectedAnimation })

    if not IsPedInAnyVehicle(PlayerPedId()) then
      ApplyRadioAnimation()
    end
  else
    SendNUIMessage({ "handleUI",false })
    RemoveRadioAnimation()
  end
end

RegisterNUICallback("getPlayersInChannel",function(data,cb)
  if VoipType ~= "pma" then return end
  cb(VSERVER.getPlayersInChannel(data))
end)

function Src.openInterface()
  local ped = PlayerPedId()
  if GetEntityHealth(ped) > 101 then
    HandleUI(true)
  end
end

RegisterKeyMapping(Commands.name.." up","Ativar control","keyboard",Commands.binds[1])
RegisterKeyMapping(Commands.name.." down","Ativar control","keyboard",Commands.binds[2])

RegisterCommand("handleRadioDirection",function(_,args)
  if args[1] then
    HandlePosition(args[1])
  end
end)

function HandlePosition(direction)
  if not RadioFrequencies[1] then return end

  local step = (direction == "up" and 1) or (direction == "down" and -1) or 0
  if step == 0 then return end

  local target = RadioFrequencies[1]
  local skippedPrivate = false
  local safety = 0

  while true do
    target = target + step
    if target < 1 then return end

    safety = safety + 1
    if safety > 1000 then return end

    if PrivateFrequencys[target] and not VSERVER.checkPrivate(target) then
      skippedPrivate = true
    else
      break
    end
  end

  RadioFrequencies[1] = target

  if skippedPrivate then
    TriggerEvent("Notify",Notify.aviso,"Frequência privada foi ignorada.")
  end

  TriggerEvent("activeFrequency",RadioFrequencies[1])
  TriggerEvent("Notify","success","Frequência "..RadioFrequencies[1].." foi ativada.")
  AtualizeFrequencys()
end

function AtualizeFrequencys()
  SendNUIMessage({ "atualizeFrequency",RadioFrequencies })
end

Citizen.CreateThread(function()
  Wait(1000)
  SendNUIMessage({ "setServerName",Config.serverName })
end)


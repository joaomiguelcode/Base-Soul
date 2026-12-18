local eventCache = { state = false, updatedAt = 0 }

function isPlayingEvent()
	local timeNow = GetGameTimer()

	if timeNow > (eventCache.updatedAt + 1000) then
		eventCache.state = LocalPlayer.state.inPvp or LocalPlayer.state.inLateGame
		eventCache.updatedAt = timeNow
	end
	
	return eventCache.state
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Soul = {}
Tunnel.bindInterface("paramedic",Soul)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Damaged = {}
local Injuried = GetGameTimer()
-----------------------------------------------------------------------------------------------------------------------------------------
-- GAMEEVENTTRIGGERED
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("gameEventTriggered",function(name,Message)
    if isPlayingEvent() then return end 
    
	if LocalPlayer["state"]["Active"] and name == "CEventNetworkEntityDamage" and PlayerPedId() == Message[1] then
		if GetGameTimer() >= Injuried then
			if not IsPedInAnyVehicle(Message[1]) and GetEntityHealth(Message[1]) > 100 then
				Injuried = GetGameTimer() + 1000

				local Hit,Mark = GetPedLastDamageBone(Message[1])
				if Hit and not Damaged[Mark] and Mark ~= 0 then
					Damaged[Mark] = true
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PARAMEDIC:RESET
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("paramedic:Reset")
AddEventHandler("paramedic:Reset",function()
	Damaged = {}
	Injuried = GetGameTimer()
	ClearPedBloodDamage(PlayerPedId())
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- OXYCONTIN
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Oxycontin()
	Damaged = {}
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PARAMEDIC:INJURIES
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("paramedic:Injuries")
AddEventHandler("paramedic:Injuries",function()
	local Wounds = 0
	local Injuries = ""
	local Damages = false

	for Number,_ in pairs(Damaged) do
		if not Damages then
			Injuries = Injuries .. "<b>Danos Superficiais:</b><br>"
			Damages = true
		end

		Wounds = Wounds + 1
		Injuries = Injuries .. "<b>" .. Wounds .. "</b>: " .. Bone(Number) .. "<br>"
	end

	if Injuries == "" then
		TriggerEvent("Notify","default","Nenhum ferimento encontrado.",false,5000)
	else
		TriggerEvent("Notify","default",Injuries,"Seus ferimentos",10000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ISINBED
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local isInBed = IsEntityPlayingAnim(ped, "anim@gangops@morgue@table@", "body_search", 3)
		
        if LocalPlayer["state"]["InBed"] ~= isInBed then
            LocalPlayer["state"]:set("InBed", isInBed, true)
        end
        
        Wait(1000)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DIAGNOSTIC
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Diagnostic()
	return Damaged
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- PEGAR O JOGADOR DESACORDADO MAIS PRÓXIMO
-----------------------------------------------------------------------------------------------------------------------------------------
function getNearestDowned()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)

    local nearest = nil
    local nearestDist = 3.0

    for _, id in ipairs(GetActivePlayers()) do
        local targetPed = GetPlayerPed(id)
        local targetId  = GetPlayerServerId(id)

        if targetPed ~= ped then
            if GetEntityHealth(targetPed) <= 100 then
                local dist = #(coords - GetEntityCoords(targetPed))
                if dist <= nearestDist then
                    nearest = targetId
                    nearestDist = dist
                end
            end
        end
    end

    return nearest
end

RegisterNetEvent("paramedic:UseAdrenaline")
AddEventHandler("paramedic:UseAdrenaline", function()
    local target = getNearestDowned()
    if target then 
        TriggerServerEvent("paramedic:UseAdrenaline", target)
    else
        TriggerEvent("Notify","negado","Nenhum paciente inconsciente por perto.",5000)
    end
end)

RegisterNetEvent("paramedic:UseDefib")
AddEventHandler("paramedic:UseDefib", function()
    local target = getNearestDowned()
    if target then 
        TriggerServerEvent("paramedic:UseDefib", target)
    else
        TriggerEvent("Notify","negado","Nenhum paciente inconsciente por perto.",5000)
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- BIOTRACKER:REVIVE (CLIENT)
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("paramedic:BioTrackerRevive")
AddEventHandler("paramedic:BioTrackerRevive", function()
    local target = getNearestDowned()
    if target then 
        TriggerServerEvent("paramedic:BioTrackerRevive", target)
    else
        TriggerEvent("Notify","negado","Nenhum paciente inconsciente por perto.",5000)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PARAMEDIC:UNCONSCIOUSALERT / REMOVEUNCONSCIOUSBLIP
-----------------------------------------------------------------------------------------------------------------------------------------
local UnconsciousBlips = {}

local function blipKey(x, y, z)
	return tostring(x) .. "," .. tostring(y) .. "," .. tostring(z)
end

RegisterNetEvent("paramedic:UnconsciousAlert")
AddEventHandler("paramedic:UnconsciousAlert", function(x, y, z)
	if not x or not y or not z then return end

	TriggerEvent("sounds:Private", "alertbombeiro", 0.4)

	local blip = AddBlipForCoord(x, y, z)
	if blip and blip ~= 0 then
		SetBlipSprite(blip, 61)
		SetBlipColour(blip, 1)
		SetBlipScale(blip, 0.7)
		SetBlipAsShortRange(blip, false)
		BeginTextCommandSetBlipName("STRING")
		AddTextComponentString("ALERTA: Cidadão Desmaiado")
		EndTextCommandSetBlipName(blip)

		local key = blipKey(x, y, z)
		UnconsciousBlips[key] = blip

		SetTimeout(120000, function()
			if UnconsciousBlips[key] and DoesBlipExist(UnconsciousBlips[key]) then
				RemoveBlip(UnconsciousBlips[key])
			end
			UnconsciousBlips[key] = nil
		end)
	end
end)

RegisterNetEvent("paramedic:RemoveUnconsciousBlip")
AddEventHandler("paramedic:RemoveUnconsciousBlip", function(x, y, z)
	if not x or not y or not z then return end
	local key = blipKey(x, y, z)
	local blip = UnconsciousBlips[key]
	if blip and DoesBlipExist(blip) then
		RemoveBlip(blip)
	end
	UnconsciousBlips[key] = nil
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- PARAMEDIC:PLAYMEDICALEMOTE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("paramedic:PlayMedicalEmote")
AddEventHandler("paramedic:PlayMedicalEmote", function(EmoteName)
	if type(EmoteName) ~= "string" or EmoteName == "" then
		return
	end

	local ResourceName = "WC_EMOTES_V7"
	if GetResourceState(ResourceName) ~= "started" then
		TriggerEvent("Notify", "negado", "Sistema de animações indisponível.", 4000)
		return
	end

	exports[ResourceName]:EmoteCommandStart(string.lower(EmoteName), 0)
end)
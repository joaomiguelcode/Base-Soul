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
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Soul = {}
Tunnel.bindInterface("survival",Soul)
local vSERVER = Tunnel.getInterface(GetCurrentResourceName())
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Death = false
local Killer = nil
local Vips = nil
local DeathTimer = 600
local PedArmour = {}
local Cooldown = GetGameTimer()
local deathCode = nil
local TencodeShown = false

-----------------------------------------------------------------------------------------------------------------------------------------
-- GENERATE DEATH CODE
-----------------------------------------------------------------------------------------------------------------------------------------
function GenerateDeathCode()
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local code = ""
    for i = 1, 7 do
        local rand = math.random(1, #chars)
        code = code .. chars:sub(rand, rand)
    end
    return code
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADSYSTEM
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
    SetNuiFocus(false,false)

	while true do
		local TimeDistance = 999

		if LocalPlayer["state"]["Active"] and not LocalPlayer["state"]["Arena"] and not isPlayingEvent() then

			local Ped = PlayerPedId()
            if GetEntityHealth(Ped) <= 100 or Death then
                if not Death then
                    Death = true
                    TencodeShown = false

                    deathCode = GenerateDeathCode()

                    TriggerEvent("survival:PlayerDied", deathCode)
                    -- TriggerServerEvent("survival:DeathClearAction")

                    local Coords = GetEntityCoords(Ped)
					NetworkResurrectLocalPlayer(Coords,0.0)

					LocalPlayer["state"]["Invincible"] = true
					SetEntityInvincible(Ped,true)
					SetEntityHealth(Ped,100)

					TriggerEvent("radio:outServers")

					if LocalPlayer["state"]["Route"] < 900000 then
						DeathTimer, Vips = vSERVER.DeathTimers()

						TriggerEvent("hud:RemoveHood")
						TriggerEvent("hud:ScubaRemove")
						
						TriggerEvent("inventory:Cancel")
						TriggerEvent("inventory:CleanWeapons")
						local killedByWeapon = (GetPedCauseOfDeath(Ped) ~= 0)
						TriggerServerEvent("paramedic:bloodDeath", killedByWeapon)
					else
						DeathTimer = 5
					end

					if LocalPlayer.state["InAirDrop"] then
						DeathTimer = 90
					end

                    -- DeathTimer = 5
					
					SendNUIMessage({ action = "open", seconds = DeathTimer, vips = Vips, deathCode = deathCode })
					-- SetNuiFocus(true,true)
					TriggerEvent("hud:SetMainHud",false)
					NetworkSetVoiceActive(false)
					TriggerServerEvent("pma-voice:toggleMute", true)
					TriggerEvent("inventory:preventWeapon",false)
					TriggerServerEvent("survival:ArmourCooldown")
					SetPedCanRagdoll(Ped, true)
					SetPedToRagdoll(Ped, 5000, 5000, 0, 0, 0, 0)
					TriggerEvent("inventory:Close")
					TriggerServerEvent("inventory:biotracker")
                    exports.inventory:playerSurvivalBlock()

				else 
					TimeDistance = 1
					SetEntityHealth(Ped,100)

					DisableControlAction(1,18,true)
					DisableControlAction(1,22,true)
					DisableControlAction(1,24,true)
					DisableControlAction(1,25,true)
					DisableControlAction(1,68,true)
					DisableControlAction(1,70,true)
					DisableControlAction(1,91,true)
					DisableControlAction(1,69,true)
					DisableControlAction(1,75,true)
					DisableControlAction(1,140,true)
					DisableControlAction(1,142,true)
					DisableControlAction(1,257,true)
					DisablePlayerFiring(Ped,true)

					SetPedCanRagdoll(Ped, true)
					SetPedToRagdoll(Ped, 5000, 5000, 0, 0, 0, 0)

					if IsPedInAnyVehicle(Ped) then
						local Vehicle = GetVehiclePedIsUsing(Ped)
						if GetPedInVehicleSeat(Vehicle,-1) == Ped then
							SetVehicleEngineOn(Vehicle,false,true,true)
						end
					end

					if GetGameTimer() >= Cooldown then
						Cooldown = GetGameTimer() + 1000

						if DeathTimer > 0 then
							DeathTimer = DeathTimer - 1
						end

						if DeathTimer == 0 and Death and not TencodeShown then
							if LocalPlayer["state"]["Police"] or LocalPlayer["state"]["Dip"] or LocalPlayer["state"]["PoliceNorte"] then
								if not LocalPlayer["state"]["Commands"] and not LocalPlayer["state"]["Handcuff"] and LocalPlayer["state"]["Route"] < 900000 then
									SendNUIMessage({ action = "showTencode" })
									TencodeShown = true
								end
							end
						end
					end
				end
			end
		end

		Wait(TimeDistance)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKDEATH
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.CheckDeath()
	if Death and DeathTimer <= 0 then
		return true
	end
	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- RESPAWN
-----------------------------------------------------------------------------------------------------------------------------------------
function Respawn()
	Death = false
	TencodeShown = false

    local ped = PlayerPedId()
	
	ClearPedTasks(ped)
	NetworkSetFriendlyFireOption(true)
	ClearPedBloodDamage(ped)
	SetEntityHealth(ped,200)
	SetEntityInvincible(ped,false)
	LocalPlayer["state"]["Invincible"] = false

	TriggerEvent("paramedic:Reset")
	TriggerEvent("inventory:CleanWeapons")
	LocalPlayer["state"]["Handcuff"] = false
	NetworkSetVoiceActive(true)
	TriggerServerEvent("pma-voice:toggleMute", false)

	
	local pedcds = GetEntityCoords(ped)
	TriggerEvent('safezone:postDead', pedcds)

    RespawnInAirDrop()

	DoScreenFadeOut(0)
	SetNuiFocus(false,false)
	TriggerEvent("hud:Active",true)
	SendNUIMessage({ action = "close" })
    SendNUIMessage({ action = "hideTencode" })
    DeathTimer = 600

	Wait(1000)
	DoScreenFadeIn(1000)
end

function RespawnInAirDrop()
	local ped = PlayerPedId()
	if not LocalPlayer.state["InAirDrop"] then
        local respawnCoords = vSERVER.GetRespawn()
		SetEntityCoords(ped,respawnCoords)
	else
		SetEntityCoords(ped,-1762.83,-262.39,48.24)
		LocalPlayer.state["InAirDrop"] = false
	end
end

Soul.Respawn = Respawn
-----------------------------------------------------------------------------------------------------------------------------------------
-- REVIVE
-----------------------------------------------------------------------------------------------------------------------------------------
exports("Revive", function(Health)
    local Ped = PlayerPedId()

    SetEntityHealth(Ped, Health)
    SetEntityInvincible(Ped, false)
    LocalPlayer["state"]["Invincible"] = false

    if Death then
        Death = false
        TencodeShown = false
        DeathTimer = 600
        deathCode = nil
        SendNUIMessage({ action = "hideTencode" })

        ClearPedTasks(Ped)
        ClearPedBloodDamage(Ped)
        SetNuiFocus(false,false)
        SendNUIMessage({ action = "close" })
        LocalPlayer["state"]:set("LastDeath", {}, true)
		LocalPlayer.state["InAirDrop"] = false

        if LocalPlayer["state"]["Route"] < 900000 then
            TriggerEvent("paramedic:Reset")
            TriggerServerEvent("pma-voice:toggleMute", false)
        end
		NetworkSetVoiceActive(true)

        TriggerEvent("hud:Active", true)
        NetworkSetVoiceActive(true)
    end
end)

exports("GetDeathCode", function()
    return deathCode
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- REVIVE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Revive(Health)
    exports["survival"]:Revive(Health)
    Death = false
    DeathTimer = 600
    deathCode = nil
    TencodeShown = false
    SendNUIMessage({ action = "hideTencode" })
    SetEntityHealth(PlayerPedId(), Health)
    SetEntityInvincible(PlayerPedId(), false)
    LocalPlayer["state"]["Invincible"] = false
	LocalPlayer.state["InAirDrop"] = false
    TriggerEvent("hud:Active", true)
    NetworkSetVoiceActive(true)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- RESPAWN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNuiCallback("respawn",function(data,cb)
    local wasInAirDrop = LocalPlayer.state["InAirDrop"]
    local deathCoords = GetEntityCoords(PlayerPedId())
    local status, resp = pcall(Respawn)
    if not status then
        TriggerServerEvent("survival:NotRespawn", resp)
    end
    TriggerServerEvent("survival:RespawnGG", wasInAirDrop, deathCoords, deathCode)
    ThredRespaw()
    cb("Ok")
end)

local MaxChecks = 5
local ThreadRespaw = false

function ThredRespaw()
    if ThreadRespaw then return end
    ThreadRespaw = true
    Wait(3000)
    CreateThread(function()
        while GetEntityHealth(PlayerPedId()) <= 101 do
            MaxChecks = MaxChecks - 1
            if MaxChecks <= 0 then
                MaxChecks = 5
                TriggerServerEvent("survival:NotRespawn")
                break
            end
            Respawn()
            Wait(2000)
        end
        ThreadRespaw = false
    end)
end

RegisterNUICallback("SetNuiFocus",function(data)
    SetNuiFocus(true,true)
end)

RegisterNUICallback("sendCode", function(data, cb)
	local tencodeInformations = { 
		["QTI"] = "1",
		["QTH"] = "2",
		["QRR"] = "3",
		["QRT"] = "4",
	}
	
	if data and data["code"] and tencodeInformations[data["code"]] then
		TriggerServerEvent("dynamic:Tencode", tencodeInformations[data["code"]])
	end
	cb("Ok")
end)

RegisterNetEvent("RespawnItem")
AddEventHandler("RespawnItem", function()
    local wasInAirDrop = LocalPlayer.state["InAirDrop"]
    local deathCoords = GetEntityCoords(PlayerPedId())
    DeathTimer = 0
    Soul.Respawn()
    TriggerServerEvent("survival:RespawnGG", wasInAirDrop, deathCoords, deathCode)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- REDUCETIME
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("reduceTime")
AddEventHandler("reduceTime", function()
	if DeathTimer > 30 then
		DeathTimer = 30
		SendNUIMessage({ action = "open", seconds = 30, vips = Vips, deathCode = deathCode })
	end
end)
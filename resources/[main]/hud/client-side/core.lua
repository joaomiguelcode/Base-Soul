local eventCache = { state = false, updatedAt = 0 }

function isPlayingEvent()
	local timeNow = GetGameTimer()

	if timeNow > (eventCache.updatedAt + 1000) then
		eventCache.state = LocalPlayer.state.inPvp or LocalPlayer.state.inLateGame
		eventCache.updatedAt = timeNow
	end

	return eventCache.state
end

local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRPS = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")

Hypex = {}
Tunnel.bindInterface("hud", Hypex)
vSERVER = Tunnel.getInterface("hud")

Display = true

local Hood = false
local Road = ""
local Gemstone = 0
local Crossing = ""

local Health = 100
local Armour = 0
local Oxygen = 10.0

local Thirst = 100
local ThirstTimer = 0

local Hunger = 100
local HungerTimer = 0

local Wanted = 0
local WantedTimer = 0

local Reposed = 0
local ReposedTimer = 0

local Luck = 0
local LuckTimer = 0

local Dexterity = 0
local DexterityTimer = 0

local Energetic = 0
local EnergeticTimer = 0

local PersonalTimeActive = false
local PersonalHours = 12
local PersonalMinutes = 0
local PersonalWeather = 'EXTRASUNNY'

local currentPassport = 0

local cacheInfos = {
	Health = 100,
	Armour = 0,
	Clock = {0,0},
	Body = false,
	lastCoords = vec3(0,0,0)
}

function SendHud(action, data)
	SendNUIMessage({ action = action, data = data })
end

function clamp(value)
	return math.floor(math.max(0, math.min(100, value or 0)))
end

CreateThread(function()
	while not LocalPlayer['state']['Active'] do
		Wait(500)
	end
	Wait(500)
	while true do
		if LocalPlayer["state"]["Active"] then
			local Ped = PlayerPedId()
			if IsPauseMenuActive() then
				if cacheInfos['Body'] ~= false then
					SendHud("hide:hud")
					cacheInfos['Body'] = false
				end
			else
				local pedHealth = GetEntityHealth(Ped)
				if Display then
					if cacheInfos['Body'] ~= true then
						SendHud("show:hud")
						cacheInfos['Body'] = true
					end

					local Armouring = GetPedArmour(Ped)
					local Healing = pedHealth - 100
					local CurrentOxygen = GetPlayerUnderwaterTimeRemaining(PlayerId())

					if Healing < 0 then
						Healing = 0
					end

					Health = Healing
					Armour = Armouring

					local playerData = {
						health = clamp(Healing),
						shield = clamp(Armouring),
						hunger = clamp(Hunger),
						thirst = clamp(Thirst),
						energy = Energetic > 0 and clamp(Energetic * 2) or 0
					}
					SendHud("edit:player", playerData)

					local Coords = GetEntityCoords(Ped)
					if #(Coords - cacheInfos['lastCoords']) > 2.0 then
						local MinRoad, MinCross = GetStreetNameAtCoord(Coords["x"], Coords["y"], Coords["z"])
						local FullRoad = GetStreetNameFromHashKey(MinRoad)
						local FullCross = GetStreetNameFromHashKey(MinCross)

						if FullRoad ~= "" and Road ~= FullRoad or FullCross ~= "" and Crossing ~= FullCross then
							SendHud("edit:location", {
								street = FullRoad ~= "" and FullRoad or Road,
								neighboorhood = FullCross ~= "" and FullCross or Crossing
							})
							Road = FullRoad ~= "" and FullRoad or Road
							Crossing = FullCross ~= "" and FullCross or Crossing
						end

						cacheInfos['lastCoords'] = Coords
					end

					if Oxygen ~= CurrentOxygen then
						Oxygen = CurrentOxygen
					end

					local clockHours = GetClockHours()
					local clockMinutes = GetClockMinutes()
					if cacheInfos['Clock'][1] ~= clockHours or cacheInfos['Clock'][2] ~= clockMinutes then
						SendHud("edit:topInfos", {
							clock = string.format("%02d:%02d", clockHours, clockMinutes),
							passport = currentPassport
						})
						cacheInfos['Clock'] = { clockHours, clockMinutes }
					end
				end
			end

			local gameTimer = GetGameTimer()

			if Luck > 0 and LuckTimer <= gameTimer then
				Luck = Luck - 1
				LuckTimer = gameTimer + 1000
			end

			if Dexterity > 0 and DexterityTimer <= gameTimer then
				Dexterity = Dexterity - 1
				DexterityTimer = gameTimer + 1000
			end

			if Energetic > 0 and EnergeticTimer <= gameTimer then
				Energetic = Energetic - 1
				EnergeticTimer = gameTimer + 1000
			end

			if Wanted > 0 and WantedTimer <= gameTimer then
				Wanted = Wanted - 1
				WantedTimer = gameTimer + 1000
			end

			if Reposed > 0 and ReposedTimer <= gameTimer then
				Reposed = Reposed - 1
				ReposedTimer = gameTimer + 1000
			end

			if HungerTimer <= gameTimer and not isPlayingEvent() then
				HungerTimer = gameTimer + 10000

				local pedHealthCheck = GetEntityHealth(Ped)
				if Hunger < 10 and pedHealthCheck > 100 and not LocalPlayer["state"]["inEvent"] then
					ApplyDamageToPed(Ped, math.random(2), false)
					ShakeGameplayCam("SMALL_EXPLOSION_SHAKE",0.05)
					TriggerEvent("Notify","hunger","Sofrendo de fome.",2500)
				end
			end

			if ThirstTimer <= gameTimer and not isPlayingEvent() then
				ThirstTimer = gameTimer + 10000

				local pedHealthCheck = GetEntityHealth(Ped)
				if Thirst < 10 and pedHealthCheck > 100 and not LocalPlayer["state"]["inEvent"] then
					ApplyDamageToPed(Ped, math.random(2), false)
					ShakeGameplayCam("SMALL_EXPLOSION_SHAKE",0.05)
					TriggerEvent("Notify","thirst","Sofrendo de sede.",2500)
				end
			end
		end
		Wait(1000)
	end
end)

RegisterNetEvent("hud:setPassport")
AddEventHandler("hud:setPassport", function(passport)
	if passport and passport > 0 then
		currentPassport = passport
		SendHud("edit:topInfos", {
			clock = string.format("%02d:%02d", cacheInfos['Clock'][1] or 0, cacheInfos['Clock'][2] or 0),
			passport = passport
		})
	end
end)

AddStateBagChangeHandler("Action", ("player:%s"):format(LocalPlayer["state"]["Player"]), function(Name, Key, Value)
end)

RegisterNetEvent("hud:Voip")
AddEventHandler("hud:Voip", function(Number)
	local Target = { "Baixo", "Normal", "Médio", "Alto", "Megafone" }
	SendHud("edit:micLevel", Target[Number])
end)

RegisterNetEvent("hud:Voice")
AddEventHandler("hud:Voice", function(Status)
	SendHud("edit:talking", Status)
end)

RegisterNetEvent("hud:Wanted")
AddEventHandler("hud:Wanted", function(Seconds)
	Wanted = Seconds
end)

RegisterNetEvent("hud:Reposed")
AddEventHandler("hud:Reposed", function(Seconds)
	Reposed = Seconds
end)

RegisterNetEvent("hud:Active")
AddEventHandler("hud:Active", function(Status)
	if Status then
		SendHud("show:hud")
		if currentPassport > 0 then
			SendHud("edit:topInfos", {
				clock = string.format("%02d:%02d", GetClockHours(), GetClockMinutes()),
				passport = currentPassport
			})
		end
	else
		SendHud("hide:hud")
	end
	Display = Status
end)

RegisterNetEvent("hud:SetMainHud")
AddEventHandler("hud:SetMainHud", function(Visible)
	if Visible then
		Display = true
		SendHud("show:hud")
	else
		Display = false
		SendHud("hide:hudMain")
	end
end)

RegisterCommand("hud", function()
	Display = not Display
	if not Display then
		SendHud("hide:hud")
	else
		SendHud("show:hud")
		if currentPassport > 0 then
			SendHud("edit:topInfos", {
				clock = string.format("%02d:%02d", GetClockHours(), GetClockMinutes()),
				passport = currentPassport
			})
		end
	end

	if not Display then
		if IsMinimapRendering() then
			DisplayRadar(false)
		end
	end
end)

RegisterNetEvent("Progress")
AddEventHandler("Progress", function(Message, Timer)
	SendHud("progressBar", { time = Timer / 1000 })
end)

AddEventHandler("mumbleConnected", function()
	SendHud("edit:micLevel", "Online")
end)

AddEventHandler("mumbleDisconnected", function()
	SendHud("edit:micLevel", "Offline")
end)

RegisterNetEvent("hud:Thirst")
AddEventHandler("hud:Thirst", function(Number)
	if Thirst ~= Number then
		Thirst = Number
	end
end)

RegisterNetEvent("hud:Hunger")
AddEventHandler("hud:Hunger", function(Number)
	if Hunger ~= Number then
		Hunger = Number
	end
end)

RegisterNetEvent("hud:Luck")
AddEventHandler("hud:Luck", function(Seconds)
	Luck = Seconds
end)

RegisterNetEvent("hud:Dexterity")
AddEventHandler("hud:Dexterity", function(Seconds)
	Dexterity = Seconds
end)

RegisterNetEvent("hud:Energetic")
AddEventHandler("hud:Energetic", function(Seconds)
	Energetic = Seconds
end)

RegisterNetEvent("hud:Radio")
AddEventHandler("hud:Radio", function(Frequency)
	SendHud("edit:radio", Frequency)
end)

RegisterNetEvent("service:actionModeStatus")
AddEventHandler("service:actionModeStatus", function(Status)
	SendHud("edit:actionMode", Status)
end)

local RobberyCountdown = {
	active = false,
	duration = 0,
	timeRemaining = 0,
	timer = 0
}

RegisterNetEvent("hud:StartRobberyCountdown")
AddEventHandler("hud:StartRobberyCountdown", function(duration)
	RobberyCountdown.active = true
	RobberyCountdown.duration = duration
	RobberyCountdown.timeRemaining = duration
	RobberyCountdown.timer = GetGameTimer()
end)

RegisterNetEvent("hud:StopRobberyCountdown")
AddEventHandler("hud:StopRobberyCountdown", function()
	RobberyCountdown.active = false
	RobberyCountdown.duration = 0
	RobberyCountdown.timeRemaining = 0
	RobberyCountdown.timer = 0
end)

CreateThread(function()
	while true do
		if RobberyCountdown.active then
			local gameTimer = GetGameTimer()

			if gameTimer >= RobberyCountdown.timer + 1000 then
				RobberyCountdown.timeRemaining = RobberyCountdown.timeRemaining - 1
				RobberyCountdown.timer = gameTimer

				if RobberyCountdown.timeRemaining <= 0 then
					RobberyCountdown.active = false
					RobberyCountdown.timeRemaining = 0
				end
			end

			Wait(100)
		else
			Wait(1000)
		end
	end
end)

exports("Wanted", function()
	return Wanted > 0 and true or false
end)

exports("Reposed", function()
	return Reposed > 0 and true or false
end)

Citizen.CreateThread(function()
    Citizen.Wait(500)
    while not (LocalPlayer["state"]["Active"]) do
        Citizen.Wait(1000)
    end

    SendHud("edit:micLevel", "Normal")
	DisplayRadar(false)

    local h, t = vSERVER.getHungerThirst()
    if h then Hunger = h end
    if t then Thirst = t end

    TriggerServerEvent("hud:requestPassport")
end)



function CalculateTimeToDisplay()
	local Hour = GetClockHours()
	local Minute = GetClockMinutes()
	local Zone = "Sul"

	if Hour <= 9 then
		Hour = "0" .. Hour
	end

	if Minute <= 9 then
		Minute = "0" .. Minute
	end

	if parseInt(Hour) >= 07 and parseInt(Hour) <= 19 then
		if not Assault then
			Zone = "Norte"
			Assault = true
			TriggerEvent("Notify","important","Assalto no norte liberado <b>das 07:00 às 19:00</b>, tenha cuidado.",25000)
		end
	elseif parseInt(Hour) >= 19 and parseInt(Minute) >= 30 and parseInt(Hour) <= 06 then
		if not Assault then
			Zone = "Sul"
			Assault = true
			TriggerEvent("Notify","important","Assalto no sul liberado <b>das 19:30 às 06:00</b>, tenha cuidado.",25000)
		end
	else
		if Assault then
			Assault = false
			TriggerEvent("Notify","important","O "..Zone.." está pacificado, o assalto não está <b>permitido!</b>",25000)
		end
	end
end

RegisterNetEvent("hud:Hood")
AddEventHandler("hud:Hood",function()
	if Hood then
		DoScreenFadeIn(2500)
		SendHud("edit:hood", false)
		Hood = false
	else
		DoScreenFadeOut(0)
		SendHud("edit:hood", true)
		Hood = true
	end
end)

local Hours = 12
local Minutes = 00
local Weather = 'EXTRASUNNY'
local Blackout = false
local freezeTime = false

CreateThread(function()
    while true do
        if PersonalTimeActive then
            NetworkOverrideClockTime(PersonalHours, PersonalMinutes, 0)

            SetWeatherTypeNow(PersonalWeather)
            SetWeatherTypePersist(PersonalWeather)
            SetWeatherTypeNowPersist(PersonalWeather)

            if PersonalWeather == 'CLEAR' then
                SetForceVehicleTrails(true)
                SetForcePedFootstepsTracks(true)
            else
                SetForceVehicleTrails(false)
                SetForcePedFootstepsTracks(false)
            end
        else
            if not freezeTime then
				local serverClock = getServerClock()

				local hours = serverClock.hour
				local minutes = serverClock.minute

                NetworkOverrideClockTime(hours, minutes, 0)

                SetWeatherTypeNow(Weather)
                SetWeatherTypePersist(Weather)
                SetWeatherTypeNowPersist(Weather)
            end
        end

        Wait(500)
    end
end)

RegisterNetEvent("hud:requestBlackout")
AddEventHandler("hud:requestBlackout", function(setBlackout)
    if not PersonalTimeActive then
        SetBlackout(setBlackout)
    end
end)

RegisterNetEvent("hud:setMinutes")
AddEventHandler("hud:setMinutes", function(setMinutes)
    if not PersonalTimeActive then
        Minutes = setMinutes
    end
end)

RegisterNetEvent("hud:setWeather")
AddEventHandler("hud:setWeather", function(setWeather)
    if not PersonalTimeActive then
        Weather = setWeather
    end
end)

RegisterNetEvent("hud:setHoursAndMinutes")
AddEventHandler("hud:setHoursAndMinutes", function(setHours, setMinutes)
    if not PersonalTimeActive then
        Hours = setHours
        Minutes = setMinutes
    end
end)

RegisterNetEvent("hud:setPersonalTime")
AddEventHandler("hud:setPersonalTime", function(setHours, setMinutes, setWeather)
    PersonalTimeActive = true
    PersonalHours = setHours
    PersonalMinutes = setMinutes
    PersonalWeather = setWeather
end)

RegisterNetEvent("hud:resetPersonalTime")
AddEventHandler("hud:resetPersonalTime", function()
    PersonalTimeActive = false
end)

RegisterNetEvent("smartwatch:ToggleRadar",function()
	if IsMinimapRendering() then
		DisplayRadar(false)
		LocalPlayer.state.smartwatch = false
		TriggerEvent("Notify","important","Radar desativado",5000)
	else
		DisplayRadar(true)
		LocalPlayer.state.smartwatch = true
		SetRadarZoom(0)
		TriggerEvent("Notify","sucess","Radar ativado",5000)
	end
end)

function msToHourMinute(ms, secondsPerMinute)
    secondsPerMinute = secondsPerMinute or 5

    local totalSeconds = math.floor(ms / 1000)
    local totalMinutes = math.floor(totalSeconds / secondsPerMinute)
    local hours = math.floor(totalMinutes / 60) % 24
    local minutes = totalMinutes % 60

    return {
        hour = hours,
        minute = minutes
    }
end

function getServerClock()
    local timeNow = GetNetworkTime() - GlobalState.subtractFromTime
    local clockData = msToHourMinute(timeNow, secondsPerMinute)
    return clockData
end

exports('getServerClock', getServerClock)

RegisterNUICallback("selectEvent", function(data, cb)
	if data and data.coords then
		SetNewWaypoint(data.coords.x + 0.0, data.coords.y + 0.0)
	end
	cb("ok")
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local UseFps = false
local Meth = 0
local Drunk = 0
local Cocaine = 0
local Energetic = 0
local Residuals = nil
local tackleSystem = 0
local anim = "dive_run_fwd_-45_loop"
local dict = "swimming@first_person@diving"
LocalPlayer["state"]["Tea"] = 3600
LocalPlayer["state"]["Handcuff"] = false
LocalPlayer["state"]["Commands"] = false
LocalPlayer["state"]["Rope"] = false
-----------------------------------------------------------------------------------------------------------------------------------------
-- /FPS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("fps", function()
	if UseFps then
		UseFps = false
		SetTimecycleModifier()
		ClearTimecycleModifier()
		ClearExtraTimecycleModifier()

		TriggerEvent("Notify","important","Sistema desativado.")
	else
		UseFps = true
		local Ped = PlayerPedId()

		ClearBrief()
		ClearFocus()
		ClearPrints()
		ClearHdArea()
		SetRainLevel(0.0)
		SetWindSpeed(0.0)
		ClearSmallPrints()
		ClearReplayStats()
		ClearPedWetness(Ped)
		ClearPedEnvDirt(Ped)
		ClearAllBrokenGlass()
		ClearOverrideWeather()
		ClearAllHelpMessages()
		DisableScreenblurFade()
		ClearPedBloodDamage(Ped)
		ResetPedVisibleDamage(Ped)
		LeaderboardsReadClearAll()
		LeaderboardsClearCacheData()
		SetTimecycleModifier("yell_tunnel_nodirect")

		TriggerEvent("Notify","important","Sistema ativado.")
	end
end) 
-----------------------------------------------------------------------------------------------------------------------------------------
-- DATASET
-----------------------------------------------------------------------------------------------------------------------------------------
local Animation = false
local Dataset = {
	["pants"] = { item = 0, texture = 0 },
	["arms"] = { item = 0, texture = 0 },
	["tshirt"] = { item = 1, texture = 0 },
	["torso"] = { item = 0, texture = 0 },
	["vest"] = { item = 0, texture = 0 },
	["shoes"] = { item = 0, texture = 0 },
	["mask"] = { item = 0, texture = 0 },
	["backpack"] = { item = 0, texture = 0 },
	["hat"] = { item = -1, texture = 0 },
	["glass"] = { item = 0, texture = 0 },
	["ear"] = { item = -1, texture = 0 },
	["watch"] = { item = -1, texture = 0 },
	["bracelet"] = { item = -1, texture = 0 },
	["accessory"] = { item = 0, texture = 0 },
	["decals"] = { item = 0, texture = 0 }
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- DATACATEGORY
-----------------------------------------------------------------------------------------------------------------------------------------
local DataCategory = {
	["arms"] = { type = "variation", id = 3 },
	["backpack"] = { type = "variation", id = 5 },
	["tshirt"] = { type = "variation", id = 8 },
	["torso"] = { type = "variation", id = 11 },
	["pants"] = { type = "variation", id = 4 },
	["vest"] = { type = "variation", id = 9 },
	["shoes"] = { type = "variation", id = 6 },
	["mask"] = { type = "variation", id = 1 },
	["hat"] = { type = "prop", id = 0 },
	["glass"] = { type = "prop", id = 1 },
	["ear"] = { type = "prop", id = 2 },
	["watch"] = { type = "prop", id = 6 },
	["bracelet"] = { type = "prop", id = 7 },
	["accessory"] = { type = "variation", id = 7 },
	["decals"] = { type = "variation", id = 10 }
}


RegisterNetEvent("skinshop:setHat")
AddEventHandler("skinshop:setHat",function()
    if not Animation and not LocalPlayer["state"]["Buttons"] then
        Animation = true
        local Ped = PlayerPedId()
        vRP._playAnim(true,{"mp_masks@standard_car@ds@","put_on_mask"},true)

        Wait(1000)

        if GetPedPropIndex(Ped,0) == Dataset["hat"]["item"] then
            ClearPedProp(Ped,0)
        else
            SetPedPropIndex(Ped,0,Dataset["hat"]["item"],Dataset["hat"]["texture"],1)
        end

        vRP._Destroy()
        Animation = false
    end
end)

RegisterNetEvent("skinshop:setMask")
AddEventHandler("skinshop:setMask",function()
    if not Animation and not LocalPlayer["state"]["Buttons"] then
        Animation = true
        local Ped = PlayerPedId()
        vRP._playAnim(true,{"missfbi4","takeoff_mask"},true)

        Wait(1000)

        if GetPedDrawableVariation(Ped,1) == Dataset["mask"]["item"] then
            SetPedComponentVariation(Ped,1,0,0,1)
        else
            SetPedComponentVariation(Ped,1,Dataset["mask"]["item"],Dataset["mask"]["texture"],1)
        end

        vRP._Destroy()
        Animation = false
    end
end)

RegisterNetEvent("skinshop:setGlasses")
AddEventHandler("skinshop:setGlasses",function()
    if not Animation and not LocalPlayer["state"]["Buttons"] then
        Animation = true
        local Ped = PlayerPedId()
        vRP._playAnim(true,{"clothingspecs","take_off"},true)

        Wait(1000)

        if GetPedPropIndex(Ped,1) == Dataset["glass"]["item"] then
            ClearPedProp(Ped,1)
        else
            SetPedPropIndex(Ped,1,Dataset["glass"]["item"],Dataset["glass"]["texture"],1)
        end

        vRP._Destroy()
        Animation = false
    end
end)

RegisterNetEvent("skinshop:setShirt")
AddEventHandler("skinshop:setShirt",function()
    if not Animation and not LocalPlayer["state"]["Buttons"] then
        Animation = true
        vRP._playAnim(true,{"clothingtie","try_tie_negative_a"},true)
        Wait(1000)

        local Ped = PlayerPedId()

        if GetPedDrawableVariation(Ped,8) == Dataset["tshirt"]["item"] then
            SetPedComponentVariation(Ped,8,15,0,1)
            SetPedComponentVariation(Ped,3,15,0,1)
        else
            SetPedComponentVariation(Ped,8,Dataset["tshirt"]["item"],Dataset["tshirt"]["texture"],1)
        end

        vRP._Destroy()
        Animation = false
    end
end)

RegisterNetEvent("skinshop:setTorso")
AddEventHandler("skinshop:setTorso",function()
    if not Animation and not LocalPlayer["state"]["Buttons"] then
        Animation = true
        vRP._playAnim(true,{"clothingtie","try_tie_negative_a"},true)
        Wait(1000)

        local Ped = PlayerPedId()

        if GetPedDrawableVariation(Ped,11) == Dataset["torso"]["item"] then
            SetPedComponentVariation(Ped,11,15,0,1)
            SetPedComponentVariation(Ped,3,15,0,1)
        else
            SetPedComponentVariation(Ped,11,Dataset["torso"]["item"],Dataset["torso"]["texture"],1)
        end

        vRP._Destroy()
        Animation = false
    end
end)

RegisterNetEvent("skinshop:setArms")
AddEventHandler("skinshop:setArms",function()
    if not Animation and not LocalPlayer["state"]["Buttons"] then
        Animation = true
        vRP._playAnim(true,{"clothingtie","try_tie_negative_a"},true)
        Wait(1000)

        local Ped = PlayerPedId()

        if GetPedDrawableVariation(Ped,3) == Dataset["arms"]["item"] then
            SetPedComponentVariation(Ped,3,15,0,1)
        else
            SetPedComponentVariation(Ped,3,Dataset["arms"]["item"],Dataset["arms"]["texture"],1)
        end

        vRP._Destroy()
        Animation = false
    end
end)

RegisterNetEvent("skinshop:setVest")
AddEventHandler("skinshop:setVest",function()
    if not Animation and not LocalPlayer["state"]["Buttons"] then
        Animation = true
        vRP._playAnim(true,{"clothingtie","try_tie_negative_a"},true)
        Wait(1000)

        local Ped = PlayerPedId()

        if GetPedDrawableVariation(Ped,9) == Dataset["vest"]["item"] then
            SetPedComponentVariation(Ped,9,0,0,1)
        else
            SetPedComponentVariation(Ped,9,Dataset["vest"]["item"],Dataset["vest"]["texture"],1)
        end

        vRP._Destroy()
        Animation = false
    end
end)

RegisterNetEvent("skinshop:setPants")
AddEventHandler("skinshop:setPants",function()
    if not Animation and not LocalPlayer["state"]["Buttons"] then
        Animation = true
        vRP._playAnim(true,{"clothingtie","try_tie_negative_a"},true)
        Wait(1000)

        local Ped = PlayerPedId()

        if GetPedDrawableVariation(Ped,4) == Dataset["pants"]["item"] then
            if GetEntityModel(Ped) == GetHashKey("mp_m_freemode_01") then
                SetPedComponentVariation(Ped,4,14,0,1)
            elseif GetEntityModel(Ped) == GetHashKey("mp_f_freemode_01") then
                SetPedComponentVariation(Ped,4,15,0,1)
            end
        else
            SetPedComponentVariation(Ped,4,Dataset["pants"]["item"],Dataset["pants"]["texture"],1)
        end

        vRP._Destroy()
        Animation = false
    end
end)

RegisterNetEvent("skinshop:setShoes")
AddEventHandler("skinshop:setShoes",function()
    if not Animation and not LocalPlayer["state"]["Buttons"] then
        Animation = true
        vRP._playAnim(true,{"clothingtie","try_tie_negative_a"},true)
        Wait(1000)

        local Ped = PlayerPedId()

        if GetPedDrawableVariation(Ped,6) == Dataset["shoes"]["item"] then
            SetPedComponentVariation(Ped,6,5,0,1)
        else
            SetPedComponentVariation(Ped,6,Dataset["shoes"]["item"],Dataset["shoes"]["texture"],1)
        end

        vRP._Destroy()
        Animation = false
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:COMMANDS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("player:Commands")
AddEventHandler("player:Commands",function(status)
	LocalPlayer["state"]["Commands"] = status
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:PLAYERCARRY
-----------------------------------------------------------------------------------------------------------------------------------------
local playerCarry = false
RegisterNetEvent("player:playerCarry")
AddEventHandler("player:playerCarry",function(entity,mode)
	if playerCarry then
		DetachEntity(PlayerPedId(),false,false)
		playerCarry = false
	else
		if mode == "handcuff" then
			AttachEntityToEntity(PlayerPedId(),GetPlayerPed(GetPlayerFromServerId(entity)),11816,0.0,0.5,0.0,0.0,0.0,0.0,false,false,false,false,2,true)
		else
			AttachEntityToEntity(PlayerPedId(),GetPlayerPed(GetPlayerFromServerId(entity)),11816,0.6,0.0,0.0,0.0,0.0,0.0,false,false,false,false,2,true)
		end

		playerCarry = true
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:ROPECARRY
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("player:ropeCarry")
AddEventHandler("player:ropeCarry",function(Entity)
	if LocalPlayer["state"]["Rope"] then
		DetachEntity(PlayerPedId(),false,false)
		LocalPlayer["state"]:set("Rope",false,true)
	else
		LocalPlayer["state"]:set("Rope",true,true)
		AttachEntityToEntity(PlayerPedId(),GetPlayerPed(GetPlayerFromServerId(Entity)),0,0.20,0.12,0.63,0.5,0.5,0.0,false,false,false,false,2,false)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADROPEANIM
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		local TimeDistance = 999
		if LocalPlayer["state"]["Rope"] then
			TimeDistance = 1
			local Ped = PlayerPedId()
			if not IsEntityPlayingAnim(Ped,"nm","firemans_carry",3) then
				vRP.playAnim(false,{"nm","firemans_carry"},true)
			end

			DisableControlAction(0,23,true)
		end

		Wait(TimeDistance)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SEATSHUFFLE
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
        wait = 999
		local Ped = PlayerPedId()
		if IsPedInAnyVehicle(Ped) then
			wait = 100

			if not GetPedConfigFlag(Ped,250,false) then
				SetPedConfigFlag(Ped,250,false)
			end

			if not GetPedConfigFlag(Ped,184,true) then
				SetPedConfigFlag(Ped,184,true)
			end

			local Vehicle = GetVehiclePedIsIn(Ped)
			if GetPedInVehicleSeat(Vehicle,0) == Ped then
				if GetIsTaskActive(Ped,165) then
					SetPedIntoVehicle(Ped,Vehicle,0)
				end
			end
		else
			if GetPedConfigFlag(Ped,184,true) then
				SetPedConfigFlag(Ped,184,false)
			end
		end

		Wait(wait)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETENERGETIC
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("setEnergetic")
AddEventHandler("setEnergetic",function(Timer,Number)
	Energetic = Energetic + Timer
	SetRunSprintMultiplierForPlayer(PlayerId(),Number)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RESETENERGETIC
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("resetEnergetic")
AddEventHandler("resetEnergetic",function()
	if Energetic > 0 then
		SetRunSprintMultiplierForPlayer(PlayerId(),1.0)
		Energetic = 0
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADENERGETIC
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		if Energetic > 0 then
			Energetic = Energetic - 1
			RestorePlayerStamina(PlayerId(),1.0)

			if Energetic <= 0 or GetEntityHealth(PlayerPedId()) <= 100 then
				SetRunSprintMultiplierForPlayer(PlayerId(),1.0)
				Energetic = 0
			end
		end

		Wait(1000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETMETH
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("setMeth")
AddEventHandler("setMeth",function()
	Meth = Meth + 30

	if not GetScreenEffectIsActive("DMT_flight") then
		StartScreenEffect("DMT_flight",0,true)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADMETH
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		if Meth > 0 then
			Meth = Meth - 1

			if Meth <= 0 or GetEntityHealth(PlayerPedId()) <= 100 then
				Meth = 0

				if GetScreenEffectIsActive("DMT_flight") then
					StopScreenEffect("DMT_flight")
				end
			end
		end

		Wait(1000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETCOCAINE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("setCocaine")
AddEventHandler("setCocaine",function()
	Cocaine = Cocaine + 30

	if not GetScreenEffectIsActive("MinigameTransitionIn") then
		StartScreenEffect("MinigameTransitionIn",0,true)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADCOCAINE
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		if Cocaine > 0 then
			Cocaine = Cocaine - 1

			if Cocaine <= 0 or GetEntityHealth(PlayerPedId()) <= 100 then
				Cocaine = 0

				if GetScreenEffectIsActive("MinigameTransitionIn") then
					StopScreenEffect("MinigameTransitionIn")
				end
			end
		end

		Wait(1000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SETDRUNK
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("setDrunkTime")
AddEventHandler("setDrunkTime",function(Timer)
	Drunk = Drunk + Timer

	LocalPlayer["state"]["Drunk"] = true

	if LoadMovement("move_m@drunk@verydrunk") then
		SetPedMovementClipset(PlayerPedId(),"move_m@drunk@verydrunk",0.25)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADDRUNK
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		if Drunk > 0 then
			Drunk = Drunk - 1

			if Drunk <= 0 or GetEntityHealth(PlayerPedId()) <= 100 then
				ResetPedMovementClipset(PlayerPedId(),0.25)
				LocalPlayer["state"]["Drunk"] = false
			end
		end

		Wait(1000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SYNCHOODOPTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("player:syncHoodOptions")
AddEventHandler("player:syncHoodOptions",function(Network,Active)
	if NetworkDoesNetworkIdExist(Network) then
		local Vehicle = NetToEnt(Network)
		if DoesEntityExist(Vehicle) then
			if Active == "open" then
				SetVehicleDoorOpen(Vehicle,4,0,0)
			elseif Active == "close" then
				SetVehicleDoorShut(Vehicle,4,0)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SYNCDOORSOPTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("player:syncDoorsOptions")
AddEventHandler("player:syncDoorsOptions",function(Network,Active)
	if NetworkDoesNetworkIdExist(Network) then
		local Vehicle = NetToEnt(Network)
		if DoesEntityExist(Vehicle) then
			if Active == "open" then
				SetVehicleDoorOpen(Vehicle,5,0,0)
			elseif Active == "close" then
				SetVehicleDoorShut(Vehicle,5,0)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- WINDOWS
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("player:Windows",function()
	local Ped = PlayerPedId()
	if IsPedInAnyVehicle(Ped) then
		local Vehicle = GetVehiclePedIsUsing(Ped)
		Entity(Vehicle)["state"]:set("Windows",not Entity(Vehicle)["state"]["Windows"],true)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADDSTATEBAGCHANGEHANDLER
-----------------------------------------------------------------------------------------------------------------------------------------
AddStateBagChangeHandler("Windows",nil,function(Name,Key,Value)
	local Network = parseInt(Name:gsub("entity:",""))
	if NetworkDoesNetworkIdExist(Network) then
		local Vehicle = NetToVeh(Network)
		if DoesEntityExist(Vehicle) then
			if Value then
				RollDownWindow(Vehicle,0)
				RollDownWindow(Vehicle,1)
				RollDownWindow(Vehicle,2)
				RollDownWindow(Vehicle,3)
			else
				RollUpWindow(Vehicle,0)
				RollUpWindow(Vehicle,1)
				RollUpWindow(Vehicle,2)
				RollUpWindow(Vehicle,3)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SYNCDOORS
-----------------------------------------------------------------------------------------------------------------------------------------
local doorStatus = { ["1"] = 0, ["2"] = 1, ["3"] = 2, ["4"] = 3, ["5"] = 5, ["6"] = 4 }
RegisterNetEvent("player:syncDoors")
AddEventHandler("player:syncDoors",function(Network,Active)
	if NetworkDoesNetworkIdExist(Network) then
		local v = NetToEnt(Network)
		if DoesEntityExist(v) and GetVehicleDoorLockStatus(v) == 1 then
			if doorStatus[Active] then
				if GetVehicleDoorAngleRatio(v,doorStatus[Active]) == 0 then
					SetVehicleDoorOpen(v,doorStatus[Active],0,0)
				else
					SetVehicleDoorShut(v,doorStatus[Active],0)
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SEATPLAYER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("player:seatPlayer")
AddEventHandler("player:seatPlayer",function(Index)
	local Ped = PlayerPedId()
	if IsPedInAnyVehicle(Ped) then
		local Vehicle = GetVehiclePedIsUsing(Ped)

		if Index == "0" then
			if IsVehicleSeatFree(Vehicle,-1) then
				SetPedIntoVehicle(Ped,Vehicle,-1)
			end
		elseif Index == "1" then
			if IsVehicleSeatFree(Vehicle,0) then
				SetPedIntoVehicle(Ped,Vehicle,0)
			end
		else
			for Seat = 1,10 do
				if IsVehicleSeatFree(Vehicle,Seat) then
					SetPedIntoVehicle(Ped,Vehicle,Seat)
					break
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADHANDCUFF
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		local TimeDistance = 999
		if LocalPlayer["state"]["Handcuff"] or LocalPlayer["state"]["Target"] then
			TimeDistance = 1
			DisableControlAction(1,18,true)
			DisableControlAction(1,21,true)
			DisableControlAction(1,55,true)
			DisableControlAction(1,102,true)
			DisableControlAction(1,179,true)
			DisableControlAction(1,203,true)
			DisableControlAction(1,76,true)
			DisableControlAction(1,23,true)
			DisableControlAction(1,24,true)
			DisableControlAction(1,25,true)
			DisableControlAction(1,140,true)
			DisableControlAction(1,142,true)
			DisableControlAction(1,143,true)
			DisableControlAction(1,75,true)
			DisableControlAction(1,22,true)
			DisableControlAction(1,243,true)
			DisableControlAction(1,257,true)
			DisableControlAction(1,263,true)
			DisableControlAction(1,311,true)
			DisablePlayerFiring(PlayerPedId(),true)
		end

		Wait(TimeDistance)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADHANDCUFF
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		local TimeDistance = 999
		local Ped = PlayerPedId()
		if LocalPlayer["state"]["Handcuff"] and GetEntityHealth(Ped) > 100 and not ropeCarry and not playerCarry then
			if not IsEntityPlayingAnim(Ped,"mp_arresting","idle",3) then
				LoadAnim("mp_arresting")
				TaskPlayAnim(Ped,"mp_arresting","idle",8.0,8.0,-1,49,0,0,0,0)
			end

			TimeDistance = 1
		end

		Wait(TimeDistance)
	end
end)

AddStateBagChangeHandler("Handcuff", ("player:%d"):format(GetPlayerServerId(PlayerId())), function(bagName, key, value)
	if not value then
		ClearPedTasks(PlayerPedId())
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADDISABLEEJECT
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		local TimeDistance = 999
		local Ped = PlayerPedId()
		if IsPedInAnyVehicle(Ped, false) then
			TimeDistance = 1
			local Vehicle = GetVehiclePedIsUsing(Ped)
			local maxPassengers = GetVehicleMaxNumberOfPassengers(Vehicle)
			for seat = -1, maxPassengers do
				local passenger = GetPedInVehicleSeat(Vehicle, seat)
				if passenger ~= 0 and DoesEntityExist(passenger) then
					SetPedCanBeDraggedOut(passenger, false)
				end
			end
		end

		Wait(TimeDistance)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADSHOTSFIRED
-----------------------------------------------------------------------------------------------------------------------------------------
local ShotDelay = GetGameTimer()
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADSHOT
-----------------------------------------------------------------------------------------------------------------------------------------

--[[ CreateThread(function()
	while true do
		local TimeDistance = 999
		if LocalPlayer["state"]["Route"] < 900000 and not LocalPlayer.state.inEvent and not LocalPlayer.state.inLateGame then
			local Ped = PlayerPedId()
			if IsPedArmed(Ped,6) and GetGameTimer() >= ShotDelay then
				TimeDistance = 1

				if IsPedShooting(Ped) then
					ShotDelay = GetGameTimer() + 30000

					local Vehicle = false
					if not IsPedCurrentWeaponSilenced(Ped) then
						if not LocalPlayer["state"]["PoliceNorte"] and not LocalPlayer["state"]["Police"] and not LocalPlayer["state"]["Arena"] and not LocalPlayer["state"]["InAirDrop"] then

							if IsPedInAnyVehicle(Ped) then
								Vehicle = true
							end

							TriggerServerEvent("player:shotsFired",Vehicle)
						end
					else
						if math.random(100) >= 80 then
							if not LocalPlayer["state"]["PoliceNorte"] and not LocalPlayer["state"]["Police"] and not LocalPlayer["state"]["Arena"] and not LocalPlayer["state"]["InAirDrop"] then

								if IsPedInAnyVehicle(Ped) then
									Vehicle = true
								end

								TriggerServerEvent("player:shotsFired",Vehicle)
							end
						end
					end
				end
			end
		end
		Wait(TimeDistance)
	end
end)
]]

AddEventHandler('CEventGunShot', function(a, ped)
	if PlayerPedId() ~= ped then
		return
	end

	if LocalPlayer["state"]["Route"] < 900000 and not LocalPlayer.state.inEvent and not LocalPlayer.state.inLateGame then
		local Ped = PlayerPedId()

		if IsPedArmed(Ped,6) and GetGameTimer() >= ShotDelay then

			ShotDelay = GetGameTimer() + 30000

			local Vehicle = false
			if not IsPedCurrentWeaponSilenced(Ped) then
				if not LocalPlayer["state"]["PoliceNorte"] and not LocalPlayer["state"]["Police"] and not LocalPlayer["state"]["Arena"] and not LocalPlayer["state"]["InAirDrop"] then

					if IsPedInAnyVehicle(Ped) then
						Vehicle = true
					end

					TriggerServerEvent("player:shotsFired",Vehicle)
				end
			else
				if math.random(100) >= 80 then
					if not LocalPlayer["state"]["PoliceNorte"] and not LocalPlayer["state"]["Police"] and not LocalPlayer["state"]["Arena"] and not LocalPlayer["state"]["InAirDrop"] then

						if IsPedInAnyVehicle(Ped) then
							Vehicle = true
						end

						TriggerServerEvent("player:shotsFired",Vehicle)
					end
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- REMOVEVEHICLE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("player:removeVehicle",function()
	local Ped = PlayerPedId()
	if IsPedInAnyVehicle(Ped) then
		TaskLeaveVehicle(Ped, GetVehiclePedIsUsing(Ped), 256)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PUTVEHICLE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("player:putVehicle",function(vehNet)
	local Ped = PlayerPedId()
    local Vehicle = NetToVeh(vehNet)
    
    if DoesEntityExist(Vehicle) then
        local EmptySeat = -1
        local maxSeats = GetVehicleMaxNumberOfPassengers(Vehicle)
        
        for i = 3, 2, -1 do
            if IsVehicleSeatFree(Vehicle, i) then
                EmptySeat = i
                break
            end
        end
        
        if EmptySeat == -1 then
            for i = 1, maxSeats do
                if IsVehicleSeatFree(Vehicle, i) then
                    EmptySeat = i
                    break
                end
            end
        end
        
        if EmptySeat ~= -1 then
            local isDead = GetEntityHealth(Ped) <= 100 or IsPedDeadOrDying(Ped, true)
            
            if isDead then
                ClearPedTasks(Ped)
                ClearPedSecondaryTask(Ped)
                SetPedIntoVehicle(Ped, Vehicle, EmptySeat)
            else
                ClearPedTasks(Ped)
                ClearPedSecondaryTask(Ped)
                TaskEnterVehicle(Ped, Vehicle, 10000, EmptySeat, 1.0, 1, 0)
            end
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CRUISER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("cr",function(source,Message)
	local Ped = PlayerPedId()
	if IsPedInAnyVehicle(Ped) then
		local Vehicle = GetVehiclePedIsUsing(Ped)
		if GetPedInVehicleSeat(Vehicle,-1) == Ped and not IsEntityInAir(Vehicle) then
			local speed = GetEntitySpeed(Vehicle) * 3.6

			if speed >= 10 then
				if not Message[1] then
					SetEntityMaxSpeed(Vehicle,GetVehicleEstimatedMaxSpeed(Vehicle))
					TriggerEvent("Notify","important","Controle de cruzeiro desativado.",3000)
				else
					if parseInt(Message[1]) > 10 then
						SetEntityMaxSpeed(Vehicle,0.28 * Message[1])
						TriggerEvent("Notify","sucess","Controle de cruzeiro ativado.",3000)
					end
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- AWAYSYSTEM
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
	local awayTimers = GetGameTimer()
	local awaySystem = {
		["coords"] = vector3(0.0,0.0,0.0),
		["time"] = 60
	}

	while true do
		if GetGameTimer() >= awayTimers then
			awayTimers = GetGameTimer() + 60000

			local ped = PlayerPedId()
			local coords = GetEntityCoords(ped)
			local distance = #(coords - awaySystem["coords"])

			if distance <= 1 then
				if awaySystem["time"] > 0 then
					awaySystem["time"] = awaySystem["time"] - 1

					if awaySystem["time"] == 3 then
						TriggerEvent("Notify","important","Mova-se e evite ser desconectado.",10000)
					end
				else
					TriggerServerEvent("player:kickSystem","Desconectado, muito tempo ausente.")
					awaySystem["coords"] = coords
					awaySystem["time"] = 60
				end
			else
				awaySystem["coords"] = coords
				awaySystem["time"] = 60
			end
		end

		Citizen.Wait(1000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GAMEEVENTTRIGGERED
-----------------------------------------------------------------------------------------------------------------------------------------
local lastDeathCode = nil
local lastAttacker = nil
local attackerTimestamp = 0

AddEventHandler("gameEventTriggered", function(name, Message)
    if name == "CEventNetworkEntityDamage" then
        local victim = Message[1]
        local attacker = Message[2]
        if victim == PlayerPedId() and GetEntityHealth(victim) <= 101 then
            if IsPedAPlayer(attacker) and attacker ~= 0 then
                lastAttacker = GetPlayerServerId(NetworkGetPlayerIndexFromPed(attacker))
                attackerTimestamp = GetGameTimer()
            end
        end
    end
end)

AddEventHandler("survival:PlayerDied", function(deathCode)
    lastDeathCode = deathCode
    if lastAttacker and lastAttacker > 0 then
        if GetGameTimer() - attackerTimestamp < 10000 then
            TriggerServerEvent("player:Death", lastAttacker, deathCode)
        end
        lastAttacker = nil
        attackerTimestamp = 0
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TRUNKABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local inTrunk = false
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:ENTERTRUNK
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("player:enterTrunk")
AddEventHandler("player:enterTrunk",function(Entity)
    if not inTrunk then
        TriggerServerEvent("player:enterTrunk")
        
        LocalPlayer["state"]["Commands"] = true
        LocalPlayer["state"]["Invisible"] = true
        SetEntityVisible(PlayerPedId(),false,false)
        AttachEntityToEntity(PlayerPedId(),Entity[3],-1,0.0,-2.2,0.5,0.0,0.0,0.0,false,false,false,false,20,true)
        inTrunk = true
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:CHECKTRUNK
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("player:checkTrunk")
AddEventHandler("player:checkTrunk",function()
    if inTrunk then
        local Ped = PlayerPedId()
        local Vehicle = GetEntityAttachedTo(Ped)
        if DoesEntityExist(Vehicle) then
            TriggerServerEvent("player:exitTrunk")
            
            inTrunk = false
            DetachEntity(Ped,false,false)
            SetEntityVisible(Ped,true,false)
            LocalPlayer["state"]["Commands"] = false
            LocalPlayer["state"]["Invisible"] = false
            SetEntityCoords(Ped,GetOffsetFromEntityInWorldCoords(Ped,0.0,-1.25,-0.25),false,false,false,false)
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADINTRUNK
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		local TimeDistance = 999

		if inTrunk then
			local Ped = PlayerPedId()
			local Vehicle = GetEntityAttachedTo(Ped)
			if DoesEntityExist(Vehicle) then
				TimeDistance = 1

				DisablePlayerFiring(Ped,true)

				if IsEntityVisible(Ped) then
					LocalPlayer["state"]["Invisible"] = true
					SetEntityVisible(Ped,false,false)
				end

				if IsControlJustPressed(1,38) then
					inTrunk = false
					DetachEntity(Ped,false,false)
					SetEntityVisible(Ped,true,false)
					LocalPlayer["state"]["Commands"] = false
					LocalPlayer["state"]["Invisible"] = false
					SetEntityCoords(Ped,GetOffsetFromEntityInWorldCoords(Ped,0.0,-1.25,-0.25),false,false,false,false)
				end
			else
				inTrunk = false
				DetachEntity(Ped,false,false)
				SetEntityVisible(Ped,true,false)
				LocalPlayer["state"]["Commands"] = false
				LocalPlayer["state"]["Invisible"] = false
				SetEntityCoords(Ped,GetOffsetFromEntityInWorldCoords(Ped,0.0,-1.25,-0.25),false,false,false,false)
			end
		end

		Wait(TimeDistance)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ANCORAR
-----------------------------------------------------------------------------------------------------------------------------------------
local boatanchor = false
RegisterCommand("ancorar",function()
	local Ped = PlayerPedId()
	if IsPedInAnyBoat(Ped) then
		local Vehicle = GetVehiclePedIsUsing(Ped)
		if boatanchor then
			TriggerEvent("Notify","sucess","Embarcação desancorada.",5000)
			FreezeEntityPosition(Vehicle,false)
			boatanchor = false
		else
			TriggerEvent("Notify","sucess","Embarcação ancorada.",5000)
			FreezeEntityPosition(Vehicle,true)
			boatanchor = true
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TRUNKABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local inTrash = false
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:ENTERTRUNK
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("player:enterTrash")
AddEventHandler("player:enterTrash",function(Entity)
    if not inTrash then
        TriggerServerEvent("player:enterTrash")
        
        LocalPlayer["state"]["Commands"] = true

        local Ped = PlayerPedId()
        FreezeEntityPosition(Ped,true)
        LocalPlayer["state"]["Invisible"] = true
        SetEntityVisible(Ped,false,false)
        SetEntityCoords(Ped,Entity[4],false,false,false,false)

        inTrash = GetOffsetFromEntityInWorldCoords(Entity[1],0.0,-1.5,0.0)

        while inTrash do
            Wait(10)

            if IsControlJustPressed(1,38) then
                TriggerServerEvent("player:exitTrash")
                
                FreezeEntityPosition(Ped,false)
                SetEntityVisible(Ped,true,false)
                LocalPlayer["state"]["Invisible"] = false
                SetEntityCoords(Ped,inTrash,false,false,false,false)
                LocalPlayer["state"]["Commands"] = false

                inTrash = false
            end
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:CHECKTRASH
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("player:checkTrash")
AddEventHandler("player:checkTrash",function()
    if inTrash then
        TriggerServerEvent("player:exitTrash")
        
        local Ped = PlayerPedId()
        FreezeEntityPosition(Ped,false)
        SetEntityVisible(Ped,true,false)
        LocalPlayer["state"]["Invisible"] = false
        SetEntityCoords(Ped,inTrash,false,false,false,false)
        LocalPlayer["state"]["Commands"] = false

        inTrash = false
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:CHECKTRASH
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("player:checkTrash")
AddEventHandler("player:checkTrash",function()
	if inTrash then
		local Ped = PlayerPedId()
		FreezeEntityPosition(Ped,false)
		SetEntityVisible(Ped,true,false)
		LocalPlayer["state"]["Invisible"] = false
		SetEntityCoords(Ped,inTrash,false,false,false,false)
		LocalPlayer["state"]["Commands"] = false

		inTrash = false
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- MEGAPHONE
-----------------------------------------------------------------------------------------------------------------------------------------
local Megaphone = false
RegisterNetEvent("player:Megaphone")
AddEventHandler("player:Megaphone",function()
	Megaphone = true
end)

RegisterCommand("megaphone",function(source,args)
	if LocalPlayer["state"]["Paramedic01"] or LocalPlayer["state"]["Escolinha"] then
		Megaphone = true
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADMEGAPHONE
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		if Megaphone then
			local Ped = PlayerPedId()
			if not IsEntityPlayingAnim(Ped,"anim@random@shop_clothes@watches","base",3) then
				TriggerServerEvent("pma-voice:Megaphone",false)
				TriggerEvent("pma-voice:Megaphone",false)
				Megaphone = false
			end
		end

		Wait(1000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- MUDAR A COR DA ARMA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("changeWeaponColor")
AddEventHandler("changeWeaponColor", function(cor) 
    local tinta = tonumber(cor)
    local ped = PlayerPedId()
    local arma = GetSelectedPedWeapon(ped)
    if tinta >= 0 then
        SetPedWeaponTintIndex(ped,arma,tinta)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLEANEFFECTDRUGS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("CleanEffectDrugs")
AddEventHandler("CleanEffectDrugs",function()
	if GetScreenEffectIsActive("MinigameTransitionIn") then
		StopScreenEffect("MinigameTransitionIn")
	end

	if GetScreenEffectIsActive("DMT_flight") then
		StopScreenEffect("DMT_flight")
	end

	if GetScreenEffectIsActive("DeathFailMPIn") then
		StopScreenEffect("DeathFailMPIn")
	end

	if GetScreenEffectIsActive("Dont_tazeme_bro") then
		StopScreenEffect("Dont_tazeme_bro")
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- REPLACE HUD
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
	ReplaceHudColourWithRgba(116,86, 196, 242, 160)
end)

Citizen.CreateThread(function()
    local ped = PlayerPedId(ped)
    local nome = GetPlayerName(ped)
    AddTextEntry('FE_THDR_GTAO', '~w~SOUL')
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADSYSTEM
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
	while true do
		local waitPacket = 200
		local ped = PlayerPedId()
		if (IsPedRunning(ped) or IsPedSprinting(ped)) and tackleSystem <= 0 and not IsPedSwimming(ped) then
			waitPacket = 10

			if IsControlJustPressed(1,38) then
				local userStatus = nearestPlayers()
				if userStatus then
					TriggerServerEvent("tackle:Update",GetPlayerServerId(userStatus))
					tackleSystem = 3

					if not IsPedRagdoll(ped) then
						RequestAnimDict(dict)
						while not HasAnimDictLoaded(dict) do
							Citizen.Wait(10)
						end

						if IsEntityPlayingAnim(ped,dict,anim,3) then
							ClearPedSecondaryTask(ped)
						else
							TaskPlayAnim(ped,dict,anim,8.0,-8,-1,49,0,0,0,0)

							local tackleSeconds = 3
							while tackleSeconds > 0 do
								Citizen.Wait(100)
								tackleSeconds = tackleSeconds - 1
							end

							ClearPedSecondaryTask(ped)
							SetPedToRagdoll(ped,1000,1000,0,0,0,0)
						end
					end
				end
			end
		end

		Citizen.Wait(waitPacket)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TACKLE:PLAYER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("tackle:Player")
AddEventHandler("tackle:Player",function()
	SetPedToRagdoll(PlayerPedId(),5000,5000,0,0,0,0)
	TriggerServerEvent("inventory:Cancel")
	tackleSystem = 3
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADTIMERS
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
	while true do
		if tackleSystem > 0 then
			tackleSystem = tackleSystem - 1
		end

		Citizen.Wait(1000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- NEARESTPLAYERS
-----------------------------------------------------------------------------------------------------------------------------------------
function nearestPlayers()
	local ped = PlayerPedId()
	local nearestPlayer = false
	local listPlayers = GetPlayers()
	local coords = GetOffsetFromEntityInWorldCoords(ped,0.0,1.10,0.0)

	for _,v in ipairs(listPlayers) do
		local uPlayer = GetPlayerPed(v)
		if uPlayer ~= ped and not IsPedInAnyVehicle(uPlayer) then
			local uCoords = GetEntityCoords(uPlayer)
			local distance = #(coords - uCoords)
			if distance <= 1.10 then
				nearestPlayer = v
			end
		end
	end

	return nearestPlayer
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GETPLAYERS
-----------------------------------------------------------------------------------------------------------------------------------------
function GetPlayers()
	local pedList = {}

	for k,v in ipairs(GetActivePlayers()) do
		table.insert(pedList,v)
	end

	return pedList
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CAPACETE
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
    while true do
        local timeDistance = 999
        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped) then
            timeDistance = 1
            SetPedHelmet(ped,false)
        end
        Citizen.Wait(timeDistance)
    end
end)
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
---- LOG SHOTS
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
    while true do
        local ped = PlayerPedId()
        wait = 999
        if IsPedArmed(ped,6) then
            wait = 1
            DisableControlAction(1, 140, true)
            DisableControlAction(1, 141, true)
            DisableControlAction(1, 142, true)

            if IsPedShooting(ped) then
                if IsPedInAnyVehicle(ped) then
                    -- local Vehicle = GetVehiclePedIsUsing(ped)
                    -- if (GetVehicleClass(Vehicle) ~= 15 and GetVehicleClass(Vehicle) ~= 16) then
                    ShakeGameplayCam("SMALL_EXPLOSION_SHAKE",0.05)
                    -- end
                end
            end
        end
        Wait(wait)
    end
end)
-------------------------------------------------------------------------------------------------------------------------------------------
---- Open URL
-------------------------------------------------------------------------------------------------------------------------------------------
function OpenDonationUrl()
   SendNUIMessage({ action = "donationurl" })
end

RegisterNetEvent('openDonationUrl', function()
    OpenDonationUrl()
end)

CreateThread(function()
	while true do
		local idle = 1000
		if LocalPlayer.state.inEvent then
			idle = 1
			EnableControlAction(0, 24, true)
			EnableControlAction(0, 49, true)
			EnableControlAction(0, 75, true)
		end 
		Wait(idle)
	end
end)
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- Inspec
--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
local Dictionary, Animation, Timer = "weapons@first_person@aim_idle@p_m_zero@pistol@shared@fidgets@c","fidget_med_loop", 0

lib.addKeybind({
    name = 'weapon_inspect',
    description = 'Inspecionar arma',
    defaultKey = 'R',
    onPressed = function()
        Timer = GetGameTimer() + 500
    end,
    onReleased = function()
        if GetGameTimer() > Timer then
            if not IsPedArmed(cache.ped, 4) or IsEntityPlayingAnim(cache.ped, Dictionary, Animation, 3) or IsPlayerFreeAiming(cache.playerId) or IsPedShooting(cache.ped) then return end
            
            lib.playAnim(cache.ped, Dictionary, Animation, 8.0, -8.0, -1, 48)
            
            CreateThread(function()
                while IsEntityPlayingAnim(cache.ped, Dictionary, Animation, 3) and not IsPedShooting(cache.ped) and not IsPlayerFreeAiming(cache.playerId) do 
                    Wait(100) 
                end
                StopAnimTask(cache.ped, Dictionary, Animation, 2.0)
            end)
        end
    end})

-------------------------------------------------------------------------------------------------
--SMOKE------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
local smokeTime = 30000

RegisterNetEvent("createSmokeEffectForAll")
AddEventHandler("createSmokeEffectForAll", function(x, y, z, scale)
	local smokeParticle = "core"
	local smokeEffect = "exp_grd_grenade_smoke"                               

	print("Criando efeito de fumaça no local: ", x, y, z, " com escala: ", scale) 
	Citizen.CreateThread(function()
		RequestNamedPtfxAsset(smokeParticle)
		while not HasNamedPtfxAssetLoaded(smokeParticle) do
			Citizen.Wait(1)
		end


		UseParticleFxAssetNextCall(smokeParticle)
		local smoke = StartParticleFxLoopedAtCoord(smokeEffect, x, y, z, 0.0, 0.0, 0.0, scale, false, false, false, false)

		Citizen.Wait(smokeTime)

		StopParticleFxLooped(smoke, false)
		print("Fumaça removida após ", smokeTime / 1000, " segundos.") -- Print no console
	end)
end)

CreateThread(function()
	while true do
		local disparadaOn = GetConvar('profile_0xbda038a7') == '1'
		if disparadaOn then
			local ped = PlayerPedId()
			if IsPedRunning(ped) or IsPedSprinting(ped) or IsControlPressed(0, 21) then
				SetPedCanRagdoll(ped, true)
				SetPedToRagdoll(ped, 1500, 2000, 0, false, false, false)
				TriggerEvent("Notify", "important", "Desative o modo disparada para correr", 5000)
				Wait(1000)
			end
		end
		Wait(1000)
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- CAMERA ZOOM - TECLA I
-----------------------------------------------------------------------------------------------------------------------------------------
local zoomActive = false
local zoomCam = nil
local camActive = false
local targetFov = 15.0
local defaultFov = 50.0
local currentFov = defaultFov
local zoomSpeed = 0.05

lib.addKeybind({
	name = 'camera_zoom',
	description = 'Zoom suave da câmera',
	defaultKey = 'I',
	onPressed = function()
		zoomActive = true
	end,
	onReleased = function()
		zoomActive = false
	end
})

CreateThread(function()
	while true do
		local wait = 100

		if zoomActive or camActive then
			wait = 5

			if zoomActive then
				DisableControlAction(0, 21, true)
			end

			local target = zoomActive and targetFov or defaultFov
			local ped = PlayerPedId()

			if not DoesCamExist(zoomCam) then
				zoomCam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
				local camCoords = GetGameplayCamCoord()
				SetCamCoord(zoomCam, camCoords.x, camCoords.y, camCoords.z)
				SetCamRot(zoomCam, GetGameplayCamRot(2), 2)
				SetCamFov(zoomCam, GetGameplayCamFov())
				currentFov = GetGameplayCamFov()
			end

			if not camActive then
				RenderScriptCams(true, false, 0, true, false)
				camActive = true
			end

			local camCoords = GetGameplayCamCoord()
			local camRot = GetGameplayCamRot(2)
			SetCamCoord(zoomCam, camCoords.x, camCoords.y, camCoords.z)
			SetCamRot(zoomCam, camRot.x, camRot.y, camRot.z, 2)

			if math.abs(currentFov - target) > 0.1 then
				currentFov = currentFov + (target - currentFov) * zoomSpeed
				SetCamFov(zoomCam, currentFov)
			else
				currentFov = target
				SetCamFov(zoomCam, target)

				if not zoomActive and currentFov == defaultFov then
					RenderScriptCams(false, false, 0, true, false)
					DestroyCam(zoomCam, false)
					zoomCam = nil
					camActive = false
				end
			end
		end

		Wait(wait)
	end
end)

local megaphoneActive = false
local megaphoneRange = 150.0
local savedProximity = 10.0
local megaphoneProp = nil

local submixClose = nil
local submixFar = nil
local megaphoneUsers = {}

function CreateSubmixes()
    submixClose = CreateAudioSubmix("megaphone_close", 0)
    AddAudioSubmixOutput(submixClose, 0)
    SetAudioSubmixOutputVolumes(submixClose, 0, 3.0, 3.0, 3.0, 3.0, 3.0, 3.0)
    SetAudioSubmixEffectRadioFx(submixClose, 0)
    SetAudioSubmixEffectParamFloat(submixClose, 0, GetHashKey("default"), 1.0)
    SetAudioSubmixEffectParamFloat(submixClose, 0, GetHashKey("freq_low"), 300.0)
    SetAudioSubmixEffectParamFloat(submixClose, 0, GetHashKey("freq_hi"), 3000.0)
    SetAudioSubmixEffectParamFloat(submixClose, 0, GetHashKey("fudge"), 0.3)
    SetAudioSubmixEffectParamFloat(submixClose, 0, GetHashKey("volume"), 2.5)

    submixFar = CreateAudioSubmix("megaphone_far", 0)
    AddAudioSubmixOutput(submixFar, 0)
    SetAudioSubmixOutputVolumes(submixFar, 0, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0)
    SetAudioSubmixEffectRadioFx(submixFar, 0)
    SetAudioSubmixEffectParamFloat(submixFar, 0, GetHashKey("default"), 1.0)
    SetAudioSubmixEffectParamFloat(submixFar, 0, GetHashKey("freq_low"), 200.0)
    SetAudioSubmixEffectParamFloat(submixFar, 0, GetHashKey("freq_hi"), 1200.0)
    SetAudioSubmixEffectParamFloat(submixFar, 0, GetHashKey("fudge"), 0.85)
    SetAudioSubmixEffectParamFloat(submixFar, 0, GetHashKey("volume"), 1.5)
end

function LoadAnim(dict)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(10)
    end
end

function AttachMegaphone(ped)
    local model = GetHashKey("prop_megaphone_01")
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(10)
    end
    megaphoneProp = CreateObject(model, 0.0, 0.0, 0.0, true, true, false)
    AttachEntityToEntity(megaphoneProp, ped, GetPedBoneIndex(ped, 28422), 0.05, 0.054, -0.006, -71.8855, -13.0889, -16.0242, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(model)
end

function RemoveMegaphone()
    if megaphoneProp and DoesEntityExist(megaphoneProp) then
        DeleteEntity(megaphoneProp)
        megaphoneProp = nil
    end
end

CreateThread(function()
    CreateSubmixes()
end)

CreateThread(function()
    while true do
        local sleep = 500

        if next(megaphoneUsers) then
            sleep = 300
            local myPos = GetEntityCoords(PlayerPedId())

            for serverId, _ in pairs(megaphoneUsers) do
                local targetPed = GetPlayerPed(GetPlayerFromServerId(serverId))

                if targetPed and DoesEntityExist(targetPed) then
                    local dist = #(myPos - GetEntityCoords(targetPed))

                    if dist > megaphoneRange then
                        MumbleSetVolumeOverrideByServerId(serverId, -1.0)
                        MumbleSetSubmixForServerId(serverId, -1)
                    elseif dist > 15.0 then
                        local vol = 0.5 * (1.0 - (dist / megaphoneRange))
                        MumbleSetVolumeOverrideByServerId(serverId, vol)
                        MumbleSetSubmixForServerId(serverId, submixFar)
                    else
                        MumbleSetVolumeOverrideByServerId(serverId, 0.5)
                        MumbleSetSubmixForServerId(serverId, submixClose)
                    end
                else
                    MumbleSetVolumeOverrideByServerId(serverId, -1.0)
                    MumbleSetSubmixForServerId(serverId, -1)
                end
            end
        end

        Wait(sleep)
    end
end)

RegisterCommand("megafone", function()
    megaphoneActive = not megaphoneActive
    local ped = PlayerPedId()

    if megaphoneActive then
        savedProximity = MumbleGetTalkerProximity()
        MumbleSetTalkerProximity(megaphoneRange)

        LoadAnim("molly@megaphone")
        TaskPlayAnim(ped, "molly@megaphone", "megaphone_clip", 2.0, 2.0, -1, 49, 0, false, false, false)
        AttachMegaphone(ped)

        TriggerServerEvent("megaphone:toggle", true)
    else
        MumbleSetTalkerProximity(savedProximity)

        StopAnimTask(ped, "molly@megaphone", "megaphone_clip", 2.0)
        RemoveMegaphone()
        RemoveAnimDict("molly@megaphone")

        TriggerServerEvent("megaphone:toggle", false)
    end
end, false)

RegisterNetEvent("megaphone:denied")
AddEventHandler("megaphone:denied", function()
    megaphoneActive = false
    local ped = PlayerPedId()
    MumbleSetTalkerProximity(savedProximity)
    StopAnimTask(ped, "molly@megaphone", "megaphone_clip", 2.0)
    RemoveMegaphone()
    RemoveAnimDict("molly@megaphone")
    TriggerEvent("Notify", "negado", "Apenas policiais podem usar o megafone.")
end)

RegisterNetEvent("megaphone:sync")
AddEventHandler("megaphone:sync", function(targetServerId, active)
    if active then
        megaphoneUsers[targetServerId] = true
    else
        megaphoneUsers[targetServerId] = nil
        MumbleSetVolumeOverrideByServerId(targetServerId, -1.0)
        MumbleSetSubmixForServerId(targetServerId, -1)
    end
end)

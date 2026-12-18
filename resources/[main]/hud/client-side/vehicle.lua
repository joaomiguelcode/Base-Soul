local Fuel = 0
local Speed = 0
local Nitro = 0
local Tyres = 0
local Drift = false
local Locked = false
local Handbrake = false
local Headbeams = false
local Headlights = false
local ActualVehicle = nil

local NitroFuel = -1
local NitroFlame = false
local NitroActive = false
local NitroButton = GetGameTimer()
local NitroPercent = 0
local NitroStart = 0
local NitroVehicle = nil

local LightTrails = {}
local LightParticles = {}

local PurgeSprays = {}
local PurgeParticles = {}
local SprayActive = false

local SeatbeltSpeed = 0
local SeatbeltLock = false
local SeatbeltVelocity = vec3(0, 0, 0)

CreateThread(function()
	LoadPtfxAsset("veh_xs_vehicle_mods")

	while true do
		local TimeDistance = 1500
		if LocalPlayer["state"]["Active"] and Display then
			local Ped = PlayerPedId()
			if IsPedInAnyVehicle(Ped) then
				TimeDistance = 500

				if not IsMinimapRendering() then
					SetBigmapActive(false, false)
					DisplayRadar(true)
					SetRadarZoom(0)
				end

				local Vehicle = GetVehiclePedIsUsing(Ped)
				local Rpm = GetVehicleCurrentRpm(Vehicle)
				local VFuel = GetVehicleFuelLevel(Vehicle)
				local Gear = GetVehicleCurrentGear(Vehicle)
				local VSpeed = GetEntitySpeed(Vehicle) * 3.6
				local VDrift = GetDriftTyresEnabled(Vehicle)
				local Plate = GetVehicleNumberPlateText(Vehicle)
				local VLocked = GetVehicleDoorLockStatus(Vehicle)
				local _, VHeadlight, VHighBeam = GetVehicleLightsState(Vehicle)

				if VSpeed > 0 then
					TimeDistance = 100
				end

				if VSpeed > 390 then
					SetEntityMaxSpeed(Vehicle,420.0)
				end

				if ActualVehicle ~= Vehicle then
					ActualVehicle = Vehicle
				end

				Drift = VDrift
				Locked = VLocked
				Headlights = VHeadlight
				Headbeams = VHighBeam

				local Tyre = 0
				for i = 0, 5 do
					if IsVehicleTyreBurst(Vehicle, i, true) then
						Tyre = Tyre + 1
					end
				end
				Tyres = Tyre

				local nitroShow = 0
				if NitroActive then
					nitroShow = NitroPercent
				else
					if NitroVehicle == Vehicle and NitroFuel >= 0 and NitroStart > 0 then
						nitroShow = math.floor((NitroFuel / NitroStart) * 100)
					elseif Entity(Vehicle).state["Nitro"] ~= nil then
						local rawNitro = parseInt(Entity(Vehicle).state["Nitro"])
						nitroShow = math.min(math.floor(rawNitro / 10), 100)
					end
				end

				Fuel = VFuel
				Speed = VSpeed

				local gearDisplay = Gear
				if (VSpeed == 0 and Gear == 0) or (VSpeed == 0 and Gear == 1) then
					gearDisplay = "N"
				elseif (VSpeed > 0 and Gear == 0) then
					gearDisplay = "R"
				end

				SendHud("show:vehicleHud", {
					rpm = math.floor(Rpm * 100),
					kmh = math.floor(VSpeed),
					engine = GetIsVehicleEngineRunning(Vehicle),
					seatbelt = SeatbeltLock,
					locked = VLocked ~= 1,
					fuel = math.floor(VFuel),
					nitro = nitroShow
				})
			else
				if ActualVehicle then
					ActualVehicle = nil

					Drift = false
					Locked = false
					Headbeams = false
					Headlights = false
					Nitro = 0
					NitroFuel = -1
					NitroVehicle = nil
					Tyres = 0
					Speed = 0

					if Handbrake then
						Handbrake = false
					end

					SendHud("hide:vehicleHud")

					if IsMinimapRendering() and not LocalPlayer.state.smartwatch then
						DisplayRadar(false)
					end
				end
			end
		end

		Wait(TimeDistance)
	end
end)

function nitroEnable()
	if GetGameTimer() >= NitroButton then
		local ped = PlayerPedId()
		if IsPedInAnyVehicle(ped) then
			NitroButton = GetGameTimer() + 5000
			local Vehicle = GetVehiclePedIsUsing(ped)
			if GetPedInVehicleSeat(Vehicle,-1) == ped then
				if GetVehicleTopSpeedModifier(Vehicle) < 50.0 then
					if NitroVehicle ~= Vehicle or NitroFuel < 0 then
						NitroFuel = (Entity(Vehicle).state["Nitro"] ~= nil) and parseInt(Entity(Vehicle).state["Nitro"]) or 0
						NitroStart = NitroFuel
						NitroVehicle = Vehicle
					end
					if NitroFuel >= 1 then
						if GetIsVehicleEngineRunning(Vehicle) then
							local Speed = GetEntitySpeed(Vehicle) * 3.6
							if Speed > 20 then
								if NitroStart > 0 then
									NitroPercent = math.floor((NitroFuel / NitroStart) * 100)
								end
								NitroActive = true
								while NitroActive do
									if NitroFuel >= 1 then
										NitroFuel = NitroFuel - 1
										if NitroStart > 0 then
											NitroPercent = math.floor((NitroFuel / NitroStart) * 100)
										end
										SetVehicleRocketBoostActive(Vehicle,true)
										SetVehicleBoostActive(Vehicle,true)
										ModifyVehicleTopSpeed(Vehicle,40.0)
										SetLightTrail(Vehicle,true)
										NitroFlame = true
										fireExaust(Vehicle)
										EnableVehicleExhaustPops(Vehicle,true)
									else
										if NitroFlame then
											NitroPercent = 0
											SetVehicleRocketBoostActive(Vehicle,false)
											TriggerServerEvent("hud:UpdateNitro",NetworkGetNetworkIdFromEntity(Vehicle),NitroFuel)
											SetVehicleBoostActive(Vehicle,false)
											ModifyVehicleTopSpeed(Vehicle,0.0)
											SetLightTrail(Vehicle,false)
											NitroActive = false
											NitroFlame = false
										end
									end

									Wait(50)
								end
							else
								SetPurgeSprays(Vehicle,true)
								SprayActive = true
							end
						else
							SetPurgeSprays(Vehicle,true)
							SprayActive = true
						end
					end
				end
			end
		end
	end
end

function nitroDisable()
	local ped = PlayerPedId()
	if IsPedInAnyVehicle(ped) then
		local Vehicle = GetVehiclePedIsUsing(ped)
		if NitroFlame then
			if NitroStart > 0 then
				NitroPercent = math.floor((NitroFuel / NitroStart) * 100)
			end
			SetVehicleRocketBoostActive(Vehicle,false)
			TriggerServerEvent("hud:UpdateNitro",NetworkGetNetworkIdFromEntity(Vehicle),NitroFuel)
			SetVehicleBoostActive(Vehicle,false)
			ModifyVehicleTopSpeed(Vehicle,0.0)
			SetLightTrail(Vehicle,false)
			NitroActive = false
			NitroFlame = false
		end

		if SprayActive then
			SetPurgeSprays(Vehicle,false)
			SprayActive = false
		end
	end
end

local exausts = {
	"exhaust","exhaust_2","exhaust_3","exhaust_4","exhaust_5","exhaust_6","exhaust_7","exhaust_8",
	"exhaust_9","exhaust_10","exhaust_11","exhaust_12","exhaust_13","exhaust_14","exhaust_15","exhaust_16"
}

function fireExaust(Vehicle)
	RequestNamedPtfxAsset("core")
	while not HasNamedPtfxAssetLoaded("core") do
		Wait(1)
	end

	for _,Exaust in ipairs(exausts) do
		local exaustNumber = GetEntityBoneIndexByName(Vehicle,Exaust)

		if exaustNumber > -1 then
			UseParticleFxAssetNextCall("core")
			StartParticleFxLoopedOnEntityBone("veh_backfire",Vehicle,0.0,0.0,0.0,0.0,0.0,0.0,exaustNumber,1.75,false,false,false)
		end
	end
end

RegisterCommand("+activeNitro", function()
	nitroEnable()
end)
RegisterCommand("-activeNitro", function()
	nitroDisable()
end)
RegisterKeyMapping("+activeNitro", "Ativação do nitro.", "keyboard", "LMENU")

function SetLightTrail(Vehicle, Enable)
	if LightTrails[Vehicle] == Enable then
		return
	end

	if Enable then
		local Particles = {}
		local LeftTrail = CreateLightTrail(Vehicle, GetEntityBoneIndexByName(Vehicle, "taillight_l"))
		local RightTrail = CreateLightTrail(Vehicle, GetEntityBoneIndexByName(Vehicle, "taillight_r"))

		Particles[#Particles + 1] = LeftTrail
		Particles[#Particles + 1] = RightTrail

		LightTrails[Vehicle] = true
		LightParticles[Vehicle] = Particles
	else
		if LightParticles[Vehicle] and #LightParticles[Vehicle] > 0 then
			for _, v in ipairs(LightParticles[Vehicle]) do
				StopLightTrail(v)
			end
		end

		LightTrails[Vehicle] = nil
		LightParticles[Vehicle] = nil
	end
end

function CreateLightTrail(Vehicle, Bone)
	UseParticleFxAssetNextCall("core")
	local Particle = StartParticleFxLoopedOnEntityBone("veh_light_red_trail", Vehicle, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, Bone,
		1.0, false, false, false)
	SetParticleFxLoopedEvolution(Particle, "speed", 1.0, false)

	return Particle
end

function StopLightTrail(Particle)
	CreateThread(function()
		local endTime = GetGameTimer() + 500
		while GetGameTimer() < endTime do
			Wait(1)
			local now = GetGameTimer()
			local Scale = (endTime - now) / 500
			SetParticleFxLoopedScale(Particle, Scale)
			SetParticleFxLoopedAlpha(Particle, Scale)
		end

		StopParticleFxLooped(Particle)
	end)
end

function SetPurgeSprays(Vehicle, Enable)
	if PurgeSprays[Vehicle] == Enable then
		return
	end

	if Enable then
		local Particles = {}
		local Bone = GetEntityBoneIndexByName(Vehicle, "bonnet")
		local Position = GetWorldPositionOfEntityBone(Vehicle, Bone)
		local Offset = GetOffsetFromEntityGivenWorldCoords(Vehicle, Position["x"], Position["y"], Position["z"])

		for i = 0, 3 do
			local LeftPurge = CreatePurgeSprays(Vehicle, Offset["x"] - 0.5, Offset["y"] + 0.05, Offset["z"], 40.0, -20.0,
				0.0, 0.5)
			local RightPurge = CreatePurgeSprays(Vehicle, Offset["x"] + 0.5, Offset["y"] + 0.05, Offset["z"], 40.0, 20.0,
				0.0, 0.5)

			Particles[#Particles + 1] = LeftPurge
			Particles[#Particles + 1] = RightPurge
		end

		PurgeSprays[Vehicle] = true
		PurgeParticles[Vehicle] = Particles
	else
		if PurgeParticles[Vehicle] then
			RemoveParticleFxFromEntity(Vehicle)
		end

		PurgeSprays[Vehicle] = nil
		PurgeParticles[Vehicle] = nil
	end
end

function CreatePurgeSprays(Vehicle, xOffset, yOffset, zOffset, xRot, yRot)
	UseParticleFxAssetNextCall("core")
	return StartParticleFxNonLoopedOnEntity("ent_sht_steam", Vehicle, xOffset, yOffset, zOffset, xRot, yRot, 0.0,
		0.5, false, false, false)
end

function spaceEnable()
	if not Handbrake then
		Handbrake = true
	end
end

function spaceDisable()
	if Handbrake then
		Handbrake = false
	end
end

RegisterCommand("+SpaceVehicle", spaceEnable)
RegisterCommand("-SpaceVehicle", spaceDisable)
RegisterKeyMapping("+SpaceVehicle", "Freio do veículo.", "keyboard", "SPACE")

CreateThread(function()
	while true do
		local TimeDistance = 999
		if LocalPlayer["state"]["Active"] then
			local Ped = PlayerPedId()
			if IsPedInAnyVehicle(Ped) then
				if not IsPedOnAnyBike(Ped) and not IsPedInAnyHeli(Ped) and not IsPedInAnyPlane(Ped) then
					TimeDistance = 1

					local Vehicle = GetVehiclePedIsUsing(Ped)
					local Speed = GetEntitySpeed(Vehicle) * 3.6
					if SeatbeltLock then
						DisableControlAction(1,75,true)
					end

					if (SeatbeltSpeed - Speed) >= 50 and not SeatbeltLock then
						if (SeatbeltSpeed - Speed) >= 60 and not SeatbeltLock then
							SmashVehicleWindow(Vehicle, 6)
							SetEntityNoCollisionEntity(Ped, Vehicle, false)
							SetEntityNoCollisionEntity(Vehicle, Ped, false)
							TriggerServerEvent("hud:VehicleEject", SeatbeltVelocity)

							Wait(500)

							SetEntityNoCollisionEntity(Ped, Vehicle, true)
							SetEntityNoCollisionEntity(Vehicle, Ped, true)
						end

						SeatbeltVelocity = GetEntityVelocity(Vehicle)
						SeatbeltSpeed = Speed
					end
				end
			else
				if SeatbeltSpeed ~= 0 then
					SeatbeltSpeed = 0
				end

				if SeatbeltLock then
					SeatbeltLock = false
				end

				if NitroFlame then
					nitroDisable()
				end
			end
		end

		Wait(TimeDistance)
	end
end)

RegisterCommand("Beltz", function(source)
	local Ped = PlayerPedId()
	if IsPedInAnyVehicle(Ped) then
		if not IsPedOnAnyBike(Ped) and not IsPedInAnyHeli(Ped) and not IsPedInAnyPlane(Ped) then
			if SeatbeltLock then
				TriggerEvent("sounds:Private", "unbelt", 0.5)
				SeatbeltLock = false
			else
				TriggerEvent("sounds:Private", "belt", 0.5)
				SeatbeltLock = true
			end
		end
	end
end)

RegisterKeyMapping("Beltz", "Colocar/Retirar o cinto.", "keyboard", "G")

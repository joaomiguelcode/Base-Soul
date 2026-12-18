-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp", "lib/Tunnel")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
vSERVER = Tunnel.getInterface("dealership")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Mount = nil
local Camera = nil
local LastModel = ""
local OriginalCoords = nil
local MenuOpen = false
-----------------------------------------------------------------------------------------------------------------------------------------
-- CAMERAACTIVE
-----------------------------------------------------------------------------------------------------------------------------------------
function CameraActive()
	if DoesCamExist(Camera) then
		RenderScriptCams(false, false, 0, false, false)
		SetCamActive(Camera, false)
		DestroyCam(Camera, false)
		Camera = nil
	end

	local interiorId = GetInteriorAtCoords(-830.46,-2336.38,14.57)
	if interiorId ~= 0 then
		ForceRoomForEntity(PlayerPedId(), interiorId, 0)
		RefreshInterior(interiorId)
		while not IsInteriorReady(interiorId) do
			Wait(100)
		end
	end

	Camera = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
	SetCamCoord(Camera, -830.46,-2336.38,14.57 + 0.5)
	SetCamRot(Camera, 0.0, 0.0, 25.52)
	SetCamActive(Camera, true)

	SetFocusPosAndVel(-830.46,-2336.38,14.57, 0.0, 0.0, 0.0)

	Wait(100)

	RenderScriptCams(true, false, 0, true, true)
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- PDM:OPEN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("pdm:Open")
AddEventHandler("pdm:Open", function()
	TriggerEvent('toogle:showroom', false)
	TriggerEvent("hud:Active", false)
	
	if DoesEntityExist(Mount) then
		DeleteEntity(Mount)
	end

	local Ped = PlayerPedId()
	if not LocalPlayer["state"]["Buttons"] and not LocalPlayer["state"]["Commands"] and GetEntityHealth(Ped) > 100 and not exports["hud"]:Wanted() then
		MenuOpen = true

		OriginalCoords = GetEntityCoords(Ped)

		SetEntityCoords(Ped, -831.66, -2333.47, 14.57)

		SetEntityVisible(Ped, false, false)
		SetEntityCollision(Ped, false, false)
		FreezeEntityPosition(Ped, true)

		RequestCollisionAtCoord(-831.66, -2333.47, 14.57)

		local timeout = 0
		while not HasCollisionLoadedAroundEntity(Ped) and timeout < 50 do
			Wait(100)
			timeout = timeout + 1
		end

		DoScreenFadeOut(0)
		Wait(100)
		DoScreenFadeIn(500)

		CameraActive()
		
		SetNuiFocus(true, true)
		SetCursorLocation(0.5, 0.5)
		TriggerEvent("dynamic:closeSystem")
		
		local VehicleGlobal = VehicleGlobal()
		local FilteredVehicles = {}
		for key, vehicle in pairs(VehicleGlobal) do
			if vehicle["Dealership"] == nil or vehicle["Dealership"] == false then
				FilteredVehicles[key] = vehicle
			end
		end
		SendNUIMessage({ name = "Open", payload = FilteredVehicles })
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- CLOSE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Close", function(Data, Callback)
	TriggerEvent("hud:Active", true)
	TriggerEvent('toogle:showroom', true)
	SetNuiFocus(false, false)
	SetCursorLocation(0.5, 0.5)
	MenuOpen = false

	local Ped = PlayerPedId()

	SetEntityVisible(Ped, true, false)
	SetEntityCollision(Ped, true, true)
	FreezeEntityPosition(Ped, false)

	if OriginalCoords then
		SetEntityCoords(Ped, OriginalCoords.x, OriginalCoords.y, OriginalCoords.z)
		OriginalCoords = nil
	end

	if DoesEntityExist(Mount) then
		DeleteEntity(Mount)
	end

	if DoesCamExist(Camera) then
		RenderScriptCams(false, false, 0, false, false)
		SetCamActive(Camera, false)
		DestroyCam(Camera, false)
		Camera = nil
	end

	ClearFocus()

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- MOUNT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Mount", function(Data, Callback)
	if LoadModel(Data) and LastModel ~= Data then
		TriggerEvent("hud:Active", false)
		if DoesEntityExist(Mount) then
			DeleteEntity(Mount)
		end

		Mount = CreateVehicle(Data,-833.28,-2330.96,14.15,209.77, false, false)
		SetVehicleNumberPlateText(Mount, "PDMSPORT")
		SetEntityCollision(Mount, false, false)
		FreezeEntityPosition(Mount, true)
		SetEntityInvincible(Mount, true)
		SetVehicleDirtLevel(Mount, 0.0)
		SetModelAsNoLongerNeeded(Data)
		LastModel = Data
	end

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BUY
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Buy", function(Data, Callback)
	TriggerEvent("hud:Active", true)
	vSERVER.Buy(Data)

	Callback("Ok")
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- ROTATE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Rotate", function(Data, Callback)
	if DoesEntityExist(Mount) then
		if Data == "Left" then
			SetEntityHeading(Mount, GetEntityHeading(Mount) - 5)
		else
			SetEntityHeading(Mount, GetEntityHeading(Mount) + 5)
		end
	end

	Callback("Ok")
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- DRIVE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Drive", function(Data, Callback)
	if vSERVER.CheckDrive() then
		SetNuiFocus(false, false)
		SetCursorLocation(0.5, 0.5)

		ClearFocus()

		if LoadModel(Data) then
			if DoesEntityExist(Mount) then
				DeleteEntity(Mount)
			end

			local Ped = PlayerPedId()
			Mount = CreateVehicle(Data, -823.95,-2359.48,14.2,328.82, false, false)

			SetEntityInvincible(Mount, true)
			SetPedIntoVehicle(Ped, Mount, -1)
			SetVehicleModKit(Mount, 0)
			SetVehicleMod(Mount, 0, GetNumVehicleMods(Mount, 0) - 1, false)
			SetVehicleMod(Mount, 1, GetNumVehicleMods(Mount, 1) - 1, false)
			SetVehicleMod(Mount, 2, GetNumVehicleMods(Mount, 2) - 1, false)
			SetVehicleMod(Mount, 3, GetNumVehicleMods(Mount, 3) - 1, false)
			SetVehicleMod(Mount, 4, GetNumVehicleMods(Mount, 4) - 1, false)
			SetVehicleMod(Mount, 5, GetNumVehicleMods(Mount, 5) - 1, false)
			SetVehicleMod(Mount, 6, GetNumVehicleMods(Mount, 6) - 1, false)
			SetVehicleMod(Mount, 7, GetNumVehicleMods(Mount, 7) - 1, false)
			SetVehicleMod(Mount, 8, GetNumVehicleMods(Mount, 8) - 1, false)
			SetVehicleMod(Mount, 9, GetNumVehicleMods(Mount, 9) - 1, false)
			SetVehicleMod(Mount, 10, GetNumVehicleMods(Mount, 10) - 1, false)
			SetVehicleMod(Mount, 11, GetNumVehicleMods(Mount, 11) - 1, false)
			SetVehicleMod(Mount, 12, GetNumVehicleMods(Mount, 12) - 1, false)
			SetVehicleMod(Mount, 13, GetNumVehicleMods(Mount, 13) - 1, false)
			SetVehicleMod(Mount, 14, 16, false)
			SetVehicleMod(Mount, 15, GetNumVehicleMods(Mount, 15) - 2, false)
			SetVehicleMod(Mount, 16, GetNumVehicleMods(Mount, 16) - 1, false)
			ToggleVehicleMod(Mount, 17, true)
			ToggleVehicleMod(Mount, 18, true)
			ToggleVehicleMod(Mount, 19, true)
			ToggleVehicleMod(Mount, 20, true)
			ToggleVehicleMod(Mount, 21, true)
			ToggleVehicleMod(Mount, 22, true)
			SetVehicleMod(Mount, 25, GetNumVehicleMods(Mount, 25) - 1, false)
			SetVehicleMod(Mount, 27, GetNumVehicleMods(Mount, 27) - 1, false)
			SetVehicleMod(Mount, 28, GetNumVehicleMods(Mount, 28) - 1, false)
			SetVehicleMod(Mount, 30, GetNumVehicleMods(Mount, 30) - 1, false)
			SetVehicleMod(Mount, 33, GetNumVehicleMods(Mount, 33) - 1, false)
			SetVehicleMod(Mount, 34, GetNumVehicleMods(Mount, 34) - 1, false)
			SetVehicleMod(Mount, 35, GetNumVehicleMods(Mount, 35) - 1, false)
			SetVehicleMod(Mount, 38, GetNumVehicleMods(Mount, 38) - 1, true)
			SetVehicleTyreSmokeColor(Mount, 155, 0, 0)
			SetVehicleWindowTint(Mount, 1)
			SetVehicleTyresCanBurst(Mount, false)
			SetVehicleNumberPlateTextIndex(Mount, 5)
			SetVehicleModColor_1(Mount, 155, 0, 0)
			SetVehicleModColor_2(Mount, 135, 135)
			SetVehicleColours(Mount, 1, 0)
			SetVehicleExtraColours(Mount, 1, 0)
			SetVehicleNeonLightEnabled(Mount, 0, true)
			SetVehicleNeonLightEnabled(Mount, 1, true)
			SetVehicleNeonLightEnabled(Mount, 2, true)
			SetVehicleNeonLightEnabled(Mount, 3, true)
			SetVehicleNeonLightsColour(Mount, 155, 0, 0)

			SetVehicleNumberPlateText(Mount, "PDMSPORT")
			SetPedIntoVehicle(PlayerPedId(), Mount, -1)
			SetEntityInvincible(Mount, true)
			SetModelAsNoLongerNeeded(Data)
			TriggerServerEvent("engine:tryFuel","PDMSPORT", 100)

			LocalPlayer["state"]:set("Commands", true, true)
			LocalPlayer["state"]:set("TestDrive", true, false)

			while true do
				local Ped = PlayerPedId()
				if GetVehicleFuelLevel(Mount) < 50 then
					SetVehicleFuelLevel(Mount, GetVehicleFuelLevel(Mount) + 1)
				end
				if not IsPedInAnyVehicle(Ped) then
					vSERVER.RemoveDrive()
					SetEntityCoords(Ped, -835.99,-2350.12,14.69)
					LocalPlayer["state"]:set("Commands", false, true)
					LocalPlayer["state"]:set("TestDrive", false, false)

					if DoesEntityExist(Mount) then
						DeleteEntity(Mount)
						break
					end
				end

				Wait(1)
			end
		end
	end

	Callback("Ok")
end)
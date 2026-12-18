_RegisterCommand = RegisterCommand
function RegisterCommand(command, callback)
	_RegisterCommand(command, function(...)
		if not LocalPlayer.state.inRoyale then
			return callback(...)
		end
	end)
end

_IsControlJustPressed = IsControlJustPressed
function IsControlJustPressed(...)
	if LocalPlayer.state.inRoyale then
		return false
	else
		return _IsControlJustPressed(...)
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
STRP = {}
Tunnel.bindInterface("garages", STRP)
vSERVER = Tunnel.getInterface("garages")
-----------------------------------------------------------------------------------------------------------------------------------------
-- DECOR
-----------------------------------------------------------------------------------------------------------------------------------------
DecorRegister("PlayerVehicle", 3)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIAVEIS
-----------------------------------------------------------------------------------------------------------------------------------------
local searchBlip = nil
local vehHotwired = false
local anim = "machinic_loop_mechandplayer"
local animDict = "anim@amb@clubhouse@tutorial@bkr_tut_ig3@"
local menuOpen = false
local insideGarageInterior = false
local exitingInterior = false
local SecondsInterior = 0
local exitBlip = nil
local interiorVehicles = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIAVEIS
-----------------------------------------------------------------------------------------------------------------------------------------
local Garages = {

	--["1"] = {x = -348.89,y = -874.02, z = 31.31,
	--["1"] = { -343.62, -875.51, 30.75, 167.25 },
	--["2"] = { -339.98, -876.27, 30.75, 167.25 }
	--},

	["1"] = {
		x = 345.0,
		y = 4842.0,
		z = -59.01,
		["1"] = { -343.62, -875.51, 30.75, 167.25 },
	},

	--["2"] = {x = -340.57,y = 266.04,z = 85.68,
	--["1"] = { -349.47, 272.54, 84.77, 272.13 },
	--["2"] = { -349.5, 275.91, 84.69, 272.13 }
	--},

	--["3"] = {  x = -1184.94, y = -1509.99,z = 4.65,
	--["1"] = { -1183.29, -1495.81, 4.04, 121.89 },
	--["2"] = { -1185.23, -1493.28, 4.04, 121.89 }
	--},

	--["4"] = {x = 100.94,y = -1073.53,z = 29.37,
	--["1"] = { 104.39, -1078.53, 29.18, 345.83 }
	--},

	--["5"] = {x = 317.31,y = 2623.03,z = 44.45,
	--["1"] = { 329.1, 2623.44, 44.47, 25.52 }
	--},

	--["6"] = {x = -130.66,y = 6349.07,z = 31.49,
	--["1"] = { -134.45, 6349.59, 31.46, 42.52 },
	--["2"] = { -136.97, 6347.27, 31.46, 42.52 }
	--},
}

local STATIC_GARAGE_IDS = {

	["1"] = true,
	["2"] = true,
	["3"] = true,
	["4"] = true,
	["5"] = true,
	["6"] = true,
}

local function isStaticGarage(id)
	return STATIC_GARAGE_IDS[tostring(id)] == true
end

-- CreateThread(function()
-- 	for key,data in pairs(vSERVER.getPropGarages()) do
-- 		Garages[key] = data
-- 	end
-- end)

-- RegisterNetEvent("insertPropertyGarage")
-- AddEventHandler("insertPropertyGarage",function(key,data)
-- 	Garages[key] = data
-- end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- VEHICLEMODS
-----------------------------------------------------------------------------------------------------------------------------------------
function vehicleMods(veh, vehCustom)
	if vehCustom then
		SetVehicleModKit(veh, 0)

		if vehCustom["wheeltype"] ~= nil then
			SetVehicleWheelType(veh, vehCustom["wheeltype"])
		end

		if vehCustom["mods"] then
			for i = 0, 16 do
				if vehCustom["mods"][tostring(i)] ~= nil then
					SetVehicleMod(veh, i, vehCustom["mods"][tostring(i)])
				end
			end

			for i = 17, 22 do
				if vehCustom["mods"][tostring(i)] ~= nil then
					ToggleVehicleMod(veh, i, vehCustom["mods"][tostring(i)])
				end
			end

			for i = 23, 24 do
				if vehCustom["mods"][tostring(i)] ~= nil then
					if vehCustom["var"] == nil then
						vehCustom["var"] = {}
						vehCustom["var"][tostring(i)] = 0
					end

					SetVehicleMod(veh, i, vehCustom["mods"][tostring(i)], vehCustom["var"][tostring(i)])
				end
			end

			for i = 25, 48 do
				if vehCustom["mods"][tostring(i)] ~= nil then
					SetVehicleMod(veh, i, vehCustom["mods"][tostring(i)])
				end
			end
		end

		if vehCustom["neon"] ~= nil then
			for i = 0, 3 do
				SetVehicleNeonLightEnabled(veh, i, vehCustom["neon"][tostring(i)])
			end
		end

		if vehCustom["extras"] ~= nil then
			for i = 1, 12 do
				local onoff = tonumber(vehCustom["extras"][i])
				if onoff == 1 then
					SetVehicleExtra(veh, i, 0)
				else
					SetVehicleExtra(veh, i, 1)
				end
			end
		end

		if vehCustom["liverys"] ~= nil and vehCustom["liverys"] ~= 24 then
			SetVehicleLivery(veh, vehCustom["liverys"])
		end

		if vehCustom["plateIndex"] ~= nil and vehCustom["plateIndex"] ~= 4 then
			SetVehicleNumberPlateTextIndex(veh, vehCustom["plateIndex"])
		end

		SetVehicleXenonLightsColour(veh, vehCustom["xenonColor"])
		SetVehicleColours(veh, vehCustom["colors"][1], vehCustom["colors"][2])
		SetVehicleExtraColours(veh, vehCustom["extracolors"][1], vehCustom["extracolors"][2])
		SetVehicleNeonLightsColour(veh, vehCustom["lights"][1], vehCustom["lights"][2], vehCustom["lights"][3])
		SetVehicleTyreSmokeColor(veh, vehCustom["smokecolor"][1], vehCustom["smokecolor"][2], vehCustom["smokecolor"][3])

		if vehCustom["tint"] ~= nil then
			SetVehicleWindowTint(veh, vehCustom["tint"])
		end

		if vehCustom["dashColour"] ~= nil then
			SetVehicleInteriorColour(veh, vehCustom["dashColour"])
		end

		if vehCustom["interColour"] ~= nil then
			SetVehicleDashboardColour(veh, vehCustom["interColour"])
		end
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- SPAWNPOSITION
-----------------------------------------------------------------------------------------------------------------------------------------
function STRP.spawnPosition(openGarage)
	local Slot = "0"
	local checkSlot = 0
	local checkPos = nil
	local spawnSelected = {}

	repeat
		checkSlot = checkSlot + 1

		Slot = tostring(checkSlot)
		if Garages[openGarage][Slot] ~= nil then
			-- local _,Groundz = GetGroundZAndNormalFor_3dCoord(Garages[openGarage][Slot][1],Garages[openGarage][Slot][2],Garages[openGarage][Slot][3])
			spawnSelected = { Garages[openGarage][Slot][1], Garages[openGarage][Slot][2], Garages[openGarage][Slot][3], Garages
					[openGarage][Slot][4] }
			checkPos = GetClosestVehicle(spawnSelected[1], spawnSelected[2], spawnSelected[3], 2.501, 0, 71)
		end
	until not DoesEntityExist(checkPos) or Garages[openGarage][Slot] == nil

	if Garages[openGarage][tostring(checkSlot)] == nil then
		TriggerEvent("Notify", "important", "Vagas estão ocupadas.", 5000)
		return false
	end

	return spawnSelected
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- GHOSTMODE
-----------------------------------------------------------------------------------------------------------------------------------------
local function applyGhostMode(vehicle)
	if not DoesEntityExist(vehicle) then return end
	local ped = PlayerPedId()
	SetEntityAlpha(vehicle, 150, false)
	SetEntityAlpha(ped, 150, false)
	SetLocalPlayerAsGhost(true)
	CreateThread(function()
		Wait(10000)
		if DoesEntityExist(vehicle) then
			ResetEntityAlpha(vehicle)
		end
		if DoesEntityExist(ped) then
			ResetEntityAlpha(ped)
		end
		SetLocalPlayerAsGhost(false)
	end)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CREATEVEHICLE
-----------------------------------------------------------------------------------------------------------------------------------------
local pendingInteriorVehicles = 0

function createVehicle(vehModel, vehNet, vehEngine, vehCustom, vehWindows, vehTyres, isWork)
	CreateThread(function()
		local isInterior = insideGarageInterior or (not interiorVehiclesReady and pendingInteriorVehicles > 0)

		local Vehicle
		local tries = 0
		repeat
			Wait(100)
			tries = tries + 1
			if NetworkDoesNetworkIdExist(vehNet) then
				local ent = NetToEnt(vehNet)
				if DoesEntityExist(ent) then
					Vehicle = ent
				end
			end
		until Vehicle or tries >= 50

		if not Vehicle then
			if isInterior then
				pendingInteriorVehicles = pendingInteriorVehicles - 1
				if pendingInteriorVehicles <= 0 then
					pendingInteriorVehicles = 0
					interiorVehiclesReady = true
				end
			end
			return
		end

		if isInterior then
			FreezeEntityPosition(Vehicle, true)
			SetEntityCollision(Vehicle, false, false)
			SetVehicleOnGroundProperly(Vehicle)
		end

		local net = VehToNet(Vehicle)
		SetNetworkIdExistsOnAllMachines(net, true)
		SetNetworkIdCanMigrate(net, false)
		SetVehicleHasBeenOwnedByPlayer(Vehicle, true)

		if not isWork then
			SetVehicleEngineHealth(Vehicle, vehEngine + 0.0)

			if vehWindows then
				local vehWindows = json.decode(vehWindows)
				if vehWindows ~= nil then
					for k, v in pairs(vehWindows) do
						if not v then
							RemoveVehicleWindow(Vehicle, parseInt(k))
						end
					end
				end
			end

			if vehTyres then
				local vehTyres = json.decode(vehTyres)
				if vehTyres ~= nil then
					for k, Burst in pairs(vehTyres) do
						if Burst then
							SetVehicleTyreBurst(Vehicle, parseInt(k), true, 1000.0)
						end
					end
				end
			end
		else
			SetEntityHealth(Vehicle, 1000 + 0.0)
			SetVehicleEngineHealth(Vehicle, 1000 + 0.0)
			SetVehicleBodyHealth(Vehicle, 1000 + 0.0)
		end

		if vehCustom then
			if vehCustom.customPcolor then
				if DoesEntityExist(Vehicle) then
					TriggerServerEvent("nation:syncApplyMods", VehToNet(Vehicle), vehCustom)
				end
			else
				local ctries = 0
				while DoesEntityExist(Vehicle) and not NetworkHasControlOfEntity(Vehicle) and ctries < 30 do
					NetworkRequestControlOfEntity(Vehicle)
					Wait(100)
					ctries = ctries + 1
				end
				if not DoesEntityExist(Vehicle) then
					if isInterior then
						pendingInteriorVehicles = pendingInteriorVehicles - 1
						if pendingInteriorVehicles <= 0 then
							pendingInteriorVehicles = 0
							interiorVehiclesReady = true
						end
					end
					return
				end
				vehicleMods(Vehicle, vehCustom)
			end
		end

		if not DecorExistOn(Vehicle, "PlayerVehicle") then
			DecorSetInt(Vehicle, "PlayerVehicle", -1)
		end

		SetModelAsNoLongerNeeded(vehModel)

		if isInterior then
			FreezeEntityPosition(Vehicle, false)
			SetEntityCollision(Vehicle, true, true)
			SetVehicleOnGroundProperly(Vehicle)
			pendingInteriorVehicles = pendingInteriorVehicles - 1
			if pendingInteriorVehicles <= 0 then
				pendingInteriorVehicles = 0
				interiorVehiclesReady = true
			end
		end
	end)
end

RegisterNetEvent("garages:setInteriorVehicleCount")
AddEventHandler("garages:setInteriorVehicleCount", function(count)
	pendingInteriorVehicles = count
	interiorVehiclesReady = (count <= 0)

	if DoesBlipExist(exitBlip) then
		RemoveBlip(exitBlip)
	end
	exitBlip = AddBlipForCoord(-1264.7, -2971.5, -48.49)
	SetBlipSprite(exitBlip, 357)
	SetBlipColour(exitBlip, 1)
	SetBlipScale(exitBlip, 0.8)
	SetBlipAsShortRange(exitBlip, false)
	BeginTextCommandSetBlipName("STRING")
	AddTextComponentSubstringPlayerName("Saida")
	EndTextCommandSetBlipName(exitBlip)
end)

RegisterNetEvent("garages:createVehicle", createVehicle)

STRP.createVehicle = createVehicle

local function cleanInteriorVehicles()
	for plate, entity in pairs(interiorVehicles) do
		if DoesEntityExist(entity) then
			DeleteEntity(entity)
		end
	end
	interiorVehicles = {}
end

RegisterNetEvent("garages:cleanInteriorVehicles")
AddEventHandler("garages:cleanInteriorVehicles", cleanInteriorVehicles)

RegisterNetEvent("garages:spawnInteriorVehicles")
AddEventHandler("garages:spawnInteriorVehicles", function(vehicles)
	cleanInteriorVehicles()

	local interiorCoords = vector3(-1264.7, -2971.5, -48.49)
	RequestCollisionAtCoord(interiorCoords.x, interiorCoords.y, interiorCoords.z)
	local colTries = 0
	while not HasCollisionLoadedAroundEntity(PlayerPedId()) and colTries < 30 do
		Wait(100)
		colTries = colTries + 1
	end

	for _, veh in ipairs(vehicles) do
		CreateThread(function()
			local model = GetHashKey(veh.model)
			RequestModel(model)
			local tries = 0
			while not HasModelLoaded(model) and tries < 50 do
				Wait(100)
				tries = tries + 1
			end
			if not HasModelLoaded(model) then
				pendingInteriorVehicles = pendingInteriorVehicles - 1
				if pendingInteriorVehicles <= 0 then
					pendingInteriorVehicles = 0
					interiorVehiclesReady = true
				end
				return
			end

			local vehicle = CreateVehicle(model, veh.x, veh.y, veh.z, veh.heading, false, false)
			SetVehicleOnGroundProperly(vehicle)
			SetVehicleDoorsLocked(vehicle, 1)
			SetVehicleNumberPlateText(vehicle, veh.plate)

			SetVehicleEngineHealth(vehicle, (veh.engine or 1000) + 0.0)
			SetVehicleBodyHealth(vehicle, (veh.body or 1000) + 0.0)

			if veh.windows then
				local windows = json.decode(veh.windows)
				if windows then
					for k, v in pairs(windows) do
						if not v then
							RemoveVehicleWindow(vehicle, parseInt(k))
						end
					end
				end
			end

			if veh.tyres then
				local tyres = json.decode(veh.tyres)
				if tyres then
					for k, burst in pairs(tyres) do
						if burst then
							SetVehicleTyreBurst(vehicle, parseInt(k), true, 1000.0)
						end
					end
				end
			end

			if veh.custom then
				SetVehicleModKit(vehicle, 0)
				pcall(vehicleMods, vehicle, veh.custom)
			end

			if not DecorExistOn(vehicle, "PlayerVehicle") then
				DecorSetInt(vehicle, "PlayerVehicle", -1)
			end

			SetModelAsNoLongerNeeded(model)

			interiorVehicles[veh.plate] = vehicle

			pendingInteriorVehicles = pendingInteriorVehicles - 1
			if pendingInteriorVehicles <= 0 then
				pendingInteriorVehicles = 0
				interiorVehiclesReady = true
			end
		end)
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:DELETE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("garages:Delete")
AddEventHandler("garages:Delete", function(Vehicle)
	if Vehicle == nil or Vehicle == "" then
		Vehicle = vRP.ClosestVehicle(15)
	end

	tryDeleteVehicle(Vehicle)
end)

RegisterNetEvent('garages:tryDeleteVehicleByNetId', function(vehicleNetId)
	local vehicle = NetworkGetEntityFromNetworkId(vehicleNetId)
	tryDeleteVehicle(vehicle)
end)

RegisterNetEvent("garages:DeleteArea")
AddEventHandler("garages:DeleteArea", function(radius)
	local playerPed = PlayerPedId()
	local coords = GetEntityCoords(playerPed)
	local vehicles = GetGamePool("CVehicle")
	local count = 0

	for _, vehicle in ipairs(vehicles) do
		if DoesEntityExist(vehicle) and not IsPedAPlayer(vehicle) then
			local vehCoords = GetEntityCoords(vehicle)
			if #(coords - vehCoords) <= radius then
				tryDeleteVehicle(vehicle)
				count = count + 1
			end
		end
	end

	TriggerEvent("Notify", "success", "Deletados <b>" .. count .. "</b> veículo(s) num raio de <b>" .. radius .. "m</b>.", 5000)
end)

RegisterNetEvent("garages:StoreNearby")
AddEventHandler("garages:StoreNearby", function(data)
	local netId = tonumber(string.match(data, "^(%d+)%-"))
	if netId then
		local vehicle = NetworkGetEntityFromNetworkId(netId)
		if DoesEntityExist(vehicle) then
			tryDeleteVehicle(vehicle)
		end
	end
end)

RegisterNetEvent("garages:EnterGarage")
AddEventHandler("garages:EnterGarage", function(garageId)
	TriggerServerEvent("garages:TryEnter", garageId, nil)
end)

function tryDeleteVehicle(Vehicle)
	if IsEntityAVehicle(Vehicle) then
		local Tyres = {}
		local Doors = {}
		local Windows = {}

		for i = 0, 5 do
			Doors[i] = IsVehicleDoorDamaged(Vehicle, i)
		end

		for i = 0, 5 do
			Windows[i] = IsVehicleWindowIntact(Vehicle, i)
		end

		for i = 0, 7 do
			local Status = false

			if GetTyreHealth(Vehicle, i) ~= 1000.0 then
				Status = true
			end
			Tyres[i] = Status
		end

		if DecorExistOn(Vehicle, "PlayerVehicle") then
			DecorRemove(Vehicle, "PlayerVehicle")
		end

		TriggerServerEvent("garages:tryDelete",
			VehToNet(Vehicle),
			GetVehicleEngineHealth(Vehicle),
			GetVehicleBodyHealth(Vehicle),
			GetVehicleFuelLevel(Vehicle),
			Doors,
			Windows,
			Tyres,
			GetVehicleNumberPlateText(Vehicle),
			false
		)
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- SEARCHBLIP
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("garages:searchBlip", function(vehCoords)
	if DoesBlipExist(searchBlip) then
		RemoveBlip(searchBlip)
		searchBlip = nil
	end

	searchBlip = AddBlipForCoord(vehCoords["x"], vehCoords["y"], vehCoords["z"])
	SetBlipSprite(searchBlip, 225)
	SetBlipColour(searchBlip, 2)
	SetBlipScale(searchBlip, 0.6)
	SetBlipAsShortRange(searchBlip, true)
	BeginTextCommandSetBlipName("STRING")
	AddTextComponentString("Veículo")
	EndTextCommandSetBlipName(searchBlip)

	SetTimeout(30000, function()
		RemoveBlip(searchBlip)
		searchBlip = nil
	end)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- STARTANIMHOTWIRED
-----------------------------------------------------------------------------------------------------------------------------------------
function STRP.startAnimHotwired()
	vehHotwired = true

	RequestAnimDict(animDict)
	while not HasAnimDictLoaded(animDict) do
		Wait(1)
	end

	TaskPlayAnim(PlayerPedId(), animDict, anim, 8.0, 8.0, -1, 49, 5.0, 0, 0, 0)
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- STOPANIMHOTWIRED
-----------------------------------------------------------------------------------------------------------------------------------------
function STRP.stopAnimHotwired(Vehicle)
	RequestAnimDict(animDict)
	while not HasAnimDictLoaded(animDict) do
		Wait(1)
	end

	vehHotwired = false
	StopAnimTask(PlayerPedId(), animDict, anim, 8.0)

	if Vehicle ~= nil then
		local net = NetworkGetNetworkIdFromEntity(Vehicle)
		SetNetworkIdExistsOnAllMachines(net, true)
		SetNetworkIdCanMigrate(net, false)
		SetVehicleHasBeenOwnedByPlayer(Vehicle, true)
		-- SetEntityAsNoLongerNeeded(Vehicle)

		if not DecorExistOn(Vehicle, "PlayerVehicle") then
			DecorSetInt(Vehicle, "PlayerVehicle", -1)
		end
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- UPDATEHOTWIRED
-----------------------------------------------------------------------------------------------------------------------------------------
function STRP.updateHotwired(status)
	vehHotwired = status
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- LOOPHOTWIRED
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		local TimeDistance = 999
		if LocalPlayer["state"]["Route"] == 0 and not LocalPlayer.state.inEvent then
			local Ped = PlayerPedId()
			if IsPedInAnyVehicle(Ped) then
				local Vehicle = GetVehiclePedIsUsing(Ped)
				-- local Plate = GetVehicleNumberPlateText(Vehicle)

				if GetPedInVehicleSeat(Vehicle, -1) == Ped and Entity(Vehicle).state["bHotwired"] == nil and GetVehicleClass(Vehicle) ~= 14 and not LocalPlayer["state"]["Arena"] and not Entity(Vehicle).state.inTraining then
					SetVehicleEngineOn(Vehicle, false, true, true)
					DisablePlayerFiring(Ped, true)
					TimeDistance = 1
				end

				if Hotwired and Vehicle then
					DisableControlAction(1, 75, true)
					DisableControlAction(1, 20, true)
					TimeDistance = 1
				end
			end
		end

		Wait(TimeDistance)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GETNEARBYOWNEDVEHICLE
-----------------------------------------------------------------------------------------------------------------------------------------
function getNearbyOwnedVehicle(radius)
	local ped = PlayerPedId()
	local coords = GetEntityCoords(ped)
	local vehicles = GetGamePool('CVehicle')
	local closestVehicle = nil
	local closestDistance = radius

	for _, vehicle in pairs(vehicles) do
		if DoesEntityExist(vehicle) and not IsPedInVehicle(ped, vehicle, false) then
			local vehCoords = GetEntityCoords(vehicle)
			local distance = #(coords - vehCoords)

			if distance <= closestDistance then
				closestVehicle = vehicle
				closestDistance = distance
			end
		end
	end

	if closestVehicle then
		local plate = GetVehicleNumberPlateText(closestVehicle)
		if plate and #plate > 0 then
			local normalizedPlate = plate:gsub("%s+", "")
			return { vehicle = VehToNet(closestVehicle), plate = normalizedPlate }
		end
	end

	return nil
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADOPEN
-----------------------------------------------------------------------------------------------------------------------------------------
local SecondsGarage = 0
CreateThread(function()
	Wait(5000)
	while true do
		local timeDistance = 999
		local ped = PlayerPedId()

		if not IsPedInAnyVehicle(ped) then
			local coords = GetEntityCoords(ped)

			for k, v in pairs(Garages) do
				local distance = #(coords - vec3(v["x"], v["y"], v["z"]))

				if distance <= 10 then
					timeDistance = 0

					DrawMarker(36, v["x"], v["y"], v["z"] - 0.6, 0, 0, 0, 0.0, 0, 0, 0.8, 0.8, 0.9, 86, 196, 242, 100, 0, 1, 0, 1)

					if IsControlJustPressed(1, 38) and distance <= 1.0 and MumbleIsConnected() and SecondsGarage < GetGameTimer() and not exports["dynamic"]:isMenuOpen() then
						SecondsGarage = GetGameTimer() + 5000

						local nearbyVehicle = nil
						if not insideGarageInterior then
							nearbyVehicle = getNearbyOwnedVehicle(15.0)
						end
						TriggerServerEvent("garages:TryEnter", k, nearbyVehicle)
					end
				end
			end
		end
		Wait(timeDistance)
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:UPDATELOCS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("garages:Propertys")
AddEventHandler("garages:Propertys", function(Table)
	for Name, v in pairs(Table) do
		Garages[Name] = {
			["x"] = v["x"],
			["y"] = v["y"],
			["z"] = v["z"],
			["1"] = v["1"],
			type = "House"
		}
	end
end)

RegisterNetEvent("garages:updateLocs")
AddEventHandler("garages:updateLocs", function(homeName, homeInfos)
	Garages[homeName] = homeInfos
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:UPDATEREMOVE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("garages:updateRemove")
AddEventHandler("garages:updateRemove", function(homeName, homeInfos)
	if Garages[homeName] then
		Garages[homeName] = nil
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:ALLLOCS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("garages:allLocs")
AddEventHandler("garages:allLocs", function(garageTable)
	for k, v in pairs(garageTable) do
		Garages[k] = v
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DELETE:VEH
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent('deleteVeh')
AddEventHandler('deleteVeh', function(k)
	DeleteVehicle(k)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGE INTERIOR
-----------------------------------------------------------------------------------------------------------------------------------------
local teleportSafetyActive = false

RegisterNetEvent("garages:StartTeleport")
AddEventHandler("garages:StartTeleport", function()
	DoScreenFadeOut(500)
	Wait(600)
	teleportSafetyActive = true
	CreateThread(function()
		local safetyTimer = 0
		while teleportSafetyActive and safetyTimer < 100 do
			Wait(100)
			safetyTimer = safetyTimer + 1
		end
		if teleportSafetyActive then
			teleportSafetyActive = false
			interiorVehiclesReady = true
			pendingInteriorVehicles = 0
			if not IsScreenFadedIn() then
				DoScreenFadeIn(500)
			end
		end
	end)
end)

RegisterNetEvent("garages:CancelTeleport")
AddEventHandler("garages:CancelTeleport", function()
	teleportSafetyActive = false
	if DoesBlipExist(exitBlip) then
		RemoveBlip(exitBlip)
		exitBlip = nil
	end
	Wait(300)
	DoScreenFadeIn(500)
end)

local interiorVehiclesReady = false

RegisterNetEvent("garages:InteriorReady")
AddEventHandler("garages:InteriorReady", function(totalVehicles)
	teleportSafetyActive = false
	insideGarageInterior = true
	exitingInterior = false

	local interiorCoords = vector3(-1264.7, -2971.5, -48.49)
	RequestCollisionAtCoord(interiorCoords.x, interiorCoords.y, interiorCoords.z)

	local timeout = 0
	while not HasCollisionLoadedAroundEntity(PlayerPedId()) and timeout < 50 do
		Wait(100)
		timeout = timeout + 1
	end

	if totalVehicles and totalVehicles > 0 then
		TriggerEvent("Notify", "importante", "Seus veículos estão sendo carregados...", 3000)

		local waitTimeout = 0
		while not interiorVehiclesReady and waitTimeout < 100 do
			Wait(100)
			waitTimeout = waitTimeout + 1
		end
	end

	interiorVehiclesReady = false

	Wait(300)
	DoScreenFadeIn(500)
end)

RegisterNetEvent("garages:OpenMenu")
AddEventHandler("garages:OpenMenu", function(garageId, vehicles, nearbyVehicle)
	if nearbyVehicle then
		exports["dynamic"]:AddButton("Guardar " .. nearbyVehicle.label,
			"Guardar este veículo próximo (" .. nearbyVehicle.plate .. ").", "garages:StoreNearby",
			nearbyVehicle.netId .. "-" .. nearbyVehicle.plate, false, false)
		-- exports["dynamic"]:AddButton("Entrar na Garagem", "Acessar a garagem normalmente.", "garages:EnterGarage", garageId, false, false)
	else
		exports["dynamic"]:AddButton("Guardar", "Guardar o veículo mais próximo.", "garages:Delete", "", false, false)
	end

	exports["dynamic"]:AddButton("Vaga", "Comprar vaga de garagem.", "garages:buySlot", "", false, true)

	if parseInt(#vehicles) > 0 then
		for _, v in pairs(vehicles) do
			local vehName = v[1]
			local vehLabel = v[2]

			exports["dynamic"]:AddButton("Pegar", "Clique para pegar o veículo.", "garages:Spawn", vehName .. "-" .. garageId,
				vehName, true)
			exports["dynamic"]:AddButton("Taxas", "Clique para pagar as taxas.", "garages:Tax", vehName, vehName, true)
			exports["dynamic"]:AddButton("Transferência", "Transferir para outra pessoa.", "garages:Transfer", vehName, vehName,
				true)
			if not VehicleNoSell(vehName) then
				exports["dynamic"]:AddButton("Vender", "Clique para vender o veículo.", "garages:SellVehicles", vehName, vehName,
					true)
			end
			exports["dynamic"]:AddButton("Guardar Veículo", "Guardar este veículo.", "garages:Store", vehName, vehName, true)
			exports["dynamic"]:SubMenu(vehLabel, "Todas as funções do veículo.", vehName)
		end
	end

	exports["dynamic"]:openMenu()
end)

RegisterNetEvent("garages:ExitComplete")
AddEventHandler("garages:ExitComplete", function(vehNet, vehCustom, vehEngine, vehWindows, vehTyres)
	cleanInteriorVehicles()
	insideGarageInterior = false
	exitingInterior = false

	if DoesBlipExist(exitBlip) then
		RemoveBlip(exitBlip)
		exitBlip = nil
	end

	if vehNet then
		local veh = 0
		local attempts = 0
		while (not veh or veh == 0 or not DoesEntityExist(veh)) and attempts < 50 do
			veh = NetToVeh(vehNet)
			attempts = attempts + 1
			Wait(100)
		end

		if veh and veh ~= 0 and DoesEntityExist(veh) then
			if vehEngine then
				SetVehicleEngineHealth(veh, vehEngine + 0.0)
			end

			if vehWindows then
				local w = json.decode(vehWindows)
				if w then
					for k, v in pairs(w) do
						if not v then RemoveVehicleWindow(veh, parseInt(k)) end
					end
				end
			end

			if vehTyres then
				local t = json.decode(vehTyres)
				if t then
					for k, burst in pairs(t) do
						if burst then SetVehicleTyreBurst(veh, parseInt(k), true, 1000.0) end
					end
				end
			end

			if vehCustom then
				if vehCustom.customPcolor then
					TriggerServerEvent("nation:syncApplyMods", VehToNet(veh), vehCustom)
				else
					local ctries = 0
					while DoesEntityExist(veh) and not NetworkHasControlOfEntity(veh) and ctries < 30 do
						NetworkRequestControlOfEntity(veh)
						Wait(100)
						ctries = ctries + 1
					end
					if DoesEntityExist(veh) then
						vehicleMods(veh, vehCustom)
					end
				end
			end

			local ped = PlayerPedId()
			SetPedIntoVehicle(ped, veh, -1)
			applyGhostMode(veh)
		end
	end

	Wait(300)
	DoScreenFadeIn(500)
end)

RegisterNetEvent("garages:ReturnToInterior")
AddEventHandler("garages:ReturnToInterior", function()
	print("[GARAGE-DEBUG] ReturnToInterior recebido - servidor rejeitou a saida")
	local ped = PlayerPedId()
	local veh = GetVehiclePedIsIn(ped, false)
	if veh and veh ~= 0 then
		TaskLeaveVehicle(ped, veh, 16)
	end
	exitingInterior = false
	Wait(1000)
	DoScreenFadeIn(500)
end)

local exitPaymentPending = false

RegisterNetEvent("garages:ShowPendingRelease")
AddEventHandler("garages:ShowPendingRelease", function(payType, formattedCost, spawnData)
	local description
	if payType == "fines" then
		description = "Você possui multas pendentes no valor de R$" .. formattedCost .. ". Pague pelo aplicativo do banco (smartphone) e tente novamente."
	elseif payType == "arrest" then
		description = "Veículo apreendido. Pague R$" .. formattedCost .. " para liberar."
	end

	exports["dynamic"]:AddButton("Pagar Liberação", description, "garages:PayAndSpawn", payType .. "|" .. spawnData, false,
		true)
	exports["dynamic"]:openMenu()
end)

RegisterNetEvent("garages:RetriggerSpawn")
AddEventHandler("garages:RetriggerSpawn", function(spawnData)
	TriggerServerEvent("garages:Spawn", spawnData)
end)

RegisterNetEvent("garages:ShowExitPendingRelease")
AddEventHandler("garages:ShowExitPendingRelease", function(payType, formattedCost, plate)
	DoScreenFadeIn(500)
	exitPaymentPending = true

	local description
	if payType == "fines" then
		description = "Você possui multas pendentes no valor de R$" .. formattedCost .. ". Pague pelo aplicativo do banco (smartphone) e tente novamente."
	elseif payType == "arrest" then
		description = "Veículo apreendido. Pague R$" .. formattedCost .. " para liberar."
	end

	exports["dynamic"]:AddButton("Pagar Liberação", description, "garages:ConfirmExitPayment",
		payType .. "|" .. plate, false, false)
	exports["dynamic"]:openMenu()

	CreateThread(function()
		while exports["dynamic"]:isMenuOpen() do
			Wait(200)
		end
		if exitPaymentPending then
			exitPaymentPending = false
			local ped = PlayerPedId()
			local veh = GetVehiclePedIsIn(ped, false)
			if veh and veh ~= 0 then
				TaskLeaveVehicle(ped, veh, 16)
			end
			exitingInterior = false
		end
	end)
end)

RegisterNetEvent("garages:ConfirmExitPayment")
AddEventHandler("garages:ConfirmExitPayment", function(data)
	exitPaymentPending = false
	TriggerServerEvent("garages:PayAndExit", data)
end)

RegisterNetEvent("garages:RetriggerExit")
AddEventHandler("garages:RetriggerExit", function(plate)
	exitingInterior = true
	DoScreenFadeOut(500)
	Wait(600)
	TriggerServerEvent("garages:RequestExitWithVehicle", plate)
end)

CreateThread(function()
	while true do
		if insideGarageInterior and not exitingInterior then
			local ped = PlayerPedId()
			local coords = GetEntityCoords(ped)
			local markerPos = vec3(-1264.7, -2971.5, -48.49)
			local distance = #(coords - markerPos)

			if distance <= 15.0 then
				DrawMarker(36, -1264.7, -2971.5, -48.49 - 0.6, 0, 0, 0, 0.0, 0, 0, 0.8, 0.8, 0.9, 255, 100, 100, 100, 0, 1, 0, 1)
			end

			if IsPedInAnyVehicle(ped) then
				Wait(1500)
				local ped2 = PlayerPedId()
				exitingInterior = true
				DoScreenFadeOut(500)
				Wait(600)
				local veh = GetVehiclePedIsIn(ped2, false)
				if veh and veh ~= 0 then
					local exitPlate = nil
					for plate, entity in pairs(interiorVehicles) do
						if entity == veh then
							exitPlate = plate
							break
						end
					end
					if exitPlate then
						TriggerServerEvent("garages:RequestExitWithVehicle", exitPlate)
					else
						DoScreenFadeIn(500)
						exitingInterior = false
					end
				else
					DoScreenFadeIn(500)
					exitingInterior = false
				end
			end

			if not IsPedInAnyVehicle(ped) and distance <= 1.5 and IsControlJustPressed(1, 38) and SecondsInterior < GetGameTimer() then
				SecondsInterior = GetGameTimer() + 3000
				DoScreenFadeOut(500)
				Wait(600)
				TriggerServerEvent("garages:RequestExitOnFoot")
			end
			Wait(0)
		else
			Wait(insideGarageInterior and 500 or 999)
		end
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER INTEGRATION - DYNAMIC GARAGES
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("garages:loadGarageChunk")
AddEventHandler("garages:loadGarageChunk", function(chunk, isLast)
	if not chunk or type(chunk) ~= "table" then return end
	for id, data in pairs(chunk) do
		if data and data.x and data.y and data.z then
			if isStaticGarage(id) then
			else
				Garages[id] = {
					x = data.x,
					y = data.y,
					z = data.z,
				}
				if data.spawns and type(data.spawns) == "table" then
					for spawnId, spawnData in pairs(data.spawns) do
						if type(spawnData) == "table" and #spawnData >= 4 then
							Garages[id][spawnId] = { spawnData[1], spawnData[2], spawnData[3], spawnData[4] }
						end
					end
				end
			end
		end
	end
end)

RegisterNetEvent("garages:clearGarages")
AddEventHandler("garages:clearGarages", function()
end)

RegisterNetEvent("garages:updateGarage")
AddEventHandler("garages:updateGarage", function(data)
	if not data or not data.id or not data.x or not data.y or not data.z then return end
	if isStaticGarage(data.id) then return end
	local id = tostring(data.id)
	Garages[id] = {
		x = data.x,
		y = data.y,
		z = data.z,
	}
	if data.spawns and type(data.spawns) == "table" then
		for spawnId, spawnData in pairs(data.spawns) do
			if type(spawnData) == "table" and #spawnData >= 4 then
				Garages[id][spawnId] = { spawnData[1], spawnData[2], spawnData[3], spawnData[4] }
			end
		end
	end
end)

RegisterNetEvent("garages:deleteGarage")
AddEventHandler("garages:deleteGarage", function(id)
	if isStaticGarage(id) then return end
	local strId = tostring(id)
	if Garages[strId] then
		Garages[strId] = nil
	end
end)

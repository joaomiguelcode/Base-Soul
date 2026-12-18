-------------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-------------------------------------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRPC = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- WEBHOOK
-----------------------------------------------------------------------------------------------------------------------------------------
local tax =
"https://discord.com/api/webhooks/1441398343313002548/lFAhSohnud9D8HAa_iJ03nhxfMnlnMDgIJN4PoAi_8hUUgeyjwXV4yg6yxx7nHHGNSWr"
local sell =
"https://discord.com/api/webhooks/1441398271095345205/LTm3vp3zUXykgzs_mz3iG_-cxBZFbjsE-wA8fnVBXAly3Eic2IzDdUL3cJxwD5ED1otc"
local impound =
"https://discord.com/api/webhooks/1441398413257080935/fvHGJuRGfdVy2pzwhGh7AVqz2Qpiw52lqxMq4jCn7fUdD9vIZVqa-XKHXc0Ie-xDPfYy"
local transfer =
"https://discord.com/api/webhooks/1441398483549425855/W6KY2CCYcuAfGH3g7u3YCBQ8AQZOtuGqlYsOoIkrIaGD81cSRC4f89dZyy8sS3pWniMW"
local car =
"https://discord.com/api/webhooks/1441397945156243506/BslYo9LcD7TnOdXNbEvM4NqU9m1U0y7BNItaquK9A2FSTOj7_eloKZNai8rPdum57-QD"
local dv =
"https://discord.com/api/webhooks/1441397857390301245/HTUZ46Cy_o4DRUFdTm-n0xzMiAYABaa5sQ-0l2mQtnEafFaPm7MbGgXylB7f-jCINYbx"

function SendWebhookMessage(webhook, message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, "POST", json.encode({ content = message }),
			{ ["Content-Type"] = "application/json" })
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-- GARAGEM PUBLICA BAHAMAS
-----------------------------------------------------------------------------------------------------------------------------------------
STRP = {}
Tunnel.bindInterface("garages", STRP)
-- vPLAYER = Tunnel.getInterface("player")
vCLIENT = Tunnel.getInterface("garages")
vKEYBOARD = Tunnel.getInterface("keyboard")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIAVEIS
-----------------------------------------------------------------------------------------------------------------------------------------
local actived = {}
local vehSpawn = {}
local vehSignal = {}
local vehPlates = {}
local searchTimers = {}
local maxTries = 50
local garageInterior = {}
local ImpoundList = {}
local plateSave = {}
local ImpoundMinCost = 5000 
local multasPagas = {}
local plateName = { "James","John","Robert","Michael","William","David","Richard","Charles","Joseph","Thomas","Christopher","Daniel","Paul","Mark","Donald","George","Kenneth","Steven","Edward","Brian","Ronald","Anthony","Kevin","Jason","Matthew","Gary","Timothy","Jose","Larry","Jeffrey","Frank","Scott","Eric","Stephen","Andrew","Raymond","Gregory","Joshua","Jerry","Dennis","Walter","Patrick","Peter","Harold","Douglas","Henry","Carl","Arthur","Ryan","Roger","Joe","Juan","Jack","Albert","Jonathan","Justin","Terry","Gerald","Keith","Samuel","Willie","Ralph","Lawrence","Nicholas","Roy","Benjamin","Bruce","Brandon","Adam","Harry","Fred","Wayne","Billy","Steve","Louis","Jeremy","Aaron","Randy","Howard","Eugene","Carlos","Russell","Bobby","Victor","Martin","Ernest","Phillip","Todd","Jesse","Craig","Alan","Shawn","Clarence","Sean","Philip","Chris","Johnny","Earl","Jimmy","Antonio","Mary","Patricia","Linda","Barbara","Elizabeth","Jennifer","Maria","Susan","Margaret","Dorothy","Lisa","Nancy","Karen","Betty","Helen","Sandra","Donna","Carol","Ruth","Sharon","Michelle","Laura","Sarah","Kimberly","Deborah","Jessica","Shirley","Cynthia","Angela","Melissa","Brenda","Amy","Anna","Rebecca","Virginia","Kathleen","Pamela","Martha","Debra","Amanda","Stephanie","Carolyn","Christine","Marie","Janet","Catherine","Frances","Ann","Joyce","Diane","Alice","Julie","Heather","Teresa","Doris","Gloria","Evelyn","Jean","Cheryl","Mildred","Katherine","Joan","Ashley","Judith","Rose","Janice","Kelly","Nicole","Judy","Christina","Kathy","Theresa","Beverly","Denise","Tammy","Irene","Jane","Lori","Rachel","Marilyn","Andrea","Kathryn","Louise","Sara","Anne","Jacqueline","Wanda","Bonnie","Julia","Ruby","Lois","Tina","Phyllis","Norma","Paula","Diana","Annie","Lillian","Emily","Robin" }
local plateLastname = { "Smith","Johnson","Williams","Jones","Brown","Davis","Miller","Wilson","Moore","Taylor","Anderson","Thomas","Jackson","White","Harris","Martin","Thompson","Garcia","Martinez","Robinson","Clark","Rodriguez","Lewis","Lee","Walker","Hall","Allen","Young","Hernandez","King","Wright","Lopez","Hill","Scott","Green","Adams","Baker","Gonzalez","Nelson","Carter","Mitchell","Perez","Roberts","Turner","Phillips","Campbell","Parker","Evans","Edwards","Collins","Stewart","Sanchez","Morris","Rogers","Reed","Cook","Morgan","Bell","Murphy","Bailey","Rivera","Cooper","Richardson","Cox","Howard","Ward","Torres","Peterson","Gray","Ramirez","James","Watson","Brooks","Kelly","Sanders","Price","Bennett","Wood","Barnes","Ross","Henderson","Coleman","Jenkins","Perry","Powell","Long","Patterson","Hughes","Flores","Washington","Butler","Simmons","Foster","Gonzales","Bryant","Alexander","Russell","Griffin","Diaz","Hayes" }

local interiorCoords = { x = -1264.7, y = -2971.5, z = -48.49, h = 170.08 }
local interiorSpots = {
	{ -1254.8, -2989.59, -48.43, 87.88 },
	{ -1257.01, -2995.42, -48.43, 90.71 },
	{ -1258.66, -3003.67, -47.58, 90.71 },
	{ -1256.79, -3010.31, -48.43, 87.88 },
	{ -1256.59, -3016.31, -48.43, 90.71 },
	{ -1256.79, -3021.17, -48.43, 87.88 },
	{ -1256.94, -3027.4, -48.43, 90.71 },
	{ -1257.04, -3032.22, -48.43, 90.71 },
	{ -1257.45, -3037.74, -48.43, 85.04 },
	{ -1276.27, -3037.96, -48.43, 272.13 },
	{ -1276.24, -3033.19, -48.43, 272.13 },
	{ -1276.0, -3028.54, -48.43, 269.3 },
	{ -1274.12, -3023.38, -47.58, 274.97 },
	{ -1275.34, -3019.29, -48.43, 274.97 },
	{ -1275.7, -3014.74, -48.43, 272.13 },
	{ -1275.66, -3010.65, -48.43, 269.3 },
	{ -1275.34, -3005.47, -48.43, 277.8 },
	{ -1275.87, -3000.54, -48.43, 272.13 },
	{ -1275.48, -2995.17, -48.43, 269.3 },
	{ -1275.48, -2989.62, -48.43, 272.13 },
}

exports('removeVehiclePlateFromCache', function(plate)
	vehSpawn[plate] = nil
end)

exports('addVehiclePlateToCache', function(plate, passport, vehName, netId)
	vehSpawn[plate] = { passport, vehName, netId }
	vehPlates[plate] = passport
end)

exports('isVehicleSpawnedByPlate', function(plate)
	return vehSpawn[plate] ~= nil
end)

exports('getSpawnedVehicleData', function(plate)
	return vehSpawn[plate]
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- ANTICHEAT PERMISSIONS HELPER
-----------------------------------------------------------------------------------------------------------------------------------------
local function SetAnticheatPermissions(source, allow)
	local allowValue = allow == true
	if GetResourceState("soul-main") == "started" then
	    exports["soul-main"]:SetTempPermission(source, 'Client', 'BypassAnimation', allowValue, true)
		exports["soul-main"]:SetTempPermission(source, 'Client', 'BypassPedChange', allowValue, true)
		exports["soul-main"]:SetTempPermission(source, 'Client', 'BypassTaskControl', allowValue, true)
		exports["soul-main"]:SetTempPermission(source, 'Client', 'BypassSpectate', allowValue, true)
		exports["soul-main"]:SetTempPermission(source, "Client", "BypassFreecam", allowValue, true)
		exports["soul-main"]:SetTempPermission(source, 'Client', 'BypassGodMode', allowValue, true)
		exports["soul-main"]:SetTempPermission(source, 'Client', 'BypassInvisible', allowValue, true)
	end
end

CreateThread(function()
	if GetResourceState("cacheaside") == "started" then
		local Cache = exports["cacheaside"]
		vehSpawn = Cache:Get("garages", "vehSpawn") or {}
		vehSignal = Cache:Get("garages", "vehSignal") or {}
		vehPlates = Cache:Get("garages", "vehPlates") or {}
	end
end)

local currentResource = GetCurrentResourceName()
AddEventHandler('onResourceStop', function(resourceName)
	if currentResource ~= resourceName then return end

    local Cache = exports["cacheaside"]

	Cache:Set("garages", "vehSpawn", vehSpawn, 10)
	Cache:Set("garages", "vehSignal", vehSignal, 10)
	Cache:Set("garages", "vehPlates", vehPlates, 10)

	for passport, data in pairs(garageInterior) do
		if data.source then
			SetAnticheatPermissions(data.source, false)
		end
		for plate, netId in pairs(data.vehicles) do
			local entity = NetworkGetEntityFromNetworkId(netId)
			if DoesEntityExist(entity) then
				DeleteEntity(entity)
			end
			vehSpawn[plate] = nil
			vehPlates[plate] = nil
			vehSignal[plate] = nil
		end
	end
	garageInterior = {}
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SERVERVEHICLE
-----------------------------------------------------------------------------------------------------------------------------------------
function ServerVehicle(Model, x, y, z, Heading, Plate, Nitrox, Doors, Body, Fuel, routingBucket)
	local tries = 0

	local Vehicle = CreateVehicle(Model, x, y, z, Heading, true, true)

	if routingBucket and Vehicle then
		SetEntityRoutingBucket(Vehicle, routingBucket)
	end

	while not DoesEntityExist(Vehicle) and tries < maxTries do
		Wait(100)
		tries = tries + 1
	end

	if DoesEntityExist(Vehicle) then

		local Network = NetworkGetNetworkIdFromEntity(Vehicle)

		if Plate ~= nil then
			SetVehicleNumberPlateText(Vehicle, Plate)
		else
			Plate = vRP.GeneratePlate()
			SetVehicleNumberPlateText(Vehicle, Plate)
		end

		local validPlate = function(plate)
			local sucess, resp = pcall(GetVehicleNumberPlateText, Vehicle)
			if sucess then
				return resp == plate
			end
			return false
		end

		tries = 0
		while not validPlate(Plate) and tries < maxTries do
			Wait(100)
			tries = tries + 1
		end

		SetVehicleBodyHealth(Vehicle, Body + 0.0)

        -- SetEntityDistanceCullingRadius(Vehicle, 1000.0)

		if not Fuel then
			TriggerEvent("engine:tryFuel", Plate, 100.0)
		end

		if Doors then
			local Doors = json.decode(Doors)
			if Doors ~= nil then
				for Number, Status in pairs(Doors) do
					if Status then
						SetVehicleDoorBroken(Vehicle, parseInt(Number), true)
					end
				end
			end
		end

		if Model ~= "iak_wheelchair" then
			local Network = NetworkGetEntityFromNetworkId(Network)
			SetVehicleDoorsLocked(Network, 2)
			Nitrox = parseInt(Nitrox) or 0
			if Nitrox > 0 then
				Entity(Vehicle).state:set("Nitro", Nitrox, true)
			end
		end

		return true, Network, Vehicle
	end

	return false
end

STRP.ServerVehicle = ServerVehicle

function loadVehicleCustom(passport, vehName)
	local dkey = "custom:"..passport..":"..vehName
	local rows = exports["oxmysql"]:query_async(
		"SELECT dvalue FROM entitydata WHERE dkey = ?",
		{ dkey }
	)
	if rows and rows[1] and rows[1].dvalue then
		local custom = json.decode(rows[1].dvalue)
		if type(custom) == "table" then
			return custom
		end
	end
	return nil
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGELOCATES
-----------------------------------------------------------------------------------------------------------------------------------------
local garageLocates = {

	-- GARAGENS COM INTERIOR

	["1"] = { name = "Garage", payment = false },                                  
	["2"] = { name = "Garage", payment = false },                                    
	["3"] = { name = "Garage", payment = false },        
	["4"] = { name = "Garage", payment = false },                                  
	["5"] = { name = "Garage", payment = false },                                    
	["6"] = { name = "Garage", payment = false },        
}

local STATIC_GARAGE_IDS = {
	["1"] = true,
	["2"] = true,
	["3"] = true,
	["4"] = true,
	["5"] = true,
	["6"] = true,
}

-- Função helper para verificar se é garagem estática
local function isStaticGarage(id)
	return STATIC_GARAGE_IDS[tostring(id)] == true
end

local Propertys = {}

-----------------------------------------------------------------------------------------------------------------------------------------
-- SIGNALREMOVE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("signalRemove")
AddEventHandler("signalRemove", function(vehPlate)
	vehSignal[vehPlate] = true
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:UPDATEPLATESPAWN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("garages:updatePlateSpawn")
AddEventHandler("garages:updatePlateSpawn", function(oldPlate, newPlate)
	if vehSpawn[oldPlate] then
		vehSpawn[newPlate] = vehSpawn[oldPlate]
		vehSpawn[oldPlate] = nil

		if vehPlates[oldPlate] then
			vehPlates[newPlate] = vehPlates[oldPlate]
			vehPlates[oldPlate] = nil
		end

		if vehSignal[oldPlate] ~= nil then
			vehSignal[newPlate] = vehSignal[oldPlate]
			vehSignal[oldPlate] = nil
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:CLEARAPPLIEDPLATE
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("garages:clearAppliedPlate", function(appliedPlate)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLATEREVERYONE
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("plateReveryone", function(Network)
	local Vehicle = NetworkGetEntityFromNetworkId(Network)
	if Vehicle and DoesEntityExist(Vehicle) then
		Entity(Vehicle).state:set("bHotwired", nil, true)
		Entity(Vehicle).state:set("unlocked", nil, true)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLATEEVERYONE
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("plateEveryone", function(Network)
	local Vehicle = NetworkGetEntityFromNetworkId(Network)
	if Vehicle and DoesEntityExist(Vehicle) then
		Entity(Vehicle).state:set("bHotwired", 1, true)
		Entity(Vehicle).state:set("unlocked", 1, true)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLATEPLAYERS
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("platePlayers", function(Plate, Passport)
	if not vRP.PassportPlate(Plate) then
		vehPlates[Plate] = Passport
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- WORKGARAGES
-----------------------------------------------------------------------------------------------------------------------------------------
local workGarages = {
}

local function isPersonalGarage(garageId)
	local locate = garageLocates[garageId]
	if not locate then return false end
	if locate.type == "House" then return false end
	if locate.type == "Manager" then return false end
	if workGarages[locate["name"]] then return false end
	return true
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- VEHICLES
-----------------------------------------------------------------------------------------------------------------------------------------
function STRP.Vehicles(Garage, playerSource)
	local source = playerSource or source
	local Passport = vRP.Passport(source)


	if Passport and not exports["hud"]:Wanted(Passport) then

		if not garageLocates[Garage] then
			return false
		end

		local garageName = garageLocates[Garage]["name"]

		local perm = garageLocates[Garage]["perm"]
		if perm and perm ~= "" and (type(perm) ~= "table" or next(perm)) then
			local perms = perm
			local level = garageLocates[Garage]["level"]
			local hasAccess = false
			if type(perms) == "table" then
				for _, p in ipairs(perms) do
					if vRP.HasService(Passport, p) and vRP.HasGroup(Passport, p, level) then
						hasAccess = true
						break
					end
				end
			else
				hasAccess = vRP.HasService(Passport, perms) and vRP.HasGroup(Passport, perms, level)
			end
			if not hasAccess then
				TriggerClientEvent("Notify", source, "sucess", "Você não tem acesso à esta garagem.", 5000)
				return false
			end
		end

		if garageLocates[Garage].type == "House" then
			if not exports.oxmysql:query_async("SELECT 1 FROM heyy_houses_propertys WHERE garageIdentifier = ? AND (userID = ? OR JSON_EXTRACT(permissions, '$.\"?\".garage') = TRUE)", { garageName, user_id, user_id })[1] then
				TriggerClientEvent("Notify", source, "negado",
					"Você não possui acesso à esta garagem, é necessário que o proprietário adicione permissão na propriedade!")
				return false
			end
		end

		local Vehicle = {}
		local locateVehicles = garageLocates[Garage].vehicles
		if locateVehicles and type(locateVehicles) == "table" and #locateVehicles > 0 then
			for _, model in ipairs(locateVehicles) do
				table.insert(Vehicle, { model, VehicleName(model) })
			end
		elseif workGarages[garageName] then
			for k, v in pairs(workGarages[garageName]) do
				table.insert(Vehicle, { v, VehicleName(v) })
			end
		else
			local vehicle = exports["oxmysql"]:query_async("SELECT vehicle, work FROM vehicles WHERE Passport = ?",
				{ Passport })
			for k, v in ipairs(vehicle) do
				if v["work"] == "false" then
					table.insert(Vehicle, { vehicle[k]["vehicle"], VehicleName(vehicle[k]["vehicle"]) })
				end
			end
		end

		return Vehicle
	end

	return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- ISVEHICLESPAWNED
-----------------------------------------------------------------------------------------------------------------------------------------
local function isVehicleSpawned(vehPlate, vehName, Passport)
	if vehSpawn[vehPlate] and vehSpawn[vehPlate][1] == Passport and vehSpawn[vehPlate][2] == vehName then
		return true, vehPlate
	end

	if GetResourceState("inventory") == "started" then
		local appliedPlates = exports["inventory"]:getAllAppliedPlates()
		if appliedPlates then
			for appliedPlate, originalPlate in pairs(appliedPlates) do
				if originalPlate == vehPlate then
					if vehSpawn[appliedPlate] and vehSpawn[appliedPlate][1] == Passport and vehSpawn[appliedPlate][2] == vehName then
						return true, appliedPlate
					end
				end
			end
		end
	end

	return false, nil
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:SPAWN
-----------------------------------------------------------------------------------------------------------------------------------------
local Open = false

RegisterServerEvent("garages:Spawn")
AddEventHandler("garages:Spawn", function(Table)
	local source = source
	local Passport = vRP.Passport(source)

	if Passport and not Open then
		Open = true
		local splitName = splitString(Table, "-")
		local garageName = splitName[2]
		local vehName = splitName[1]

		-- if source and exports["cerberus"]:SafeEvent(source, "garages:Spawn", { time = 2, notification = true, noBan = true }) then
		--     Open = false
		--     return
		-- end

		if GetResourceState('bank') == 'started' then
			if multasPagas[Passport] then
				multasPagas[Passport] = nil
			else
				local hasFines, total = exports.bank:hasFines(Passport)
				if hasFines then
					TriggerClientEvent('garages:ShowPendingRelease', source, 'fines', parseFormat(total), vehName .. "-" .. garageName)
					Open = false
					return
				end
			end
		end

		local vehicle = exports["oxmysql"]:query_async("SELECT * FROM vehicles WHERE Passport = ? AND vehicle = ?",
			{ Passport, vehName })
		if vehicle[1] == nil then
			vRP._Query("vehicles/rentalVehicles",
				{ Passport = Passport, vehicle = vehName, plate = vRP.GeneratePlate(), work = "true" })
			TriggerClientEvent("Notify", source, "sucess", "Veículo adicionado em sua lista de veículos.", 5000)
		else
			local vehPlate = vehicle[1]["plate"]

			local isSpawned, spawnPlate = isVehicleSpawned(vehPlate, vehName, Passport)
			if isSpawned then
				local plateToCheck = spawnPlate or vehPlate
				if vehSignal[plateToCheck] == nil then
					if searchTimers[Passport] == nil then
						searchTimers[Passport] = os.time()
					end

					if os.time() >= parseInt(searchTimers[Passport]) then
						searchTimers[Passport] = os.time() + 60

						local vehNet = vehSpawn[plateToCheck][3]
						local idNetwork = NetworkGetEntityFromNetworkId(vehNet)

						if DoesEntityExist(idNetwork) and not IsPedAPlayer(idNetwork) and GetEntityType(idNetwork) == 2 then
							Entity(idNetwork).state:set("bHotwired", 1, true)
							TriggerClientEvent("garages:searchBlip", source, GetEntityCoords(idNetwork))

							TriggerClientEvent("Notify", source, "important",
								"Rastreador ativado por <b>30 segundos</b>.<br>Se o veículo estiver em movimento a localização pode ser imprecisa.",
								10000)
						else
							TriggerClientEvent("Notify", source, "negado",
								"Não foi possível localizar o veículo. Ele foi apreendido.",
								5000)

							exports.oxmysql:query_async(
								"UPDATE vehicles SET arrest = 1 WHERE plate = ? AND vehicle = ?",
								{ vehPlate, vehSpawn[plateToCheck][2] }
							)

							vehSignal[plateToCheck] = nil
							vehPlates[plateToCheck] = nil
							vehSpawn[plateToCheck] = nil
						end
					else
						TriggerClientEvent("Notify", source, "important",
							"Rastreador só pode ser ativado a cada <b>60 segundos</b>.",
							5000)
					end
				else
					TriggerClientEvent("Notify", source, "important", "Rastreador está desativado.", 5000)
				end

				Open = false
				return
			end


			if vehicle[1]["arrest"] >= 1 then
				local vehPrice = VehiclePrice(vehName)
				local cost = math.max(parseInt(vehPrice * 0.06), ImpoundMinCost)
				TriggerClientEvent('garages:ShowPendingRelease', source, 'arrest', parseFormat(cost), vehName .. "-" .. garageName)
				Open = false
				return
			end


			local Coords = vCLIENT.spawnPosition(source, garageName)
			if Coords then
				if garageLocates[garageName]["payment"] then
					local vehPrice = VehiclePrice(vehName)

					if vRP.Request(source, "Retirar o veículo por <b>$" .. parseFormat(vehPrice * 0.05) .. "</b> dólares?") then
						if vRP.GetBank(Passport) >= parseInt(vehPrice * 0.05) then
							TriggerClientEvent("dynamic:closeSystem", source)
							local netExist, netVeh, mHash = ServerVehicle(
								vehName, Coords[1], Coords[2], Coords[3], Coords[4],
								vehPlate, vehicle[1]["nitro"], vehicle[1]["doors"], vehicle[1]["body"]
							)

							if netExist then
								local vehCustom = loadVehicleCustom(Passport, vehName)

								TriggerClientEvent("garages:createVehicle", source, mHash, netVeh,
									vehicle[1]["engine"], vehCustom,
									vehicle[1]["windows"], vehicle[1]["tyres"],
									vehicle[1]["work"] == "true"
								)

								TriggerEvent("engine:tryFuel", vehPlate, vehicle[1]["fuel"])

								vehSpawn[vehPlate] = { Passport, vehName, netVeh }
								vehPlates[vehPlate] = Passport

								Entity(mHash).state:set("bHotwired", 1, true)
								Entity(mHash).state.plate = Passport

								TriggerClientEvent("Notify", source, "important",
									CompleteTimers(vehicle[1]["tax"] - os.time()), 10000)

								CreateThread(function()
									if GetResourceState('snt-mechanic') == 'started' then
										local vehMods = json.decode(vehicle[1].snt_mods)
										if type(vehMods) == 'table' then
											exports['snt-mechanic']:applyVehicleMods(netVeh, vehPlate, vehName, vehMods)
										end
									end
								end)
							end
						else
							TriggerClientEvent("Notify", source, "negado", "<b>Dólares</b> insuficientes.", 5000)
						end
					end
				else
					TriggerClientEvent("dynamic:closeSystem", source)

					local netExist, netVeh, mHash = ServerVehicle(
						vehName, Coords[1], Coords[2], Coords[3], Coords[4],
						vehPlate, vehicle[1]["nitro"], vehicle[1]["doors"], vehicle[1]["body"]
					)

					if netExist then
						local vehCustom = loadVehicleCustom(Passport, vehName)

						TriggerClientEvent("garages:createVehicle", source, mHash, netVeh,
							vehicle[1]["engine"], vehCustom,
							vehicle[1]["windows"], vehicle[1]["tyres"],
							vehicle[1]["work"] == "true"
						)

						TriggerEvent("engine:tryFuel", vehPlate, vehicle[1]["fuel"])

						vehSpawn[vehPlate] = { Passport, vehName, netVeh }
						vehPlates[vehPlate] = Passport

						Entity(mHash).state:set("bHotwired", 1, true)
						Entity(mHash).state.plate = Passport

						TriggerClientEvent("Notify", source, "important",
							CompleteTimers(vehicle[1]["tax"] - os.time()), 1000)

						CreateThread(function()
							if GetResourceState('snt-mechanic') == 'started' then
								local vehMods = json.decode(vehicle[1].snt_mods)
								if type(vehMods) == 'table' then
									exports['snt-mechanic']:applyVehicleMods(netVeh, vehPlate, vehName, vehMods)
								end
							end
						end)
					end
				end
			end
		end
	end

	Open = false
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:TRYENTER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("garages:TryEnter")
AddEventHandler("garages:TryEnter", function(garageId, nearbyVehicle)
	local source = source
	local Passport = vRP.Passport(source)
	if not Passport then
		return
	end

	local nearbyVehicleData = nil
	if nearbyVehicle and nearbyVehicle.plate then

		local normalizedPlate = nearbyVehicle.plate:gsub("%s+", "")
		local vehicle = exports["oxmysql"]:query_async(
			"SELECT vehicle FROM vehicles WHERE Passport = ? AND REPLACE(plate, ' ', '') = ?",
			{ Passport, normalizedPlate }
		)

		if vehicle and vehicle[1] then
			local vehLabel = VehicleName(vehicle[1].vehicle)

			nearbyVehicleData = {
				model = vehicle[1].vehicle,
				label = vehLabel,
				plate = nearbyVehicle.plate,
				netId = nearbyVehicle.vehicle
			}
		else
		end
	end

	local success, isPersonal = pcall(function() return isPersonalGarage(garageId) end)

	if nearbyVehicleData then
		local Vehicles = STRP.Vehicles(garageId, source)
		if Vehicles then
			TriggerClientEvent("garages:OpenMenu", source, garageId, Vehicles, nearbyVehicleData)
		else
			TriggerClientEvent("Notify", source, "negado", "Você não pode acessar a garagem neste momento.", 5000)
		end
	elseif success and isPersonal then
		TriggerClientEvent("garages:StartTeleport", source)
		Wait(650)
		TriggerEvent("garages:RequestEnterInterior", source, garageId)
	else
		local Vehicles = STRP.Vehicles(garageId, source)
		if Vehicles then
			TriggerClientEvent("garages:OpenMenu", source, garageId, Vehicles, nearbyVehicleData)
		else
			TriggerClientEvent("Notify", source, "negado", "Você não pode acessar a garagem neste momento.", 5000)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:REQUESTENTERINTERIOR
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("garages:RequestEnterInterior", function(sourcePlayer, garageId)
	local source = sourcePlayer
	local Passport = vRP.Passport(source)
	if not Passport then return end

	local vehicles = exports["oxmysql"]:query_async(
		"SELECT * FROM vehicles WHERE Passport = ? AND work = 'false'",
		{ Passport }
	)

	local availableVehicles = {}
	local vehiclesOutside = {}

	for i, veh in ipairs(vehicles) do
		if i <= #interiorSpots then
			if not vehSpawn[veh.plate] then
				table.insert(availableVehicles, veh)
			else
				table.insert(vehiclesOutside, { name = veh.vehicle, plate = veh.plate })
			end
		end
	end

	if #availableVehicles == 0 then
		if #vehiclesOutside > 0 then
			local message = "<b>Todos os veículos estão fora da garagem:</b><br>"
			for _, veh in ipairs(vehiclesOutside) do
				message = message .. "• " .. string.upper(veh.name) .. " - <b>" .. veh.plate .. "</b><br>"
			end
			TriggerClientEvent("Notify", source, "important", message, 8000)
		else
			TriggerClientEvent("Notify", source, "important", "Você não possui veículos na garagem.", 5000)
		end
		TriggerClientEvent("garages:CancelTeleport", source)
		SetAnticheatPermissions(source, false)
		return
	end

	if garageInterior[Passport] then
		for plate, _ in pairs(garageInterior[Passport].vehicles) do
			vehSpawn[plate] = nil
			vehPlates[plate] = nil
			vehSignal[plate] = nil
		end
		TriggerClientEvent("garages:cleanInteriorVehicles", garageInterior[Passport].source)
	end

	local playerPed = GetPlayerPed(source)
	local coords = GetEntityCoords(playerPed)

	garageInterior[Passport] = {
		source = source,
		garageId = garageId,
		prevCoords = { x = coords.x, y = coords.y, z = coords.z },
		vehicles = {}
	}

	TriggerEvent("vRP:BucketServer", source, "Enter", Passport)
	Wait(200)
	SetAnticheatPermissions(source, true)
	vRP.Teleport(source, interiorCoords.x, interiorCoords.y, interiorCoords.z)

	local vehicleList = {}
	local spawnedCount = 0

	for i, veh in ipairs(availableVehicles) do
		if i <= #interiorSpots then
			local spot = interiorSpots[i]
			local vehName, vehPlate = veh.vehicle, veh.plate
			local vehCustom = loadVehicleCustom(Passport, vehName)

			spawnedCount = spawnedCount + 1

			table.insert(vehicleList, {
				model = vehName,
				plate = vehPlate,
				x = spot[1], y = spot[2], z = spot[3], heading = spot[4],
				engine = veh.engine,
				body = veh.body,
				custom = vehCustom,
				windows = veh.windows,
				tyres = veh.tyres
			})

			TriggerEvent("engine:tryFuel", vehPlate, veh.fuel)

			vehSpawn[vehPlate] = { Passport, vehName }
			vehPlates[vehPlate] = Passport

			garageInterior[Passport].vehicles[vehPlate] = {
				vehicle = vehName,
				engine = veh.engine,
				body = veh.body,
				doors = veh.doors,
				windows = veh.windows,
				tyres = veh.tyres,
				nitro = veh.nitro,
				fuel = veh.fuel,
				snt_mods = veh.snt_mods
			}
		end
	end

	TriggerClientEvent("garages:setInteriorVehicleCount", source, spawnedCount)
	TriggerClientEvent("garages:spawnInteriorVehicles", source, vehicleList)

	if #vehiclesOutside > 0 then
		local message = "<b>Veículos fora da garagem:</b><br>"
		for _, veh in ipairs(vehiclesOutside) do
			message = message .. "• " .. string.upper(veh.name) .. " - <b>" .. veh.plate .. "</b><br>"
		end
		TriggerClientEvent("Notify", source, "amarelo", message, 8000)
	end

	Wait(500)
	TriggerClientEvent("garages:InteriorReady", source, spawnedCount)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:REQUESTEXITWITHVEHICLE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("garages:RequestExitWithVehicle")
AddEventHandler("garages:RequestExitWithVehicle", function(exitPlate)
	local source = source
	local Passport = vRP.Passport(source)
	if not Passport or not garageInterior[Passport] then return end

	local data = garageInterior[Passport]
	local vehInfo = data.vehicles[exitPlate]
	if not vehInfo then
		TriggerClientEvent("garages:ReturnToInterior", source)
		return
	end

	local vehName = vehInfo.vehicle

	if GetResourceState('bank') == 'started' then
		if multasPagas[Passport] then
			multasPagas[Passport] = nil
		else
			local hasFines, total = exports.bank:hasFines(Passport)
			if hasFines then
				TriggerClientEvent('garages:ShowExitPendingRelease', source, 'fines', parseFormat(total), exitPlate)
				return
			end
		end
	end

	local vehCheck = exports["oxmysql"]:query_async(
		"SELECT arrest FROM vehicles WHERE Passport = ? AND vehicle = ?",
		{ Passport, vehName }
	)

	if vehCheck[1] and vehCheck[1].arrest >= 1 then
		local cost = math.max(parseInt(VehiclePrice(vehName) * 0.06), ImpoundMinCost)
		TriggerClientEvent('garages:ShowExitPendingRelease', source, 'arrest', parseFormat(cost), exitPlate)
		return
	end

	for plate, _ in pairs(data.vehicles) do
		if plate ~= exitPlate then
			vehSpawn[plate] = nil
			vehPlates[plate] = nil
			vehSignal[plate] = nil
		end
	end

	local spawnPos = vCLIENT.spawnPosition(source, data.garageId)

	local exitX, exitY, exitZ, exitH
	if spawnPos then
		exitX, exitY, exitZ, exitH = spawnPos[1], spawnPos[2], spawnPos[3], spawnPos[4]
	else
		exitX, exitY, exitZ, exitH = data.prevCoords.x + 2, data.prevCoords.y + 2, data.prevCoords.z, 0.0
	end

	TriggerEvent("vRP:BucketServer", source, "Exit")
	Wait(200)
	SetAnticheatPermissions(source, false)
	vRP.Teleport(source, exitX, exitY, exitZ)
	Wait(200)

	local netExist, netVeh, mHash = ServerVehicle(
		vehName, exitX, exitY, exitZ, exitH,
		exitPlate, vehInfo.nitro, vehInfo.doors, vehInfo.body, vehInfo.fuel
	)

	if netExist then
		Entity(mHash).state:set("bHotwired", 1, true)
		Entity(mHash).state.plate = Passport

		local vehCustom = loadVehicleCustom(Passport, vehName)

		CreateThread(function()
			if GetResourceState('snt-mechanic') == 'started' then
				local mods = json.decode(vehInfo.snt_mods)
				if type(mods) == 'table' then
					exports['snt-mechanic']:applyVehicleMods(netVeh, exitPlate, vehName, mods)
				end
			end
		end)

		garageInterior[Passport] = nil
		TriggerClientEvent("garages:ExitComplete", source, netVeh, vehCustom, vehInfo.engine, vehInfo.windows, vehInfo.tyres)
	else
		garageInterior[Passport] = nil
		TriggerClientEvent("garages:ExitComplete", source, nil)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:REQUESTEXITONFOOT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("garages:RequestExitOnFoot")
AddEventHandler("garages:RequestExitOnFoot", function()
	local source = source
	local Passport = vRP.Passport(source)
	if not Passport or not garageInterior[Passport] then return end

	local data = garageInterior[Passport]

	for plate, _ in pairs(data.vehicles) do
		vehSpawn[plate] = nil
		vehPlates[plate] = nil
		vehSignal[plate] = nil
	end

	TriggerEvent("vRP:BucketServer", source, "Exit")
	Wait(200)
	SetAnticheatPermissions(source, false)
	vRP.Teleport(source, data.prevCoords.x, data.prevCoords.y, data.prevCoords.z)

	garageInterior[Passport] = nil
	TriggerClientEvent("garages:ExitComplete", source, nil)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SELL VEHICLE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("garages:SellVehicles")
AddEventHandler("garages:SellVehicles", function(vehModel)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		-- if source and exports["cerberus"]:SafeEvent(source, "garages:SellVehicles", { time = 3, notification = true, noBan = true }) then
		--     return
		-- end
		local Query = exports["oxmysql"]:query_async(
			"SELECT work FROM vehicles WHERE Passport = @Passport AND vehicle = @vehicle",
			{ Passport = Passport, vehicle = vehModel })

		if Query[1] ~= nil then
			if Query[1]["work"] == "false" then
				local vehType = VehicleMode(vehModel)

				if vehType == "Rental" or vehType == "Work" then
					TriggerClientEvent("Notify", source, "important", "Veículos vips ou de trabalho não podem ser transferidos.",
						3000)
					return
				end

				if VehicleNoSell(vehModel) then
					TriggerClientEvent("Notify", source, "important", "Este veículo não pode ser vendido.", 3000)
					return
				end

				local VehiclePrice = parseInt(VehiclePrice(vehModel) * 0.5)

				if vRP.Request(source, "Você realmente deseja vender o veículo informado por <b>$" .. parseInt(VehiclePrice) .. "</b>?") then
					vRP._GiveBank(Passport, parseInt(VehiclePrice))
					exports["oxmysql"]:query_async("DELETE FROM vehicles WHERE Passport = @Passport AND vehicle = @vehicle",
						{ Passport = Passport, vehicle = vehModel })
					TriggerClientEvent("Notify", source, "sucess", "Você vendeu seu veículo com sucesso!")
					exports["vrp"]:Embed("sellveh",
						"**Passaporte:** " .. Passport ..
						"\n**Veículo:** " .. vehModel ..
						"\n**Valor:** " .. parseInt(VehiclePrice) ..
						os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S"),
						0xa3c846)
				end
			end
		else
			TriggerClientEvent("Notify", source, "important", "Não foi possível encontrar o veículo informado.")
		end
	end
end)


RegisterServerEvent("garages:buySlot")
AddEventHandler("garages:buySlot", function()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		-- if source and exports["cerberus"]:SafeEvent(source, "garages:buySlot", { time = 3, notification = true, noBan = true }) then
		--     return
		-- end

		local valuePerSlot = 3000000
		if vRP.Request(source, "Deseja comprar mais uma vaga por R$" .. valuePerSlot .. ' ?') then
			if vRP.PaymentFull(Passport, valuePerSlot) then
				vRP.UpgradeGarages(Passport, 1)
				TriggerClientEvent("Notify", source, "important", "Você comprou uma vaga de garagem.")
			else
				TriggerClientEvent("Notify", source, "error", "Saldo insuficiente.")
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("car", function(source, Message)
	local Passport = vRP.Passport(source)
	if not Passport then return end

	if not (vRP.HasPermission(Passport, "Admin", 2) or vRP.HasPermission(Passport, "Eventos") or vRP.HasPermission(Passport, "RespVehs") or vRP.HasPermission(Passport, "Artista") or vRP.HasPermission(Passport, "SocialMedia")) then
		return
	end

	local VehicleName = Message[1]
	if not VehicleName then
		TriggerClientEvent("Notify", source, "erro", "Use: <b>/car [veículo]</b>", 5000)
		return
	end

	local motivo = "N/A"

	if not (vRP.HasGroup(Passport, "Clevel") or vRP.HasPermission(Passport, "Admin", 1)) then
		local reason = vKEYBOARD.keySingle(source, "Justifique o motivo da criação do veículo:", "")

		if not reason or not reason[1] or reason[1] == "" then
			TriggerClientEvent("Notify", source, "erro", "Você precisa digitar um <b>motivo</b>.", 5000)
			return
		end

		motivo = reason[1]

		if #motivo < 5 then
			TriggerClientEvent("Notify", source, "importante", "O motivo precisa ter no mínimo <b>5 caracteres</b>.", 5000)
			return
		end

		if motivo:match("%d") then
			TriggerClientEvent("Notify", source, "importante", "O motivo <b>não</b> pode conter números.", 5000)
			return
		end
	end

	local Ped = GetPlayerPed(source)
	local Coords = GetEntityCoords(Ped)
	local Heading = GetEntityHeading(Ped)
	local Plate = "VEH" .. (10000 + Passport)
	local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)

	local Exist, Network, Vehicle = ServerVehicle(
		VehicleName,
		Coords.x,
		Coords.y,
		Coords.z,
		Heading,
		Plate,
		2000,
		nil,
		1000
	)

	if not Exist then
		TriggerClientEvent("Notify", source, "erro", "Veículo inexistente.", 5000)
		return
	end

	TriggerClientEvent("garages:createVehicle", source, VehicleName, Network, 1000, 1000, nil, false, false,
		{ 1.25, 0.75, 0.95 }, false)
	vehSpawn[Plate] = { Passport, VehicleName, Network }
	TriggerEvent("engine:tryFuel", Plate, 100.0)
	TriggerClientEvent("garages:WarpIntoVehicle", source, Network)

	vehPlates[Plate] = Passport
	Entity(Vehicle).state:set("bHotwired", 1, true)
	Entity(Vehicle).state.plate = Passport

	exports["vrp"]:Embed("car",
		"**Admin:** " .. Passport ..
		"\n**Comando:** car" ..
		"\n**Veículo:** " .. VehicleName ..
		"\n**Placa:** " .. Plate ..
		"\n**Motivo:** " .. motivo ..
		"\n**CDS:** " .. CoordText ..
		"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
		0xa3c846)

	TriggerClientEvent("Notify", source, "sucesso", "Veículo <b>" .. VehicleName .. "</b> spawnado.", 5000)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- DV
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("dv", function(source, args, rawCommand)
	local Passport = vRP.Passport(source)
	if not Passport then return end

	if vRP.HasGroup(Passport, "Admin", 5) or vRP.HasGroup(Passport, "Clevel") or vRP.CheckGroup(Passport, "RespVehs") then
		TriggerClientEvent("garages:Delete", source)

		local pedcds = GetEntityCoords(GetPlayerPed(source))
		local pedcdsText = string.format("%.2f, %.2f, %.2f", pedcds.x, pedcds.y, pedcds.z)

		local Vehicle, _, _, vehicleName = vRPC.VehicleList(source, 15)
		if not vehicleName then vehicleName = "N/A" end

		exports["vrp"]:Embed("dv",
			"**Admin:** " .. Passport ..
			"\n**Comando:** dv" ..
			"\n**Veículo:** " .. vehicleName ..
			"\n**Local:** " .. pedcdsText ..
			"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
			0xa3c846)
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- DV AREA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("dvarea", function(source, args, rawCommand)
	local Passport = vRP.Passport(source)
	if not Passport then return end

	if vRP.HasGroup(Passport, "Admin", 5) or vRP.HasGroup(Passport, "Clevel") or vRP.CheckGroup(Passport, "RespVehs") then
		local radius = tonumber(args[1])

		if not radius or radius <= 0 then
			TriggerClientEvent("Notify", source, "negado", "Use: /dvarea [raio]", 5000)
			return
		end

		if radius > 500 then
			TriggerClientEvent("Notify", source, "negado", "Raio máximo permitido: 500.", 5000)
			return
		end

		local pedcds = GetEntityCoords(GetPlayerPed(source))
		local pedcdsText = string.format("%.2f, %.2f, %.2f", pedcds.x, pedcds.y, pedcds.z)

		TriggerClientEvent("garages:DeleteArea", source, radius)

		exports["vrp"]:Embed("dv",
			"**Admin:** " .. Passport ..
			"\n**Comando:** dvarea " .. radius ..
			"\n**Local:** " .. pedcdsText ..
			"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
			0xe05252)
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:VEHICLEKEY
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("garages:vehicleKey")
AddEventHandler("garages:vehicleKey", function(entity)
	local source = source
	local vehPlate = entity[1]
	local Passport = vRP.Passport(source)
	if Passport then
		if vehPlates[vehPlate] == Passport then
			vRP._GenerateItem(Passport, "vehkey-" .. vehPlate, 1, true, false)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:LOCK
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("garages:Lock")
AddEventHandler("garages:Lock", function(Network, Plate)
	local source = source
	local Passport = vRP.Passport(source)
	local entity = NetworkGetEntityFromNetworkId(Network)
	if DoesEntityExist(entity) and not IsPedAPlayer(entity) then
		local state = Entity(entity).state
		local Status, OtherPassport = exports["relationship"]:checkRelation(Passport)

		if state.plate == Passport then
			LockVehicle(source, Network)
		elseif Passport and vehPlates[Plate] and vehPlates[Plate] == Passport then
			LockVehicle(source, Network)
		elseif Status then
			if Passport and vehPlates[Plate] and vehPlates[Plate] == OtherPassport then
				LockVehicle(source, Network)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:LOCKVEHICLE
-----------------------------------------------------------------------------------------------------------------------------------------
function LockVehicle(source, Network)
	local Network = NetworkGetEntityFromNetworkId(Network)
	local Doors = GetVehicleDoorLockStatus(Network)

	if parseInt(Doors) <= 1 then
		TriggerClientEvent("Notify", source, "important", "O veículo foi <b>trancado</b>.")
		TriggerClientEvent("sounds:Private", source, "locked", 0.7)
		SetVehicleDoorsLocked(Network, 2)
	else
		TriggerClientEvent("Notify", source, "important", "O veículo foi <b>destrancado</b>.")
		TriggerClientEvent("sounds:Private", source, "unlocked", 0.7)
		SetVehicleDoorsLocked(Network, 1)
	end

	local GetPlayerPed = GetPlayerPed(source)

	if GetVehiclePedIsIn(GetPlayerPed) ~= 0 then
		vRPC._playAnim(source, true, { "anim@mp_player_intmenu@key_fob@", "fob_click" }, false)
		Wait(350)
		vRPC._stopAnim(source)
	end
end

AddEventHandler("garages:LockVehicle", LockVehicle)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:KEYVEHICLE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("garages:keyVehicle")
AddEventHandler("garages:keyVehicle", function(source, vehNet)
	local idNetwork = NetworkGetEntityFromNetworkId(vehNet)
	local doorStatus = GetVehicleDoorLockStatus(idNetwork)

	if parseInt(doorStatus) <= 1 then
		TriggerClientEvent("Notify", source, "locked", "Veículo trancado.", 5000)
		TriggerClientEvent("sounds:Private", source, "locked", 0.4)
		SetVehicleDoorsLocked(idNetwork, 2)
	else
		TriggerClientEvent("Notify", source, "unlocked", "Veículo destrancado.", 5000)
		TriggerClientEvent("sounds:Private", source, "locked", 0.4)
		SetVehicleDoorsLocked(idNetwork, 1)
	end

	if not vRPC.InsideVehicle(source) then
		vRPC._playAnim(source, true, { "anim@mp_player_intmenu@key_fob@", "fob_click" }, false)
		Wait(400)
		vRPC._stopAnim(source)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TRYDELETE
-----------------------------------------------------------------------------------------------------------------------------------------
function tryDelete(vehNet, vehEngine, vehBody, vehFuel, vehDoors, vehWindows, vehTyres, vehPlate, destroyed)
	local originalPlate = nil
	if GetResourceState("inventory") == "started" then
		originalPlate = exports["inventory"]:getOriginalPlate(vehPlate)
	end

	local spawnData = vehSpawn[vehPlate]

	if spawnData then
		local vehName = spawnData[2]

		if parseInt(vehEngine) <= 100 then vehEngine = 100 end
		if parseInt(vehBody) <= 100 then vehBody = 100 end
		if parseInt(vehFuel) >= 100 then vehFuel = 100 end
		if parseInt(vehFuel) <= 0 then vehFuel = 0 end

		local nitro = 0
		local entity = NetworkGetEntityFromNetworkId(vehNet)
		if entity and DoesEntityExist(entity) and Entity(entity).state["Nitro"] ~= nil then
			nitro = parseInt(Entity(entity).state["Nitro"])
		end

		local dbPlate = originalPlate or vehPlate
		local vehicle = exports["oxmysql"]:query_async("SELECT vehicle FROM vehicles WHERE plate = ? AND vehicle = ?",
			{ dbPlate, vehName })
		if vehicle[1] ~= nil then
			exports["oxmysql"]:query_async(
				"UPDATE vehicles SET " ..
				(destroyed and "arrest = 1, " or "") ..
				"engine = ?, body = ?, fuel = ?, nitro = ?, doors = ?, windows = ?, tyres = ? WHERE plate = ? AND vehicle = ?",
				{
					parseInt(vehEngine),
					parseInt(vehBody),
					parseInt(vehFuel),
					nitro,
					json.encode(vehDoors),
					json.encode(vehWindows),
					json.encode(vehTyres),
					dbPlate,
					vehName
				}
			)
		end

		if originalPlate then
			if entity and DoesEntityExist(entity) and not IsPedAPlayer(entity) and GetEntityType(entity) == 2 then
				SetVehicleNumberPlateText(entity, originalPlate)
				Entity(entity).state:set("bHotwired", nil, true)
				Entity(entity).state:set("unlocked", nil, true)
			end
			TriggerEvent("garages:clearAppliedPlate", vehPlate)
			if vehSpawn[vehPlate] then
				vehSpawn[originalPlate] = vehSpawn[vehPlate]
				vehSpawn[vehPlate] = nil
			end
			if vehPlates[vehPlate] then
				vehPlates[originalPlate] = vehPlates[vehPlate]
				vehPlates[vehPlate] = nil
			end
			if vehSignal[vehPlate] ~= nil then
				vehSignal[originalPlate] = vehSignal[vehPlate]
				vehSignal[vehPlate] = nil
			end
		end
	end

	local plateForDelete = originalPlate or vehPlate
	handleDeleteVehicle(vehNet, plateForDelete)
end

RegisterServerEvent("garages:tryDelete", tryDelete)

STRP.tryDelete = tryDelete
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:DELETEVEHICLE
-----------------------------------------------------------------------------------------------------------------------------------------
function handleDeleteVehicle(vehNet, vehPlate)
	if vehPlates[vehPlate] then
		vehPlates[vehPlate] = nil
	end

	if vehSignal[vehPlate] then
		vehSignal[vehPlate] = nil
	end

	if vehSpawn[vehPlate] then
		vehSpawn[vehPlate] = nil
	end

	for passport, data in pairs(garageInterior) do
		if data.vehicles and data.vehicles[vehPlate] then
			data.vehicles[vehPlate] = nil
			if data.usedSlots then
				for i, p in pairs(data.usedSlots) do
					if p == vehPlate then
						data.usedSlots[i] = nil
						break
					end
				end
			end
			break
		end
	end

	local success, resp = pcall(deleteVehicle, vehNet, vehPlate)
	if not success then
	end
end

function deleteVehicle(vehNet, vehPlate)
	local idNetwork = NetworkGetEntityFromNetworkId(vehNet)
	if DoesEntityExist(idNetwork) and not IsPedAPlayer(idNetwork) and GetEntityType(idNetwork) == 2 then
		if GetVehicleNumberPlateText(idNetwork) == vehPlate then
			DeleteEntity(idNetwork)
		end
	end
end

RegisterServerEvent("garages:deleteVehicle", handleDeleteVehicle)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:TAX
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("garages:Tax")
AddEventHandler("garages:Tax", function(vehModel)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if source and exports["cerberus"]:SafeEvent(source, "garages:Tax", { time = 3, notification = true, noBan = true }) then
			return
		end
		local vehicle = exports["oxmysql"]:query_async("SELECT tax FROM vehicles WHERE Passport = ? AND vehicle = ?",
			{ Passport, vehModel })
		if vehicle[1] then
			if vehicle[1]["tax"] <= os.time() then
				local VehiclePrice = parseInt(VehiclePrice(vehModel) * 0.04)
				if vRP.PaymentFull(Passport, VehiclePrice) then
					exports["vrp"]:Embed("tax",
						"**Passaporte:** " .. Passport ..
						"\n**Veículo:** " .. vehModel ..
						"\n**Taxa:** " .. VehiclePrice ..
						os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S"),
						0xa3c846)
					vRP._Query("vehicles/updateVehiclesTax", { Passport = Passport, vehicle = vehModel })
				else
					TriggerClientEvent("Notify", source, "negado", "<b>Dólares</b> insuficientes.", 10000)
				end
			else
				TriggerClientEvent("Notify", source, "important", CompleteTimers(vehicle[1]["tax"] - os.time()), 10000)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:TRANSFER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("garages:Transfer")
AddEventHandler("garages:Transfer", function(vehModel)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		TriggerClientEvent("dynamic:closeSystem", source)

		local vehType = VehicleMode(vehModel)
		if vehType == "Rental" then
			TriggerClientEvent("Notify", source, "important", "Veículos vips não podem ser transferidos.", 3000)
			return
		end

		local myVehicle = exports["oxmysql"]:query_async("SELECT vehicle, plate FROM vehicles WHERE Passport = ? AND vehicle = ?",
			{ Passport, vehModel })

		if myVehicle[1] then
			local vehPlate = myVehicle[1]["plate"]

			local passport = vKEYBOARD.keySingle(source, "Passaporte:")
			if not passport then
				return
			end

			local OtherPassport = parseInt(passport[1])
			local identity = vRP.Identity(OtherPassport)
			if identity then
				if vRP.Request(source, "Transferir o veículo <b>" .. VehicleName(vehModel) .. "</b> para <b>" .. identity["name"] .. " " .. identity["name2"] .. "</b>?") then
					local vehicle = exports["oxmysql"]:query_async(
						"SELECT vehicle FROM vehicles WHERE Passport = ? AND vehicle = ?", { parseInt(OtherPassport), vehModel })
					if vehicle[1] then
						TriggerClientEvent("Notify", source, "important",
							"<b>" .. identity["name"] .. " " .. identity["name2"] .. "</b> já possui este modelo de veículo.", 5000)
					else
						if vehSpawn[vehPlate] then
							local vehNet = vehSpawn[vehPlate][3]
							local entity = NetworkGetEntityFromNetworkId(vehNet)
							if DoesEntityExist(entity) then
								DeleteEntity(entity)
							end
							vehSpawn[vehPlate] = nil
							vehPlates[vehPlate] = nil
							vehSignal[vehPlate] = nil
						end

						exports["vrp"]:Embed("transfer",
							"**Passaporte:** " .. Passport ..
							"\n**Recebeu:** " .. OtherPassport ..
							"\n**Veículo:** " .. vehModel ..
							"\n**Placa:** " .. vehPlate ..
							os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S"),
							0xa3c846)
						exports["oxmysql"]:query_async("UPDATE vehicles SET Passport = ? WHERE plate = ? AND vehicle = ?",
							{ OtherPassport, vehPlate, vehModel })

						local vehChest = vRP.GetSrvdata("TrunkChest:" .. Passport .. ":" .. vehModel)
						if vehChest ~= nil then
							vRP._SetSrvdata("TrunkChest:" .. OtherPassport .. ":" .. vehModel, vehChest)
							vRP._RemSrvdata("TrunkChest:" .. Passport .. ":" .. vehModel)
						end

						TriggerClientEvent("Notify", source, "sucess", "Transferência concluída.", 5000)
					end
				end
			end
		end
	end
end) -----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:STORE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("garages:Store")
AddEventHandler("garages:Store", function(vehName)
	local src = source
	local Passport = vRP.Passport(src)
	if not Passport then return end

	TriggerClientEvent("dynamic:closeSystem", src)

	for plate, data in pairs(vehSpawn) do
		if data[1] == Passport and data[2] == vehName then
			-- Força processo padrão de guardar
			TriggerClientEvent("garages:Delete", src)

			TriggerClientEvent("Notify", src, "sucess", "Veículo guardado com sucesso.", 5000)
			return
		end
	end

	TriggerClientEvent("Notify", src, "negado", "Nenhum veículo desse modelo está fora da garagem.", 5000)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYERDISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Disconnect", function(Passport)
	if actived[Passport] then
		actived[Passport] = nil
	end

	if searchTimers[Passport] then
		searchTimers[Passport] = nil
	end

	if garageInterior[Passport] then
		local data = garageInterior[Passport]

		local Datatable = vRP.Datatable(Passport)
		if Datatable and data.prevCoords then
			Datatable["Pos"] = {
				x = data.prevCoords.x,
				y = data.prevCoords.y,
				z = data.prevCoords.z
			}
		end

		TriggerEvent("vRP:BucketServer", data.source, "Exit")
		SetAnticheatPermissions(data.source, false)

		for plate, netId in pairs(data.vehicles) do
			local entity = NetworkGetEntityFromNetworkId(netId)
			if DoesEntityExist(entity) and GetEntityType(entity) == 2 then
				DeleteEntity(entity)
			end
			if vehSpawn[plate] then vehSpawn[plate] = nil end
			if vehPlates[plate] then vehPlates[plate] = nil end
			if vehSignal[plate] then vehSignal[plate] = nil end
		end
		garageInterior[Passport] = nil
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VEHSIGNAL
-----------------------------------------------------------------------------------------------------------------------------------------
exports("vehSignal", function(vehPlate)
	return vehSignal[vehPlate]
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VEHSIGNALRETURN
-----------------------------------------------------------------------------------------------------------------------------------------
exports("vehSignalReturn", function(vehPlate)
	vehSignal[vehPlate] = nil
end)

local Propertys = {}
AddEventHandler("Connect", function(user_id, source)
	TriggerClientEvent("garages:allLocs", source, Propertys)
	LoadManagerGaragesForPlayer(source)
end)

vRP._prepare("heyy_houses/getGarages",
	"SELECT * FROM heyy_houses_propertys WHERE garageCoords IS NOT NULL GROUP BY garageIdentifier")
vRP._prepare("heyy_houses/getByOwner",
	"SELECT * FROM heyy_houses_propertys WHERE userID = @userID AND garageIdentifier = @label")
vRP._prepare("heyy_houses/setGarage",
	"UPDATE heyy_houses_propertys SET garageCoords = @garage WHERE garageIdentifier = @label")
RegisterServerEvent("heyy_houses:setGarage")
AddEventHandler("heyy_houses:setGarage", function(Name)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		TriggerClientEvent("dynamic:closeSystem", source)
		local result = vRP.Query("heyy_houses/getByOwner", { userID = Passport, label = Name })[1]

		if result then
			if vRP.Request(source, "Deseja pagar <b>$20.000</b> para definir ou alterar o local da garagem?") then
				TriggerClientEvent("Notify", source, "importante", "Selecione o local da garagem.", 5000)

				local Hash = "prop_mp_cone_01"
				local done, Coords, Heading = vRPC.objectCoords(source, Hash)
				if done then
					Coords = vector3(Coords.x, Coords.y, Coords.z)
					local nearestProperty = exports.heyy_houses:getNearestProperty(Coords)
					local data = exports["heyy_houses"]:getPropertyData(nearestProperty.label)

					if data.label ~= Name and data.garageIdentifier ~= Name then
						TriggerClientEvent("Notify", source, "importante", "A garagem precisa ser definida próxima de sua casa.",
							5000)
						return
					end

					if nearestProperty.distance <= 35 then
						TriggerClientEvent("Notify", source, "importante", "Selecione o local do veículo.", 5000)

						local Open = Coords
						local Hash = "astron"
						local done, Coords, Heading = vRPC.objectCoords(source, Hash)
						if done then
							Coords = vector3(Coords.x, Coords.y, Coords.z)
							local nearestProperty = exports.heyy_houses:getNearestProperty(Coords)
							if nearestProperty.distance < 35.0 then
								if vRP.PaymentBank(Passport, 20000) then
									local New = {
										["1"] = { Open["x"], Open["y"], Open["z"] + 1 },
										["2"] = { Coords["x"], Coords["y"], Coords["z"] + 1, Heading }
									}

									garageLocates[Name] = { name = "Garage", payment = false }

									Propertys[Name] = {
										["x"] = New["1"][1],
										["y"] = New["1"][2],
										["z"] = New["1"][3],
										["1"] = New["2"]
									}

									vRP._Query("heyy_houses/setGarage", { label = Name, garage = json.encode(New) })

									TriggerClientEvent("garages:allLocs", -1, {
										[Name] = Propertys[Name]
									})

									TriggerClientEvent("Notify", source, "sucesso", "Garagem definida com sucesso.", 5000)
								end
							else
								TriggerClientEvent("Notify", source, "importante", "A garagem precisa ser definida próxima a entrada.",
									5000)
							end
						end
					else
						TriggerClientEvent("Notify", source, "importante", "A garagem precisa ser definida próxima a entrada.", 5000)
					end
				end
			end
		else
			TriggerClientEvent("Notify", source, "negado", "Você não é o proprietário deste imóvel!")
		end
	end
end)

function setupHouseGarages(target)
	local Consult = vRP.Query("heyy_houses/getGarages", {})
	for _, v in pairs(Consult) do
		if v.garageCoords then
			local Name = v["garageIdentifier"]
			if not Propertys[Name] then
				local garage = json.decode(v["garageCoords"])
				garageLocates[Name] = { name = "Garage", payment = false, type = "House" }

				Propertys[Name] = {
					["x"] = garage["1"][1],
					["y"] = garage["1"][2],
					["z"] = garage["1"][3],
					["1"] = garage["2"]
				}
			end
		end
	end

	Wait(3000)
	TriggerClientEvent("garages:allLocs", target, Propertys)
end

CreateThread(function()
	Wait(1000)
	setupHouseGarages(-1)

	while true do
		local results = exports.oxmysql:query_async("SELECT * FROM heyy_houses_propertys WHERE garageIdentifier IS NULL", {})
		for _, v in pairs(results) do
			local label = v.label
			local houseData = exports.heyy_houses:getPropertyData(label)

			local garageIdentifier = (houseData.garageIdentifier or label)
			exports.oxmysql:query_async("UPDATE heyy_houses_propertys SET garageIdentifier = ? WHERE id = ?",
				{ garageIdentifier, v.id })
		end
		Wait(60 * 1000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- POLICE:IMPOUND
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("police:Impound")
AddEventHandler("police:Impound",function(entity)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if not ImpoundList[entity[2].."-"..entity[1]] then
			ImpoundList[entity[2].."-"..entity[1]] = true
			TriggerEvent("towdriver:Call",source,entity[2],entity[1])
			vRPC._PlaySound(source,"Event_Message_Purple","GTAO_FM_Events_Soundset")
			TriggerClientEvent("Notify",source,"sucess","Veículo foi registrado.",5000)

			if string.sub(entity[1],1,4) == "DISM" then
				local VehParts = math.random(4)
				local VehSelected = "suspension"
				local VehRandom = math.random(4500)
				local AmountItens = math.random(4,5)

				if VehParts <= 1 then
					VehSelected = "engine"
				elseif VehParts == 2 then
					VehSelected = "transmission"
				elseif VehParts == 3 then
					VehSelected = "brake"
				end

				if VehRandom <= 10 then
					vRP._GenerateItem(Passport,VehSelected.."e",1,true)
				elseif VehRandom >= 10 and VehRandom <= 30 then
					vRP._GenerateItem(Passport,VehSelected.."d",1,true)
				elseif VehRandom >= 31 and VehRandom <= 60 then
					vRP._GenerateItem(Passport,VehSelected.."c",1,true)
				elseif VehRandom >= 61 and VehRandom <= 100 then
					vRP._GenerateItem(Passport,VehSelected.."b",1,true)
				elseif VehRandom >= 101 and VehRandom <= 150 then
					vRP._GenerateItem(Passport,VehSelected.."a",1,true)
				end

				vRP._GenerateItem(Passport,"plastic",AmountItens,true)
				vRP._GenerateItem(Passport,"glass",AmountItens,true)
				vRP._GenerateItem(Passport,"rubber",AmountItens,true)
				vRP._GenerateItem(Passport,"copper",AmountItens,true)
				vRP._GenerateItem(Passport,"aluminum",AmountItens,true)
			end
		else
			TriggerClientEvent("Notify",source,"important","Veículo já está na lista.",5000)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- POLICE:PLATE / RUNPLATE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("police:Plate")
AddEventHandler("police:Plate",function(entity)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		runPlate(source,entity[1])
	end
end)

RegisterCommand("placa",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasService(Passport,"Police") or vRP.HasService(Passport,"Admin",4) and Message[1] then
			runPlate(source,Message[1])
		end
	end
end)

function runPlate(source,Plate)
	local Passport = vRP.PassportPlate(Plate)
	if Passport and Passport["Passport"] then
		local Identity = vRP.Identity(Passport["Passport"])
		vRPC._PlaySound(source,"Event_Message_Purple","GTAO_FM_Events_Soundset")
		TriggerClientEvent("Notify",source,"important","<b>Passaporte:</b> "..Identity["id"].."<br><b>Nome:</b> "..Identity["name"].." "..Identity["name2"].."<br><b>Nº:</b> "..Identity["phone"],10000)
	else
		if not plateSave[Plate] then
			plateSave[Plate] = { plateName[math.random(#plateName)].." "..plateLastname[math.random(#plateLastname)],vRP.GeneratePhone() }
		end

		vRPC._PlaySound(source,"Event_Message_Purple","GTAO_FM_Events_Soundset")
		TriggerClientEvent("Notify",source,"important","<b>Passaporte:</b> 9.999<br><b>Nome:</b> "..plateSave[Plate][1].."<br><b>Nº:</b> "..plateSave[Plate][2],10000)
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- POLICE:ARREST
-----------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------
-- PARAMEDIC:FINES
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("paramedic:fines")
AddEventHandler("paramedic:fines",function(entity)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.Request(source,"Multar o veículo?","Sim, concluír multa","Não, mudei de ideia") then
			local PassportPlate = vRP.PassportPlate(entity[1])
			local nsource = vRP.Source(PassportPlate)
			if PassportPlate and nsource then
				local Vehicle = vRP.Query("vehicles/selectVehicles",{ Passport = PassportPlate["Passport"], vehicle = entity[2] })
				if Vehicle[1] then
					exports.bank:createFine(PassportPlate["Passport"], "Multa por Estacionar em Local Proibido", 50000, "7d", 150)
					TriggerClientEvent("Notify",nsource,"sucess","Você foi multado por Estacionar em Local Proibido.",5000)
					TriggerClientEvent("Notify",source,"sucess","Veículo multado.",5000)
					TriggerEvent("Discord","veiculo-multado-paramedic","```prolog\n[OFICIAL]: "..Passport.."\n[ID]: "..PassportPlate["Passport"].."\n[CARRO]: "..entity[2].." "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```",3042892)
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:PAYANDSPAWN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("garages:PayAndSpawn")
AddEventHandler("garages:PayAndSpawn", function(data)
	local source = source
	local Passport = vRP.Passport(source)
	if not Passport then return end

	local splitData = splitString(data, "|")
	local payType = splitData[1]
	local spawnData = splitData[2]
	local splitSpawn = splitString(spawnData, "-")
	local vehName = splitSpawn[1]

	if payType == "fines" then
		TriggerClientEvent("Notify", source, "negado", "Pague suas multas pelo <b>aplicativo do banco</b> antes de retirar o veículo.", 7000)
		return
	elseif payType == "arrest" then
		local vehicle = exports["oxmysql"]:query_async("SELECT plate FROM vehicles WHERE Passport = ? AND vehicle = ?", { Passport, vehName })
		if not vehicle[1] then return end

		local vehPrice = VehiclePrice(vehName)
		local cost = math.max(parseInt(vehPrice * 0.06), ImpoundMinCost)

		if not vRP.PaymentFull(Passport, cost) then
			TriggerClientEvent("Notify", source, "negado", "<b>Dólares</b> insuficientes.", 5000)
			return
		end

		exports["oxmysql"]:query_async("UPDATE vehicles SET arrest = 0 WHERE plate = ? AND vehicle = ?", { vehicle[1].plate, vehName })

		for plate, d in pairs(vehSpawn) do
			if d[1] == Passport and d[2] == vehName then
				vehSpawn[plate] = nil
				vehSignal[plate] = nil
			end
		end

		exports["vrp"]:Embed("impound",
			"**Passaporte:** " .. Passport ..
			"\n**Veículo:** " .. vehName ..
			os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S"),
			0xa3c846)

		TriggerClientEvent("Notify", source, "sucess", "Veículo liberado.", 5000)
	end

	TriggerClientEvent("garages:RetriggerSpawn", source, spawnData)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:PAYANDEXIT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("garages:PayAndExit")
AddEventHandler("garages:PayAndExit", function(data)
	local source = source
	local Passport = vRP.Passport(source)
	if not Passport then return end

	local splitData = splitString(data, "|")
	local payType = splitData[1]
	local exitPlate = splitData[2]

	if not garageInterior[Passport] or not garageInterior[Passport].vehicles then return end
	local vehInfo = garageInterior[Passport].vehicles[exitPlate]
	if not vehInfo then return end

	local vehName = vehInfo.vehicle

	if payType == "fines" then
		TriggerClientEvent("Notify", source, "negado", "Pague suas multas pelo <b>aplicativo do banco</b> antes de sair com o veículo.", 7000)
		return
	elseif payType == "arrest" then
		local cost = math.max(parseInt(VehiclePrice(vehName) * 0.06), ImpoundMinCost)
		if not vRP.PaymentFull(Passport, cost) then
			TriggerClientEvent("Notify", source, "negado", "Dólares insuficientes.", 5000)
			return
		end
		exports["oxmysql"]:query_async("UPDATE vehicles SET arrest = 0 WHERE plate = ? AND vehicle = ?", { exitPlate, vehName })
		TriggerClientEvent("Notify", source, "sucess", "Veículo liberado.", 5000)
	end

	TriggerClientEvent("garages:RetriggerExit", source, exitPlate)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ONRESOURCESTOP - LIMPAR INTERIORES
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("onResourceStop", function(resourceName)
	if GetCurrentResourceName() ~= resourceName then return end

	for Passport, data in pairs(garageInterior) do
		if data.source then
			SetAnticheatPermissions(data.source, false)
		end
		for plate, _ in pairs(data.vehicles) do
			vehSpawn[plate] = nil
			vehPlates[plate] = nil
			vehSignal[plate] = nil
		end
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER INTEGRATION 
-----------------------------------------------------------------------------------------------------------------------------------------
local managerGarages = {}

RegisterNetEvent("garages:loadGarageChunk")
AddEventHandler("garages:loadGarageChunk", function(chunk, isLast)
	if not chunk or type(chunk) ~= "table" then return end
	for id, data in pairs(chunk) do
		if data and data.x and data.y and data.z then
			if isStaticGarage(id) then
			else
				local strId = tostring(id)
				managerGarages[strId] = data
				if not garageLocates[strId] then
					garageLocates[strId] = { name = "Garage", payment = false, type = "Manager" }
				else
					garageLocates[strId].type = "Manager"
				end
				if data.spawns and type(data.spawns) == "table" then
					for spawnId, spawnData in pairs(data.spawns) do
						if type(spawnData) == "table" and #spawnData >= 4 then
							garageLocates[strId][spawnId] = { spawnData[1], spawnData[2], spawnData[3], spawnData[4] }
						end
					end
				end
			end
		end
	end
end)

RegisterNetEvent("garages:clearGarages")
AddEventHandler("garages:clearGarages", function()
	for id, _ in pairs(managerGarages) do
		garageLocates[id] = nil
	end
	managerGarages = {}
end)

RegisterNetEvent("garages:updateGarage")
AddEventHandler("garages:updateGarage", function(data)
	if not data or not data.id or not data.x or not data.y or not data.z then return end
	if isStaticGarage(data.id) then return end
	local id = tostring(data.id)
	managerGarages[id] = {
		x = data.x,
		y = data.y,
		z = data.z,
		spawns = data.spawns or {}
	}
	if not garageLocates[id] then
		garageLocates[id] = { name = "Garage", payment = false, type = "Manager" }
	else
		garageLocates[id].type = "Manager"
	end
	if data.spawns and type(data.spawns) == "table" then
		for spawnId, spawnData in pairs(data.spawns) do
			if type(spawnData) == "table" and #spawnData >= 4 then
				garageLocates[id][spawnId] = { spawnData[1], spawnData[2], spawnData[3], spawnData[4] }
			end
		end
	end
	data.id = id
	TriggerClientEvent("garages:updateGarage", -1, data)
end)

RegisterNetEvent("garages:deleteGarage")
AddEventHandler("garages:deleteGarage", function(id)
	if isStaticGarage(id) then return end
	local strId = tostring(id)
	managerGarages[strId] = nil
	garageLocates[strId] = nil
	TriggerClientEvent("garages:deleteGarage", -1, strId)
end)

RegisterNetEvent("garages:serverDeleteGarage")
AddEventHandler("garages:serverDeleteGarage", function(id)
	if isStaticGarage(id) then return end
	local strId = tostring(id)
	managerGarages[strId] = nil
	garageLocates[strId] = nil
end)

RegisterNetEvent("garages:serverUpdateGarage")
AddEventHandler("garages:serverUpdateGarage", function(data)
	if not data or not data.id or not data.coords then return end
	if isStaticGarage(data.id) then return end
	local id = tostring(data.id)
	managerGarages[id] = {
		x = data.coords.x,
		y = data.coords.y,
		z = data.coords.z,
		spawns = data.spawns or {}
	}
	if not garageLocates[id] then
		garageLocates[id] = {
			name = data.name or "Garage",
			payment = false,
			perm = data.perm,
			level = data.level,
			vehicles = data.vehicles,
			type = "Manager"
		}
	else
		garageLocates[id].type = "Manager"
		garageLocates[id].perm = data.perm
		garageLocates[id].level = data.level
		garageLocates[id].vehicles = data.vehicles
		if data.name then garageLocates[id].name = data.name end
	end
	if data.spawns and type(data.spawns) == "table" then
		for spawnId, spawnData in pairs(data.spawns) do
			if type(spawnData) == "table" and #spawnData >= 4 then
				garageLocates[id][spawnId] = { spawnData[1], spawnData[2], spawnData[3], spawnData[4] }
			end
		end
	end
	TriggerClientEvent("garages:updateGarage", -1, {
		id = id,
		x = data.coords.x,
		y = data.coords.y,
		z = data.coords.z,
		spawns = data.spawns or {}
	})
end)

function _countTable(t)
	local c = 0
	for _ in pairs(t) do c = c + 1 end
	return c
end

local GARAGE_CHUNK_SIZE = 50
local GARAGE_CHUNK_DELAY = 100

function LoadManagerGaragesForPlayer(source)
	local chunks = {}
	local currentChunk = {}
	local count = 0
	for id, data in pairs(managerGarages) do
		currentChunk[id] = data
		count = count + 1
		if count >= GARAGE_CHUNK_SIZE then
			chunks[#chunks + 1] = currentChunk
			currentChunk = {}
			count = 0
		end
	end
	if count > 0 then
		chunks[#chunks + 1] = currentChunk
	end
	if #chunks == 0 then
		return
	end
	local targets = {}
	if source == -1 then
		local Players = vRP.Players()
		for k, v in pairs(Players) do targets[#targets + 1] = v end
	else
		targets[#targets + 1] = source
	end
	for _, target in pairs(targets) do
		for i, chunk in ipairs(chunks) do
			local isLast = (i == #chunks)
			TriggerClientEvent("garages:loadGarageChunk", target, chunk, isLast)
			Wait(GARAGE_CHUNK_DELAY)
		end
	end
end

exports("getManagerGarages", function()
	return managerGarages
end)

exports("addGarageSlots", function(Passport, amount)
	if not Passport then
		return false
	end
	amount = parseInt(amount)
	if amount <= 0 then
		return false
	end
	vRP.UpgradeGarages(Passport, amount)
	return true
end)

CreateThread(function()
	Wait(5000)

	local staticGarages = 6

	if GetResourceState("manager") == "started" then
		local managerGaragesData = exports["manager"]:getGarageCache()
		if managerGaragesData then
			for id, data in pairs(managerGaragesData) do
				if data and data.coords and not isStaticGarage(id) then
					local strId = tostring(id)
					managerGarages[strId] = {
						x = data.coords.x,
						y = data.coords.y,
						z = data.coords.z,
						spawns = data.spawns or {}
					}
					if not garageLocates[strId] then
						garageLocates[strId] = {
							name = data.name or "Garage",
							payment = data.payment or false,
							perm = data.perm,
							level = data.level,
							vehicles = data.vehicles,
							type = "Manager"
						}
					else
						garageLocates[strId].type = "Manager"
						garageLocates[strId].perm = data.perm
						garageLocates[strId].level = data.level
						garageLocates[strId].vehicles = data.vehicles
						if data.name then garageLocates[strId].name = data.name end
					end
					if data.spawns and type(data.spawns) == "table" then
						for spawnId, spawnData in pairs(data.spawns) do
							garageLocates[strId][spawnId] = spawnData
						end
					end
				end
			end
		LoadManagerGaragesForPlayer(-1)
		end
	end

end)

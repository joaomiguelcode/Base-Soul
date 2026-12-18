-----------------------------------------------------------------------------------------------------------------------------------------
-- PAUSE MAP
-----------------------------------------------------------------------------------------------------------------------------------------
local pauseListPayload = nil

RegisterNetEvent("blipsystem:PauseList")
AddEventHandler("blipsystem:PauseList", function(List)
	pauseListPayload = List
end)

local function WaitPausePlayerList()
	pauseListPayload = nil
	TriggerServerEvent("blipsystem:RequestPauseList")
	local deadline = GetGameTimer() + 1500
	while pauseListPayload == nil and GetGameTimer() < deadline do
		Wait(0)
	end
	return pauseListPayload or {}
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Blips = {}
local Players = {}
local Pause = false
local lastBlip = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- NOME DOS BLIPS
-----------------------------------------------------------------------------------------------------------------------------------------
local BlipNames = {
	["Alto Comando"] = "Alto Comando",
	["GOT"] = "GOT",
	["COE"] = "COE",
	["GRR"] = "GRR",
	["ROCAM"] = "ROCAM",
	["GRA"] = "GRA",
	["Police"] = "RPM",
	["PoliceAction"] = "Oficial em Ação",
	["PoliceInjured"] = "Oficial Ferido",
	["DIP"] = "DIP",
	["Paramedic01"] = "Paramédico Sul",
	["Paramedic02"] = "Paramédico Norte",
	["Socorrista"] = "Socorrista",
	["Bombeiro"] = "Bombeiros",
	["Mechanic01"] = "Mecanico Sul",
	["Mechanic02"] = "Mecanico Norte",
	["Prisioneiro"] = "Prisioneiro",
	["Corredor"] = "Corredor"
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- COLORS
-----------------------------------------------------------------------------------------------------------------------------------------
local Colors = {
	["Alto Comando"] = 3,
	["GOT"] = 40,
	["COE"] = 46,
	["GRR"] = 26,
	["ROCAM"] = 62,
	["DIP"] = 30,
	["GRA"] = 28,
	["Police"] = 78,
	["PoliceAction"] = 27,
	["PoliceInjured"] = 40,
	["Paramedic01"] = 8,
	["Paramedic02"] = 3,
	["Socorrista"] = 4,
	["Bombeiro"] = 1,
	["Mechanic01"] = 51,
	["Mechanic02"] = 52,
	["Prisioneiro"] = 33,
	["Corredor"] = 32
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- SPRITES
-----------------------------------------------------------------------------------------------------------------------------------------
local Sprites = {
	["Alto Comando"] = 1,
	["GOT"] = 1,
	["COE"] = 1,
	["GRR"] = 1,
	["ROCAM"] = 1,
	["GRA"] = 1,
	["Police"] = 1,
	["DIP"] = 1,
	["Paramedic01"] = 1,
	["Paramedic02"] = 1,
	["Socorrista"] = 1,
	["Bombeiro"] = 1,
	["Mechanic01"] = 1,
	["Mechanic02"] = 1,
	["Prisioneiro"] = 1,
	["Corredor"] = 1
}

local onlyVehicles = {
	[0] = 523,
	[1] = 523,
	[2] = 523,
	[3] = 523,
	[4] = 523,
	[5] = 523,
	[6] = 523,
	[7] = 523,
	[8] = 522,
	[9] = 523,
	[10] = 523,
	[11] = 523,
	[12] = 523,
	[13] = 522,
	[14] = 523,
	[15] = 422,
	[16] = 523,
	[17] = 523,
	[18] = 523,
	[19] = 523,
	[20] = 523,
	[21] = 523,
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- DEATH DETECTION 
-----------------------------------------------------------------------------------------------------------------------------------------
local policeServiceTypes = {
	["Police"] = true, ["Alto Comando"] = true, ["GOT"] = true,
	["COE"] = true, ["GRR"] = true, ["ROCAM"] = true,
	["GRA"] = true, ["DIP"] = true, ["PoliceAction"] = true
}

local function GetEffectiveServiceType(serverId, serviceType)
	if Player(serverId)["state"]["Dead"] == true and policeServiceTypes[serviceType] then
		return "PoliceInjured"
	end
	return serviceType
end


AddEventHandler("survival:PlayerDied", function()
	LocalPlayer.state:set("Dead", true, true)
end)

AddEventHandler("paramedic:Reset", function()
	LocalPlayer.state:set("Dead", false, true)
end)

AddStateBagChangeHandler("Dead", nil, function(bagName, key, value, _, replicated)
	if not bagName or not bagName:match("^player:") then return end
	local serverId = tonumber((bagName:gsub("player:", "")))
	if not serverId or not Players[serverId] then return end
	lastBlip[serverId] = nil
	lastBlip[serverId .. "_type"] = nil
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADBLIPS
-----------------------------------------------------------------------------------------------------------------------------------------
checkEntity = function(netid)
	return NetworkDoesEntityExistWithNetworkId(netid) and DoesEntityExist(NetworkGetEntityFromNetworkId(netid))
end

CreateThread(function()
	while true do
		if LocalPlayer["state"]["Active"] then
			if LocalPlayer["state"]["Police"] or LocalPlayer["state"]["DIP"] or LocalPlayer["state"]["Bombeiro"] or LocalPlayer["state"]["Paramedic01"] or LocalPlayer["state"]["Paramedic02"] or LocalPlayer["state"]["Socorrista"] or LocalPlayer["state"]["Mechanic01"] or LocalPlayer["state"]["Mechanic02"] then
				if IsPauseMenuActive() then
					if not Pause then
						Pause = true

						for Number,_ in pairs(Blips) do
							RemoveBlip(Blips[Number])
							Blips[Number] = nil
						end
					end

					local List = WaitPausePlayerList()

					for Number,v in pairs(List) do
						local st = v[2]
						local ia = v[3] == true
						if ia and (st == "Police" or st == "Alto Comando" or st == "GOT" or st == "COE" or st == "GRR" or st == "ROCAM" or st == "GRA" or st == "DIP") then
							st = "PoliceAction"
						end
						local effectiveType = GetEffectiveServiceType(Number, st)

						if Blips[Number] then
							SetBlipCoords(Blips[Number], v[1])
							SetBlipColour(Blips[Number], Colors[effectiveType] or 1)
							BeginTextCommandSetBlipName("STRING")
							AddTextComponentString(BlipNames[effectiveType] or effectiveType)
							EndTextCommandSetBlipName(Blips[Number])
						else
							local source = GetPlayerFromServerId(Number)
							local Ped = GetPlayerPed(source)

							local isInAnyVeh = checkEntity(Number) and IsPedInAnyVehicle(Ped) or false

							Blips[Number] = AddBlipForCoord(v[1])

							local vehClass = GetVehicleClass(GetVehiclePedIsIn(Ped))
							if onlyVehicles[vehClass] and isInAnyVeh then
								SetBlipSprite(Blips[Number], onlyVehicles[vehClass])
							else
								SetBlipSprite(Blips[Number], Sprites[v[2]] or 1)
							end

							SetBlipDisplay(Blips[Number],4)
							SetBlipAsShortRange(Blips[Number],true)
							SetBlipColour(Blips[Number], Colors[effectiveType] or 1)
							SetBlipScale(Blips[Number],0.6)
							BeginTextCommandSetBlipName("STRING")
							AddTextComponentString(BlipNames[effectiveType] or effectiveType)
							EndTextCommandSetBlipName(Blips[Number])
						end
					end
				else
					if Pause then
						Pause = false

						for Number,_ in pairs(Blips) do
							RemoveBlip(Blips[Number])
							Blips[Number] = nil
						end
					end

					local Active = activePlayers()

					for Number,v in pairs(Players) do
						if Active[Number] then
							if Player(Number)["state"]["NoClip"] == true then
								if Blips[Number] then
									RemoveBlip(Blips[Number])
									Blips[Number] = nil
								end
							else
							local serviceType = v[2]
							local isInAction = v[3] == true
							if isInAction and (serviceType == "Police" or serviceType == "Alto Comando" or serviceType == "GOT" or serviceType == "COE" or serviceType == "GRR" or serviceType == "ROCAM" or serviceType == "GRA" or serviceType == "DIP") then
								serviceType = "PoliceAction"
							end
							local effectiveType = GetEffectiveServiceType(Number, serviceType)

							if not Blips[Number] then
								local source = GetPlayerFromServerId(Number)
								local Ped = GetPlayerPed(source)

								local isInAnyVeh = IsPedInAnyVehicle(Ped)
								local vehClass = GetVehicleClass(GetVehiclePedIsIn(Ped))
								Blips[Number] = AddBlipForEntity(Ped)

								if onlyVehicles[vehClass] and isInAnyVeh then
									SetBlipSprite(Blips[Number], onlyVehicles[vehClass])
								else
									SetBlipSprite(Blips[Number], Sprites[v[2]] or 1)
								end

								SetBlipDisplay(Blips[Number],4)
								SetBlipShowCone(Blips[Number],true)
								SetBlipAsShortRange(Blips[Number],true)
								SetBlipColour(Blips[Number], Colors[effectiveType] or 1)
								SetBlipScale(Blips[Number],0.6)
								SetBlipRotation(Blips[Number], math.ceil(GetEntityHeading(Ped)))
								BeginTextCommandSetBlipName("STRING")
								AddTextComponentString(BlipNames[effectiveType] or effectiveType)
								EndTextCommandSetBlipName(Blips[Number])
							else
								local source = GetPlayerFromServerId(Number)
								local Ped = GetPlayerPed(source)
								if DoesEntityExist(Ped) then
									SetBlipRotation(Blips[Number], math.ceil(GetEntityHeading(Ped)))

									local isInAnyVeh = IsPedInAnyVehicle(Ped)
									local vehClass = GetVehicleClass(GetVehiclePedIsIn(Ped))
									local blipColor = Colors[effectiveType] or 1

									if onlyVehicles[vehClass] and isInAnyVeh then
										if not lastBlip[Number] or lastBlip[Number] ~= onlyVehicles[vehClass] or lastBlip[Number .. "_type"] ~= effectiveType then
											lastBlip[Number] = onlyVehicles[vehClass]
											lastBlip[Number .. "_type"] = effectiveType
											SetBlipSprite(Blips[Number], onlyVehicles[vehClass])
											SetBlipColour(Blips[Number], blipColor)
										end
									else
										if not lastBlip[Number] or lastBlip[Number] ~= 1 or lastBlip[Number .. "_type"] ~= effectiveType then
											lastBlip[Number] = 1
											lastBlip[Number .. "_type"] = effectiveType
											SetBlipSprite(Blips[Number], 1)
											SetBlipColour(Blips[Number], blipColor)
										end
									end
									BeginTextCommandSetBlipName("STRING")
									AddTextComponentString(BlipNames[effectiveType] or effectiveType)
									EndTextCommandSetBlipName(Blips[Number])
								end
							end
							end
						else
							if Blips[Number] then
								RemoveBlip(Blips[Number])
								Blips[Number] = nil
							end
						end
					end
				end
			end
		end

		Wait(1000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- NOCLIP STATEBAG HANDLER
-----------------------------------------------------------------------------------------------------------------------------------------
AddStateBagChangeHandler("NoClip", nil, function(bagName, key, value, _, replicated)
	if not bagName or not bagName:match("^player:") then return end
	local serverId = tonumber((bagName:gsub("player:", "")))
	if not serverId then return end

	if value == true then
		if Blips[serverId] and DoesBlipExist(Blips[serverId]) then
			RemoveBlip(Blips[serverId])
			Blips[serverId] = nil
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BLIPSYSTEM:FULL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("blipsystem:Full")
AddEventHandler("blipsystem:Full",function(Table)
	Players = Table
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BLIPSYSTEM:ENTER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("blipsystem:Enter")
AddEventHandler("blipsystem:Enter",function(source,Table)
	Players[source] = Table

	if Blips[source] and DoesBlipExist(Blips[source]) then
		local serviceType = Table[2]
		local isInAction = Table[3] == true
		if isInAction and (serviceType == "Police" or serviceType == "Alto Comando" or serviceType == "GOT" or serviceType == "COE" or serviceType == "GRR" or serviceType == "ROCAM" or serviceType == "GRA" or serviceType == "DIP") then
			serviceType = "PoliceAction"
		end
		local effectiveType = GetEffectiveServiceType(source, serviceType)

		SetBlipColour(Blips[source], Colors[effectiveType] or 1)
		BeginTextCommandSetBlipName("STRING")
		AddTextComponentString(BlipNames[effectiveType] or effectiveType)
		EndTextCommandSetBlipName(Blips[source])
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BLIPSYSTEM:EXIT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("blipsystem:Exit")
AddEventHandler("blipsystem:Exit",function(source)
	if Players[source] then
		Players[source] = nil
	end

	if Blips[source] then
		if DoesBlipExist(Blips[source]) then
			RemoveBlip(Blips[source])
			Blips[source] = nil
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BLIPSYSTEM:CLEAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("blipsystem:Clear")
AddEventHandler("blipsystem:Clear",function()
	for Number,_ in pairs(Blips) do
		RemoveBlip(Blips[Number])
	end

	Pause = false
	Players = {}
	Blips = {}
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ACTIVEPLAYERS
-----------------------------------------------------------------------------------------------------------------------------------------
function activePlayers()
	local PlayerList = {}

	for _,v in ipairs(GetActivePlayers()) do
		PlayerList[GetPlayerServerId(v)] = true
	end

	return PlayerList
end

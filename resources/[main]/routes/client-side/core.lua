-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Hypex = {}
Tunnel.bindInterface("routes",Hypex)
vSERVER = Tunnel.getInterface("routes")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local inCollect = 1
local inSeconds = 0
local inDelivery = 1
local inService = false
local blipCollect = nil
local blipDelivery = nil
local lastService = false
local currentSubRoute = nil
local dynamicRoutes = {}
local pendingDrugRouteName = nil
-----------------------------------------------------------------------------------------------------------------------------------------
-- HELPERS DE COORDENADA
-----------------------------------------------------------------------------------------------------------------------------------------
local function getVec3FromCoords(coords)
	if type(coords) == "vector3" then
		return coords
	end

	if type(coords) == "table" then
		local x = coords.x or coords[1]
		local y = coords.y or coords[2]
		local z = coords.z or coords[3]

		if x and y and z then
			return vec3(x, y, z)
		end
	end

	return nil
end

local function getXYZFromCoords(coords)
	if type(coords) == "vector3" then
		return coords.x, coords.y, coords.z
	end

	if type(coords) == "table" then
		local x = coords.x or coords[1]
		local y = coords.y or coords[2]
		local z = coords.z or coords[3]

		return x, y, z
	end

	return nil, nil, nil
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- HELPER DE COORDENADAS DE COLETA 
-----------------------------------------------------------------------------------------------------------------------------------------
local function getCollectCoords(cfg)
	if not cfg then
		return nil
	end

	if currentSubRoute and cfg.subRoutes and cfg.subRoutes[currentSubRoute] then
		return cfg.subRoutes[currentSubRoute]
	end

	if not cfg["collectCoords"] and cfg.subRoutes and cfg.subRoutes["geral"] then
		return cfg.subRoutes["geral"]
	end

	return cfg["collectCoords"]
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADINIT (INICIAR / FINALIZAR SERVIÇO)
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		local timeDistance = 999
		local ped = PlayerPedId()

		if not IsPedInAnyVehicle(ped) then
			local coords = GetEntityCoords(ped)

			for k,v in pairs(dynamicRoutes) do
				local startVec = getVec3FromCoords(v["coords"])
				if startVec then
					local distance = #(coords - startVec)
					if distance <= 2.0 then
						timeDistance = 1

						if not inService then
							DrawText3D(startVec.x,startVec.y,startVec.z,"~g~E~w~   INICIAR")
						else
							DrawText3D(startVec.x,startVec.y,startVec.z,"~g~E~w~   FINALIZAR")
						end

						if IsControlJustPressed(1,38) and inSeconds <= 0 then
							inSeconds = 3

							if not inService then
								if vSERVER.checkPermission(k) then
									if k == "DrogasRoute" or (v.is_drug_route) then
										pendingDrugRouteName = k
										SetNuiFocus(true, true)
										SetNuiFocusKeepInput(false)
										SendNUIMessage({
											action = "open"
										})
									else
										inService = k

										local cfg = dynamicRoutes[inService]

										currentSubRoute = nil
										if cfg and cfg.subRoutes then
											local keys = {}
											for key,_ in pairs(cfg.subRoutes) do
												keys[#keys + 1] = key
											end

											if #keys > 0 then
												currentSubRoute = keys[math.random(#keys)]
											end
										end

										if cfg and cfg["deliveryCoords"] ~= nil then
											if lastService ~= k then
												inDelivery = math.random(#dynamicRoutes[k]["deliveryCoords"])
											end

											local dx,dy,dz = getXYZFromCoords(dynamicRoutes[inService]["deliveryCoords"][inDelivery])
											if dx and dy and dz then
												makeDeliveryMarked(dx,dy,dz)
											end
										end

										local collectCoords = getCollectCoords(cfg)
										if collectCoords ~= nil then
											if lastService ~= k then
												if cfg["routeCollect"] then
													inCollect = 1
												else
													inCollect = math.random(#collectCoords)
												end
											end

											local cx,cy,cz = getXYZFromCoords(collectCoords[inCollect])
											if cx and cy and cz then
												makeCollectMarked(cx,cy,cz)
											end
										end

										local message = "Serviço iniciado."
										if cfg and cfg.subRouteNames and currentSubRoute and cfg.subRouteNames[currentSubRoute] then
											message = "Você iniciou a " .. cfg.subRouteNames[currentSubRoute] .. "."
										end

										TriggerEvent("Notify","sucess",message)
									end
								end
							else
								if inService == k then
									lastService = k

									if vSERVER.finishRoute() then

										inService = false
										inCollect = 1
										inDelivery = 1
										currentSubRoute = nil

										if DoesBlipExist(blipCollect) then
											RemoveBlip(blipCollect)
											blipCollect = nil
										end

										if DoesBlipExist(blipDelivery) then
											RemoveBlip(blipDelivery)
											blipDelivery = nil
										end

										TriggerEvent("Notify","important","Serviço finalizado.")
									end
								else
									TriggerEvent("Notify","importante","Finalize o emprego anterior para iniciar um novo.")
								end
							end
						end
					end
				end
			end
		end

		Wait(timeDistance)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREAD CONTENT 
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		local timeDistance = 999

		if inService then
			local ped = PlayerPedId()
			local cfg = dynamicRoutes[inService]

			if (cfg["usingVehicle"] and IsPedInAnyVehicle(ped)) or (not cfg["usingVehicle"] and not IsPedInAnyVehicle(ped)) then
				local coords = GetEntityCoords(ped)


				local collectCoords = getCollectCoords(cfg)
				if collectCoords ~= nil then
					local cData = collectCoords[inCollect]
					local cx,cy,cz = getXYZFromCoords(cData)

					if cx and cy and cz then
						local distance = #(coords - vec3(cx,cy,cz))
						if distance <= (cfg["collectShowDistance"] or 20.0) then
							timeDistance = 1

							DrawText3D(cx,cy,cz,"~g~E~w~   "..(cfg["collectText"] or "COLETAR"))

							if distance <= (cfg["collectButtonDistance"] or 1.0) and inSeconds <= 0 and IsControlJustPressed(0, 38) then
								inSeconds = 3

							local canProceed = true
							if inService == "DrogasRoute" or (cfg and cfg.is_drug_route) then
								local hasDrugs = vSERVER.checkHasDrugs(inService)
								if not hasDrugs or hasDrugs == 0 or hasDrugs == nil then
									TriggerEvent("Notify","negado","Você não possui drogas para vender.", 5000)
									canProceed = false
								end
							end

								if canProceed then
									if cfg["collectAnim"] ~= nil then
										LocalPlayer["state"]["Cancel"] = true
										LocalPlayer["state"]["Commands"] = true
										TriggerEvent("Progress","Coletando",(cfg["collectDuration"] or 5000) + 500)

										local heading = (type(cData) == "table" and (cData[4] or cData.w or cData.heading)) or GetEntityHeading(ped)

										SetEntityHeading(ped,heading)
										SetEntityCoords(ped,cx,cy,cz - 1.0,1,0,0,0)

										vRP._playAnim(cfg["collectAnim"][1],{cfg["collectAnim"][2],cfg["collectAnim"][3]},cfg["collectAnim"][4])
										FreezeEntityPosition(ped, true)
										Wait(cfg["collectDuration"] or 5000)

										LocalPlayer["state"]["Commands"] = false
										LocalPlayer["state"]["Cancel"] = false
										FreezeEntityPosition(ped, false)
										vRP._Destroy()
									end

									if cfg["routeCollect"] then
										if cfg["collectVehicle"] ~= nil then
											local vehicle = GetLastDrivenVehicle()
											local vehHash = cfg["collectVehicle"]

											if IsVehicleModel(vehicle,vehHash) then
												if vSERVER.collectConsume(inService) then
													if inCollect >= #collectCoords then
														inCollect = 1
													else
														inCollect = inCollect + 1
													end

													local nx,ny,nz = getXYZFromCoords(collectCoords[inCollect])
													if nx and ny and nz then
														makeCollectMarked(nx,ny,nz)
													end
												end
											else
												TriggerEvent("Notify","important","Precisa utilizar o veículo do <b>"..inService.."</b>.")
											end
									else
										if vSERVER.collectConsume(inService) then
											if inCollect >= #collectCoords then
												inCollect = 1
											else
												inCollect = inCollect + 1
											end

											local nx,ny,nz = getXYZFromCoords(collectCoords[inCollect])
											if nx and ny and nz then
												makeCollectMarked(nx,ny,nz)
											end
										end
									end
								else
									if cfg["collectVehicle"] ~= nil then
										local vehicle = GetLastDrivenVehicle()
										local vehHash = cfg["collectVehicle"]

										if IsVehicleModel(vehicle,vehHash) then
											if vSERVER.collectConsume(inService) then
												if inCollect >= #collectCoords then
													inCollect = 1
												else
													inCollect = inCollect + 1
												end

												local nx,ny,nz = getXYZFromCoords(collectCoords[inCollect])
												if nx and ny and nz then
													makeCollectMarked(nx,ny,nz)
												end
											end
										else
											TriggerEvent("Notify","importante","Precisa utilizar o veículo do <b>"..inService.."</b>.")
										end
									else
										if vSERVER.deliveryConsume(inService) then
											local groupPoint = vSERVER.getGroupCurrentPoint()
											if groupPoint then
												inCollect = groupPoint
											else
												if inCollect >= #collectCoords then
													inCollect = 1
												else
													inCollect = inCollect + 1
												end
											end

											local nx,ny,nz = getXYZFromCoords(collectCoords[inCollect])
											if nx and ny and nz then
												makeCollectMarked(nx,ny,nz)
											end
										end
									end
								end
								end
							end
						end
					end
				end

				if cfg["deliveryCoords"] ~= nil then
					local dData = cfg["deliveryCoords"][inDelivery]
					local dx,dy,dz = getXYZFromCoords(dData)

					if dx and dy and dz then
						local distance = #(coords - vec3(dx,dy,dz))
						if distance <= 30.0 then
							timeDistance = 1

							DrawText3D(dx,dy,dz,"~g~H~w~   "..(cfg["deliveryText"] or "ENTREGAR"))

							if distance <= 1.0 and inSeconds <= 0 and IsControlJustPressed(1,38) then
								inSeconds = 3

								if cfg["deliveryVehicle"] ~= nil then
									local vehicle = GetLastDrivenVehicle()
									local vehHash = cfg["deliveryVehicle"]

									if IsVehicleModel(vehicle,vehHash) then
										if vSERVER.deliveryConsume(inService) then
											if inDelivery >= #cfg["deliveryCoords"] then
												inDelivery = 1
											else
												inDelivery = inDelivery + 1
											end

											local nx,ny,nz = getXYZFromCoords(cfg["deliveryCoords"][inDelivery])
											if nx and ny and nz then
												makeDeliveryMarked(nx,ny,nz)
											end
										end
									else
										TriggerEvent("Notify","importante","Precisa utilizar o veículo do <b>"..inService.."</b>.")
									end
								else
									if vSERVER.deliveryConsume(inService) then
										if inDelivery >= #cfg["deliveryCoords"] then
											inDelivery = 1
										else
											inDelivery = inDelivery + 1
										end
										
										local nx,ny,nz = getXYZFromCoords(cfg["deliveryCoords"][inDelivery])
										if nx and ny and nz then
											makeDeliveryMarked(nx,ny,nz)
										end
									end
								end
							end
						end
					end
				end
			end
		end

		Wait(timeDistance)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADSECONDS
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		if inSeconds > 0 then
			inSeconds = inSeconds - 1
		end

		Wait(1000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DRAWTEXT3D
-----------------------------------------------------------------------------------------------------------------------------------------
function DrawText3D(x,y,z,text)
	local onScreen,_x,_y = GetScreenCoordFromWorldCoord(x,y,z)

	if onScreen then
		BeginTextCommandDisplayText("STRING")
		AddTextComponentSubstringKeyboardDisplay(text)
		SetTextColour(255,255,255,150)
		SetTextScale(0.35,0.35)
		SetTextFont(4)
		SetTextCentre(1)
		EndTextCommandDisplayText(_x,_y)

		local width = string.len(text) / 160 * 0.45
		DrawRect(_x,_y + 0.0125,width,0.03,15,15,15,175)
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- MAKECOLLECTMARKED
-----------------------------------------------------------------------------------------------------------------------------------------
function makeCollectMarked(x,y,z)
	if DoesBlipExist(blipCollect) then
		RemoveBlip(blipCollect)
		blipCollect = nil
	end

	if inService then
		blipCollect = AddBlipForCoord(x,y,z)
		local isDrugRoute = inService == "DrogasRoute" or (dynamicRoutes[inService] and dynamicRoutes[inService].is_drug_route)
		
		if isDrugRoute then
			SetBlipSprite(blipCollect,51)
			SetBlipColour(blipCollect,5)
			SetBlipScale(blipCollect,0.5)
			SetBlipAsShortRange(blipCollect,false)
			
			BeginTextCommandSetBlipName("STRING")
			AddTextComponentString("Vender")
			EndTextCommandSetBlipName(blipCollect)
			
			SetBlipRouteColour(blipCollect,5)
		else
			SetBlipSprite(blipCollect,478)
			SetBlipColour(blipCollect,2)
			SetBlipScale(blipCollect,0.6)
			SetBlipAsShortRange(blipCollect,false)
			
			BeginTextCommandSetBlipName("STRING")
			AddTextComponentString("Coletar")
			EndTextCommandSetBlipName(blipCollect)
			
			SetBlipRouteColour(blipCollect,2)
		end
		
		SetBlipRoute(blipCollect,true)
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- MAKEDELIVERYMARKED
-----------------------------------------------------------------------------------------------------------------------------------------
function makeDeliveryMarked(x,y,z)
	if DoesBlipExist(blipDelivery) then
		RemoveBlip(blipDelivery)
		blipDelivery = nil
	end

	if inService then
		blipDelivery = AddBlipForCoord(x,y,z)
		SetBlipSprite(blipDelivery,479)
		SetBlipColour(blipDelivery,5)
		SetBlipScale(blipDelivery,0.9)

		SetBlipAsShortRange(blipDelivery,false)

		BeginTextCommandSetBlipName("STRING")
		AddTextComponentString("Entregar")
		EndTextCommandSetBlipName(blipDelivery)

		SetBlipRouteColour(blipDelivery,5)
		SetBlipRoute(blipDelivery,true)
	end
end

CreateThread(function()
    while true do
        wait = 999
        if inService then
            wait = 10
            if IsControlJustPressed(0, 168) then 
                TriggerServerEvent("routes:CancelRoute")
            end
        end
        Wait(wait)
    end
end)

RegisterNetEvent("routes:stopRouteClient")
AddEventHandler("routes:stopRouteClient", function()
    inService = false
    inCollect = 1
    inDelivery = 1
    currentSubRoute = nil

    if DoesBlipExist(blipCollect) then
        RemoveBlip(blipCollect)
        blipCollect = nil
    end

    if DoesBlipExist(blipDelivery) then
        RemoveBlip(blipDelivery)
        blipDelivery = nil
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- NUI CALLBACKS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("close", function(data, cb)
	SetNuiFocus(false, false)
	SetNuiFocusKeepInput(false)
	SetCursorLocation(0.5, 0.5)
	pendingDrugRouteName = nil
	cb("ok")
end)

RegisterNUICallback("requestParticipant", function(data, cb)
	local targetId = data.id
	local routeName = pendingDrugRouteName or "DrogasRoute"
	if targetId then
		local result = vSERVER.requestParticipant(targetId, routeName)
		if result then
			SendNUIMessage({
				action = "participantResponse",
				success = result.success,
				data = result
			})
		else
			SendNUIMessage({
				action = "participantResponse",
				success = false,
				data = {error = "Erro ao processar solicitação"}
			})
		end
	else
		SendNUIMessage({
			action = "participantResponse",
			success = false,
			data = {error = "ID inválido"}
		})
	end
	cb("ok")
end)

RegisterNUICallback("startRoute", function(data, cb)
	SetNuiFocus(false, false)
	SetNuiFocusKeepInput(false)
	SetCursorLocation(0.5, 0.5)

	local routeName = pendingDrugRouteName or "DrogasRoute"
	pendingDrugRouteName = nil
	
	if data.type == "individual" then
		if vSERVER.checkPermission(routeName) then
			inService = routeName
			
			local cfg = dynamicRoutes[routeName]
			if cfg then
				local collectCoords = getCollectCoords(cfg)
				if collectCoords and #collectCoords > 0 then
					inCollect = math.random(#collectCoords)
					local cx,cy,cz = getXYZFromCoords(collectCoords[inCollect])
					if cx and cy and cz then
						makeCollectMarked(cx,cy,cz)
					end
				end
			end
			
			TriggerEvent("Notify","sucess","Serviço iniciado.")
		end
	elseif data.type == "group" then
		local participantIds = {}
		for _, id in ipairs(data.participantIds) do
			table.insert(participantIds, tonumber(id))
		end
		
		if not vSERVER.startGroupRoute(participantIds, routeName) then
			TriggerEvent("Notify","negado","Erro ao iniciar rota em grupo.")
		end
	end
	
	cb("ok")
end)

RegisterNUICallback("removeParticipant", function(data, cb)
	local targetId = data.id
	if targetId then
		vSERVER.removeParticipant(targetId)
	end
	cb("ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- START GROUP ROUTE CLIENT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("routes:startGroupRouteClient")
AddEventHandler("routes:startGroupRouteClient", function(groupId, initialPoint, routeName)
	routeName = routeName or "DrogasRoute"
	inService = routeName
	inCollect = initialPoint
	
	local cfg = dynamicRoutes[routeName]
	local collectCoords = cfg and getCollectCoords(cfg)
	if collectCoords and collectCoords[inCollect] then
		local cx,cy,cz = getXYZFromCoords(collectCoords[inCollect])
		if cx and cy and cz then
			makeCollectMarked(cx,cy,cz)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SYNC GROUP ROUTE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("routes:syncGroupRoute")
AddEventHandler("routes:syncGroupRoute", function(groupId, currentPoint)
	local cfg = inService and dynamicRoutes[inService]
	local isDrugRoute = inService == "DrogasRoute" or (cfg and cfg.is_drug_route)
	if isDrugRoute then
		inCollect = currentPoint
		local collectCoords = cfg and getCollectCoords(cfg)
		if collectCoords and collectCoords[inCollect] then
			local cx,cy,cz = getXYZFromCoords(collectCoords[inCollect])
			if cx and cy and cz then
				makeCollectMarked(cx,cy,cz)
			end
		end
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- EVENTOS DE RECEBIMENTO DE CHUNKS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("routes:loadRouteChunk")
AddEventHandler("routes:loadRouteChunk", function(chunk, isLast)
    for name, data in pairs(chunk) do
        dynamicRoutes[name] = data
    end
    
    if isLast then
        local count = 0
        for _ in pairs(dynamicRoutes) do count = count + 1 end
        print("^2[ROUTES]^7 Carregados ^2" .. count .. "^7 rotas dinâmicas.")
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- EVENTOS DE ATUALIZAÇÃO
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("routes:updateRoute")
AddEventHandler("routes:updateRoute", function(routeData)
    if routeData and routeData.name then
        dynamicRoutes[routeData.name] = routeData
    end
end)

RegisterNetEvent("routes:deleteRoute")
AddEventHandler("routes:deleteRoute", function(routeName)
    dynamicRoutes[routeName] = nil
end)

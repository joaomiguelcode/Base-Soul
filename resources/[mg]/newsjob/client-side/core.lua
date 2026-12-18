local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

News = {}
Tunnel.bindInterface("newsjob",News)
vSERVER = Tunnel.getInterface("newsjob")

local inService = false
local deliveryBlips = {}
local nextCheck = 0
local warnCooldown = 0
local hiddenMarkers = {}
local labelStart = "Iniciar servico"
local labelStop = "Finalizar servico"
local marker = {
	type = 1,
	scale = 1.1,
	r = 120,
	g = 210,
	b = 255,
	a = 180
}
local markerDrawDistance = 35.0

local function getCoordsFromCam(distance,coords)
	local rotation = GetGameplayCamRot()
	local adjusted = vec3((math.pi / 180) * rotation.x,(math.pi / 180) * rotation.y,(math.pi / 180) * rotation.z)
	local direction = vec3(-math.sin(adjusted.z) * math.abs(math.cos(adjusted.x)),math.cos(adjusted.z) * math.abs(math.cos(adjusted.x)),math.sin(adjusted.x))
	return vec3(coords.x + direction.x * distance, coords.y + direction.y * distance, coords.z + direction.z * distance)
end

local function rayCastGamePlayCamera(distance)
	local ped = PlayerPedId()
	local cam = GetGameplayCamCoord()
	local cam2 = getCoordsFromCam(distance,cam)
	local handle = StartExpensiveSynchronousShapeTestLosProbe(cam,cam2,-1,ped,4)
	local _,hit,coords = GetShapeTestResult(handle)
	return hit,coords
end

local function toVec3(coords)
	if type(coords) == "vector4" then
		return vec3(coords.x,coords.y,coords.z)
	end
	if type(coords) == "vector3" then
		return coords
	end
	if type(coords) == "table" then
		return vec3(coords[1],coords[2],coords[3])
	end
	return vec3(0.0,0.0,0.0)
end

local function isOnBike(ped)
	local vehicle = GetVehiclePedIsIn(ped,false)
	if vehicle ~= 0 then
		if GetVehicleClass(vehicle) == 13 then
			return true
		end

		return GetEntityModel(vehicle) == GetHashKey("faggio")
	end
	return false
end

local function getNearestDistance(coords)
	local nearest = nil
	for i = 1, #Config.DeliveryPoints do
		local target = toVec3(Config.DeliveryPoints[i])
		local distance = #(coords - target)
		if not nearest or distance < nearest then
			nearest = distance
		end
	end
	return nearest or -1.0
end

local function updateLabel()
	local label = inService and labelStop or labelStart
	exports["target"]:LabelText(Config.TargetZone,label)
end

local function clearBlips()
	for _, blip in pairs(deliveryBlips) do
		if DoesBlipExist(blip) then
			RemoveBlip(blip)
		end
	end
	deliveryBlips = {}
end

local function setDeliveryBlips()
	clearBlips()
	for i = 1, #Config.DeliveryPoints do
		local coords = toVec3(Config.DeliveryPoints[i])
		local blip = AddBlipForCoord(coords.x,coords.y,coords.z)
		SetBlipSprite(blip,468)
		SetBlipColour(blip,3)
		SetBlipScale(blip,0.6)
		SetBlipAsShortRange(blip,true)
		BeginTextCommandSetBlipName("STRING")
		AddTextComponentString("Entrega")
		EndTextCommandSetBlipName(blip)
		deliveryBlips[i] = blip
	end
end

CreateThread(function()
	exports["target"]:AddCircleZone(Config.TargetZone,Config.Start.coords,Config.Start.radius,{
		name = Config.TargetZone,
		heading = 0.0
	},{
		Distance = Config.Start.distance,
		options = {
			{
					label = labelStart,
				event = "newsjob:Toggle",
				tunnel = "client"
			}
		}
	})
end)

RegisterNetEvent("newsjob:Toggle")
AddEventHandler("newsjob:Toggle",function()
	if inService then
		vSERVER.finishService()
	else
		vSERVER.startService()
	end
end)

-- RegisterCommand("newsjobtest",function()
-- 	vSERVER.startService()
-- end)


RegisterNetEvent("newsjob:start")
AddEventHandler("newsjob:start",function()
	inService = true
	hiddenMarkers = {}
	updateLabel()
	setDeliveryBlips()
	TriggerEvent("Notify","sucesso","Servico iniciado.",5000)
end)

RegisterNetEvent("newsjob:delivered")
AddEventHandler("newsjob:delivered",function(payment,pointIndex)
	if payment and payment > 0 then
		TriggerEvent("Notify","sucesso","Entrega concluida. Recebeu $"..payment..".",5000)
	else
		TriggerEvent("Notify","sucesso","Entrega concluida.",5000)
	end
	if pointIndex then
		hiddenMarkers[pointIndex] = true
		local blip = deliveryBlips[pointIndex]
		if blip and DoesBlipExist(blip) then
			RemoveBlip(blip)
			deliveryBlips[pointIndex] = nil
		end
	end
end)

RegisterNetEvent("newsjob:stop")
AddEventHandler("newsjob:stop",function()
	inService = false
	hiddenMarkers = {}
	clearBlips()
	updateLabel()
	TriggerEvent("Notify","importante","Servico finalizado.",5000)
end)

CreateThread(function()
	while true do
		local timeDistance = 999
		if inService and #Config.DeliveryPoints > 0 then
			local ped = PlayerPedId()
			local coords = GetEntityCoords(ped)
			for i = 1, #Config.DeliveryPoints do
				local target = toVec3(Config.DeliveryPoints[i])
				local distance = #(coords - target)
				if distance <= markerDrawDistance then
					if not hiddenMarkers[i] then
					timeDistance = 1
					DrawMarker(marker.type,target.x,target.y,target.z - 0.95,0,0,0,0,0,0,marker.scale,marker.scale,0.7,marker.r,marker.g,marker.b,marker.a,false,false,2,false,nil,nil,false)
					end
				end
			end
		end
		Wait(timeDistance)
	end
end)

CreateThread(function()
	while true do
		local timeDistance = 999
		if inService and #Config.DeliveryPoints > 0 then
			timeDistance = 1
			local ped = PlayerPedId()
			if IsControlJustPressed(0,24) then
				local weapon = GetSelectedPedWeapon(ped)
				if weapon == GetHashKey(Config.WeaponItem) then
					local hit,impact = rayCastGamePlayCamera(25.0)
					-- print("[newsjob] Arremesso detectado.")
					if hit then
						if isOnBike(ped) then
							local now = GetGameTimer()
							if now >= nextCheck then
								nextCheck = now + Config.DeliverCooldown
								local nearest = getNearestDistance(impact)
								-- print("[newsjob] Impacto detectado. Distancia: "..nearest)
								vSERVER.completeDelivery({ impact.x,impact.y,impact.z },true)
							end
						else
							local now = GetGameTimer()
							if now >= warnCooldown then
								warnCooldown = now + 1500
								TriggerEvent("Notify","negado","Precisa estar de bicicleta.",3000)
							end
						end
					else
						print("[newsjob] Impacto nao detectado.")
					end
				end
			end
		end
		Wait(timeDistance)
	end
end)

AddEventHandler("onResourceStop",function(resource)
	if resource == GetCurrentResourceName() then
		clearBlips()
	end
end)

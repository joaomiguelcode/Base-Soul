local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

News = {}
Tunnel.bindInterface("newsjob",News)

local Active = {}
local deliverDelayMs = 800

local function toVec3(coords)
	if type(coords) == "vector4" then
		return vector3(coords.x,coords.y,coords.z)
	end
	if type(coords) == "vector3" then
		return coords
	end
	if type(coords) == "table" then
		return vector3(coords[1],coords[2],coords[3])
	end
	return vector3(0.0,0.0,0.0)
end

local function hasPermission(Passport)
	if not Config.Permission or Config.Permission == "" then
		return true
	end
	return vRP.HasPermission(Passport,Config.Permission)
end

local function canCarry(Passport,item,amount)
	local weight = itemWeight(item) * amount
	return (vRP.InventoryWeight(Passport) + weight) <= vRP.GetWeight(Passport)
end

local function giveItem(Passport,item,amount)
	if amount <= 0 then
		return true
	end
	if not canCarry(Passport,item,amount) then
		return false
	end
	vRP._GenerateItem(Passport,item,amount,true)
	return true
end

local function getNearestPoint(coords)
	local nearest = nil
	local nearestDistance = nil
	local nearestIndex = nil
	for i = 1, #Config.DeliveryPoints do
		local point = toVec3(Config.DeliveryPoints[i])
		local distance = #(coords - point)
		if not nearestDistance or distance < nearestDistance then
			nearestDistance = distance
			nearest = point
			nearestIndex = i
		end
	end
	return nearest, nearestDistance, nearestIndex
end

function News.startService()
	local source = source
	local Passport = vRP.Passport(source)
	if not Passport or Active[Passport] then
		return false
	end
	-- if not hasPermission(Passport) then
	-- 	TriggerClientEvent("Notify",source,"negado","Sem permissao.",5000)
	-- 	return false
	-- end
	if Config.NewspaperStart > 0 then
		if not giveItem(Passport,Config.WeaponItem,Config.NewspaperStart) then
			TriggerClientEvent("Notify",source,"negado","Mochila cheia.",5000)
			return false
		end
	end
	if #Config.DeliveryPoints <= 0 then
		TriggerClientEvent("Notify",source,"negado","Pontos de entrega indisponiveis.",5000)
		return false
	end
	Active[Passport] = { cooldown = 0, deliveredPoints = {} }
	TriggerClientEvent("newsjob:start",source)
	return true
end

function News.finishService()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and Active[Passport] then
		Active[Passport] = nil
		TriggerClientEvent("newsjob:stop",source)
		return true
	end
	return false
end

function News.completeDelivery(impact,isBike)
	local source = source
	local Passport = vRP.Passport(source)
	local data = Passport and Active[Passport]
	if not data then
		return false
	end
	local now = os.time()
	if data.cooldown and data.cooldown > now then
		return false
	end
	data.cooldown = now + 2
	if type(impact) ~= "table" or not impact[1] or not impact[2] or not impact[3] then
		return false
	end
	local impactCoords = vector3(impact[1],impact[2],impact[3])
	local target, impactDistance, targetIndex = getNearestPoint(impactCoords)
	if not target or impactDistance > (Config.MarkerHitRadius + 0.5) then
		return false
	end
	if not data.deliveredPoints then
		data.deliveredPoints = {}
	end
	if targetIndex and data.deliveredPoints[targetIndex] then
		return false
	end
	local ped = GetPlayerPed(source)
	if ped == 0 then
		return false
	end
	local coords = GetEntityCoords(ped)
	if #(coords - target) > Config.DeliveryConfirmDistance then
		return false
	end
	if not isBike then
		return false
	end
	if targetIndex then
		data.deliveredPoints[targetIndex] = true
	end
	local payment = math.random(Config.Payment.min,Config.Payment.max)
	SetTimeout(deliverDelayMs,function()
		if payment > 0 then
			if not giveItem(Passport,Config.Payment.item,payment) then
				TriggerClientEvent("Notify",source,"negado","Mochila cheia.",5000)
				return
			end
		end
		if Config.NewspaperPerDelivery > 0 then
			if not giveItem(Passport,Config.WeaponItem,Config.NewspaperPerDelivery) then
				TriggerClientEvent("Notify",source,"negado","Mochila cheia.",5000)
				return
			end
		end
		TriggerClientEvent("newsjob:delivered",source,payment,targetIndex)
	end)
	return true
end

AddEventHandler("playerDropped",function()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and Active[Passport] then
		Active[Passport] = nil
	end
end)

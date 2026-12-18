-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRPC = Tunnel.getInterface("vRP") 
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Hypex = {}
Tunnel.bindInterface("routes",Hypex)
vCLIENT = Tunnel.getInterface("routes")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local collectAmount = {}
local deliveryAmount = {}
local inBuffado = {}

exports("AddBuff", function(Passport, Amount)
	if not inBuffado[Passport] then
		inBuffado[Passport] = 0
	end

	inBuffado[Passport] = inBuffado[Passport] + Amount
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONFIGURAÇÕES PADRÃO (HARDCODED)
-----------------------------------------------------------------------------------------------------------------------------------------
local DEFAULT_CONFIG = {
	upgradeStress = 0,
	routeCollect = true,
	usingVehicle = false,
	collectText = "COLETAR",
	collectButtonDistance = 1,
	collectShowDistance = 50,
	collectDuration = 5000,
	collectAnim = { false, "amb@prop_human_parking_meter@female@idle_a", "idle_a_female", true },
}

-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNÇÃO PARA BUSCAR CONFIGURAÇÃO DA ROTA 
-----------------------------------------------------------------------------------------------------------------------------------------
local function getRouteConfig(serviceName)
	if routeCache and routeCache[serviceName] then
		local route = routeCache[serviceName]
		
		local config = {}
		for k, v in pairs(DEFAULT_CONFIG) do
			config[k] = v
		end
		
		config.coords = route.coords
		config.perm = route.perm
		config.level = route.level
		config.id_permission = (route.id_permission ~= nil and route.id_permission ~= "") and route.id_permission or "[]"
		config.is_drug_route = route.is_drug_route or false
		config.collectConsume = {
			min = route.collect_min,
			max = route.collect_max,
		}
		
		local deliveryItem = route.delivery_item
		if type(deliveryItem) == "string" then
			local ok, decoded = pcall(json.decode, deliveryItem)
			if ok and decoded then
				config.deliveryItem = decoded
			else
				config.deliveryItem = deliveryItem
			end
		else
			config.deliveryItem = deliveryItem
		end
		
		if routeTemplates then
			if routeTemplates.subRoutes then
				config.subRoutes = routeTemplates.subRoutes
			end
			if routeTemplates.subRouteNames then
				config.subRouteNames = routeTemplates.subRouteNames
			end
		end
		
		return config
	end
	
	return nil
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNCTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
function selectItemByChance(itemsArray)
	local totalChance = 0
	
	for _, itemData in pairs(itemsArray) do
		totalChance = totalChance + (itemData.chance or 0)
	end
	
	local randomValue = math.random(totalChance)
	local currentChance = 0
	
	for _, itemData in pairs(itemsArray) do
		currentChance = currentChance + (itemData.chance or 0)
		if randomValue <= currentChance then
			return itemData.item
		end
	end
	
	return itemsArray[1].item
end

function getItemConfig(itemsArray, selectedItem)
	for _, itemData in pairs(itemsArray) do
		if itemData.item == selectedItem then
			return itemData
		end
	end
	return {}
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- COLLECTCONSUME
-----------------------------------------------------------------------------------------------------------------------------------------
function Hypex.collectConsume(serviceName)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		local routeConfig = getRouteConfig(serviceName)
		if not routeConfig then
			TriggerClientEvent("Notify", source, "negado", "Rota não encontrada.", 5000)
			return false
		end
		
		local deliveryItem = routeConfig["deliveryItem"] or routeConfig.deliveryItem
		local collectConsume = routeConfig["collectConsume"] or routeConfig.collectConsume or { min = 25, max = 30 }
		local itemsToGive = {}

		if type(deliveryItem) == "string" then
			table.insert(itemsToGive, {
				item = deliveryItem,
				amount = math.random(collectConsume["min"] or collectConsume.min, collectConsume["max"] or collectConsume.max)
			})
		elseif type(deliveryItem) == "table" then
			if deliveryItem[1] and type(deliveryItem[1]) == "table" and deliveryItem[1].item then
				local selectedItem = selectItemByChance(deliveryItem)
				local itemConfig = getItemConfig(deliveryItem, selectedItem)
				local collectAmt = 0
				
				if itemConfig.min and itemConfig.max then
					collectAmt = math.random(itemConfig.min, itemConfig.max)
				else
					collectAmt = math.random(collectConsume["min"] or collectConsume.min, collectConsume["max"] or collectConsume.max)
				end
				
				table.insert(itemsToGive, {
					item = selectedItem,
					amount = collectAmt
				})
			else
				for _, item in pairs(deliveryItem) do
					table.insert(itemsToGive, {
						item = item,
						amount = math.random(collectConsume["min"] or collectConsume.min, collectConsume["max"] or collectConsume.max)
					})
				end
			end
		end

		local totalWeight = 0
		for _, itemData in pairs(itemsToGive) do
			totalWeight = totalWeight + (itemWeight(itemData.item) * itemData.amount)
		end

		if (vRP.InventoryWeight(Passport) + totalWeight) <= vRP.GetWeight(Passport) then
			for _, itemData in pairs(itemsToGive) do
				vRP._GenerateItem(Passport, itemData.item, itemData.amount, true)
				if GetResourceState('snt-policetests') == 'started' then
					exports['snt-policetests']:setCharacterResidueTime(Passport,itemData.item)
				end
			end

			if serviceName == "Clubinho" and math.random(100) <= 10 then
				vRP._GiveItem(Passport, "estrelinha", 1)
				TriggerClientEvent("Notify", source, "success", "Você encontrou uma Estrelinha!", 5000)
			end

			return true
		else
			TriggerClientEvent("Notify", source, "negado", "Mochila cheia.", 5000)
		end
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DELIVERYCONSUME
-----------------------------------------------------------------------------------------------------------------------------------------
local Drugs = {
	"lsd",
	"key",
	"meth",
	"lean",
	"joint",
	"lanca",
	"heroin",
	"cocaine",
	"amanita",
	"baseadohax"
}

local Drugs2 = {
	"taurina",
	"kimera"
} 

function Hypex.deliveryConsume(serviceName)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if serviceName == "DrogasRoute" then
			return Hypex.deliveryConsumeDrugs(serviceName)
		end

		local routeConfig = getRouteConfig(serviceName)
		if not routeConfig then
			TriggerClientEvent("Notify", source, "negado", "Rota não encontrada.", 5000)
			return false
		end

		if routeConfig.is_drug_route then
			return Hypex.deliveryConsumeDrugs(serviceName)
		end

		local Chance = math.random(100)
		local ChanceDetect = 35

		if inBuffado and inBuffado[Passport] then
			ChanceDetect = 20

			inBuffado[Passport] = inBuffado[Passport] - 1
			if inBuffado[Passport] <= 0 then
				inBuffado[Passport] = nil
			end
		end

		if Chance <= ChanceDetect then
			local Coords = vRP.GetEntityCoords(source)
			local Service = vRP.NumPermission("Police", nil, true)
			for Passports,Sources in pairs(Service) do
				async(function()
					vRPC._PlaySound(Sources,"ATM_WINDOW","HUD_FRONTEND_DEFAULT_SOUNDSET")
					TriggerClientEvent("NotifyPush",Sources,{ code = 20,title = "Venda de Drogas",x = Coords["x"],y = Coords["y"],z = Coords["z"],criminal = "Denúncia anônima",color = 16 })
				end)
			end
		end

		if serviceName ~= "kimeraRoute" then
			for _,Item in pairs(Drugs) do
				local Amount = math.random(3,4)
				local deliveryPayment = routeConfig.deliveryPayment or { min = 1300, max = 1650 }
				local NormalValue = math.random(deliveryPayment["min"] or deliveryPayment.min, deliveryPayment["max"] or deliveryPayment.max)

				deliveryAmount[Passport] = Amount * NormalValue

				-- bonus
				local BonusMoney = 0
				if inBuffado and inBuffado[Passport] then
					BonusMoney = parseInt(deliveryAmount[Passport] * 0.1)
				end

				if vRP.TakeItem(Passport,Item,Amount) then
					vRP._GenerateItem(Passport,"dollars2",(deliveryAmount[Passport] + BonusMoney),true)
					if GetResourceState('snt-policetests') == 'started' then
						exports['snt-policetests']:setCharacterResidueTime(Passport,Item)
					end
					deliveryAmount[Passport] = nil
				end
			end

			return true
		else
			for _,Item in pairs(Drugs2) do
				local Amount = math.random(3,4)
				local NormalValue = math.random(14500,15000)

				deliveryAmount[Passport] = Amount * NormalValue

				if vRP.TakeItem(Passport,Item,Amount) then
					vRP._GenerateItem(Passport,"dollars2",deliveryAmount[Passport],true)
					if GetResourceState('snt-policetests') == 'started' then
						exports['snt-policetests']:setCharacterResidueTime(Passport,Item)
					end
					deliveryAmount[Passport] = nil
				end
			end

			return true
		end
	end

	return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- FINISH ROUTE
-----------------------------------------------------------------------------------------------------------------------------------------
function Hypex.finishRoute()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		collectAmount[Passport] = nil
		deliveryAmount[Passport] = nil		
		Hypex.leaveGroup()
		
		return true
	end
	return false
end

RegisterServerEvent("routes:CancelRoute")
AddEventHandler("routes:CancelRoute", function()
    local source = source
    local Passport = vRP.Passport(source)
    if Passport then
        collectAmount[Passport] = nil
        deliveryAmount[Passport] = nil
        
        TriggerClientEvent("Notify", source, "important", "Rota finalizada com sucesso.")
        
        TriggerClientEvent("routes:stopRouteClient", source)
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- HELPER: ACESSAR ROTA POR ID 
-----------------------------------------------------------------------------------------------------------------------------------------
local function RouteHasIdPermission(idPermissionRaw, passport)
	if not idPermissionRaw or idPermissionRaw == "" then return false end
	local ok, arr = pcall(json.decode, idPermissionRaw)
	if ok and type(arr) == "table" then
		local ps = tostring(passport)
		for _, v in ipairs(arr) do
			if tostring(v) == ps then return true end
		end
		return false
	end
	local ps = tostring(passport)
	for s in string.gmatch(idPermissionRaw, "[^,]+") do
		if tostring(s):gsub("^%s+", ""):gsub("%s+$", "") == ps then return true end
	end
	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKPERMISSION
-----------------------------------------------------------------------------------------------------------------------------------------
function Hypex.checkPermission(serviceName)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		local playerBucket = GetPlayerRoutingBucket(source)
		if playerBucket ~= 0 then
			TriggerClientEvent("Notify", source, "negado", "Você não pode iniciar rotas enquanto estiver em uma dimensão diferente.", 5000)
			return false
		end

		local routeConfig = getRouteConfig(serviceName)
		if not routeConfig then
			TriggerClientEvent("Notify", source, "negado", "Rota não encontrada.", 5000)
			return false
		end

		local perm = routeConfig["perm"] or routeConfig.perm
		if perm == nil or perm == "" then
			return true
		end

		local allowedByLevel = vRP.HasGroup(Passport, perm, routeConfig["level"] or routeConfig.level or 1)
		local allowedById = RouteHasIdPermission(routeConfig["id_permission"] or routeConfig.id_permission, Passport)
		if allowedByLevel or allowedById then
			return true
		end
	end

	return false
end

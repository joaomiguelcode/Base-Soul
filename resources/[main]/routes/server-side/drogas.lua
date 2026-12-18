-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRPC = Tunnel.getInterface("vRP") 
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local DrugsRoute = {
	"ice",
	"rebite",
	"k9",
	"metanol",
	"ritalina"
}

-----------------------------------------------------------------------------------------------------------------------------------------
-- HELPER
-----------------------------------------------------------------------------------------------------------------------------------------
local function getDrugItemsForRoute(routeName)
	if routeCache and routeCache[routeName] and routeCache[routeName].drug_items then
		local raw = routeCache[routeName].drug_items
		if type(raw) == "string" and raw ~= "" and raw ~= "[]" then
			local ok, decoded = pcall(json.decode, raw)
			if ok and type(decoded) == "table" and #decoded > 0 then
				return decoded
			end
		elseif type(raw) == "table" and #raw > 0 then
			return raw
		end
	end
	return DrugsRoute
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- HELPER
-----------------------------------------------------------------------------------------------------------------------------------------
local function getCollectCoordsCount(routeName)
	if routeCache and routeCache[routeName] and routeTemplates and routeTemplates.subRoutes then
		local subRoutes = routeCache[routeName].sub_routes or { "geral" }
		for _, key in ipairs(subRoutes) do
			if routeTemplates.subRoutes[key] then
				return #routeTemplates.subRoutes[key]
			end
		end
	end
	return 34
end

local RouteGroups = {}
local PlayerGroups = {}
local GroupIdCounter = 0
local PendingRequests = {}
local RequestIdCounter = 0
local REQUEST_TIMEOUT = 15
local RequestCooldowns = {}
local REQUEST_COOLDOWN = 5 -- 5 segundos 
-----------------------------------------------------------------------------------------------------------------------------------------
-- LOG DISCORD
-----------------------------------------------------------------------------------------------------------------------------------------
local function SendDrugSaleLog(Passport, Coords, soldItems, totalPayment)
	local Identity = vRP.Identity(Passport)
	local playerName = "Desconhecido"
	
	if Identity then
		playerName = (Identity.name or "") .. " " .. (Identity.name2 or "")
		playerName = playerName:gsub("^%s+", ""):gsub("%s+$", "")
		if playerName == "" then
			playerName = "Desconhecido"
		end
	end
	
	local coordsText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)
	local itemsText = table.concat(soldItems, ", ")
	
	local message = string.format(
		"**ID:** %s\n**Nome:** %s\n**Coordenadas:** %s\n**Drogas Vendidas:** %s\n**Valor Recebido:** $%s",
		Passport,
		playerName,
		coordsText,
		itemsText,
		totalPayment
	)
	
	exports["vrp"]:Embed("DrogasRoute", message)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKHASDRUGS
-----------------------------------------------------------------------------------------------------------------------------------------
function Hypex.checkHasDrugs(routeName)
	local source = source
	local Passport = vRP.Passport(source)
	
	if Passport then
		local drugList = getDrugItemsForRoute(routeName or "DrogasRoute")
		for _, drugItem in pairs(drugList) do
			local itemAmount = vRP.ItemAmount(Passport, drugItem)
			if itemAmount and itemAmount > 0 then
				return 1
			end
		end
		return 0
	else
		return 0
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DELIVERYCONSUMEDRUGS
-----------------------------------------------------------------------------------------------------------------------------------------
function Hypex.deliveryConsumeDrugs(serviceName)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		local fullConfig = GetRouteConfig and GetRouteConfig(serviceName)
		local deliveryPayment = { min = 1200, max = 1400 }
		if fullConfig and fullConfig.deliveryPayment then
			deliveryPayment = fullConfig.deliveryPayment
		end

		local Chance = math.random(100)
		if Chance <= 50 then
			local Coords = vRP.GetEntityCoords(source)
			local Service = vRP.NumPermission("Police", nil, true)
			for Passports,Sources in pairs(Service) do
				async(function()
					vRPC._PlaySound(Sources,"ATM_WINDOW","HUD_FRONTEND_DEFAULT_SOUNDSET")
					TriggerClientEvent("NotifyPush",Sources,{ code = 20,title = "Venda de Drogas",x = Coords["x"],y = Coords["y"],z = Coords["z"],criminal = "Denúncia anônima",color = 16 })
				end)
			end
		end

		local drugList = getDrugItemsForRoute(serviceName)
		local availableDrugs = {}
		for _, drugItem in pairs(drugList) do
			local itemAmount = vRP.ItemAmount(Passport, drugItem)
			if itemAmount and itemAmount > 0 then
				table.insert(availableDrugs, {
					item = drugItem,
					amount = itemAmount
				})
			end
		end

		if #availableDrugs == 0 then
			TriggerClientEvent("Notify", source, "negado", "Você não possui drogas para vender.", 5000)
			return false
		end

		local function advanceGroupPoint()
			if PlayerGroups[Passport] then
				local groupId = PlayerGroups[Passport]
				if RouteGroups[groupId] then
					local group = RouteGroups[groupId]
					local totalPoints = getCollectCoordsCount(serviceName)
					if group.currentPoint >= totalPoints then
						group.currentPoint = 1
					else
						group.currentPoint = group.currentPoint + 1
					end
					for _, memberPassport in ipairs(group.members) do
						local memberSource = vRP.Source(memberPassport)
						if memberSource then
							TriggerClientEvent("routes:syncGroupRoute", memberSource, groupId, group.currentPoint)
						end
					end
				end
			end
		end

		if #availableDrugs == #drugList then
			local totalPayment = 0
			local soldItems = {}
			local sellAmount = math.random(2, 3)
			local minAmount = math.huge
			for _, drug in pairs(availableDrugs) do
				if drug.amount < minAmount then
					minAmount = drug.amount
				end
			end
			if sellAmount > minAmount then
				sellAmount = minAmount
			end

			for _, drug in pairs(availableDrugs) do
				local paymentPerUnit = math.random(deliveryPayment.min, deliveryPayment.max)
				local drugPayment = sellAmount * paymentPerUnit
				if vRP.TakeItem(Passport, drug.item, sellAmount) then
					totalPayment = totalPayment + drugPayment
					table.insert(soldItems, sellAmount.."x "..drug.item)
					if GetResourceState('snt-policetests') == 'started' then
						exports['snt-policetests']:setCharacterResidueTime(Passport, drug.item)
					end
				end
			end

			if totalPayment > 0 then
				vRP._GenerateItem(Passport, "dollars2", totalPayment, true)
				local itemsList = table.concat(soldItems, ", ")
				TriggerClientEvent("Notify", source, "sucess", "Você vendeu "..itemsList.." por $"..totalPayment..".", 5000)
				local Coords = vRP.GetEntityCoords(source)
				SendDrugSaleLog(Passport, Coords, soldItems, totalPayment)
				advanceGroupPoint()
				return true
			else
				TriggerClientEvent("Notify", source, "negado", "Erro ao processar a venda.", 5000)
				return false
			end
		else
			local selectedDrug = availableDrugs[math.random(#availableDrugs)]
			local sellAmount = math.random(2, 3)
			if sellAmount > selectedDrug.amount then
				sellAmount = selectedDrug.amount
			end

			local paymentPerUnit = math.random(deliveryPayment.min, deliveryPayment.max)
			local totalPayment = sellAmount * paymentPerUnit

			if vRP.TakeItem(Passport, selectedDrug.item, sellAmount) then
				vRP._GenerateItem(Passport, "dollars2", totalPayment, true)
				if GetResourceState('snt-policetests') == 'started' then
					exports['snt-policetests']:setCharacterResidueTime(Passport, selectedDrug.item)
				end
				TriggerClientEvent("Notify", source, "sucess", "Você vendeu "..sellAmount.."x "..selectedDrug.item.." por $"..totalPayment..".", 5000)
				local Coords = vRP.GetEntityCoords(source)
				SendDrugSaleLog(Passport, Coords, {sellAmount.."x "..selectedDrug.item}, totalPayment)
				advanceGroupPoint()
				return true
			else
				TriggerClientEvent("Notify", source, "negado", "Erro ao processar a venda.", 5000)
				return false
			end
		end
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- REQUESTPARTICIPANT
-----------------------------------------------------------------------------------------------------------------------------------------
function Hypex.requestParticipant(targetId, routeName)
	local source = source
	local leaderPassport = vRP.Passport(source)
	
	if not leaderPassport then
		TriggerClientEvent("Notify", source, "negado", "Erro ao identificar jogador.", 5000)
		return {success = false, error = "Erro ao identificar jogador"}
	end
	
	if not targetId or targetId == 0 then
		TriggerClientEvent("Notify", source, "negado", "ID inválido.", 5000)
		return {success = false, error = "ID inválido"}
	end
	
	local targetSource = vRP.Source(targetId)
	if not targetSource then
		TriggerClientEvent("Notify", source, "negado", "Passaporte não encontrado ou offline.", 5000)
		return {success = false, error = "Jogador não encontrado ou offline"}
	end
	
	local targetPassport = vRP.Passport(targetSource)
	if not targetPassport then
		TriggerClientEvent("Notify", source, "negado", "Erro ao identificar jogador alvo.", 5000)
		return {success = false, error = "Erro ao identificar jogador alvo"}
	end
	
	if targetPassport == leaderPassport then
		TriggerClientEvent("Notify", source, "negado", "Você não pode adicionar a si mesmo.", 5000)
		return {success = false, error = "Você não pode adicionar a si mesmo"}
	end
	
	local leaderCoords = vRP.GetEntityCoords(source)
	local targetCoords = vRP.GetEntityCoords(targetSource)
	local distance = #(leaderCoords - targetCoords)
	
	if distance > 10.0 then
		TriggerClientEvent("Notify", source, "negado", "A pessoa está muito distante, você precisa estar próximo dela.", 5000)
		return {success = false, error = "Jogador muito distante (máximo 10 metros)"}
	end

	local currentTime = os.time()
	if RequestCooldowns[leaderPassport] then
		local timeSinceLastRequest = currentTime - RequestCooldowns[leaderPassport]
		if timeSinceLastRequest < REQUEST_COOLDOWN then
			local timeRemaining = REQUEST_COOLDOWN - timeSinceLastRequest
			TriggerClientEvent("Notify", source, "negado", "Aguarde " .. timeRemaining .. " segundos para enviar outra solicitação.", 5000)
			return {success = false, error = "Cooldown ativo"}
		end
	end
	
	RequestCooldowns[leaderPassport] = currentTime
	
	local leaderIdentity = vRP.Identity(leaderPassport)
	local leaderName = leaderIdentity and leaderIdentity.name or "Desconhecido"
	
	RequestIdCounter = RequestIdCounter + 1
	local requestId = RequestIdCounter
	local timestamp = os.time()
	
	PendingRequests[requestId] = {
		leaderSource = source,
		leaderPassport = leaderPassport,
		targetSource = targetSource,
		targetPassport = targetPassport,
		timestamp = timestamp,
		requestId = requestId
	}
	
	TriggerClientEvent("Notify", source, "sucess", "Solicitação enviada para ID " .. targetId .. ".", 5000)
	
	local message = leaderName .. " deseja adicionar você à rota de drogas. Aceitar?"
	
	local success, accepted = pcall(function()
		return vRP.Request(targetSource, message)
	end)
	
	PendingRequests[requestId] = nil
	
	if not success or not accepted then
		if not success then
			TriggerClientEvent("Notify", source, "negado", "Erro ao enviar solicitação.", 5000)
			return {success = false, error = "Erro ao enviar solicitação"}
		else
			TriggerClientEvent("Notify", source, "negado", "Solicitação recusada.", 5000)
			return {success = false, error = "Solicitação recusada"}
		end
	end
			
	local currentLeaderSource = vRP.Source(leaderPassport)
	if not currentLeaderSource or currentLeaderSource ~= source then
		TriggerClientEvent("Notify", targetSource, "negado", "O líder desconectou ou não está mais disponível.", 5000)
		TriggerClientEvent("Notify", source, "negado", "Você desconectou durante a solicitação.", 5000)
		return {success = false, error = "Líder desconectou"}
	end
	
	local drugList = getDrugItemsForRoute(routeName or "DrogasRoute")
	local hasDrugs = false
	for _, drugItem in pairs(drugList) do
		local itemAmount = vRP.ItemAmount(targetPassport, drugItem)
		if itemAmount and itemAmount > 0 then
			hasDrugs = true
			break
		end
	end
	
	if not hasDrugs then
		TriggerClientEvent("Notify", targetSource, "negado", "Você não possui drogas para participar da rota.", 5000)
		return {success = false, error = "Jogador não possui drogas"}
	end
	
	local targetIdentity = vRP.Identity(targetPassport)
	local targetName = targetIdentity and targetIdentity.name or "Desconhecido"
	
	TriggerClientEvent("Notify", targetSource, "sucess", "Você foi adicionado à rota de drogas.", 5000)
	
	return {
		success = true,
		id = targetId,
		name = targetName
	}
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- REMOVEPARTICIPANT
-----------------------------------------------------------------------------------------------------------------------------------------
function Hypex.removeParticipant(targetId)
	local source = source
	local leaderPassport = vRP.Passport(source)
	
	if not leaderPassport then
		return
	end
	
	local targetSource = vRP.Source(targetId)
	if targetSource then
		local targetPassport = vRP.Passport(targetSource)
		if targetPassport then
			local targetIdentity = vRP.Identity(targetPassport)
			local targetName = targetIdentity and targetIdentity.name or "Desconhecido"
			
			TriggerClientEvent("Notify", source, "sucess", "Você removeu " .. targetName .. " (ID: " .. targetId .. ") da lista de participantes.", 5000)
			
			TriggerClientEvent("Notify", targetSource, "negado", "Você foi removido da lista de participantes da rota de drogas.", 5000)
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- STARTGROUPROUTE
-----------------------------------------------------------------------------------------------------------------------------------------
function Hypex.startGroupRoute(participantIds, routeName)
	local source = source
	routeName = routeName or "DrogasRoute"
	local leaderPassport = vRP.Passport(source)
	if not leaderPassport then
		TriggerClientEvent("Notify", source, "negado", "Erro ao identificar jogador.", 5000)
		return false
	end
	
	local playerBucket = GetPlayerRoutingBucket(source)
	if playerBucket ~= 0 then
		TriggerClientEvent("Notify", source, "negado", "Você não pode iniciar rotas enquanto estiver em uma dimensão diferente.", 5000)
		return false
	end
	
	if not participantIds or #participantIds == 0 then
		TriggerClientEvent("Notify", source, "negado", "Adicione pelo menos um participante antes de iniciar a rota.", 5000)
		return false
	end
	
	local drugList = getDrugItemsForRoute(routeName)
	
	local leaderHasDrugs = false
	for _, drugItem in pairs(drugList) do
		if vRP.ItemAmount(leaderPassport, drugItem) > 0 then
			leaderHasDrugs = true
			break
		end
	end
	if not leaderHasDrugs then
		TriggerClientEvent("Notify", source, "negado", "Você não possui drogas para vender.", 5000)
		return false
	end
	
	local validMembers = {leaderPassport}
	local memberSources = {source}
	
	for _, id in ipairs(participantIds) do
		local memberSource = vRP.Source(id)
		if memberSource then
			local memberPassport = vRP.Passport(memberSource)
			if memberPassport and memberPassport ~= leaderPassport then
				local hasDrugs = false
				for _, drugItem in pairs(drugList) do
					local itemAmount = vRP.ItemAmount(memberPassport, drugItem)
					if itemAmount and itemAmount > 0 then
						hasDrugs = true
						break
					end
				end
				
				if hasDrugs then
					table.insert(validMembers, memberPassport)
					table.insert(memberSources, memberSource)
				else
					TriggerClientEvent("Notify", memberSource, "negado", "Você não possui drogas para participar da rota.", 5000)
				end
			end
		end
	end
	
	if #validMembers < 2 then
		TriggerClientEvent("Notify", source, "negado", "É necessário pelo menos 2 jogadores com drogas para iniciar rota em grupo.", 5000)
		return false
	end
	
	GroupIdCounter = GroupIdCounter + 1
	local groupId = GroupIdCounter
	local totalPoints = getCollectCoordsCount(routeName)
	
	RouteGroups[groupId] = {
		leader = leaderPassport,
		members = validMembers,
		currentPoint = math.random(math.max(1, totalPoints)),
		routeName = routeName,
	}
	
	for _, passport in ipairs(validMembers) do
		PlayerGroups[passport] = groupId
	end
	
	local initialPoint = RouteGroups[groupId].currentPoint
	
	for i, memberSource in ipairs(memberSources) do
		TriggerClientEvent("Notify", memberSource, "sucess", "Rota em grupo iniciada com "..#validMembers.." participantes.", 5000)
		TriggerClientEvent("routes:startGroupRouteClient", memberSource, groupId, initialPoint, routeName)
	end
	
	return true
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GETGROUPCURRENTPOINT
-----------------------------------------------------------------------------------------------------------------------------------------
function Hypex.getGroupCurrentPoint()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and PlayerGroups[Passport] then
		local groupId = PlayerGroups[Passport]
		if RouteGroups[groupId] then
			return RouteGroups[groupId].currentPoint
		end
	end
	return nil
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- TIMEOUT THREAD
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		Wait(1000) -- Verifica a cada 1 segundo
		
		local currentTime = os.time()
		local expiredRequests = {}
		
		-- Identifica solicitações expiradas
		for requestId, requestData in pairs(PendingRequests) do
			if currentTime - requestData.timestamp >= REQUEST_TIMEOUT then
				table.insert(expiredRequests, requestId)
			end
		end
		
		-- Remove solicitações expiradas
		for _, requestId in ipairs(expiredRequests) do
			local requestData = PendingRequests[requestId]
			if requestData then
				-- Notifica o alvo que a solicitação expirou (opcional)
				if requestData.targetSource and vRP.Source(requestData.targetPassport) == requestData.targetSource then
					TriggerClientEvent("Notify", requestData.targetSource, "negado", "Solicitação de rota de drogas expirou.", 5000)
				end
				PendingRequests[requestId] = nil
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADVANCEGROUPPOINT
-----------------------------------------------------------------------------------------------------------------------------------------
function Hypex.advanceGroupPoint()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and PlayerGroups[Passport] then
		local groupId = PlayerGroups[Passport]
		if RouteGroups[groupId] then
			local group = RouteGroups[groupId]
			local totalPoints = getCollectCoordsCount(group.routeName or "DrogasRoute")
			
			if group.currentPoint >= totalPoints then
				group.currentPoint = 1
			else
				group.currentPoint = group.currentPoint + 1
			end
			
			for _, memberPassport in ipairs(group.members) do
				local memberSource = vRP.Source(memberPassport)
				if memberSource then
					TriggerClientEvent("routes:syncGroupRoute", memberSource, groupId, group.currentPoint)
				end
			end
			
			return true
		end
	end
	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- LEAVEGROUP
-----------------------------------------------------------------------------------------------------------------------------------------
function Hypex.leaveGroup()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and PlayerGroups[Passport] then
		local groupId = PlayerGroups[Passport]
		if RouteGroups[groupId] then
			local group = RouteGroups[groupId]
			
			-- Remove do grupo
			for i, memberPassport in ipairs(group.members) do
				if memberPassport == Passport then
					table.remove(group.members, i)
					break
				end
			end
			
			PlayerGroups[Passport] = nil
			
			-- Se era o líder e ainda há membros, transfere liderança
			if group.leader == Passport and #group.members > 0 then
				group.leader = group.members[1]
			end
			
			-- Se não há mais membros, remove o grupo
			if #group.members == 0 then
				RouteGroups[groupId] = nil
			end
			
			return true
		end
	end
	return false
end


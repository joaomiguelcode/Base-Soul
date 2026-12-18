local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

-----------------------------------------------------------------------------------------------------------------------------------------
-- CACHE DE ROTAS DINÂMICAS
-----------------------------------------------------------------------------------------------------------------------------------------
routeCache = {}

local ROUTE_ACTION_COOLDOWN = 3
local lastRouteActionBySource = {}

local function CanUseRouteManager(source)
	local now = os.time()
	local last = lastRouteActionBySource[source] or 0
	if now - last < ROUTE_ACTION_COOLDOWN then
		local remain = ROUTE_ACTION_COOLDOWN - (now - last)
		TriggerClientEvent("Notify", source, "vermelho", "Aguarde " .. remain .. "s para usar novamente.", 5000)
		return false
	end
	lastRouteActionBySource[source] = now
	return true
end

AddEventHandler("playerDropped", function()
	local source = source
	lastRouteActionBySource[source] = nil
end)

local function SendManagerLog(source, action, entity, details)
	local user_id = vRP and vRP.Passport(source)
	if not user_id then return end
	local identity = vRP.Identity(user_id)
	local identityStr = identity and (identity.name .. " " .. identity.name2) or "N/A"
	local msg = "**Ação:** " .. action .. "\n**Entidade:** " .. entity .. "\n**Passaporte:** " .. user_id ..
		"\n**Identidade:** " .. identityStr .. "\n" .. details ..
		os.date("\n**Data/Hora:** %d/%m/%Y %H:%M:%S")
	exports["vrp"]:Embed("ManagerRoutes", msg)
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- CONFIGURAÇÕES PADRÃO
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
-- MANAGER:CREATEROUTE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:createRoute")
AddEventHandler("manager:createRoute", function(data)
	local source = source
	local user_id = vRP.Passport(source)
	if not user_id then return end
	if source and exports["cerberus"]:SafeEvent(source, "manager:createRoute", { time = 3, notification = true, noBan = true }) then
		return
	end
	if not CanUseRouteManager(source) then return end

	if not data.name or data.name == "" then
		TriggerClientEvent("Notify", source, "vermelho", "Informe um nome válido para a rota.", 5000)
		return
	end

	local cleanedName = data.name:gsub("%s+", "")

	if routeCache[cleanedName] then
		TriggerClientEvent("Notify", source, "vermelho", "Já existe uma rota com esse nome!", 5000)
		return
	end

	local coords
	if data.position == "current" then
		coords = GetEntityCoords(GetPlayerPed(source))
	else
		if type(data.position) == "table" and data.position.x then
			coords = vector3(data.position.x, data.position.y, data.position.z)
		else
			coords = GetEntityCoords(GetPlayerPed(source))
		end
	end

	local deliveryItem = data.deliveryItem or "[]"
	if type(deliveryItem) == "table" then
		deliveryItem = json.encode(deliveryItem)
	end

	local subRoutes = data.sub_routes or { "geral", "sandy", "paleto", "norte" }
	if type(subRoutes) == "table" and #subRoutes == 0 then
		subRoutes = { "geral", "sandy", "paleto", "norte" }
	elseif type(subRoutes) ~= "table" then
		subRoutes = { "geral", "sandy", "paleto", "norte" }
	end

	local isDrugRoute = data.isDrugRoute and true or false
	local drugItems = data.drugItems or {}
	if type(drugItems) == "table" then
		drugItems = json.encode(drugItems)
	end

	local routeData = {
		name = cleanedName,
		coords = { x = coords.x, y = coords.y, z = coords.z },
		perm = isDrugRoute and "" or (data.perm or cleanedName),
		level = isDrugRoute and 1 or (data.level or 1),
		collect_min = data.collectMin or (isDrugRoute and 100 or 25),
		collect_max = data.collectMax or (isDrugRoute and 200 or 30),
		delivery_item = isDrugRoute and "[]" or deliveryItem,
		sub_routes = subRoutes,
		webhook = data.webhook or "",
		id_permission = "[]",
		is_drug_route = isDrugRoute,
		drug_items = drugItems,
	}

	exports["oxmysql"]:query_async("INSERT INTO menu_routes (name,coords,perm,level,collect_min,collect_max,delivery_item,sub_routes,webhook,id_permission,is_drug_route,drug_items) VALUES (@name,@coords,@perm,@level,@collect_min,@collect_max,@delivery_item,@sub_routes,@webhook,@id_permission,@is_drug_route,@drug_items)", {
		name = routeData.name,
		coords = json.encode(routeData.coords),
		perm = routeData.perm,
		level = routeData.level,
		collect_min = routeData.collect_min,
		collect_max = routeData.collect_max,
		delivery_item = routeData.delivery_item,
		sub_routes = json.encode(routeData.sub_routes),
		webhook = routeData.webhook,
		id_permission = routeData.id_permission,
		is_drug_route = routeData.is_drug_route and 1 or 0,
		drug_items = routeData.drug_items,
	})

	routeCache[cleanedName] = routeData
	local logExtra = isDrugRoute and "\n**Tipo:** Rota de Droga\n**Drogas:** " .. routeData.drug_items or "\n**Perm:** " .. (routeData.perm or "") .. "\n**Level:** " .. routeData.level .. "\n**Collect:** " .. routeData.collect_min .. "-" .. routeData.collect_max
	SendManagerLog(source, "Criação", "Route", "**Nome:** " .. routeData.name .. logExtra .. "\n**Coords:** " .. coords.x .. ", " .. coords.y .. ", " .. coords.z)
	TriggerClientEvent("Notify", source, "verde", "Nova rota criada com sucesso!", 5000)
	TriggerClientEvent("manager:close", source)

	local fullConfig = GetRouteConfig(cleanedName)
	if fullConfig then
		TriggerLatentClientEvent("routes:updateRoute", -1,5000, fullConfig)
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:GETROUTES
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:getRoutes")
AddEventHandler("manager:getRoutes", function()
	local source = source
	local list = {}
	for name, data in pairs(routeCache) do
		table.insert(list, {
			name = data.name,
			coords = data.coords,
			perm = data.perm,
			level = data.level,
			collectMin = data.collect_min,
			collectMax = data.collect_max,
			deliveryItem = data.delivery_item,
			subRoutes = data.sub_routes or { "geral", "sandy", "paleto", "norte" },
			webhook = data.webhook or "",
			isDrugRoute = data.is_drug_route or false,
			drugItems = data.drug_items or "[]",
		})
	end

	table.sort(list, function(a, b) return a.name < b.name end)
	TriggerClientEvent("manager:receiveRoutes", source, list)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:TELEPORTTO (route)
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:teleportTo")
AddEventHandler("manager:teleportTo", function(data)
	if data.type ~= "route" then return end
	local source = source
	local name = data.name and data.name:gsub("%s+", "") or ""
	if name == "" or not routeCache[name] then return end
	local c = routeCache[name].coords
	if not c or not c.x or not c.y or not c.z then return end
	SendManagerLog(source, "Teleporte", "Route", "**Rota:** " .. name .. "\n**Destino:** " .. c.x .. ", " .. c.y .. ", " .. c.z)
	TriggerClientEvent("manager:doTeleport", source, { x = c.x, y = c.y, z = c.z })
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:DELETEROUTE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:deleteRoute")
AddEventHandler("manager:deleteRoute", function(name)
	local source = source
	local user_id = vRP.Passport(source)
	if not user_id then return end
	if source and exports["cerberus"]:SafeEvent(source, "manager:deleteRoute", { time = 3, notification = true, noBan = true }) then
		return
	end
	if not CanUseRouteManager(source) then return end

	local cleaned = name:gsub("%s+", "")

	if not routeCache[cleaned] then
		TriggerClientEvent("Notify", source, "vermelho", "Rota não encontrada!", 5000)
		return
	end

  TriggerClientEvent("manager:close", source)
  
	if not vRP.Request(source, "Você realmente deseja deletar a rota <b>" .. cleaned .. "</b>? Esta ação não pode ser desfeita.", "Sim", "Não") then
		TriggerClientEvent("Notify", source, "amarelo", "Cancelado.", 3000)
		return
	end

	exports["oxmysql"]:query_async("DELETE FROM menu_routes WHERE name = @name", { name = cleaned })
	routeCache[cleaned] = nil
	SendManagerLog(source, "Remoção", "Route", "**Nome:** " .. cleaned)
	TriggerClientEvent("Notify", source, "verde", "Rota deletada com sucesso!", 5000)
	TriggerClientEvent("manager:routeDeleted", source, cleaned)
	TriggerClientEvent("routes:deleteRoute", -1, cleaned)
	TriggerClientEvent("manager:open", source)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:UPDATEROUTE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:updateRoute")
AddEventHandler("manager:updateRoute", function(data)
	local source = source
	local user_id = vRP.Passport(source)
	if not user_id then return end
	if source and exports["cerberus"]:SafeEvent(source, "manager:updateRoute", { time = 3, notification = true, noBan = true }) then
		return
	end
	if not CanUseRouteManager(source) then return end

	local name = data.name
	if not name or not routeCache[name] then
		TriggerClientEvent("Notify", source, "vermelho", "Rota não encontrada!", 5000)
		return
	end

	local coords
	if data.position == "current" then
		local playerCoords = GetEntityCoords(GetPlayerPed(source))
		coords = { x = playerCoords.x, y = playerCoords.y, z = playerCoords.z }
	elseif data.position ~= nil and type(data.position) == "table" and data.position.x then
		coords = { x = data.position.x, y = data.position.y, z = data.position.z }
	else
		coords = routeCache[name].coords
	end

	local existingRoute = routeCache[name]
	local isDrugRoute = existingRoute.is_drug_route or false

	local deliveryItem = isDrugRoute and "[]" or (data.deliveryItem or existingRoute.delivery_item)
	if type(deliveryItem) == "table" then
		deliveryItem = json.encode(deliveryItem)
	end

	local drugItems = existingRoute.drug_items or "[]"
	if isDrugRoute and data.drugItems ~= nil then
		if type(data.drugItems) == "table" then
			drugItems = json.encode(data.drugItems)
		else
			drugItems = data.drugItems
		end
	end

	local perm = isDrugRoute and "" or (data.perm or existingRoute.perm)
	local level = isDrugRoute and 1 or (data.level or existingRoute.level)
	local collect_min = data.collectMin or existingRoute.collect_min
	local collect_max = data.collectMax or existingRoute.collect_max
	local webhook = data.webhook or existingRoute.webhook
	local sub_routes = data.sub_routes or existingRoute.sub_routes or { "geral", "sandy", "paleto", "norte" }
	if type(sub_routes) == "table" and #sub_routes == 0 then
		sub_routes = { "geral", "sandy", "paleto", "norte" }
	end
	local id_permission = (existingRoute.id_permission ~= nil and existingRoute.id_permission ~= "") and existingRoute.id_permission or "[]"

	exports["oxmysql"]:query_async("UPDATE menu_routes SET coords=@coords, perm=@perm, level=@level, collect_min=@collect_min, collect_max=@collect_max, delivery_item=@delivery_item, sub_routes=@sub_routes, webhook=@webhook, id_permission=@id_permission, drug_items=@drug_items WHERE name=@name", {
		name = name,
		coords = json.encode(coords),
		perm = perm,
		level = level,
		collect_min = collect_min,
		collect_max = collect_max,
		delivery_item = deliveryItem,
		sub_routes = json.encode(sub_routes),
		webhook = webhook,
		id_permission = id_permission,
		drug_items = drugItems,
	})

	routeCache[name] = {
		name = name,
		coords = coords,
		perm = perm,
		level = level,
		collect_min = collect_min,
		collect_max = collect_max,
		delivery_item = deliveryItem,
		sub_routes = sub_routes,
		webhook = webhook,
		id_permission = id_permission,
		is_drug_route = isDrugRoute,
		drug_items = drugItems,
	}

	local logExtra = isDrugRoute and "\n**Tipo:** Rota de Droga\n**Drogas:** " .. drugItems or "\n**Perm:** " .. (perm or "") .. "\n**Level:** " .. level .. "\n**Collect:** " .. collect_min .. "-" .. collect_max
	SendManagerLog(source, "Alteração", "Route", "**Nome:** " .. name .. logExtra .. "\n**Coords:** " .. coords.x .. ", " .. coords.y .. ", " .. coords.z)
	TriggerClientEvent("Notify", source, "verde", "Rota atualizada com sucesso!", 5000)
	TriggerClientEvent("manager:routeUpdated", source, routeCache[name])
	local fullConfig = GetRouteConfig(name)
	if fullConfig then
		TriggerLatentClientEvent("routes:updateRoute", -1,5000, fullConfig)
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:GETAVAILABLESUBROUTES
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:getAvailableSubRoutes")
AddEventHandler("manager:getAvailableSubRoutes", function()
	local source = source
	local templates = {}

	if routeTemplates and routeTemplates.subRoutes then
		for subRouteName, coords in pairs(routeTemplates.subRoutes) do
			local coordCount = #coords
			local displayName = routeTemplates.subRouteNames and routeTemplates.subRouteNames[subRouteName] or subRouteName
			table.insert(templates, {
				id = subRouteName,
				name = displayName,
				coordCount = coordCount,
			})
		end
	end

	table.sort(templates, function(a, b) return a.name < b.name end)
	TriggerClientEvent("manager:receiveAvailableSubRoutes", source, templates)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNÇÕES DE CACHE
-----------------------------------------------------------------------------------------------------------------------------------------
function LoadRouteCache()
	local Cache = {}
	local rows = exports["oxmysql"]:querySync("SELECT * FROM menu_routes")
	if not rows then return true end

	for _, data in pairs(rows) do
		local routeName = data.name
		local subRoutes = nil
		if data.sub_routes then
			local ok, decoded = pcall(json.decode, data.sub_routes)
			if ok and decoded and type(decoded) == "table" then
				subRoutes = decoded
			end
		end
		if not subRoutes or #subRoutes == 0 then
			subRoutes = { "geral", "sandy", "paleto", "norte" }
		end
		Cache[routeName] = {
			name = routeName,
			coords = json.decode(data.coords),
			perm = data.perm,
			level = data.level,
			collect_min = data.collect_min,
			collect_max = data.collect_max,
			delivery_item = data.delivery_item,
			sub_routes = subRoutes,
			webhook = data.webhook or "",
			id_permission = (data.id_permission ~= nil and data.id_permission ~= "") and data.id_permission or "[]",
			is_drug_route = (data.is_drug_route == 1 or data.is_drug_route == true),
			drug_items = data.drug_items or "[]",
		}
	end
	routeCache = Cache
	return true
end

function GetRouteData(routeName)
	if not routeCache[routeName] then return nil end
	return routeCache[routeName]
end

function GetRouteConfig(routeName)
	local route = routeCache[routeName]
	if not route then return nil end

	local config = {}
	for k, v in pairs(DEFAULT_CONFIG) do
		config[k] = v
	end

	config.name = routeName
	config.coords = route.coords
	config.perm = route.perm
	config.level = route.level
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

	if routeName == "DrogasRoute" then
		config.is_drug_route = true
		config.routeCollect = false
		config.deliveryPayment = { min = 1200, max = 1400 }
	end

	config.is_drug_route = config.is_drug_route or route.is_drug_route or false
	if config.is_drug_route and not config.deliveryPayment then
		config.routeCollect = false
		config.deliveryPayment = { min = route.collect_min or 1200, max = route.collect_max or 1400 }
		local drugItems = route.drug_items
		if type(drugItems) == "string" then
			local ok, decoded = pcall(json.decode, drugItems)
			config.drugItems = (ok and type(decoded) == "table") and decoded or {}
		else
			config.drugItems = type(drugItems) == "table" and drugItems or {}
		end
	end

	if routeTemplates then
		local allowedSubRoutes = route.sub_routes or { "geral", "sandy", "paleto", "norte" }
		if routeTemplates.subRoutes then
			config.subRoutes = {}
			config.collectCoords = nil
			for _, key in ipairs(allowedSubRoutes) do
				if routeTemplates.subRoutes[key] then
					config.subRoutes[key] = routeTemplates.subRoutes[key]
					if not config.collectCoords then
						config.collectCoords = routeTemplates.subRoutes[key]
					end
				end
			end
		end
		if routeTemplates.subRouteNames then
			config.subRouteNames = {}
			for _, key in ipairs(allowedSubRoutes) do
				if routeTemplates.subRouteNames[key] then
					config.subRouteNames[key] = routeTemplates.subRouteNames[key]
				end
			end
		end
	end

	return config
end

function RefreshCacheForOrg(orgName)
	if not orgName or orgName == "" then return end
	LoadRouteCache()
end
exports("RefreshCacheForOrg", RefreshCacheForOrg)
exports("GetRouteData", GetRouteData)
exports("GetRouteConfig", GetRouteConfig)

-----------------------------------------------------------------------------------------------------------------------------------------
-- SISTEMA DE CHUNKS
-----------------------------------------------------------------------------------------------------------------------------------------
local CHUNK_SIZE = 50
local CHUNK_DELAY = 100

function SanitizeRouteCache(cache)
	local sanitized = {}
	for name, _ in pairs(cache) do
		local config = GetRouteConfig(name)
		if config then
			sanitized[name] = config
		end
	end
	return sanitized
end

function ChunkTable(tbl, chunkSize)
	local chunks = {}
	local currentChunk = {}
	local count = 0

	for key, value in pairs(tbl) do
		currentChunk[key] = value
		count = count + 1

		if count >= chunkSize then
			chunks[#chunks + 1] = currentChunk
			currentChunk = {}
			count = 0
		end
	end

	if count > 0 then
		chunks[#chunks + 1] = currentChunk
	end

	return chunks
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- ENVIAR ROTAS PARA CLIENTES 
-----------------------------------------------------------------------------------------------------------------------------------------
function LoadRoutePlayer(Source)
	local sanitized = SanitizeRouteCache(routeCache)
	local chunks = ChunkTable(sanitized, CHUNK_SIZE)

	local targets = {}
	if Source == -1 then
		local Players = vRP.Players()
		for _, playerSource in pairs(Players) do
			if playerSource then
				targets[#targets + 1] = playerSource
			end
		end
	else
		targets[#targets + 1] = Source
	end

	for _, target in pairs(targets) do
		for i, chunk in ipairs(chunks) do
			local isLast = (i == #chunks)
			TriggerLatentClientEvent("routes:loadRouteChunk", target, 5000, chunk, isLast)
			Wait(CHUNK_DELAY)
		end
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- STARTUP E CONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
	Wait(2000)
	LoadRouteCache()
	Wait(500)
	LoadRoutePlayer(-1)

	local count = 0
	for _ in pairs(routeCache) do
		count = count + 1
	end
	print("^2[ROUTES]^7 Sistema de rotas dinâmicas carregado! Total: ^2"..count.."^7 rotas.")
end)

AddEventHandler("Connect", function(user_id, source)
	LoadRoutePlayer(source)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO ADMIN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("routesmenu", function(source)
	local Passport = vRP.Passport(source)
	if not Passport or not vRP.HasService(Passport, "Admin") or not vRP.HasGroup(Passport, "Admin", 3) then return end
	LoadRoutePlayer(source)
	TriggerClientEvent("Notify", source, "verde", "Cache de rotas recarregado!", 3000)
end)

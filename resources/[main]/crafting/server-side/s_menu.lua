local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

-----------------------------------------------------------------------------------------------------------------------------------------
-- CACHE DE CRAFTINGS DINÂMICOS
-----------------------------------------------------------------------------------------------------------------------------------------
craftingCache = {}

local CRAFTING_ACTION_COOLDOWN = 3
local lastCraftingActionBySource = {}

local function CanUseCraftingManager(source)
	local now = os.time()
	local last = lastCraftingActionBySource[source] or 0
	if now - last < CRAFTING_ACTION_COOLDOWN then
		local remain = CRAFTING_ACTION_COOLDOWN - (now - last)
		TriggerClientEvent("Notify", source, "vermelho", "Aguarde " .. remain .. "s para usar novamente.", 5000)
		return false
	end
	lastCraftingActionBySource[source] = now
	return true
end

AddEventHandler("playerDropped", function()
	local source = source
	lastCraftingActionBySource[source] = nil
end)

local function SendManagerLog(source, action, entity, details)
	local user_id = vRP and vRP.Passport(source)
	if not user_id then return end
	local identity = vRP.Identity(user_id)
	local identityStr = identity and (identity.name .. " " .. identity.name2) or "N/A"
	local msg = "**Ação:** " .. action .. "\n**Entidade:** " .. entity .. "\n**Passaporte:** " .. user_id ..
		"\n**Identidade:** " .. identityStr .. "\n" .. details ..
		os.date("\n**Data/Hora:** %d/%m/%Y %H:%M:%S")
	exports["vrp"]:Embed("ManagerCrafting", msg)
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:CREATECRAFTING
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:createCrafting")
AddEventHandler("manager:createCrafting", function(data)
	local source = source
	local user_id = vRP.Passport(source)
	if not user_id then return end
	if source and exports["cerberus"]:SafeEvent(source, "manager:createCrafting", { time = 3, notification = true, noBan = true }) then
		return
	end
	if not CanUseCraftingManager(source) then return end

	if not data.perm or data.perm == "" then
		TriggerClientEvent("Notify", source, "vermelho", "Informe um nome/perm válido para o crafting.", 5000)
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

	local cleanedName = data.perm:gsub("%s+", "")

	if craftingCache[cleanedName] then
		TriggerClientEvent("Notify", source, "vermelho", "Já existe um crafting com esse nome!", 5000)
		return
	end

	local recipes = {}
	if data.list and type(data.list) == "table" then
		for _, recipe in ipairs(data.list) do
			if recipe.item and recipe.item ~= "" then
				local requireTable = {}
				if recipe.require and type(recipe.require) == "table" then
					for _, req in ipairs(recipe.require) do
						if req.item and req.item ~= "" then
							requireTable[req.item] = req.amount or 1
						end
					end
				end
				recipes[recipe.item] = {
					amount = recipe.amount or 1,
					time = recipe.time or 15,
					craftable = true,
					require = requireTable
				}
			end
		end
	end

	local craftingData = {
		name = cleanedName,
		coords = { x = coords.x, y = coords.y, z = coords.z },
		perm = cleanedName,
		level = data.level or 1,
		webhook = data.webhook or "",
		recipes = recipes,
		id_permission = "[]",
	}

	exports["oxmysql"]:query_async("INSERT INTO menu_crafting (name,coords,perm,level,webhook,recipes,id_permission) VALUES (@name,@coords,@perm,@level,@webhook,@recipes,@id_permission)", {
		name = craftingData.name,
		coords = json.encode(craftingData.coords),
		perm = craftingData.perm,
		level = craftingData.level,
		webhook = craftingData.webhook,
		recipes = json.encode(craftingData.recipes),
		id_permission = craftingData.id_permission,
	})

	craftingCache[cleanedName] = craftingData
	local recipeCount = 0
	for _ in pairs(recipes) do recipeCount = recipeCount + 1 end
	SendManagerLog(source, "Criação", "Crafting", "**Nome:** " .. craftingData.name .. "\n**Perm:** " .. (craftingData.perm or "") .. "\n**Level:** " .. craftingData.level .. "\n**Receitas:** " .. recipeCount .. "\n**Coords:** " .. coords.x .. ", " .. coords.y .. ", " .. coords.z)
	TriggerClientEvent("Notify", source, "verde", "Um novo crafting foi criado com sucesso!", 5000)
	TriggerClientEvent("manager:close", source)
	
	TriggerClientEvent("crafting:updateCrafting", -1, craftingData)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:GETCRAFTINGS 
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:getCraftings")
AddEventHandler("manager:getCraftings", function()
	local source = source
	local list = {}
	for name, data in pairs(craftingCache) do
		local recipeCount = 0
		if data.recipes then
			for _ in pairs(data.recipes) do
				recipeCount = recipeCount + 1
			end
		end
		list[#list + 1] = {
			name = data.name,
			coords = data.coords,
			perm = data.perm or "",
			level = data.level or 1,
			webhook = data.webhook or "",
			recipeCount = recipeCount,
		}
	end
	TriggerClientEvent("manager:receiveCraftings", source, list)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:TELEPORTTO (crafting)
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:teleportTo")
AddEventHandler("manager:teleportTo", function(data)
	if data.type ~= "crafting" then return end
	local source = source
	local name = data.name and data.name:gsub("%s+", "") or ""
	if name == "" or not craftingCache[name] then return end
	local c = craftingCache[name].coords
	if not c or not c.x or not c.y or not c.z then return end
	SendManagerLog(source, "Teleporte", "Crafting", "**Crafting:** " .. name .. "\n**Destino:** " .. c.x .. ", " .. c.y .. ", " .. c.z)
	TriggerClientEvent("manager:doTeleport", source, { x = c.x, y = c.y, z = c.z })
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:DELETECRAFTING
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:deleteCrafting")
AddEventHandler("manager:deleteCrafting", function(craftingName)
	local source = source
	local user_id = vRP.Passport(source)
	if not user_id then return end
	if source and exports["cerberus"]:SafeEvent(source, "manager:deleteCrafting", { time = 3, notification = true, noBan = true }) then
		return
	end
	if not CanUseCraftingManager(source) then return end

	if not craftingName or craftingName == "" then
		TriggerClientEvent("Notify", source, "vermelho", "Nome do crafting inválido.", 5000)
		return
	end

	local cleaned = craftingName:gsub("%s+", "")
	if not craftingCache[cleaned] then
		TriggerClientEvent("Notify", source, "vermelho", "Crafting não encontrado.", 5000)
		return
	end
	
	TriggerClientEvent("manager:close", source)
	if not vRP.Request(source, "Você realmente deseja deletar o crafting <b>" .. cleaned .. "</b>? Esta ação não pode ser desfeita.", "Sim", "Não") then
		TriggerClientEvent("Notify", source, "amarelo", "Cancelado.", 3000)
		return
	end

	exports["oxmysql"]:query_async("DELETE FROM menu_crafting WHERE name = @name", { name = cleaned })
	
	craftingCache[cleaned] = nil
	SendManagerLog(source, "Remoção", "Crafting", "**Nome:** " .. cleaned)
	TriggerClientEvent("crafting:deleteCrafting", -1, cleaned)
	TriggerClientEvent("Notify", source, "verde", "Crafting " .. cleaned .. " deletado com sucesso!", 5000)
	TriggerClientEvent("manager:craftingDeleted", source, cleaned)
	TriggerClientEvent("manager:open", source)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:UPDATECRAFTING
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:updateCrafting")
AddEventHandler("manager:updateCrafting", function(data)
	local source = source
	local user_id = vRP.Passport(source)
	if not user_id then return end
	if source and exports["cerberus"]:SafeEvent(source, "manager:updateCrafting", { time = 3, notification = true, noBan = true }) then
		return
	end
	if not CanUseCraftingManager(source) then return end

	local name = data.name and data.name:gsub("%s+", "") or ""
	if name == "" or not craftingCache[name] then
		TriggerClientEvent("Notify", source, "vermelho", "Crafting não encontrado.", 5000)
		return
	end

	local coords
	if data.position == "current" then
		coords = GetEntityCoords(GetPlayerPed(source))
	elseif data.position ~= nil then
		local p = data.position
		if type(p) == "table" and p.x ~= nil then
			coords = vector3(tonumber(p.x) or 0, tonumber(p.y) or 0, tonumber(p.z) or 0)
		else
			coords = vector3(craftingCache[name].coords.x, craftingCache[name].coords.y, craftingCache[name].coords.z)
		end
	else
		-- Manter coordenadas atuais (position não enviado)
		coords = vector3(craftingCache[name].coords.x, craftingCache[name].coords.y, craftingCache[name].coords.z)
	end

	local perm = type(data.perm) == "string" and data.perm or (craftingCache[name].perm or "")
	local level = tonumber(data.level)
	if not level or level < 1 then level = craftingCache[name].level or 1 end
	local webhook = type(data.webhook) == "string" and data.webhook or (craftingCache[name].webhook or "")
	local id_permission = (craftingCache[name].id_permission ~= nil and craftingCache[name].id_permission ~= "") and craftingCache[name].id_permission or "[]"

	local coordsJson = json.encode({ x = coords.x, y = coords.y, z = coords.z })
	exports["oxmysql"]:query_async(
		"UPDATE menu_crafting SET coords = @coords, perm = @perm, level = @level, webhook = @webhook, id_permission = @id_permission WHERE name = @name",
		{ coords = coordsJson, perm = perm, level = level, webhook = webhook, id_permission = id_permission, name = name }
	)

	craftingCache[name] = {
		name = name,
		coords = { x = coords.x, y = coords.y, z = coords.z },
		perm = perm,
		level = level,
		webhook = webhook,
		recipes = craftingCache[name].recipes or {},
		id_permission = id_permission,
	}
	
	SendManagerLog(source, "Alteração", "Crafting", "**Nome:** " .. name .. "\n**Perm:** " .. (perm or "") .. "\n**Level:** " .. level .. "\n**Coords:** " .. coords.x .. ", " .. coords.y .. ", " .. coords.z)
	TriggerClientEvent("crafting:updateCrafting", -1, craftingCache[name])
	TriggerClientEvent("Notify", source, "verde", "Crafting " .. name .. " atualizado com sucesso!", 5000)
	TriggerClientEvent("manager:craftingUpdated", source, {
		name = name,
		coords = { x = coords.x, y = coords.y, z = coords.z },
		perm = perm,
		level = level,
		webhook = webhook,
	})
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNÇÕES DE CACHE
-----------------------------------------------------------------------------------------------------------------------------------------
function LoadCraftingCache()
	local Cache = {}
	local rows = exports["oxmysql"]:querySync("SELECT * FROM menu_crafting")
	if not rows then return true end
	
	for _, data in pairs(rows) do
		local craftingName = data.name
		local recipes = {}
		if data.recipes then
			local ok, decoded = pcall(json.decode, data.recipes)
			if ok and decoded then
				recipes = decoded
			end
		end
		Cache[craftingName] = {
			name = craftingName,
			coords = json.decode(data.coords),
			perm = data.perm,
			level = data.level,
			webhook = data.webhook or "",
			recipes = recipes,
			id_permission = (data.id_permission ~= nil and data.id_permission ~= "") and data.id_permission or "[]",
		}
	end
	craftingCache = Cache 
	return true
end

function GetCraftingData(craftingName)
	if not craftingCache[craftingName] then return nil end
	return craftingCache[craftingName]
end

function GetDynamicRecipes(mode)
	if craftingCache[mode] and craftingCache[mode].recipes then
		return craftingCache[mode].recipes
	end
	return nil
end

function RefreshCacheForOrg(orgName)
	if not orgName or orgName == "" then return end
	for name, data in pairs(craftingCache) do
		if data.perm == orgName then
			local rows = exports["oxmysql"]:query_async("SELECT * FROM menu_crafting WHERE name = @name", { name = name })
			if rows and rows[1] then
				local d = rows[1]
				local recipes = {}
				if d.recipes then
					local ok, decoded = pcall(json.decode, d.recipes)
					if ok and decoded then recipes = decoded end
				end
				craftingCache[name] = {
					name = name,
					coords = json.decode(d.coords),
					perm = d.perm,
					level = d.level,
					webhook = d.webhook or "",
					recipes = recipes,
					id_permission = (d.id_permission ~= nil and d.id_permission ~= "") and d.id_permission or "[]",
				}
			end
		end
	end
end
exports("RefreshCacheForOrg", RefreshCacheForOrg)
exports("GetDynamicRecipes", GetDynamicRecipes)
exports("GetCraftingData", GetCraftingData)

-----------------------------------------------------------------------------------------------------------------------------------------
-- SISTEMA DE CHUNKS
-----------------------------------------------------------------------------------------------------------------------------------------
local CHUNK_SIZE = 50 -- craftings por lote
local CHUNK_DELAY = 100 -- ms entre lotes

function SanitizeCraftingCache(cache)
	local sanitized = {}
	for name, data in pairs(cache) do
		sanitized[name] = {
			name = data.name,
			coords = data.coords,
			perm = data.perm,
			level = data.level,
		}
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
-- ENVIAR CRAFTINGS PARA CLIENTES 
-----------------------------------------------------------------------------------------------------------------------------------------
function LoadCraftingPlayer(Source)
	local sanitized = SanitizeCraftingCache(craftingCache)
	local chunks = ChunkTable(sanitized, CHUNK_SIZE)
	
	local targets = {}
	if Source == -1 then
		local Players = vRP.Players()
		for k, v in pairs(Players) do
			targets[#targets + 1] = v
		end
	else
		targets[#targets + 1] = Source
	end
	
	for _, target in pairs(targets) do
		for i, chunk in ipairs(chunks) do
			local isLast = (i == #chunks)
			TriggerClientEvent("crafting:loadCraftingChunk", target, chunk, isLast)
			Wait(CHUNK_DELAY)
		end
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- STARTUP E CONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
	Wait(2000)
	LoadCraftingCache()
	Wait(500)
	LoadCraftingPlayer(-1)
	
	local count = 0
	for _ in pairs(craftingCache) do
		count = count + 1
	end
	-- print("^2[CRAFTING]^7 Sistema de craftings dinâmicos carregado! Total: ^2"..count.."^7 craftings.")
end)

AddEventHandler("Connect", function(user_id, source)
	LoadCraftingPlayer(source)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO ADMIN 
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("craftingmenu", function(source)
	local Passport = vRP.Passport(source)
	if not Passport or not vRP.HasService(Passport, "Admin") or not vRP.HasGroup(Passport, "Admin", 3) then return end
	LoadCraftingPlayer(source)
	TriggerClientEvent("Notify", source, "verde", "Cache de craftings recarregado!", 3000)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- LISTAR ITENS.LUA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:getAvailableStations")
AddEventHandler("manager:getAvailableStations", function()
	local source = source
	local stations = {}
	
	if List then
		for stationName, stationData in pairs(List) do
			local recipeCount = 0
			if stationData.List then
				for _ in pairs(stationData.List) do
					recipeCount = recipeCount + 1
				end
			end
			table.insert(stations, {
				name = stationName,
				service = stationData.service or stationName,
				recipeCount = recipeCount,
			})
		end
	end
	
	table.sort(stations, function(a, b) return a.name < b.name end)
	
	TriggerClientEvent("manager:receiveAvailableStations", source, stations)
end)

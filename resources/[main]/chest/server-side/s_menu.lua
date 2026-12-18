local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
currentResource = GetCurrentResourceName()

API = Tunnel.getInterface(currentResource)
APIC = {}
Tunnel.bindInterface(currentResource,APIC)

chestCache = {}

local CHEST_ACTION_COOLDOWN = 3
local lastChestActionBySource = {}

local function CanUseChestManager(source)
	local now = os.time()
	local last = lastChestActionBySource[source] or 0
	if now - last < CHEST_ACTION_COOLDOWN then
		local remain = CHEST_ACTION_COOLDOWN - (now - last)
		TriggerClientEvent("Notify", source, "vermelho", "Aguarde " .. remain .. "s para usar novamente.", 5000)
		return false
	end
	lastChestActionBySource[source] = now
	return true
end

AddEventHandler("playerDropped", function()
	local source = source
	lastChestActionBySource[source] = nil
end)

local function SendManagerLog(source, action, entity, details)
	local user_id = vRP and vRP.Passport(source)
	if not user_id then return end
	local identity = vRP.Identity(user_id)
	local identityStr = identity and (identity.name .. " " .. identity.name2) or "N/A"
	local msg = "**Ação:** " .. action .. "\n**Entidade:** " .. entity .. "\n**Passaporte:** " .. user_id ..
		"\n**Identidade:** " .. identityStr .. "\n" .. details ..
		os.date("\n**Data/Hora:** %d/%m/%Y %H:%M:%S")
	exports["vrp"]:Embed("ManagerChest", msg)
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:CREATECHEST
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:createChest")
AddEventHandler("manager:createChest", function(data)
	local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return end
	if source and exports["cerberus"]:SafeEvent(source, "manager:createChest", { time = 3, notification = true, noBan = true }) then
		return
	end
	if not CanUseChestManager(source) then return end

	if not data.name or data.name == "" then
		TriggerClientEvent("Notify", source, "vermelho", "Informe um nome válido para o baú.", 5000)
		return
	end

	if not data.weight or data.weight <= 0 then
		TriggerClientEvent("Notify", source, "vermelho", "Informe um peso válido para o baú.", 5000)
		return
	end

	local coords
	if data.position == "current" then
		coords = GetEntityCoords(GetPlayerPed(source))
	else
		coords = vector3(data.position.x, data.position.y, data.position.z)
	end

	local cleanedChestName = data.name:gsub("%s+", "")

	if chestCache[cleanedChestName] then
		TriggerClientEvent("Notify", source, "vermelho", "Já existe um baú com esse nome!", 5000)
		return
	end

	local chestData = {
		name = cleanedChestName,
		coords = { x = coords.x, y = coords.y, z = coords.z },
		weight = data.weight,
		perm = data.accessWho or "",
		level = data.groupLevel or 1,
		mode = data.mode or "2",
		webhook = data.webhook or "",
		webhook_lider = data.webhookLider or "",
		id_permission = "[]",
		perm_lider = (data.accessWhoLider and data.accessWhoLider ~= "") and data.accessWhoLider or nil,
		level_lider = (data.groupLevelLider ~= nil and data.groupLevelLider >= 1) and data.groupLevelLider or nil,
	}

	exports["oxmysql"]:query_async("INSERT INTO menu_chest (name,coords,weight,perm,level,mode,webhook,webhook_lider,id_permission,perm_lider,level_lider) VALUES (@name,@coords,@weight,@perm,@level,@mode,@webhook,@webhook_lider,@id_permission,@perm_lider,@level_lider)", {
		name = chestData.name,
		coords = json.encode({
			x = chestData.coords.x,
			y = chestData.coords.y,
			z = chestData.coords.z
		}),
		weight = chestData.weight,
		perm = chestData.perm,
		level = chestData.level,
		mode = chestData.mode,
		webhook = chestData.webhook,
		webhook_lider = chestData.webhook_lider,
		id_permission = chestData.id_permission,
		perm_lider = chestData.perm_lider,
		level_lider = chestData.level_lider,
	})

	chestCache[cleanedChestName] = chestData
	SendManagerLog(source, "Criação", "Chest", "**Nome:** " .. chestData.name .. "\n**Peso:** " .. chestData.weight .. "\n**Perm:** " .. (chestData.perm or "") .. "\n**Level:** " .. chestData.level .. "\n**Coords:** " .. coords.x .. ", " .. coords.y .. ", " .. coords.z)
	TriggerClientEvent("Notify", source, "verde", "Um novo baú foi criado com sucesso!", 5000)
	TriggerClientEvent("manager:close", source)
	UpdateCacheChest(cleanedChestName)

end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:GETCHESTS 
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:getChests")
AddEventHandler("manager:getChests", function()
	local source = source
	local list = {}
	for name, data in pairs(chestCache) do
		list[#list + 1] = {
			name = data.name,
			coords = data.coords,
			weight = data.weight,
			perm = data.perm or "",
			level = data.level or 1,
			mode = data.mode or "2",
			webhook = data.webhook or "",
			webhookLider = data.webhook_lider or "",
			permLider = data.perm_lider or "",
			levelLider = data.level_lider,
		}
	end
	TriggerClientEvent("manager:receiveChests", source, list)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:TELEPORTTO (chest)
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:teleportTo")
AddEventHandler("manager:teleportTo", function(data)
	if data.type ~= "chest" then return end
	local source = source
	local name = data.name and data.name:gsub("%s+", "") or ""
	if name == "" or not chestCache[name] then return end
	local c = chestCache[name].coords
	if not c or not c.x or not c.y or not c.z then return end
	SendManagerLog(source, "Teleporte", "Chest", "**Baú:** " .. name .. "\n**Destino:** " .. c.x .. ", " .. c.y .. ", " .. c.z)
	TriggerClientEvent("manager:doTeleport", source, { x = c.x, y = c.y, z = c.z })
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:DELETECHEST 
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:deleteChest")
AddEventHandler("manager:deleteChest", function(chestName)
	local source = source
	local user_id = vRP.Passport(source)
	if not user_id then return end
	if source and exports["cerberus"]:SafeEvent(source, "manager:deleteChest", { time = 3, notification = true, noBan = true }) then
		return
	end
	if not CanUseChestManager(source) then return end

	if not chestName or chestName == "" then
		TriggerClientEvent("Notify", source, "vermelho", "Nome do baú inválido.", 5000)
		return
	end

	local cleaned = chestName:gsub("%s+", "")
	if not chestCache[cleaned] then
		TriggerClientEvent("Notify", source, "vermelho", "Baú não encontrado.", 5000)
		return
	end

	TriggerClientEvent("manager:close", source)
	if not vRP.Request(source, "Você realmente deseja deletar o baú <b>" .. cleaned .. "</b>? Esta ação não pode ser desfeita.", "Sim", "Não") then
		TriggerClientEvent("Notify", source, "amarelo", "Cancelado.", 3000)
		return
	end

	exports["oxmysql"]:query_async("DELETE FROM menu_chest WHERE name = @name", { name = cleaned })
	DeleteCacheChest(cleaned)
	SendManagerLog(source, "Remoção", "Chest", "**Nome:** " .. cleaned)
	TriggerClientEvent("Notify", source, "verde", "Baú " .. cleaned .. " deletado com sucesso!", 5000)
	TriggerClientEvent("manager:chestDeleted", source, cleaned)
	TriggerClientEvent("manager:open", source)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:UPDATECHEST 
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:updateChest")
AddEventHandler("manager:updateChest", function(data)
	local source = source
	local user_id = vRP.Passport(source)
	if not user_id then return end
	if source and exports["cerberus"]:SafeEvent(source, "manager:updateChest", { time = 3, notification = true, noBan = true }) then
		return
	end
	if not CanUseChestManager(source) then return end

	local name = data.name and data.name:gsub("%s+", "") or ""
	if name == "" or not chestCache[name] then
		TriggerClientEvent("Notify", source, "vermelho", "Baú não encontrado.", 5000)
		return
	end

	local coords
	if data.position == "current" then
		coords = GetEntityCoords(GetPlayerPed(source))
	elseif data.position ~= nil then
		local p = data.position
		if type(p) == "table" and p.x ~= nil and p.y ~= nil and p.z ~= nil then
			coords = vector3(tonumber(p.x) or 0, tonumber(p.y) or 0, tonumber(p.z) or 0)
		else
			coords = vector3(chestCache[name].coords.x, chestCache[name].coords.y, chestCache[name].coords.z)
		end
	else
		coords = vector3(chestCache[name].coords.x, chestCache[name].coords.y, chestCache[name].coords.z)
	end

	local weight = tonumber(data.weight)
	if not weight or weight <= 0 then weight = chestCache[name].weight end

	local perm = type(data.accessWho) == "string" and data.accessWho or (chestCache[name].perm or "")
	local level = tonumber(data.groupLevel)
	if not level or level < 1 then level = chestCache[name].level or 1 end
	local perm_lider
	if data.accessWhoLider ~= nil and type(data.accessWhoLider) == "string" then
		perm_lider = (data.accessWhoLider == "") and nil or data.accessWhoLider
	else
		perm_lider = chestCache[name].perm_lider
	end
	local level_lider
	if data.groupLevelLider ~= nil then
		local n = tonumber(data.groupLevelLider)
		level_lider = (n and n >= 1) and n or nil
	else
		level_lider = chestCache[name].level_lider
	end
	local mode = type(data.mode) == "string" and data.mode or (chestCache[name].mode or "2")
	local webhook = type(data.webhook) == "string" and data.webhook or (chestCache[name].webhook or "")
	local webhook_lider = type(data.webhookLider) == "string" and data.webhookLider or (chestCache[name].webhook_lider or "")
	local id_permission = (chestCache[name].id_permission ~= nil and chestCache[name].id_permission ~= "") and chestCache[name].id_permission or "[]"

	local coordsJson = json.encode({ x = coords.x, y = coords.y, z = coords.z })
	exports["oxmysql"]:query_async(
		"UPDATE menu_chest SET coords = @coords, weight = @weight, perm = @perm, level = @level, perm_lider = @perm_lider, level_lider = @level_lider, mode = @mode, webhook = @webhook, webhook_lider = @webhook_lider, id_permission = @id_permission WHERE name = @name",
		{ coords = coordsJson, weight = weight, perm = perm, level = level, perm_lider = perm_lider, level_lider = level_lider, mode = mode, webhook = webhook, webhook_lider = webhook_lider, id_permission = id_permission, name = name }
	)

	chestCache[name] = {
		name = name,
		coords = { x = coords.x, y = coords.y, z = coords.z },
		weight = weight,
		perm = perm,
		level = level,
		perm_lider = perm_lider,
		level_lider = level_lider,
		mode = mode,
		webhook = webhook,
		webhook_lider = webhook_lider,
		id_permission = id_permission,
	}
	UpdateCacheChest(name)
	SendManagerLog(source, "Alteração", "Chest", "**Nome:** " .. name .. "\n**Peso:** " .. weight .. "\n**Perm:** " .. (perm or "") .. "\n**Level:** " .. level .. "\n**Coords:** " .. coords.x .. ", " .. coords.y .. ", " .. coords.z)
	TriggerClientEvent("Notify", source, "verde", "Baú " .. name .. " atualizado com sucesso!", 5000)
	TriggerClientEvent("manager:chestUpdated", source, {
		name = name,
		coords = { x = coords.x, y = coords.y, z = coords.z },
		weight = weight,
		perm = perm,
		level = level,
		permLider = perm_lider or "",
		levelLider = level_lider,
		mode = mode,
		webhook = webhook,
		webhookLider = webhook_lider,
	})
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHEST:DELETECHEST
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("chest:deleteChest")
AddEventHandler("chest:deleteChest", function()
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return end
	
	local consultChest = chestCache
    for k, v in pairs(consultChest) do
		local playerCoords = GetEntityCoords(GetPlayerPed(source))
        local chestDistance = #(playerCoords - vec3(v.coords.x, v.coords.y, v.coords.z))
        if chestDistance <= 2.0 then
			if v.name and vRP.Request(source, "Você realmente deseja deletar todas as informações que correspondem ao baú " ..v.name .. "?","Sim","Não") then
				local consultItem = exports["oxmysql"]:query_async("SELECT dvalue FROM entitydata WHERE dkey = @dkey", { dkey = v.name })
				exports["oxmysql"]:query_async("DELETE FROM menu_chest WHERE name = @name", { name = v.name })
				SendManagerLog(source, "Remoção", "Chest", "**Nome:** " .. v.name .. " (in-game)")
				TriggerClientEvent("Notify", source, "verde", "Baú " .. v.name .. " foi deletado com sucesso!" , 5000)
				DeleteCacheChest(v.name)
			end
		end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHEST:CLEARCHEST
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("chest:clearChest")
AddEventHandler("chest:clearChest", function()
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return end
    local Identity = vRP.Identity(user_id)
    if not Identity then return end
    local fullName = Identity.name.. " ".. Identity.name2
	
	local consultChest = chestCache
    for k, v in pairs(consultChest) do
		local playerCoords = GetEntityCoords(GetPlayerPed(source))
        local chestDistance = #(playerCoords - vec3(v.coords.x, v.coords.y, v.coords.z))
        if chestDistance <= 2.0 then
			if v.name and vRP.Request(source, "Você realmente deseja limpar todos os itens que correspondem ao baú " ..v.name .. "?", "Sim", "Não") then
				local consultItem = vRP.GetSrvData(v.name)
				vRP._SetSrvData(v.name, {})
				SendManagerLog(source, "Remoção", "Chest", "**Nome:** " .. v.name .. " (itens limpos in-game)")
				TriggerClientEvent("Notify", source, "verde", "Baú " .. v.name .. " foi limpo com sucesso!" , 5000)
				
			end
		end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHEST:UPGRADESYSTEM
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("chest:upgradeSystem",function(chestName)
	local source = source
	local Passport = vRP.Passport(source)
	if not Passport then return end
	
	if chestCache[chestName] then
		local chestData = chestCache[chestName]
		local leaderPerm = (chestData.perm_lider and chestData.perm_lider ~= "") and chestData.perm_lider or chestData.perm
		local leaderLevel = chestData.level_lider or 3
		if vRP.HasGroup(Passport, leaderPerm, leaderLevel) then
			if vRP.Request(source,"Aumentar <b>25Kg</b> por <b>$"..parseFormat(100000).."</b> dólares?","Comprar","Cancelar") then
				if vRP.PaymentFull(Passport,100000) then
					exports["oxmysql"]:query_async("UPDATE menu_chest SET weight = weight + 25 WHERE name = @name", { name = chestName })
					SendManagerLog(source, "Alteração", "Chest", "**Nome:** " .. chestName .. " (upgrade +25Kg peso)")
					TriggerClientEvent("Notify",source,"verde","Compra concluída.",3000)
					UpdateCacheChest(chestName)
				else
					TriggerClientEvent("Notify",source,"vermelho","<b>Dólares</b> insuficientes.",5000)
				end
			end
		end
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHEST:CLEARSYSTEM
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("chest:clearSystem",function(chestName)
	local source = source
	local Passport = vRP.Passport(source)
	if not Passport then return end
	
	if chestCache[chestName] then
		local chestData = chestCache[chestName]
		local leaderPerm = (chestData.perm_lider and chestData.perm_lider ~= "") and chestData.perm_lider or chestData.perm
		local leaderLevel = chestData.level_lider or 3
		if vRP.HasGroup(Passport, leaderPerm, leaderLevel) then
			if vRP.Request(source, "Voce realmente deseja limpar o Bau " ..chestName .. "?", "Sim", "Não") then
				vRP._SetSrvData(chestName, {})
				SendManagerLog(source, "Remoção", "Chest", "**Nome:** " .. chestName .. " (itens limpos pelo líder)")
				TriggerClientEvent("Notify", source, "verde", "Você acaba de limpar todos o itens do bau " ..chestName ,5000)
			end
		end
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- SISTEMA DE CHUNKS
-----------------------------------------------------------------------------------------------------------------------------------------
local CHUNK_SIZE = 50 -- baús por lote
local CHUNK_DELAY = 100 -- ms entre lotes

function SanitizeCache(cache)
	local sanitized = {}
	for name, data in pairs(cache) do
		sanitized[name] = {
			name = data.name,
			coords = data.coords,
			weight = data.weight,
			perm = data.perm,
			level = data.level,
			mode = data.mode,
			webhook = data.webhook,
			webhook_lider = data.webhook_lider,
			id_permission = data.id_permission or "[]",
			perm_lider = data.perm_lider,
			level_lider = data.level_lider,
		}
	end
	return sanitized
end

function ChunkTable(table, chunkSize)
	local chunks = {}
	local currentChunk = {}
	local count = 0
	
	for key, value in pairs(table) do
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

function LoadCachePlayer(Source)
	local sanitized = SanitizeCache(chestCache)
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
			TriggerClientEvent("chest:loadChestChunk", target, chunk, isLast)
			Wait(CHUNK_DELAY)
		end
	end
end

function UpdateFullCache(Source)
	LoadCacheChest()
	Wait(500)
	if Source then
		LoadCachePlayer(Source)
	end
end

function UpdateCacheChest(chestName)
	local data = exports["oxmysql"]:query_async("SELECT * FROM menu_chest WHERE name = @name", { name = chestName })
	if not data or not data[1] then return end

	chestCache[chestName] = {
        name = chestName,
        coords = json.decode(data[1].coords),
        weight = data[1].weight,
        perm = data[1].perm,
        level = data[1].level,
        mode = data[1].mode,
        webhook = data[1].webhook,
        webhook_lider = data[1].webhook_lider,
        id_permission = (data[1].id_permission ~= nil and data[1].id_permission ~= "") and data[1].id_permission or "[]",
        perm_lider = (data[1].perm_lider ~= nil and data[1].perm_lider ~= "") and data[1].perm_lider or nil,
        level_lider = (data[1].level_lider ~= nil and data[1].level_lider >= 1) and data[1].level_lider or nil,
    }

    local sanitizedData = SanitizeCache({[chestName] = chestCache[chestName]})
    TriggerClientEvent("chest:updateChest", -1, sanitizedData[chestName])
end

function DeleteCacheChest(chestName)
	chestCache[chestName] = nil
	TriggerClientEvent("chest:deleteChest", -1, chestName)
end

function LoadCacheChest()
	local Cache = {}
	local rows = exports["oxmysql"]:querySync("SELECT * FROM menu_chest")
	Wait(2000)
	for _, data in pairs(rows) do
		local chestName = data.name
		Cache[chestName] = {
			name = chestName,
			coords = json.decode(data.coords),
			weight = data.weight,
			perm = data.perm,
			level = data.level,
			mode = data.mode,
			webhook = data.webhook,
			webhook_lider = data.webhook_lider,
			id_permission = (data.id_permission ~= nil and data.id_permission ~= "") and data.id_permission or "[]",
			perm_lider = (data.perm_lider ~= nil and data.perm_lider ~= "") and data.perm_lider or nil,
			level_lider = (data.level_lider ~= nil and data.level_lider >= 1) and data.level_lider or nil,
		}
	end
	chestCache = Cache 
	return true
end

function GetChestData(chestName)
	local cacheKey = chestName
	if string.sub(chestName, 1, 6) == "Chest:" then
		cacheKey = string.sub(chestName, 7) 
	end

	if string.sub(cacheKey, 1, 5) == "Lider" then
		cacheKey = string.sub(cacheKey, 6)
	end
	
	if not chestCache[cacheKey] then return end
	return chestCache[cacheKey]
end

function RefreshCacheForOrg(orgName)
	if not orgName or orgName == "" then return end
	for name, data in pairs(chestCache) do
		if data.perm == orgName then
			UpdateCacheChest(name)
		end
	end
end
exports("RefreshCacheForOrg", RefreshCacheForOrg)

-----------------------------------------------------------------------------------------------------------------------------------------
-- STARTUP E CONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
	Wait(2000)
	LoadCacheChest()
	Wait(500)
	LoadCachePlayer(-1)
	
	local count = 0
	for _ in pairs(chestCache) do
		count = count + 1
	end
	-- print("^2[CHEST]^7 Sistema de baús carregado com sucesso! Total: ^2"..count.."^7 baús.")
end)

AddEventHandler("Connect", function(user_id, source)
    LoadCachePlayer(source)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO ADMIN 
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("chestmenu", function(source)
	local Passport = vRP.Passport(source)
	if not Passport or not vRP.HasService(Passport, "Admin") or not vRP.HasGroup(Passport, "Admin", 3) then return end
	LoadCachePlayer(source)
	TriggerClientEvent("Notify", source, "verde", "Cache de baús recarregado!", 3000)
end)

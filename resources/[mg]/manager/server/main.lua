-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

local managerAPI = {}
Tunnel.bindInterface("manager", managerAPI)

function managerAPI.HasAdminPermission(source)
    local user_id = vRP.Passport(source)
    if not user_id then return false end
    return vRP.HasGroup(user_id, "Admin", 1) or vRP.HasGroup(user_id, "AcessoManager") or vRP.HasGroup(user_id, "Clevel")
end

RegisterNetEvent("manager:requestOpen")
AddEventHandler("manager:requestOpen", function()
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then
        TriggerClientEvent("Notify", source, "negado", "Você não tem permissão.", 5000)
        return
    end
    local hasPermission = vRP.HasGroup(user_id, "Admin", 1) or vRP.HasGroup(user_id, "AcessoManager") or vRP.HasGroup(user_id, "Clevel")
    if not hasPermission then
        TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar o manager.", 5000)
        return
    end
    TriggerClientEvent("manager:open", source)
end)

local lastCreationByPlayer = {}
local barbershopCache = {}
local skinshopCache = {}
local tattooCache = {}
local garageCache = {}
local garageLocates = {}
local atmCache = {}

local NOTIFY_RR = ""
local COOLDOWN_SEC = 10
local SAME_PLACE_DIST = 3.0
local CHUNK_SIZE = 75
local CHUNK_DELAY = 50

AddEventHandler("playerDropped", function()
    local source = source
    lastCreationByPlayer[source] = nil
end)

local function CheckCooldown(source)
    local now = os.time()
    local last = lastCreationByPlayer[source] or 0
    if now - last < COOLDOWN_SEC then
        local remain = COOLDOWN_SEC - (now - last)
        return false, "Aguarde " .. remain .. " segundos antes de criar novamente."
    end
    return true
end

local function SetCooldown(source)
    lastCreationByPlayer[source] = os.time()
end

local function CoordsDistance(x1, y1, z1, x2, y2, z2)
    return math.sqrt((x1 - x2) ^ 2 + (y1 - y2) ^ 2 + (z1 - z2) ^ 2)
end

local function HasCoordsInList(list, x, y, z)
    for _, r in ipairs(list) do
        local dist = CoordsDistance(x, y, z, r.x or 0, r.y or 0, r.z or 0)
        if dist < SAME_PLACE_DIST then return true end
    end
    return false
end

local function ToNumber(v, fallback)
    local n = tonumber(v)
    if not n then return fallback end
    return n
end

local function NormalizeName(name)
    if type(name) ~= "string" then return nil end
    local n = name:gsub("^%s+", ""):gsub("%s+$", "")
    if n == "" then return nil end
    return n:sub(1, 80)
end

local function SanitizePoint(row, pointType)
    local id = ToNumber(row.id, 0)
    if not id or id <= 0 then return nil end

    local defaultSprite = pointType == "barbershop" and 71 or (pointType == "tattooshop" and 75 or 73)
    local defaultColor = 13
    local defaultScale = 0.40

    return {
        id = id,
        x = ToNumber(row.x, 0.0),
        y = ToNumber(row.y, 0.0),
        z = ToNumber(row.z, 0.0),
        name = NormalizeName(row.name),
        permission = row.permission and tostring(row.permission) or nil,
        blip_enabled = ToNumber(row.blip_enabled, 1) == 1,
        blip_sprite = ToNumber(row.blip_sprite, defaultSprite),
        blip_color = ToNumber(row.blip_color, defaultColor),
        blip_scale = ToNumber(row.blip_scale, defaultScale)
    }
end

local function CacheToArray(cache)
    local list = {}
    for _, data in pairs(cache) do
        list[#list + 1] = data
    end
    table.sort(list, function(a, b) return (a.id or 0) < (b.id or 0) end)
    return list
end

local function ChunkArray(list, chunkSize)
    local chunks = {}
    local i = 1
    while i <= #list do
        local chunk = {}
        local max = math.min(i + chunkSize - 1, #list)
        for j = i, max do
            chunk[#chunk + 1] = list[j]
        end
        chunks[#chunks + 1] = chunk
        i = max + 1
    end
    return chunks
end

local function SendChunkedList(target, clearEventName, chunkEventName, list)
    TriggerClientEvent(clearEventName, target)
    local chunks = ChunkArray(list, CHUNK_SIZE)
    if #chunks == 0 then
        TriggerClientEvent(chunkEventName, target, {}, true)
        return
    end
    for i, chunk in ipairs(chunks) do
        TriggerClientEvent(chunkEventName, target, chunk, i == #chunks)
        Wait(CHUNK_DELAY)
    end
end

local function LoadBarbershopCache()
    local rows = exports["oxmysql"]:querySync("SELECT * FROM menu_barbershops")
    local cache = {}
    for _, row in ipairs(rows or {}) do
        local data = SanitizePoint(row, "barbershop")
        if data then cache[data.id] = data end
    end
    barbershopCache = cache
end

local function LoadSkinshopCache()
    local rows = exports["oxmysql"]:querySync("SELECT * FROM menu_skinshops")
    local cache = {}
    for _, row in ipairs(rows or {}) do
        local data = SanitizePoint(row, "skinshop")
        if data then cache[data.id] = data end
    end
    skinshopCache = cache
end

local function LoadTattooCache()
    local rows = exports["oxmysql"]:querySync("SELECT * FROM menu_tattooshops")
    local cache = {}
    for _, row in ipairs(rows or {}) do
        local data = SanitizePoint(row, "tattooshop")
        if data then cache[data.id] = data end
    end
    tattooCache = cache
end

local function GetNextId(cache)
    local nextId = 1
    for id, _ in pairs(cache) do
        if id >= nextId then nextId = id + 1 end
    end
    return nextId
end

local function BroadcastBarbershopUpsert(data)
    TriggerClientEvent("manager:upsertBarbershopPoint", -1, data)
end

local function BroadcastBarbershopDelete(id)
    TriggerClientEvent("manager:deleteBarbershopPoint", -1, id)
end

local function BroadcastSkinshopUpsert(data)
    TriggerClientEvent("manager:upsertSkinshopPoint", -1, data)
end

local function BroadcastSkinshopDelete(id)
    TriggerClientEvent("manager:deleteSkinshopPoint", -1, id)
end

local function BroadcastTattooUpsert(data)
    TriggerClientEvent("manager:upsertTattooPoint", -1, data)
end

local function BroadcastTattooDelete(id)
    TriggerClientEvent("manager:deleteTattooPoint", -1, id)
end

local function SendManagerLog(source, action, entity, details, webhookKey)
    local user_id = vRP and vRP.Passport(source)
    if not user_id then return end
    local identity = vRP.Identity(user_id)
    local identityStr = identity and (identity.name .. " " .. identity.name2) or "N/A"
    local msg = "**Ação:** " .. action .. "\n**Entidade:** " .. entity .. "\n**Passaporte:** " .. user_id ..
        "\n**Identidade:** " .. identityStr .. "\n" .. details ..
        os.date("\n**Data/Hora:** %d/%m/%Y %H:%M:%S")
    exports["vrp"]:Embed(webhookKey or "ManagerUpdates", msg)
end

local GARAGE_ACTION_COOLDOWN = 3
local lastGarageActionBySource = {}

local function CanUseGarageManager(source)
    local now = os.time()
    local last = lastGarageActionBySource[source] or 0
    if now - last < GARAGE_ACTION_COOLDOWN then
        local remain = GARAGE_ACTION_COOLDOWN - (now - last)
        TriggerClientEvent("Notify", source, "negado", "Aguarde " .. remain .. "s para usar novamente.", 5000)
        return false
    end
    lastGarageActionBySource[source] = now
    return true
end

AddEventHandler("playerDropped", function()
    local source = source
    lastGarageActionBySource[source] = nil
end)

RegisterNetEvent("manager:getBarbershops")
AddEventHandler("manager:getBarbershops", function()
    local source = source
    TriggerClientEvent("manager:receiveBarbershops", source, CacheToArray(barbershopCache))
end)

RegisterNetEvent("manager:createBarbershop")
AddEventHandler("manager:createBarbershop", function(data)
    local source = source
    if not vRP or not vRP.Passport(source) then return end
    local okCd, msgCd = CheckCooldown(source)
    if not okCd then TriggerClientEvent("Notify", source, "negado", msgCd, 5000); return end
    if not data or not data.x or not data.y or not data.z then
        TriggerClientEvent("Notify", source, "negado", "Dados inválidos (coords).", 5000); return
    end
    local x, y, z = tonumber(data.x), tonumber(data.y), tonumber(data.z)
    if not x or not y or not z then TriggerClientEvent("Notify", source, "negado", "Coordenadas inválidas.", 5000); return end
    local list = CacheToArray(barbershopCache)
    if HasCoordsInList(list, x, y, z) then
        TriggerClientEvent("Notify", source, "negado", "Já existe uma barbearia nessa localização.", 5000); return
    end
    local id = GetNextId(barbershopCache)
    local name = NormalizeName(data.name)
    local perm = data.perm and tostring(data.perm):sub(1, 80) or nil

    exports["oxmysql"]:query_async(
        "INSERT INTO menu_barbershops (id,x,y,z,name,permission,blip_enabled,blip_sprite,blip_color,blip_scale) VALUES (@id,@x,@y,@z,@name,@permission,@blip_enabled,@blip_sprite,@blip_color,@blip_scale)",
        {
            id = id, x = x, y = y, z = z, name = name, permission = perm,
            blip_enabled = 1, blip_sprite = 71, blip_color = 13, blip_scale = 0.40
        }
    )

    local dataPoint = {
        id = id, x = x, y = y, z = z, name = name, permission = perm,
        blip_enabled = true, blip_sprite = 71, blip_color = 13, blip_scale = 0.40
    }
    barbershopCache[id] = dataPoint
    if not barbershopCache[id] then
        TriggerClientEvent("Notify", source, "negado", "Erro ao salvar.", 5000); return
    end

    SetCooldown(source)
    SendManagerLog(source, "Criação", "Barbershop", "**ID:** " .. id .. "\n**Coords:** " .. x .. ", " .. y .. ", " .. z .. "\n**Perm:** " .. (data.perm or ""), "ManagerBarbershop")
    TriggerClientEvent("Notify", source, "sucesso", "Barbershop adicionado. " .. NOTIFY_RR, 5000)
    TriggerClientEvent("manager:receiveBarbershops", source, CacheToArray(barbershopCache))
    BroadcastBarbershopUpsert(dataPoint)
end)

RegisterNetEvent("manager:teleportTo")
AddEventHandler("manager:teleportTo", function(data)
	local source = source
	if not data or not data.type then return end
	if data.type == "barbershop" and data.id then
        local id = tonumber(data.id)
        local r = id and barbershopCache[id] or nil
        if r then
            local c = { x = r.x or 0, y = r.y or 0, z = (r.z or 0) + 1.0 }
            TriggerClientEvent("manager:doTeleport", source, c)
            return
        end
	elseif data.type == "skinshop" and data.id then
        local id = tonumber(data.id)
        local r = id and skinshopCache[id] or nil
        if r then
            local c = { x = r.x or 0, y = r.y or 0, z = (r.z or 0) + 1.0 }
            TriggerClientEvent("manager:doTeleport", source, c)
            return
        end
    elseif data.type == "tattooshop" and data.id then
        local id = tonumber(data.id)
        local r = id and tattooCache[id] or nil
        if r then
            local c = { x = r.x or 0, y = r.y or 0, z = (r.z or 0) + 1.0 }
            TriggerClientEvent("manager:doTeleport", source, c)
            return
        end
    elseif data.type == "atm" and data.id then
        local id = tonumber(data.id)
        local r = id and atmCache[id] or nil
        if r then
            local c = { x = r.x or 0, y = r.y or 0, z = (r.z or 0) + 1.0 }
            TriggerClientEvent("manager:doTeleport", source, c)
            return
        end
    elseif data.type == "garage" and data.id then
        if not garageCache then
            -- print("^1[MANAGER ERROR]^7 garageCache não inicializado!")
            return
        end
        local id = tostring(data.id)
        local r = garageCache[id]
        if r and r.coords then
            local c = { x = r.coords.x or 0, y = r.coords.y or 0, z = (r.coords.z or 0) + 1.0 }
            TriggerClientEvent("manager:doTeleport", source, c)
            return
        end
	end
end)

RegisterNetEvent("manager:updateBarbershopName")
AddEventHandler("manager:updateBarbershopName", function(data)
    local source = source
    if not vRP or not vRP.Passport(source) then return end
    if not data or not data.id then TriggerClientEvent("Notify", source, "negado", "Dados inválidos.", 5000); return end
    local id = tonumber(data.id)
    if not id then TriggerClientEvent("Notify", source, "negado", "ID inválido.", 5000); return end
    if not barbershopCache[id] then TriggerClientEvent("Notify", source, "negado", "Barbearia não encontrada.", 5000); return end
    local name = NormalizeName(data.name)

    exports["oxmysql"]:query_async("UPDATE menu_barbershops SET name = @name WHERE id = @id", {
        id = id,
        name = name
    })

    barbershopCache[id].name = name
    if not barbershopCache[id] then
        TriggerClientEvent("Notify", source, "negado", "Erro ao atualizar nome.", 5000); return
    end
    TriggerClientEvent("Notify", source, "sucesso", "Nome do blip atualizado. " .. NOTIFY_RR, 5000)
    TriggerClientEvent("manager:receiveBarbershops", source, CacheToArray(barbershopCache))
    BroadcastBarbershopUpsert(barbershopCache[id])
end)

RegisterNetEvent("manager:deleteBarbershop")
AddEventHandler("manager:deleteBarbershop", function(id)
    local source = source
    if not vRP or not vRP.Passport(source) then return end
    id = tonumber(id)
    if not id then TriggerClientEvent("Notify", source, "negado", "ID inválido.", 5000); return end
    if not barbershopCache[id] then TriggerClientEvent("Notify", source, "negado", "Barbearia não encontrada.", 5000); return end

    exports["oxmysql"]:query_async("DELETE FROM menu_barbershops WHERE id = @id", { id = id })
    barbershopCache[id] = nil
    if barbershopCache[id] then
        TriggerClientEvent("Notify", source, "negado", "Erro ao remover.", 5000); return
    end

    SendManagerLog(source, "Remoção", "Barbershop", "**ID:** " .. id, "ManagerBarbershop")
    TriggerClientEvent("Notify", source, "sucesso", "Barbearia removida. " .. NOTIFY_RR, 5000)
    TriggerClientEvent("manager:receiveBarbershops", source, CacheToArray(barbershopCache))
    BroadcastBarbershopDelete(id)
end)

RegisterNetEvent("manager:getSkinshops")
AddEventHandler("manager:getSkinshops", function()
    local source = source
    TriggerClientEvent("manager:receiveSkinshops", source, CacheToArray(skinshopCache))
end)

RegisterNetEvent("manager:createSkinshop")
AddEventHandler("manager:createSkinshop", function(data)
    local source = source
    if not vRP or not vRP.Passport(source) then return end
    local okCd, msgCd = CheckCooldown(source)
    if not okCd then TriggerClientEvent("Notify", source, "negado", msgCd, 5000); return end
    if not data or not data.x or not data.y or not data.z then
        TriggerClientEvent("Notify", source, "negado", "Dados inválidos (coords).", 5000); return
    end
    local x, y, z = tonumber(data.x), tonumber(data.y), tonumber(data.z)
    if not x or not y or not z then TriggerClientEvent("Notify", source, "negado", "Coordenadas inválidas.", 5000); return end
    local list = CacheToArray(skinshopCache)
    if HasCoordsInList(list, x, y, z) then
        TriggerClientEvent("Notify", source, "negado", "Já existe uma loja de roupas nessa localização.", 5000); return
    end
    local id = GetNextId(skinshopCache)
    local name = NormalizeName(data.name)

    exports["oxmysql"]:query_async(
        "INSERT INTO menu_skinshops (id,x,y,z,name,permission,blip_enabled,blip_sprite,blip_color,blip_scale) VALUES (@id,@x,@y,@z,@name,@permission,@blip_enabled,@blip_sprite,@blip_color,@blip_scale)",
        {
            id = id, x = x, y = y, z = z, name = name, permission = nil,
            blip_enabled = 1, blip_sprite = 73, blip_color = 13, blip_scale = 0.40
        }
    )

    local dataPoint = {
        id = id, x = x, y = y, z = z, name = name, permission = nil,
        blip_enabled = true, blip_sprite = 73, blip_color = 13, blip_scale = 0.40
    }
    skinshopCache[id] = dataPoint
    if not skinshopCache[id] then
        TriggerClientEvent("Notify", source, "negado", "Erro ao salvar.", 5000); return
    end

    SetCooldown(source)
    SendManagerLog(source, "Criação", "Skinshop", "**ID:** " .. id .. "\n**Coords:** " .. x .. ", " .. y .. ", " .. z, "ManagerSkinshop")
    TriggerClientEvent("Notify", source, "sucesso", "Skinshop adicionado. " .. NOTIFY_RR, 5000)
    TriggerClientEvent("manager:receiveSkinshops", source, CacheToArray(skinshopCache))
    BroadcastSkinshopUpsert(dataPoint)
end)

RegisterNetEvent("manager:updateSkinshopName")
AddEventHandler("manager:updateSkinshopName", function(data)
    local source = source
    if not vRP or not vRP.Passport(source) then return end
    if not data or not data.id then TriggerClientEvent("Notify", source, "negado", "Dados inválidos.", 5000); return end
    local id = tonumber(data.id)
    if not id then TriggerClientEvent("Notify", source, "negado", "ID inválido.", 5000); return end
    if not skinshopCache[id] then TriggerClientEvent("Notify", source, "negado", "Loja não encontrada.", 5000); return end
    local name = NormalizeName(data.name)

    exports["oxmysql"]:query_async("UPDATE menu_skinshops SET name = @name WHERE id = @id", {
        id = id,
        name = name
    })

    skinshopCache[id].name = name
    if not skinshopCache[id] then
        TriggerClientEvent("Notify", source, "negado", "Erro ao atualizar nome.", 5000); return
    end
    TriggerClientEvent("Notify", source, "sucesso", "Nome do blip atualizado. " .. NOTIFY_RR, 5000)
    TriggerClientEvent("manager:receiveSkinshops", source, CacheToArray(skinshopCache))
    BroadcastSkinshopUpsert(skinshopCache[id])
end)

RegisterNetEvent("manager:deleteSkinshop")
AddEventHandler("manager:deleteSkinshop", function(id)
    local source = source
    if not vRP or not vRP.Passport(source) then return end
    id = tonumber(id)
    if not id then TriggerClientEvent("Notify", source, "negado", "ID inválido.", 5000); return end
    if not skinshopCache[id] then TriggerClientEvent("Notify", source, "negado", "Loja não encontrada.", 5000); return end

    exports["oxmysql"]:query_async("DELETE FROM menu_skinshops WHERE id = @id", { id = id })
    skinshopCache[id] = nil
    if skinshopCache[id] then
        TriggerClientEvent("Notify", source, "negado", "Erro ao remover.", 5000); return
    end

    SendManagerLog(source, "Remoção", "Skinshop", "**ID:** " .. id, "ManagerSkinshop")
    TriggerClientEvent("Notify", source, "sucesso", "Skinshop removido. " .. NOTIFY_RR, 5000)
    TriggerClientEvent("manager:skinshopDeleted", source, id)
    TriggerClientEvent("manager:receiveSkinshops", source, CacheToArray(skinshopCache))
    BroadcastSkinshopDelete(id)
end)

RegisterNetEvent("manager:getTattooShops")
AddEventHandler("manager:getTattooShops", function()
    local source = source
    TriggerClientEvent("manager:receiveTattooShops", source, CacheToArray(tattooCache))
end)

RegisterNetEvent("manager:createTattooShop")
AddEventHandler("manager:createTattooShop", function(data)
    local source = source
    if not vRP or not vRP.Passport(source) then return end
    local okCd, msgCd = CheckCooldown(source)
    if not okCd then TriggerClientEvent("Notify", source, "negado", msgCd, 5000); return end
    if not data or not data.x or not data.y or not data.z then
        TriggerClientEvent("Notify", source, "negado", "Dados inválidos (coords).", 5000); return
    end

    local x, y, z = tonumber(data.x), tonumber(data.y), tonumber(data.z)
    if not x or not y or not z then TriggerClientEvent("Notify", source, "negado", "Coordenadas inválidas.", 5000); return end

    local list = CacheToArray(tattooCache)
    if HasCoordsInList(list, x, y, z) then
        TriggerClientEvent("Notify", source, "negado", "Já existe um tattoo nessa localização.", 5000); return
    end

    local id = GetNextId(tattooCache)
    local name = NormalizeName(data.name)
    local perm = data.permission and tostring(data.permission):sub(1, 80) or nil

    exports["oxmysql"]:query_async(
        "INSERT INTO menu_tattooshops (id,x,y,z,name,permission,blip_enabled,blip_sprite,blip_color,blip_scale) VALUES (@id,@x,@y,@z,@name,@permission,@blip_enabled,@blip_sprite,@blip_color,@blip_scale)",
        {
            id = id, x = x, y = y, z = z, name = name, permission = perm,
            blip_enabled = 1, blip_sprite = 75, blip_color = 13, blip_scale = 0.40
        }
    )

    local dataPoint = {
        id = id, x = x, y = y, z = z, name = name, permission = perm,
        blip_enabled = true, blip_sprite = 75, blip_color = 13, blip_scale = 0.40
    }
    tattooCache[id] = dataPoint

    SetCooldown(source)
    SendManagerLog(source, "Criação", "TattooShop", "**ID:** " .. id .. "\n**Coords:** " .. x .. ", " .. y .. ", " .. z, "ManagerUpdates")
    TriggerClientEvent("Notify", source, "sucesso", "TattooShop adicionado. " .. NOTIFY_RR, 5000)
    TriggerClientEvent("manager:receiveTattooShops", source, CacheToArray(tattooCache))
    BroadcastTattooUpsert(dataPoint)
end)

RegisterNetEvent("manager:updateTattooShopName")
AddEventHandler("manager:updateTattooShopName", function(data)
    local source = source
    if not vRP or not vRP.Passport(source) then return end
    if not data or not data.id then TriggerClientEvent("Notify", source, "negado", "Dados inválidos.", 5000); return end

    local id = tonumber(data.id)
    if not id then TriggerClientEvent("Notify", source, "negado", "ID inválido.", 5000); return end
    if not tattooCache[id] then TriggerClientEvent("Notify", source, "negado", "TattooShop não encontrado.", 5000); return end

    local name = NormalizeName(data.name)
    exports["oxmysql"]:query_async("UPDATE menu_tattooshops SET name = @name WHERE id = @id", {
        id = id,
        name = name
    })

    tattooCache[id].name = name
    TriggerClientEvent("Notify", source, "sucesso", "Nome do tattoo atualizado. " .. NOTIFY_RR, 5000)
    TriggerClientEvent("manager:receiveTattooShops", source, CacheToArray(tattooCache))
    BroadcastTattooUpsert(tattooCache[id])
end)

RegisterNetEvent("manager:deleteTattooShop")
AddEventHandler("manager:deleteTattooShop", function(id)
    local source = source
    if not vRP or not vRP.Passport(source) then return end
    id = tonumber(id)
    if not id then TriggerClientEvent("Notify", source, "negado", "ID inválido.", 5000); return end
    if not tattooCache[id] then TriggerClientEvent("Notify", source, "negado", "TattooShop não encontrado.", 5000); return end

    exports["oxmysql"]:query_async("DELETE FROM menu_tattooshops WHERE id = @id", { id = id })
    tattooCache[id] = nil

    SendManagerLog(source, "Remoção", "TattooShop", "**ID:** " .. id, "ManagerUpdates")
    TriggerClientEvent("Notify", source, "sucesso", "TattooShop removido. " .. NOTIFY_RR, 5000)
    TriggerClientEvent("manager:tattooShopDeleted", source, id)
    TriggerClientEvent("manager:receiveTattooShops", source, CacheToArray(tattooCache))
    BroadcastTattooDelete(id)
end)

RegisterNetEvent("manager:requestShopPoints")
AddEventHandler("manager:requestShopPoints", function()
    local source = source
    SendChunkedList(source, "manager:clearBarbershopPoints", "manager:loadBarbershopChunk", CacheToArray(barbershopCache))
    SendChunkedList(source, "manager:clearSkinshopPoints", "manager:loadSkinshopChunk", CacheToArray(skinshopCache))
    SendChunkedList(source, "manager:clearTattooPoints", "manager:loadTattooChunk", CacheToArray(tattooCache))
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGE SYSTEM
-----------------------------------------------------------------------------------------------------------------------------------------

local GARAGE_CHUNK_SIZE = 50
local GARAGE_CHUNK_DELAY = 100

local function IsReservedGarageId(id)
    local numericId = tonumber(id)
    return numericId ~= nil and numericId >= 1 and numericId <= 6
end

local function GetNextGarageId()
    local nextId = 7

    for id, _ in pairs(garageCache) do
        local numericId = tonumber(id)
        if numericId and numericId >= nextId then
            nextId = numericId + 1
        end
    end

    while garageCache[tostring(nextId)] do
        nextId = nextId + 1
    end

    return tostring(nextId)
end

local function LoadGarageCache()
    local Cache = {}
    local rows = exports["oxmysql"]:querySync("SELECT * FROM menu_garages")
    if not rows then return true end

    for _, data in pairs(rows) do
        local id = tostring(data.id)
        local coords = { x = 0, y = 0, z = 0 }
        if data.coords then
            local ok, decoded = pcall(json.decode, data.coords)
            if ok and decoded and decoded.x and decoded.y and decoded.z then
                coords = decoded
            end
        end
        local spawns = {}
        if data.spawns then
            local ok, decoded = pcall(json.decode, data.spawns)
            if ok and decoded and type(decoded) == "table" then
                spawns = decoded
            end
        end
        local vehicles = {}
        if data.vehicles then
            local ok, decoded = pcall(json.decode, data.vehicles)
            if ok and decoded and type(decoded) == "table" then
                vehicles = decoded
            end
        end
        Cache[id] = {
            id = id,
            coords = coords,
            spawns = spawns,
            name = data.name or "Garage",
            payment = data.payment == 1,
            level = tonumber(data.level) or 1,
            perm = data.perm or "",
            vehicles = vehicles,
            type = "Manager",
        }
        garageLocates[id] = {
            name = data.name or "Garage",
            payment = data.payment == 1,
            perm = data.perm or "",
            level = tonumber(data.level) or 1,
            vehicles = vehicles,
            type = "Manager",
        }
    end
    garageCache = Cache
    return true
end

local function SanitizeGarageCache(cache)
    local sanitized = {}
    for id, data in pairs(cache) do
        if data and data.coords and data.coords.x and data.coords.y and data.coords.z then
            local spawns = (data.spawns and type(data.spawns) == "table") and data.spawns or {}
            sanitized[id] = {
                x = data.coords.x,
                y = data.coords.y,
                z = data.coords.z,
                spawns = spawns,
                type = data.type or "Manager",
            }
        end
    end
    return sanitized
end

local function ChunkTable(tbl, chunkSize)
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

local function LoadGaragePlayer(Source)
    local sanitized = SanitizeGarageCache(garageCache)
    local chunks = ChunkTable(sanitized, GARAGE_CHUNK_SIZE)
    local targets = {}
    if Source == -1 then
        local Players = vRP.Players()
        for _, playerSource in pairs(Players) do
            if playerSource then targets[#targets + 1] = playerSource end
        end
    else
        targets[#targets + 1] = Source
    end
    for _, target in pairs(targets) do
        TriggerClientEvent("garages:clearGarages", target)
        for i, chunk in ipairs(chunks) do
            local isLast = (i == #chunks)
            TriggerClientEvent("garages:loadGarageChunk", target, chunk, isLast)
            Wait(GARAGE_CHUNK_DELAY)
        end
    end
end

local function BroadcastGarageUpsert(data)
    if not data or not data.id or not data.coords then return end
    TriggerClientEvent("garages:updateGarage", -1, {
        id = data.id,
        x = data.coords.x,
        y = data.coords.y,
        z = data.coords.z,
        spawns = data.spawns or {}
    })
end

local function BroadcastGarageDelete(id)
    TriggerClientEvent("garages:deleteGarage", -1, id)
end

local function _countTable(t)
    local c = 0
    for _ in pairs(t) do c = c + 1 end
    return c
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:CREATEGARAGE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:createGarage")
AddEventHandler("manager:createGarage", function(data)
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return end
    if not CanUseGarageManager(source) then return end
    if not data or not data.name or data.name == "" then
        TriggerClientEvent("Notify", source, "negado", "Informe um nome válido.", 5000)
        return
    end
    local name = data.name:gsub("%s+", "")
    local blipCoords = data.blipCoords
    local ped = GetPlayerPed(source)
    local spawnCoords = data.spawnCoords
    local coords
    if blipCoords and #blipCoords >= 3 and (blipCoords[1] ~= 0 or blipCoords[2] ~= 0 or blipCoords[3] ~= 0) then
        coords = { x = blipCoords[1], y = blipCoords[2], z = blipCoords[3] }
    else
        if not ped or not DoesEntityExist(ped) then
            TriggerClientEvent("Notify", source, "negado", "Não foi possível obter sua posição.", 5000)
            return
        end
        local c = GetEntityCoords(ped)
        coords = { x = c.x, y = c.y, z = c.z }
    end
    if not spawnCoords or #spawnCoords < 1 then
        TriggerClientEvent("Notify", source, "negado", "Adicione pelo menos um spawn.", 5000)
        return
    end
    local spawns = {}
    for i, s in ipairs(spawnCoords) do
        if #s >= 4 then
            local x, y, z, h = s[1], s[2], s[3], s[4]
            if i == 1 and x == 0 and y == 0 and z == 0 and ped and DoesEntityExist(ped) then
                local c = GetEntityCoords(ped)
                local heading = GetEntityHeading(ped)
                x, y, z, h = c.x, c.y, c.z, heading
            end
            spawns[tostring(i)] = { x, y, z, h }
        end
    end
    if next(spawns) == nil then
        TriggerClientEvent("Notify", source, "negado", "Adicione pelo menos um spawn.", 5000)
        return
    end
    local requestedId = data.id and tostring(data.id):gsub("^%s*(.-)%s*$", "%1") or ""
    local id = requestedId ~= "" and requestedId or GetNextGarageId()

    if IsReservedGarageId(id) then
        TriggerClientEvent("Notify", source, "negado", "Os IDs de 1 a 6 são reservados pelas garagens estáticas.", 5000)
        return
    end

    if garageCache[id] then
        TriggerClientEvent("Notify", source, "negado", "Já existe uma garagem com este ID.", 5000)
        return
    end
    local perm = data.isPublic and "" or (data.perm or "")
    local vehicles = {}
    if data.vehicles and type(data.vehicles) == "table" then
        for _, v in ipairs(data.vehicles) do
            local s = v and tostring(v):gsub("^%s*(.-)%s*$", "%1") or ""
            if s ~= "" then
                vehicles[#vehicles + 1] = s
            end
        end
    end
    exports["oxmysql"]:query_async(
        "INSERT INTO menu_garages (id, coords, spawns, name, payment, level, perm, vehicles) VALUES (@id, @coords, @spawns, @name, 0, 1, @perm, @vehicles)",
        { id = id, coords = json.encode(coords), spawns = json.encode(spawns), name = name, perm = perm, vehicles = json.encode(vehicles) }
    )
    garageCache[id] = { id = id, coords = coords, spawns = spawns, name = name, payment = false, level = 1, perm = perm, vehicles = vehicles, type = "Manager" }
    garageLocates[id] = { name = name, payment = false, perm = perm, level = 1, vehicles = vehicles, type = "Manager" }
    local spawnCount = 0
    for _ in pairs(spawns) do spawnCount = spawnCount + 1 end
    SendManagerLog(source, "Criação", "Garage", "**ID:** " .. id .. "\n**Nome:** " .. name .. "\n**Perm:** " .. (perm or "") .. "\n**Spawns:** " .. spawnCount .. "\n**Coords:** " .. coords.x .. ", " .. coords.y .. ", " .. coords.z, "ManagerGarages")
    TriggerClientEvent("Notify", source, "sucesso", "Garagem criada com sucesso!", 5000)
    TriggerClientEvent("manager:close", source)
    TriggerEvent("garages:serverUpdateGarage", {
        id = id,
        coords = coords,
        spawns = spawns,
        name = name,
        perm = perm,
        level = 1,
        vehicles = vehicles
    })
    LoadGaragePlayer(-1)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:GETGARAGES
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:getGarages")
AddEventHandler("manager:getGarages", function()
    local source = source
    local list = {}
    for id, data in pairs(garageCache) do
        list[#list + 1] = {
            id = id,
            name = data.name,
            coords = data.coords,
            spawnCount = data.spawns and type(data.spawns) == "table" and _countTable(data.spawns) or 0,
            perm = data.perm or "",
            level = data.level or 1,
            vehicles = data.vehicles or {},
        }
    end
    table.sort(list, function(a, b) return tostring(a.id) < tostring(b.id) end)
    TriggerClientEvent("manager:receiveGarages", source, list)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:UPDATEGARAGE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:updateGarage")
AddEventHandler("manager:updateGarage", function(data)
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return end
    if not CanUseGarageManager(source) then return end
    local id = data.id and tostring(data.id)
    if not id or not garageCache[id] then
        TriggerClientEvent("Notify", source, "negado", "Garagem não encontrada.", 5000)
        return
    end
    local coords = garageCache[id].coords
    local spawns = garageCache[id].spawns
    if not data.keepPosition and data.coords then
        if data.coords == "current" or (type(data.coords) == "string" and data.coords:lower() == "current") then
            local ped = GetPlayerPed(source)
            if ped and DoesEntityExist(ped) then
                local c = GetEntityCoords(ped)
                coords = { x = c.x, y = c.y, z = c.z }
            end
        elseif type(data.coords) == "table" and data.coords.x and data.coords.y and data.coords.z then
            coords = { x = data.coords.x, y = data.coords.y, z = data.coords.z }
        end
    end
    if data.spawns and type(data.spawns) == "table" and next(data.spawns) then
        spawns = data.spawns
    end
    local name = data.name and data.name:gsub("%s+", "") or garageCache[id].name
    local perm = type(data.perm) == "string" and data.perm or garageCache[id].perm
    local level = tonumber(data.level) or garageCache[id].level
    local vehicles = garageCache[id].vehicles or {}
    if data.vehicles and type(data.vehicles) == "table" then
        vehicles = {}
        for _, v in ipairs(data.vehicles) do
            if v and tostring(v):gsub("%s+", "") ~= "" then
                vehicles[#vehicles + 1] = tostring(v):gsub("^%s*(.-)%s*$", "%1")
            end
        end
    end
    exports["oxmysql"]:query_async(
        "UPDATE menu_garages SET coords=@coords, spawns=@spawns, name=@name, level=@level, perm=@perm, vehicles=@vehicles WHERE id=@id",
        { id = id, coords = json.encode(coords), spawns = json.encode(spawns), name = name, level = level, perm = perm, vehicles = json.encode(vehicles) }
    )
    garageCache[id] = { id = id, coords = coords, spawns = spawns, name = name, payment = garageCache[id].payment, level = level, perm = perm, vehicles = vehicles, type = "Manager" }
    garageLocates[id] = { name = name, payment = garageCache[id].payment, perm = perm, level = level, vehicles = vehicles, type = "Manager" }
    SendManagerLog(source, "Alteração", "Garage", "**ID:** " .. id .. "\n**Nome:** " .. name .. "\n**Perm:** " .. (perm or "") .. "\n**Level:** " .. level .. "\n**Coords:** " .. coords.x .. ", " .. coords.y .. ", " .. coords.z, "ManagerGarages")
    TriggerClientEvent("Notify", source, "sucesso", "Garagem atualizada!", 5000)
    TriggerClientEvent("manager:garageUpdated", source, garageCache[id])
    TriggerEvent("garages:serverUpdateGarage", {
        id = id,
        coords = coords,
        spawns = spawns,
        name = name,
        perm = perm,
        level = level,
        vehicles = vehicles
    })
    LoadGaragePlayer(-1)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:DELETEGARAGE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:deleteGarage")
AddEventHandler("manager:deleteGarage", function(id)
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return end
    if not CanUseGarageManager(source) then return end
    id = tostring(id)
    if not id or id == "" or not garageCache[id] then
        TriggerClientEvent("Notify", source, "negado", "Garagem não encontrada.", 5000)
        return
    end
    TriggerClientEvent("manager:close", source)
    if not vRP.Request(source, "Deletar a garagem <b>" .. id .. "</b>? Esta ação não pode ser desfeita.", "Sim", "Não") then
        TriggerClientEvent("Notify", source, "negado", "Cancelado.", 3000)
        TriggerClientEvent("manager:open", source)
        return
    end
    exports["oxmysql"]:query_async("DELETE FROM menu_garages WHERE id = @id", { id = id })
    garageCache[id] = nil
    garageLocates[id] = nil
    SendManagerLog(source, "Remoção", "Garage", "**ID:** " .. id, "ManagerGarages")
    TriggerClientEvent("Notify", source, "sucesso", "Garagem deletada!", 5000)
    TriggerClientEvent("manager:garageDeleted", source, id)
    TriggerClientEvent("garages:deleteGarage", -1, id)
    TriggerEvent("garages:serverDeleteGarage", id)
    TriggerClientEvent("manager:open", source)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:TELEPORTTO 
-----------------------------------------------------------------------------------------------------------------------------------------
local originalTeleportTo = nil
AddEventHandler("onResourceStart", function(resourceName)
    if resourceName == GetCurrentResourceName() then
        originalTeleportTo = nil
    end
end)

local _teleportToHandler = nil
RegisterNetEvent("manager:teleportToGarage")
AddEventHandler("manager:teleportToGarage", function(data)
    if data.type ~= "garage" then return end
    local source = source
    local id = data.id and tostring(data.id)
    if not id or not garageCache[id] then return end
    local c = garageCache[id].coords
    if not c or not c.x or not c.y or not c.z then return end
    local user_id = vRP and vRP.Passport(source)
    if user_id then
        SendManagerLog(source, "Teleporte", "Garage", "**ID:** " .. id .. "\n**Nome:** " .. (garageCache[id].name or id) .. "\n**Destino:** " .. c.x .. ", " .. c.y .. ", " .. c.z, "ManagerGarages")
    end
    TriggerClientEvent("manager:doTeleport", source, { x = c.x, y = c.y, z = c.z })
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- ATM CACHE
-----------------------------------------------------------------------------------------------------------------------------------------
local function LoadAtmCache()
    local rows = exports["oxmysql"]:querySync("SELECT * FROM manager_atms") or {}
    local cache = {}
    for _, row in ipairs(rows) do
        local id = tonumber(row.id)
        if id then
            cache[id] = { id = id, x = tonumber(row.x) or 0, y = tonumber(row.y) or 0, z = tonumber(row.z) or 0, name = row.name or nil }
        end
    end
    atmCache = cache
end

local function AtmCacheToArray()
    local list = {}
    for _, v in pairs(atmCache) do
        list[#list + 1] = v
    end
    return list
end

local function LoadAtmPlayer(Source)
    local list = AtmCacheToArray()
    local chunks = ChunkArray(list, CHUNK_SIZE)
    local targets = {}
    if Source == -1 then
        local Players = vRP.Players()
        for _, playerSource in pairs(Players) do
            if playerSource then targets[#targets + 1] = playerSource end
        end
    else
        targets[#targets + 1] = Source
    end
    for _, target in pairs(targets) do
        TriggerClientEvent("manager:clearAtms", target)
        if #chunks == 0 then
            TriggerClientEvent("manager:loadAtmChunk", target, {}, true)
        else
            for i, chunk in ipairs(chunks) do
                TriggerClientEvent("manager:loadAtmChunk", target, chunk, i == #chunks)
                Wait(CHUNK_DELAY)
            end
        end
    end
end

RegisterNetEvent("manager:requestAtmList")
AddEventHandler("manager:requestAtmList", function()
    local source = source
    LoadAtmPlayer(source)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:GETATMS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:getAtms")
AddEventHandler("manager:getAtms", function()
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return end
    if not (vRP.HasGroup(user_id, "Admin", 1) or vRP.HasGroup(user_id, "AcessoManager") or vRP.HasGroup(user_id, "Clevel")) then return end
    TriggerClientEvent("manager:receiveAtms", source, AtmCacheToArray())
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:CREATEATM
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:createAtm")
AddEventHandler("manager:createAtm", function(data)
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return end
    if not (vRP.HasGroup(user_id, "Admin", 1) or vRP.HasGroup(user_id, "AcessoManager") or vRP.HasGroup(user_id, "Clevel")) then return end
    if not data then return end
    local x = tonumber(data.x)
    local y = tonumber(data.y)
    local z = tonumber(data.z)
    if not x or not y or not z then
        TriggerClientEvent("Notify", source, "negado", "Coordenadas inválidas.", 5000)
        return
    end
    local name = (type(data.name) == "string" and data.name:gsub("^%s*(.-)%s*$", "%1") ~= "") and data.name:gsub("^%s*(.-)%s*$", "%1"):sub(1, 80) or nil
    local id = exports["oxmysql"]:insert_async("INSERT INTO manager_atms (x, y, z, name) VALUES (?, ?, ?, ?)", { x, y, z, name })
    if not id or id <= 0 then
        TriggerClientEvent("Notify", source, "negado", "Erro ao criar ATM no banco.", 5000)
        return
    end
    local atm = { id = id, x = x, y = y, z = z, name = name }
    atmCache[id] = atm
    SendManagerLog(source, "Criação", "ATM", "**ID:** " .. id .. "\n**Nome:** " .. (name or "") .. "\n**Coords:** " .. x .. ", " .. y .. ", " .. z, "ManagerLogs")
    TriggerClientEvent("Notify", source, "sucesso", "ATM #" .. id .. " criado!", 5000)
    TriggerClientEvent("manager:atmCreated", source, atm)
    TriggerClientEvent("manager:close", source)
    LoadAtmPlayer(-1)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:DELETEATM
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:deleteAtm")
AddEventHandler("manager:deleteAtm", function(id)
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return end
    if not (vRP.HasGroup(user_id, "Admin", 1) or vRP.HasGroup(user_id, "AcessoManager") or vRP.HasGroup(user_id, "Clevel")) then return end
    id = tonumber(id)
    if not id or not atmCache[id] then
        TriggerClientEvent("Notify", source, "negado", "ATM não encontrado.", 5000)
        return
    end
    exports["oxmysql"]:query_async("DELETE FROM manager_atms WHERE id = ?", { id })
    atmCache[id] = nil
    SendManagerLog(source, "Remoção", "ATM", "**ID:** " .. id, "ManagerLogs")
    TriggerClientEvent("Notify", source, "sucesso", "ATM #" .. id .. " removido!", 5000)
    TriggerClientEvent("manager:atmDeleted", source, id)
    LoadAtmPlayer(-1)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:UPDATEATMNAME
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:updateAtmName")
AddEventHandler("manager:updateAtmName", function(data)
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return end
    if not (vRP.HasGroup(user_id, "Admin", 1) or vRP.HasGroup(user_id, "AcessoManager") or vRP.HasGroup(user_id, "Clevel")) then return end
    if not data then return end
    local id = tonumber(data.id)
    if not id or not atmCache[id] then
        TriggerClientEvent("Notify", source, "negado", "ATM não encontrado.", 5000)
        return
    end
    local name = (type(data.name) == "string" and data.name:gsub("^%s*(.-)%s*$", "%1") ~= "") and data.name:gsub("^%s*(.-)%s*$", "%1"):sub(1, 80) or nil
    exports["oxmysql"]:query_async("UPDATE manager_atms SET name = ? WHERE id = ?", { name, id })
    atmCache[id].name = name
    TriggerClientEvent("Notify", source, "sucesso", "Nome do ATM #" .. id .. " atualizado!", 5000)
    TriggerClientEvent("manager:atmNameUpdated", source, { id = id, name = name })
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:CHECKPHONE
-----------------------------------------------------------------------------------------------------------------------------------------
local function HasManagerPermission(source, group)
    local user_id = vRP.Passport(source)
    if not user_id then return false end
    if group then
        return vRP.HasGroup(user_id, group, 1)
    end
    return vRP.HasGroup(user_id, "Admin", 1) or vRP.HasGroup(user_id, "AcessoManager") or vRP.HasGroup(user_id, "Clevel")
end

RegisterNetEvent("manager:checkPhone")
AddEventHandler("manager:checkPhone", function(phone)
    local source = source
    if not HasManagerPermission(source) then return end
    if not phone or tostring(phone):gsub("%s", "") == "" then
        TriggerClientEvent("manager:phoneCheckResult", source, { available = false, error = "Número inválido." })
        return
    end
    phone = tostring(phone):gsub("^%s*(.-)%s*$", "%1")
    local row = exports["oxmysql"]:single_async("SELECT id FROM characters WHERE phone = @phone", { phone = phone })
    if row then
        TriggerClientEvent("manager:phoneCheckResult", source, { available = false, owner_id = row.id })
    else
        TriggerClientEvent("manager:phoneCheckResult", source, { available = true })
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:UPDATEPLAYERPHONE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:updatePlayerPhone")
AddEventHandler("manager:updatePlayerPhone", function(data)
    local source = source
    if not HasManagerPermission(source) then return end
    if not data or not data.passport or not data.phone then
        TriggerClientEvent("manager:phoneUpdateResult", source, { success = false, error = "Dados inválidos." })
        return
    end
    local passport = tonumber(data.passport)
    local phone = tostring(data.phone):gsub("^%s*(.-)%s*$", "%1")
    if not passport or passport <= 0 then
        TriggerClientEvent("manager:phoneUpdateResult", source, { success = false, error = "Passport inválido." })
        return
    end
    if phone == "" then
        TriggerClientEvent("manager:phoneUpdateResult", source, { success = false, error = "Número inválido." })
        return
    end
    local target = exports["oxmysql"]:single_async("SELECT id, phone FROM characters WHERE id = @id", { id = passport })
    if not target then
        TriggerClientEvent("manager:phoneUpdateResult", source, { success = false, error = "Personagem (ID " .. passport .. ") não encontrado." })
        return
    end
    local conflict = exports["oxmysql"]:single_async("SELECT id FROM characters WHERE phone = @phone AND id != @id", { phone = phone, id = passport })
    if conflict then
        TriggerClientEvent("manager:phoneUpdateResult", source, { success = false, error = "Número já em uso pelo ID " .. conflict.id .. "." })
        return
    end
    vRP.UpgradePhone(passport, phone)
    local admin_id = vRP.Passport(source)
    SendManagerLog(source, "Alteração", "Telefone", "**Admin ID:** " .. (admin_id or "?") .. "\n**Personagem ID:** " .. passport .. "\n**Anterior:** " .. tostring(target.phone or "?") .. "\n**Novo:** " .. phone, "ManagerLogs")
    TriggerClientEvent("manager:phoneUpdateResult", source, { success = true, old_phone = tostring(target.phone or ""), new_phone = phone, passport = passport })
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER:BLOCKROUPA (integração blockroupa via BD)
-----------------------------------------------------------------------------------------------------------------------------------------
local BLOCKROUPA_SLOTS = {
    mascara = true,
    maos = true,
    cabelo = true,
    calca = true,
    mochila = true,
    sapatos = true,
    acessorios = true,
    blusa = true,
    colete = true,
    adesivo = true,
    jaqueta = true,
    chapeu = true,
    oculos = true,
    maquiagem = true,
    pelo_corporal = true,
}

local function NotifyBlockRoupaReload()
    if GetResourceState("block_clothes") == "started" then
        pcall(function()
            exports["block_clothes"]:ReloadRulesAndBroadcast(-1)
        end)
    end
end

local function ParseBlockRoupaIdsInput(data)
    local out = {}
    if type(data) == "table" then
        for _, id in ipairs(data) do
            local n = tonumber(id)
            if n and n > 0 then
                out[#out + 1] = math.floor(n)
            end
        end
    elseif type(data) == "string" then
        for part in string.gmatch(data, "([^,]+)") do
            local trimmed = part:gsub("^%s+", ""):gsub("%s+$", "")
            local n = tonumber(trimmed)
            if n and n > 0 then
                out[#out + 1] = math.floor(n)
            end
        end
    end
    return out
end

local function ParseBlockRoupaDisplayName(data)
    if type(data) ~= "table" then
        return nil
    end
    local raw = data.display_name or data.displayName or data.name
    if type(raw) ~= "string" then
        return nil
    end
    local s = raw:gsub("^%s+", ""):gsub("%s+$", "")
    if s == "" then
        return nil
    end
    return s:sub(1, 128)
end

RegisterNetEvent("manager:getBlockRoupas")
AddEventHandler("manager:getBlockRoupas", function()
    local source = source
    if not HasManagerPermission(source) then
        return
    end
    local rows = exports["oxmysql"]:querySync("SELECT * FROM manager_blockroupa_rules ORDER BY id DESC") or {}
    TriggerClientEvent("manager:receiveBlockRoupas", source, rows)
end)

RegisterNetEvent("manager:createBlockRoupa")
AddEventHandler("manager:createBlockRoupa", function(data)
    local source = source
    if not HasManagerPermission(source, "DevClothes") then
        return
    end
    if not data then
        return
    end
    local gender = data.gender and tostring(data.gender):lower()
    if gender ~= "male" and gender ~= "female" and gender ~= "both" then
        TriggerClientEvent("Notify", source, "negado", "Gênero inválido.", 5000)
        return
    end
    local slot = data.slot and tostring(data.slot):lower()
    if not slot or not BLOCKROUPA_SLOTS[slot] then
        TriggerClientEvent("Notify", source, "negado", "Slot de roupa inválido.", 5000)
        return
    end
    local drawable = tonumber(data.drawable)
    if not drawable or drawable < 0 then
        TriggerClientEvent("Notify", source, "negado", "Drawable inválido.", 5000)
        return
    end
    drawable = math.floor(drawable)
    local displayName = ParseBlockRoupaDisplayName(data)
    local permission = nil
    if type(data.permission) == "string" then
        local p = data.permission:gsub("^%s+", ""):gsub("%s+$", "")
        if p ~= "" then
            permission = p:sub(1, 80)
        end
    end
    local idsList = ParseBlockRoupaIdsInput(data.ids)
    local enabled = (data.enabled == false or data.enabled == 0) and 0 or 1
    local idsJson = #idsList > 0 and json.encode(idsList) or nil
    local insertId = exports["oxmysql"]:insert_async(
        "INSERT INTO manager_blockroupa_rules (gender, slot, drawable, display_name, permission, ids, enabled) VALUES (?, ?, ?, ?, ?, ?, ?)",
        { gender, slot, drawable, displayName, permission, idsJson, enabled }
    )
    if not insertId or insertId <= 0 then
        TriggerClientEvent("Notify", source, "negado", "Erro ao salvar regra. Rode o SQL manager_blockroupa_rules?", 5000)
        return
    end
    SendManagerLog(
        source,
        "Criação",
        "BlockRoupa",
        "**ID:** "
            .. insertId
            .. "\n**Gênero:** "
            .. gender
            .. "\n**Slot:** "
            .. slot
            .. "\n**Drawable:** "
            .. drawable
            .. "\n**Nome:** "
            .. tostring(displayName or "")
            .. "\n**Perm:** "
            .. tostring(permission or "")
            .. "\n**IDs:** "
            .. tostring(idsJson or ""),
        "ManagerLogs"
    )
    TriggerClientEvent("Notify", source, "sucesso", "Regra #" .. insertId .. " criada.", 5000)
    NotifyBlockRoupaReload()
    local rows = exports["oxmysql"]:querySync("SELECT * FROM manager_blockroupa_rules ORDER BY id DESC") or {}
    TriggerClientEvent("manager:receiveBlockRoupas", source, rows)
end)

RegisterNetEvent("manager:updateBlockRoupa")
AddEventHandler("manager:updateBlockRoupa", function(data)
    local source = source
    if not HasManagerPermission(source, "DevClothes") then
        return
    end
    if not data or not data.id then
        return
    end
    local id = tonumber(data.id)
    if not id then
        return
    end
    local gender = data.gender and tostring(data.gender):lower()
    if gender ~= "male" and gender ~= "female" and gender ~= "both" then
        TriggerClientEvent("Notify", source, "negado", "Gênero inválido.", 5000)
        return
    end
    local slot = data.slot and tostring(data.slot):lower()
    if not slot or not BLOCKROUPA_SLOTS[slot] then
        TriggerClientEvent("Notify", source, "negado", "Slot de roupa inválido.", 5000)
        return
    end
    local drawable = tonumber(data.drawable)
    if not drawable or drawable < 0 then
        TriggerClientEvent("Notify", source, "negado", "Drawable inválido.", 5000)
        return
    end
    drawable = math.floor(drawable)
    local displayName = ParseBlockRoupaDisplayName(data)
    local permission = nil
    if type(data.permission) == "string" then
        local p = data.permission:gsub("^%s+", ""):gsub("%s+$", "")
        if p ~= "" then
            permission = p:sub(1, 80)
        end
    end
    local idsList = ParseBlockRoupaIdsInput(data.ids)
    local enabled = (data.enabled == false or data.enabled == 0) and 0 or 1
    local idsJson = #idsList > 0 and json.encode(idsList) or nil
    exports["oxmysql"]:query_async(
        "UPDATE manager_blockroupa_rules SET gender = ?, slot = ?, drawable = ?, display_name = ?, permission = ?, ids = ?, enabled = ? WHERE id = ?",
        { gender, slot, drawable, displayName, permission, idsJson, enabled, id }
    )
    SendManagerLog(source, "Alteração", "BlockRoupa", "**ID:** " .. id .. "\n**Nome:** " .. tostring(displayName or "") .. "\n**Slot:** " .. slot .. "\n**Drawable:** " .. drawable, "ManagerLogs")
    TriggerClientEvent("Notify", source, "sucesso", "Regra #" .. id .. " atualizada.", 5000)
    NotifyBlockRoupaReload()
    local rows = exports["oxmysql"]:querySync("SELECT * FROM manager_blockroupa_rules ORDER BY id DESC") or {}
    TriggerClientEvent("manager:receiveBlockRoupas", source, rows)
end)

RegisterNetEvent("manager:deleteBlockRoupa")
AddEventHandler("manager:deleteBlockRoupa", function(ruleId)
    local source = source
    if not HasManagerPermission(source, "DevClothes") then
        return
    end
    ruleId = tonumber(ruleId)
    if not ruleId then
        return
    end
    exports["oxmysql"]:query_async("DELETE FROM manager_blockroupa_rules WHERE id = ?", { ruleId })
    SendManagerLog(source, "Remoção", "BlockRoupa", "**ID:** " .. ruleId, "ManagerLogs")
    TriggerClientEvent("Notify", source, "sucesso", "Regra removida.", 5000)
    NotifyBlockRoupaReload()
    local rows = exports["oxmysql"]:querySync("SELECT * FROM manager_blockroupa_rules ORDER BY id DESC") or {}
    TriggerClientEvent("manager:receiveBlockRoupas", source, rows)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- EXPORTS FOR GARAGES2
-----------------------------------------------------------------------------------------------------------------------------------------
exports("getGarageLocates", function()
    return garageLocates
end)

exports("getGarageCache", function()
    return garageCache
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- STARTUP
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
    LoadBarbershopCache()
    LoadSkinshopCache()
    LoadTattooCache()
    LoadGarageCache()
    LoadAtmCache()
    Wait(500)
    LoadGaragePlayer(-1)
    LoadAtmPlayer(-1)
end)

local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")

vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

local Src = {}
Tunnel.bindInterface("trig_radio",Src)
vCLIENT = Tunnel.getInterface("trig_radio")

local RadioCache = {}

RegisterServerEvent("openRadio")
AddEventHandler("openRadio",function(Source)
  local UserId = FrameworkCommands[Framework].getUserId(Source)
  if UserId then
    local Item = FrameworkCommands[Framework].getInventoryItemAmount(UserId,ItemName)

    if type(Item) == "table" then
      Item = Item[1] or Item
    end

    if Item >= 1 then
      vCLIENT._openInterface(Source)
      TriggerClientEvent("trig_radio:privateFrequencies", Source, GetRadioList())
    end
  end
end)

function Src.checkAcess()
  local Source = source
  local UserId = FrameworkCommands[Framework].getUserId(Source)
  return canAcess(UserId)
end

function Src.checkPrivate(Channel)
  local entry = RadioCache[Channel]
  if entry and entry.permissions then
    local Source = source
    local UserId = FrameworkCommands[Framework].getUserId(Source)
    for _, Permission in pairs(entry.permissions) do
      if FrameworkCommands[Framework].hasPermission(UserId, Permission) then
        return true
      end
    end
  end
  return false
end

function Src.getPlayersInChannel(Channel)
  local Players = exports["pma-voice"]:getPlayersInRadioChannel(Channel)
  local Result = {}

  for Player,_ in pairs(Players) do
    local UserId = FrameworkCommands[Framework].getUserId(Player)
    if UserId then
      local Identity = FrameworkCommands[Framework].getUserIdentity(UserId)
      if Identity then
        table.insert(Result,{
          nome = Identity.name.." "..(Identity.firstname or Identity.name2),
          talking = true
        })
      end
    end
  end

  return Result
end


-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER: RÁDIO 
-----------------------------------------------------------------------------------------------------------------------------------------
local RADIO_NOTIFY = "Frequência %s."
local RADIO_TABLE = "radio_frequencies"

local function SendManagerLog(source, action, entity, details)
	local user_id = vRP and vRP.Passport(source)
	if not user_id then return end
	local identity = vRP.Identity(user_id)
	local identityStr = identity and (identity.name .. " " .. identity.name2) or "N/A"
	local msg = "**Ação:** " .. action .. "\n**Entidade:** " .. entity .. "\n**Passaporte:** " .. user_id ..
		"\n**Identidade:** " .. identityStr .. "\n" .. details ..
		os.date("\n**Data/Hora:** %d/%m/%Y %H:%M:%S")
	exports["vrp"]:Embed("ManagerRadio", msg)
end

local function LoadRadioCache(cb)
	local rows = exports["oxmysql"]:query_async("SELECT frequency, name, permissions FROM " .. RADIO_TABLE, {}) or {}
	RadioCache = {}
	for _, row in ipairs(rows) do
		local perms = {}
		if row.permissions then
			local decoded = type(row.permissions) == "string" and json.decode(row.permissions) or row.permissions
			if type(decoded) == "table" then
				for _, p in ipairs(decoded) do
					perms[#perms + 1] = tostring(p)
				end
			end
		end
		local frequency = tonumber(row.frequency)
		if frequency then
			RadioCache[frequency] = { name = tostring(row.name or ""), permissions = perms }
		end
	end
	if cb then cb() end
end

local function GetRadioListFromCache()
	local list = {}
	for freq, entry in pairs(RadioCache) do
		list[#list + 1] = { frequency = tonumber(freq), name = entry.name or "" }
	end
	table.sort(list, function(a, b) return (a.frequency or 0) < (b.frequency or 0) end)
	return list
end

function GetRadioList()
	return GetRadioListFromCache()
end
exports("GetRadioList", GetRadioList)

local function BroadcastChunk(chunk)
	TriggerClientEvent("trig_radio:privateFrequenciesChunk", -1, chunk)
end

local function MigrateFromConfig(cb)
	if next(RadioCache) then if cb then cb() end return end
	local cfg = Config.PrivateFrequencys
	if not cfg or type(cfg) ~= "table" then if cb then cb() end return end
	local list = {}
	for freq, perms in pairs(cfg) do
		local f = tonumber(freq)
		if f and f >= 1 and type(perms) == "table" then
			list[#list + 1] = { freq = f, name = perms[1] or "", perms = perms }
		end
	end
	if #list == 0 then if cb then cb() end return end
	local done = 0
	for _, item in ipairs(list) do
		exports["oxmysql"]:insert("INSERT INTO " .. RADIO_TABLE .. " (frequency, name, permissions) VALUES (?, ?, ?) ON DUPLICATE KEY UPDATE name = ?, permissions = ?",
			{ item.freq, item.name, json.encode(item.perms), item.name, json.encode(item.perms) }, function()
				done = done + 1
				if done == #list then
					LoadRadioCache(function()
						if cb then cb() end
					end)
				end
			end)
	end
end

CreateThread(function()
	LoadRadioCache(function()
		MigrateFromConfig(function() end)
	end)
end)

RegisterNetEvent("trig_radio:requestPrivateFrequencies")
AddEventHandler("trig_radio:requestPrivateFrequencies", function()
	local src = source
	TriggerClientEvent("trig_radio:privateFrequencies", src, GetRadioList())
end)

RegisterNetEvent("manager:getRadios")
AddEventHandler("manager:getRadios", function()
	local src = source
	local list = GetRadioList()
	if type(list) ~= "table" then list = {} end
	TriggerClientEvent("manager:receiveRadios", src, list)
	if #list == 0 then
		LoadRadioCache(function()
			TriggerClientEvent("manager:receiveRadios", src, GetRadioList())
		end)
	end
end)

RegisterNetEvent("manager:createRadio")
AddEventHandler("manager:createRadio", function(data)
	local source = source
	local Passport = vRP.Passport(source)
	if not Passport then return end
	if not data or not data.frequency or not data.name or data.name == "" then
		TriggerClientEvent("Notify", source, "vermelho", "Informe frequência e nome válidos.", 5000)
		return
	end
	local freq = tonumber(data.frequency)
	local name = (data.name or ""):gsub("^%s*(.-)%s*$", "%1")
	if not freq or freq < 1 then
		TriggerClientEvent("Notify", source, "vermelho", "Frequência inválida.", 5000)
		return
	end
	if RadioCache[freq] then
		TriggerClientEvent("Notify", source, "negado", "Frequência " .. freq .. " já existe.", 5000)
		return
	end
	local permsJson = json.encode({ name })
	exports["oxmysql"]:insert("INSERT INTO " .. RADIO_TABLE .. " (frequency, name, permissions) VALUES (?, ?, ?)",
		{ freq, name, permsJson }, function(insertId)
			if not insertId then return end
			RadioCache[freq] = { name = name, permissions = { name } }
			SendManagerLog(source, "Criação", "Rádio", "**Frequência:** " .. freq .. "\n**Nome:** " .. name)
			TriggerClientEvent("Notify", source, "verde", string.format(RADIO_NOTIFY, "adicionado"), 5000)
			TriggerClientEvent("manager:receiveRadios", source, GetRadioList())
			BroadcastChunk({ action = "add", frequency = freq, name = name })
		end)
end)

RegisterNetEvent("manager:updateRadio")
AddEventHandler("manager:updateRadio", function(data)
	local source = source
	local Passport = vRP.Passport(source)
	if not Passport then return end
	if not data or data.oldFrequency == nil then
		TriggerClientEvent("Notify", source, "vermelho", "Dados inválidos.", 5000)
		return
	end
	local oldFreq = tonumber(data.oldFrequency)
	local newFreq = tonumber(data.frequency)
	local name = (data.name or ""):gsub("^%s*(.-)%s*$", "%1")
	if not oldFreq or not newFreq or newFreq < 1 or not name or name == "" then
		TriggerClientEvent("Notify", source, "vermelho", "Frequência e nome inválidos.", 5000)
		return
	end
	if not RadioCache[oldFreq] then
		TriggerClientEvent("Notify", source, "vermelho", "Frequência " .. oldFreq .. " não encontrada.", 5000)
		return
	end
	if oldFreq ~= newFreq and RadioCache[newFreq] then
		TriggerClientEvent("Notify", source, "vermelho", "Frequência " .. newFreq .. " já existe.", 5000)
		return
	end
	local permsJson = json.encode({ name })
	exports["oxmysql"]:update("UPDATE " .. RADIO_TABLE .. " SET frequency = ?, name = ?, permissions = ? WHERE frequency = ?",
		{ newFreq, name, permsJson, oldFreq }, function(result)
			local affected = type(result) == "table" and result.affectedRows or result
			if not affected or (type(affected) == "number" and affected < 1) then return end
			RadioCache[oldFreq] = nil
			RadioCache[newFreq] = { name = name, permissions = { name } }
			SendManagerLog(source, "Alteração", "Rádio", "**Frequência antiga:** " .. oldFreq .. "\n**Frequência nova:** " .. newFreq .. "\n**Nome:** " .. name)
			TriggerClientEvent("Notify", source, "verde", string.format(RADIO_NOTIFY, "editado"), 5000)
			TriggerClientEvent("manager:radioUpdated", source, { frequency = newFreq, name = name })
			BroadcastChunk({ action = "update", oldFrequency = oldFreq, frequency = newFreq, name = name })
		end)
end)

RegisterNetEvent("manager:deleteRadio")
AddEventHandler("manager:deleteRadio", function(data)
	local source = source
	local Passport = vRP.Passport(source)
	if not Passport then return end
	local freq = type(data) == "table" and tonumber(data.frequency) or tonumber(data)
	if not freq or freq < 1 then
		TriggerClientEvent("Notify", source, "vermelho", "Frequência inválida.", 5000)
		return
	end
	if not RadioCache[freq] then
		TriggerClientEvent("Notify", source, "vermelho", "Frequência " .. freq .. " não encontrada.", 5000)
		return
	end
	exports["oxmysql"]:execute("DELETE FROM " .. RADIO_TABLE .. " WHERE frequency = ?", { freq }, function(result)
		local affected = type(result) == "table" and result.affectedRows or result
		if not affected or (type(affected) == "number" and affected < 1) then return end
		RadioCache[freq] = nil
		SendManagerLog(source, "Remoção", "Rádio", "**Frequência:** " .. freq)
		TriggerClientEvent("Notify", source, "verde", string.format(RADIO_NOTIFY, "removido"), 5000)
		TriggerClientEvent("manager:radioDeleted", source, freq)
		BroadcastChunk({ action = "delete", frequency = freq })
	end)
end)




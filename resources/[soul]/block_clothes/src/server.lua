local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

RPC = {}
Tunnel.bindInterface("block_clothes", RPC)

local ALLOWED_SLOTS = {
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

local blacklistRules = {
	male = {},
	female = {},
}

local CacheHules = {}

local function RuleTable(rowPermission, rowIdsJson)
	local rule = {}
	if rowPermission and type(rowPermission) == "string" then
		local p = rowPermission:gsub("^%s+", ""):gsub("%s+$", "")
		if p ~= "" then
			rule.permission = p:sub(1, 80)
		end
	end
	if rowIdsJson and rowIdsJson ~= "" then
		local decoded = nil
		if type(rowIdsJson) == "string" then
			local ok, parsed = pcall(json.decode, rowIdsJson)
			if ok then decoded = parsed end
		elseif type(rowIdsJson) == "table" then
			decoded = rowIdsJson
		end
		if type(decoded) == "table" then
			local idsList = {}
			for _, id in pairs(decoded) do
				local n = tonumber(id)
				if n and n > 0 then
					idsList[#idsList + 1] = math.floor(n)
				end
			end
			if #idsList > 0 then
				rule.ids = idsList
			end
		end
	end
	return rule
end

local function BuildBlacklistFromDatabase()
	local merged = {
		male = {},
		female = {},
	}
	local rows = exports["oxmysql"]:querySync(
        [[SELECT gender, slot, drawable, permission, ids FROM manager_blockroupa_rules WHERE IFNULL(enabled, 1) = 1 ORDER BY id ASC]]
    )
	for _, row in ipairs(rows) do
		local slotCol = row.slot or row.Slot
		local slot = slotCol and tostring(slotCol):lower()
		if slot and ALLOWED_SLOTS[slot] then
			local drawable = tonumber(row.drawable or row.Drawable)
			if drawable and drawable >= 0 then
				drawable = math.floor(drawable)
				local rule = RuleTable(row.permission or row.Permission, row.ids or row.Ids)
				local genderCol = row.gender or row.Gender
				local genderRaw = genderCol and tostring(genderCol):lower()
				local genders = {}
				if genderRaw == "both" then
					genders[#genders + 1] = "male"
					genders[#genders + 1] = "female"
				elseif genderRaw == "male" or genderRaw == "female" then
					genders[#genders + 1] = genderRaw
				end
				for _, g in ipairs(genders) do
					if merged[g] then
						if not merged[g][slot] then
							merged[g][slot] = {}
						end
						merged[g][slot][drawable] = rule
					end
				end
			end
		end
	end
	return merged
end

local function BlacklistClientSnapshot(full)
	local out = { male = {}, female = {} }
	for _, gender in ipairs({ "male", "female" }) do
		local slots = full[gender]
		if type(slots) == "table" then
			for slot, drawables in pairs(slots) do
				if not out[gender][slot] then
					out[gender][slot] = {}
				end
				for d in pairs(drawables) do
					out[gender][slot][d] = true
				end
			end
		end
	end
	return out
end

local function ReloadRulesAndBroadcast(target)
	TriggerClientEvent("block_clothes:syncRules", target, CacheHules)
end

local function CreateCacheRules()
	blacklistRules = BuildBlacklistFromDatabase()
    CacheHules = BlacklistClientSnapshot(blacklistRules)
end

Citizen.CreateThread(function()
	CreateCacheRules()
	Wait(5000)
	ReloadRulesAndBroadcast(-1)
end)

AddEventHandler("Connect", function(Passport, source)
    ReloadRulesAndBroadcast(source)
end)

exports("ReloadRulesAndBroadcast", function()
	CreateCacheRules()
	Wait(5000)
	ReloadRulesAndBroadcast(-1)
end)

local function checkIds(ids, Passport)
	for _, v in pairs(ids) do
		if tonumber(v) == tonumber(Passport) then
			return true
		end
	end
	return false
end

local function hasWhitelist(perm, ids)
	local hasPerm = type(perm) == "string" and perm:gsub("^%s+", ""):gsub("%s+$", "") ~= ""
	local hasIds = type(ids) == "table" and next(ids) ~= nil
	return hasPerm or hasIds
end

local function RuleAllowsPassport(Passport, rule)
	if type(rule) ~= "table" then
		return true
	end
	local perm = rule.permission
	local ids = rule.ids

	if not hasWhitelist(perm, ids) then
		return false
	end

	if type(ids) == "table" and next(ids) ~= nil then
		if checkIds(ids, Passport) then
			return true
		end
		if type(perm) == "string" and perm ~= "" then
			if vRP.HasGroup(Passport, perm) then
				return true
			end
		end
		return false
	end

	if type(perm) == "string" and perm ~= "" then
		if vRP.HasGroup(Passport, perm) then
			return true
		end
	end
	return false
end

local function GetRuleFromCache(gender, slot, drawable)
	local slots = blacklistRules[gender]
	if type(slots) ~= "table" then
		return nil
	end
	local drawables = slots[slot]
	if type(drawables) ~= "table" then
		return nil
	end
	local rule = drawables[drawable]
	if rule ~= nil then
		return rule
	end
	rule = drawables[tostring(drawable)]
	if rule ~= nil then
		return rule
	end
	local n = tonumber(drawable)
	if n == nil then
		return nil
	end

    if drawables[tostring(n)] then
        return drawables[tostring(n)]
    end
	return nil
end

function RPC.CanWearDrawable(slot, drawable, gender)
	local src = source
	local Passport = vRP.Passport(src)
	if not Passport then
		return false
	end
	slot = type(slot) == "string" and slot:lower():gsub("^%s+", ""):gsub("%s+$", "") or nil
	if not slot or not ALLOWED_SLOTS[slot] then
		return true
	end


	local d = tonumber(drawable)
	if d == nil then
		return true
	end
	d = math.floor(d)
	local rule = GetRuleFromCache(gender, slot, d)
	if rule == nil then
		return true
	end

	local ok = RuleAllowsPassport(Passport, rule)

	return ok
end

function RPC.CanWearDrawables(items)

	local src = source
	local Passport = vRP.Passport(src)
	if not Passport then
		return
	end
    local result = {}
	for i, item in ipairs(items) do
		local slot = type(item.slot) == "string" and item.slot:lower():gsub("^%s+", ""):gsub("%s+$", "") or nil
		if not slot or not ALLOWED_SLOTS[slot] then
			result[i] = true
		else
			local d = tonumber(item.drawable)
			if d == nil then
				result[i] = true
			else
				d = math.floor(d)
				local rule = GetRuleFromCache(item.gender, slot, d)
				result[i] = rule == nil or RuleAllowsPassport(Passport, rule)
			end
		end
	end

	return result
end

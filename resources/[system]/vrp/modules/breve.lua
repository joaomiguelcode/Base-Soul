-----------------------------------------------------------------------------------------------------------------------------------------
-- BREVE 
-----------------------------------------------------------------------------------------------------------------------------------------
local CACHE_TTL_EMPTY = 60

local BreveCache = {}

local function cacheId(holderPassport)
	return tostring(holderPassport)
end

function vRP.BreveDataKey(holderPassport)
	return "breve:carteira:" .. tostring(holderPassport)
end

function vRP.BreveInvalidateCache(holderPassport)
	BreveCache[cacheId(holderPassport)] = nil
end

function vRP.BreveGet(holderPassport)
	if not holderPassport then
		return nil
	end

	local id = cacheId(holderPassport)
	local now = os.time()
	local cached = BreveCache[id]

	if cached then
		if cached.data then
			return cached.data
		end
		if cached.emptyUntil and cached.emptyUntil > now then
			return nil
		end
	end

	local rows = vRP.Query("entitydata/GetData", { dkey = vRP.BreveDataKey(holderPassport) })
	if rows and rows[1] and rows[1]["dvalue"] and rows[1]["dvalue"] ~= "" and rows[1]["dvalue"] ~= "{}" and rows[1]["dvalue"] ~= "[]" then
		local ok, data = pcall(json.decode, rows[1]["dvalue"])
		if ok and type(data) == "table" and data["holderPassport"] then
			BreveCache[id] = { data = data }
			return data
		end
	end

	BreveCache[id] = { emptyUntil = now + CACHE_TTL_EMPTY }
	return nil
end

function vRP.BreveUpsert(holderPassport, issuerPassport)
	if not holderPassport or not issuerPassport then
		return false
	end

	holderPassport = parseInt(holderPassport)
	issuerPassport = parseInt(issuerPassport)

	local Identity = vRP.Identity(holderPassport)
	if not Identity then
		return false
	end

	local issuedAt = os.time()
	local data = {
		["holderPassport"] = holderPassport,
		["holderName"] = Identity["name"] .. " " .. Identity["name2"],
		["issuedAt"] = issuedAt,
		["expiresAt"] = issuedAt + (30 * 24 * 60 * 60),
		["registeredByPassport"] = issuerPassport,
	}

	vRP.Query("entitydata/SetData", {
		dkey = vRP.BreveDataKey(holderPassport),
		dvalue = json.encode(data),
	})

	BreveCache[cacheId(holderPassport)] = { data = data }
	return true
end

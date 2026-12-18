local Tunnel = module("vrp", "lib/Tunnel")
RPC = Tunnel.getInterface("block_clothes")

local blacktoinsert = {}
local Blacklist = {}

local wearPermissionCache = {}

local MP_M = GetHashKey("mp_m_freemode_01")
local MP_F = GetHashKey("mp_f_freemode_01")

local compvalue = {
	[1] = "mascara",
	[2] = "cabelo",
	[3] = "maos",
	[4] = "calca",
	[5] = "mochila",
	[6] = "sapatos",
	[7] = "acessorios",
	[8] = "blusa",
	[9] = "colete",
	[10] = "adesivo",
	[11] = "jaqueta",
	["p0"] = "chapeu",
	["p1"] = "oculos",
}

local overlayvalue = {
	["o4"] = "maquiagem",
	["o10"] = "pelo_corporal",
}

local function IsFreemodePed(ped)
	local m = GetEntityModel(ped)
	return m == MP_M or m == MP_F
end

local function GenderTagFromPed()
    local ped = PlayerPedId()
	local m = GetEntityModel(ped)
	if m == MP_F then
		return "female"
    else
        return "male"
	end
end

local GenderModel = GenderTagFromPed()

local function wearCacheKey(genderTag, slotName, drawableIdx)
	return ("%s:%s:%s"):format(genderTag, slotName, tostring(drawableIdx))
end

local function ComponentNativeIndex(key)
	if type(key) == "number" then
		return key
	end
	if type(key) == "string" then
		local pi = key:match("^p(%d+)$")
		if pi then
			return tonumber(pi)
		end
	end
	return key
end

local function readOverlayState(ped, overlayId)
	local ok, _, val, colourType, firstColour, secondColour, opacity =
		pcall(GetPedHeadOverlayData, ped, overlayId)
	if ok then
		local idx = tonumber(val) or 0
		if idx == 255 then
			idx = 0
		end
		return idx,
			tonumber(opacity) or 1.0,
			tonumber(colourType) or 0,
			tonumber(firstColour) or 0,
			tonumber(secondColour) or 0
	end

	ok, val, colourType, firstColour, secondColour = pcall(GetPedHeadOverlay, ped, overlayId)
	local idx = tonumber(val) or 0
	if idx == 255 then
		idx = 0
	end
	return idx, 1.0, tonumber(colourType) or 0, tonumber(firstColour) or 0, tonumber(secondColour) or 0
end

local function resolveBlockedDrawable(ped, nativeIdx, isProp, current)
	local nextIdx = current + 1
	local maxExclusive
	if isProp then
		maxExclusive = GetNumberOfPedPropDrawableVariations(ped, nativeIdx)
	else
		maxExclusive = GetNumberOfPedDrawableVariations(ped, nativeIdx)
	end
	if nextIdx < maxExclusive then
		return nextIdx
	end
	return math.max(0, current - 1)
end

local function resolveBlockedOverlayStyle(overlayId, current)
	local maxExclusive
	if GetNumHeadOverlayValues then
		maxExclusive = GetNumHeadOverlayValues(overlayId)
	elseif GetPedHeadOverlayNum then
		maxExclusive = GetPedHeadOverlayNum(overlayId)
	end
	if type(maxExclusive) ~= "number" or maxExclusive <= 0 then
		maxExclusive = 64
	end
	local nextIdx = current + 1
	if nextIdx < maxExclusive then
		return nextIdx
	end
	return math.max(0, current - 1)
end

local function SyncNationBarbershopHair()
	if GetResourceState("nation_barbershop") ~= "started" then
		return
	end
	pcall(function()
		local ped = PlayerPedId()
		exports["nation_barbershop"]:Updatehair(GetPedDrawableVariation(ped, 2))
	end)
end

local function SyncNationBarbershopOverlay(name, newIdx, opacity)
	if GetResourceState("nation_barbershop") ~= "started" then
		return
	end
	pcall(function()
		if name == "maquiagem" then
			exports["nation_barbershop"]:UpdateMakeup(newIdx, opacity)
		elseif name == "pelo_corporal" then
			exports["nation_barbershop"]:UpdateChestHair(newIdx, opacity)
		end
	end)
end

local function applyValues(name, k, v)
	local ped = PlayerPedId()

    GenderModel = GenderTagFromPed()

    local ck = wearCacheKey(GenderModel, name, v[1])
    if wearPermissionCache[ck] then
        return
    end
	if RPC.CanWearDrawable(name, v[1], GenderModel) then
		if GenderModel then
			wearPermissionCache[wearCacheKey(GenderModel, name, v[1])] = true
		end
		return
	end

	TriggerEvent("Notify", "negado", "Você não pode usar essa numeração de " .. name, 5000)

	local nativeIdx = ComponentNativeIndex(k)
	local isProp = name == "chapeu" or name == "oculos"
	local drawable = resolveBlockedDrawable(ped, nativeIdx, isProp, v[1])

	if not isProp then
		SetPedComponentVariation(ped, nativeIdx, drawable, v[2], 2)
	else
		SetPedPropIndex(ped, nativeIdx, drawable, v[2], 2)
	end

	if name == "cabelo" then
		SyncNationBarbershopHair()
	end
end

local function applyOverlayValues(name, overlayId, v)
	local idx = v[1]

    GenderModel = GenderTagFromPed()

    local ck = wearCacheKey(GenderModel, name, idx)
    if wearPermissionCache[ck] then
        return
    end

	if RPC.CanWearDrawable(name, idx, GenderModel) then
		if GenderModel then
			wearPermissionCache[wearCacheKey(GenderModel, name, idx)] = true
		end
		return
	end

	TriggerEvent("Notify", "negado", "Você não pode usar essa numeração de " .. name, 5000)

	local ped = PlayerPedId()
	local _, opacity, colourType, firstColour, secondColour = readOverlayState(ped, overlayId)
	local newIdx = resolveBlockedOverlayStyle(overlayId, idx)

	SetPedHeadOverlay(ped, overlayId, newIdx, opacity)
	SetPedHeadOverlayColor(ped, overlayId, colourType, firstColour, secondColour)
	SyncNationBarbershopOverlay(name, newIdx, opacity)
end

local function getCustomization()
	local ped = PlayerPedId()
	local custom = {}
	for i = 0, 11 do
		local hasVar = GetNumberOfPedDrawableVariations(ped, i) > 0
		local forceHair = i == 2 and IsFreemodePed(ped)
		if hasVar or forceHair then
			custom[i] = {
				GetPedDrawableVariation(ped, i),
				GetPedTextureVariation(ped, i),
				GetPedPaletteVariation(ped, i),
			}
		end
	end
	for i = 0, 10 do
		if GetNumberOfPedPropDrawableVariations(ped, i) > 0 then
			custom["p" .. i] = {
				GetPedPropIndex(ped, i),
				math.max(GetPedPropTextureIndex(ped, i), 0),
			}
		end
	end
	if IsFreemodePed(ped) then
		for overlayKey, _ in pairs(overlayvalue) do
			local oid = tonumber(overlayKey:match("^o(%d+)$"))
			if oid ~= nil then
				local idx, opacity = readOverlayState(ped, oid)
				custom[overlayKey] = { idx, opacity }
			end
		end
	end
	return custom
end

local function RebuildBlacktoinsert()
	blacktoinsert = {}

    GenderModel = GenderTagFromPed()
	if not Blacklist or not Blacklist[GenderModel] then
		return
	end
	for k, slotName in pairs(compvalue) do
		for slotKey, slotRules in pairs(Blacklist[GenderModel]) do
			if slotName == slotKey then
				blacktoinsert[k] = slotRules
			end
		end
	end
	for k, slotName in pairs(overlayvalue) do
		for slotKey, slotRules in pairs(Blacklist[GenderModel]) do
			if slotName == slotKey then
				blacktoinsert[k] = slotRules
			end
		end
	end
end

local function RuleForDrawable(slotRules, drawableIdx)
	if type(slotRules) ~= "table" then
		return nil
	end
	local w = slotRules[drawableIdx]
	if w then
		return w
	end
	local ds = tostring(drawableIdx)
	w = slotRules[ds]
	if w then
		return w
	end
	local n = tonumber(drawableIdx)
	if n == nil then
		return nil
	end

    if slotRules[tostring(n)] then
        return slotRules[tostring(n)]
    end
	return nil
end

RegisterNetEvent("block_clothes:syncRules", function(newBlacklist)
	Blacklist = newBlacklist
	wearPermissionCache = {}
	RebuildBlacktoinsert()
end)

Citizen.CreateThread(function()
	while true do
		local custom = getCustomization()
		for k, v in pairs(custom) do
			local slotName = compvalue[k]
			if slotName then
				local slotRules = blacktoinsert[k]
				local w = RuleForDrawable(slotRules, v[1])
				if w then
					applyValues(slotName, k, v)
				end
			else
				slotName = overlayvalue[k]
				if slotName then
					local oid = tonumber(type(k) == "string" and k:match("^o(%d+)$") or nil)
					if oid ~= nil then
						local slotRules = blacktoinsert[k]
						local w = RuleForDrawable(slotRules, v[1])
						if w then
							applyOverlayValues(slotName, oid, v)
						end
					end
				end
			end
		end
		Wait(3000)
	end
end)

RegisterCommand("ttss", function(source)
TriggerServerEvent("block:request")
end)

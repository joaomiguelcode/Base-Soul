local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

vRP = Proxy.getInterface("vRP")

local lights = {}

local function passportHasAnyOpenPermission(Passport)
	if not Passport then
		return false
	end

	for _, entry in ipairs(Config.OpenPermissions) do
		if type(entry) == "string" then
			if vRP.HasPermission(Passport, entry) then
				return true
			end
		elseif type(entry) == "table" and entry.type == "permission" and entry.value then
			if vRP.HasPermission(Passport, entry.value) then
				return true
			end
		elseif type(entry) == "table" and entry.type == "service" and entry.value then
			if vRP.HasService(Passport, entry.value) then
				return true
			end
		end
	end

	return false
end

function lights.canOpen()
	local source = source
	local Passport = vRP.Passport(source)
	return passportHasAnyOpenPermission(Passport)
end

Tunnel.bindInterface("lights", lights)

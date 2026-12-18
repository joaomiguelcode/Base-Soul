local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPC = Tunnel.getInterface("vRP")

Soul = {}
Tunnel.bindInterface(GetCurrentResourceName(), Soul)
vCLIENT = Tunnel.getInterface(GetCurrentResourceName())


function Soul.PlayerIdentity()
	local source = source 
	local Passport = vRP.Passport(source)
	if not Passport then 
		return 
	end

	local identity = vRP.Identity(Passport)
	if not identity then 
		return 
	end

	return { 
		name = identity.name.." "..identity.name2,
		wallet = vRP.GetBank(source),
		job = vRP.GetUserType(Passport,"Work") or "Desempregado",
		phone = identity.phone,
		passport = Passport,
		maritalStatus = exports["relationship"]:status(Passport)
	}
end
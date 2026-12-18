-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Hypex = {}
Tunnel.bindInterface("blipsystem",Hypex)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Players = {}
local BlipInvestigate = {}
local NoClipPlayers = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------
local function ShouldReceiveBlip(viewerSource, targetSource)
	if not BlipInvestigate[targetSource] then return true end
	local P = vRP.Passport(viewerSource)
	if not P then return false end
	if vRP.HasGroup(P, "DIP") then return true end
	if vRP.HasGroup(P, "Altocomando") then return true end
	if BlipInvestigate[viewerSource] then return true end
	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- BROADCASTENTER
-----------------------------------------------------------------------------------------------------------------------------------------
local function BroadcastEnter(targetSource, data)
	for Sources, _ in pairs(Players) do
		if Sources ~= targetSource and ShouldReceiveBlip(Sources, targetSource) then
			TriggerClientEvent("blipsystem:Enter", Sources, targetSource, data)
            Wait(30)
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GETPOLICESUBGROUP
-----------------------------------------------------------------------------------------------------------------------------------------
function GetPoliceSubgroup(source)
	local Passport = vRP.Passport(source)
	if not Passport then return nil end
		if not vRP.HasGroup(Passport, "Police") then
			return nil
		end
		if vRP.HasGroup(Passport, "Police", 4) then
			return "Alto Comando"
		end
		
		if vRP.HasGroup(Passport, "GOT") then
			return "GOT"
		end
		if vRP.HasGroup(Passport, "GRR") then
			return "GRR"
		end
		if vRP.HasGroup(Passport, "ROCAM") then
			return "ROCAM"
		end
		if vRP.HasGroup(Passport, "COE") then
			return "COE"
		end
		if vRP.HasGroup(Passport, "GRA") then
			return "GRA"
		end
		if vRP.HasGroup(Passport, "DIP") then
			return "DIP"
		end
	
	return "Police"
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYERLIST
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
	while true do
		for Source,v in pairs(Players) do
			local Ped = GetPlayerPed(Source)
			if DoesEntityExist(Ped) then
				v[1] = GetEntityCoords(Ped)
				
				-- local Subgroup = GetPoliceSubgroup(Source)
				-- if Subgroup then
				-- 	v[2] = Subgroup
				-- end
				
				-- if 'Player(Source)["state"]["Action"]' == true then
				-- 	v[3] = true
				-- else
				-- 	v[3] = false
				-- end
			end
		end
		Citizen.Wait(2000)
	end
end)

AddStateBagChangeHandler("Action", nil, function(bagName, key, value, _, replicated)
	if not bagName or type(bagName) ~= "string" then return end
	if not bagName:match("^player:") then return end
	
	local playerId = bagName:gsub("player:", "")
	if not playerId or playerId == "" then return end
	
	local source = tonumber(playerId)
	if not source or source <= 0 or not Players[source] then return end
	
	Players[source][3] = value == true

	BroadcastEnter(source, Players[source])
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- NOCLIP TOGGLE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("blipsystem:NoClipToggle")
AddEventHandler("blipsystem:NoClipToggle", function(active)
	local src = source
	if not Players[src] then return end

	if active then
		NoClipPlayers[src] = true
		for Sources, _ in pairs(Players) do
			if Sources ~= src then
				TriggerClientEvent("blipsystem:Exit", Sources, src)
                Wait(30)
			end
		end
	else
		NoClipPlayers[src] = nil
		BroadcastEnter(src, Players[src])
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- LISTA DO MAPA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("blipsystem:RequestPauseList")
AddEventHandler("blipsystem:RequestPauseList", function()
	local src = source
	local List = {}
	for k, v in pairs(Players) do
		if not NoClipPlayers[k] and ShouldReceiveBlip(src, k) then
			List[k] = v
		end
	end
	TriggerClientEvent("blipsystem:PauseList", src, List)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BLIPSYSTEM:ENTER
-----------------------------------------------------------------------------------------------------------------------------------------
local function IsEscolinha(source)
	local Passport = vRP.Passport(source)
	if not Passport then return false end
	return vRP.HasService(Passport, "Escolinha")
end

RegisterServerEvent("blipsystem:Enter")
AddEventHandler("blipsystem:Enter",function(source,Service,Connect)
	if IsEscolinha(source) then return end

	local Subgroup = GetPoliceSubgroup(source)
	if not Subgroup then
		Subgroup = Service
	end

	local isInAction = Player(source)["state"]["Action"] == true
	Players[source] = { vec3(0,0,0), Subgroup, isInAction }

	BroadcastEnter(source, Players[source])

	if Connect then
		local Send = {}
		for k, v in pairs(Players) do
			if not NoClipPlayers[k] and ShouldReceiveBlip(source, k) then
				Send[k] = v
			end
		end
		TriggerLatentClientEvent("blipsystem:Full", source, 5000, Send)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BLIPSYSTEM:EXIT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("blipsystem:Exit",function(source)
	BlipInvestigate[source] = nil
	NoClipPlayers[source] = nil
	if Players[source] then
		Players[source] = nil
		TriggerClientEvent("blipsystem:Clear",source)

		for Sources,_ in pairs(Players) do
			if Sources ~= source then
				TriggerClientEvent("blipsystem:Exit",Sources,source)
                Wait(30)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Disconnect",function(Passport,source)
	BlipInvestigate[source] = nil
	NoClipPlayers[source] = nil
	if Players[source] then
		Players[source] = nil

		for Sources,_ in pairs(Players) do
			TriggerClientEvent("blipsystem:Exit",Sources,source)
            Wait(30)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO /INVESTIGAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("investigar", function(source)
	if source == 0 then return end

	local Passport = vRP.Passport(source)
	if not Passport then return end

	if not vRP.HasGroup(Passport, "DIP") then
		TriggerClientEvent("Notify", source, "negado", "Somente a DIP pode usar essa função.")
		return
	end

	if not Players[source] then
		TriggerClientEvent("Notify", source, "negado", "Você precisa estar em serviço com blip no mapa para usar essa função.")
		return
	end

	if BlipInvestigate[source] then
		BlipInvestigate[source] = nil
		for k, _ in pairs(Players) do
			if BlipInvestigate[k] and k ~= source and not ShouldReceiveBlip(source, k) then
				TriggerClientEvent("blipsystem:Exit", source, k)
                Wait(30)
			end
		end
		BroadcastEnter(source, Players[source])
		TriggerClientEvent("Notify", source, "sucesso", "Função desativada: seu ponto de serviço voltou a aparecer para a equipe.")
	else
		BlipInvestigate[source] = true
		for Sources, _ in pairs(Players) do
			if Sources ~= source and not ShouldReceiveBlip(Sources, source) then
				TriggerClientEvent("blipsystem:Exit", Sources, source)
                Wait(30)
			end
		end
		for k, _ in pairs(Players) do
			if BlipInvestigate[k] and k ~= source and ShouldReceiveBlip(source, k) then
				TriggerClientEvent("blipsystem:Enter", source, k, Players[k])
                Wait(30)
			end
		end
		TriggerClientEvent("Notify", source, "sucesso", "Função ativada: seu ponto de serviço foi ocultado do mapa da equipe.")
	end
end)
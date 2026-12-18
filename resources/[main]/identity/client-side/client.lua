local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

vSERVER = Tunnel.getInterface("identity")

local OpenIdentity = {}
local IdentityOpened = false

local SecondsIdentity = 0

RegisterKeyMapping("+identidade","Ver identidade","keyboard","f11")
RegisterCommand("+identidade",function()
	if GetGameTimer() < SecondsIdentity then
		TriggerEvent("Notify","important","Aguarde alguns segundos antes de executar essa função novamente.")
		return
	end

	IdentityOpened = not IdentityOpened 

	if IdentityOpened then 
		local serverInfos = vSERVER.PlayerIdentity()
		if serverInfos then 
			SendNUIMessage({ action = "open", infos = serverInfos })
		else
			IdentityOpened = false
		end
	else
		SendNUIMessage({ action = "close"})
	end
	
	SecondsIdentity = GetGameTimer() + 1000
end)

Citizen.CreateThread(function()
	while true do
		local idle = 1000
		
		if IdentityOpened then
			idle = 1
			
			if IsControlJustPressed(0, 177) then
				IdentityOpened = false
				SendNUIMessage({ action = "close"})
			end
		end
		
		Citizen.Wait(idle)
	end
end)
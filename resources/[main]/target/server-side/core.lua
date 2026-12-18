-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRPC = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Soul = {}
Tunnel.bindInterface("target", Soul)
vCLIENT = Tunnel.getInterface("target")
vKEYBOARD = Tunnel.getInterface("keyboard")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Price = 5000
local Calls = {}
local List = {
	["North"] = vec3(1830.84,3683.93,34.9),
 	["South"] = vec3(1123.89,-1549.99,35.01)
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKIN
-----------------------------------------------------------------------------------------------------------------------------------------
function getClosestCoords(table)
 	local Location = nil
 	local ClosestCoord = nil 
 	local ClosestDistance = 100000
 	local Ped = GetPlayerPed(source)
 	local Coord = GetEntityCoords(Ped)

 	for k,v in pairs(table) do
	 	local Distance = #(v - Coord)

	 	if Distance <= ClosestDistance then 
		 	ClosestDistance = Distance
		 	ClosestCoord = v
		 	Location = k
	 	end
 	end

 	return Location, ClosestCoord
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKBED
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.CheckBedAnimation(targetId)
    local targetPed = GetPlayerPed(targetId)
    if targetPed then
        return IsEntityPlayingAnim(targetPed, "anim@gangops@morgue@table@", "body_search", 3)
    end
    return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKIN
-----------------------------------------------------------------------------------------------------------------------------------------
function CheckParamedic()
	local GetHospital, Coord = getClosestCoords(List)
	
	if GetHospital == "North" then
	 	local Table, Service = vRP.NumPermission("Paramedic02")
	 
	 	return parseInt(Service)
	elseif GetHospital == "South" then
	 	local Table, Service = vRP.NumPermission("Paramedic01")
	 
	 	return parseInt(Service)
	end
end

function Soul.HasParamedicDuty()
    local _, amount01 = vRP.NumPermission("Paramedic01")
    local _, amount02 = vRP.NumPermission("Paramedic02")

    if (amount01 and amount01 > 0) or (amount02 and amount02 > 0) then
        return true
    end

    return false
end



-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKIN
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.CheckIn()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
        local NumParamedic = CheckParamedic()
		if vRP.GetHealth(source) <= 100 then
            if NumParamedic > 0 and NumParamedic <= 0 then
                if vRP.PaymentFull(Passport, 15000) then
					vRP._UpgradeHunger(Passport, 30)
					vRP._UpgradeThirst(Passport, 30)
					TriggerEvent("Reposed", source, Passport, 900)

					return true
				end
            elseif NumParamedic <= 0 then
				if vRP.PaymentFull(Passport, Price * 2) then
					vRP._UpgradeHunger(Passport, 30)
					vRP._UpgradeThirst(Passport, 30)
					TriggerEvent("Reposed", source, Passport, 900)

					return true
				end
			else
				TriggerClientEvent("Notify",source,"important","Existem paramedicos em serviço.")
			end
		else
			if NumParamedic > 0 and NumParamedic <= 0 then
                if vRP.Request(source, "Prosseguir o tratamento por <b>$"..parseInt(15000).."</b> dólares?") then
                    if vRP.PaymentFull(Passport, 15000) then
                        vRP._UpgradeHunger(Passport, 30)
                        vRP._UpgradeThirst(Passport, 30)
                        TriggerEvent("Reposed", source, Passport, 900)

                        return true
                    end
                end
            elseif NumParamedic <= 0 then
				if vRP.Request(source, "Prosseguir o tratamento por <b>$"..parseInt(Price).."</b> dólares?") then
					if vRP.PaymentFull(Passport, Price) then
						vRP._UpgradeHunger(Passport, 30)
						vRP._UpgradeThirst(Passport, 30)
						TriggerEvent("Reposed", source, Passport, 900)
						return true
					end
				end
			else
				TriggerClientEvent("Notify",source,"important","Existem paramedicos em serviço.")
			end
		end
	end

	return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- TARGET:CALL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("target:Call")
AddEventHandler("target:Call", function(Service)
	local source = source
	local Passport = vRP.Passport(source)
	local Identity = vRP.Identity(Passport)
	if Passport and Identity then
		if not Calls[Service] then
			Calls[Service] = os.time()
		end

		if os.time() >= Calls[Service] then
			if vRP.Request(source, "Você realmente deseja ligar para <b>" .. Service .. "</b> por <b>$25</b>?") then
				TriggerClientEvent("emotes", source, "ligar")

				local Keyboard = vKEYBOARD.Area(source,"Qual o motivo do chamado?")
				if Keyboard then
					if vRP.PaymentFull(Passport,25) then
						local Coords = vRP.GetEntityCoords(source)
						local Permission = vRP.NumPermission(Service)
						for Passports,Sources in pairs(Permission) do
							async(function()
								TriggerClientEvent("NotifyPush",Sources,{ code = 20, phone = Identity["phone"], title = "Chamado de " .. Identity["name"] .. " " .. Identity["name2"], text = Keyboard[1], x = Coords["x"], y = Coords["y"], z = Coords["z"], time = "Recebido às " .. os.date("%H:%M"), blipColor = 2 })
							end)
						end

						Calls[Service] = os.time() + 350
					end
				end

				vRPC._Destroy(source, "one")
			end
		else
			local Cooldown = MinimalTimers(Calls[Service] - os.time())
			TriggerClientEvent("Notify", source, "important", "Aguarde <b>" .. Cooldown .. "</b>.", false, 5000)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TITULO ELEITOR (CARTORIO)
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("target:TituloEleitorDesk")
AddEventHandler("target:TituloEleitorDesk", function()
	local source = source
	vRP.TituloEleitorJuridicoRegister(source, nil, nil)
end)
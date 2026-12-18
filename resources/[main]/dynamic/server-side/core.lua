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
Tunnel.bindInterface("dynamic", Soul)
vKEYBOARD = Tunnel.getInterface("keyboard")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Animals = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- REGISTERANIMAL
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.RegisterAnimal(objNet)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		Animals[Passport] = objNet
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLEARANIMAL
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.ClearAnimal()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		TriggerEvent("DeletePed", Animals[Passport])
		Animals[Passport] = nil
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- TENCODES
-----------------------------------------------------------------------------------------------------------------------------------------
local Tencodes = {
	[1] = {
		tag = "QTI",
		text = "Abordagem de trânsito",
		blip = 77
	},
	[2] = {
		tag = "QTH",
		text = "Localização",
		blip = 3
	},
	[3] = {
		tag = "QRR",
		text = "Apoio com prioridade",
		blip = 38
	},
	[4] = {
		tag = "QRT",
		text = "Oficial desmaiado/ferido",
		blip = 3
	}
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- DYNAMIC:TENCODE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("dynamic:Tencode")
AddEventHandler("dynamic:Tencode",function(Code)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		local Ped = GetPlayerPed(source)
		local Coords = GetEntityCoords(Ped)
		local Identity = vRP.Identity(Passport)
		local Tencode = Tencodes[parseInt(Code)]
		if not Tencode then
			return
		end
		if Tencode["tag"] == "QRT" then
			local webhookMessage = "**Comando:** QRT" ..
				"\n**Passaporte:** " .. Passport ..
				"\n**Policial:** " .. Identity["name"] .. " " .. Identity["name2"] ..
				"\n**Coordenadas:** " .. math.floor(Coords["x"]) .. ", " .. math.floor(Coords["y"]) .. ", " .. math.floor(Coords["z"]) ..
				"\n**Horario:** " .. os.date("%d/%m/%Y %H:%M:%S")
			exports["vrp"]:Embed("qrt", webhookMessage)
		end
		local Service = vRP.NumPermission("Police", nil, true)
		for Passports,Sources in pairs(Service) do
			async(function()
				if Tencode["tag"] == "QRT" then
					vRPC._PlaySound(Sources,"Event_Start_Text","GTAO_FM_Events_Soundset")
					TriggerClientEvent("NotifyPush",Sources,{ code = Tencode["tag"], title = Tencode["text"], x = Coords["x"], y = Coords["y"], z = Coords["z"], name = "Oficial ferido", time = "Recebido às "..os.date("%H:%M"), blipColor = Tencode["blip"] })
				else
					TriggerClientEvent("NotifyPush",Sources,{ code = Tencode["tag"], title = Tencode["text"], x = Coords["x"], y = Coords["y"], z = Coords["z"], name = Identity["name"].." "..Identity["name2"], time = "Recebido às "..os.date("%H:%M"), blipColor = Tencode["blip"] })
				end
			end)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLASTER:APPLYTOCLOSEST
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.ApplyPlasterToClosest(targetSource, plasterType)
	local source = source
	local Passport = vRP.Passport(source)
	
	if not Passport then
		return
	end

	if not vRP.HasService(Passport, "Paramedic01") and not vRP.HasService(Passport, "Paramedic02") then
		TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar isso.", 5000)
		return
	end
	
	local targetPed = GetPlayerPed(targetSource)
	if not targetPed or targetPed == 0 then
		TriggerClientEvent("Notify", source, "negado", "Alvo inválido.", 5000)
		return
	end
		
	local model = GetEntityModel(targetPed)
	local isFemale = (model == GetHashKey("mp_f_freemode_01"))
	
	local validTypes = {}
	if isFemale then
		validTypes = { "perna_direita", "perna_esquerda", "braco_direito", "mao", "colar_cervical" }
	else
		validTypes = { "colar_cervical", "perna_direita", "perna_esquerda", "braco_direito", "braco_esquerdo", "mao_duas", "mao_direita", "mao_esquerda" }
	end
	
	local isValid = false
	for _, validType in ipairs(validTypes) do
		if validType == plasterType then
			isValid = true
			break
		end
	end
	
	if not isValid then
		TriggerClientEvent("Notify", source, "negado", "Tipo de gesso não disponível para este gênero.", 5000)
		return
	end
	
	TriggerClientEvent("plaster:ApplyPlaster", targetSource, targetSource, plasterType)
	
	local Identity = vRP.Identity(Passport)
	local TargetIdentity = vRP.Identity(vRP.Passport(targetSource))
	
	if Identity and TargetIdentity then
		TriggerClientEvent("Notify", source, "sucesso", "Gesso aplicado com sucesso!", 5000)
		TriggerClientEvent("Notify", targetSource, "importante", "O medico aplicou um gesso em você!", 5000)
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Disconnect", function(Passport)
	if Animals[Passport] then
		TriggerEvent("DeletePed", Animals[Passport])
		Animals[Passport] = nil
	end
end)

local perimeterNames = {
	["acougue"] = "Açougue",
	["bancopaleto"] = "Banco Paleto",
	["bancocentral"] = "Banco Central",
	["bobcat"] = "Bobcat",
	["container"] = "Container",
	["estacionamentomarrom"] = "Estacionamento Marrom",
	["fleeca68"] = "Flecca 68",
	["fleecachaves"] = "Flecca Chaves",
	["fleecalife"] = "Flecca Life",
	["fleecapraia"] = "Flecca Praia",
	["fleecashopping"] = "Flecca Shopping",
	["galinheiro"] = "Galinheiro",
	["hotelrosa"] = "Hotel Rosa",
	["joalheria"] = "Joalheria",
	["madeireira"] = "Madeireira",
	["mazebank"] = "Maze Bank",
	["mergulhador"] = "Mergulhador",
	["niobio"] = "Niobio",
	["observatorio"] = "Observatório",
	["pelados"] = "Pelados",
	["porto"] = "Porto",
	["prefeitura"] = "Prefeitura",
}

-- ATIVAR PERÍMETRO 
RegisterNetEvent("perimeter:Create")
AddEventHandler("perimeter:Create", function(areaId)
	local src = source
	if not areaId then return end
	local key = tostring(areaId)
	if not perimeterNames[key] then return end
	exports["soul-perimeter"]:ActivatePerimeter(key)
	TriggerClientEvent("dynamic:closeSystem", src)
	local name = perimeterNames[key]
	TriggerClientEvent("Notify",-1,"dpsinfo","O perímetro da ação ("..name..") está aberto, qualquer circulação será considerada hostil, favor saia da área imediatamente.",15000)
end)


-- DESATIVAR PERÍMETRO 
RegisterNetEvent("perimeter:Remove")
AddEventHandler("perimeter:Remove", function(areaId)
	local src = source
	if not areaId then return end
	local key = tostring(areaId)
	if not perimeterNames[key] then return end
	exports["soul-perimeter"]:DeactivatePerimeter(key)
	TriggerClientEvent("dynamic:closeSystem", src)
	local name = perimeterNames[key]
	TriggerClientEvent("Notify",-1,"dpsinfo","O perímetro da ação ("..name..") está fechado, podem circular novamente na área, obrigado pela colaboração.",15000)
end)
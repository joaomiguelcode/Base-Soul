-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPC = Tunnel.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
vSERVER = Tunnel.getInterface("dynamic")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local PlasterConfig = {
	["female"] = {
		["perna_direita"] = { type = "variation", id = 7, item = 365, texture = 0 },
		["perna_esquerda"] = { type = "variation", id = 7, item = 361, texture = 0 },
		["braco_direito"] = { type = "variation", id = 9, item = 334, texture = 0 },
		["braco_esquerdo"] = { type = "variation", id = 9, item = 335, texture = 0 },
		["mao_direita"] = { type = "variation", id = 5, item = 207, texture = 0 },
		["mao_esquerda"] = { type = "variation", id = 5, item = 206, texture = 0 },
		["mao_duas"] = { type = "variation", id = 5, item = 205, texture = 0 },
		["colar_cervical"] = { type = "variation", id = 7, item = 168, texture = 0 }
	},
	["male"] = {
		["colar_cervical"] = { type = "variation", id = 7, item = 243, texture = 0 },
		["perna_direita"] = { type = "variation", id = 9, item = 334, texture = 0 },
		["perna_esquerda"] = { type = "variation", id = 9, item = 303, texture = 0 },
		["braco_direito"] = { type = "variation", id = 8, item = 306, texture = 0 },
		["braco_esquerdo"] = { type = "variation", id = 8, item = 299, texture = 0 },
		["mao_duas"] = { type = "variation", id = 5, item = 137, texture = 0 },
		["mao_direita"] = { type = "variation", id = 5, item = 139, texture = 0 },
		["mao_esquerda"] = { type = "variation", id = 5, item = 138, texture = 0 }
	}
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- GETPLAYERGENDER
-----------------------------------------------------------------------------------------------------------------------------------------
function GetPlayerGender(ped)
	local model = GetEntityModel(ped)
	if model == GetHashKey("mp_f_freemode_01") then
		return "female"
	elseif model == GetHashKey("mp_m_freemode_01") then
		return "male"
	end
	return "male"
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- APPLYPLASTER
-----------------------------------------------------------------------------------------------------------------------------------------
function ApplyPlaster(ped, plasterType)
	local gender = GetPlayerGender(ped)
	local config = PlasterConfig[gender]
	
	if not config or not config[plasterType] then
		return false
	end
	
	local plasterData = config[plasterType]
	
	local function applyOne(data)
		if data.type == "variation" then
			local compId = parseInt(data.id)
			local itemId = parseInt(data.item)
			local textureId = parseInt(data.texture or 0)
			local numDrawables = GetNumberOfPedDrawableVariations(ped, compId)
			local numTextures = GetNumberOfPedTextureVariations(ped, compId, itemId)
			if itemId >= numDrawables or (numTextures > 0 and textureId >= numTextures) then
				return false
			end
			SetPedComponentVariation(ped, compId, itemId, textureId, 2)
		elseif data.type == "prop" then
			local propId = parseInt(data.id)
			local itemId = parseInt(data.item)
			local textureId = parseInt(data.texture or 0)
			SetPedPropIndex(ped, propId, itemId, textureId, true)
		end
		return true
	end
	
	if plasterData.items then
		for _, p in ipairs(plasterData.items) do
			applyOne(p)
		end
		return true
	end
	
	return applyOne(plasterData)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLASTER:APPLY
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("plaster:Apply")
AddEventHandler("plaster:Apply", function(plasterType)
	if not plasterType then
		TriggerEvent("Notify", "negado", "Tipo de gesso não especificado.", 5000)
		return
	end
		
	local closestPed = vRP.ClosestPed(3.0)
	
	if not closestPed or closestPed == 0 then
		TriggerEvent("Notify", "negado", "Nenhuma pessoa próxima encontrada.", 5000)
		return
	end
	
	TriggerEvent("dynamic:closeSystem")
	
	local ped = PlayerPedId()
	
	vRP._playAnim(true, {"amb@prop_human_parking_meter@female@idle_a", "idle_a_female"}, true)
	TriggerEvent("Progress", "Aplicando gesso...", 5000)
	
	TriggerEvent("Notify", "sucesso", "Aplicando gesso...", 1500)
	
	CreateThread(function()
		Wait(5000)
		
		vRP._stopAnim(false)
		
		local stillClosest = vRP.ClosestPed(3.0)
		if stillClosest and stillClosest == closestPed then
			vSERVER.ApplyPlasterToClosest(closestPed, plasterType)
		else
			TriggerEvent("Notify", "negado", "A pessoa se afastou.", 5000)
		end
	end)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLASTER:APPLYPLASTER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("plaster:ApplyPlaster")
AddEventHandler("plaster:ApplyPlaster", function(targetSource, plasterType)
	local ped = PlayerPedId()
	if DoesEntityExist(ped) then
		if ApplyPlaster(ped, plasterType) then
			TriggerEvent("Notify", "sucesso", "Gesso aplicado com sucesso!", 5000)
		else
			TriggerEvent("Notify", "negado", "Erro ao aplicar gesso.", 5000)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLASTER:REMOVEPLASTER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("plaster:RemovePlaster")
AddEventHandler("plaster:RemovePlaster", function(componentId, propId)
	local ped = PlayerPedId()
	if componentId then
		SetPedComponentVariation(ped, componentId, 0, 0, 2)
	end
	if propId then
		ClearPedProp(ped, propId)
	end
end)

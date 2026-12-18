-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRPS = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
vSERVER = Tunnel.getInterface("dynamic")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Dynamic = false
-----------------------------------------------------------------------------------------------------------------------------------------
-- ANIMAL
-----------------------------------------------------------------------------------------------------------------------------------------
local HashAnimal = nil
local SpawnAnimal = false
local FollowAnimal = false
-----------------------------------------------------------------------------------------------------------------------------------------
-- FARDAMENTOS
-----------------------------------------------------------------------------------------------------------------------------------------
local Uniforms = {
	["ROCAM"] = {
		["Masculino"] = {
			[1] = { 0, 0 },      -- Máscara
			[3] = { 0, 0 },      -- Mãos
			[4] = { 194, 11 },   -- Calça
			[5] = { 0, 0 },      -- Mochila
			[6] = { 25, 0 },     -- Sapatos
			[7] = { 241 },       -- Acessórios
			[8] = { 15, 0 },     -- Blusa
			[9] = { 66, 7 },     -- Colete
			[11] = { 535, 10 },  -- Jaqueta
			[0] = { 217, 0 },    -- Chapéu
			[2] = { 0, 0 },      -- Óculos
		},
		["Feminino"] = {
			[1] = { 0, 0 },      -- Máscara
			[3] = { 14, 0 },     -- Mãos
			[4] = { 218, 11 },   -- Calça
			[5] = { 0, 0 },      -- Mochila
			[6] = { 25, 0 },     -- Sapatos
			[7] = { 209 },       -- Acessórios
			[8] = { 2, 0 },      -- Blusa
			[9] = { 66, 7 },     -- Colete
			[11] = { 572, 10 },  -- Jaqueta
			[0] = { 215, 0 },    -- Chapéu
			[2] = { 0, 0 },      -- Óculos
		}
	},
	["GRA"] = {
		["Masculino"] = {
			[1] = { 0, 0 },      -- Máscara
			[3] = { 0, 0 },      -- Mãos
			[4] = { 194, 3 },    -- Calça
			[5] = { 0, 0 },      -- Mochila
			[6] = { 25, 0 },     -- Sapatos
			[7] = { 241 },       -- Acessórios
			[8] = { 15, 0 },     -- Blusa
			[9] = { 66, 5 },     -- Colete
			[11] = { 534, 10 },  -- Jaqueta
			[2] = { 0, 0 },      -- Óculos
		},
		["Feminino"] = {
			[1] = { 0, 0 },      -- Máscara
			[3] = { 14, 0 },     -- Mãos
			[4] = { 211, 3 },    -- Calça
			[5] = { 0, 0 },      -- Mochila
			[6] = { 25, 0 },     -- Sapatos
			[7] = { 209 },       -- Acessórios
			[8] = { 2, 0 },      -- Blusa
			[9] = { 66, 5 },     -- Colete
			[11] = { 571, 10 },  -- Jaqueta
			[2] = { 0, 0 },      -- Óculos
		}
	},
	["GRR"] = {
		["Masculino"] = {
			[1] = { 0, 0 },      -- Máscara
			[3] = { 0, 0 },      -- Mãos
			[4] = { 194, 12 },   -- Calça
			[5] = { 0, 0 },      -- Mochila
			[6] = { 25, 0 },     -- Sapatos
			[7] = { 241 },       -- Acessórios
			[8] = { 15, 0 },     -- Blusa
			[9] = { 66, 6 },     -- Colete
			[11] = { 535, 0 },   -- Jaqueta
			[2] = { 0, 0 },      -- Óculos
		},
		["Feminino"] = {
			[1] = { 0, 0 },      -- Máscara
			[3] = { 14, 0 },     -- Mãos
			[4] = { 211, 12 },   -- Calça
			[5] = { 0, 0 },      -- Mochila
			[6] = { 25, 0 },     -- Sapatos
			[7] = { 209 },       -- Acessórios
			[8] = { 2, 0 },      -- Blusa
			[9] = { 66, 6 },     -- Colete
			[11] = { 572, 0 },   -- Jaqueta
			[2] = { 0, 0 },      -- Óculos
		}
	},
	["GOT"] = {
		["Masculino"] = {
			[1] = { 0, 0 },      -- Máscara
			[3] = { 0, 0 },      -- Mãos
			[4] = { 194, 0 },    -- Calça
			[5] = { 0, 0 },      -- Mochila
			[6] = { 25, 0 },     -- Sapatos
			[7] = { 241 },       -- Acessórios
			[8] = { 15, 0 },     -- Blusa
			[9] = { 66, 2 },     -- Colete
			[11] = { 533, 0 },   -- Jaqueta
			[2] = { 0, 0 },      -- Óculos
		},
		["Feminino"] = {
			[1] = { 0, 0 },      -- Máscara
			[3] = { 14, 0 },     -- Mãos
			[4] = { 218, 0 },    -- Calça
			[5] = { 0, 0 },      -- Mochila
			[6] = { 25, 0 },     -- Sapatos
			[7] = { 209 },       -- Acessórios
			[8] = { 2, 0 },      -- Blusa
			[9] = { 66, 2 },     -- Colete
			[11] = { 570, 0 },   -- Jaqueta
			[2] = { 0, 0 },      -- Óculos
		}
	},
	["COE"] = {
		["Masculino"] = {
			[1] = { 0, 0 },      -- Máscara
			[3] = { 0, 0 },      -- Mãos
			[4] = { 194, 0 },    -- Calça
			[5] = { 0, 0 },      -- Mochila
			[6] = { 25, 0 },     -- Sapatos
			[7] = { 241 },       -- Acessórios
			[8] = { 15, 0 },     -- Blusa
			[9] = { 66, 1 },     -- Colete
			[11] = { 532, 0 },   -- Jaqueta
			[2] = { 0, 0 },      -- Óculos
		},
		["Feminino"] = {
			[1] = { 0, 0 },      -- Máscara
			[3] = { 14, 0 },     -- Mãos
			[4] = { 218, 0 },    -- Calça
			[5] = { 0, 0 },      -- Mochila
			[6] = { 25, 0 },     -- Sapatos
			[7] = { 209 },       -- Acessórios
			[8] = { 2, 0 },      -- Blusa
			[9] = { 66, 1 },     -- Colete
			[11] = { 569, 0 },   -- Jaqueta
			[2] = { 0, 0 },      -- Óculos
		}
	},
	["DIP"] = {
		["Masculino"] = {
			[1] = { 169, 0 },    -- Máscara
			[3] = { 0, 0 },      -- Mãos
			[4] = { 194, 0 },    -- Calça
			[5] = { 0, 0 },      -- Mochila
			[6] = { 25, 0 },     -- Sapatos
			[7] = { 241 },       -- Acessórios
			[8] = { 15, 0 },     -- Blusa
			[9] = { 66, 0 },     -- Colete
			[11] = { 534, 0 },   -- Jaqueta
			[2] = { 0, 0 },      -- Óculos
		},
		["Feminino"] = {
			[1] = { 0, 0 },      -- Máscara
			[3] = { 14, 0 },     -- Mãos
			[4] = { 218, 0 },    -- Calça
			[5] = { 302, 0 },    -- Mochila
			[6] = { 25, 0 },     -- Sapatos
			[7] = { 209 },       -- Acessórios
			[8] = { 2, 0 },      -- Blusa
			[9] = { 66, 0 },     -- Colete
			[11] = { 571, 0 },   -- Jaqueta
			[2] = { 0, 0 },      -- Óculos
		}
	},
	["RPS"] = {
		["Recruta"] = {
			["Masculino"] = {
				[1] = { 0, 0 },       -- Máscara
				[3] = { 0, 0 },       -- Mãos
				[4] = { 194, 0 },     -- Calça
				[5] = { 0, 0 },       -- Mochila
				[6] = { 25, 0 },      -- Sapatos
				[7] = { 241 },        -- Acessórios
				[8] = { 212, 0 },     -- Blusa
				[9] = { 67, 0 },      -- Colete
				[11] = { 531, 2 },    -- Jaqueta
				[2] = { 0, 0 },       -- Óculos
			},
			["Feminino"] = {
				[1] = { 0, 0 },       -- Máscara
				[3] = { 14, 0 },      -- Mãos
				[4] = { 218, 0 },     -- Calça
				[5] = { 0, 0 },       -- Mochila
				[6] = { 25, 0 },      -- Sapatos
				[7] = { 209 },        -- Acessórios
				[8] = { 255, 0 },     -- Blusa
				[9] = { 64, 1 },      -- Colete
				[11] = { 568, 2 },    -- Jaqueta
				[2] = { 0, 0 },       -- Óculos
			}
		},
		["Soldado"] = {
			["Masculino"] = {
				[1] = { 0, 0 },       -- Máscara
				[3] = { 0, 0 },       -- Mãos
				[4] = { 194, 0 },     -- Calça
				[5] = { 0, 0 },       -- Mochila
				[6] = { 25, 0 },      -- Sapatos
				[7] = { 241 },        -- Acessórios
				[8] = { 15, 0 },      -- Blusa
				[9] = { 65, 1 },      -- Colete
				[11] = { 531, 3 },    -- Jaqueta
				[2] = { 0, 0 },       -- Óculos
			},
			["Feminino"] = {
				[1] = { 0, 0 },       -- Máscara
				[3] = { 14, 0 },      -- Mãos
				[4] = { 218, 0 },     -- Calça
				[5] = { 0, 0 },       -- Mochila
				[6] = { 25, 0 },      -- Sapatos
				[7] = { 209 },        -- Acessórios
				[8] = { 2, 0 },       -- Blusa
				[9] = { 65, 1 },      -- Colete
				[11] = { 568, 3 },    -- Jaqueta
				[2] = { 0, 0 },       -- Óculos
			}
		},
		["Cabo"] = {
			["Masculino"] = {
				[1] = { 0, 0 },       -- Máscara
				[3] = { 0, 0 },       -- Mãos
				[4] = { 194, 0 },     -- Calça
				[5] = { 0, 0 },       -- Mochila
				[6] = { 25, 0 },      -- Sapatos
				[7] = { 241 },        -- Acessórios
				[8] = { 15, 0 },      -- Blusa
				[9] = { 65, 2 },      -- Colete
				[11] = { 531, 4 },    -- Jaqueta
				[2] = { 0, 0 },       -- Óculos
			},
			["Feminino"] = {
				[1] = { 0, 0 },       -- Máscara
				[3] = { 0, 0 },       -- Mãos
				[4] = { 211, 0 },     -- Calça
				[5] = { 0, 0 },       -- Mochila
				[6] = { 25, 0 },      -- Sapatos
				[7] = { 209 },        -- Acessórios
				[8] = { 14, 0 },      -- Blusa
				[9] = { 62, 0 },      -- Colete
				[11] = { 573, 4 },    -- Jaqueta
				[2] = { 0, 0 },       -- Óculos
			}
		},
		["3º Sargento"] = {
			["Masculino"] = {
				[1] = { 0, 0 },       -- Máscara
				[3] = { 0, 0 },       -- Mãos
				[4] = { 194, 0 },     -- Calça
				[5] = { 0, 0 },       -- Mochila
				[6] = { 25, 0 },      -- Sapatos
				[7] = { 241 },        -- Acessórios
				[8] = { 210, 0 },     -- Blusa
				[9] = { 62, 3 },      -- Colete
				[11] = { 531, 5 },    -- Jaqueta
				[2] = { 0, 0 },       -- Óculos
			},
			["Feminino"] = {
				[1] = { 0, 0 },       -- Máscara
				[3] = { 0, 0 },       -- Mãos
				[4] = { 211, 0 },     -- Calça
				[5] = { 0, 0 },       -- Mochila
				[6] = { 25, 0 },      -- Sapatos
				[7] = { 209 },        -- Acessórios
				[8] = { 14, 0 },      -- Blusa
				[9] = { 62, 0 },      -- Colete
				[11] = { 573, 5 },    -- Jaqueta
				[2] = { 0, 0 },       -- Óculos
			}
		}
	}
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADDBUTTON
-----------------------------------------------------------------------------------------------------------------------------------------
exports("AddButton",function(title,description,trigger,par,id,server)
	SendNUIMessage({ addbutton = true, title = title, description = description, trigger = trigger, par = par, id = id, server = server   })
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SUBMENU
-----------------------------------------------------------------------------------------------------------------------------------------
exports("SubMenu",function(title,description,id,icon)
	SendNUIMessage({ addmenu = true, title = title, description = description, menuid = id, icon = icon or nil })
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- OPENMENU
-----------------------------------------------------------------------------------------------------------------------------------------
exports("openMenu",function()
	SendNUIMessage({ show = true })
	SetNuiFocus(true,true)
	Dynamic = true
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLOSEMENU
-----------------------------------------------------------------------------------------------------------------------------------------
exports("closeMenu",function()
    SendNUIMessage({ close = true })
    SetNuiFocus(false,false)
    Dynamic = false
end)

exports("isMenuOpen",function()
	return Dynamic
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLICKED
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("clicked",function(Data,Callback)
	if Data["trigger"] and Data["trigger"] ~= "" then
		if Data["server"] == "true" then
			TriggerServerEvent(Data["trigger"],Data["param"])
		else
			TriggerEvent(Data["trigger"],Data["param"])
		end
	end

	Callback("Ok")
end)

RegisterNetEvent("execCmd")
AddEventHandler("execCmd",function(string)
	ExecuteCommand(string)
	SendNUIMessage({ close = true })
	SetNuiFocus(false,false)
	Dynamic = false
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLOSE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("close",function(Data,Callback)
	SetNuiFocus(false,false)
	Dynamic = false

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DYNAMIC:CLOSESYSTEM
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("dynamic:closeSystem")
AddEventHandler("dynamic:closeSystem",function()
	if Dynamic then
		SendNUIMessage({ close = true })
		SetNuiFocus(false,false)
		Dynamic = false
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GLOBALFUNCTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("globalFunctions",function()
	if not LocalPlayer["state"]["Commands"] and not LocalPlayer["state"]["Handcuff"] and not LocalPlayer["state"]["Prison"] and not Dynamic and not IsPauseMenuActive() then
		local Ped = PlayerPedId()
		local Coords = GetEntityCoords(Ped)

		if GetEntityHealth(Ped) > 100 then
			if HashAnimal ~= nil then
				exports["dynamic"]:AddButton("Seguir","Seguir o proprietário.","dynamic:animalFunctions","follow","animals",false)
				exports["dynamic"]:AddButton("Colocar no Veículo","Colocar o animal no veículo.","dynamic:animalFunctions","putvehicle","animals",false)
				exports["dynamic"]:AddButton("Remover do Veículo","Remover o animal no veículo.","dynamic:animalFunctions","removevehicle","animals",false)
				exports["dynamic"]:SubMenu("Domésticos","Tudo sobre animais domésticos.","animals")
			end
			if LocalPlayer["state"]["Premium"] then
				exports["dynamic"]:AddButton("Vestir Premium", "Vestir-se com as vestimentas guardadas.", "player:Outfit",
					"aplicarpre", "wardrobe", true)
				exports["dynamic"]:AddButton("Guardar Premium", "Salvar suas vestimentas do corpo.", "player:Outfit",
					"salvarpre", "wardrobe", true)

				exports["dynamic"]:AddButton("Vestir Premium2", "Vestir-se com as vestimentas guardadas.",
					"player:Outfit", "aplicarpre2", "wardrobe", true)
				exports["dynamic"]:AddButton("Guardar Premium2", "Salvar suas vestimentas do corpo.", "player:Outfit",
					"salvarpre2", "wardrobe", true)

				exports["dynamic"]:AddButton("Vestir Premium3", "Vestir-se com as vestimentas guardadas.",
					"player:Outfit", "aplicarpre3", "wardrobe", true)
				exports["dynamic"]:AddButton("Guardar Premium3", "Salvar suas vestimentas do corpo.", "player:Outfit",
					"salvarpre3", "wardrobe", true)
				exports["dynamic"]:AddButton("Remover", "Remover suas vestimentas do corpo.", "player:Outfit", "remover",
					"wardrobe", true)
			end

			exports["dynamic"]:AddButton("Vestir", "Vestir-se com as vestimentas guardadas.", "player:Outfit", "aplicar",
				"wardrobe", true)
			exports["dynamic"]:AddButton("Guardar", "Salvar suas vestimentas do corpo.", "player:Outfit", "salvar",
				"wardrobe", true)

			exports["dynamic"]:AddButton("Vestir2", "Vestir-se com as vestimentas guardadas.", "player:Outfit",
				"aplicar2", "wardrobe", true)
			exports["dynamic"]:AddButton("Guardar2", "Salvar suas vestimentas do corpo.", "player:Outfit", "salvar2",
				"wardrobe", true)
			if LocalPlayer["state"]["Premium"] then
				exports["dynamic"]:AddButton("Vestir Premium","Vestir-se com as vestimentas guardadas.","player:Outfit","aplicarpre","wardrobe",true)
				exports["dynamic"]:AddButton("Guardar Premium","Salvar suas vestimentas do corpo.","player:Outfit","salvarpre","wardrobe",true)
			end
			exports["dynamic"]:AddButton("Remover", "Remover suas vestimentas do corpo.", "player:Outfit", "remover",
				"wardrobe", true)

			-- exports["dynamic"]:AddButton("Armário", "Abrir lista com todas as vestimentas.", "wardoble:open", "", "", false)	
			exports["dynamic"]:AddButton("Desbugar", "Recarregar o personagem.", "barbershop:Debug", "", "", true)
			exports["dynamic"]:AddButton("Guarda-Roupa", "Abrir o sistema de guarda-roupa.", "execCmd", "wardrobe", "", false)

			-- exports["dynamic"]:AddButton("Chapéu", "Colocar/Retirar o chapéu.", "player:Outfit", "Hat", "clothes", true)
			-- exports["dynamic"]:AddButton("Máscara", "Colocar/Retirar a máscara.", "player:Outfit", "Mask", "clothes",
			-- 	true)
			-- exports["dynamic"]:AddButton("Óculos", "Colocar/Retirar o óculos.", "player:Outfit", "Glasses", "clothes",
			-- 	true)
			-- exports["dynamic"]:AddButton("Camisa", "Colocar/Retirar a camisa.", "player:Outfit", "Shirt", "clothes", true)
			-- exports["dynamic"]:AddButton("Jaqueta", "Colocar/Retirar a jaqueta.", "player:Outfit", "Torso", "clothes",
			-- 	true)
			-- exports["dynamic"]:AddButton("Mãos", "Ajustas as mãos.", "player:Outfit", "Arms", "clothes", true)
			-- exports["dynamic"]:AddButton("Colete", "Colocar/Retirar o colete.", "player:Outfit", "Vest", "clothes", true)
			-- exports["dynamic"]:AddButton("Calça", "Colocar/Retirar a calça.", "player:Outfit", "Pants", "clothes", true)
			-- exports["dynamic"]:AddButton("Sapatos", "Colocar/Retirar o sapato.", "player:Outfit", "Shoes", "clothes",
			-- 	true)
			-- exports["dynamic"]:AddButton("Acessórios", "Colocar/Retirar os acessórios.", "player:Outfit", "Accessory",
			-- 	"clothes", true)
			-- exports["dynamic"]:SubMenu("Roupas", "Colocar/Retirar roupas.", "clothes")
			local Vehicle = vRP.ClosestVehicle(7)
			if IsEntityAVehicle(Vehicle) then
				if not IsPedInAnyVehicle(Ped) then
					if vRP.ClosestPed(3) then
						exports["dynamic"]:AddButton("Colocar no Veículo","Colocar no veículo mais próximo.","player:cvFunctions","cv","closestpeds",true)
						exports["dynamic"]:AddButton("Remover do Veículo","Remover do veículo mais próximo.","player:cvFunctions","rv","closestpeds",true)

						exports["dynamic"]:SubMenu("Jogador","Pessoa mais próxima de você.","closestpeds")
					end
				else
					exports["dynamic"]:AddButton("Sentar no Motorista","Sentar no banco do motorista.","player:seatPlayer","0","vehicle",false)
					exports["dynamic"]:AddButton("Sentar no Passageiro","Sentar no banco do passageiro.","player:seatPlayer","1","vehicle",false)
					exports["dynamic"]:AddButton("Sentar em Outros","Sentar no banco do passageiro.","player:seatPlayer","2","vehicle",false)
					exports["dynamic"]:AddButton("Mexer nos Vidros","Levantar/Abaixar os vidros.","player:Windows","","vehicle",false)

					exports["dynamic"]:SubMenu("Veículo","Funções do veículo.","vehicle")
				end
			end

			if GetResourceState("heyy_houses") == "started" then
				-- local house = exports["heyy_houses"]:getNearestProperty(15.0)
				if house then
					local pData = exports.heyy_houses:getPropertyData(house)
					local garageIdentifier = pData.garageIdentifier or house
					exports["dynamic"]:AddButton("Garagem", "Adicionar/Reajustar a garagem.", "heyy_houses:setGarage", garageIdentifier, "propertys", true)
				end
			end

			exports["dynamic"]:AddButton("Propriedades disponíveis", "Marcar/desmarcar casas disponíveis.", "execCmd", "casas", "propertys", false)
			exports["dynamic"]:SubMenu("Propriedades","Funções relacionadas aos imóveis.","propertys")

			exports["dynamic"]:AddButton("Rebocar","Colocar/Remover o veículo na prancha.","towdriver:invokeTow","","others",false)
			exports["dynamic"]:AddButton("Ferimentos","Verificar ferimentos no corpo.","paramedic:Injuries","","others",false)
			exports["dynamic"]:SubMenu("Outros","Todas as funções do personagem.","others")

			exports["dynamic"]:openMenu()
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DYNAMIC:APPLYUNIFORM
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("dynamic:applyUniform")
AddEventHandler("dynamic:applyUniform", function(uniformData)
	local Ped = PlayerPedId()
	local model = GetEntityModel(Ped)
	local gender = (model == GetHashKey("mp_m_freemode_01")) and "Masculino" or "Feminino"
	
	if type(uniformData) == "string" then
		local parts = {}
		for part in string.gmatch(uniformData, "[^|]+") do
			table.insert(parts, part)
		end
		
		local unit = parts[1]
		local rank = parts[2] ~= "none" and parts[2] or nil
		
		local uniform = nil
		
		if not Uniforms[unit] then
			TriggerEvent("Notify", "negado", "Unidade não encontrada!", 5000)
			return
		end
		
		if rank then
			if Uniforms[unit][rank] and Uniforms[unit][rank][gender] then
				uniform = Uniforms[unit][rank][gender]
			end
		else
			if Uniforms[unit][gender] then
				uniform = Uniforms[unit][gender]
			end
		end
		
		if uniform then
			
			if uniform[1] then TriggerEvent("trocarmascara", uniform[1][1], uniform[1][2]) end
			if uniform[2] then TriggerEvent("trocaroculos", uniform[2][1], uniform[2][2]) end
			if uniform[3] then TriggerEvent("trocarmaos", uniform[3][1], uniform[3][2]) end
			if uniform[4] then TriggerEvent("trocarcalca", uniform[4][1], uniform[4][2]) end
			if uniform[5] then TriggerEvent("trocarmochila", uniform[5][1], uniform[5][2]) end
			if uniform[6] then TriggerEvent("trocarsapatos", uniform[6][1], uniform[6][2]) end
			if uniform[7] then TriggerEvent("trocaracessorios", uniform[7][1], uniform[7][2]) end
			if uniform[8] then TriggerEvent("trocarblusa", uniform[8][1], uniform[8][2]) end
			if uniform[9] then TriggerEvent("trocarcolete", uniform[9][1], uniform[9][2]) end
			if uniform[11] then TriggerEvent("trocarjaqueta", uniform[11][1], uniform[11][2]) end
			if uniform[0] then TriggerEvent("trocarchapeu", uniform[0][1], uniform[0][2]) end
			
			TriggerEvent("Notify", "sucesso", "Fardamento aplicado com sucesso!", 5000)
		else
			TriggerEvent("Notify", "negado", "Fardamento não encontrado para seu gênero!", 5000)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- EMERGENCYFUNCTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("emergencyFunctions",function()
	if (LocalPlayer["state"]["Police"] or LocalPlayer["state"]["PoliceNorte"] or LocalPlayer["state"]["Paramedic01"] or LocalPlayer["state"]["Paramedic02"]) and not IsPauseMenuActive() then
		if not LocalPlayer["state"]["Commands"] and not LocalPlayer["state"]["Handcuff"] and not Dynamic and MumbleIsConnected() then
			local Ped = PlayerPedId()
			if LocalPlayer["state"]["Police"] then
				if GetEntityHealth(Ped) > 100 then
				-- =========================
				-- SUBMENU PERÍMETROS
				-- =========================
				exports["dynamic"]:AddButton("Açougue", "Ativar perímetro Açougue.", "perimeter:Create", "acougue", "perimeters", true)
				exports["dynamic"]:AddButton("Banco Paleto", "Ativar perímetro Banco Paleto.", "perimeter:Create", "bancopaleto", "perimeters", true)
				exports["dynamic"]:AddButton("Banco central", "Ativar perímetro BC.", "perimeter:Create", "bancocentral", "perimeters", true)
				exports["dynamic"]:AddButton("Bobcat", "Ativar perímetro Bobcat.", "perimeter:Create", "bobcat", "perimeters", true)
				exports["dynamic"]:AddButton("Container", "Ativar perímetro Container.", "perimeter:Create", "container", "perimeters", true)
				exports["dynamic"]:AddButton("Estacionamento Marrom", "Ativar perímetro Estacionamento Marrom.", "perimeter:Create", "estacionamentomarrom", "perimeters", true)
				exports["dynamic"]:AddButton("Flecca 68", "Ativar perímetro Flecca 68.", "perimeter:Create", "fleeca68", "perimeters", true)
				exports["dynamic"]:AddButton("Flecca Chaves", "Ativar perímetro Flecca Chaves.", "perimeter:Create", "fleecachaves", "perimeters", true)
				exports["dynamic"]:AddButton("Flecca Life", "Ativar perímetro Flecca Life.", "perimeter:Create", "fleecalife", "perimeters", true)
				exports["dynamic"]:AddButton("Flecca Praia", "Ativar perímetro Flecca Praia.", "perimeter:Create", "fleecapraia", "perimeters", true)
				exports["dynamic"]:AddButton("Flecca Shopping", "Ativar perímetro Flecca Shopping.", "perimeter:Create", "fleecashopping", "perimeters", true)
				exports["dynamic"]:AddButton("Galinheiro", "Ativar perímetro Galinheiro.", "perimeter:Create", "galinheiro", "perimeters", true)
				exports["dynamic"]:AddButton("Hotel Rosa", "Ativar perímetro Hotel Rosa.", "perimeter:Create", "hotelrosa", "perimeters", true)
				exports["dynamic"]:AddButton("Joalheria", "Ativar perímetro Joalheria.", "perimeter:Create", "joalheria", "perimeters", true)
				exports["dynamic"]:AddButton("Madeireira", "Ativar perímetro Madeireira.", "perimeter:Create", "madeireira", "perimeters", true)
				exports["dynamic"]:AddButton("Maze Bank", "Ativar perímetro Maze Bank.", "perimeter:Create", "mazebank", "perimeters", true)
				exports["dynamic"]:AddButton("Mergulhador", "Ativar perímetro Mergulhador.", "perimeter:Create", "mergulhador", "perimeters", true)
				exports["dynamic"]:AddButton("Niobio", "Ativar perímetro Niobio.", "perimeter:Create", "niobio", "perimeters", true)
				exports["dynamic"]:AddButton("Observatório", "Ativar perímetro Observatório.", "perimeter:Create", "observatorio", "perimeters", true)
				exports["dynamic"]:AddButton("Pelados", "Ativar perímetro Pelados.", "perimeter:Create", "pelados", "perimeters", true)
				exports["dynamic"]:AddButton("Porto", "Ativar perímetro Porto.", "perimeter:Create", "porto", "perimeters", true)
				exports["dynamic"]:AddButton("Prefeitura", "Ativar perímetro Prefeitura.", "perimeter:Create", "prefeitura", "perimeters", true)
				-- =========================
				-- SUBMENU REMOVER
				-- =========================
				exports["dynamic"]:AddButton("Açougue", "Remover perímetro Açougue.", "perimeter:Remove", "acougue", "perimeters_off", true)
				exports["dynamic"]:AddButton("Banco Paleto", "Remover perímetro Banco Paleto.", "perimeter:Remove", "bancopaleto", "perimeters_off", true)
				exports["dynamic"]:AddButton("Banco Central", "Remover perímetro BC.", "perimeter:Remove", "bancocentral", "perimeters_off", true)
				exports["dynamic"]:AddButton("Bobcat", "Remover perímetro Bobcat.", "perimeter:Remove", "bobcat", "perimeters_off", true)
				exports["dynamic"]:AddButton("Container", "Remover perímetro Container.", "perimeter:Remove", "container", "perimeters_off", true)
				exports["dynamic"]:AddButton("Estacionamento Marrom", "Remover perímetro Estacionamento Marrom.", "perimeter:Remove", "estacionamentomarrom", "perimeters_off", true)
				exports["dynamic"]:AddButton("Flecca 68", "Remover perímetro Flecca 68.", "perimeter:Remove", "fleeca68", "perimeters_off", true)
				exports["dynamic"]:AddButton("Flecca Chaves", "Remover perímetro Flecca Chaves.", "perimeter:Remove", "fleecachaves", "perimeters_off", true)
				exports["dynamic"]:AddButton("Flecca Life", "Remover perímetro Flecca Life.", "perimeter:Remove", "fleecalife", "perimeters_off", true)
				exports["dynamic"]:AddButton("Flecca Praia", "Remover perímetro Flecca Praia.", "perimeter:Remove", "fleecapraia", "perimeters_off", true)
				exports["dynamic"]:AddButton("Flecca Shopping", "Remover perímetro Flecca Shopping.", "perimeter:Remove", "fleecashopping", "perimeters_off", true)
				exports["dynamic"]:AddButton("Galinheiro", "Remover perímetro Galinheiro.", "perimeter:Remove", "galinheiro", "perimeters_off", true)
				exports["dynamic"]:AddButton("Hotel Rosa", "Remover perímetro Hotel Rosa.", "perimeter:Remove", "hotelrosa", "perimeters_off", true)
				exports["dynamic"]:AddButton("Joalheria", "Remover perímetro Joalheria.", "perimeter:Remove", "joalheria", "perimeters_off", true)
				exports["dynamic"]:AddButton("Madeireira", "Remover perímetro Madeireira.", "perimeter:Remove", "madeireira", "perimeters_off", true)
				exports["dynamic"]:AddButton("Maze Bank", "Remover perímetro Maze Bank.", "perimeter:Remove", "mazebank", "perimeters_off", true)
				exports["dynamic"]:AddButton("Mergulhador", "Remover perímetro Mergulhador.", "perimeter:Remove", "mergulhador", "perimeters_off", true)
				exports["dynamic"]:AddButton("Niobio", "Remover perímetro Niobio.", "perimeter:Remove", "niobio", "perimeters_off", true)
				exports["dynamic"]:AddButton("Observatório", "Remover perímetro Observatório.", "perimeter:Remove", "observatorio", "perimeters_off", true)
				exports["dynamic"]:AddButton("Pelados", "Remover perímetro Pelados.", "perimeter:Remove", "pelados", "perimeters_off", true)
				exports["dynamic"]:AddButton("Porto", "Remover perímetro Porto.", "perimeter:Remove", "porto", "perimeters_off", true)
				exports["dynamic"]:AddButton("Prefeitura", "Remover perímetro Prefeitura.", "perimeter:Remove", "prefeitura", "perimeters_off", true)

				exports["dynamic"]:SubMenu("Ativar Ações","Ativar perímetros individualmente.","perimeters")
				exports["dynamic"]:SubMenu("Remover Ações","Remover perímetros individualmente.","perimeters_off")
					
					exports["dynamic"]:AddButton("Carregar","Carregar a pessoa mais próxima.","player:carryPlayer","","player",true)
					exports["dynamic"]:AddButton("Colocar no Veículo","Colocar no veículo mais próximo.","player:cvFunctions","cv","player",true)
					exports["dynamic"]:AddButton("Remover do Veículo","Remover do veículo mais próximo.","player:cvFunctions","rv","player",true)
					exports["dynamic"]:AddButton("Remover Chapéu","Remover da pessoa mais próxima.","skinshop:Remove","Hat","player",true)
					exports["dynamic"]:AddButton("Remover Máscara","Remover da pessoa mais próxima.","skinshop:Remove","Mask","player",true)
					exports["dynamic"]:AddButton("Remover Óculos","Remover da pessoa mais próxima.","skinshop:Remove","Glasses","player",true)
					exports["dynamic"]:SubMenu("Jogador","Pessoa mais próxima de você.","player")
					exports["dynamic"]:AddButton("GOT","Aplicar fardamento GOT.","dynamic:applyUniform","GOT|none","uniforms",false)
					exports["dynamic"]:AddButton("COE","Aplicar fardamento COE.","dynamic:applyUniform","COE|none","uniforms",false)
					exports["dynamic"]:AddButton("DIP","Aplicar fardamento DIP.","dynamic:applyUniform","DIP|none","uniforms",false)
					exports["dynamic"]:AddButton("ROCAM","Aplicar fardamento ROCAM.","dynamic:applyUniform","ROCAM|none","uniforms",false)
					exports["dynamic"]:AddButton("GRA","Aplicar fardamento GRA.","dynamic:applyUniform","GRA|none","uniforms",false)
					exports["dynamic"]:AddButton("GRR","Aplicar fardamento GRR.","dynamic:applyUniform","GRR|none","uniforms",false)
					exports["dynamic"]:AddButton("RPS - Recruta","Aplicar fardamento Recruta.","dynamic:applyUniform","RPS|Recruta","uniforms",false)
					exports["dynamic"]:AddButton("RPS - Soldado","Aplicar fardamento Soldado.","dynamic:applyUniform","RPS|Soldado","uniforms",false)
					exports["dynamic"]:AddButton("RPS - Cabo","Aplicar fardamento Cabo.","dynamic:applyUniform","RPS|Cabo","uniforms",false)
					exports["dynamic"]:AddButton("RPS - 3º Sargento","Aplicar fardamento 3º Sargento.","dynamic:applyUniform","RPS|3º Sargento","uniforms",false)
					exports["dynamic"]:SubMenu("Fardamentos","Fardamentos das unidades policiais.","uniforms")
					exports["dynamic"]:AddButton("Tablet Policial","Abrir tablet policial.","heyy_mdt:openUI","",false,false)
					exports["dynamic"]:AddButton("Tablet Escalações","Abrir tablet escalação.","police:openEscalationSystem","",false,false)
					exports["dynamic"]:AddButton("Entrar em Ação", "Entrar no Modo Ação", "execCmd", "acao", "", false)
					exports["dynamic"]:AddButton("Iniciar Timer", "Iniciar contagem", "execCmd", "gotimer", "", false)
					TriggerEvent("perimeter:Dynamic")
					TriggerEvent("police_perimeters:Dynamic")
				end
				exports["dynamic"]:openMenu()
			elseif LocalPlayer["state"]["Paramedic01"] or LocalPlayer["state"]["Paramedic02"] then
				if GetEntityHealth(Ped) > 100 and not IsPedInAnyVehicle(Ped) then
					exports["dynamic"]:AddButton("Carregar","Carregar a pessoa mais próxima.","player:carryPlayer","","player",true)
					exports["dynamic"]:AddButton("Colocar no Veículo","Colocar no veículo mais próximo.","player:cvFunctions","cv","player",true)
					exports["dynamic"]:AddButton("Remover do Veículo","Remover do veículo mais próximo.","player:cvFunctions","rv","player",true)
					exports["dynamic"]:AddButton("Remover Chapéu","Remover da pessoa mais próxima.","skinshop:Remove","Hat","player",true)
					exports["dynamic"]:AddButton("Remover Máscara","Remover da pessoa mais próxima.","skinshop:Remove","Mask","player",true)
					exports["dynamic"]:AddButton("Remover Óculos","Remover da pessoa mais próxima.","skinshop:Remove","Glasses","player",true)
					exports["dynamic"]:SubMenu("Jogador","Pessoa mais próxima de você.","player")

					exports["dynamic"]:AddButton("Gesso Perna Direita","Aplicar gesso na perna direita.","plaster:Apply","perna_direita","plaster",false)
					exports["dynamic"]:AddButton("Gesso Perna Esquerda","Aplicar gesso na perna esquerda.","plaster:Apply","perna_esquerda","plaster",false)
					exports["dynamic"]:AddButton("Gesso Braço Direito","Aplicar gesso no braço direito.","plaster:Apply","braco_direito","plaster",false)
					exports["dynamic"]:AddButton("Gesso Braço Esquerdo","Aplicar gesso no braço esquerdo.","plaster:Apply","braco_esquerdo","plaster",false)
					exports["dynamic"]:AddButton("Gesso Mão","Aplicar gesso na mão.","plaster:Apply","mao","plaster",false)
					exports["dynamic"]:AddButton("Gesso Nas Duas Mãos","Aplicar gesso nas duas mãos.","plaster:Apply","mao_duas","plaster",false)
					exports["dynamic"]:AddButton("Gesso Mão Direita","Aplicar gesso na mão direita.","plaster:Apply","mao_direita","plaster",false)
					exports["dynamic"]:AddButton("Gesso Mão Esquerda","Aplicar gesso na mão esquerda.","plaster:Apply","mao_esquerda","plaster",false)
					exports["dynamic"]:AddButton("Colar Cervical","Aplicar colar cervical.","plaster:Apply","colar_cervical","plaster",false)
					exports["dynamic"]:SubMenu("Gesso","Aplicar gesso na pessoa mais próxima.","plaster")

					-- exports["dynamic"]:AddButton("Tablet Médico","Abrir tablet médico.","heyy_hospital:openUI","",false,false)

					exports["dynamic"]:openMenu()
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- KEYMAPPING
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterKeyMapping("globalFunctions","Abrir menu principal.","keyboard","F9")
RegisterKeyMapping("emergencyFunctions","Abrir menu de emergencial.","keyboard","F10")
-----------------------------------------------------------------------------------------------------------------------------------------
-- DYNAMIC:ANIMALSPAWN
-----------------------------------------------------------------------------------------------------------------------------------------
local SecondsTimeout = 0

RegisterNetEvent("dynamic:animalSpawn")
AddEventHandler("dynamic:animalSpawn",function(Model)
	if GetGameTimer() < SecondsTimeout then
		TriggerEvent("Notify","important","Aguarde alguns segundos antes de executar essa função novamente.")
		return
	end

	if HashAnimal == nil then
		if not SpawnAnimal then
			SpawnAnimal = true

			SecondsTimeout = GetGameTimer() + 7500

			local Ped = PlayerPedId()
			local Heading = GetEntityHeading(Ped)
			local Coords = GetOffsetFromEntityInWorldCoords(Ped,0.0,1.0,0.0)
			local myObject,objNet = vRPS.CreatePed(Model,Coords["x"],Coords["y"],Coords["z"],Heading,28)
			if myObject then
				local Entity = LoadNetwork(objNet)
				if Entity then
					local SpawnAnimal = 0

					HashAnimal = NetworkGetEntityFromNetworkId(objNet)
					while not DoesEntityExist(HashAnimal) and SpawnAnimal <= 1000 do
						HashAnimal = NetworkGetEntityFromNetworkId(objNet)
						SpawnAnimal = SpawnAnimal + 1
						Wait(1)
					end

					SpawnAnimal = 0
					local PedControl = NetworkRequestControlOfEntity(HashAnimal)
					while not PedControl and SpawnAnimal <= 1000 do
						PedControl = NetworkRequestControlOfEntity(HashAnimal)
						SpawnAnimal = SpawnAnimal + 1
						Wait(1)
					end

					SetPedCanRagdoll(HashAnimal,false)
					SetEntityInvincible(HashAnimal,true)
					SetPedFleeAttributes(HashAnimal,0,0)
					SetEntityAsMissionEntity(HashAnimal,true,false)
					SetBlockingOfNonTemporaryEvents(HashAnimal,true)
					SetPedRelationshipGroupHash(HashAnimal,GetHashKey("k9"))
					GiveWeaponToPed(HashAnimal,GetHashKey("WEAPON_ANIMAL"),200,true,true)

					SetEntityAsNoLongerNeeded(HashAnimal)

					TriggerEvent("dynamic:animalFunctions","follow")

					vSERVER.RegisterAnimal(objNet)
				end
			end

			SpawnAnimal = false
		end
	else
		TriggerEvent("dynamic:animalFunctions","destroy")
		vSERVER._ClearAnimal()
		FollowAnimal = false
		HashAnimal = nil
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DYNAMIC:ANIMALFUNCTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("dynamic:animalFunctions")
AddEventHandler("dynamic:animalFunctions",function(functions)
	if HashAnimal ~= nil then
		local Ped = PlayerPedId()
		if functions == "follow" then
			if not FollowAnimal then
				TaskFollowToOffsetOfEntity(HashAnimal,Ped,1.0,1.0,0.0,5.0,-1,2.5,1)
				SetPedKeepTask(HashAnimal,true)
				FollowAnimal = true
			else
				SetPedKeepTask(HashAnimal,false)
				ClearPedTasks(HashAnimal)
				FollowAnimal = false
			end
		elseif functions == "putvehicle" then
			if IsPedInAnyVehicle(Ped) and not IsPedOnAnyBike(Ped) then
				local vehicle = GetVehiclePedIsUsing(Ped)
				if IsVehicleSeatFree(vehicle,0) then
					TaskEnterVehicle(HashAnimal,vehicle,-1,0,2.0,16,0)
				end
			end
		elseif functions == "removevehicle" then
			if IsPedInAnyVehicle(Ped) and not IsPedOnAnyBike(Ped) then
				TaskLeaveVehicle(HashAnimal,GetVehiclePedIsUsing(Ped),256)
				TriggerEvent("dynamic:animalFunctions","follow")
			end
		elseif functions == "destroy" then
			vSERVER._ClearAnimal()
			FollowAnimal = false
			HashAnimal = nil
		end
	end
end)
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
vKEYBOARD = Tunnel.getInterface("keyboard")
-----------------------------------------------------------------------------------------------------------------------------------------
-- WEBHOOKS
-----------------------------------------------------------------------------------------------------------------------------------------
function SendWebhookMessage(webhook, message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, "POST", json.encode({ content = message }),
			{ ["Content-Type"] = "application/json" })
	end
end

local Police = ""
local AnnounceWeb =
"https://discord.com/api/webhooks/1441400347225624636/e-FvZoYRFZn6ZNRCnZZaXWX4AY1AyOWA1z6pHV1yeESSdE0bkcoXdleC_WHhloQtJ5eq"
---------------------------------------------------------------------
-- FUNÇÃO DE CARGO
---------------------------------------------------------------------
function GetCargo(Passport)
	for Group, data in pairs(vRP.Groups()) do
		if data.Service then
			if vRP.HasService(Passport, Group) then
				local datatable = vRP.DataGroups(Group)
				local level = datatable[tostring(Passport)] or 1
				local hierarchy = vRP.Hierarchy(Group)

				if hierarchy and hierarchy[level] then
					return hierarchy[level]
				end

				return Group
			end
		end
	end

	return "Civil"
end

function GetCargoByGroup(Passport, Group)
	if not Group or not Passport then
		return "Civil"
	end

	local datatable = vRP.DataGroups(Group)
	if not datatable then
		return Group
	end

	local level = datatable[tostring(Passport)] or 1
	local hierarchy = vRP.Hierarchy(Group)

	if hierarchy and hierarchy[level] then
		return hierarchy[level]
	end

	return Group
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNÇÃO PARA DETECTAR O GRUPO PRINCIPAL DA PESSOA
-----------------------------------------------------------------------------------------------------------------------------------------
function GetPlayerMainGroup(Passport)
	local priority = { "UICR", "DIP", "GRA", "GRR", "GOT", "COE", "ROCAM" }

	for _, group in ipairs(priority) do
		if vRP.HasService(Passport, group) then
			return group
		end
	end

	return nil
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHAT:SERVERMESSAGE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("chat:serverMessage")
AddEventHandler("chat:serverMessage", function(Tags, Message, Local)
	if Tags == "Geral" then
		return
	end

	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if Tags == "Taticas" then
			if vRP.HasService(Passport, "COE") or vRP.HasService(Passport, "GOT") or vRP.HasService(Passport, "Altocomando") then
				local Identity = vRP.Identity(Passport)
				if not Identity then
					return
				end

				local name = Identity["name"] .. " " .. Identity["name2"]
				local taticas = { "COE", "GOT", "Altocomando" }
				local recipients = {}
				local sended = {}

				local playerGroup = GetPlayerMainGroup(Passport)
				local prefix = playerGroup and GroupPrefixes[playerGroup] and GroupPrefixes[playerGroup].prefix or "[TÁTICAS]"
				if vRP.HasGroup(Passport, "Altocomando") and GroupPrefixes["Altocomando"] then
					prefix = GroupPrefixes["Altocomando"].prefix
				end

				if not sended[source] then
					recipients[#recipients + 1] = source
					sended[source] = true
				end

				for _, perm in pairs(taticas) do
					for _, v in pairs((vRP.NumPermission(perm, nil, true))) do
						if not sended[v] then
							recipients[#recipients + 1] = v
							sended[v] = true
						end
					end
				end

				for _, v in pairs(recipients) do
					async(function()
						TriggerClientEvent(
							"chat:chatMessage",
							v,
							name,
							Message:gsub("[<>]", ""),
							"Taticas",
							true,
							prefix,
							nil
						)
					end)
				end
			end
		elseif not vRP.Groups()[Tags] then
			if Local then
				local Identity = vRP.Identity(Passport)
				local Messages = Message:gsub("[<>]", "")

				local Players = vRPC.ClosestPeds(source, 10)
				for _, v in pairs(Players) do
					async(function()
						local prefix = GroupPrefixes[Tags] and GroupPrefixes[Tags].prefix or ""
						TriggerClientEvent("chat:chatMessage", v, Identity["name"] .. " " .. Identity["name2"], Messages, Tags, true,
							prefix, nil)
					end)
				end
			else
				local prefix = GroupPrefixes[Tags] and GroupPrefixes[Tags].prefix or ""
				TriggerClientEvent(
					"chat:chatMessage",
					-1,
					vRP.Identity((vRP.Passport(source))).name .. " " .. vRP.Identity((vRP.Passport(source))).name2,
					Message.gsub(Message, "[<>]", ""),
					Tags,
					true,
					prefix,
					nil
				)
			end
		elseif vRP.HasService(vRP.Passport(source), Tags) or (vRP.HasService(Passport, "Altocomando") and (Tags == "ROCAM" or Tags == "COE" or Tags == "GOT" or Tags == "GRR" or Tags == "GRA" or Tags == "DIP" or Tags == "UICR")) then
			local Identity = vRP.Identity(Passport)
			local name = Identity["name"] .. " " .. Identity["name2"]
			if vRP.HasService(Passport, 'DIP') and not vRP.HasGroup(Passport, 'Altocomando') then
				name = "Agente DIP"
			end

			local playerGroup = GetPlayerMainGroup(Passport)
			local prefix = playerGroup and GroupPrefixes[playerGroup] and GroupPrefixes[playerGroup].prefix or ""
			if vRP.HasGroup(Passport, "Altocomando") and GroupPrefixes["Altocomando"] then
				prefix = GroupPrefixes["Altocomando"].prefix
			end

			local recipients = {}
			local sended = {}

			for _, v in pairs((vRP.NumPermission(Tags, nil, true))) do
				if not sended[v] then
					recipients[#recipients + 1] = v
					sended[v] = true
				end
			end

			if not sended[source] then
				recipients[#recipients + 1] = source
				sended[source] = true
			end

			local unidades = { "ROCAM", "COE", "GOT", "GRR", "GRA", "DIP", "UICR" }
			for _, unidade in ipairs(unidades) do
				if Tags == unidade then
					for _, v in pairs((vRP.NumPermission("Altocomando", nil, true))) do
						if not sended[v] then
							recipients[#recipients + 1] = v
							sended[v] = true
						end
					end
					break
				end
			end

			for _, v in pairs(recipients) do
				async(function()
					TriggerClientEvent(
						"chat:chatMessage",
						v,
						name,
						Message.gsub(Message, "[<>]", ""),
						Tags,
						true,
						prefix,
						nil
					)
				end)
			end
		end
	end
end)


local PoliceWeb =
"https://discord.com/api/webhooks/1441400347225624636/e-FvZoYRFZn6ZNRCnZZaXWX4AY1AyOWA1z6pHV1yeESSdE0bkcoXdleC_WHhloQtJ5eq"
local AvisoHPS =
"https://discord.com/api/webhooks/1441405177830703106/seJKU_Rj1xCmm25RcQO49ksFgZCc2gQbFwXcaEYQuqRd74IcCYOnvnGfs35VM9Ofnz3G"
local AvisoHPN =
"https://discord.com/api/webhooks/1441411733334921349/C0PfXetgPUcAPYMdM8qFKrJQuMP7SZC2fqyUXuLjyHY1bCqM44LVUrYdrKsDhCaO7hmc"
local AvisoJN =
"https://discord.com/api/webhooks/1441404802780233799/JzFaU1_m7pk07tnPbXpjijCa1KqaV4jWT73p0HMu516B4T2ngzmL4PRX_EkUBX9Xdfzs"
local AvisoMECN =
"https://discord.com/api/webhooks/1441412177947922463/g__Hck4_ClaTF7q0BW0lcot35imOgJBZEwGoWLBHvmshKl--THniHx6DA1Kd8LMUuzlX"
local AvisoMECS =
"https://discord.com/api/webhooks/1441411892231930096/FL-wYT8rw_9mLbu8sb-go2HyYpnflWdAwepuIPInPA92Jj003bogGkeZzp9yHzC1-dOM"
local AvisoESCOLINHA =
"https://discord.com/api/webhooks/1441412382982148178/eZhIMFQ4eNKU6j8igmRZTmbr4fWHvWBDjNG1nKCEhhKBtuFkFWW4u9XHizBxgl8KP5OQ"
local AvisoJUDICIARIO =
"https://discord.com/api/webhooks/1441412280800514129/CcJsxwsBCTLxsOAvIM5iSqi5nIYNaO7yCUe5l9pQBbU3cbzMBkf9nizFGsWrhv582X8O"
local AvisoCLUBINHO =
"https://discord.com/api/webhooks/1441420216235196483/nCupXcUw8fRyib4hNfdtmOvU-xJqMLgOX0jJyIIsYSF9tjCSt6g9n06VhWnm1x_QAi_S"
local AvisoCUPULA =
"https://discord.com/api/webhooks/1443027563613126863/1xNQEuiAfYFfdZxBex6yX0Lj8fBdGUX3RFzVp8taVzhfB_BVcbSRxigqcN0buAXenL3L"
local AvisoStaff =
"https://ptb.discord.com/api/webhooks/1444497354744139826/ezwBuPB1epQ0SviGyRRtqc4vV9lNnmYIa4szbKLnt5pB-2WlvyBsY5ZOzRTWjuQfIIb0"
local AvisoEventos =
"https://ptb.discord.com/api/webhooks/1444497354744139826/ezwBuPB1epQ0SviGyRRtqc4vV9lNnmYIa4szbKLnt5pB-2WlvyBsY5ZOzRTWjuQfIIb0"
local AnnounceWeb =
"https://canary.discord.com/api/webhooks/1444080190232989850/wlbLQ1SpDX7xoZs-LklnrLjJsV52HMdwPEnWpT9YwTqLYyhFiN8A8p4bfGYcwKS7UFKw"

----------------------------------------------------------------------------------------------------------------------------------------
-- ANUNCIO CONFIG AND THREAD
-----------------------------------------------------------------------------------------------------------------------------------------
local Announce = {}

Citizen.CreateThread(function()
	while true do
		for Name, Time in pairs(Announce) do
			if Announce[Name] > 0 then
				Announce[Name] = Announce[Name] - 60
			end
		end

		Citizen.Wait(60000)
	end
end)

local Restaurants = {
	["Tokyocafe"] = { "tokyocafe" },
	["Coffeeshop"] = { "coffeeshop" },
	["Hookies"] = { "hookies" },
	["Minichefs"] = { "minichefs" },
	["Paradise"] = { "paradise" },
	["Vanilla"] = { "vanilla" },
	["Blesseds"] = { "blesseds" },
	["Bahamas"] = { "bahamas" },
	["Yummy"] = { "yummy" },
    ["Clube77"] = { "clube77" },
    ["Tarot"] = { "tarot" },
}

RegisterCommand("aviso", function(source, Message)
	local Passport = vRP.Passport(source)
	if Passport and Message[1] and vRP.GetHealth(source) > 100 then
		local Input = string.lower(Message[1])
		if Input == "coffee" then
			Input = "coffeeshop"
		end

		for Name, Notify in pairs(Restaurants) do
			if string.lower(Name) == Input then
				local GroupName = Name
				if vRP.HasGroup(Passport, GroupName) or vRP.HasGroup(Passport, "Admin", 1) then
					if Announce[GroupName] == nil then
						Announce[GroupName] = 0
					end

					if Announce[GroupName] <= 0 then
						local Keyboard = vKEYBOARD.keyArea(source, "Mensagem:")

						if Keyboard == false then
							TriggerClientEvent("Notify", source, "negado", "Você deve escrever algo para enviar o anúncio.")
							return
						end

						local Identity = vRP.Identity(Passport)
						local SenderName = Identity["name"] .. " " .. Identity["name2"]

						SendWebhookMessage(AnnounceWeb,
							"```prolog\n[PASSAPORTE]: " ..
							Passport ..
							"\n[ENVIADO POR]: " ..
							SenderName ..
							"\n[MENSAGEM]: " ..
							Keyboard[1] .. "\n[LOCAL]: " .. Notify[1] .. " " ..
							os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") .. " \r```")

						TriggerClientEvent("Notify", -1, Notify[1], Keyboard[1] .. "<br>Enviado por: <b>" .. SenderName .. "</b>")
						Announce[GroupName] = 1200
					else
						TriggerClientEvent("Notify", source, "important", "Este anúncio está em cooldown.")
					end
				end
			end
		end
	end
end)

RegisterCommand("avisopm", function(source, Message)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasGroup(Passport, "Police", 16) then
			local Keyboard = vKEYBOARD.keyArea(source, "Mensagem:")
			if Keyboard == false then
				TriggerClientEvent("Notify", source, "dps", "Você deve escrever algo para enviar o anúncio.")
				return
			end

			SendWebhookMessage(PoliceWeb,
				"```prolog\n[PASSAPORTE]: " ..
				Passport ..
				"\n[MENSAGEM]: " .. Keyboard[1] .. "\n[LOCAL]: POLICE " ..
				os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") .. " \r```")
			TriggerClientEvent("Notify", -1, "dps", Keyboard[1])
		end
	end
end)

RegisterCommand("avisobombeiro", function(source, Message)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasGroup(Passport, "Bombeiro") then
			local Keyboard = vKEYBOARD.keyArea(source, "Mensagem:")
			if Keyboard == false then
				TriggerClientEvent("Notify", source, "bomb", "Você deve escrever algo para enviar o anúncio.")
				return
			end

			SendWebhookMessage(PoliceWeb,
				"```prolog\n[PASSAPORTE]: " ..
				Passport ..
				"\n[MENSAGEM]: " .. Keyboard[1] .. "\n[LOCAL]: POLICE " ..
				os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") .. " \r```")
			TriggerClientEvent("Notify", -1, "bomb", Keyboard[1])
		end
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- ANUNCIO
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("anunciar", function(source, Message)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasPermission(Passport, "Admin", 5) then
			local Keyboard = vKEYBOARD.keyAreaTime(source, "Mensagem:", "Duração (1-120 segundos):")
			if Keyboard == false then
				TriggerClientEvent("Notify", source, "negado", "Você deve preencher todos os campos para enviar o anúncio.")
				return
			end

			local duration = tonumber(Keyboard[2])
			if not duration or duration < 1 or duration > 120 then
				TriggerClientEvent("Notify", source, "negado", "A duração deve ser entre 1 e 120 segundos.")
				return
			end

			duration = math.floor(duration)

			SendWebhookMessage(AvisoStaff,
				"```prolog\n[PASSAPORTE]: " ..
				Passport ..
				"\n[MENSAGEM]: " ..
				Keyboard[1] ..
				"\n[DURAÇÃO]: " .. duration .. "s\n[LOCAL]: STAFF " .. os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") .. " \r```")
			TriggerClientEvent("Notify", -1, "soul", Keyboard[1], duration * 1000)
		end
	end
end)

RegisterCommand("eventos", function(source, Message)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasPermission(Passport, "Eventos", 1) then
			local Keyboard = vKEYBOARD.keyAreaTime(source, "Mensagem:", "Duração (1-120 segundos):")
			if Keyboard == false then
				TriggerClientEvent("Notify", source, "negado", "Você deve preencher todos os campos para enviar o evento.")
				return
			end

			local duration = tonumber(Keyboard[2])
			if not duration or duration < 1 or duration > 120 then
				TriggerClientEvent("Notify", source, "negado", "A duração deve ser entre 1 e 120 segundos.")
				return
			end

			duration = math.floor(duration)

			SendWebhookMessage(AvisoEventos,
				"```prolog\n[PASSAPORTE]: " ..
				Passport ..
				"\n[MENSAGEM]: " ..
				Keyboard[1] ..
				"\n[DURAÇÃO]: " .. duration .. "s\n[LOCAL]: Eventos " .. os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") ..
				" \r```")
			TriggerClientEvent("Notify", -1, "eventos", Keyboard[1], duration * 1000)
		end
	end
end)


RegisterCommand("anunciotemp", function(source, Message)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasPermission(Passport, "Eventos") or vRP.HasPermission(Passport, "Admin", 2) then
			local Keyboard = vKEYBOARD.keyDouble(source, "Mensagem:", "Segundos (ex: 30):")
			if Keyboard == false then
				TriggerClientEvent("Notify", source, "negado",
					"Você deve preencher a mensagem e os segundos para enviar o anúncio.")
				return
			end

			local mensagem = (Keyboard[1] and Keyboard[1] ~= "") and Keyboard[1] or nil
			if not mensagem then
				TriggerClientEvent("Notify", source, "negado", "Você deve escrever algo para enviar o anúncio.")
				return
			end

			local segundos = tonumber(Keyboard[2])
			if not segundos or segundos < 1 then
				segundos = 30
			end
			segundos = math.min(120, math.max(1, math.floor(segundos)))
			local durationMs = segundos * 1000

			SendWebhookMessage(AvisoEventos,
				"```prolog\n[PASSAPORTE]: " ..
				Passport ..
				"\n[MENSAGEM]: " ..
				mensagem ..
				"\n[SEGUNDOS]: " .. segundos .. "\n[LOCAL]: Eventos " .. os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") ..
				" \r```")
			TriggerClientEvent("Notify", -1, "eventos", mensagem, durationMs)
		end
	end
end)

RegisterCommand("avisohps", function(source, Message)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasGroup(Passport, "Paramedic01", 14) then
			local Keyboard = vKEYBOARD.keyArea(source, "Mensagem:")
			if Keyboard == false then
				TriggerClientEvent("Notify", source, "hps", "Você deve escrever algo para enviar o anúncio.")
				return
			end

			SendWebhookMessage(AvisoHPS,
				"```prolog\n[PASSAPORTE]: " ..
				Passport ..
				"\n[MENSAGEM]: " .. Keyboard[1] .. "\n[LOCAL]: HPS " .. os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") ..
				" \r```")
			TriggerClientEvent("Notify", -1, "hps", Keyboard[1])
		end
	end
end)
RegisterCommand("avisohpn", function(source, Message)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasGroup(Passport, "Paramedic02", 14) then
			local Keyboard = vKEYBOARD.keyArea(source, "Mensagem:")
			if Keyboard == false then
				TriggerClientEvent("Notify", source, "hps", "Você deve escrever algo para enviar o anúncio.")
				return
			end

			SendWebhookMessage(AvisoHPN,
				"```prolog\n[PASSAPORTE]: " ..
				Passport ..
				"\n[MENSAGEM]: " .. Keyboard[1] .. "\n[LOCAL]: HPN " .. os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") ..
				" \r```")
			TriggerClientEvent("Notify", -1, "hpn", Keyboard[1])
		end
	end
end)

RegisterCommand("avisojn", function(source, Message)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasGroup(Passport, "Jornal", 14) then
			local Keyboard = vKEYBOARD.keyArea(source, "Mensagem:")
			if Keyboard == false then
				TriggerClientEvent("Notify", source, "hps", "Você deve escrever algo para enviar o anúncio.")
				return
			end

			SendWebhookMessage(AvisoJN,
				"```prolog\n[PASSAPORTE]: " ..
				Passport ..
				"\n[MENSAGEM]: " .. Keyboard[1] .. "\n[LOCAL]: Jornal " ..
				os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") .. " \r```")
			TriggerClientEvent("Notify", -1, "soulnews", Keyboard[1])
		end
	end
end)

RegisterCommand("avisomecn", function(source, Message)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasGroup(Passport, "Mechanic02", 14) then
			local Keyboard = vKEYBOARD.keyArea(source, "Mensagem:")
			if Keyboard == false then
				TriggerClientEvent("Notify", source, "mec02", "Você deve escrever algo para enviar o anúncio.")
				return
			end

			SendWebhookMessage(AvisoMECN,
				"```prolog\n[PASSAPORTE]: " ..
				Passport ..
				"\n[MENSAGEM]: " ..
				Keyboard[1] .. "\n[LOCAL]: MEC NORTE " .. os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") .. " \r```")
			TriggerClientEvent("Notify", -1, "mec02", Keyboard[1])
		end
	end
end)

RegisterCommand("avisomecs", function(source, Message)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasGroup(Passport, "Mechanic01", 14) then
			local Keyboard = vKEYBOARD.keyArea(source, "Mensagem:")
			if Keyboard == false then
				TriggerClientEvent("Notify", source, "mec01", "Você deve escrever algo para enviar o anúncio.")
				return
			end

			SendWebhookMessage(AvisoMECS,
				"```prolog\n[PASSAPORTE]: " ..
				Passport ..
				"\n[MENSAGEM]: " .. Keyboard[1] ..
				"\n[LOCAL]: MEC SUL " .. os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") .. " \r```")
			TriggerClientEvent("Notify", -1, "mec01", Keyboard[1])
		end
	end
end)

RegisterCommand("avisojuridico", function(source, Message)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasGroup(Passport, "Juridico") then
			local Keyboard = vKEYBOARD.keyArea(source, "Mensagem:")

			if Keyboard == false then
				TriggerClientEvent("Notify", source, "juridico", "Você deve escrever algo para enviar o anúncio.")
				return
			end

			SendWebhookMessage(AvisoJUDICIARIO,
				"```prolog\n[PASSAPORTE]: " ..
				Passport ..
				"\n[MENSAGEM]: " .. Keyboard[1] ..
				"\n[LOCAL]: JURIDICO" .. os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") .. " \r```")

			TriggerClientEvent("Notify", -1, "juridico", Keyboard[1])
		end
	end
end)


RegisterCommand("avisoescolinha", function(source, Message)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasGroup(Passport, "Escolinha") then
			local Keyboard = vKEYBOARD.keyArea(source, "Mensagem:")

			if Keyboard == false then
				TriggerClientEvent("Notify", source, "escolinha", "Você deve escrever algo para enviar o anúncio.")
				return
			end

			SendWebhookMessage(AvisoESCOLINHA,
				"```prolog\n[PASSAPORTE]: " ..
				Passport ..
				"\n[MENSAGEM]: " .. Keyboard[1] ..
				"\n[LOCAL]: ESCOLINHA" .. os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") .. " \r```")

			TriggerClientEvent("Notify", -1, "escolinha", Keyboard[1])
		end
	end
end)

RegisterCommand("avisoclubinho", function(source, Message)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasGroup(Passport, "Clubinho") then
			local Keyboard = vKEYBOARD.keyArea(source, "Mensagem:ssss")

			if Keyboard == false then
				TriggerClientEvent("Notify", source, "clubinho", "Você deve escrever algo para enviar o anúncio.")
				return
			end

			SendWebhookMessage(AvisoCLUBINHO,
				"```prolog\n[PASSAPORTE]: " ..
				Passport ..
				"\n[MENSAGEM]: " .. Keyboard[1] ..
				"\n[LOCAL]: CLUBINHO" .. os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") .. " \r```")

			TriggerClientEvent("Notify", -1, "clubinho", Keyboard[1])
		end
	end
end)

RegisterCommand("avisocupula", function(source, Message)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasGroup(Passport, "Cupula") then
			local Keyboard = vKEYBOARD.keyArea(source, "Mensagem:ssss")

			if Keyboard == false then
				TriggerClientEvent("Notify", source, "cupula", "Você deve escrever algo para enviar o anúncio.")
				return
			end

			SendWebhookMessage(AvisoCUPULA,
				"```prolog\n[PASSAPORTE]: " ..
				Passport ..
				"\n[MENSAGEM]: " .. Keyboard[1] .. "\n[LOCAL]: CUPULA" ..
				os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") .. " \r```")

			TriggerClientEvent("Notify", -1, "cupula", Keyboard[1], 15000)
		end
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- CORREIO
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("correio", function(source)
	local Passport = vRP.Passport(source)
	if not Passport or vRP.GetHealth(source) <= 100 then
		return
	end

	if not vRP.HasPermission(Passport, "Eventos", 1) then
		TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este comando.")
		return
	end

	local Keyboard = vKEYBOARD.keyCorreio(source, "ID do Remetente:", "ID do Destinatário:", "Mensagem:")
	if not Keyboard then
		TriggerClientEvent("Notify", source, "negado", "Preencha todos os campos para enviar o correio.")
		return
	end

	local senderId = parseInt(Keyboard[1])
	local receiverId = parseInt(Keyboard[2])
	local message = Keyboard[3]:gsub("[<>]", ""):sub(1, 500)

	if senderId <= 0 or receiverId <= 0 then
		TriggerClientEvent("Notify", source, "negado", "IDs inválidos.")
		return
	end

	if message == "" then
		TriggerClientEvent("Notify", source, "negado", "A mensagem não pode estar vazia.")
		return
	end

	local senderIdentity = vRP.Identity(senderId)
	local receiverIdentity = vRP.Identity(receiverId)

	if not senderIdentity then
		TriggerClientEvent("Notify", source, "negado", "Remetente não encontrado.")
		return
	end

	if not receiverIdentity then
		TriggerClientEvent("Notify", source, "negado", "Destinatário não encontrado.")
		return
	end

	local senderName = senderIdentity["name"] .. " " .. senderIdentity["name2"]
	local receiverName = receiverIdentity["name"] .. " " .. receiverIdentity["name2"]
	local formattedMessage = "De <b>" ..
	senderName .. "</b> para <b>" .. receiverName .. "</b>:<br><br><i>" .. message .. "</i>"

	for _, source in pairs(vRP.Players()) do
		TriggerClientEvent("Notify", source, "correio", formattedMessage, 15000)
	end
	TriggerClientEvent("Notify", source, "sucess", "Correio enviado com sucesso!")
end)

local channels = {
	"Police",
	"ROCAM",
	"COE",
	"GOT",
	"GRR",
	"GRA",
	"DIP",
	"UICR",
	"Altocomando"
}

for _, command in pairs(channels) do
	RegisterCommand(command, function(source, args, Message)
		local Passport = vRP.Passport(source)
		if vRP.HasService(Passport, command) or vRP.HasService(Passport, "Altocomando") then
			local Identity = vRP.Identity(Passport)
			local name = Identity["name"] .. " " .. Identity["name2"]
			if vRP.HasService(Passport, 'DIP') then
				name = "Agente DIP"
			end

			local playerGroup = GetPlayerMainGroup(Passport)
			local prefix = playerGroup and GroupPrefixes[playerGroup] and GroupPrefixes[playerGroup].prefix or ""
			if vRP.HasGroup(Passport, "Altocomando") and GroupPrefixes["Altocomando"] then
				prefix = GroupPrefixes["Altocomando"].prefix
			end

			local recipients = {}
			local sended = {}

			for _, v in pairs((vRP.NumPermission(command, nil, true))) do
				if not sended[v] then
					recipients[#recipients + 1] = v
					sended[v] = true
				end
			end


			if not sended[source] then
				recipients[#recipients + 1] = source
				sended[source] = true
			end

			local unidades = { "ROCAM", "COE", "GOT", "GRR", "GRA", "DIP", "UICR" }
			for _, unidade in ipairs(unidades) do
				if command == unidade then
					for _, v in pairs((vRP.NumPermission("Altocomando", nil, true))) do
						if not sended[v] then
							recipients[#recipients + 1] = v
							sended[v] = true
						end
					end
					break
				end
			end

			for _, v in pairs(recipients) do
				async(function()
					TriggerClientEvent(
						"chat:chatMessage",
						v,
						name,
						Message:sub(#command + 1),
						command,
						true,
						prefix,
						nil
					)
				end)
			end
		end
	end)
end

local taticas = {
	"COE",
	"GOT",
	"Altocomando",
}

RegisterCommand("taticas", function(source, args, Message)
	local Passport = vRP.Passport(source)
	if Passport and (vRP.HasService(Passport, "COE") or vRP.HasService(Passport, "GOT") or vRP.HasService(Passport, "Altocomando")) then
		local Identity = vRP.Identity(Passport)
		if not Identity then
			return
		end

		local name = Identity["name"] .. " " .. Identity["name2"]
		local sended = {}

		local playerGroup = GetPlayerMainGroup(Passport)
		local prefix = playerGroup and GroupPrefixes[playerGroup] and GroupPrefixes[playerGroup].prefix or "[TÁTICAS]"
		if vRP.HasGroup(Passport, "Altocomando") and GroupPrefixes["Altocomando"] then
			prefix = GroupPrefixes["Altocomando"].prefix
		end

		local messageText = Message:sub(8)
		if messageText == "" then
			return
		end

		if not sended[source] then
			async(function()
				sended[source] = true
				TriggerClientEvent(
					"chat:chatMessage",
					source,
					name,
					messageText,
					"Taticas",
					true,
					prefix,
					nil
				)
			end)
		end

		for _, perm in pairs(taticas) do
			for _, v in pairs((vRP.NumPermission(perm, nil, true))) do
				if not sended[v] then
					async(function()
						sended[v] = true
						TriggerClientEvent(
							"chat:chatMessage",
							v,
							name,
							messageText,
							"Taticas",
							true,
							prefix,
							nil
						)
					end)
				end
			end
		end
	end
end)

AddEventHandler("vRP:playerSpawn", function(Passport, source)
	if vRP.HasGroup(Passport, "Altocomando") then
		TriggerClientEvent("chat:setAltoComando", source)
	end
	if vRP.HasGroup(Passport, "Admin") then
		TriggerClientEvent("chat:setServiceState", source, "Admin", true)
	end
end)

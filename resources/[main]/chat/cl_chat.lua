local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRPS = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")

local channels = {
	"Admin",
	"Police",
	"ROCAM",
	"COE",
	"GOT",
	"GRR",
	"GRA",
	"DIP",
	"UICR",
	"Altocomando",
	"Taticas",
	"APH",
	"Paramedic01",
	"Paramedic02",
	"Bombeiro",
}

local channels2 = {
	"Police",
	"ROCAM",
	"COE",
	"GOT",
	"GRR",
	"GRA",
	"DIP",
	"UICR",
	"Altocomando",
	"Taticas"
}

local isCop = false

censorMessage = function(message)
	if not blockMessages then return message end
	for _, word in ipairs(blockMessages) do
		local mask = string.rep("*", #word)
		message = string.gsub(message, word, mask)
	end
	return message
end

CreateThread(function()
	SetTextChatEnabled(false)
	SetNuiFocus(false, false)
end)

RegisterCommand("ChatEvent", function()
	if
			LocalPlayer["state"]["Active"]
			and not IsPauseMenuActive()
			and not LocalPlayer["state"]["Handcuff"]
			and not LocalPlayer["state"]["Carry"]
			and not LocalPlayer["state"]["usingPhone"]
			and not IsPedReloading(PlayerPedId())
	then
		local _channels = {}
		local isAltoComando = LocalPlayer["state"]["Altocomando"]
		local hasCOE = LocalPlayer["state"]["COE"]
		local hasGOT = LocalPlayer["state"]["GOT"]
		local alreadyRegister = {}

		if isAltoComando then
			for _, channel in pairs(channels2) do
				_channels[#_channels + 1] = channel
				alreadyRegister[channel] = true
			end
		end

		for _, channel in pairs(channels) do
			if LocalPlayer["state"][channel] and not alreadyRegister[channel] then
				_channels[#_channels + 1] = channel
			end
		end

		if (hasCOE or hasGOT or isAltoComando) and not alreadyRegister["Taticas"] then
			_channels[#_channels + 1] = "Taticas"
			alreadyRegister["Taticas"] = true
		end

		local _channelColors = {}
		_channelColors["Local"] = ChannelColors["Local"] or "#FFFFFF"
		for _, ch in pairs(_channels) do
			_channelColors[ch] = ChannelColors[ch] or "#FFFFFF"
		end

		SendNUIMessage({
			action = "chat:show",
			data = {
				permissions = _channels,
				channelColors = _channelColors
			}
		})

		SetNuiFocus(true, true)
	end
end)

RegisterKeyMapping("ChatEvent", "Abrir o chat.", "keyboard", "T")

RegisterNetEvent("chat:setAltoComando")
AddEventHandler("chat:setAltoComando", function()
	LocalPlayer["state"]:set("Altocomando", true, false)
end)

RegisterNetEvent("chat:setServiceState")
AddEventHandler("chat:setServiceState", function(service, state)
	LocalPlayer["state"]:set(service, state, false)
end)

RegisterNetEvent('vrp:setPlayerAsCop', function()
	isCop = true
end)

RegisterNetEvent("chat:chatMessage")
AddEventHandler("chat:chatMessage", function(author, message, channel, geral, prefix)
	local hasGeral = geral
	if not geral then
		hasGeral = false
	end

	local fullAuthor = author
	if prefix and prefix ~= "" then
		fullAuthor = prefix .. " " .. author
	end

	local channelColor = ChannelColors[channel] or 'rgba(255, 255, 255, 0.1)'

	SendNUIMessage({
		action = 'create:message',
		data = {
			message = message,
			title = fullAuthor,
			icon = 'default',
			color = channelColor,
			channel = channel,
			background = 'linear-gradient(90deg, rgba(0, 0, 0, 0.88) 0%, rgba(0, 0, 0, 0.75) 100%)'
		}
	})
end)

RegisterNetEvent('chatMessage')
AddEventHandler('chatMessage', function(data)
	if not data or type(data) ~= 'table' or not next(data) then return end
	local typeMessage = data.type

	if not typeMessage or typeMessage == '' then typeMessage = 'default' end
	if typeMessage == 'ilegal' and isCop then
		return
	end
	if categorysMessage[typeMessage] then
		SendNUIMessage({
			action = 'create:message',
			data = categorysMessage[typeMessage](data)
		})
	end
end)

RegisterNetEvent('chat:storeMessage', function(data)
	-- SendNUIMessage({
	-- 	action = 'create:message',
	-- 	data = categorysMessage['store']({
	-- 		title = 'NOVA COMPRA',
	-- 		message = string.format('<b>%s</b> adquiriu <b>%s</b> na loja!', data.args[1], data.args[2])
	-- 	})
	-- })
end)

RegisterNetEvent('chat:addMessage', function(data)
	-- SendNUIMessage({
	-- 	action = 'create:message',
	-- 	data = categorysMessage['vip']({
	-- 		title = 'NOVA COMPRA',
	-- 		message = string.format('<b>%s</b> adquiriu <b>%s</b> na loja VIP!', data.args[1], data.args[2])
	-- 	})
	-- })
end)

RegisterNuiCallback("NewMessage", function(data, cb)
	SetNuiFocus(false, false)

	local channel = data.channel
	local message = censorMessage(data.message)

	local isLocalChat = false
	if channel == "Local" then
		isLocalChat = true
	end

	if LocalPlayer["state"]["Active"] and message ~= "" then
		if message:sub(1, 1) == "/" then
			ExecuteCommand(message:sub(2))
		else
			TriggerServerEvent("chat:serverMessage", channel, message, isLocalChat)
		end
	end

	cb(true)
end)

RegisterNuiCallback("CloseChat", function(data, cb)
	SetNuiFocus(false, false)
	cb(true)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRPS = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")

vKEYBOARD = Tunnel.getInterface("keyboard")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHANNELS
-----------------------------------------------------------------------------------------------------------------------------------------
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
-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNCTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
openChat = function(values)
    SendNUIMessage({
		action = "OpenChat",
		data = {
			visibled = true,
			permissions = values,
		},
	})

	SetNuiFocus(true, true)
end

closeChat = function()
	SendNUIMessage({
		action = "OpenChat",
		data = {
			visibled = false,
		},
	})
end

censorMessage = function(message)
	for _, word in ipairs(blockMessages) do
		local mask = string.rep("*", #word)
		message = string.gsub(message, word, mask)
	end
	return message
end
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRPS = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHAT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("ChatEvent", function()
	if
		LocalPlayer["state"]["Active"]
		and not IsPauseMenuActive()
		and not LocalPlayer["state"]["Handcuff"]
		and not LocalPlayer["state"]["Carry"]
		and not LocalPlayer["state"]["usingPhone"]
		and not IsPedReloading(Ped)
	then
		local _channels = {}
		local isAltoComando = LocalPlayer["state"]["Altocomando"]
		local hasCOE = LocalPlayer["state"]["COE"]
		local hasGOT = LocalPlayer["state"]["GOT"]
		local alreadyRegister = {}

		if isAltoComando then
			-- Se for Altocomando, adiciona apenas canais definidos em channels2
			for _, channel in pairs(channels2) do
				_channels[#_channels + 1] = channel
				alreadyRegister[channel] = true
			end
		end
		
		-- Se NÃO for Altocomando, adiciona somente os canais onde está setado
		for _, channel in pairs(channels) do
			if LocalPlayer["state"][channel] and not alreadyRegister[channel] then
				_channels[#_channels + 1] = channel
			end
		end

		if (hasCOE or hasGOT or isAltoComando) and not alreadyRegister["Taticas"] then
			_channels[#_channels + 1] = "Taticas"
			alreadyRegister["Taticas"] = true
		end

		-- _channels[#_channels + 1] = "DM"

		openChat(_channels)
	end
end)

RegisterKeyMapping("ChatEvent", "Abrir o chat.", "keyboard", "T")
-----------------------------------------------------------------------------------------------------------------------------------------
-- EVENTS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("chat:setAltoComando")
AddEventHandler("chat:setAltoComando", function()
	LocalPlayer["state"]:set("Altocomando", true, false)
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
	
	SendNUIMessage({
		action = "NewMessage",
		data = {
			author = fullAuthor,
			message = message,
			channel = channel,
            geral = hasGeral
		}
	})
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- NUI CALLBACK
-----------------------------------------------------------------------------------------------------------------------------------------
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

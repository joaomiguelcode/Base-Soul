local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
local vRP = Proxy.getInterface("vRP")

local notifyDisabled = {}
local notifyPermissions = {
	"Fotografo",
	"Influencert1",
	"Influencert2",
	"Influencert3",
	"Influencert4",
	"InfluencerKidst1",
	"InfluencerKidst2",
	"InfluencerKidst3",
	"Tiktok01",
	"Tiktok02",
	"StreamerT1",
	"StreamerT2",
	"StreamerT3",
	"StreamerT4",
	"Police",
}

local function hasNotifyPermission(passport)
	for _, group in pairs(notifyPermissions) do
		if vRP.HasGroup(passport, group) then
			return true
		end
	end
	return false
end

RegisterCommand("rnotify", function(source)
	local Passport = vRP.Passport(source)

	if Passport then
		if hasNotifyPermission(Passport) then
			local newState = not notifyDisabled[source]
			notifyDisabled[source] = newState
			local Identity = vRP.Identity(Passport)
			local estadoTexto = newState and "desativadas" or "ativadas"
			local webhookMessage = "**Comando:** RNOTIFY" ..
				"\n**Passaporte:** " .. Passport ..
				"\n**Nome:** " .. (Identity and (Identity["name"] .. " " .. Identity["name2"]) or "N/A") ..
				"\n**Estado:** " .. estadoTexto ..
				"\n**Horario:** " .. os.date("%d/%m/%Y %H:%M:%S")
			exports["vrp"]:Embed("rnotify", webhookMessage)

			if newState then
				TriggerClientEvent("Notify", source, "sucesso", "Notificações desativadas.", 5000)
				TriggerClientEvent("notify:setDisabled", source, true)
			else
				TriggerClientEvent("notify:setDisabled", source, false)
				TriggerClientEvent("Notify", source, "sucesso", "Notificações ativadas.", 5000)
			end
		else
			TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este comando.", 5000)
		end
	end
end)

AddEventHandler("playerDropped", function()
	notifyDisabled[source] = nil
end)

local function hasNotifyMediaPermission(passport)
	return vRP.HasGroup(passport, "Admin 2") or vRP.HasGroup(passport, "Clevel")
end

RegisterCommand("notifymidia", function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		if hasNotifyMediaPermission(Passport) then
			TriggerClientEvent("notify:openCreator", source)
		else
			TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este comando.", 5000)
		end
	end
end)

RegisterServerEvent("notifyMedia:send")
AddEventHandler("notifyMedia:send", function(data)
	local src = source
	local Passport = vRP.Passport(src)
	if not Passport then return end
	if not hasNotifyMediaPermission(Passport) then return end

	if type(data) ~= "table" then return end

	local title = tostring(data.title or "Notificação"):sub(1, 100)
	local description = tostring(data.description or ""):sub(1, 500)
	local image = tostring(data.image or ""):sub(1, 512)
	local bgColor = tostring(data.bgColor or "#21CAFF"):sub(1, 20)
	local time = math.max(1, math.min(60, tonumber(data.time) or 10))
	local validSizes = { small = true, medium = true, large = true }
	local size = validSizes[data.size] and data.size or "medium"

	local Identity = vRP.Identity(Passport)
	local webhookMessage = "**Comando:** NOTIFYMEDIA" ..
		"\n**Passaporte:** " .. Passport ..
		"\n**Nome:** " .. (Identity and (Identity["name"] .. " " .. Identity["name2"]) or "N/A") ..
		"\n**Título:** " .. title ..
		"\n**Horario:** " .. os.date("%d/%m/%Y %H:%M:%S")
	exports["vrp"]:Embed("notifymedia", webhookMessage)

	TriggerClientEvent("create:notifyMedia", -1, {
		title = title,
		description = description,
		image = image,
		bgColor = bgColor,
		time = time,
		size = size,
	})
end)

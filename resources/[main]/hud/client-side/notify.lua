local notifyDisabled = false

local function sanitizeIconBasename(raw)
	if type(raw) ~= "string" then
		return nil
	end
	local name = raw:match("^%s*(.-)%s*$") or ""
	if name == "" then
		return nil
	end
	local leaf = name:match("([^\\/]+)$") or name
	if leaf == "" or leaf:find("%.%.", 1, true) or leaf:find("/", 1, true) or leaf:find("\\", 1, true) then
		return nil
	end
	return leaf
end

local function resolveNotifyType(css)
	local cfg = NotifyHudConfig
	if not cfg or type(cfg) ~= "table" then
		return "important"
	end
	local defaultType = cfg.defaultType or "important"
	if type(css) ~= "string" or css == "" then
		return defaultType
	end
	css = css:lower()
	if cfg.types and cfg.types[css] then
		return css
	end
	return defaultType
end

local function resolveNotifyPayload(css, mensagem, timerMs)
	local cfg = NotifyHudConfig
	local defaultType = (cfg and cfg.defaultType) or "important"
	local types = cfg and cfg.types
	local defaultEntry = types and types[defaultType] or {}
	local defaultIcon = sanitizeIconBasename(cfg and cfg.defaultIcon) or "important.svg"

	local notifyType = resolveNotifyType(css)
	local entry = (types and types[notifyType]) or defaultEntry

	local title = entry.title or "Notificação"
	local background = entry.background or defaultEntry.background
	local stroke = entry.stroke or defaultEntry.stroke

	local icon = sanitizeIconBasename(entry.icon)
	if not icon then
		icon = defaultIcon
	end

	local iconLarge = entry.iconLarge == true
	local notifyTime = (timerMs or 10000) / 1000

	return {
		title = title,
		description = mensagem,
		type = notifyType,
		time = notifyTime,
		background = background,
		stroke = stroke,
		icon = icon,
		iconLarge = iconLarge,
	}
end

RegisterNetEvent("NotifyItens")
AddEventHandler("NotifyItens", function(data)
	if notifyDisabled then return end
	if type(data) ~= "table" then return end

	local sign = data[1]
	local itemIndex = data[2]
	local amount = data[3]
	local itemName = data[4]

	SendHud("create:notifyItem", {
		index = tostring(itemIndex),
		name = itemName or "",
		amount = tonumber(amount) or 1,
		type = sign == "+" and "received" or "removed",
		time = 5
	})
end)

RegisterNetEvent("itensNotify")
AddEventHandler("itensNotify", function(data)
	if notifyDisabled then return end
	if type(data) ~= "table" then return end

	local itemIndex = data[2]
	local amount = data[3]
	local itemName = data[4]

	SendHud("create:notifyItem", {
		index = tostring(itemIndex),
		name = itemName or "",
		amount = tonumber(amount) or 1,
		type = "removed",
		time = 5
	})
end)

RegisterNetEvent("notify:setDisabled")
AddEventHandler("notify:setDisabled", function(state)
	notifyDisabled = state and true or false
end)

RegisterNetEvent("Notify")
AddEventHandler("Notify", function(css, mensagem, arg3, arg4)
	if notifyDisabled then
		return
	end

	local timer
	if type(arg3) == "number" then
		timer = arg3
	elseif type(arg4) == "number" then
		timer = arg4
	end

	SendHud("create:notify", resolveNotifyPayload(css, mensagem, timer))
end)

RegisterNetEvent("create:notifyMedia")
AddEventHandler("create:notifyMedia", function(data)
	if notifyDisabled then return end
	if type(data) ~= "table" then return end
	SendHud("create:notifyMedia", {
		title = data.title or "Notificação",
		description = data.description or "",
		image = data.image or "",
		bgColor = data.bgColor or "#21CAFF",
		time = tonumber(data.time) or 10,
		size = data.size or "medium",
	})
end)

RegisterNetEvent("notify:openCreator")
AddEventHandler("notify:openCreator", function()
	SetNuiFocus(true, true)
	SendHud("open:notifyCreator", {})
end)

RegisterNUICallback("closeNotifyCreator", function(_, cb)
	SetNuiFocus(false, false)
	cb({})
end)

RegisterNUICallback("sendNotifyMedia", function(data, cb)
	SetNuiFocus(false, false)
	TriggerServerEvent("notifyMedia:send", data)
	cb({})
end)

-- RegisterCommand("testnotify", function(_, args)
-- 	local first = args[1]

-- 	if first == "all" then
-- 		CreateThread(function()
-- 			local types = NotifyHudConfig and NotifyHudConfig.types or {}
-- 			local ordered = {}
-- 			for notifyType in pairs(types) do
-- 				ordered[#ordered + 1] = notifyType
-- 			end
-- 			table.sort(ordered)
-- 			for _, notifyType in ipairs(ordered) do
-- 				TriggerEvent("Notify", notifyType, ("Teste: %s"):format(notifyType), 4000)
-- 				Wait(4500)
-- 			end
-- 		end)
-- 		return
-- 	end

-- 	local notifyType = first or "important"
-- 	local message = #args > 1 and table.concat(args, " ", 2)
-- 		or ("Notify de teste (%s)"):format(notifyType)

-- 	TriggerEvent("Notify", notifyType, message, 5000)
-- end, false)


local Tunnel = module("vrp", "lib/Tunnel")
Kaduzera = {}
Tunnel.bindInterface("request", Kaduzera)

local Active = false
local Results = false
local Seconds = GetGameTimer()
local CurrentNoNuiFocus = false

local function hideRequest()
	if not Active then return end
	Active = false
	SendHud("hide:Request")
	if not CurrentNoNuiFocus then
		SetNuiFocus(false, false)
		SetNuiFocusKeepInput(false)
	end
end

RegisterNUICallback("RequestAccept", function(data, cb)
	Results = true
	hideRequest()
	cb("ok")
end)

RegisterNUICallback("RequestDecline", function(data, cb)
	Results = false
	hideRequest()
	cb("ok")
end)

function Kaduzera.Function(Message, _, Flags)
	local noNuiFocus = type(Flags) == "table" and Flags.noNuiFocus == true
	CurrentNoNuiFocus = noNuiFocus

	if Active then
		CurrentNoNuiFocus = false
		return false
	end

	local dur = 15
	if type(Flags) == "table" and Flags.duration ~= nil then
		dur = tonumber(Flags.duration) or dur
	end
	if dur < 3 then dur = 3 end
	if dur > 600 then dur = 600 end
	SendHud("show:Request", { title = "Solicitação", message = Message, duration = dur, tick = GetGameTimer() })
	if not noNuiFocus then
		SetNuiFocusKeepInput(true)
		SetNuiFocus(true, false)
	end

	Seconds = GetGameTimer() + math.floor(dur * 1000)
	Active = true

	while Active do
		if GetGameTimer() >= Seconds then
			Results = false
			hideRequest()
		end
		Wait(100)
	end

	SendHud("hide:Request")
	if not noNuiFocus then
		SetNuiFocus(false, false)
		SetNuiFocusKeepInput(false)
	end
	CurrentNoNuiFocus = false
	return Results
end

RegisterCommand("Y", function()
	if Active then
		Results = true
		hideRequest()
	end
end)

RegisterCommand("U", function()
	if Active then
		Results = false
		hideRequest()
	end
end)

RegisterKeyMapping("Y", "Aceitar requisições.", "keyboard", "Y")
RegisterKeyMapping("U", "Rejeitar requisições.", "keyboard", "U")

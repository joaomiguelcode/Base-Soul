local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

cRP = {}
Tunnel.bindInterface("checkin",cRP)

local function checkPermission(Passport,Permission,Level)
    if type(Permission) == "table" then
        for _,v in pairs(Permission) do
            if vRP.HasGroup(Passport,v,Level) then
                return true
            end
        end
    end
    return vRP.HasGroup(Passport,Permission)
end

RegisterServerEvent('CinematicCam:requestPermissions')
AddEventHandler('CinematicCam:requestPermissions', function()
    local Passport = vRP.Passport(source)
    if not Passport then return end

	local isWhitelisted = not checkPermission(Passport,Cfg.perm,3)
	TriggerClientEvent('CinematicCam:receivePermissions', source, isWhitelisted)
end)

function mathLegth(n)
    n = math.ceil(n * 100) / 100
    return n
end

function SendWebhookMessage(webhook,message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({content = message}), { ['Content-Type'] = 'application/json' })
	end
end

local cam = "https://discord.com/api/webhooks/1441400473927155773/m3cQUKgjovhDfMAx_m-QZPF5nwVDS_EecdOUhShM16gFLHvHAsHkDFMTxmnb4-Q5lp_t"

function cRP.checkPermission()
	local ped = GetPlayerPed(source)
	local coords = GetEntityCoords(ped)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.CheckGroup(Passport,"Cam") or vRP.HasGroup(Passport,"StreamerT1Ped") or vRP.HasGroup(Passport,"StreamerT2Ped") or vRP.HasGroup(Passport,"StreamerT3Ped") or vRP.HasGroup(Passport,"StreamerT4Ped") or vRP.HasGroup(Passport,"StreamerT1") or vRP.HasGroup(Passport,"StreamerP1") or vRP.HasGroup(Passport,"StreamerT2") or vRP.HasGroup(Passport,"StreamerT3") or vRP.HasGroup(Passport,"StreamerT4") or vRP.HasGroup(Passport,"Influencert1") or vRP.HasGroup(Passport,"Influencert2") or vRP.HasGroup(Passport,"Influencert3") or vRP.HasGroup(Passport,"Influencert4") or vRP.HasGroup(Passport,"InfluencerKidst1") or vRP.HasGroup(Passport,"InfluencerKidst2") or vRP.HasGroup(Passport,"InfluencerKidst3") or vRP.HasService(Passport,"Fotografo") or vRP.HasGroup(Passport, "AZZA", 2) or vRP.HasGroup(Passport, "Artista") or vRP.HasGroup(Passport, "SocialMedia") then
			local coordText = string.format("%.2f, %.2f, %.2f", coords.x, coords.y, coords.z)
			exports["vrp"]:Embed("cam",
				"**Passaporte:** " .. Passport ..
				"\n**Localização:** " .. coordText ..
				"\n**Horário:** " .. os.date("%d/%m/%Y [Hora]: %H:%M:%S"),
			0xa3c846)
			return true
		else
			TriggerClientEvent("Notify",source,"negado","Você não pode executar este comando",8000)
			return false
		end
	end
end

----------------------------------
-- EnableCameraBypass 
----------------------------------
RegisterNetEvent("cinematic:enableBypass")
AddEventHandler("cinematic:enableBypass", function()
	local source = source
    if GetResourceState("soul-main") == "started" then
        exports["soul-main"]:SetTempPermission(source, "Client", "BypassTeleport", true)
        exports["soul-main"]:SetTempPermission(source, "Client", "BypassFreecam", true)
        exports["soul-main"]:SetTempPermission(source, "Client", "BypassNoclip", true)
    end
end)

----------------------------------
-- DisableCameraBypass 
----------------------------------
RegisterNetEvent("cinematic:disableBypass")
AddEventHandler("cinematic:disableBypass", function()
	local source = source
	if GetResourceState("soul-main") == "started" then
        exports["soul-main"]:SetTempPermission(source, "Client", "BypassTeleport", false)
        exports["soul-main"]:SetTempPermission(source, "Client", "BypassFreecam", false)
        exports["soul-main"]:SetTempPermission(source, "Client", "BypassNoclip", false)
    end
end)
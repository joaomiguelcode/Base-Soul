-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Soul = {}
Tunnel.bindInterface("service",Soul)
vCLIENT = Tunnel.getInterface("service")
local Webhooks = module("service", "webhooks")

-----------------------------------------------------------------------------------------------------------------------------------------
-- GRUPOS SECUNDÁRIOS DA POLICE
-----------------------------------------------------------------------------------------------------------------------------------------
local PoliceSecondaryGroups = { "Altocomando", "UICR", "GOT", "COE", "GRR", "ROCAM", "GRA", "APH", "DIP" }

-----------------------------------------------------------------------------------------------------------------------------------------
-- SERVICEZONES
-----------------------------------------------------------------------------------------------------------------------------------------
local ServiceZones = {
	["Tokyocafe"] = 1,
	["Vanilla"] = 2,
	["Paradise"] = 3,
	["Minichefs"] = 4,
	["Police"] = 7,
	["Paramedic01"] = 8,
	["Paramedic02"] = 9,
	["Mechanic01"] = 10,
	["Mechanic02"] = 11,
	["Jornal"] = 12,
	["Juridico"] = 13,
	["Clubinho"] = 14,
	["Escolinha"] = 15,
	["Bombeiro"] = 16,
    ["Coffeeshop"] = 17,
    ["Fotografo"] = 18,
    ["Hookies"] = 19,
    ["Blesseds"] = 20,  
    ["Yummy"] = 21,
    ["Bahamas"] = 22,
    ["Tarot"] = 23,
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- WEBHOOKS
-----------------------------------------------------------------------------------------------------------------------------------------
function SendWebhookMessage(webhook,message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook,function(err,text,headers) end,"POST",json.encode({ content = message }),{
			["Content-Type"] = "application/json"
		})
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SPLIT STRING HELPER
-----------------------------------------------------------------------------------------------------------------------------------------
function splitString(str, sep)
	local result = {}
	for match in (str..sep):gmatch("(.-)"..sep) do
		table.insert(result, match)
	end
	return result
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- SERVICE:TOGGLE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("service:Toggle")
AddEventHandler("service:Toggle",function(Service, ZoneNumber)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		vRP._ServiceToggle(source,Passport,Service,false)
        
		local splitted = splitString(Service, "-")[1]
        local inService = vRP.HasService(Passport, splitted)
        
		if vRP.HasGroup(Passport, splitted) then
			local zones = ServiceZones[splitted]
			
			if type(zones) == "table" then
				for _, zoneNum in ipairs(zones) do
					TriggerClientEvent("service:UpdateLabel", source, splitted, zoneNum, inService)
				end
			elseif zones then
				TriggerClientEvent("service:UpdateLabel", source, splitted, zones, inService)
			elseif ZoneNumber then
				TriggerClientEvent("service:UpdateLabel", source, splitted, ZoneNumber, inService)
			end
		end

		TriggerEvent("servicex:service:toggle", Passport, splitted, inService)

        TriggerClientEvent("chat:setServiceState", source, splitted, inService)

        if splitted == "Police" then
            for _, group in ipairs(PoliceSecondaryGroups) do
                if vRP.HasGroup(Passport, group) then
                    local groupInService = vRP.HasService(Passport, group)
                    if inService ~= groupInService then
                        vRP._ServiceToggle(source, Passport, group, true)
                        TriggerClientEvent("chat:setServiceState", source, group, inService)
                    end
                end
            end
        end

        local webhook = Webhooks.ServicePoint[splitted]

        if webhook then
            local statusTxt = inService and "ENTROU EM SERVIÇO" or "SAIU DO SERVIÇO"

            local msg = string.format(
                "```prolog\n[PONTO]\nPassaporte: %s\nServiço: %s\nStatus: %s\nData: %s```",
                Passport,
                splitted,
                statusTxt,
                os.date("%d/%m/%Y | %H:%M:%S")
            )

            Webhooks.Send(webhook, msg)
        end
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO /toggle
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("toggleclubinho", function(source)
	local Passport = vRP.Passport(source)
	if not Passport then return end

	if not vRP.HasGroup(Passport, "Clubinho") then
        TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este comando.")
		return
	end

	local Service = "Clubinho"
	local ZoneNumber = ServiceZones[Service]

	vRP._ServiceToggle(source, Passport, Service, false)
	local inService = vRP.HasService(Passport, Service)

	if ZoneNumber then
		TriggerClientEvent("service:UpdateLabel", source, Service, ZoneNumber, inService)
	end

	TriggerEvent("servicex:service:toggle", Passport, Service, inService)

	local webhook = Webhooks.ServicePoint[Service]
	if webhook and webhook ~= "" then
		local statusTxt = inService and "ENTROU EM SERVIÇO" or "SAIU DO SERVIÇO"
		local msg = string.format(
			"```prolog\n[PONTO - /toggle]\nPassaporte: %s\nServiço: %s\nStatus: %s\nData: %s```",
			Passport,
			Service,
			statusTxt,
			os.date("%d/%m/%Y | %H:%M:%S")
		)
		Webhooks.Send(webhook, msg)
	end

	local statusMsg = inService and "Entrou em serviço (Clubinho)." or "Saiu de serviço (Clubinho)."
	TriggerClientEvent("Notify", source, "sucess", statusMsg, 5000)
end, false)

AddEventHandler("Disconnect",function(Passport, Source)
    local inService = false
    local Service = nil
    for ServiceName, _ in pairs(ServiceZones) do
	    inService = vRP.HasService(Passport, ServiceName)
        if inService then
            Service = ServiceName
            break
        end
    end

    if Service then
        TriggerEvent("servicex:service:toggle", Passport, Service, inService)

        local webhook = Webhooks.ServicePoint[Service]

        if webhook then
            local statusTxt = "SAIU DO SERVIÇO"

            local msg = string.format(
                "```prolog\n[PONTO]\nPassaporte: %s\nServiço: %s\nStatus: %s\nData: %s```",
                Passport,
                Service,
                statusTxt,
                os.date("%d/%m/%Y | %H:%M:%S")
            )

            Webhooks.Send(webhook, msg)
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- SERVICE:CLEARINVENTORY
-----------------------------------------------------------------------------------------------------------------------------------------
local Itens = {
	"ropepolicial",
	"scuba",
	"barrier",
	"handcuff",
	"WEAPON_SMG",
	"energetic",
	"WEAPON_FLARE",
	"WEAPON_FLAREGUN",
	"WEAPON_MINISMG",
	"WEAPON_STUNGUN",
	"WEAPON_COMBATPDW",
	"WEAPON_HEAVYRIFLE",
	"WEAPON_NIGHTSTICK",
	"WEAPON_PUMPSHOTGUN",
	"WEAPON_POLICE_AMMO",
	"WEAPON_COMBATPISTOL",
	"WEAPON_CARBINERIFLE",
	"WEAPON_TACTICALRIFLE",
    "WEAPON_SPECIALCARBINE",
	"WEAPON_BULLPUPRIFLE_MK2",
	"WEAPON_CARBINERIFLE_MK2",
	"WEAPON_AR15LONG",
    "WEAPON_AUGA1V2",
    "WEAPON_PARAFAL",
    "WEAPON_FAL_VANILA",
    "WEAPON_ASSAULTSMG",
    "WEAPON_APPISTOL",
    "WEAPON_FNSCAR",
    "WEAPON_SMG_MK2",
    "WEAPON_SMOKEGRENADE",
}

-- RegisterServerEvent("service:ClearItens")
-- AddEventHandler("service:ClearItens", function()
-- 	local source = source
-- 	local Passport = vRP.Passport(source)

-- 	if Passport then
-- 		for Key,Item in pairs(Itens) do
-- 			local itemInventory = vRP.InventoryItemAmount(Passport,Item)

-- 			if itemInventory then
-- 				vRP._TakeItem(Passport,itemInventory[2],itemInventory[1])
-- 			end
-- 		end
-- 	end
-- end)

---------------------------------------------------------------------------------------------------------------------------------------------
-- APREENDER
---------------------------------------------------------------------------------------------------------------------------------------------
local ItensApreender = {
    ["c4"] = true,
    ["ecstasy"] = true,
    ["joint"] = true,
    ["lsd"] = true,
	["oxy"] = true,
    ["lean"] = true,
	["vpn"] = true,
    ["vest"] = true,
    ["hood"] = true,
    ["meth"] = true,
	["skunk"] = true,
    ["races"] = true,
    ["nitro"] = true,
    ["plate"] = true,
	["jammer"] = true,
	["pagerpolice"] = true,
	["leitorbiometrico"] = true,
    ["flipper"] = true,
    ["cocaine"] = true,
	["bandage"] = true,
    ["atadura"] = true,
    ["dollars2"] = true,
    ["lockpick"] = true,
    ["chavemestra"] = true,
    ["handcuff"] = true,
	["adesive01"] = true,
	["adesive02"] = true,
	["adesive03"] = true,
	["adesive04"] = true,
	["adesive05"] = true,
	["analisador"] = true,
	["adrenaline"] = true,
    ["baseadohax"] = true,
    ["WEAPON_G3A"] = true,
    ["blocksignal"] = true,
    ["WEAPON_BCM4"] = true,
    ["WEAPON_AKATT"] = true,
    ["WEAPON_AK901"] = true,
    ["WEAPON_QBZ83"] = true,
    ["WEAPON_FNFAL"] = true,
    ["WEAPON_FNFAL2"] = true,
	["WEAPON_SMG_MK2"] = true,
    ["WEAPON_MINISMG"] = true,
    ["WEAPON_MAKAROV"] = true,
    ["WEAPON_SMG_AMMO"] = true,
	["WEAPON_MICROSMG"] = true,
    ["WEAPON_SNSPISTOL"] = true,
    ["WEAPON_COLTXM177"] = true,
    ["WEAPON_RIFLE_AMMO"] = true,
    ["WEAPON_ASSAULTSMG"] = true,
    ["WEAPON_COMBATPISTOL"] = true,
    ["WEAPON_PISTOL_MK2"] = true,
    ["WEAPON_PISTOL_AMMO"] = true,
    ["WEAPON_M1922_AMMO"] = true,
    ["WEAPON_SHOTGUN_AMMO"] = true,
    ["WEAPON_GLOCKRAJADA2"] = true,
    ["WEAPON_COMPACTRIFLE"] = true,
	["WEAPON_ADVANCEDRIFLE"] = true,
    ["WEAPON_MACHINEPISTOL"] = true,
	["WEAPON_SNSPISTOL_MK2"] = true,
    ["WEAPON_APPISTOL"] = true,
    ["WEAPON_PUMPSHOTGUN_MK2"] = true,
    ["WEAPON_ASSAULTRIFLE_MK2"] = true,
    ["WEAPON_SPECIALCARBINE_MK2"] = true,
	["WEAPON_ASSAULTRIFLE_MK2_LUX"] = true,
    ["WEAPON_CARBINERIFLE_MK2"] = true,
    ["WEAPON_TACTICALRIFLE"] = true,
    ["WEAPON_FAL_VANILA"] = true,
    ["WEAPON_SMG"] = true,
    ["WEAPON_GLOCK"] = true,
    ["WEAPON_AWRED"] = true,
    ["SCARRED"] = true,
    ["grampo"] = true,
    ["ritalina"] = true,
    ["k9"] = true,
    ["ritakill"] = true,
    ["metafury"] = true,
    ["metadona"] = true,
    ["metanol"] = true,
    ["ice"] = true,
    ["rebite"] = true,
    ["credential"] = true,
}

local Webhook = "https://discord.com/api/webhooks/1441417675245879348/hPGckGFHPBVNr-uyPsJIK70CB6o0_rC2yQn_ymeiVxM1VJsAY81bbUH9McH0ijO72i8i"

RegisterServerEvent("police:SeizeItens")
AddEventHandler("police:SeizeItens", function(Entitys)
    local source = source
    local Passport = vRP.Passport(source)
    local String = ""
    local hasItems = false

    if Passport then
        if vRP.HasService(Passport,"Police") or vRP.HasService(Passport,"Dip") or vRP.HasService(Passport,"PoliceNorte") then
            local OtherPassport = vRP.Passport(Entitys[1])

            if OtherPassport then
                local Inventory = vRP.Inventory(OtherPassport)
                for slot,item in pairs(Inventory) do
                    if ItensApreender[SplitOne(item["item"])] then
                        hasItems = true
                        vRP._TakeItem(OtherPassport,item["item"],item["amount"],false,slot)
                        String = String.." "..item["item"].."x "..item["amount"]
                    end
                end

                if hasItems then
                    local Coords = GetEntityCoords(GetPlayerPed(source))
                    local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)

                    SendWebhookMessage(Webhook,"```prolog\n[OFICIAL]: "..Passport.."\n[ID]: "..OtherPassport.."\n[ITENS]: "..String.."\n[COORDENADAS]: "..CoordText.." "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
                    exports["vrp"]:Embed("SeizeItens",
                        "**Oficial:** "..Passport..
                        "\n**ID:** "..OtherPassport..
                        "\n**Itens:** "..String..
                        "\n**Coordenadas:** "..CoordText..
                        os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S"),
                    0xa3c846)
                    TriggerClientEvent("Notify",source,"sucess","Todos os itens foram apreendidos com sucesso.")
                    TriggerClientEvent("Notify",Entitys[1],"important","Os seus itens foram apreendidos.")
                else
                    TriggerClientEvent("Notify",source,"negado","O cidadão não possui itens para serem apreendidos.")
                end
            end
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- /ACAO
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("acao",function(source,args)
    local Passport = vRP.Passport(source)
    if not Passport then return end

    if vRP.HasService(Passport,"Police") then
        if not vRP.HasAction(Passport) then
            vRP._SetAction(Passport,true)
            TriggerClientEvent("Notify",source,"dps","Você entrou em ação. Agora você NÃO conta na tropa.")
            TriggerClientEvent("service:actionModeStatus",source,true)
        else
            vRP._SetAction(Passport,false)
            TriggerClientEvent("Notify",source,"dps","Você saiu da ação. Agora você conta novamente.")
            TriggerClientEvent("service:actionModeStatus",source,false)
        end
    else
        TriggerClientEvent("Notify",source,"dps","Somente policiais podem usar este comando.")
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- REMOVE /ACAO AO MORRER
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("vRP:playerDeath", function(user_id, killer)
    local source = vRP.Source(user_id)
    if source and vRP.HasAction(user_id) then
        vRP._SetAction(user_id, false)
        TriggerClientEvent("Notify", source, "importante", "Você saiu do modo de ação.")
    end
end)
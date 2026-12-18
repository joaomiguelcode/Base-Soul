-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRPC = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")

-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Soul = {}
Tunnel.bindInterface("player",Soul)
vSKINSHOP = Tunnel.getInterface("skinshop")
vKEYBOARD = Tunnel.getInterface("keyboard")
vNATION = Tunnel.getInterface("nation_skinshop")
-----------------------------------------------------------------------------------------------------------------------------------------
-- WEBHOOKS
-----------------------------------------------------------------------------------------------------------------------------------------
function SendWebhookMessage(webhook,message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, "POST", json.encode({content = message}), { ["Content-Type"] = "application/json" })
	end
end

local webhook_cobranca = "https://ptb.discord.com/api/webhooks/1448942128284565524/E0vaQbv3xH54S44rBgXlY5O9KmL8p-LQ81i-wqjjSM1sdgT135UazsqOzDmgg5GXIbic"
local webhook_cobranca_medico = "https://discord.com/api/webhooks/1499778476037898321/zxH-MhHlfUVGkkcJI06sP02fndAd_droLT8eQ5BpuPkZNiKYNMbw9emeKrwAF-re7oge"

local DEMAND_COOLDOWN_SEC = 10
local DemandCooldown = {}

local function GetAvailableCops()
    local cops = vRP.NumPermission("Police")
    local count = 0
    local list = {}

    for user_id, src in pairs(cops) do
        if not vRP.HasAction(user_id) then
            count = count + 1
            list[user_id] = src
        end
    end

    return list, count
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:DEMAND
-----------------------------------------------------------------------------------------------------------------------------------------
vRP._Prepare("Bank/AddTransaction","INSERT INTO bank_transactions(payer_id,payee_id,type,amount,description,author,created_at) VALUES(@payer_id,@payee_id,@type,@amount,@description,@author,@created_at)")
vRP._Prepare("Bank/getInfo","SELECT id FROM bank_accounts WHERE user_id = @user_id")

RegisterServerEvent("player:Demand")
AddEventHandler("player:Demand", function(OtherSource)
    local source = source
    local Passport = vRP.Passport(source)
    local OtherPassport = vRP.Passport(OtherSource)
    if Passport and OtherPassport then
        local isParamedic = vRP.HasService(Passport, "Paramedic01")
        local activeWebhook = isParamedic and webhook_cobranca_medico or webhook_cobranca
        local now = os.time()
        local lastDemand = DemandCooldown[Passport]
        if lastDemand and (now - lastDemand) < DEMAND_COOLDOWN_SEC then
            local waitSec = DEMAND_COOLDOWN_SEC - (now - lastDemand)
            TriggerClientEvent("Notify", source, "negado", "Aguarde <b>" .. waitSec .. "</b> segundo(s) para cobrar novamente.", 5000)
            return
        end
        DemandCooldown[Passport] = now

        local Keyboard
        if isParamedic then
            Keyboard = vKEYBOARD.keyTriple(source, "Valor da Cobrança", "Produto vendido", "Quantidade")
        else
            Keyboard = vKEYBOARD.keySingle(source, "Valor da Cobrança")
        end

        if Keyboard and vRP.Passport(OtherSource) then
            local Price = parseInt(Keyboard[1])
            local Produto = isParamedic and tostring(Keyboard[2] or "") or nil
            local Quantidade = isParamedic and tostring(Keyboard[3] or "") or nil

            if vRP.Request(OtherSource, "Aceitar a cobrança de <b>$"..parseFormat(Price).."</b>", "Sim", "Não") then
                if vRP.PaymentFull(OtherPassport, Price, true) then
                    vRP._GiveBank(Passport, Price, true)

                    local webhookMsg = "```prolog\n[ID]: " ..
                        parseFormat(Passport) ..
                        " \n[COBROU]: " ..
                        parseFormat(OtherPassport) ..
                        "\n[VALOR]: " .. Price
                    if isParamedic then
                        webhookMsg = webhookMsg ..
                            "\n[PRODUTO]: " .. Produto ..
                            "\n[QUANTIDADE]: " .. Quantidade
                    end
                    webhookMsg = webhookMsg .. "\n[STATUS DA COBRANÇA]: ACEITA" .. os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") .. " \r```"
                    SendWebhookMessage(activeWebhook, webhookMsg)

                    TriggerClientEvent("Notify", source, "sucess", "Pagamento realizado com sucesso!", 5000)

                    local payer_id = vRP.Query("Bank/getInfo", { user_id = OtherPassport })
                    local payee_id = vRP.Query("Bank/getInfo", { user_id = Passport })
                    local Identity = vRP.Identity(OtherPassport)

                    if payer_id[1] and payee_id[1] then
                        vRP._Query("Bank/AddTransaction", {
                            payer_id = payer_id[1].id,
                            payee_id = payee_id[1].id,
                            type = "transfer",
                            amount = Price,
                            description = "Cobrança",
                            author = Identity["name"].." "..Identity["name2"],
                            created_at = parseInt(os.time())
                        })
                        TriggerEvent("Discord", webhook, message, 3042892)
                    end
                else
                    TriggerClientEvent("Notify", source, "negado", "Dinheiro insuficiente.", 5000)

                    local webhookMsg = "```prolog\n[ID]: " ..
                        parseFormat(Passport) ..
                        " \n[COBROU]: " ..
                        parseFormat(OtherPassport) ..
                        "\n[VALOR]: " .. Price
                    if isParamedic then
                        webhookMsg = webhookMsg ..
                            "\n[PRODUTO]: " .. Produto ..
                            "\n[QUANTIDADE]: " .. Quantidade
                    end
                    webhookMsg = webhookMsg .. "\n[STATUS DA COBRANÇA]: RECUSADA (falta de dinheiro)" .. os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") .. " \r```"
                    SendWebhookMessage(activeWebhook, webhookMsg)
                end
            else
                TriggerClientEvent("Notify", source, "negado", "Pedido recusado.", 5000)

                local webhookMsg = "```prolog\n[ID]: " ..
                    parseFormat(Passport) ..
                    " \n[COBROU]: " ..
                    parseFormat(OtherPassport) ..
                    "\n[VALOR]: " .. Price
                if isParamedic then
                    webhookMsg = webhookMsg ..
                        "\n[PRODUTO]: " .. Produto ..
                        "\n[QUANTIDADE]: " .. Quantidade
                end
                webhookMsg = webhookMsg .. "\n[STATUS DA COBRANÇA]: RECUSADA" .. os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") .. " \r```"
                SendWebhookMessage(activeWebhook, webhookMsg)
            end
        end
    end
end)



RegisterServerEvent("skinshop:Remove")
AddEventHandler("skinshop:Remove",function(Mode)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		local ClosestPed = vRPC.ClosestPed(source,2)
		if ClosestPed then
			if vRP.HasService(Passport,"Paramedic01") or vRP.HasService(Passport,"Paramedic02") or vRP.HasService(Passport,"Police") or vRP.HasGroup(Passport,"Cupula") then
				TriggerClientEvent("skinshop:set"..Mode,ClosestPed)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- REMOVER ACESSORIOS PROXIMO
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("rmascara",function(source)
	TriggerEvent("skinshop:Remove","Mask")
end)

RegisterCommand("rchapeu",function(source)
	TriggerEvent("skinshop:Remove","Hat")
end)

RegisterCommand("roculos",function(source)
	TriggerEvent("skinshop:Remove","Glasses")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- E4
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("e4",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and vRP.GetHealth(source) > 100 then
		if vRP.HasPermission(Passport,"Admin",2) or vRP.HasPermission(Passport,"AZZA",2) then
			if Message[1] and Message[2] then
				local animation = Message[1]
				local targetId = tonumber(Message[2])
				
				if targetId and animation then
					local nSource = vRP.Source(targetId)
					if nSource then	
						TriggerClientEvent("emotes",nSource,animation)
						TriggerClientEvent("Notify",source,"sucesso","Animação <b>"..animation.."</b> aplicada no ID <b>"..targetId.."</b>.",3000)
					else
						TriggerClientEvent("Notify",source,"negado","Jogador não encontrado.",3000)
					end
				else
					TriggerClientEvent("Notify",source,"importante","Use: <b>/e4 [animação] [ID]</b>",3000)
				end
			else
				TriggerClientEvent("Notify",source,"importante","Use: <b>/e4 [animação] [ID]</b>",3000)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CARRYPLAYER
-----------------------------------------------------------------------------------------------------------------------------------------
local playerCarry = {}
function Soul.CarryPlayer()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasService(Passport,"Paramedic01") or vRP.HasService(Passport,"Paramedic02") or vRP.HasService(Passport,"Police")  or vRP.HasGroup(Passport,"Admin") then
			if not vRPC.InsideVehicle(source) then
				if playerCarry[Passport] and source then
					TriggerClientEvent("player:playerCarry",playerCarry[Passport],source,"carry")
					playerCarry[Passport] = nil
				else
					local ClosestPed = vRPC.ClosestPed(source,2)
					if ClosestPed then
						playerCarry[Passport] = ClosestPed

						TriggerClientEvent("player:playerCarry",playerCarry[Passport],source)
					end
				end
			end
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SKIN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("skin",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and Message[1] and Message[2] then
		if vRP.HasPermission(Passport,"Admin",3) or vRP.HasPermission(Passport,"Peds") or vRP.HasPermission(Passport,"Eventos") or vRP.HasPermission(Passport,"SocialMedia") then
			local ClosestPed = vRP.Source(Message[1])
			if ClosestPed then
				local TargetPassport = parseInt(Message[1])
				local SkinOriginal = Message[2]
				local SkinName = Message[2]
				
				if Message[2] == "masculino" then
					Message[2] = "mp_m_freemode_01"
					SkinName = "mp_m_freemode_01 (masculino)"
				elseif Message[2] == "feminino" then
					Message[2] = "mp_f_freemode_01"
					SkinName = "mp_f_freemode_01 (feminino)"
				end
				
				vRPC._Skin(ClosestPed,Message[2])
				vRP._SkinCharacter(TargetPassport,Message[2])
				
				exports["vrp"]:Embed("skin",
					"**Staff:** " .. Passport ..
					"\n**Alvo:** " .. TargetPassport ..
					"\n**Skin aplicada:** " .. SkinName ..
					"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
				0x3498db)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ME
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("me",function(source,Message,History)
	local Passport = vRP.Passport(source)
	if Passport and Message[1] and vRP.GetHealth(source) > 100 then
		local message = string.sub(History:sub(4),1,100)
        local Players = vRPC.ClosestPeds(source,30)
        for _,v in pairs(Players) do
            TriggerClientEvent("showme:pressMe",v,source,message,10)
            Wait(50)
        end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- E
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("e",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and vRP.GetHealth(source) > 100 then
		if Message[2] == "friend" then
			local ClosestPed = vRPC.ClosestPed(source,2)
			if ClosestPed then
				if vRP.GetHealth(ClosestPed) > 100 and not Player(ClosestPed)["state"]["Handcuff"] then
					local Identity = vRP.Identity(Passport)
					if vRP.Request(ClosestPed,"Pedido de <b>"..Identity["name"].."</b> da animação <b>"..Message[1].."</b>?","Sim, iniciar animação","Não, sai fora") then
						TriggerClientEvent("emotes",ClosestPed,Message[1])
						TriggerClientEvent("emotes",source,Message[1])
					end
				end
			end
		else
			TriggerClientEvent("emotes",source,Message[1])
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- E2
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("e2",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and vRP.GetHealth(source) > 100 then
		if vRP.HasPermission(Passport,"Admin",2) or vRP.CheckGroup(Passport,"permAnims") or vRP.HasGroup(Passport, "Artista") or vRP.HasGroup(Passport, "Ballet") or vRP.HasGroup(Passport,"SocialMedia") then
			if Message[1] and Message[2] then
				local nSource = vRP.Source(Message[2])
				if nSource then	
					TriggerClientEvent("emotes",nSource,Message[1])
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- E3
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("e3",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and vRP.GetHealth(source) > 100 then
		if vRP.HasPermission(Passport,"Admin",1) or vRP.HasGroup(Passport, "AZZA", 2) or vRP.CheckGroup(Passport, "permAnims") or vRP.HasGroup(Passport, "Artista") or vRP.HasGroup(Passport, "Ballet") or vRP.HasGroup(Passport,"SocialMedia") then
			local range = Message[2] or 50
			if tonumber(range) > 50 then
				range = 50
			end
			local Players = vRPC.ClosestPeds(source,range)
			for _,v in pairs(Players) do
				TriggerClientEvent("emotes",v,Message[1])
				Wait(50)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:DOORS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("player:Doors")
AddEventHandler("player:Doors",function(Number)
	local source = source

	if source and not exports.admin:checkAndRegisterEventUsage(source, 'player:Doors') then
		return
	end

	local Passport = vRP.Passport(source)
	if Passport then
		local Vehicle,Network = vRPC.VehicleList(source,5)
		if Vehicle then
			TriggerClientEvent("player:syncDoors",-1,Network,Number)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SHOTSFIRED
-----------------------------------------------------------------------------------------------------------------------------------------
local IllegalAreas = {}

local function isInIllegalArea(coords)
	for _, area in pairs(IllegalAreas) do
		local dist = #(vector3(coords.x, coords.y, coords.z) - vector3(area.x, area.y, area.z))
		if dist <= area.size then
			return true
		end
	end
	return false
end

AddEventHandler("admin:AddIllegalArea", function(name, x, y, z, size)
	IllegalAreas[name] = { x = x, y = y, z = z, size = size }
end)

AddEventHandler("admin:RemoveIllegalArea", function(name)
	IllegalAreas[name] = nil
end)

local ignoreWeapons = {
	[`WEAPON_MUSKET`] = true,
	[`WEAPON_SAUER`] = true,
	[`WEAPON_RPG`] = true,
	[`WEAPON_STUNGUN`] = true,
	[`WEAPON_WRENCH`] = true,
	[`WEAPON_PICKAXE`] = true,
	[`WEAPON_HATCHET`] = true,
	[`WEAPON_BAT`] = true,
	[`WEAPON_KATANA`] = true,
	[`WEAPON_THERMAL`] = true,
	[`WEAPON_FROST`] = true,
	[`WEAPON_KARAMBIT`] = true,
	[`WEAPON_BATTLEAXE`] = true,
	[`WEAPON_CROWBAR`] = true,
	[`WEAPON_KNIFE`] = true,
	[`WEAPON_GOLFCLUB`] = true,
	[`WEAPON_HAMMER`] = true,
	[`WEAPON_MACHETE`] = true,
	[`WEAPON_POOLCUE`] = true,
	[`WEAPON_STONE_HATCHET`] = true,
	[`WEAPON_KNUCKLE`] = true,
	[`WEAPON_FLASHLIGHT`] = true,
	[`WEAPON_NIGHTSTICK`] = true,
	[`WEAPON_PENCIL`] = true,
	[`WEAPON_BRICK`] = true,
	[`WEAPON_SNOWBALL`] = true,
	[`WEAPON_ACIDPACKAGE`] = true,
	[`WEAPON_SHOES`] = true,
}
RegisterServerEvent("player:shotsFired",function(Vehicle)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport, "Cupula") then
			return
		end

		if GetPlayerRoutingBucket(source) ~= 0 then
			return
		end

		if Vehicle then
			Vehicle = "Disparos de um veículo"
		else
			Vehicle = "Disparos com arma de fogo"
		end

		local Ped = GetPlayerPed(source)
		local Coords = GetEntityCoords(Ped)
		local Weapon = GetSelectedPedWeapon(Ped)
		local Service = vRP.NumPermission("Police", nil, true)

		if ignoreWeapons[Weapon] then return end

		if isInIllegalArea(Coords) then return end

		for Passports,Sources in pairs(Service) do
			async(function()
				-- vRPC.PlaySound(Sources, "ATM_WINDOW", "HUD_FRONTEND_DEFAULT_SOUNDSET")
				TriggerClientEvent("NotifyPush",Sources,{ code = 10, title = Vehicle, x = Coords["x"], y = Coords["y"], z = Coords["z"], blipColor = 1 })
			end)
		end

        -- local weaponName = weapons[Weapon] or "UNKNOWN"
        -- local message = string.format(
        --     "```prolog\n[DISPARO EFETUADO]\n[ID]: %s\n[ARMA]: %s\n[LOCALIZAÇÃO]: %.2f, %.2f, %.2f\n[Data]: %s [Hora]: %s\n```",
        --     Passport, weaponName,
        --     Coords.x, Coords.y, Coords.z,
        --     os.date("%d/%m/%Y"), os.date("%H:%M:%S")
        -- )
        -- PerformHttpRequest(disparosLogs, function(err, text, headers) end, 'POST', json.encode({content = message}), {['Content-Type'] = 'application/json'})
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:CARRYPLAYER
-----------------------------------------------------------------------------------------------------------------------------------------
local playerCarry = {}
RegisterServerEvent("player:carryPlayer")
AddEventHandler("player:carryPlayer",function()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if not vRP.InsideVehicle(source) then
			if playerCarry[Passport] then
				TriggerClientEvent("player:playerCarry",playerCarry[Passport],source)
				playerCarry[Passport] = nil
			else
				local ClosestPed = vRPC.ClosestPed(source,2)
				if ClosestPed then
					playerCarry[Passport] = ClosestPed

					TriggerClientEvent("player:playerCarry",playerCarry[Passport],source)
				end
			end
		end
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:CVFUNCTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("player:cvFunctions")
AddEventHandler("player:cvFunctions",function(Mode)
	local Distance = 3
	local source = source

	if Mode == "rv" then
		Distance = 10
	end

	local ClosestPed = vRPC.ClosestPed(source,Distance)
	if ClosestPed then
		local Passport = vRP.Passport(source)
		local Vehicle,Network = vRPC.VehicleList(source,5)
		if Vehicle then
			local Networked = NetworkGetEntityFromNetworkId(Network)
			local Door = GetVehicleDoorLockStatus(Networked)

			if parseInt(Door) <= 1 then
				if Mode == "rv" then
					TriggerClientEvent("player:removeVehicle",ClosestPed)
				elseif Mode == "cv" then
					TriggerClientEvent("player:putVehicle",ClosestPed,Network)
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:CHECKTRUNK
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("player:checkTrunk")
AddEventHandler("player:checkTrunk",function()
	local source = source
	local ClosestPed = vRPC.ClosestPed(source,2)
	if ClosestPed then
		TriggerClientEvent("player:checkTrunk",ClosestPed)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:CHECKTRASH
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("player:checkTrash")
AddEventHandler("player:checkTrash",function()
	local source = source
	local ClosestPed = vRPC.ClosestPed(source,2)
	if ClosestPed then
		TriggerClientEvent("player:checkTrash",ClosestPed)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:CHECKSHOES
-----------------------------------------------------------------------------------------------------------------------------------------
local UniqueShoes = {}
RegisterServerEvent("player:checkShoes")
AddEventHandler("player:checkShoes",function(Entity)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if not UniqueShoes[Entity] then
			UniqueShoes[Entity] = os.time()
		end

		if os.time() >= UniqueShoes[Entity] then
			if vSKINSHOP.checkShoes(Entity) then
				vRP._GenerateItem(Passport,"WEAPON_SHOES",2,true)
				UniqueShoes[Entity] = os.time() + 300
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- OUTFIT - REMOVER
-----------------------------------------------------------------------------------------------------------------------------------------
local removeFit = {
	["homem"] = {
		["hat"] = { item = -1, texture = 0 },
		["pants"] = { item = 14, texture = 0 },
		["vest"] = { item = 0, texture = 0 },
		["backpack"] = { item = 0, texture = 0 },
		["bracelet"] = { item = -1, texture = 0 },
		["decals"] = { item = 0, texture = 0 },
		["mask"] = { item = 0, texture = 0 },
		["shoes"] = { item = 5, texture = 0 },
		["tshirt"] = { item = 15, texture = 0 },
		["torso"] = { item = 15, texture = 0 },
		["accessory"] = { item = 0, texture = 0 },
		["watch"] = { item = -1, texture = 0 },
		["arms"] = { item = 15, texture = 0 },
		["glass"] = { item = 0, texture = 0 },
		["ear"] = { item = -1, texture = 0 }
	},
	["mulher"] = {
		["hat"] = { item = -1, texture = 0 },
		["pants"] = { item = 14, texture = 0 },
		["vest"] = { item = 0, texture = 0 },
		["backpack"] = { item = 0, texture = 0 },
		["bracelet"] = { item = -1, texture = 0 },
		["decals"] = { item = 0, texture = 0 },
		["mask"] = { item = 0, texture = 0 },
		["shoes"] = { item = 5, texture = 0 },
		["tshirt"] = { item = 15, texture = 0 },
		["torso"] = { item = 15, texture = 0 },
		["accessory"] = { item = 0, texture = 0 },
		["watch"] = { item = -1, texture = 0 },
		["arms"] = { item = 15, texture = 0 },
		["glass"] = { item = 0, texture = 0 },
		["ear"] = { item = -1, texture = 0 }
	}
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:OUTFIT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("player:Outfit")
AddEventHandler("player:Outfit",function(Mode)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and not exports["hud"]:Wanted(Passport) then
		if Mode == "aplicar" then
			local result = vRP.GetSrvData("Outfit:"..Passport)
			if result["pants"] ~= nil then
				TriggerClientEvent("skinshop:Apply",source,result)
				TriggerClientEvent("Notify",source,"sucess","Roupas aplicadas.",3000)
			else
				TriggerClientEvent("Notify",source,"important","Roupas não encontradas.",3000)
			end
		elseif Mode == "salvar" then
			local custom = vSKINSHOP.getCustomization(source)
			if custom then
				vRP._SetSrvData("Outfit:"..Passport,custom)
				TriggerClientEvent("Notify",source,"sucess","Roupas salvas.",3000)
			end
		elseif Mode == "remover" then
			local Model = vRP.ModelPlayer(source)
			if Model == "mp_m_freemode_01" then
				TriggerClientEvent("skinshop:Apply",source,removeFit["homem"])
			elseif Model == "mp_f_freemode_01" then
				TriggerClientEvent("skinshop:Apply",source,removeFit["mulher"])
			end
		else
			TriggerClientEvent("skinshop:set"..Mode,source)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DEATH
-----------------------------------------------------------------------------------------------------------------------------------------
function mathLegth(n)
    n = math.ceil(n * 100) / 100
    return n
end

local weaponUse = {}

local weaponNames = {
    ["WEAPON_PISTOL"] = "Pistol",
    ["WEAPON_COMBATPISTOL"] = "Combat Pistol",
    ["POLICE_WEAPON_COMBATPISTOL"] = "Combat Pistol POLICE",
    ["WEAPON_APPISTOL"] = "AP Pistol",
    ["POLICE_WEAPON_APPISTOL"] = "AP Pistol POLICE",
    ["WEAPON_GLOCK"] = "Glock Rajada",
	["WEAPON_AWRED"] = "AWRED",
	["WEAPON_SCARRED"] = "SCARRED",
    ["POLICE_WEAPON_GLOCK"] = "Glock Rajada POLICE",
    ["WEAPON_FNFAL"] = "FN L1A1",
    ["POLICE_WEAPON_FNFAL"] = "FN L1A1 POLICE",
    ["WEAPON_PISTOL50"] = "Pistol .50",
    ["WEAPON_SPECIALCARBINE_MK2"] = "Special Carbine MK2",
    ["POLICE_WEAPON_SPECIALCARBINE_MK2"] = "Special Carbine MK2 POLICE",
    ["WEAPON_MICROSMG"] = "Micro SMG",
    ["WEAPON_SMG"] = "SMG",
    ["POLICE_WEAPON_SMG"] = "SMG POLICE",
    ["WEAPON_ASSAULTSMG"] = "Assault SMG",
    ["POLICE_WEAPON_ASSAULTSMG"] = "Assault SMG POLICE",
    ["WEAPON_SNIPERRIFLE"] = "Sniper Rifle",
    ["WEAPON_ASSAULTRIFLE"] = "Assault Rifle",
    ["POLICE_WEAPON_ASSAULTRIFLE"] = "Assault Rifle POLICE",
    ["WEAPON_CARBINERIFLE"] = "Carbine Rifle",
    ["POLICE_WEAPON_CARBINERIFLE"] = "Carbine Rifle POLICE",
    ["WEAPON_ADVANCEDRIFLE"] = "Advanced Rifle",
    ["POLICE_WEAPON_ADVANCEDRIFLE"] = "Advanced Rifle POLICE",
    ["WEAPON_PUMPSHOTGUN"] = "Pump Shotgun",
    ["WEAPON_PUMPSHOTGUN_MK2"] = "Pump Shotgun MK2",
    ["POLICE_WEAPON_PUMPSHOTGUN_MK2"] = "Pump Shotgun MK2 POLICE",
    ["WEAPON_SAWNOFFSHOTGUN"] = "Sawnoff Shotgun",
    ["POLICE_WEAPON_SAWNOFFSHOTGUN"] = "Sawnoff Shotgun POLICE",
    ["WEAPON_BULLPUPSHOTGUN"] = "Bullpup Shotgun",
    ["WEAPON_STUNGUN"] = "Stun Gun",
    ["WEAPON_HEAVYSNIPER"] = "Heavy Sniper",
    ["WEAPON_KNIFE"] = "Knife",
    ["WEAPON_NIGHTSTICK"] = "Nightstick",
    ["WEAPON_HAMMER"] = "Hammer",
    ["WEAPON_BAT"] = "Baseball Bat",
    ["WEAPON_GOLFCLUB"] = "Golfclub",
    ["WEAPON_CROWBAR"] = "Crowbar",
    ["WEAPON_PETROLCAN"] = "Petrol Can",
    ["WEAPON_BALL"] = "Ball",
    ["WEAPON_FLARE"] = "Flare",
    ["WEAPON_BOTTLE"] = "Bottle",
    ["WEAPON_DAGGER"] = "Dagger",
    ["WEAPON_KNUCKLE"] = "Knuckle",
    ["WEAPON_HATCHET"] = "Hatchet",
    ["WEAPON_MACHETE"] = "Machete",
    ["WEAPON_SWITCHBLADE"] = "Switchblade",
    ["WEAPON_WRENCH"] = "Pipe Wrench",
    ["WEAPON_BATTLEAXE"] = "Battle Axe",
    ["WEAPON_POOLCUE"] = "Poolcue",
    ["WEAPON_STONE_HATCHET"] = "Stone Hatchet",
    ["WEAPON_PISTOL_MK2"] = "Pistol MK2",
    ["WEAPON_SNSPISTOL"] = "SNS Pistol",
    ["WEAPON_SNSPISTOL_MK2"] = "SNS Pistol MK2",
    ["WEAPON_HEAVYPISTOL"] = "Heavy Pistol",
    ["WEAPON_VINTAGEPISTOL"] = "Vintage Pistol",
    ["WEAPON_FLAREGUN"] = "Flare Gun",
    ["WEAPON_MARKSMANPISTOL"] = "Marksman Pistol",
    ["WEAPON_REVOLVER"] = "Revolver",
    ["WEAPON_REVOLVER_MK2"] = "Revolver MK2",
    ["WEAPON_DOUBLEACTION"] = "Double Action",
    ["WEAPON_RAYPISTOL"] = "Ray Pistol",
    ["WEAPON_CERAMICPISTOL"] = "Ceramic Pistol",
    ["WEAPON_NAVYREVOLVER"] = "Navy Revolver",
    ["WEAPON_GADGETPISTOL"] = "Gadget Pistol",
    ["WEAPON_AUGA1V2"] = "AUG A1 V2",
    ["WEAPON_NAILGUN"] = "Arma de Prego",
    ["WEAPON_G3A"] = "G3-A",
    ["WEAPON_AKATT"] = "AKATT",
    ["WEAPON_AKCORRENTE"] = "AKCORRENTE",
    ["WEAPON_G3DRAGAOASTRAL"] = "G3DRAGAOASTRAL",
    ["WEAPON_AK901"] = "Pindad AK901",
    ["WEAPON_MAKAROV"] = "Pindad MAKAROV",
    ["WEAPON_GLOCKRAJADA2"] = "GLOCKRAJADA2",
    ["WEAPON_BCM4"] = "BC-M4",
    ["WEAPON_AR15LONG"] = "AR15LONG",
    ["WEAPON_RUN_OVER_BY_CAR"] = "Atropelamento",
    ["WEAPON_RAMMED_BY_CAR"] = "Colisão de Veículo",
    ["WEAPON_UNARMED"] = "Desarmado",
    ["WEAPON_FALL"] = "Queda",
    ["WEAPON_EXPLOSION"] = "Explosão",
    ["WEAPON_FIRE"] = "Fogo",
    ["WEAPON_DROWNING"] = "Afogamento"
}

CreateThread(function()
    for weaponName, displayName in pairs(weaponNames) do
        weaponUse[GetHashKey(weaponName)] = displayName
    end
end)

function GetWeaponNameFromHash(weaponHash)
    return (weaponUse[weaponHash] and weaponUse[weaponHash] or "Arma Desconhecida")
end

RegisterServerEvent("player:Death")
AddEventHandler("player:Death", function(killerSource, deathCode)
    local victimSource = source  
    local victimPassport = vRP.Passport(victimSource)
    local killerPassport = vRP.Passport(killerSource) 
    
    if victimPassport and killerPassport and GetPlayerRoutingBucket(victimSource) == 0 then
        local victimCoords = GetEntityCoords(GetPlayerPed(victimSource))
        local killerPed = GetPlayerPed(killerSource)
        local killerCoords = GetEntityCoords(killerPed)
        local weaponName = weaponUse[GetSelectedPedWeapon(killerPed)] or "Arma Desconhecida"
        
        exports["vrp"]:Embed("kill",
            "**Matou:** " .. killerPassport ..
            "\n**Morreu:** " .. victimPassport ..
            "\n**Arma Utilizada:** " .. weaponName ..
            "\n**Loc Morreu:** " .. mathLegth(victimCoords["x"]) .. ", " .. mathLegth(victimCoords["y"]) .. ", " .. mathLegth(victimCoords["z"]) ..
            "\n**Loc Matou:** " .. mathLegth(killerCoords["x"]) .. ", " .. mathLegth(killerCoords["y"]) .. ", " .. mathLegth(killerCoords["z"]) ..
            "\n**Código da Morte:** " .. (deathCode or "N/A") ..
            "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
        0xff0000)
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- DEATH NO KILLER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("player:DeathNoKiller")
AddEventHandler("player:DeathNoKiller", function(weaponHash)
    local source = source
    local Passport = vRP.Passport(source)
    
    if not Passport then return end
    
    if GetPlayerRoutingBucket(source) == 0 then
        local Ped = GetPlayerPed(source)
        local Coords = GetEntityCoords(Ped)
        local weaponName = GetWeaponNameFromHash(weaponHash)
        local deathType = "desconhecida"
        local deathColor = 0x95a5a6
        
        if weaponHash == `WEAPON_FALL` then
            deathType = "queda"
            deathColor = 0xe67e22
        elseif weaponHash == `WEAPON_DROWNING` then
            deathType = "afogamento"
            deathColor = 0x3498db
        elseif weaponHash == `WEAPON_FIRE` then
            deathType = "fogo"
            deathColor = 0xe74c3c
        elseif weaponHash == `WEAPON_EXPLOSION` then
            deathType = "explosão"
            deathColor = 0xf39c12
        elseif weaponHash == `WEAPON_UNARMED` or weaponHash == 0 then
            deathType = "desconhecida"
        end
        
        exports["vrp"]:Embed("kill",
            "**Passaporte:** " .. Passport ..
            "\n**Causa da Morte:** " .. weaponName .. " (" .. deathType .. ")" ..
            "\n**Local:** " .. mathLegth(Coords["x"]) .. ", " .. mathLegth(Coords["y"]) .. ", " .. mathLegth(Coords["z"]) ..
            "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
        deathColor)
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- DISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Disconnect",function(Passport)
	local Source = vRP.Source(Passport)

	if Source then
		vNATION._updateClothes(Source)
	end

	DemandCooldown[Passport] = nil

	if playerCarry[Passport] then
		TriggerClientEvent("player:Commands",playerCarry[Passport],false)
		playerCarry[Passport] = nil
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:KICKSYSTEM
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("player:kickSystem")
AddEventHandler("player:kickSystem",function(message)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if not vRP.HasGroup(Passport,"Admin",2) then
			vRP.Kick(source,message)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COR
-----------------------------------------------------------------------------------------------------------------------------------------
local AllowedPermissions = {
	"Cor",
	"Police32",
	"Police16",
	"Soul",
	"Diamante",
	"Boost",
	"Admin",
	"Rubi",
	"Xtranho",
	"Runners",
	"Brasil",
	"Valorant",
	"Bobesponja",
	"Chihiro",
	"Ohana",
	"Natal",
	"Hellokitty",
	"Labubu",
	"Stranger",
	"Friends",
	"Gvypass",
	"Kwpass",
}

local function HasWeaponColorPermission(Passport)
	if not Passport then
		return false
	end

	for _, permission in ipairs(AllowedPermissions) do
		if vRP.HasPermission(Passport, permission) then
			return true
		end
	end

	return false
end

RegisterCommand("cor", function(source, Message)
	local Passport = vRP.Passport(source)

	if not Passport then
		return
	end

	if HasWeaponColorPermission(Passport) then
		if Message[1] then
			TriggerClientEvent("changeWeaponColor", source, Message[1])
		end
	else
		TriggerClientEvent("Notify", source, "negado", "Você <b>Não</b> pode utilizar este comando", 4000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKROUPAS
-----------------------------------------------------------------------------------------------------------------------------------------
function CheckClothes(source,Passport)
	if not Passport then
		return false
	end
	
	local CheckItem = vRP.InventoryItemAmount(Passport,"roupas")
	if CheckItem[1] >= 1 then
		return true
	end
	if vRP.CheckGroup(Passport,"Roupa") then
		return true
	end
	
	local vipGroups = {
		"Admin", "DoadorHp", "DoadorMec", "Police32", "Police16", "Soul",
		"Diamante", "Rubi", "Praiano", "Esmeralda", "Platina", "Ouro", "Prata",
		"Booster", "Boost", "Fotografo",
		"StreamerT1Ped", "StreamerT2Ped", "StreamerT3Ped", "StreamerT4Ped",
		"StreamerT1", "StreamerP1", "StreamerT2", "StreamerT3", "StreamerT4",
		"Xtranho", "Runners", "Brasil", "Valorant",
		"Bobesponja", "Chihiro", "Ohana", "Hellokitty",
		"Labubu", "Natal", "Grinch", "AZZA",
		"Stranger", "Friends", "Prefeitura",
		"Praiano", "Fnaf", "Kwpass", "Gvypass",
	}
	
	for _, group in ipairs(vipGroups) do
		if vRP.HasGroup(Passport, group) then
			return true
		end
	end
	
	TriggerClientEvent("Notify",source,"negado","Você não possui o <b>item roupas ou um VIP</b>.")
	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- MASCARA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("mascara",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and CheckClothes(source,Passport) then
		TriggerClientEvent("trocarmascara",source,Message[1],Message[2])
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- JAQUETA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("jaqueta",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and CheckClothes(source,Passport) then
		TriggerClientEvent("trocarjaqueta",source,Message[1],Message[2])
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- MOCHILA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("mochila",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and CheckClothes(source,Passport) then
		TriggerClientEvent("trocarmochila",source,Message[1],Message[2])
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BLUSA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("blusa",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and CheckClothes(source,Passport) then
		TriggerClientEvent("trocarblusa",source,Message[1],Message[2])
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- MAOS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("maos",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and CheckClothes(source,Passport) then
		TriggerClientEvent("trocarmaos",source,Message[1],Message[2])
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CALCA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("calca",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and CheckClothes(source,Passport) then
		TriggerClientEvent("trocarcalca",source,Message[1],Message[2])
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ACESSORIOS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("acessorios",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and CheckClothes(source,Passport) then
		TriggerClientEvent("trocaracessorios",source,Message[1],Message[2])
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SAPATOS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("sapatos",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and CheckClothes(source,Passport) then
		TriggerClientEvent("trocarsapatos",source,Message[1],Message[2])
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHAPEU
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("chapeu",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and CheckClothes(source,Passport) then
		TriggerClientEvent("trocarchapeu",source,Message[1],Message[2])
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- OCULOS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("oculos",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and CheckClothes(source,Passport) then
		TriggerClientEvent("trocaroculos",source,Message[1],Message[2])
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COLETE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("colete",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and CheckClothes(source,Passport) then
		TriggerClientEvent("trocarcolete",source,Message[1],Message[2])
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- STATUS ORGS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("status", function(source)
    local Passport = vRP.Passport(source)
    if Passport then


        local TableMechanic01, AmountMechanic01 = vRP.NumPermission("Mechanic01")
        local TableMechanic02, AmountMechanic02 = vRP.NumPermission("Mechanic02")
        local TableParamedic01, AmountParamedic01 = vRP.NumPermission("Paramedic01")
        local TableBombeiro, AmountBombeiro = vRP.NumPermission("Bombeiro")
        local TableAdvogados, AmountAdvogados = vRP.NumPermission("Juridico", 5)
        local TableJornal, AmountJornal = vRP.NumPermission("Jornal")
        local TableFoto, AmountFoto = vRP.NumPermission("Fotografo")


        TriggerClientEvent("Notify", source, "soul",
            "<b>Índice de Trabalhadores</b><br>" ..
            "Paramédicos Sul: <b>" .. AmountParamedic01 .. "</b><br>" ..
            "Bombeiros: <b>" .. AmountBombeiro .. "</b><br>" ..
            "Mecânicos Sul: <b>" .. AmountMechanic01 .. "</b><br>" ..
            "Mecânicos Norte: <b>" .. AmountMechanic02 .. "</b><br>" ..
            "Fotógrafos: <b>" .. AmountFoto .. "</b><br>" ..
            "Advogados: <b>" .. AmountAdvogados .. "</b><br>" ..
            "Jornalistas: <b>" .. AmountJornal .. "</b>",

        10000)
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- STATUS RESTAURANTE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("restaurante", function(source)
    local Passport = vRP.Passport(source)
    if Passport then
        local TableTokyocafe, AmountTokyocafe = vRP.NumPermission("Tokyocafe")
        local TableCoffeeshop, AmountCoffeeshop = vRP.NumPermission("Coffeeshop")
		local TableBahamas, AmountBahamas = vRP.NumPermission("Bahamas")
        -- local TableParadise, AmountParadise = vRP.NumPermission("Paradise")
		local TableHookies, AmountHookies = vRP.NumPermission("Hookies")
        local TableVanilla, AmountVanilla = vRP.NumPermission("Vanilla")
        local TableMinichefs, AmountMinichefs = vRP.NumPermission("Minichefs")
		local TableBlesseds, AmountBlesseds = vRP.NumPermission("Blesseds")
		local TableYummy, AmountYummy = vRP.NumPermission("Yummy")

        TriggerClientEvent("Notify", source, "soul",
            "<b>Índice de Trabalhadores</b><br>" ..
            "Bahamas: <b>" .. AmountBahamas .. "</b><br>" ..
            "Tokyo Café: <b>" .. AmountTokyocafe .. "</b><br>" ..
            "Coffee Shop: <b>" .. AmountCoffeeshop .. "</b><br>" ..
            "Hookies: <b>" .. AmountHookies .. "</b><br>" ..
            "Vanilla: <b>" .. AmountVanilla .. "</b><br>" ..
            "Minichefs: <b>" .. AmountMinichefs .. "</b><br>" ..
            "Blesseds: <b>" .. AmountBlesseds .. "</b><br>" ..
            "Yummy: <b>" .. AmountYummy .. "</b>",
        10000)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PTR 
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("ptr",function(source) 
	local Passport = vRP.Passport(source)
	
	if Passport then
		if vRP.HasGroup(Passport,"Police") or vRP.HasGroup(Passport,"Admin",4) then
			local String = ""
			local String2 = ""
			local Table, Many = vRP.NumPermission("Police")
            local Services, Amount = vRP.NumAction()
			if Many > 0 or Amount > 0 then
				for Passports,Sources in pairs(Table) do
					local name = ""
					local isDIP = vRP.HasGroup(Passports, 'DIP')
					if not isDIP then
						local Identity = vRP.Identity(Passports)
						if Identity then
							name = Identity["name"].." "..Identity["name2"]
						else
							name = "Desconhecido"
						end
					else
						name = "Agente DIP"
					end

					if name ~= "" then
						if isDIP then
							String = String.." "..name.."<br>"
						else
							String = String.." "..Passports.." | "..name.."<br>"
						end
					end
				end
				
				for Passports,Sources in pairs(Services) do
					local name = ""
					local isDIP = vRP.HasGroup(Passports, 'DIP')
					if not isDIP then
						local Identity = vRP.Identity(Passports)
						if Identity then
							name = Identity["name"].." "..Identity["name2"]
						else
							name = "Desconhecido"
						end
					else
						name = "Agente DIP"
					end

					if name ~= "" then
						if isDIP then
							String2 = String2.." "..name.."<br>"
						else
							String2 = String2.." "..Passports.." | "..name.."<br>"
						end
					end
				end

				TriggerClientEvent("Notify",source,"sucesso","Policiais: <b>"..Many.."</b><br><br>"..String,5000)
				TriggerClientEvent("Notify",source,"sucesso","Policiais em Ação: <b>"..Amount.."</b><br><br>"..String2,5000)
			else
				TriggerClientEvent("Notify",source,"sucesso","Não existem oficias em serviço")
			end
		end
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- PTRACAO 
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("ptracao",function(source) 
	local Passport = vRP.Passport(source)
	
	if Passport then
		if vRP.HasGroup(Passport,"Police") or vRP.HasGroup(Passport,"Admin",3) then
			local String = ""
			local String2 = ""
			local Table, Many = vRP.NumPermission("Police")
            local Services, Amount = vRP.NumAction()
			if Many > 0 or Amount > 0 then
				for Passports,Sources in pairs(Table) do
					local name = ""
					local isDIP = vRP.HasGroup(Passports, 'DIP')
					if not isDIP then
						local Identity = vRP.Identity(Passports)
						if Identity then
							name = Identity["name"].." "..Identity["name2"]
						else
							name = "Desconhecido"
						end
					else
						name = "Agente DIP"
					end

					if name ~= "" then
						if isDIP then
							String = String.." "..name.."<br>"
						else
							String = String.." "..Passports.." | "..name.."<br>"
						end
					end
				end
				
				for Passports,Sources in pairs(Services) do
					local name = ""
					local isDIP = vRP.HasGroup(Passports, 'DIP')
					if not isDIP then
						local Identity = vRP.Identity(Passports)
						if Identity then
							name = Identity["name"].." "..Identity["name2"]
						else
							name = "Desconhecido"
						end
					else
						name = "Agente DIP"
					end

					if name ~= "" then
						if isDIP then
							String2 = String2.." "..name.."<br>"
						else
							String2 = String2.." "..Passports.." | "..name.."<br>"
						end
					end
				end

				-- TriggerClientEvent("Notify",source,"sucesso","Policiais: <b>"..Many.."</b><br><br>"..String,5000)
				TriggerClientEvent("Notify",source,"sucesso","Policiais em Ação: <b>"..Amount.."</b><br><br>"..String2,5000)
			else
				TriggerClientEvent("Notify",source,"sucesso","Não existem oficias em serviço")
			end
		end
	end
end)

RegisterCommand("hospitalstatus",function(source) 
	local Passport = vRP.Passport(source)
	
	if Passport then
		if vRP.HasGroup(Passport,"Paramedic01", 3) or vRP.HasGroup(Passport,"Paramedic02", 3) or vRP.HasGroup(Passport,"Admin",3) then
			local String = ""
			
			local Table, Many = vRP.NumPermission("Paramedic01")
			if Many > 0 then
				for Passports,Sources in pairs(Table) do
					local Identity = vRP.Identity(Passports)

					if Identity then
						String = String.." "..Passports.." | "..Identity["name"].." "..Identity["name2"].."<br>"
					end
				end

				TriggerClientEvent("Notify",source,"sucesso","Hospital Sul: <b>"..Many.."</b><br><br>"..String,5000)
			else
				TriggerClientEvent("Notify",source,"sucesso","Não existem funcionarios em serviço")
			end

            String = ""

            local Table, Many = vRP.NumPermission("Paramedic02")
			if Many > 0 then
				for Passports,Sources in pairs(Table) do
					local Identity = vRP.Identity(Passports)

					if Identity then
						String = String.." "..Passports.." | "..Identity["name"].." "..Identity["name2"].."<br>"
					end
				end

				TriggerClientEvent("Notify",source,"sucesso","Hospital Norte: <b>"..Many.."</b><br><br>"..String,5000)
			else
				TriggerClientEvent("Notify",source,"sucesso","Não existem funcionarios em serviço")
			end
		end
	end
end)
-------------------------
---- VANILLA 
-------------------------
RegisterCommand("vanillastatus",function(source) 
	local Passport = vRP.Passport(source)
	
	if Passport then
		if vRP.HasGroup(Passport,"Vanilla") or vRP.HasGroup(Passport,"Admin",3) or vRP.HasGroup(Passport,"RespRestaurante") then
			local String = ""
			local Table, Many = vRP.NumPermission("Vanilla")
            local Services, Amount = vRP.NumAction()
			if Many > 0 or Amount > 0 then
				for Passports,Sources in pairs(Table) do
					local Identity = vRP.Identity(Passports)

					if Identity then
						String = String.." "..Passports.." | "..Identity["name"].." "..Identity["name2"].."<br>"
					end
				end

				TriggerClientEvent("Notify",source,"sucesso","Vanilla: <b>"..Many.."</b><br><br>"..String,5000)
			else
				TriggerClientEvent("Notify",source,"sucesso","Não existem funcionarios em serviço")
			end
		end
	end
end)
-------------------------
---- Minichefs 
-------------------------
RegisterCommand("minichefstatus",function(source) 
	local Passport = vRP.Passport(source)
	
	if Passport then
		if vRP.HasGroup(Passport,"Minichefs") or vRP.HasGroup(Passport,"Admin",3) or vRP.HasGroup(Passport,"RespRestaurante") then
			local String = ""
			local Table, Many = vRP.NumPermission("Minichefs")
            local Services, Amount = vRP.NumAction()
			if Many > 0 or Amount > 0 then
				for Passports,Sources in pairs(Table) do
					local Identity = vRP.Identity(Passports)

					if Identity then
						String = String.." "..Passports.." | "..Identity["name"].." "..Identity["name2"].."<br>"
					end
				end

				TriggerClientEvent("Notify",source,"sucesso","Minichefs: <b>"..Many.."</b><br><br>"..String,5000)
			else
				TriggerClientEvent("Notify",source,"sucesso","Não existem funcionarios em serviço")
			end
		end
	end
end)
-- -------------------------
-- ---- Tokyocafe
-- -------------------------
RegisterCommand("tokyostatus",function(source) 
	local Passport = vRP.Passport(source)
	
	if Passport then
		if vRP.HasGroup(Passport,"Tokyocafe") or vRP.HasGroup(Passport,"Admin",3) or vRP.HasGroup(Passport,"RespRestaurante") then
			local String = ""
			local Table, Many = vRP.NumPermission("Tokyocafe")
            local Services, Amount = vRP.NumAction()
			if Many > 0 or Amount > 0 then
				for Passports,Sources in pairs(Table) do
					local Identity = vRP.Identity(Passports)

					if Identity then
						String = String.." "..Passports.." | "..Identity["name"].." "..Identity["name2"].."<br>"
					end
				end

				TriggerClientEvent("Notify",source,"sucesso","Tokyocafe: <b>"..Many.."</b><br><br>"..String,5000)
			else
				TriggerClientEvent("Notify",source,"sucesso","Não existem funcionarios em serviço")
			end
		end
	end
end)

-------------------------
---- Blessed's
-------------------------

RegisterCommand("blessedsstatus",function(source) 
	local Passport = vRP.Passport(source)
	
	if Passport then
		if vRP.HasGroup(Passport,"Blesseds") or vRP.HasGroup(Passport,"Admin",3) or vRP.HasGroup(Passport,"RespRestaurante") then
			local String = ""
			local Table, Many = vRP.NumPermission("Blesseds")
            local Services, Amount = vRP.NumAction()
			if Many > 0 or Amount > 0 then
				for Passports,Sources in pairs(Table) do
					local Identity = vRP.Identity(Passports)

					if Identity then
						String = String.." "..Passports.." | "..Identity["name"].." "..Identity["name2"].."<br>"
					end
				end

				TriggerClientEvent("Notify",source,"sucesso","Blesseds: <b>"..Many.."</b><br><br>"..String,5000)
			else
				TriggerClientEvent("Notify",source,"sucesso","Não existem funcionarios em serviço")
			end
		end
	end
end)


-------------------------
---- Bahamas
-------------------------

RegisterCommand("bahamasstatus",function(source) 
	local Passport = vRP.Passport(source)
	
	if Passport then
		if vRP.HasGroup(Passport,"Bahamas") or vRP.HasGroup(Passport,"Admin",3) or vRP.HasGroup(Passport,"RespRestaurante") then
			local String = ""
			local Table, Many = vRP.NumPermission("Bahamas")
            local Services, Amount = vRP.NumAction()
			if Many > 0 or Amount > 0 then
				for Passports,Sources in pairs(Table) do
					local Identity = vRP.Identity(Passports)

					if Identity then
						String = String.." "..Passports.." | "..Identity["name"].." "..Identity["name2"].."<br>"
					end
				end

				TriggerClientEvent("Notify",source,"sucesso","Bahamas: <b>"..Many.."</b><br><br>"..String,5000)
			else
				TriggerClientEvent("Notify",source,"sucesso","Não existem funcionarios em serviço")
			end
		end
	end
end)

-------------------------
---- Yummy
-------------------------

RegisterCommand("yummystatus",function(source) 
	local Passport = vRP.Passport(source)
	
	if Passport then
		if vRP.HasGroup(Passport,"Yummy") or vRP.HasGroup(Passport,"Admin",3) or vRP.HasGroup(Passport,"RespRestaurante") then
			local String = ""
			local Table, Many = vRP.NumPermission("Yummy")
            local Services, Amount = vRP.NumAction()
			if Many > 0 or Amount > 0 then
				for Passports,Sources in pairs(Table) do
					local Identity = vRP.Identity(Passports)

					if Identity then
						String = String.." "..Passports.." | "..Identity["name"].." "..Identity["name2"].."<br>"
					end
				end

				TriggerClientEvent("Notify",source,"sucesso","Yummy: <b>"..Many.."</b><br><br>"..String,5000)
			else
				TriggerClientEvent("Notify",source,"sucesso","Não existem funcionarios em serviço")
			end
		end
	end
end)


-------------------------
---- Coffeeshop
-------------------------
RegisterCommand("coffeestatus",function(source) 
	local Passport = vRP.Passport(source)
	
	if Passport then
		if vRP.HasGroup(Passport,"Coffeeshop") or vRP.HasGroup(Passport,"Admin",3) or vRP.HasGroup(Passport,"RespRestaurante") then
			local String = ""
			local Table, Many = vRP.NumPermission("Coffeeshop")
            local Services, Amount = vRP.NumAction()
			if Many > 0 or Amount > 0 then
				for Passports,Sources in pairs(Table) do
					local Identity = vRP.Identity(Passports)

					if Identity then
						String = String.." "..Passports.." | "..Identity["name"].." "..Identity["name2"].."<br>"
					end
				end

				TriggerClientEvent("Notify",source,"sucesso","Coffeeshop: <b>"..Many.."</b><br><br>"..String,5000)
			else
				TriggerClientEvent("Notify",source,"sucesso","Não existem funcionarios em serviço")
			end
		end
	end
end)

-------------------------
---- Hookies
-------------------------
RegisterCommand("hookiesstatus",function(source) 
	local Passport = vRP.Passport(source)
	
	if Passport then
		if vRP.HasGroup(Passport,"Hookies") or vRP.HasGroup(Passport,"Admin",3) or vRP.HasGroup(Passport,"RespRestaurante") then
			local String = ""
			local Table, Many = vRP.NumPermission("Hookies")
            local Services, Amount = vRP.NumAction()
			if Many > 0 or Amount > 0 then
				for Passports,Sources in pairs(Table) do
					local Identity = vRP.Identity(Passports)

					if Identity then
						String = String.." "..Passports.." | "..Identity["name"].." "..Identity["name2"].."<br>"
					end
				end

				TriggerClientEvent("Notify",source,"sucesso","Hookies: <b>"..Many.."</b><br><br>"..String,5000)
			else
				TriggerClientEvent("Notify",source,"sucesso","Não existem funcionarios em serviço")
			end
		end
	end
end)
-------------------------
---- Paradise
-------------------------
RegisterCommand("paradisestatus",function(source) 
	local Passport = vRP.Passport(source)
	
	if Passport then
		if vRP.HasGroup(Passport,"Paradise") or vRP.HasGroup(Passport,"Admin",3) or vRP.HasGroup(Passport,"RespRestaurante") then
			local String = ""
			local Table, Many = vRP.NumPermission("Paradise")
            local Services, Amount = vRP.NumAction()
			if Many > 0 or Amount > 0 then
				for Passports,Sources in pairs(Table) do
					local Identity = vRP.Identity(Passports)

					if Identity then
						String = String.." "..Passports.." | "..Identity["name"].." "..Identity["name2"].."<br>"
					end
				end

				TriggerClientEvent("Notify",source,"sucesso","Paradise: <b>"..Many.."</b><br><br>"..String,5000)
			else
				TriggerClientEvent("Notify",source,"sucesso","Não existem funcionarios em serviço")
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- HPS 
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("hps",function(source) 
	local Passport = vRP.Passport(source)
	
	if Passport then
		if vRP.HasPermission(Passport,"Paramedic01",3) or vRP.HasPermission(Passport,"Admin",4) then
			local String = ""
			local Table, Many = vRP.NumPermission("Paramedic01")

			if Many > 0 then
				for Passports,Source in pairs(Table) do
					local Identity = vRP.Identity(Passports)

					if Identity then
						String = String.." "..Passports.." | "..Identity["name"].." "..Identity["name2"]
					end
				end

				TriggerClientEvent("Notify",source,"sucesso","Paramedicos:"..Many.."<br><br>"..String,5000)
			else
				TriggerClientEvent("Notify",source,"sucesso","Não existem paramedicos em serviço")
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- HPN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("hpn",function(source) 
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasPermission(Passport,"Paramedic02",3) or vRP.HasPermission(Passport,"Admin",4) then
			local String = ""
			local Table, Many = vRP.NumPermission("Paramedic02")

			if Many > 0 then
				for Passports,Source in pairs(Table) do
					local Identity = vRP.Identity(Passports)

					if Identity then
						String = String.." "..Passports.." | "..Identity["name"].." "..Identity["name2"]
					end
				end

				TriggerClientEvent("Notify",source,"sucesso","Paramedicos:"..Many.."<br><br>"..String,5000)
			else
				TriggerClientEvent("Notify",source,"sucesso","Não existem paramedicos em serviço")
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BOMBEIROS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("cb",function(source) 
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasPermission(Passport,"Bombeiro",3) or vRP.HasPermission(Passport,"Admin",3) then
			local String = ""
			local Table, Many = vRP.NumPermission("Bombeiro")

			if Many > 0 then
				for Passports,Source in pairs(Table) do
					local Identity = vRP.Identity(Passports)

					if Identity then
						String = String.." "..Passports.." | "..Identity["name"].." "..Identity["name2"]
					end
				end

				TriggerClientEvent("Notify",source,"sucesso","Bombeiros:"..Many.."<br><br>"..String,5000)
			else
				TriggerClientEvent("Notify",source,"sucesso","Não existem bombeiros em serviço")
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TROFEU
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("trofeu", function(source)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.TakeItem(Passport,"racetrophy",5,true) then
			local Amount = math.random(2,5)
			vRP._GenerateItem(Passport,"races",Amount,true)
			TriggerClientEvent("Notify",source,"important","Você conseguiu <b>"..Amount.."x</b> tickets de corrida.")
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TACKLE:UPDATE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("tackle:Update")
AddEventHandler("tackle:Update",function(sourcePlayer)
	TriggerClientEvent("tackle:Player",sourcePlayer)
end)

----------------------------------
-- FiveguardTempBypass  --> AQUI VOCÊ ATIVA AS PERMISSÕES TEMPORÁRIAS
----------------------------------
RegisterNetEvent("ban10/10")
AddEventHandler("ban10/10", function()
	local source = source
	exports["tables"]:SetTempPermission(source, "Client", "BypassInvisible", true)
	exports["tables"]:SetTempPermission(source, "Client", "BypassFreecam", true)
	exports["tables"]:SetTempPermission(source, "Client", "BypassSpectate", true)
	exports["tables"]:SetTempPermission(source, "Client", "BypassGodMode", true)
	exports["tables"]:SetTempPermission(source, "Client", "BypassInfStamina", true)
	exports["tables"]:SetTempPermission(source, "Client", "BypassNoclip", true)
	exports["tables"]:SetTempPermission(source, "Client", "BypassSpeedHack", true)
	exports["tables"]:SetTempPermission(source, "Client", "BypassTeleport", true)
	exports["tables"]:SetTempPermission(source, "Client", "BypassInfAmmo", true)
	exports["tables"]:SetTempPermission(source, "Client", "BypassVehicleFixAndGodMode", true)
end)

----------------------------------
-- RemoveFiveguardTempBypass  --> AQUI VOCÊ REVOGA AS PERMISSÕES TEMPORÁRIAS
----------------------------------
RegisterNetEvent("unban10/10")
AddEventHandler("unban10/10", function()
	local source = source
	exports["tables"]:SetTempPermission(source, "Client", "BypassInvisible", false)
	exports["tables"]:SetTempPermission(source, "Client", "BypassFreecam", false)
	exports["tables"]:SetTempPermission(source, "Client", "BypassSpectate", false)
	exports["tables"]:SetTempPermission(source, "Client", "BypassGodMode", false)
	exports["tables"]:SetTempPermission(source, "Client", "BypassInfStamina", false)
	exports["tables"]:SetTempPermission(source, "Client", "BypassNoclip", false)
	exports["tables"]:SetTempPermission(source, "Client", "BypassSpeedHack", false)
	exports["tables"]:SetTempPermission(source, "Client", "BypassTeleport", false)
	exports["tables"]:SetTempPermission(source, "Client", "BypassInfAmmo", false)
	exports["tables"]:SetTempPermission(source, "Client", "BypassVehicleFixAndGodMode", false)
end)
-------------------------------------------------------------------------------------------------
--SMOKE------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------

local defaultSmokeScale = 3.0

function GetPlayersInArea(coords, radius)
	local playersInArea = {}
	local players = GetPlayers()

	for _, playerId in ipairs(players) do
		local playerPed = GetPlayerPed(playerId)
		if playerPed then
			local playerCoords = GetEntityCoords(playerPed)
			local distance = #(coords - playerCoords)

			if distance <= radius then
				table.insert(playersInArea, playerId)
			end
		end
	end

	return playersInArea
end

AddEventHandler('explosionEvent', function(source, ev)
	if ev.explosionType == 20 then 
		local x, y, z = ev.posX, ev.posY, ev.posZ
		local coords = vector3(x, y, z)
		local radius = 150.0 

		local playersNearby = GetPlayersInArea(coords, radius)

		for _, playerId in ipairs(playersNearby) do
			TriggerClientEvent("createSmokeEffectForAll", playerId, x, y, z, defaultSmokeScale)
		end
	end
end)


RegisterNetEvent("megaphone:toggle")
AddEventHandler("megaphone:toggle", function(active)
    local src = source
    local Passport = vRP.Passport(src)
    if not Passport then return end
    if not vRP.HasGroup(Passport, "Police") then
        TriggerClientEvent("megaphone:denied", src)
        return
    end
    TriggerClientEvent("megaphone:sync", -1, src, active)
end)
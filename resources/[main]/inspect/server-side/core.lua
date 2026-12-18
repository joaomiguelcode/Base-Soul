-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPC = Tunnel.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Soul = {}
Tunnel.bindInterface("inspect",Soul)
vCLIENT = Tunnel.getInterface("inspect")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local openPlayer = {}
local openSource = {}
local openAdmin = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- WEBHOOK
-----------------------------------------------------------------------------------------------------------------------------------------
function SendWebhookMessage(webhook,message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({content = message}), { ['Content-Type'] = 'application/json' })
	end
end

local saquear = "https://discord.com/api/webhooks/1441400882267820062/6lsvfx8XDDYWsCA3yjJAUgJknBGsEQqUy_bLdBMRlYooQHBxfCkTuJwVlPDoNJF4WQpD"
-----------------------------------------------------------------------------------------------------------------------------------------
-- INV
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("revistaradm",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		local OtherPassport = parseInt(Message[1])
		if vRP.HasGroup(Passport,"Admin",3) or vRP.HasGroup(Passport,"Clevel") and OtherPassport > 0 then
			local OtherSource = vRP.Source(OtherPassport)
			if OtherSource then
				openSource[Passport] = OtherSource
				openPlayer[Passport] = OtherPassport
                openAdmin[Passport] = true


				TriggerClientEvent("player:Commands",OtherPassport,true)
				TriggerClientEvent("inventory:Close",OtherPassport)
				TriggerClientEvent("inspect:Open",source)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- POLICE:RUNINSPECT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("police:runInspect")
AddEventHandler("police:runInspect",function(Entity)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and vRP.GetHealth(source) > 100 then
		openSource[Passport] = Entity[1]
		openPlayer[Passport] = vRP.Passport(Entity[1])

		local ClosestPed = vRPC.ClosestPed(source,2)

		if vRP.HasService(Passport,"Police") then
			if ClosestPed == Entity[1] then
                if Player(source).state.inLateGame then return end 
                if Player(Entity[1]).state.inLateGame then return end 
				TriggerClientEvent("player:playerCarry",Entity[1],source,"handcuff")
				TriggerClientEvent("player:Commands",Entity[1],true)
				TriggerClientEvent("inventory:Close",Entity[1])
				TriggerClientEvent("inspect:Open",source)
			else
				TriggerClientEvent("Notify",source,"negado","Parece que a pessoa que foi solicitada a revista não está por perto.")
			end
		else

            if not checkLocation(source) and vRP.GetHealth(ClosestPed) <= 101 then
                TriggerClientEvent("Notify",source,"negado","Não e permitido revistar nessa area.")
                return
            end
            
            if vRP.GetHealth(ClosestPed) <= 101 then
                if Player(source).state.inLateGame then return end 
                if Player(Entity[1]).state.inLateGame then return end 
                TriggerClientEvent("player:playerCarry",Entity[1],source,"handcuff")
                TriggerClientEvent("player:Commands",Entity[1],true)
                TriggerClientEvent("inventory:Close",Entity[1])
                TriggerClientEvent("inspect:Open",source)
            else
                if Player(Entity[1])["state"]["Handcuff"] or vRP.Request(Entity[1],"Você aceita ser revistado?") then    
                    if ClosestPed == Entity[1] then
                        if Player(source).state.inLateGame then return end 
                        if Player(Entity[1]).state.inLateGame then return end 
                        TriggerClientEvent("player:playerCarry",Entity[1],source,"handcuff")
                        TriggerClientEvent("player:Commands",Entity[1],true)
                        TriggerClientEvent("inventory:Close",Entity[1])
                        TriggerClientEvent("inspect:Open",source)
                    else
                        TriggerClientEvent("Notify",source,"negado","Parece que a pessoa que foi solicitada a revista não está por perto.")
                    end
                else
                    TriggerClientEvent("Notify",source,"important","A pessoa recusou a revista.")
                end
            end
		end
	end
end)

local locInspect = {
    ["Policia"] = { ['x'] = -781.63, ['y'] = 7148.47, ['z'] = 80.91, ['distance'] = 50.0 },
    ["Ilha"] = { ['x'] = -1208.82, ['y'] = 7486.69, ['z'] = 56.7, ['distance'] = 1314.0 },
}

function checkLocation(source)
    local loc = getPosition(source)

    for _,v in pairs(locInspect) do
        if #(loc - vec3(v.x,v.y,v.z)) <= v.distance then
            return true
        end
    end

    if GetResourceState('battle_modules') == 'started' then
        local ok = exports['battle_modules']:checkLocation(loc)
        if ok then
            return true
        end
    end
    return false
end

function getPosition(source)
    local tD = function(n) return math.ceil(n * 100) / 100 end
    local x,y,z = table.unpack(GetEntityCoords(GetPlayerPed(source)))
    return vec3(tD(x),tD(y),tD(z))
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- REQUEST
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.InventoryInspect()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and openPlayer[Passport] then
		local myInventory = {}
		local inventory = vRP.Inventory(Passport)
		for k,v in pairs(inventory) do
			v["amount"] = parseInt(v["amount"])
			v["name"] = itemName(v["item"])
			v["peso"] = itemWeight(v["item"])
			v["index"] = itemIndex(v["item"])
			v["max"] = itemMaxAmount(v["item"])
			v["economy"] = parseFormat(itemEconomy(v["item"]))
			v["desc"] = itemDescription(v["item"])
			v["key"] = v["item"]
			v["slot"] = k

            v["durabilityPercent"] = getDurability(v["item"])

			myInventory[k] = v
		end

		return myInventory,vRP.InventoryWeight(Passport),vRP.GetWeight(Passport)
	end
end

function Soul.RequestInspect()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and openPlayer[Passport] then
		local otherInventory = {}
		local inventory = vRP.Inventory(openPlayer[Passport])
		for k,v in pairs(inventory) do
			v["amount"] = parseInt(v["amount"])
			v["name"] = itemName(v["item"])
			v["peso"] = itemWeight(v["item"])
			v["index"] = itemIndex(v["item"])
			v["max"] = itemMaxAmount(v["item"])
			v["economy"] = parseFormat(itemEconomy(v["item"]))
			v["desc"] = itemDescription(v["item"])
			v["key"] = v["item"]
			v["slot"] = k

            v["durabilityPercent"] = getDurability(v["item"])

			otherInventory[k] = v
		end

		return otherInventory,vRP.InventoryWeight(openPlayer[Passport]),vRP.GetWeight(openPlayer[Passport])
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- RESET
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Reset()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if openSource[Passport] then
			TriggerClientEvent("player:Commands",openSource[Passport],false)
            if not openAdmin[Passport] then
			    TriggerClientEvent("player:playerCarry",openSource[Passport],source)
            end
            openAdmin[Passport] = nil
			openSource[Passport] = nil
		end

		if openPlayer[Passport] then
			openPlayer[Passport] = nil
		end
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- STORE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Store(Item, Slot, Amount, Target)
    local source = source
    local Passport = vRP.Passport(source)

    if not Passport then
        return
    end

    local targetSource = openSource[Passport]
    local targetPassport = openPlayer[Passport]

    if not targetSource or not targetPassport then
        return
    end

    local Ped = GetPlayerPed(targetSource)
    if not DoesEntityExist(Ped) then
        return
    end

    if itemBlock(Item) or not sendItem(Item) then
        TriggerClientEvent("Notify", source, "negado", "Você não pode transferir este item!", 8000)
        TriggerClientEvent("inspect:Update", source, "Request")
        return
    end

    if vRP.MaxItens(targetPassport, Item, Amount) then
        TriggerClientEvent("Notify", source, "negado", "Limite atingido.", "important", 5000)
        TriggerClientEvent("inspect:Update", source, "Request")
        return
    end

    local weightToAdd = itemWeight(Item) * Amount
    if (vRP.InventoryWeight(targetPassport) + weightToAdd) > vRP.GetWeight(targetPassport) then
        TriggerClientEvent("Notify", source, "negado", "Mochila cheia.", "important", 5000)
        TriggerClientEvent("inspect:Update", source, "Request")
        return
    end

    if vRP.TakeItem(Passport, Item, Amount, true) then
        local Coords = GetEntityCoords(GetPlayerPed(source))
        local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)
        exports["vrp"]:Embed("saquear",
            "**ID:** " .. Passport ..
            "\n**ID 2:** " .. targetPassport ..
            "\n**Item:** " .. Item ..
            "\n**Quantidade:** " .. Amount ..
            "\n**CDS:** " .. CoordText ..
            os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S"),
        0xa3c846)

        vRP._GiveItem(targetPassport, Item, Amount, true, Target)
    end

    TriggerClientEvent("inspect:Update", source, "Request")
end


-----------------------------------------------------------------------------------------------------------------------------------------
-- TAKE
-----------------------------------------------------------------------------------------------------------------------------------------
local blockedItems = {
    ["dropskin"] = true,    
    ["dropspotify"] = true,
    ["dropcupom1"] = true,
    ["dropcupom2"] = true,
    ["dropcarrosemi"] = true,
    ["dropcarrocomum"] = true,
}

function Soul.Take(Item,Slot,Target,Amount)
    local source = source
    local Passport = vRP.Passport(source)
    if Passport then
        if openSource[Passport] then
            if DoesEntityExist(GetPlayerPed(openSource[Passport])) then
                
                if itemBlock(Item) or BlockDrops(Item) then
                    TriggerClientEvent("Notify", source, "negado", "Você não pode saquear este item!", 8000)
                    TriggerClientEvent("inspect:Update", source, "Request")
                    return
                end

                if not sendItem(Item) then
                    TriggerClientEvent("Notify", source, "negado", "Você não pode saquear este item!", 8000)
                    TriggerClientEvent("inspect:Update", source, "Request")
                    return
                end

                if vRP.MaxItens(Passport,Item,Amount) then
                    TriggerClientEvent("Notify",source,"negado","Limite atingido.",5000)
                    TriggerClientEvent("inspect:Update",source,"Request")
                    return
                end

                if (vRP.InventoryWeight(Passport) + (itemWeight(Item) * Amount)) <= vRP.GetWeight(Passport) then
                    if vRP.TakeItem(openPlayer[Passport],Item,Amount,true) then
                        SendWebhookMessage(saquear,"```prolog\nTIROU\n[ID]: "..Passport.."\n[ID 2]: "..openPlayer[Passport].."\n[ITEM]: "..Item.."\n[QUANTIDADE]: "..Amount..""..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
                        vRP._GiveItem(Passport,Item,Amount,true,Target)
                        TriggerClientEvent("inspect:Update",source,"Request")
                    end
                else
                    TriggerClientEvent("Notify",source,"negado","Mochila cheia.",5000)
                    TriggerClientEvent("inspect:Update",source,"Request")
                end
            end
        end
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- UPDATE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Update(Slot,Target,Amount)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if openSource[Passport] then
			local Ped = GetPlayerPed(openSource[Passport])
			if DoesEntityExist(Ped) then
				if vRP.UpdateInventory(openPlayer[Passport],Slot,Target,Amount) then
					TriggerClientEvent("inspect:Update",source,"Request")
				end
			end
		end
	end
end
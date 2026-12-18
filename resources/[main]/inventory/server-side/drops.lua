---------------------------------------------------------------------
-- DROP TABLE
---------------------------------------------------------------------
Drops = {}
Active = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Amounts = 0
---------------------------------------------------
-- THREAD DROP
---------------------------------------------------
CreateThread(function()
    while true do
        local currentTime = os.time()
        local expiredDrops = {}

        for Number, v in pairs(Drops) do
            if currentTime >= v[9] then
                table.insert(expiredDrops, Number)
                Drops[Number] = nil
            end
        end

        if #expiredDrops > 0 then
            TriggerClientEvent("inventory:dropRemoveBatch", -1, expiredDrops)
        end

        Wait(60000 * 2)
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- DROPS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Drops(Item,Slot,Amount,x,y,z)
    local source = source
    if source and not exports.admin:checkAndRegisterEventUsage(source, 'Drops') then
        return
    end

    local Passport = vRP.Passport(source)
    local Route = GetPlayerRoutingBucket(source)

    if Passport and not Active[Passport] and not Player(source)["state"]["Handcuff"] and not vRPC.InsideVehicle(source) then
        
        -- BLOQUEIO POR LISTA itemBlock
		if itemBlock(Item) then
			TriggerClientEvent("Notify", source, "negado", "Você não pode dropar este item!", 8000)
			TriggerClientEvent("inventory:Update", source, "Backpack")
			return
		end
        
        -- BLOQUEIO personalizado (função BlockDrops)
        if BlockDrops(Item) then
            TriggerClientEvent("Notify", source, "negado", "Você não pode dropar este item!", 8000)
            TriggerClientEvent("inventory:Update", source, "Backpack")
            return
        end
        
        -- BLOQUEIO de item danificado
        if vRP.CheckDamaged(Item) then
            TriggerClientEvent("inventory:Update", source, "Backpack")
            TriggerClientEvent("Notify", source, "negado", "Itens danificados devem ser jogados no lixo!", 8000)
            return
        end

        Active[Passport] = true

        if vRP.TakeItem(Passport,Item,Amount,false,Slot) then

            Amounts = Amounts + 1
            local Number = tostring(Amounts)

            Drops[Number] = {
                Item, Route, Amount, Number,
                itemWeight(Item),
                itemIndex(Item),
                itemName(Item),
                { mathLength(x), mathLength(y), mathLength(z) },
                os.time() + 60
            }

            Player(source)["state"]["Cancel"] = true
            Player(source)["state"]["Buttons"] = true

            if not vRPC.InsideVehicle(source) then
                vRPC._playAnim(source,false,{"pickup_object","pickup_low"},true)
                Active[Passport] = os.time() + 100

                SetTimeout(1000,function()
                    vRPC._Destroy(source)
                    vRPC._stopAnim(source,false)
                    Player(source)["state"]["Buttons"] = false
                    Player(source)["state"]["Cancel"] = false
                    Active[Passport] = nil
                end)
            else
                Player(source)["state"]["Buttons"] = false
                Player(source)["state"]["Cancel"] = false
            end

            TriggerClientEvent("inventory:DropsAdicionar",-1,Number,Drops[Number])
            TriggerClientEvent("inventory:Update",source,"Backpack")
            
            exports["vrp"]:Embed("drop-item",
                "**Passaporte:** " .. Passport ..
                "\n**Ação:** Dropou item" ..
                "\n**Item:** " .. itemName(Item) ..
                "\n**Quantidade:** " .. Amount ..
                "\n**Coordenadas:** " .. mathLength(x) .. ", " .. mathLength(y) .. ", " .. mathLength(z) ..
                "\n**Mundo:** " .. Route ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0x95a5a6)
        end

        Active[Passport] = nil
    else
        TriggerClientEvent("inventory:Update",source,"Backpack")
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- PICKUP
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Pickup(Number,Route,Target,Amount)
	local source = source
    if source and not exports.admin:checkAndRegisterEventUsage(source, 'Pickup') then
        return
    end

	local Amount = parseInt(Amount,true)
	local Passport = vRP.Passport(source)
	if Passport and not Active[Passport] and Drops and Drops[Number] and Drops[Number][9] > os.time() then
		Active[Passport] = true

		if (vRP.InventoryWeight(Passport) + itemWeight(Drops[Number][1]) * Amount) <= vRP.GetWeight(Passport) then
			if vRP.MaxItens(Passport,Drops[Number][1],Amount) then
				TriggerClientEvent("Notify",source,"important","Limite atingido.","Atenção",5000)
				TriggerClientEvent("inventory:Update",source,"Backpack")
				Active[Passport] = nil

				return false
			end

			if not Drops or not Drops[Number] or Drops[Number][3] < Amount then
				TriggerClientEvent("inventory:Update",source,"Backpack")
				Active[Passport] = nil

				return false
			end

			local Inv = vRP.Inventory(Passport)
			if Inv[Target] then
				if Inv[Target]["item"] == Drops[Number][1] then
					vRP._GiveItem(Passport,Drops[Number][1],Amount,false,tonumber(Target))
				end
			else
				vRP._GiveItem(Passport,Drops[Number][1],Amount,false,tonumber(Target))
			end

			local itemName = itemName(Drops[Number][1])
			local dropCoords = Drops[Number][8]

			Drops[Number][3] = Drops[Number][3] - Amount
			if Drops[Number][3] <= 0 then
				TriggerClientEvent("inventory:DropsRemover",-1,Number)
				Drops[Number] = nil
			else
				TriggerClientEvent("inventory:DropsAtualizar",-1,Number,Drops[Number][3])
			end

			Player(source)["state"]["Cancel"] = true
			Player(source)["state"]["Buttons"] = true

			if not vRPC.InsideVehicle(source) then
				vRPC._playAnim(source,false,{"pickup_object","pickup_low"},true)
				Active[Passport] = os.time() + 100

				SetTimeout(1000,function()
					vRPC._Destroy(source)
					vRPC._stopAnim(source,false)
					Player(source)["state"]["Buttons"] = false
					Player(source)["state"]["Cancel"] = false
					Active[Passport] = nil
				end)
			else
				Player(source)["state"]["Buttons"] = false
				Player(source)["state"]["Cancel"] = false
			end

			TriggerClientEvent("inventory:Update",source,"Backpack")
            
            exports["vrp"]:Embed("item-pickup",
                "**Passaporte:** " .. Passport ..
                "\n**Ação:** Pegou item do chão" ..
                "\n**Item:** " .. itemName ..
                "\n**Quantidade:** " .. Amount ..
                "\n**Coordenadas:** " .. dropCoords[1] .. ", " .. dropCoords[2] .. ", " .. dropCoords[3] ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0x95a5a6)
		else
			TriggerClientEvent("inventory:Update",source,"Backpack")
			TriggerClientEvent("Notify",source,"negado","Mochila cheia.","important",30000)
		end

		Active[Passport] = nil
	else
		TriggerClientEvent("inventory:Update",source,"Backpack")
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DROPSERVER
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.DropServer(Coords,Item,Amount)
    local source = source
    if source and not exports.admin:checkAndRegisterEventUsage(source, 'DropServer') then
        return
    end

	Amounts = Amounts + 1
	
	local Number = tostring(Amounts)

	Drops[Number] = { Item, "0", Amount, Number, itemWeight(Item), itemIndex(Item), itemName(Item), { Coords["x"],Coords["y"],Coords["z"] }, os.time() + 60 }

	TriggerClientEvent("inventory:DropsAdicionar",-1,Number,Drops[Number])
end

---------------------------------------------------------------------
-- CRIAR DROP PARA OUTROS SCRIPTS (FORMATO TOTALMENTE CORRETO)
---------------------------------------------------------------------
function Soul.CreateDrop(item, amount, x, y, z)
    local source = source

    if source and not exports.admin:checkAndRegisterEventUsage(source, 'CreateDrop') then
        return
    end

    local Number = tostring(math.random(100000,999999))
    local Route = 0 -- drop global (igual Soul.DropServer usa)

    Drops[Number] = {
        item,
        Route,
        amount,
        Number,
        itemWeight(item),
        itemIndex(item),
        itemName(item),
        { x, y, z },
        os.time() + 60
    }

    TriggerClientEvent("inventory:DropsAdicionar", -1, Number, Drops[Number])
    
    local Passport = vRP.Passport(source)
    if Passport then
        exports["vrp"]:Embed("item-create-drop",
            "**Passaporte:** " .. Passport ..
            "\n**Ação:** Drop criado por script externo" ..
            "\n**Item:** " .. itemName(item) ..
            "\n**Quantidade:** " .. amount ..
            "\n**Coordenadas:** " .. x .. ", " .. y .. ", " .. z ..
            "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
        0x95a5a6)
    end
end

function externalCreateDrop(source, item, amount, x, y, z)
    local source = source

    if source and not exports.admin:checkAndRegisterEventUsage(source, 'CreateDrop') then
        return
    end

    local Number = tostring(math.random(100000,999999))
    local Route = 0 -- drop global (igual Soul.DropServer usa)

    Drops[Number] = {
        item,
        Route,
        amount,
        Number,
        itemWeight(item),
        itemIndex(item),
        itemName(item),
        { x, y, z },
        os.time() + 60
    }

    TriggerClientEvent("inventory:DropsAdicionar", -1, Number, Drops[Number])
    
    local Passport = vRP.Passport(source)
    if Passport then
        exports["vrp"]:Embed("drop-item",
            "**Passaporte:** " .. Passport ..
            "\n**Ação:** Drop criado via evento externo" ..
            "\n**Item:** " .. itemName(item) ..
            "\n**Quantidade:** " .. amount ..
            "\n**Coordenadas:** " .. x .. ", " .. y .. ", " .. z ..
            "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
        0x95a5a6)
    end
end

RegisterNetEvent("inventory:CreateDrop")
AddEventHandler("inventory:CreateDrop", function(source, item, amount, x, y, z)
    externalCreateDrop(source, item, amount, x, y, z)
end)
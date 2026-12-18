---@diagnostic disable: undefined-global

local srvData = {}
local srvDataPending = {}
local SRVDATA_WAIT_TIMEOUT_MS = 2000
local MAX_PER_TICK = 10

function vRP.ConsultItem(Passport,Item,Amount)
    if vRP.Source(Passport) then
        local Consult = vRP.InventoryItemAmount(Passport,Item)
        if Amount > Consult[1] then
            return false
        elseif vRP.CheckDamaged(Consult[2]) then
            return false
        end
    end
    return true
end

function vRP.GetWeight(Passport)
    local Source = vRP.Source(Passport)
    local Datatable = vRP.Datatable(Passport)

    if Source and Datatable then
        if not Datatable["Weight"] then
            Datatable["Weight"] = 30
        end
        return Datatable["Weight"]
    end

    return 0
end

function vRP.SetWeight(Passport,Amount)
    local Source = vRP.Source(Passport)
    local Datatable = vRP.Datatable(Passport)
    if Source and Datatable then
        Datatable["Weight"] = Amount
    end
end

function vRP.RemoveWeight(Passport,Amount)
    local Source = vRP.Source(Passport)
    local Datatable = vRP.Datatable(Passport)
    if Source and Datatable then
        if not Datatable["Weight"] then
            Datatable["Weight"] = BackpackWeightDefault
        end
        Datatable["Weight"] = Datatable["Weight"] - Amount
    end
end

function vRP.SwapSlot(Passport,Slot,Target)
    local source = vRP.Source(Passport)
    local Inventory = vRP.Inventory(Passport)
    Slot = tostring(Slot)
    Target = tostring(Target)
    if source and Inventory then
        Inventory[Target], Inventory[Slot] = Inventory[Slot], Inventory[Target]
        if parseInt(Target) <= 5 then
            if parseInt(Slot) > 5 then
                if "Armamento" == itemType(Inventory[Target]["item"]) then
                    TriggerClientEvent("inventory:RemoveWeapon",source,Inventory[Target]["item"])
                end
                if "Armamento" == itemType(Inventory[Slot]["item"]) then
                    TriggerClientEvent("inventory:CreateWeapon",source,Inventory[Slot]["item"])
                end
            end
        elseif parseInt(Slot) <= 5 and parseInt(Target) > 5 and "Armamento" == itemType(Inventory[Slot]["item"]) then
            TriggerClientEvent("inventory:RemoveWeapon",source,Inventory[Slot]["item"])
            if "Armamento" == itemType(Inventory[Target]["item"]) then
                TriggerClientEvent("inventory:CreateWeapon",source,Inventory[Target]["item"])
            end
        end
    end
end

function vRP.InventoryWeight(Passport)
    local Weight = 0
    local source = vRP.Source(Passport)
    if source then
        local Inventory = vRP.Inventory(Passport)
        for k,v in pairs(Inventory) do
            Weight = Weight + itemWeight(v["item"]) * v["amount"]
        end
    end
    return Weight
end
vRP.getInventoryWeight = vRP.InventoryWeight
vRP.getItemWeight = itemWeight

function vRP.CheckDamaged(Item)
    if itemDurability(Item) and splitString(Item, "-")[2] and parseInt((86400 * itemDurability(Item) - parseInt(os.time() - splitString(Item, "-")[2])) / (86400 * itemDurability(Item)) * 100) <= 1 then
        return true
    end
    return false
end

function vRP.ChestWeight(items)
    local weight = 0
    for k, v in pairs(items) do
        weight = weight + (itemWeight(v["item"]) * v["amount"])
    end
    return weight
end

function vRP.InventoryItemAmount(Passport, Item)
    if vRP.Source(Passport) then
        if vRP.CheckDamaged(Item) then
            return { 0,"" }
        end
        local Inventory = vRP.Inventory(Passport)
        for k, v in pairs(Inventory) do
            if splitString(Item, "-")[1] == splitString(v["item"], "-")[1] then
                return { v["amount"], v["item"] }
            end
        end
    end
    
    return { 0,"" }
end

function vRP.InventoryFull(Passport, Item)
    if vRP.Source(Passport) then
        local Inventory = vRP.Inventory(Passport)
        for k,v in pairs(Inventory) do
            if v["item"] == Item then
                return true
            end
        end
    end
    return false
end

function vRP.ItemAmount(Passport,Item)
    if vRP.Source(Passport) then
        if vRP.CheckDamaged(Item) then
            return 0
        end
        local Inventory = vRP.Inventory(Passport)
        for k,v in pairs(Inventory) do
            if splitString(v["item"], "-")[1] == splitString(Item, "-")[1] then
                return v["amount"]
            end
        end
    end
    return 0
end

function vRP.GiveItem(Passport,Item,Amount,Notify,Slot,metadatas)
    local source = vRP.Source(Passport)
    if source and parseInt(Amount) > 0 then
        TriggerClientEvent("inventory:Update",source,"Backpack")
        local Inventory = vRP.Inventory(Passport)
        if metadatas and type(metadatas) == 'table' and Amount > 1 then
            local add_amount = Amount
            repeat
                add_amount = add_amount - 1
                vRP.GiveItem(Passport,Item,1,nil,nil,metadatas)
            until add_amount == 0
        else
            if not Slot then
                local newSlot = 0
                repeat
                    newSlot = newSlot + 1
                until Inventory[tostring(newSlot)] == nil or Inventory[tostring(newSlot)] and Inventory[tostring(newSlot)]["item"] == Item and not Inventory[tostring(newSlot)]["metadatas"]
                
                if tonumber(newSlot) > 50 then return end

                if not Inventory[tostring(newSlot)] then
                    Inventory[tostring(newSlot)] = { amount = parseInt(Amount), item = Item }
                    if parseInt(tostring(newSlot)) <= 5 and "Armamento" == itemType(Item) then
                        TriggerClientEvent("inventory:CreateWeapon",source,Item)
                    end
                elseif Inventory[tostring(newSlot)] and Inventory[tostring(newSlot)]["item"] == Item then
                    Inventory[tostring(newSlot)]["amount"] = Inventory[tostring(newSlot)]["amount"] + parseInt(Amount)
                end
                if Notify and itemBody(Item) then
                    TriggerClientEvent("NotifyItens",source,{ "+",itemIndex(Item),parseFormat(Amount),itemName(Item) })
                end
            else
                if tonumber(Slot) > 50 then return end
                Slot = tostring(Slot)
                if Inventory[Slot] then
                    if Inventory[Slot]["metadatas"] then
                        return
                    end
                    if Inventory[Slot]["item"] == Item then
                        Inventory[Slot]["amount"] = Inventory[Slot]["amount"] + parseInt(Amount)
                    end
                else
                    Inventory[Slot] = { amount =  parseInt(Amount), item = Item }
                    if parseInt(Slot) <= 5 and "Armamento" == itemType(Item) then
                        TriggerClientEvent("inventory:CreateWeapon",source,Item)
                    end
                end
                if Notify and itemBody(Item) then
                    TriggerClientEvent("NotifyItens",source,{ "+", itemIndex(Item),parseFormat(Amount),itemName(Item) })
                end
            end
        end
    end
end

vRP.giveInventoryItem = vRP.GiveItem

function vRP.GenerateItem(Passport,Item,Amount,Notify,Slot,metadatas)
    local source = vRP.Source(Passport)
    if source and parseInt(Amount) > 0 then
        local Inventory = vRP.Inventory(Passport)
        if itemDurability(Item) then
            Item = Item .."-"..os.time()
        elseif itemCharges(Item) then
            Item = Item .."-"..itemCharges(Item)
        end
        if metadatas and type(metadatas) == 'table' and Amount > 1 then
            local add_amount = Amount
            repeat
                add_amount = add_amount - 1
                vRP.GenerateItem(Passport,Item,1,nil,nil,metadatas)
            until add_amount == 0
        else
            if not Slot then
                local newSlot = 0
                repeat
                    newSlot = newSlot + 1
                until Inventory[tostring(newSlot)] == nil or Inventory[tostring(newSlot)] and Inventory[tostring(newSlot)]["item"] == Item and not Inventory[tostring(newSlot)]["metadatas"]
                if tonumber(newSlot) > 50 then return end
                if not Inventory[tostring(newSlot)] then
                    Inventory[tostring(newSlot)] = { amount = parseInt(Amount), item = Item }
                    if parseInt(tostring(i)) <= 5 and "Armamento" == itemType(Item) then
                        TriggerClientEvent("inventory:CreateWeapon",source,Item)
                    end
                elseif Inventory[tostring(newSlot)] and Inventory[tostring(newSlot)]["item"] == Item then
                    Inventory[tostring(newSlot)]["amount"] = Inventory[tostring(newSlot)]["amount"] + parseInt(Amount)
                end
                if Notify and itemBody(Item) then
                    TriggerClientEvent("NotifyItens",source,{ "+",itemIndex(Item),parseFormat(Amount),itemName(Item) })
                end
            else
                if tonumber(Slot) > 50 then return end
                Slot = tostring(Slot)
                if Inventory[Slot] then
                    if Inventory[Slot]["metadatas"] then
                        return
                    end

                    if Inventory[Slot]["item"] == Item then
                        Inventory[Slot]["amount"] = Inventory[Slot]["amount"] + parseInt(Amount)
                    end
                else
                    Inventory[Slot] = { amount = parseInt(Amount), item = Item }
                    if parseInt(Slot) <= 5 and "Armamento" == itemType(Item) then
                        TriggerClientEvent("inventory:CreateWeapon",source,Item)
                    end
                end
                if Notify and itemBody(Item) then
                    TriggerClientEvent("NotifyItens",source,{ "+",itemIndex(Item),parseFormat(Amount),itemName(Item) })
                end
            end
        end
    end
end

function vRP.MaxItens(Passport,Item,Amount)
    if itemBody(Item) and vRP.Source(Passport) and itemMaxAmount(Item) then
        if vRP.HasService(Passport,"Restaurants") then
            if itemScape(Item) and vRP.ItemAmount(Passport,Item) + parseInt(Amount) > itemMaxAmount(Item) * 5 then
                return true
            end
        elseif vRP.ItemAmount(Passport,Item) + parseInt(Amount) > itemMaxAmount(Item) then
            return true
        end
    end
    return false
end

function vRP.TakeItem(Passport,Item,Amount,Notify,Slot)
    local source = vRP.Source(Passport)
    local take = false
    if source and parseInt(Amount) > 0 then
        local Inventory = vRP.Inventory(Passport)
        if not Slot then
            for k,v in pairs(Inventory) do
                if v["item"] == Item and parseInt(Amount) <= v["amount"] then
                    v["amount"] = v["amount"] - parseInt(Amount)
                    if v["amount"] <= 0 then
                        if "Armamento" == itemType(Item) or "Throwing" ~= itemType(Item) then
                            TriggerClientEvent("inventory:verifyWeapon",source,Item)
                        end
                        if parseInt(k) <= 5 then
                            TriggerClientEvent("inventory:RemoveWeapon",source,Item)
                        end
                        Inventory[k] = nil
                    end
                    if Notify and itemBody(Item) then
                        TriggerClientEvent("NotifyItens",source, { "-",itemIndex(Item),parseFormat(Amount),itemName(Item) })
                    end
                    take = true
                    break
                end
            end
        elseif Inventory[tostring(Slot)] and Inventory[tostring(Slot)]["item"] == Item and parseInt(Amount) <= Inventory[tostring(Slot)]["amount"] then
            Inventory[tostring(Slot)]["amount"] =  Inventory[tostring(Slot)]["amount"] - parseInt(Amount)
            if  Inventory[tostring(Slot)]["amount"] <= 0 then
                if "Armamento" == itemType(Item) or "Throwing" ~= itemType(Item) then
                    TriggerClientEvent("inventory:verifyWeapon",source,Item)
                end
                if parseInt(Slot) <= 5 then
                    TriggerClientEvent("inventory:RemoveWeapon",source,Item)
                end
                Inventory[tostring(Slot)] = nil
            end
            if Notify and itemBody(Item) then
                TriggerClientEvent("NotifyItens",source,{ "-",itemIndex(Item),parseFormat(Amount),itemName(Item) })
            end
            take = true
        end
    end
    return take
end

vRP.tryGetInventoryItem = vRP.TakeItem

function vRP.RemoveItem(Passport,Item,Amount,Notify)
    local source = vRP.Source(Passport)
    if source and parseInt(Amount) > 0 then
        local Inventory = vRP.Inventory(Passport)
        for k, v in pairs(Inventory) do
            if v["item"] == Item and parseInt(Amount) <= v["amount"] then
                v["amount"] = v["amount"] - parseInt(Amount)
                if v["amount"] <= 0 then
                    -- if "Armamento" == itemType(Item) or "Throwing" ~= itemType(Item) then
                    -- end
                    TriggerClientEvent("inventory:verifyWeapon",source,Item)
                    if parseInt(k) <= 5 then
                        TriggerClientEvent("inventory:RemoveWeapon",source,Item)
                    end
                    Inventory[k] = nil
                end
                if Notify and itemBody(Item) then
                    TriggerClientEvent("itensNotify",source,{ "removeu",itemIndex(Item),parseFormat(Amount),itemName(Item) })
                end
                break
            end
        end
    end
end

function vRP.GetSrvData(Key)
	if srvData[Key] ~= nil then
		return srvData[Key]["data"]
	end

	if srvDataPending[Key] then
		local deadline = GetGameTimer() + SRVDATA_WAIT_TIMEOUT_MS
		while srvDataPending[Key] and GetGameTimer() < deadline do
			Wait(1)
		end
		if srvData[Key] ~= nil then
			return srvData[Key]["data"]
		end
		if srvDataPending[Key] then
			srvDataPending[Key] = nil
		end
	end

	if srvData[Key] ~= nil then
		return srvData[Key]["data"]
	end

	srvDataPending[Key] = true
	local loadOk = pcall(function()
		local rows = vRP.Query("entitydata/GetData",{ dkey = Key })
		if parseInt(#rows) > 0 then
			local ok, decoded = pcall(json.decode, rows[1]["dvalue"])
			srvData[Key] = { data = (ok and type(decoded) == "table" and decoded) or {}, timer = 180 }
		else
			srvData[Key] = { data = {}, timer = 180 }
		end
	end)
	if not loadOk or not srvData[Key] then
		srvData[Key] = { data = {}, timer = 180 }
	end
	srvDataPending[Key] = nil

	return srvData[Key]["data"]
end

function vRP.SetSrvData(Key,Data)
	srvDataPending[Key] = nil
	srvData[Key] = { data = Data, timer = 180 }
end

function vRP.RemSrvData(Key)
	srvDataPending[Key] = nil
	srvData[Key] = { data = {}, timer = 180 }
end

CreateThread(function()
	while true do
        local count = 0

        for k,v in pairs(srvData) do
            if count >= MAX_PER_TICK then
                break
            end

            if v.timer > 0 then
                v.timer = v.timer - 1

                if v.timer <= 0 then
                    vRP.Query("entitydata/SetData",{ dkey = k, dvalue = json.encode(v.data) })
                    srvData[k] = nil
                    count = count + 1
                end
            end
        end

		Wait(60000)
	end
end)

RegisterServerEvent("SaveServer")
AddEventHandler("SaveServer",function(Silenced)
	for k,v in pairs(srvData) do
		if json.encode(v["data"]) == "[]" or json.encode(v["data"]) == "{}" then
			vRP.Query("entitydata/RemoveData",{ dkey = k })
		else
			vRP.Query("entitydata/SetData",{ dkey = k, dvalue = json.encode(v["data"]) })
		end
	end

	if not Silenced then
		print("Save no banco de dados terminou, ja pode reiniciar o servidor.")
	end
end)

AddEventHandler('txAdmin:events:serverShuttingDown', function(eventData)
	for k,v in pairs(srvData) do
		local data = json.encode(v["data"])
		if data == "[]" or data == "{}" then
            exports["oxmysql"]:execute("REPLACE INTO entitydata(dkey,dvalue) VALUES(?,?)", { k,data })
		end
	end
end)

function vRP.TakeChest(Passport,Data,Amount,Slot,Target)
    local source = vRP.Source(Passport)
    local Datatable = vRP.GetSrvData(Data)
    Slot = tostring(Slot)
    Target = tostring(Target)
    if source and parseInt(Amount) > 0 and Datatable[Slot] then
        local Inventory = vRP.Inventory(Passport)
        if vRP.MaxItens(Passport, Datatable[Slot]["item"], (parseInt(Amount))) then
            TriggerClientEvent("Notify",source,"important","Limite atingido.",3000)
            return false
        end
        if vRP.InventoryWeight(Passport) + itemWeight(Datatable[Slot]["item"]) * parseInt(Amount) <= vRP.GetWeight(Passport) then
            if Inventory[Target] then
                if Datatable[Slot] and Inventory[Target]["item"] == Datatable[Slot]["item"] and parseInt(Amount) <= Datatable[Slot]["amount"] then
                    Inventory[Target]["amount"] = Inventory[Target]["amount"] + parseInt(Amount)
                    Datatable[Slot]["amount"] = Datatable[Slot]["amount"] - parseInt(Amount)
                    if 0 >= Datatable[Slot]["amount"] then
                        Datatable[Slot] = nil
                    end
                    return true
                end
            elseif Datatable[Slot] and parseInt(Amount) <= Datatable[Slot]["amount"] then
                Inventory[Target] = { amount = parseInt(Amount), item = Datatable[Slot]["item"]}
                Datatable[Slot]["amount"] = Datatable[Slot]["amount"] - parseInt(Amount)
                if parseInt(Target) <= 5 and "Armamento" == itemType(Datatable[Slot]["item"]) then
                    TriggerClientEvent("inventory:CreateWeapon",source,Datatable[Slot]["item"])
                end
                if 0 >= Datatable[Slot]["amount"] then
                    Datatable[Slot] = nil
                end
                return true
            end
        end
    end
    return false
end

function vRP.StoreChest(Passport,Data,Amount,Weight,Slot,Target)
    local Inventory = vRP.Inventory(Passport)
    local Datatable = vRP.GetSrvData(Data)
    local source = vRP.Source(Passport)
    Slot = tostring(Slot)
    Target = tostring(Target)
    if source and parseInt(Amount) > 0 and Inventory[Slot] and Weight >= vRP.ChestWeight(Datatable) + itemWeight(Inventory[Slot]["item"]) * parseInt(Amount) then
        if Datatable[Target] then
            if Inventory[Slot] then
                if Inventory[Slot]["item"] ~= Datatable[Target]["item"] then
                    return false
                end
                if not (parseInt(Amount) <= Inventory[Slot]["amount"]) then
                    return false
                end
                Datatable[Target]["amount"] = Datatable[Target]["amount"] + parseInt(Amount)
                Inventory[Slot]["amount"] = Inventory[Slot]["amount"] - parseInt(Amount)
                if 0 >= Inventory[Slot]["amount"] then
                    if "Armamento" == itemType(Inventory[Slot]["item"]) or "Throwing" ~= itemType(Inventory[Slot]["item"]) then
                        TriggerClientEvent("inventory:verifyWeapon",source,Inventory[Slot]["item"])
                        if parseInt(Slot) <= 5 then
                            TriggerClientEvent("inventory:RemoveWeapon",source,Inventory[Slot]["item"])
                        end
                    end
                    Inventory[Slot] = nil
                end
                return true
            end
        elseif Inventory[Slot] and parseInt(Amount) <= Inventory[Slot]["amount"] then
            Datatable[Target] = { amount = parseInt(Amount), item = Inventory[Slot]["item"] }
            Inventory[Slot]["amount"] = Inventory[Slot]["amount"] - parseInt(Amount)
            if 0 >= Inventory[Slot]["amount"] then
                if "Armamento" == itemType(Inventory[Slot]["item"]) or "Throwing" ~= itemType(Inventory[Slot]["item"]) then
                    TriggerClientEvent("inventory:verifyWeapon",source,Inventory[Slot]["item"])
                    if parseInt(Slot) <= 5 then
                        TriggerClientEvent("inventory:RemoveWeapon",source,Inventory[Slot]["item"])
                    end
                end
                Inventory[Slot] = nil
            end
            return true
        end
    end
    return false
end

function vRP.UpdateChest(Passport,Data,Slot,Target,Amount)
    local Datatable = vRP.GetSrvData(Data)
    Slot = tostring(Slot)
    Target = tostring(Target)
    if vRP.Source(Passport) and parseInt(Amount) > 0 and Datatable[Slot] then
        if Datatable[Target] then
            if Datatable[Slot] then
                if Datatable[Slot]["item"] == Datatable[Target]["item"] then
                    if parseInt(Amount) <= Datatable[Slot]["amount"] then
                        Datatable[Slot]["amount"] = Datatable[Slot]["amount"] - parseInt(Amount)
                        if 0 >= Datatable[Slot]["amount"] then
                            Datatable[Slot] = nil
                        end
                        Datatable[Target]["amount"] = Datatable[Target]["amount"] + parseInt(Amount)
                    end
                else
                    Datatable[Target], Datatable[Slot] = Datatable[Slot], Datatable[Target]
                end
                return true
            end
        elseif Datatable[Slot] and parseInt(Amount) <= Datatable[Slot]["amount"] then
            Datatable[Slot]["amount"] = Datatable[Slot]["amount"] - parseInt(Amount)
            Datatable[Target] = { item = Datatable[Slot]["item"], amount = parseInt(Amount) }
            if 0 >= Datatable[Slot]["amount"] then
                Datatable[Slot] = nil
            end
            return true
        end
    end
    return false
end

function vRP.DirectChest(Chest,Slot,Amount)
    local Datatable = vRP.GetSrvData("Chest:"..Chest)
    if Datatable[Slot] then
        if "dollars" == Datatable[Slot]["item"] then
            Datatable[Slot]["amount"] = Datatable[Slot]["amount"] + parseInt(Amount)
        else
            Datatable[Slot] = { item = "dollars", amount = parseInt(Amount) }
        end
    else
        Datatable[Slot] = { item = "dollars", amount = parseInt(Amount) }
    end
end

function tvRP.UpdateInventory(Slot,Target,Amount)
    local source = source
    local Passport = vRP.Passport(source)
    if Passport and parseInt(Amount) > 0 then
        local Inventory = vRP.Inventory(Passport)
        Slot = tostring(Slot)
        Target = tostring(Target)
        if Inventory[Slot] then
            if Inventory[Target] then
                if Inventory[Slot]["item"] == Inventory[Target]["item"] and not Inventory[Slot]['metadatas']  and not Inventory[Target]['metadatas'] then
                    if parseInt(Amount) <= Inventory[Slot]["amount"] then
                        Inventory[Slot]["amount"] = Inventory[Slot]["amount"] - parseInt(Amount)
                        Inventory[Target]["amount"] = Inventory[Target]["amount"] + parseInt(Amount)
                        if Inventory[Slot]["amount"] <= 0 then
                            if parseInt(Slot) <= 5 and "Armamento" == itemType(Inventory[Slot]["item"]) then
                                TriggerClientEvent("inventory:RemoveWeapon",source,Inventory[Slot]["item"])
                            end
                            Inventory[Slot] = nil
                        end
                    end
                else
                    if Inventory[Slot]["item"] and Inventory[Target]["item"] then
                        if Inventory[Slot]["item"] == "dollars" and "suitcase" == splitString(Inventory[Target]["item"], "-")[1] then 
                            if vRP.TakeItem(Passport, "dollars", parseInt(Amount), false, Slot) then
                                if splitString(Inventory[Target]["item"], "-")[2] then
                                    Inventory[Target]["item"] = "suitcase-"..splitString(Inventory[Target]["item"], "-")[2] + parseInt(Amount)
                                    TriggerClientEvent("inventory:Update",source,"Backpack")
                                else
                                    Inventory[Target]["item"] = "suitcase-"..parseInt(Amount)
                                    TriggerClientEvent("inventory:Update",source,"Backpack")
                                end
                            end
                        elseif Inventory[Slot]["item"] == "repairkit0"..string.sub(Inventory[Slot]["item"],11,12) then
                            if vRP.CheckDamaged(Inventory[Target]["item"]) and 1 == Inventory[Target]["amount"] then
                                if Inventory[Slot]["item"] == "repairkit0"..string.sub(Inventory[Slot]["item"],11,12) then
                                    if itemRepair(Inventory[Target]["item"]) then
                                        if itemRepair(Inventory[Target]["item"]) == Inventory[Slot]["item"] then
                                            if vRP.TakeItem(Passport, Inventory[Slot]["item"], 1, false, Slot) then
                                                if math.random(100) <= 60 then
                                                    Inventory[Target]["item"] = splitString(Inventory[Target]["item"], "-")[1] .."-"..os.time()
                                                    TriggerClientEvent("Notify",source,"sucess","Reparado.",5000)
                                                else
                                                    TriggerClientEvent("Notify",source,"negado","Falhou.",5000)
                                                end
                                            end
                                        else
                                            TriggerClientEvent("Notify",source,"important","Seu item pode ser reparado com <b>"..itemName((itemRepair(Inventory[Target]["item"]))).."</b>.",5000)
                                        end
                                    end
                                end
                            end
                        else
                            Inventory[Target], Inventory[Slot] = Inventory[Slot], Inventory[Target]
                            if parseInt(Target) <= 5 then
                                if parseInt(Slot) > 5 then
                                    if "Armamento" == itemType(Inventory[Target]["item"]) then
                                        TriggerClientEvent("inventory:RemoveWeapon",source,Inventory[Target]["item"])
                                    end
                                    if "Armamento" == itemType(Inventory[Slot]["item"]) then
                                        TriggerClientEvent("inventory:CreateWeapon",source,Inventory[Slot]["item"])
                                    end
                                end
                            elseif parseInt(Slot) <= 5 and parseInt(Target) > 5 then
                                if "Armamento" == itemType(Inventory[Slot]["item"]) then
                                    TriggerClientEvent("inventory:RemoveWeapon",source,Inventory[Slot]["item"])
                                end
                                if "Armamento" == itemType(Inventory[Target]["item"]) then
                                    TriggerClientEvent("inventory:CreateWeapon",source,Inventory[Target]["item"])
                                end
                            end
                        end
                    end
                end
            elseif Inventory[Slot] and parseInt(Amount) <= Inventory[Slot]["amount"] then
                Inventory[Target] = { item = Inventory[Slot]["item"], amount = parseInt(Amount) }
                Inventory[Slot]["amount"] = Inventory[Slot]["amount"] - parseInt(Amount)
                if Inventory[Slot]["amount"] <= 0 then
                    if parseInt(Slot) <= 5 and parseInt(Target) > 5 and "Armamento" == itemType(Inventory[Slot]["item"]) then
                        TriggerClientEvent("inventory:RemoveWeapon",source,Inventory[Slot]["item"])
                    end
                    if parseInt(Target) <= 5 and parseInt(Slot) > 5 and "Armamento" == itemType(Inventory[Slot]["item"]) then
                        TriggerClientEvent("inventory:CreateWeapon",source,Inventory[Slot]["item"])
                    end
                    Inventory[Slot] = nil
                end
            end
        else
            TriggerClientEvent("inventory:Update",source,"Backpack")
        end
    end
end

AddEventHandler("onResourceStart",function(Resource)
    if "vrp" == Resource then
        Wait(3000)
    end
end)
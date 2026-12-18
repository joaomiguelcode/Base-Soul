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
Tunnel.bindInterface("chest",Soul)
vKEYBOARD = Tunnel.getInterface("keyboard")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Open = {}
local Cooldown = {}

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHESTITENS
-----------------------------------------------------------------------------------------------------------------------------------------
local ChestItens = {
	["suitcase"] = {
		["Slots"] = 20,
		["Weight"] = 0,
		["Block"] = false,
		["Itens"] = {
			["dollars"] = true
		}
	},
	["protectorcase"] = {
		["Slots"] = 20,
		["Weight"] = 0,
		["Block"] = false,
		["Itens"] = {
			["dollars"] = true
		}
	},
	["treasurebox"] = {
		["Slots"] = 20,
		["Weight"] = 50,
		["Block"] = false,
		["Itens"] = {}
	},
	["woodenbox"] = {
		["Slots"] = 25,
		["Weight"] = 250,
		["Block"] = false,
		["Itens"] = {
			["plastic"] = true,
			["techtrash"] = true,
			["explosives"] = true,
			["aluminum"] = true,
			["iron_pure"] = true,
			["fabric"] = true,
			["sheetmetal"] = true,
			["tarp"] = true,
			["tin_pure"] = true,
			["glass"] = true,
			["copper_pure"] = true,
			["pistolbody"] = true,
			["smgbody"] = true,
			["lead_pure"] = true,
			["gunpowder"] = true
		}
	}
}

-----------------------------------------------------------------------------------------------------------------------------------------
-- HELPER: ABRIR POR ID (id_permission)
-----------------------------------------------------------------------------------------------------------------------------------------
local function ChestHasIdPermission(idPermissionRaw, passport)
	if not idPermissionRaw or idPermissionRaw == "" then return false end
	local ok, arr = pcall(json.decode, idPermissionRaw)
	if ok and type(arr) == "table" then
		local ps = tostring(passport)
		for _, v in ipairs(arr) do
			if tostring(v) == ps then return true end
		end
		return false
	end
	local ps = tostring(passport)
	for s in string.gmatch(idPermissionRaw, "[^,]+") do
		if tostring(s):gsub("^%s+", ""):gsub("%s+$", "") == ps then return true end
	end
	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PERMISSIONS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Permissions(Name, Mode, Item, _, isLider)
    local source = source
    local Passport = vRP.Passport(source)
    if not Passport then
        return false
    end

    local hasCupulaAccess = vRP.HasGroup(Passport, "Cupula")

    if Mode == "Personal" then
        Open[Passport] = {
            Name = "Personal:" .. Passport,
            Weight = 50,
            Logs = false,
            Save = true,
            Slots = 50
        }
        return true
    end

    if Mode == "Public" then
        local Consult = vRP.Query("chests/GetChests", { Name = Name })

        if not Consult[1] then
            vRP._Query("chests/AddChests", { Name = Name })
            Consult = vRP.Query("chests/GetChests", { Name = Name })
        end

        local Slots = Consult[1]["Slots"] or 50
        local Weight = Consult[1]["Weight"] or 200

        if vRP.ChestPremium(Name) then
            Slots = Slots * 2
            Weight = Weight * 2
        end

        Open[Passport] = {
            Slots = Slots,
            Weight = Weight,
            NameLogs = Name,
            Name = "Chest:" .. Name,
            Logs = false,
            Permission = nil,
            Save = true
        }

        return true
    end

    if Mode == "Manager" or Mode == "lider" then
        local Consult = vRP.Query("chests/GetChests", { Name = Name })

        if not Consult[1] then
            vRP._Query("chests/AddChests", { Name = Name })
            Consult = vRP.Query("chests/GetChests", { Name = Name })
        end

        if not Consult[1]["Permission"] or Consult[1]["Permission"] == "" then
            Consult[1]["Permission"] = Name
        end

        if hasCupulaAccess or vRP.HasGroup(Passport, Consult[1]["Permission"], 3) then

            local LeaderPermission = Consult[1]["LeaderPermission"] or "Default"
            local LeaderWeight = Consult[1]["LeaderWeight"] or 5000
            local LeaderSlots = Consult[1]["LeaderSlots"] or 100
            local LeaderLogs = Consult[1]["LeaderLogs"] or 0

            Open[Passport] = {
                Name = "Manager:" .. Name,
                NameLogs = "Lider" .. Name,
                Weight = LeaderWeight,
                Permission = LeaderPermission,
                Logs = true,
                Save = true,
                Slots = LeaderSlots
            }

            vRP._Query("chests/UpdateLeaderChest", { 
                Name = Name,
                LeaderPermission = LeaderPermission,
                LeaderWeight = LeaderWeight,
                LeaderSlots = LeaderSlots,
                LeaderLogs = LeaderLogs
            })

            return true
        else
            TriggerClientEvent("Notify", source, "negado", "Sem permissão!", 5000)
            return false
        end
    end

    if Mode == "Tray" then
        Open[Passport] = {
            Name = Name,
            Weight = 30,
            Logs = false,
            Save = false,
            Slots = 20
        }
        return true
    end

    if Mode == "Custom" or Mode == "Trash" then
        if SplitOne(Name, ":") == "Helicrash" and (Cooldown[Name] or 0) > os.time() then
            TriggerClientEvent("Notify", source, "negado", "Aguarde até que esfrie o compartimento.", "Atenção", 10000)
            return false
        end

        if Mode == "Trash" then
            Name = "Trash:" .. Name
        end

        Open[Passport] = {
            Name = Name,
            Weight = 50,
            Logs = false,
            Save = false,
            Slots = 20
        }
        return true
    end

    if Mode == "Item" then
        local Previous = SplitOne(Name, ":")
        if ChestItens[Previous] then
            Open[Passport] = {
                Name = Name,
                Save = true,
                Logs = false,
                Unique = Previous,
                Slots = ChestItens[Previous]["Slots"],
                Weight = ChestItens[Previous]["Weight"]
            }

            if Item then
                Open[Passport]["Item"] = Item
            end

            return true
        end
    end

    if Mode == "Nivel" then
        local chestData = GetChestData(Name)
        if not chestData then 
            TriggerClientEvent("Notify", source, "negado", "Baú não encontrado.", 5000)
            return false 
        end

        local allowedById = ChestHasIdPermission(chestData.id_permission, Passport)

        if isLider then
            local leaderPerm = (chestData.perm_lider and chestData.perm_lider ~= "") and chestData.perm_lider or chestData.perm
            local leaderLevel = chestData.level_lider or 3
            if not allowedById and not hasCupulaAccess and not vRP.HasGroup(Passport, leaderPerm, leaderLevel) then
                TriggerClientEvent("Notify", source, "negado", "Sem permissão de líder!", 5000)
                return false
            end
            Open[Passport] = {
                Name = "Manager:" .. chestData.name,
                Weight = chestData.weight,
                Logs = true,
                Save = true,
                Slots = 50,
                NameLogs = "Lider" .. chestData.name,
                Webhook = (chestData.webhook_lider and chestData.webhook_lider ~= "") and chestData.webhook_lider or nil
            }
        else
            -- Baú Membro: nível do chest ou abrir por ID
            if not allowedById and not hasCupulaAccess and not vRP.HasGroup(Passport, chestData.perm, chestData.level) then
                TriggerClientEvent("Notify", source, "negado", "Sem permissão!", 5000)
                return false
            end
            Open[Passport] = {
                Name = "Chest:" .. chestData.name,
                Weight = chestData.weight,
                Logs = false,
                Save = true,
                Slots = 50,
                NameLogs = chestData.name,
                Webhook = (chestData.webhook and chestData.webhook ~= "") and chestData.webhook or nil
            }
        end

        return true
    end

    local Consult = vRP.Query("chests/GetChests", { Name = Name })

    if not Consult[1] then
        vRP._Query("chests/AddChests", { Name = Name })
        Consult = vRP.Query("chests/GetChests", { Name = Name })
    end

    if not Consult[1] then
        TriggerClientEvent("Notify", source, "negado", "Baú indisponível.", 5000)
        return false
    end

    if not Consult[1]["Permission"] or Consult[1]["Permission"] == "" then
        Consult[1]["Permission"] = Name
    end

    if hasCupulaAccess or vRP.HasService(Passport, Consult[1]["Permission"]) then
        local Slots = Consult[1]["Slots"] or 50
        local Weight = Consult[1]["Weight"] or 200

        if vRP.ChestPremium(Name) then
            Slots = Slots * 2
            Weight = Weight * 2
        end

        Open[Passport] = {
            Slots = Slots,
            Weight = Weight,
            NameLogs = Name,
            Name = "Chest:" .. Name,
            Logs = Consult[1]["Logs"],
            Permission = Consult[1]["Permission"],
            Save = true
        }

        return true
    else
        TriggerClientEvent("Notify", source, "negado", "Sem permissão!", 5000)
        return false
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHEST
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.InventoryChest()
    local source = source
    local Passport = vRP.Passport(source)
    if Passport and Open[Passport] then

        local Inventory = {}
        local Inv = vRP.Inventory(Passport)

        for Index,v in pairs(Inv) do
            v["amount"] = parseInt(v["amount"])
            v["peso"] = itemWeight(v["item"])
            v["index"] = itemIndex(v["item"])
            v["name"] = itemName(v["item"])
            v["key"] = v["item"]
            v["slot"] = Index

            local Description = itemDescription(v["item"])
            v["desc"] = Description or ""

            if itemDurability(v["item"]) then
                v["durability"] = 0
                v["days"] = itemDurability(v["item"])
            end

            if itemCharges(v["item"]) then
                v["charges"] = 0
            end

            Inventory[Index] = v
        end

        return Inventory, vRP.InventoryWeight(Passport), vRP.GetWeight(Passport)
    end
end

function Soul.Chest()
    local source = source
    local Passport = vRP.Passport(source)
    if Passport and Open[Passport] then
        local dynamicWeight = Open[Passport]["Weight"]
        local dynamicSlots = Open[Passport]["Slots"]
        
        local dkey = Open[Passport]["Name"]
        local baseName = (string.sub(dkey, 1, 8) == "Manager:") and string.sub(dkey, 9) or (string.sub(dkey, 1, 6) == "Chest:") and string.sub(dkey, 7) or dkey
        local chestData = GetChestData(baseName)
        if chestData then
            dynamicWeight = chestData.weight
        end
        
        if dynamicWeight == nil then
            dynamicWeight = 200
        end

        if dynamicSlots == nil then
            dynamicSlots = 50
        end

        local Chest = {}
        local Result = vRP.GetSrvData(Open[Passport]["Name"]) or {}

        for Index,v in pairs(Result) do
            v["amount"] = parseInt(v["amount"])
            v["peso"] = itemWeight(v["item"])
            v["index"] = itemIndex(v["item"])
            v["name"] = itemName(v["item"])
            v["key"] = v["item"]
            v["slot"] = Index

            local Description = itemDescription(v["item"])
            v["desc"] = Description or ""

            if itemDurability(v["item"]) then
                v["durability"] = 0
                v["days"] = itemDurability(v["item"])
            end

            if itemCharges(v["item"]) then
                v["charges"] = 0
            end

            Chest[Index] = v
        end

        local chestWeightNow = vRP.ChestWeight(Result or {})

        return Chest, chestWeightNow, dynamicWeight, dynamicSlots
    end
end


-----------------------------------------------------------------------------------------------------------------------------------------
-- STORE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Store(Item,Slot,Amount,Target)
	local source = source
	local Amount = parseInt(Amount,true)
	local Passport = vRP.Passport(source)

	if Passport and Open[Passport] then

		if itemBlock(Item) then
			TriggerClientEvent("chest:Update",source,"Refresh")
			return true
		end

		local Item = SplitOne(Item)
		local Unique = Open[Passport]["Unique"]

		if Unique and ChestItens[Unique] and ((ChestItens[Item] and ChestItens[Item]["Block"]) or (ChestItens[Unique]["Itens"] and not ChestItens[Unique]["Itens"][Item])) then
			TriggerClientEvent("chest:Update",source,"Refresh")
			return false
		end

		local chestWeightMax = Open[Passport]["Weight"] or 0

		if vRP.StoreChest(Passport,Open[Passport]["Name"],Amount,chestWeightMax,Slot,Target) then
			TriggerClientEvent("chest:Update",source,"Refresh")
            -- print(Open[Passport]["Name"])
			local logHook = Open[Passport]["Webhook"]
			if not logHook or logHook == "" then
				logHook = Open[Passport]["NameLogs"]
				local isManager = string.sub(Open[Passport]["Name"],1,8) == "Manager:"
				if isManager then
					logHook = "Lider" .. string.gsub(Open[Passport]["Name"],"Manager:","")
				end
			end

			if logHook and logHook ~= "" then
				exports["vrp"]:Embed(logHook,
					"**Passaporte:** "..Passport..
					"\n**Guardou:** "..Amount.."x "..itemName(Item)..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S"),
				0xa3c846)
			end
		else
			local Result = vRP.GetSrvData(Open[Passport]["Name"])
            -- print(json.encode(Result, { indent = true }))
			TriggerClientEvent("chest:Update",source,"Update",
				vRP._InventoryWeight(Passport),
				vRP._GetWeight(Passport),
				vRP._ChestWeight(Result or {}),
				Open[Passport]["Weight"])
			Wait(10)
			TriggerClientEvent("chest:Update",source,"Refresh")
		end
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- TAKE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Take(Item,Slot,Amount,Target)
	local source = source
	local Amount = parseInt(Amount,true)
	local Passport = vRP.Passport(source)

	if Passport and Open[Passport] then
		local chestWeightMax = Open[Passport]["Weight"] or 0

		if vRP.TakeChest(Passport,Open[Passport]["Name"],Amount,Slot,Target) then
			TriggerClientEvent("chest:Update",source,"Refresh")
            -- print(Open[Passport]["Name"], Passport)
			local logHook = Open[Passport]["Webhook"] or Open[Passport]["NameLogs"]
			if logHook and logHook ~= "" then
				exports["vrp"]:Embed(logHook,
					"**Passaporte:** "..Passport..
					"\n**Retirou:** "..Amount.."x "..itemName(Item)..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S"),
				0xa3c846)
			end
		else
			local Result = vRP.GetSrvData(Open[Passport]["Name"])
            -- print(json.encode(Result, { indent = true }))
			TriggerClientEvent("chest:Update",source,"Update",
				vRP._InventoryWeight(Passport),
				vRP._GetWeight(Passport),
				vRP._ChestWeight(Result or {}),
				Open[Passport]["Weight"])
			Wait(10)
			TriggerClientEvent("chest:Update",source,"Refresh")

			if string.sub(Open[Passport]["Name"],1,9) == "Helicrash" and json.encode(Result) == "[]" then
				TriggerClientEvent("chest:Close",source)
				exports["helicrash"]:Box()
			end

			if Open[Passport]["Item"] and json.encode(Result) == "[]" then
				vRP._RemoveItem(Passport,Open[Passport]["Item"],1,false)
				TriggerClientEvent("chest:Update",source,"Refresh")
			end

			if Open[Passport]["Logs"] then
				local logHook = Open[Passport]["Webhook"] or Open[Passport]["NameLogs"]
				if logHook and logHook ~= "" then
					exports["vrp"]:Embed(logHook,
						"**Passaporte:** "..Passport..
						"\n**Retirou:** "..Amount.."x "..itemName(Item)..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S"),
					0xa3c846)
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
	local Amount = parseInt(Amount,true)
	local Passport = vRP.Passport(source)

	if Passport and Open[Passport] then
		if vRP.UpdateChest(Passport,Open[Passport]["Name"],Slot,Target,Amount) then
			TriggerClientEvent("chest:Update",source,"Refresh")
		end
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHEST COOLDOWN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("chest:Cooldown")
AddEventHandler("chest:Cooldown",function(Name)
	Cooldown[Name] = os.time() + math.random(1200,1800)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- DISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Disconnect",function(Passport)
	if Open[Passport] then
		Open[Passport] = nil
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- HOUSES INTEGRATION
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("heyy_houses:server:requestChestOpen",function(data)
	local source = source
	TriggerEvent("chest:forceOpen",source,{
		name = data.name,
		slots = data.slots,
		weight = data.weight,
		logs = "Houses"
	})
end)

AddEventHandler("chest:forceOpen",function(player,chestData)
	local Passport = vRP.Passport(player)
	if not Passport then return end

	local chestName = chestData.name
	local chestWeight = chestData.weight or 200
	local chestSlots = chestData.slots or 50
	local chestLogs = chestData.logs or false
	local chestSave = chestData.save or false

	Open[Passport] = {
		Name = chestName,
		Weight = chestWeight,
		Slots = chestSlots,
		Logs = chestLogs,
		Save = chestSave,
		NameLogs = chestLogs and "Houses" or nil
	}

	TriggerClientEvent("inventory:Close",player)
	TriggerClientEvent("chest:forceOpen",player)
end)

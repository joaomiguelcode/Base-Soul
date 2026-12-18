local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
Native = {}
Tunnel.bindInterface("crafting",Native)

-----------------------------------------------------------------------------------------------------------------------------------------
-- CRAFTING TABLE STORAGE
-----------------------------------------------------------------------------------------------------------------------------------------
local CraftingTable = {}
local ActiveCrafting = {}
local CraftingStartTime = {}

local function findAvailableSlot(user_id, maxSlots)
    if maxSlots < 1 then return nil end
    if not ActiveCrafting[user_id] then return 1 end
    for i = 1, maxSlots do
        if not ActiveCrafting[user_id][i] then return i end
    end
    return nil
end

local function countActiveSlots(user_id)
    if not ActiveCrafting[user_id] then return 0 end
    local n = 0
    for _ in pairs(ActiveCrafting[user_id]) do n = n + 1 end
    return n
end

local function getCurrentTime()
    return os.time()
end

local function useProductionSlotSystem()
    if not CraftingConfig then return true end
    return CraftingConfig.ProductionSlotsEnabled ~= false
end

local function SendCraftingLogToVRP(source, action, bancada, details, webhookUrl)
	if not webhookUrl or webhookUrl == "" then return end
	local user_id = vRP.Passport(source)
	if not user_id then return end
	local identity = vRP.Identity(user_id)
	local identityStr = identity and (identity.name .. " " .. identity.name2) or "N/A"
	local msg = "**Ação:** " .. action .. "\n**Entidade:** Crafting\n**Passaporte:** " .. user_id ..
		"\n**Identidade:** " .. identityStr .. "\n**Bancada:** " .. tostring(bancada) .. "\n" .. details ..
		os.date("\n**Data/Hora:** %d/%m/%Y %H:%M:%S")
	exports["vrp"]:Embed(webhookUrl, msg)
end 

function calculateCurrentWeight(user_id)
    local totalWeight = 0
    local inventory = vRP.Inventory(user_id)
    if type(inventory) == "table" then
        for _, itemData in pairs(inventory) do
            if type(itemData) == "table" and itemData.item and itemData.amount then
                local item_weight = itemWeight(itemData.item) or 0
                totalWeight = totalWeight + (item_weight * itemData.amount)
            end
        end
    end
    return totalWeight
end

local function CraftingHasIdPermission(idPermissionRaw, passport)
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

function Native.Permission(mode)
    local source = source
    local user_id = vRP.Passport(source)
    if user_id then
        local hasCupulaAccess = vRP.HasGroup(user_id, "Cupula")
        if hasCupulaAccess then
            return true
        end
        if craftingCache and craftingCache[mode] then
            local dc = craftingCache[mode]
            if dc.perm and dc.perm ~= "" then
                local levelReq = tonumber(dc.level) or 1
                local allowedByLevel = vRP.HasGroup(user_id, dc.perm, levelReq)
                local allowedById = CraftingHasIdPermission(dc.id_permission, user_id)
                if not allowedByLevel and not allowedById then
                    TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para acessar.", 5000)
                    return false
                end
                return true
            end
            TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para acessar.", 5000)
            return false
        end

        local station = List and List[mode]
        if not station then
            if List and List["BancadaDrogas"] and List["BancadaDrogas"].groupRecipes and List["BancadaDrogas"].groupRecipes[mode] then
                if not vRP.HasGroup(user_id, mode) then
                    TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para acessar.", 5000)
                    return false
                end
                return true
            end
            return true
        end

        if station then
            if station.service then
                if not vRP.HasService(user_id, station.service) then
                    TriggerClientEvent("Notify", source, "negado", "Você precisa estar em serviço para acessar.", 5000)
                    return false
                end

                if station.level then
                    if not vRP.HasPermission(user_id, station.service, station.level) then
                        TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para acessar", 7000)
                        return false
                    end
                end
                
                return true
                
            elseif station.perm then
                local hasPerm = vRP.HasGroup(user_id, station.perm) or vRP.HasPermission(user_id, station.perm)
                
                if not hasPerm then
                    TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para acessar.", 5000)
                    return false
                end
                
                if station.level then
                    if not vRP.HasPermission(user_id, station.perm, station.level) then
                        TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para acessar", 7000)
                        return false
                    end
                end
                
                return true
            end
        end
    end
    
    return true
end

function Native.Request(mode)    
    if not List then
        List = {}
    end
    
    local station = List[mode]
    local groupMode = mode
    
    if not station and craftingCache and craftingCache[mode] then
        local dynamicCrafting = craftingCache[mode]
        if dynamicCrafting.recipes then
            local formattedRecipes = {}
            for item_key, recipe_data in pairs(dynamicCrafting.recipes) do
                local itemNameResult = itemName(item_key)
                if itemNameResult and itemNameResult ~= "Deletado" then
                    local ingredientsList = {}
                    if recipe_data.require then
                        for ingredient_key, ingredient_amount in pairs(recipe_data.require) do
                            local ingredientNameResult = itemName(ingredient_key)
                            local ingredientBase = string.lower(ingredient_key)
                            table.insert(ingredientsList, {
                                index = ingredientBase,
                                imageIndex = itemIndex(ingredient_key) or ingredient_key,
                                name = (ingredientNameResult and ingredientNameResult ~= "Deletado") and ingredientNameResult or ingredient_key,
                                amount = ingredient_amount
                            })
                        end
                    end
                    table.insert(formattedRecipes, {
                        id = mode,
                        key = item_key,
                        index = itemIndex(item_key) or item_key,
                        name = itemNameResult,
                        type = itemType(item_key) or "Item",
                        amount = recipe_data.amount or 1,
                        time = recipe_data.time or 1,
                        craftable = recipe_data.craftable ~= false,
                        weight = itemWeight(item_key) or 0,
                        economy = itemEconomy(item_key) or 0,
                        description = itemDescription(item_key) or "Item fabricável",
                        recipeItems = ingredientsList
                    })
                end
            end
            return formattedRecipes
        end
        return {}
    end
    
    if not station then
        if List["BancadaDrogas"] and List["BancadaDrogas"].groupRecipes and List["BancadaDrogas"].groupRecipes[mode] then
            station = List["BancadaDrogas"]
            groupMode = mode
        else
            return {}
        end
    end

    local source = source
    local user_id = vRP.Passport(source)
    
    if not user_id then
        return {}
    end


    local hasCupulaAccess = vRP.HasGroup(user_id, "Cupula")

    local recipes = {}

    if station.filterByGroup and station.groupRecipes then
        if not List[mode] then
            if station.groupRecipes[groupMode] then
                if type(station.groupRecipes[groupMode]) == "table" then
                    for item_key, recipe_data in pairs(station.groupRecipes[groupMode]) do
                        if type(recipe_data) == "table" and recipe_data.require then
                            recipes[item_key] = recipe_data
                        end
                    end
                end
            end
        elseif groupMode ~= mode then
            if station.groupRecipes[groupMode] and (hasCupulaAccess or vRP.HasGroup(user_id, groupMode)) then
                if type(station.groupRecipes[groupMode]) == "table" then
                    for item_key, recipe_data in pairs(station.groupRecipes[groupMode]) do
                        if type(recipe_data) == "table" and recipe_data.require then
                            recipes[item_key] = recipe_data
                        end
                    end
                end
            end
        else
            if hasCupulaAccess then
                for groupName, groupRecipes in pairs(station.groupRecipes) do
                    if type(groupRecipes) == "table" then
                        for item_key, recipe_data in pairs(groupRecipes) do
                            if type(recipe_data) == "table" and recipe_data.require then
                                recipes[item_key] = recipe_data
                            end
                        end
                    end
                end
            else
                for groupName, groupRecipes in pairs(station.groupRecipes) do
                    local hasGroup = vRP.HasGroup(user_id, groupName)
                    
                    if hasGroup then
                        if type(groupRecipes) == "table" then
                            for item_key, recipe_data in pairs(groupRecipes) do
                                if type(recipe_data) == "table" and recipe_data.require then
                                    recipes[item_key] = recipe_data
                                end
                            end
                        end
                    end
                end
            end
        end
        
    else
        if not station.List then
            return {}
        end
        recipes = station.List
    end

    local formattedRecipes = {}
    
    for item_key, recipe_data in pairs(recipes) do
        local itemNameResult = itemName(item_key)
        
        if itemNameResult and itemNameResult ~= "Deletado" then 
            local ingredientsList = {}
            if recipe_data.require then
                for ingredient_key, ingredient_amount in pairs(recipe_data.require) do
                    local ingredientNameResult = itemName(ingredient_key)
                    local ingredientBase = string.lower(ingredient_key)
                    table.insert(ingredientsList, {
                        index = ingredientBase,
                        imageIndex = itemIndex(ingredient_key) or ingredient_key,
                        name = (ingredientNameResult and ingredientNameResult ~= "Deletado") and ingredientNameResult or ingredient_key,
                        amount = ingredient_amount
                    })
                end
            end
            
            local timeInSeconds = recipe_data.time or 1
            
            local formattedRecipe = {
                id = mode, 
                key = item_key, 
                index = itemIndex(item_key) or item_key, 
                name = itemNameResult,
                type = itemType(item_key) or "Item",
                amount = recipe_data.amount or 1, 
                time = timeInSeconds,
                craftable = recipe_data.craftable ~= false,
                weight = itemWeight(item_key) or 0,
                economy = itemEconomy(item_key) or 0,
                description = itemDescription(item_key) or "Item fabricável",
                recipeItems = ingredientsList
            }

            table.insert(formattedRecipes, formattedRecipe)
        else
        end
    end
    return formattedRecipes
end

function Native.Owned()
    local sucesso, result = pcall(function()
        local source = source
        local user_id = vRP.Passport(source)
        
        local inventory = vRP.Inventory(user_id)        
        local formattedInventory = {}
        if type(inventory) == "table" then
            for slot, itemData in pairs(inventory) do
                
                if type(itemData) == "table" and itemData.item and itemData.amount then
                    local itemName = itemData.item
                    local itemIndex = string.match(itemName, "^(.-)%-%d+$") or itemName
                    itemIndex = string.lower(itemIndex)
                    
                    local existingItem = nil
                    for i, formattedItem in ipairs(formattedInventory) do
                        if formattedItem.index == itemIndex then
                            existingItem = formattedItem
                            break
                        end
                    end
                    
                    if existingItem then
                        existingItem.amount = existingItem.amount + itemData.amount
                    else
                        table.insert(formattedInventory, {
                            index = itemIndex,
                            amount = itemData.amount
                        })
                    end
                end
            end
        end
        return formattedInventory
    end)
    
    if sucesso then 
        return result 
    else 
        return {} 
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- GET ACTIVE CRAFTING 
-----------------------------------------------------------------------------------------------------------------------------------------
function Native.GetActiveCrafting(mode)
    local source = source
    local user_id = vRP.Passport(source)

    local orgGroup = (mode and GetOrgGroupForStation) and GetOrgGroupForStation(user_id, mode) or "unknown"
    local maxSlots = (mode and GetMaxSlots) and GetMaxSlots(mode, orgGroup) or 1

    if not user_id or not ActiveCrafting[user_id] then
        return { slots = {}, maxSlots = maxSlots }
    end

    local currentTime = getCurrentTime()
    local activeSlots = {}

    for slotIndex, craftData in pairs(ActiveCrafting[user_id]) do
        local startTime = (CraftingStartTime[user_id] or {})[slotIndex] or 0
        local elapsed = currentTime - startTime
        local totalTime = craftData.totalTime or 0
        local timeRemaining = math.max(0, totalTime - elapsed)

        table.insert(activeSlots, {
            slot          = slotIndex,
            id            = craftData.id,
            key           = craftData.key,
            name          = itemName(craftData.key),
            index         = itemIndex(craftData.key) or craftData.key,
            amount        = craftData.amount,
            totalTime     = totalTime,
            timeRemaining = timeRemaining
        })
    end

    table.sort(activeSlots, function(a, b) return a.slot < b.slot end)

    return { slots = activeSlots, maxSlots = maxSlots }
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- GET CRAFTING TABLE ITEMS
-----------------------------------------------------------------------------------------------------------------------------------------
function Native.GetTableItems(mode)
    local source = source
    local user_id = vRP.Passport(source)
    
    if not user_id then
        return {}
    end
    
    if not CraftingTable[user_id] or not CraftingTable[user_id][mode] then
        return {}
    end
    
    local items = {}
    for key, data in pairs(CraftingTable[user_id][mode]) do
        table.insert(items, {
            index = itemIndex(key) or key,
            key = key,
            name = data.name,
            amount = data.amount,
            weight = data.weight
        })
    end
    
    return items
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- COLLECT FROM TABLE
-----------------------------------------------------------------------------------------------------------------------------------------
function Native.CollectFromTable(mode, itemKey, amount)
    local source = source
    local user_id = vRP.Passport(source)
    
    if not user_id then
        return false
    end
    
    if not CraftingTable[user_id] or not CraftingTable[user_id][mode] or not CraftingTable[user_id][mode][itemKey] then
        TriggerClientEvent("Notify", source, "negado", "Item não encontrado na bancada.", 5000)
        return false
    end
    
    local itemData = CraftingTable[user_id][mode][itemKey]
    local requestedAmount = tonumber(amount) or itemData.amount
    if requestedAmount < 1 then
        TriggerClientEvent("Notify", source, "negado", "Quantidade inválida.", 5000)
        return false
    end
    
    if requestedAmount > itemData.amount then
        TriggerClientEvent("Notify", source, "negado", "Quantidade solicitada maior que a disponível.", 5000)
        return false
    end
    
    local itemWeight = itemData.weight or 0
    local totalWeight = itemWeight * requestedAmount
    local currentWeight = calculateCurrentWeight(user_id)
    local maxWeight = vRP.GetWeight(user_id)
    
    if (currentWeight + totalWeight) > maxWeight then
        TriggerClientEvent("Notify", source, "negado", "Mochila sem espaço suficiente.", 5000)
        return false
    end

    if mode == "Embalagem" then
        local durability = itemDurability(itemData.item)
        if durability then
            local futureTimestamp = os.time() + 172800
            local modifiedItem = itemData.item .. "-" .. futureTimestamp
            for i = 1, requestedAmount do
                vRP.GiveItem(user_id, modifiedItem, 1, true)
            end
        else
            vRP._GenerateItem(user_id, itemData.item, requestedAmount, true)
        end
    else
        vRP._GenerateItem(user_id, itemData.item, requestedAmount, true)
    end

	local craftingWebhook = (craftingCache and craftingCache[mode]) and craftingCache[mode].webhook or nil
	SendCraftingLogToVRP(source, "Retirou da Produção", mode, "**Item:** " .. requestedAmount .. "x " .. itemData.name, craftingWebhook)

    local remainingAmount = itemData.amount - requestedAmount
    
    if remainingAmount > 0 then
        CraftingTable[user_id][mode][itemKey].amount = remainingAmount
    else
        CraftingTable[user_id][mode][itemKey] = nil
        
        local hasItems = false
        for _ in pairs(CraftingTable[user_id][mode]) do
            hasItems = true
            break
        end
        
        if not hasItems then
            CraftingTable[user_id][mode] = nil
        end
        
        local hasModes = false
        for _ in pairs(CraftingTable[user_id]) do
            hasModes = true
            break
        end
        
        if not hasModes then
            CraftingTable[user_id] = nil
        end
    end
    
    TriggerClientEvent("Notify", source, "sucesso", "Item coletado: "..requestedAmount.."x "..itemData.name, 5000)
    TriggerClientEvent("crafting:UpdateTable", source)
    return true
end

RegisterServerEvent("crafting:CancelCrafting", function(slotIndex)
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id or not ActiveCrafting[user_id] then return end

    if slotIndex then
        local s = tonumber(slotIndex)
        if s and ActiveCrafting[user_id][s] then
            ActiveCrafting[user_id][s].cancelled = true
            if CraftingStartTime[user_id] then
                CraftingStartTime[user_id][s] = nil
            end
        end
    else
        for _, craft in pairs(ActiveCrafting[user_id]) do
            craft.cancelled = true
        end
        CraftingStartTime[user_id] = nil
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- CLEANUP ON DISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("vRP:playerLeave", function(user_id, source)
    if ActiveCrafting[user_id] then
        for _, craft in pairs(ActiveCrafting[user_id]) do
            craft.cancelled = true
        end
        ActiveCrafting[user_id] = nil
        CraftingStartTime[user_id] = nil
    end
end)

RegisterServerEvent("crafting:Crafting", function(id, key, amount)
    local source = source
    local user_id = vRP.Passport(source)
    if user_id then
        local orgGroup = GetOrgGroupForStation and GetOrgGroupForStation(user_id, id) or "unknown"
        local maxSlots = GetMaxSlots and GetMaxSlots(id, orgGroup) or 1
        local slotIndex = findAvailableSlot(user_id, maxSlots)
        if not slotIndex then
            if useProductionSlotSystem() then
                TriggerClientEvent("Notify", source, "negado", "Todos os slots de produção estão em uso. Aguarde um craft terminar ou compre mais slots.", 6000)
            else
                TriggerClientEvent("Notify", source, "negado", "Aguarde a fabricação atual terminar antes de iniciar outra.", 6000)
            end
            return
        end

        local hasCupulaAccess = vRP.HasGroup(user_id, "Cupula")
        
        local station = List[id]
        local groupMode = id
        local isDynamic = false
        
        if not station and craftingCache and craftingCache[id] then
            isDynamic = true
            local dynamicCrafting = craftingCache[id]
            local recipe = dynamicCrafting.recipes and dynamicCrafting.recipes[key]
            
            if not recipe then
                TriggerClientEvent("Notify", source, "negado", "Receita não encontrada.", 5000)
                return
            end
            
            if dynamicCrafting.perm and dynamicCrafting.perm ~= "" then
                if not hasCupulaAccess and not vRP.HasGroup(user_id, dynamicCrafting.perm, dynamicCrafting.level or 1) then
                    TriggerClientEvent("Notify", source, "negado", "Você não tem permissão.", 5000)
                    return
                end
            end
            
            if not recipe.require or next(recipe.require) == nil then
                TriggerClientEvent("Notify", source, "negado", "Receita sem ingredientes configurados.", 5000)
                return
            end

            local hasAllItems = true
            local itemsToRemove = {}
            local inventory = vRP.Inventory(user_id)

            for ingredient, requiredAmount in pairs(recipe.require) do
                local totalFound = 0
                local ingredientItems = {}
                local ingredientLower = string.lower(ingredient)

                if type(inventory) == "table" then
                    for slot, itemData in pairs(inventory) do
                        if type(itemData) == "table" and itemData.item and itemData.amount then
                            local itemName = itemData.item
                            local itemBase = string.match(itemName, "^(.-)%-%d+$") or itemName
                            itemBase = string.lower(itemBase)
                            
                            if itemBase == ingredientLower then
                                table.insert(ingredientItems, {
                                    fullName = itemData.item,
                                    amount = itemData.amount
                                })
                                totalFound = totalFound + itemData.amount
                            end
                        end
                    end
                end
                
                local totalNeeded = requiredAmount * amount
                
                if totalFound < totalNeeded then
                    hasAllItems = false
                    TriggerClientEvent("Notify", source, "negado", "Ingrediente insuficiente: "..itemName(ingredient).." (tem: "..totalFound..", precisa: "..totalNeeded..")", 5000)
                    break
                else
                    itemsToRemove[ingredient] = {
                        needed = totalNeeded,
                        items = ingredientItems
                    }
                end
            end

            if hasAllItems then
                for ingredient, removeData in pairs(itemsToRemove) do
                    local remaining = removeData.needed
                    for _, itemInfo in ipairs(removeData.items) do
                        if remaining <= 0 then break end
                        local toRemove = math.min(remaining, itemInfo.amount)
                        vRP._RemoveItem(user_id, itemInfo.fullName, toRemove, true)
                        remaining = remaining - toRemove
                    end
                end
                
                if useProductionSlotSystem() then
                    TriggerClientEvent("Notify", source, "sucesso", "Fabricação iniciada no slot " .. slotIndex .. "...", 4000)
                else
                    TriggerClientEvent("Notify", source, "sucesso", "Fabricação iniciada...", 4000)
                end

                local timeUpgradeLevel    = (CraftingIsTimeUpgradeEnabled and CraftingIsTimeUpgradeEnabled() and GetTimeUpgradeLevel) and GetTimeUpgradeLevel(id, orgGroup) or 0
                local reductionPerUpgrade = (CraftingConfig and CraftingConfig.TimeReductionPerUpgrade) or 0
                local minTimePerItem      = (CraftingConfig and CraftingConfig.TimeUpgradeMinTime) or 0.01
                local effectiveTimePerItem = math.max((recipe.time or 1) - timeUpgradeLevel * reductionPerUpgrade, minTimePerItem)
                local totalTimeToWait = effectiveTimePerItem * amount

                if not ActiveCrafting[user_id] then ActiveCrafting[user_id] = {} end
                if not CraftingStartTime[user_id] then CraftingStartTime[user_id] = {} end
                ActiveCrafting[user_id][slotIndex] = {
                    cancelled = false,
                    id        = id,
                    key       = key,
                    amount    = amount,
                    totalTime = totalTimeToWait
                }
                CraftingStartTime[user_id][slotIndex] = getCurrentTime()

                local capturedSlot = slotIndex
                SetTimeout(totalTimeToWait * 1000, function()
                    if ActiveCrafting[user_id] and ActiveCrafting[user_id][capturedSlot]
                        and ActiveCrafting[user_id][capturedSlot].cancelled then
                        ActiveCrafting[user_id][capturedSlot] = nil
                        if CraftingStartTime[user_id] then CraftingStartTime[user_id][capturedSlot] = nil end
                        TriggerClientEvent("crafting:SlotFinished", source, capturedSlot)
                        return
                    end
                    if ActiveCrafting[user_id] then ActiveCrafting[user_id][capturedSlot] = nil end
                    if CraftingStartTime[user_id] then CraftingStartTime[user_id][capturedSlot] = nil end
                    if not CraftingTable[user_id] then CraftingTable[user_id] = {} end
                    if not CraftingTable[user_id][id] then CraftingTable[user_id][id] = {} end
                    if CraftingTable[user_id][id][key] then
                        CraftingTable[user_id][id][key].amount = CraftingTable[user_id][id][key].amount + (recipe.amount * amount)
                    else
                        CraftingTable[user_id][id][key] = {
                            item   = key,
                            amount = recipe.amount * amount,
                            weight = itemWeight(key) or 0,
                            name   = itemName(key)
                        }
                    end
                    if useProductionSlotSystem() then
                        TriggerClientEvent("Notify", source, "sucesso", "Slot " .. capturedSlot .. " concluído! Colete os itens.", 5000)
                    else
                        TriggerClientEvent("Notify", source, "sucesso", "Fabricação concluída! Colete os itens na bancada.", 5000)
                    end
                    TriggerClientEvent("crafting:UpdateTable", source)
                    TriggerClientEvent("crafting:CraftingCompleted", source, {
                        id = id, key = key, slot = capturedSlot, amount = recipe.amount * amount
                    })
                    TriggerClientEvent("crafting:SlotFinished", source, capturedSlot)
                end)
            end
            return
        end
        
        if not station then
            if List["BancadaDrogas"] and List["BancadaDrogas"].groupRecipes and List["BancadaDrogas"].groupRecipes[id] then
                station = List["BancadaDrogas"]
                groupMode = id
            else
                return
            end
        end
        
        local recipe = nil

        if station.filterByGroup and station.groupRecipes then
            if not List[id] then
                if not hasCupulaAccess and not vRP.HasGroup(user_id, groupMode) then
                    TriggerClientEvent("Notify", source, "negado", "Você não tem o grupo necessário para craftar aqui.", 5000)
                    return
                end
                if station.groupRecipes[groupMode] then
                    recipe = station.groupRecipes[groupMode][key]
                end
            elseif groupMode ~= id then
                if station.groupRecipes[groupMode] and (hasCupulaAccess or vRP.HasGroup(user_id, groupMode)) then
                    recipe = station.groupRecipes[groupMode][key]
                end
            else
                if hasCupulaAccess then
                    for groupName, groupRecipes in pairs(station.groupRecipes) do
                        recipe = groupRecipes[key]
                        if recipe then break end
                    end
                else
                    for groupName, groupRecipes in pairs(station.groupRecipes) do
                        if vRP.HasGroup(user_id, groupName) then
                            recipe = groupRecipes[key]
                            if recipe then break end
                        end
                    end
                end
            end
        else
            recipe = station.List and station.List[key]
        end
        
        if not recipe then 
            TriggerClientEvent("Notify", source, "negado", "Receita não encontrada.", 5000)
            return 
        end

        local isBancadaDrogas = false
        if id == "BancadaDrogas" then
            isBancadaDrogas = true
        elseif station and List["BancadaDrogas"] and station == List["BancadaDrogas"] then
            isBancadaDrogas = true
        end
        
        if isBancadaDrogas and amount > 300 then
            TriggerClientEvent("Notify", source, "negado", "Você não pode produzir mais de 300 itens por vez na bancada de drogas.", 5000)
            return
        end

        if not recipe.require or next(recipe.require) == nil then
            TriggerClientEvent("Notify", source, "negado", "Receita sem ingredientes configurados.", 5000)
            return
        end

        local hasAllItems = true
        local itemsToRemove = {}
        local inventory = vRP.Inventory(user_id)

        for ingredient, requiredAmount in pairs(recipe.require) do
            local totalFound = 0
            local ingredientItems = {}
            local ingredientLower = string.lower(ingredient)

            if type(inventory) == "table" then
                for slot, itemData in pairs(inventory) do
                    if type(itemData) == "table" and itemData.item and itemData.amount then
                        local itemName = itemData.item
                        local itemBase = string.match(itemName, "^(.-)%-%d+$") or itemName
                        itemBase = string.lower(itemBase)
                        
                        if itemBase == ingredientLower then
                            table.insert(ingredientItems, {
                                fullName = itemData.item,
                                amount = itemData.amount
                            })
                            totalFound = totalFound + itemData.amount
                        end
                    end
                end
            end
            
            local totalNeeded = requiredAmount * amount
            
            if totalFound < totalNeeded then
                hasAllItems = false
                TriggerClientEvent("Notify", source, "negado", "Ingrediente insuficiente: "..itemName(ingredient).." (tem: "..totalFound..", precisa: "..totalNeeded..")", 5000)
                break
            else
                itemsToRemove[ingredient] = {
                    needed = totalNeeded,
                    items = ingredientItems
                }
            end
        end

        if hasAllItems then
            for ingredient, removeData in pairs(itemsToRemove) do
                local remaining = removeData.needed
                
                for _, itemInfo in ipairs(removeData.items) do
                    if remaining <= 0 then break end
                    
                    local toRemove = math.min(remaining, itemInfo.amount)
                    vRP._RemoveItem(user_id, itemInfo.fullName, toRemove, true)
                    remaining = remaining - toRemove
                end
            end
            
            local itemFabricado = itemName(key)
            local quantidadeFabricada = recipe.amount * amount
            local ingredientesUsados = {}
            
            for ingredient, removeData in pairs(itemsToRemove) do
                local nomeIngrediente = itemName(ingredient) or ingredient
                table.insert(ingredientesUsados, string.format("%dx %s", removeData.needed, nomeIngrediente))
            end
            
            local ingredientesTexto = table.concat(ingredientesUsados, "\n")
            
			local craftingWebhook = (craftingCache and craftingCache[id]) and craftingCache[id].webhook or nil
			SendCraftingLogToVRP(source, "Iniciou Produção", id, "**Item:** " .. quantidadeFabricada .. "x " .. itemFabricado .. "\n**Ingredientes:**\n" .. ingredientesTexto, craftingWebhook)
            
            if useProductionSlotSystem() then
                TriggerClientEvent("Notify", source, "sucesso", "Fabricação iniciada no slot " .. slotIndex .. "...", 4000)
            else
                TriggerClientEvent("Notify", source, "sucesso", "Fabricação iniciada...", 4000)
            end

            local timeUpgradeLevel2    = (CraftingIsTimeUpgradeEnabled and CraftingIsTimeUpgradeEnabled() and GetTimeUpgradeLevel) and GetTimeUpgradeLevel(id, orgGroup) or 0
            local reductionPerUpgrade2 = (CraftingConfig and CraftingConfig.TimeReductionPerUpgrade) or 0
            local minTimePerItem2      = (CraftingConfig and CraftingConfig.TimeUpgradeMinTime) or 0.01
            local effectiveTimePerItem2 = math.max((recipe.time or 1) - timeUpgradeLevel2 * reductionPerUpgrade2, minTimePerItem2)
            local totalTimeToWait = effectiveTimePerItem2 * amount

            if not ActiveCrafting[user_id] then ActiveCrafting[user_id] = {} end
            if not CraftingStartTime[user_id] then CraftingStartTime[user_id] = {} end
            ActiveCrafting[user_id][slotIndex] = {
                cancelled = false,
                id        = id,
                key       = key,
                amount    = amount,
                totalTime = totalTimeToWait
            }
            CraftingStartTime[user_id][slotIndex] = getCurrentTime()

            local capturedSlot = slotIndex
            SetTimeout(totalTimeToWait * 1000, function()
                if ActiveCrafting[user_id] and ActiveCrafting[user_id][capturedSlot]
                    and ActiveCrafting[user_id][capturedSlot].cancelled then
                    ActiveCrafting[user_id][capturedSlot] = nil
                    if CraftingStartTime[user_id] then CraftingStartTime[user_id][capturedSlot] = nil end
                    TriggerClientEvent("crafting:SlotFinished", source, capturedSlot)
                    return
                end
                if ActiveCrafting[user_id] then ActiveCrafting[user_id][capturedSlot] = nil end
                if CraftingStartTime[user_id] then CraftingStartTime[user_id][capturedSlot] = nil end
                if not CraftingTable[user_id] then CraftingTable[user_id] = {} end
                if not CraftingTable[user_id][id] then CraftingTable[user_id][id] = {} end
                if CraftingTable[user_id][id][key] then
                    CraftingTable[user_id][id][key].amount = CraftingTable[user_id][id][key].amount + (recipe.amount * amount)
                else
                    CraftingTable[user_id][id][key] = {
                        item   = key,
                        amount = recipe.amount * amount,
                        weight = itemWeight(key) or 0,
                        name   = itemName(key)
                    }
                end
                if useProductionSlotSystem() then
                    TriggerClientEvent("Notify", source, "sucesso", "Slot " .. capturedSlot .. " concluído! Colete os itens.", 5000)
                else
                    TriggerClientEvent("Notify", source, "sucesso", "Fabricação concluída! Colete os itens na bancada.", 5000)
                end
                TriggerClientEvent("crafting:UpdateTable", source)
                TriggerClientEvent("crafting:CraftingCompleted", source, {
                    id = id, key = key, slot = capturedSlot, amount = recipe.amount * amount
                })
                TriggerClientEvent("crafting:SlotFinished", source, capturedSlot)
            end)
        end
    end
end)
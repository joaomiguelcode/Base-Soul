local ProductionSlots = {} 


AddEventHandler("onResourceStart", function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end
    exports.oxmysql:execute([[
        CREATE TABLE IF NOT EXISTS crafting_production_slots (
            crafting_id VARCHAR(100) NOT NULL,
            org_group   VARCHAR(100) NOT NULL,
            extra_slots INT          NOT NULL DEFAULT 0,
            PRIMARY KEY (crafting_id, org_group)
        )
    ]], {}, function() end)

    SetTimeout(800, function()
        exports.oxmysql:execute("SELECT crafting_id, org_group, extra_slots FROM crafting_production_slots", {}, function(results)
            if results then
                for _, row in ipairs(results) do
                    local k = row.crafting_id .. "|" .. row.org_group
                    ProductionSlots[k] = tonumber(row.extra_slots) or 0
                end
            end
        end)
    end)
end)

local function slotsKey(craftingId, orgGroup)
    return craftingId .. "|" .. orgGroup
end

function GetExtraSlots(craftingId, orgGroup)
    return ProductionSlots[slotsKey(craftingId, orgGroup)] or 0
end

function CraftingIsProductionSlotSystemEnabled()
    if not CraftingConfig then return true end
    return CraftingConfig.ProductionSlotsEnabled ~= false
end

function GetMaxSlots(craftingId, orgGroup)
    if not CraftingIsProductionSlotSystemEnabled() then
        return 1
    end
    return 1 + GetExtraSlots(craftingId, orgGroup)
end

function GetOrgGroupForStation(user_id, mode)
    if craftingCache and craftingCache[mode] then
        local dc = craftingCache[mode]
        if dc.perm and dc.perm ~= "" then
            return dc.perm
        end
        return "public_" .. mode
    end

    local station = List and List[mode]
    if station then
        if station.perm and station.perm ~= "" then
            return station.perm
        elseif station.service and station.service ~= "" then
            return station.service
        end
    end

    if List and List["BancadaDrogas"] and List["BancadaDrogas"].groupRecipes
        and List["BancadaDrogas"].groupRecipes[mode] then
        return mode
    end

    return "public_" .. mode
end

function Native.GetOrgSlots(mode)
    local source = source
    local user_id = vRP.Passport(source)
    local enabled = CraftingIsProductionSlotSystemEnabled()
    local slotCosts     = (CraftingConfig and CraftingConfig.SlotCosts) or { 5000000, 7000000, 9000000, 11000000, 13000000 }
    local maxSlotsLimit = (CraftingConfig and CraftingConfig.MaxSlots) or 5

    if not user_id or not mode then
        return {
            maxSlots      = 1,
            extraSlots    = 0,
            orgGroup      = "unknown",
            cost          = slotCosts[1] or 5000000,
            maxSlotsLimit = maxSlotsLimit,
            slotsEnabled  = enabled
        }
    end

    local orgGroup   = GetOrgGroupForStation(user_id, mode)
    local extraSlots = enabled and GetExtraSlots(mode, orgGroup) or 0
    local maxSlots   = GetMaxSlots(mode, orgGroup)
    local nextCost   = slotCosts[extraSlots + 1] or slotCosts[#slotCosts]

    return {
        maxSlots      = maxSlots,
        extraSlots    = extraSlots,
        orgGroup      = orgGroup,
        cost          = nextCost,
        maxSlotsLimit = maxSlotsLimit,
        slotsEnabled  = enabled
    }
end

function Native.BuyProductionSlot(mode)
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return false end

    if not CraftingIsProductionSlotSystemEnabled() then
        TriggerClientEvent("Notify", source, "negado", "O sistema de slots de produção está desativado.", 5000)
        return false
    end

    local orgGroup      = GetOrgGroupForStation(user_id, mode)
    local extraSlots    = GetExtraSlots(mode, orgGroup)
    local maxSlotsLimit = (CraftingConfig and CraftingConfig.MaxSlots) or 5
    local slotCosts     = (CraftingConfig and CraftingConfig.SlotCosts) or { 5000000, 7000000, 9000000, 11000000, 13000000 }

    if GetMaxSlots(mode, orgGroup) >= maxSlotsLimit then
        TriggerClientEvent("Notify", source, "negado", "Limite máximo de " .. maxSlotsLimit .. " slots atingido.", 5000)
        return false
    end

    local cost           = slotCosts[extraSlots + 1] or slotCosts[#slotCosts]
    local formattedCost  = parseFormat and parseFormat(cost) or tostring(cost)

    local bank = vRP.GetBank(source) or 0
    if bank < cost then
        TriggerClientEvent("Notify", source, "negado", "Saldo bancário insuficiente. O " .. (extraSlots + 1) .. "º slot custa R$ " .. formattedCost .. ".", 6000)
        return false
    end

    vRP._PaymentFull(user_id, cost)

    local k = slotsKey(mode, orgGroup)
    ProductionSlots[k] = (ProductionSlots[k] or 0) + 1

    exports.oxmysql:execute([[
        INSERT INTO crafting_production_slots (crafting_id, org_group, extra_slots)
        VALUES (@crafting_id, @org_group, 1)
        ON DUPLICATE KEY UPDATE extra_slots = extra_slots + 1
    ]], { crafting_id = mode, org_group = orgGroup }, function() end)

    local newMax = GetMaxSlots(mode, orgGroup)
    TriggerClientEvent("Notify", source, "sucesso", "Slot " .. newMax .. " de produção comprado! Sua organização agora tem " .. newMax .. " slot(s) em " .. mode .. ".", 6000)
    return true
end

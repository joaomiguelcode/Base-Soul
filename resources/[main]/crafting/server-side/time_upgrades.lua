local TimeUpgrades = {}

AddEventHandler("onResourceStart", function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end

    exports.oxmysql:execute([[
        CREATE TABLE IF NOT EXISTS crafting_time_upgrades (
            crafting_id   VARCHAR(100) NOT NULL,
            org_group     VARCHAR(100) NOT NULL,
            upgrade_level INT          NOT NULL DEFAULT 0,
            PRIMARY KEY (crafting_id, org_group)
        )
    ]], {}, function() end)

    SetTimeout(900, function()
        exports.oxmysql:execute(
            "SELECT crafting_id, org_group, upgrade_level FROM crafting_time_upgrades",
            {},
            function(results)
                if results then
                    for _, row in ipairs(results) do
                        local k = row.crafting_id .. "|" .. row.org_group
                        TimeUpgrades[k] = tonumber(row.upgrade_level) or 0
                    end
                end
            end
        )
    end)
end)

local function timeUpgradeKey(craftingId, orgGroup)
    return craftingId .. "|" .. orgGroup
end

function GetTimeUpgradeLevel(craftingId, orgGroup)
    return TimeUpgrades[timeUpgradeKey(craftingId, orgGroup)] or 0
end

function CraftingIsTimeUpgradeEnabled()
    if not CraftingConfig then return true end
    return CraftingConfig.TimeUpgradeEnabled ~= false
end


function Native.GetOrgTimeUpgrades(mode)
    local source      = source
    local user_id     = vRP.Passport(source)
    local enabled     = CraftingIsTimeUpgradeEnabled()
    local costs       = (CraftingConfig and CraftingConfig.TimeUpgradeCosts)       or { 10000000, 15000000, 20000000 }
    local maxUpgrades = (CraftingConfig and CraftingConfig.MaxTimeUpgradeSlots)    or 3
    local reduction   = (CraftingConfig and CraftingConfig.TimeReductionPerUpgrade) or 0.02

    if not user_id or not mode then
        return {
            upgradeLevel = 0,
            maxUpgrades  = maxUpgrades,
            cost         = costs[1] or 10000000,
            reductionPer = reduction,
            enabled      = enabled
        }
    end

    local orgGroup     = GetOrgGroupForStation(user_id, mode)
    local upgradeLevel = enabled and GetTimeUpgradeLevel(mode, orgGroup) or 0
    local nextCost     = costs[upgradeLevel + 1] or costs[#costs]

    return {
        upgradeLevel = upgradeLevel,
        maxUpgrades  = maxUpgrades,
        cost         = nextCost,
        reductionPer = reduction,
        enabled      = enabled
    }
end


function Native.BuyTimeUpgrade(mode)
    local source  = source
    local user_id = vRP.Passport(source)
    if not user_id then return false end

    if not CraftingIsTimeUpgradeEnabled() then
        TriggerClientEvent("Notify", source, "negado", "O sistema de upgrades de tempo está desativado.", 5000)
        return false
    end

    local orgGroup     = GetOrgGroupForStation(user_id, mode)
    local upgradeLevel = GetTimeUpgradeLevel(mode, orgGroup)
    local maxUpgrades  = (CraftingConfig and CraftingConfig.MaxTimeUpgradeSlots)    or 3
    local costs        = (CraftingConfig and CraftingConfig.TimeUpgradeCosts)       or { 10000000, 15000000, 20000000 }
    local reduction    = (CraftingConfig and CraftingConfig.TimeReductionPerUpgrade) or 0.02

    if upgradeLevel >= maxUpgrades then
        TriggerClientEvent("Notify", source, "negado", "Limite máximo de " .. maxUpgrades .. " upgrades de tempo atingido.", 5000)
        return false
    end

    local cost          = costs[upgradeLevel + 1] or costs[#costs]
    local formattedCost = parseFormat and parseFormat(cost) or tostring(cost)
    local bank          = vRP.GetBank(source) or 0

    if bank < cost then
        TriggerClientEvent("Notify", source, "negado",
            "Saldo insuficiente. O " .. (upgradeLevel + 1) .. "º upgrade custa R$ " .. formattedCost .. ".", 6000)
        return false
    end

    vRP._PaymentFull(user_id, cost)

    local k = timeUpgradeKey(mode, orgGroup)
    TimeUpgrades[k] = (TimeUpgrades[k] or 0) + 1
    local newLevel = TimeUpgrades[k]

    exports.oxmysql:execute([[
        INSERT INTO crafting_time_upgrades (crafting_id, org_group, upgrade_level)
        VALUES (@crafting_id, @org_group, 1)
        ON DUPLICATE KEY UPDATE upgrade_level = upgrade_level + 1
    ]], { crafting_id = mode, org_group = orgGroup }, function() end)

    local totalReduction = string.format("%.2f", newLevel * reduction)
    TriggerClientEvent("Notify", source, "sucesso",
        "Upgrade " .. newLevel .. " de velocidade comprado! Redução: -" .. totalReduction .. "s por item em " .. mode .. ".", 6000)
    return true
end

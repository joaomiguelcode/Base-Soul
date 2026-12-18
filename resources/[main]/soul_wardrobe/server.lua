local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

vRP = Proxy.getInterface("vRP")
local fclient = Tunnel.getInterface("soul_wardrobe")
local func = {}
Tunnel.bindInterface("soul_wardrobe", func)

Citizen.CreateThread(function()
    exports["oxmysql"]:query([[
        CREATE TABLE IF NOT EXISTS `wardrobe_presets` (
            `id` INT(11) NOT NULL AUTO_INCREMENT,
            `user_id` INT(11) NOT NULL,
            `name` VARCHAR(50) NOT NULL,
            `components` LONGTEXT NOT NULL,
            `props` LONGTEXT NOT NULL,
            `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            INDEX `idx_user_id` (`user_id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ]])

    exports["oxmysql"]:query([[
        CREATE TABLE IF NOT EXISTS `wardrobe_slots` (
            `user_id` INT(11) NOT NULL,
            `extra_slots` INT(11) NOT NULL DEFAULT 0,
            PRIMARY KEY (`user_id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ]])
end)

local function getGroupBonus(user_id)
    local bonus = 0
    for group, slots in pairs(Config.GroupBonusSlots) do
        if vRP.HasPermission(user_id, group) or vRP.HasGroup(user_id, group) then
            bonus = bonus + slots
        end
    end
    return bonus
end

local function getMaxSlots(user_id)
    local rows = exports["oxmysql"]:query_async("SELECT extra_slots FROM wardrobe_slots WHERE user_id = ?", { user_id })
    local purchased = (rows and rows[1] and rows[1].extra_slots) or 0
    local groupBonus = getGroupBonus(user_id)
    local baseSlots = Config.DefaultSlots + groupBonus
    local total = baseSlots + purchased
    if total > Config.MaxSlots then total = Config.MaxSlots end
    return total, baseSlots
end

local function getPresets(user_id)
    local rows = exports["oxmysql"]:query_async("SELECT * FROM wardrobe_presets WHERE user_id = ? ORDER BY created_at DESC", { user_id })
    if not rows then return {} end

    local presets = {}
    for _, row in ipairs(rows) do
        table.insert(presets, {
            id = row.id,
            name = row.name,
            components = json.decode(row.components) or {},
            props = json.decode(row.props) or {},
            created = row.created_at
        })
    end
    return presets
end

function func.loadPresets()
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return {}, Config.DefaultSlots, Config.DefaultSlots end
    local maxSlots, baseSlots = getMaxSlots(user_id)
    return getPresets(user_id), maxSlots, baseSlots
end

function func.saveOutfit(name, clothingData)
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return false end

    local playerMaxSlots = getMaxSlots(user_id)
    local count = exports["oxmysql"]:query_async("SELECT COUNT(*) as total FROM wardrobe_presets WHERE user_id = ?", { user_id })
    if count and count[1] and count[1].total >= playerMaxSlots then
        return false, "limit"
    end

    local insertId = exports["oxmysql"]:insert_async("INSERT INTO wardrobe_presets (user_id, name, components, props) VALUES (?, ?, ?, ?)", {
        user_id,
        name,
        json.encode(clothingData.components or {}),
        json.encode(clothingData.props or {})
    })

    if insertId then
        local preset = {
            id = insertId,
            name = name,
            components = clothingData.components,
            props = clothingData.props,
            created = os.date("%Y-%m-%d %H:%M:%S")
        }
        return true, preset
    end

    return false
end

function func.deleteOutfit(presetId)
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return false end

    exports["oxmysql"]:executeSync("DELETE FROM wardrobe_presets WHERE id = ? AND user_id = ?", { presetId, user_id })
    return true
end

function func.renameOutfit(presetId, newName)
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return false end

    exports["oxmysql"]:executeSync("UPDATE wardrobe_presets SET name = ? WHERE id = ? AND user_id = ?", { newName, presetId, user_id })
    return true
end

function func.applyOutfit(presetId)
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return false end

    local rows = exports["oxmysql"]:query_async("SELECT * FROM wardrobe_presets WHERE id = ? AND user_id = ? LIMIT 1", { presetId, user_id })
    if not rows or not rows[1] then return false end

    local row = rows[1]
    local preset = {
        id = row.id,
        name = row.name,
        components = json.decode(row.components) or {},
        props = json.decode(row.props) or {}
    }

    return true, preset
end

function func.upgradeSlot()
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return false, "error" end

    local currentMax, baseSlots = getMaxSlots(user_id)
    if currentMax >= Config.MaxSlots then
        return false, "max_reached"
    end

    local purchasedExtra = currentMax - baseSlots
    local price = Config.SlotPrice + (purchasedExtra * Config.SlotPriceIncrement)

    if not vRP.tryFullPayment(user_id, price) then
        return false, "no_money"
    end

    exports["oxmysql"]:executeSync(
        "INSERT INTO wardrobe_slots (user_id, extra_slots) VALUES (?, 1) ON DUPLICATE KEY UPDATE extra_slots = extra_slots + 1",
        { user_id }
    )

    local newMax, newBase = getMaxSlots(user_id)
    return true, newMax, newBase
end

function func.syncClothes(clothingData)
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return false end

    local skinData = {
        ["1"] = "mask",
        ["3"] = "arms",
        ["4"] = "pants",
        ["5"] = "backpack",
        ["6"] = "shoes",
        ["7"] = "accessory",
        ["8"] = "tshirt",
        ["9"] = "vest",
        ["10"] = "decals",
        ["11"] = "torso"
    }

    local clothes = {}
    if clothingData and clothingData.components then
        for compId, data in pairs(clothingData.components) do
            local key = skinData[tostring(compId)]
            if key then
                clothes[key] = { item = data.drawable, texture = data.texture }
            end
        end
    end

    if next(clothes) then
        vRP._setUData(user_id, "Clothings", json.encode(clothes))
    end

    return true
end

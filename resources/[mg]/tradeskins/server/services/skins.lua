SkinsService = {}

local function toPlayerId(passport)
    return tostring(passport)
end

local function getSkinDisplay(skinId)
    local skin = exports.skins:getWeaponSkin(skinId)
    if not skin then
        return nil
    end

    return {
        skinId = skinId,
        name = skin.name or skinId,
        weaponModel = skin.weaponModel or "",
        imageURL = skin.imageURL or ""
    }
end

function SkinsService.GetInventory(passport)
    local playerId = toPlayerId(passport)
    local weaponMap = exports.skins:getPlayerWeaponSkins(playerId)
    local inventory = {}
    local index = {}

    if type(weaponMap) ~= "table" then
        return inventory, index
    end

    for _, skinList in pairs(weaponMap) do
        if type(skinList) == "table" then
            for _, skinId in pairs(skinList) do
                if type(skinId) == "string" and not index[skinId] then
                    local display = getSkinDisplay(skinId)
                    if display then
                        inventory[#inventory + 1] = display
                        index[skinId] = true
                    end
                end
            end
        end
    end

    table.sort(inventory, function(a, b)
        return (a.name or a.skinId) < (b.name or b.skinId)
    end)

    return inventory, index
end

function SkinsService.HasSkin(passport, skinId)
    if type(skinId) ~= "string" or skinId == "" then
        return false
    end

    local _, index = SkinsService.GetInventory(passport)
    return index[skinId] == true
end

function SkinsService.HasSkinForSameWeapon(passport, skinId)
    if type(skinId) ~= "string" or skinId == "" then
        return false, nil
    end

    local skin = exports.skins:getWeaponSkin(skinId)
    if not skin or not skin.weaponModel then
        return false, nil
    end

    local targetWeaponModel = skin.weaponModel
    local playerId = toPlayerId(passport)

    local weaponMap = exports.skins:getPlayerWeaponSkins(playerId)
    if type(weaponMap) ~= "table" then
        return false, nil
    end

    local existingSkins = weaponMap[targetWeaponModel]
    if type(existingSkins) == "table" and #existingSkins > 0 then
        return true, existingSkins[1]
    end

    return false, nil
end

function SkinsService.Transfer(fromPassport, toPassport, skinId)
    local fromId = toPlayerId(fromPassport)
    local toId = toPlayerId(toPassport)

    local removed = exports.skins:removePlayerWeaponSkin(fromId, skinId)
    if not removed then
        return false, "remove_failed"
    end

    local gave = exports.skins:givePlayerWeaponSkin(toId, skinId)
    if not gave then
        exports.skins:givePlayerWeaponSkin(fromId, skinId)
        return false, "give_failed"
    end

    return true
end

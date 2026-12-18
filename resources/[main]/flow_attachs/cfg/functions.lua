zof = {
    playersCache = {},
    hasPermission = function(user_id, perm)
        if vRP.HasGroup(user_id, perm) or vRP.CheckGroup(user_id, perm) then
            return true
        end
        return false 
    end,

    giveWeapons = function(source, weapons)
        return vRPclient._giveWeapons(source, weapons)
    end,

    getUserId = function(source)
        return vRP.Passport(source)
    end,

    tryFullPayment = function(user_id, price)
        return vRP.PaymentFull(user_id, price)
    end,

    getInventoryItemAmount = function(user_id, item)
        return vRP.ItemAmount(user_id, item)
    end,

    tryGetInventoryItem = function(user_id, item, qtd)
        return vRP.TakeItem(user_id, item, qtd)
    end,

    getUData = function(id, table)
        if not zof.playersCache[id] then
            local data = vRP.UserData(tonumber(id), table)
            zof.playersCache[id] = data or {}
        end
        return zof.playersCache[id]
    end,

    setUData = function(id, dkey, dvalue)
        zof.playersCache[id] = json.decode(dvalue)
    end,

    saveUData = function(id, dkey, dvalue)
        vRP.Query("playerdata/SetData", { Passport = tonumber(id), dkey = dkey, dvalue = dvalue, lastupdate = os.time() })
        zof.playersCache[id] = json.decode(dvalue)
    end,

}

---------------------------------------------------------------------------------
-- VRP
---------------------------------------------------------------------------------
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")
---------------------------------------------------------------------------------
-- TUNNEL
---------------------------------------------------------------------------------
src = {}
vRPclient = Tunnel.getInterface("vRP")
vCLIENT = Tunnel.getInterface("flow_attachs")
Tunnel.bindInterface("flow_attachs", src)
Proxy.addInterface("flow_attachs", src)
---------------------------------------------------------------------------------
-- ChecK Permissoes
---------------------------------------------------------------------------------
src.checkPerms = function(perms)
    local source = source
    local user_id = zof.getUserId(source)
    local next = next
    if next(perms) == nil then
        return true
    end
    for i, v in ipairs(perms) do
        if zof.hasPermission(user_id, v) then
            return true
        end
    end
    return false
end
---------------------------------------------------------------------------------
-- ChecK Payment
---------------------------------------------------------------------------------
src.checkPayment = function(price, gun)
    local source = source
    local user_id = zof.getUserId(source)
    price = tonumber(price)
    if price then
        return zof.tryFullPayment(user_id, price)
    end
    return true
end
-----------------------------------------------------------------
-- ChecK Attachs Item
-----------------------------------------------------------------
src.checkContainsAttachs = function(attachs, gun)
    local source = source
    local user_id = zof.getUserId(source)
    local itensAplicados = {}
    local todosAttachs = true
    for i, component in pairs(attachs) do
        table.insert(itensAplicados, component.attach)
        if zof.getInventoryItemAmount(user_id, attachsItens[component.type]) <= 0 then
            todosAttachs = false
        end
    end
    if todosAttachs then
        for i, component in pairs(attachs) do
            zof._tryGetInventoryItem(user_id, attachsItens[component.type], 1)
        end
    end
    return todosAttachs
end
-----------------------------------------------------------------
-- insere attachs no DB
-----------------------------------------------------------------
src.insertOrUpdate = function(atts)
    local source = source
    if not config.salvarAttachsDb then
        return
    end
    local user_id = zof.getUserId(source)
    if user_id then
        zof.setUData(user_id, "zo:attachs", json.encode(atts))
    end
end
-----------------------------------------------------------------
-- pega attachs do DB
-----------------------------------------------------------------
src.get = function(puser_id)
    local source = source
    if not config.salvarAttachsDb then
        return {}
    end
    local user_id = zof.getUserId(source)
    if puser_id then
        user_id = puser_id
    end
    local atts = zof.getUData(user_id, "zo:attachs")
    return atts
end

AddEventHandler("playerDropped", function(Reason)
    local source = source
    local Passport = vRP.Passport(source)
    if not Passport then return end
    if not zof.playersCache[Passport] then return end

    zof.saveUData(Passport, "zo:attachs", json.encode(zof.playersCache[Passport]))
end)

local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

function notifyPolicia(player,roubo,x,y,z)
    if config.framework == 'quantic' or config.framework == 'vrpex' then
        TriggerClientEvent("NotifyPush",player,{ code = 40, title = "OCORRÊNCIA", x = x, y = y, z = z, badge = "O roubo a <b>"..roubo.."</b>, dirija-se até o local e intercepte os assaltantes." })
    elseif config.framework == 'creativev5' then
        TriggerClientEvent("NotifyPush",player,{ code = 40, title = "OCORRÊNCIA", x = x, y = y, z = z, time = "Recebido às "..os.date("%H:%M"), blipColor = 22 })
    elseif config.framework == "creativev6" then
        TriggerClientEvent("NotifyPush",player,{ code = 31, title = "OCORRÊNCIA", x = x, y = y, z = z, time = "Recebido às "..os.date("%H:%M"), blipColor = 22 })
    end
end

function notify(source,tipo,text,time)
    if config.framework == 'creativev5' or config.framework == "creativev6" then
        if tipo == "success" then tipo = "success" end
        if tipo == "negado" then tipo = "alert" end
        if tipo == "important" then tipo = "important" end
    end
    TriggerClientEvent("Notify",source,tipo,text,time)
end

function getNumPolice()
    if config.framework == 'quantic' then
        return vRP.getUsersByGroup(config.permPolice)
    elseif config.framework == 'vrpex' then
        return vRP.getUsersByPermission(config.permPolice)
    elseif config.framework == 'creativev5'then
        return vRP.numPermission(config.permPolice)
    elseif config.framework == "creativev6" then
        return vRP.NumPermission(config.permPolice)
    end
end

function PlayAudio(source,sound,vol)
    if config.framework == 'creativev6' then
        TriggerClientEvent("sounds:Private",source,"crime",0.25)
    else
        TriggerClientEvent("vrp_sound:source",source,sound,vol)
    end
end

function getUserSource(user_id)
    if config.framework == 'creativev5' then
        return vRP.userSource(parseInt(user_id))
    elseif config.framework == "creativev6" then
        return vRP.Source(parseInt(user_id))
    else
        return vRP.getUserSource(parseInt(user_id))
    end
end

function getName(user_id)
    if config.framework == 'creativev5' then
        local identity = vRP.userIdentity(user_id)
        return identity.name.." "..identity.name2
    elseif config.framework == "creativev6" then
        local identity = vRP.Identity(user_id)
        return identity.name.." "..identity.name2
    else
        local identity = vRP.getUserIdentity(user_id)
        return identity.name.." "..(config.framework == 'creative' and identity.name2 or identity.firstname)
    end
end

function getUserId(source)
    if config.framework == "creativev6" then
        return vRP.Passport(source)
    else
        return vRP.getUserId(source)
    end
end

function giveInventoryItem(user_id,item,valor,status)
    if config.framework == "creativev6" then
        vRP.GiveItem(user_id,item,valor,status)
    else
        vRP.giveInventoryItem(user_id,item,valor,status)
    end
end

function tryGetInventoryItem(user_id,item,valor,status)
    if config.framework == "creativev6" then
        vRP.TakeItem(user_id,item,valor,status)
    else
        vRP.tryGetInventoryItem(user_id,item,valor,status)
    end
end

function mochilaSuporta(user_id,item,qtd)
    if config.framework == 'vrpex' then
        if vRP.getInventoryWeight(user_id) + ( vRP.getItemWeight(item) * parseInt(qtd)) <= vRP.getInventoryMaxWeight(user_id) then
            return true
        else
            return false
        end
        
    elseif config.framework == 'creativev6' then
        if (vRP.InventoryWeight(user_id) + itemWeight(item) * qtd) <= vRP.GetWeight(user_id) then
            return true
        else
            return false
        end
    else
        return vRP.mochilaSuporta(user_id,item,qtd)
    end
end

function getInventoryItemAmount(user_id,item)
    if config.framework == "creativev6" then
        return vRP.InventoryItemAmount(user_id,item)[1]
    else
        return vRP.getInventoryItemAmount(user_id,item)
    end
end

function searchTimer(user_id,time)
    if config.framework == "creativev6" then
        TriggerEvent("Wanted",getUserSource(user_id),user_id,time)
    else
        vRP.searchTimer(user_id,time)
    end
end

function spawnName(item)
    return (config.framework == 'quantic' and vRP.spawnName(item) or item)
end
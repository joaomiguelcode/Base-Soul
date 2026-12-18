local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
fclient = Tunnel.getInterface("nation_skinshop")
func = {}
Tunnel.bindInterface("nation_skinshop", func)


---------------------------------------------------------------------------
-----------------------VERIFICAÇÃO DE PERMISSÃO--------------------------
---------------------------------------------------------------------------

function func.checkPermission(permission)
    local source = source
    local user_id = vRP.getUserId(source)
    if type(permission) == "table" then
        for i, perm in pairs(permission) do
            if vRP.HasPermission(user_id, perm) then
                return true
            end
        end
        return false
    end
    return vRP.HasPermission(user_id, permission)
end


function func.tryPayClothes(value)
    local source = source
    local Passport = vRP.Passport(source)
    if value >= 0 then
        return vRP.PaymentFull(Passport, value)
    end
    return false
end


function func.updateClothes()
    local source = source
    local user_id = vRP.Passport(source)
    if user_id then
        local clothes = fclient.getCloths(source)
        if clothes then
            vRP._setUData(user_id, "Clothings", json.encode(clothes))
            return true
        end
    end
    return false
end

func.saveCurrentClothes = function(clothes) -- inserir na variavel do tunnel (server) 
    local source = source
    if source then
        local user_id =vRP.Passport(source)
        if user_id then
            vRP._setUData(user_id,"Clothings",json.encode(clothes))
        end
    end
end
--------- CREATIVE V3 ------------

function func.tryPayClothes(value)
    local source = source
    local Passport = vRP.Passport(source)
    if value >= 0 then
        if vRP.PaymentFull(Passport, value) or vRP.PaymentBank(Passport, value) or value == 0 then
            local clothes = fclient.getCloths(source)
            vRP.setUData(Passport,"Clothings",json.encode(clothes))
            -- TriggerClientEvent("updateRoupas", source, clothes)
            return true
        end
    end
    return false
end
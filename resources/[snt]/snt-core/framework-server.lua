------------------------------------------------------------------------------------------------------------------------  
-- # Framework
------------------------------------------------------------------------------------------------------------------------  

load(LoadResourceFile("vrp","lib/utils.lua"))()
load(LoadResourceFile("vrp","config/Item.lua"))()

Tunnel = module("vrp","lib/Tunnel")
Proxy = module("vrp","lib/Proxy")
Tools = module("vrp","lib/Tools")

vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

SNT_INVENTORY = exports["snt-inventory"]
SNT_VEHICLES = exports["snt-vehicles"]

------------------------------------------------------------------------------------------------------------------------  
-- # Database
------------------------------------------------------------------------------------------------------------------------ 

-- # Realizar uma query ao banco de dados.
query = function(command)
    return exports["oxmysql"]:query_async(command) or {}
end

-- # Executar um comando ao banco de dados.
execute = function(command)
    return exports["oxmysql"]:execute(command)
end

------------------------------------------------------------------------------------------------------------------------  
-- # Characters
------------------------------------------------------------------------------------------------------------------------ 

-- # Pegar o ID do personagem que o player está conectado atualmente.
getCharacterId = function(src)
    return vRP.Passport(src)
end

-- # Pegar a SOURCE de um personagem pelo ID, caso ele esteja conectado, deve retornar FALSE para personagens offline.
getCharacterSource = function(characterId)
    return vRP.Source(characterId)
end

-- # Verificar se o PED de um personagem está MORTO.
isCharacterDead = function(src)
    return (GetEntityHealth(GetPlayerPed(src)) <= 101)
end

-- # Pegar a identidade completa de um personagem pelo seu ID.
getCharacterIdentity = function(characterId)
    local identity = vRP.Identity(characterId)
    if identity then
        return {
            ["name"] = identity.name.." "..identity.name2,
            ["passport"] = characterId,
            ["identity"] = identity.phone,
            ["phone"] = identity.phone,
            ["age"] = identity.age,
        }
    end
end

-- # Verificar se um personagem tem uma ou mais permissões pelo seu ID.
hasPermission = function(characterId,permission)
    if not permission then
        return true
    end
    if type(permission) == "table" then
        for _,perm in pairs(permission) do
            if vRP.HasGroup(characterId,perm) then
                return true
            end
        end
        return false
    elseif type(permission) == "string" then
        return vRP.HasGroup(characterId,permission)
    end
    return false
end

giveCurrency = function(characterId,value,currencyType)

    if not characterId or value == nil then return end
    value = parseInt(value) if value <= 0 then return end
    if not currencyType then currencyType = "" end

    vRP.GiveBank(characterId,value)

end

------------------------------------------------------------------------------------------------------------------------  
-- # INVENTORY FUNCTIONS
------------------------------------------------------------------------------------------------------------------------ 

local vipsBonus = {
    ['Prata'] = 0.1,
    ['Ouro'] = 0.2,
    ['Platina'] = 0.3,
    ['Esmeralda'] = 0.4,
    ['Rubi'] = 0.5,
    ['Diamante'] = 0.6,
    ['Mario'] = 0.65,
    ['Lola'] = 0.65,
    ['Lolabugs'] = 0.65,
    ['Pascoa'] = 0.65,
    ['Pernalonga'] = 0.65,
    ['Praiano'] = 0.6,
    ['Kwpass'] = 0.8,
    ['Gvypass'] = 0.6,
    ['Fnaf'] = 0.6,
    ['Folia'] = 0.6,
    ['Panico'] = 0.6,
    ['Soul'] = 0.7,
}

inventoryMNG = {
    -- # adicionar um item na mochila de um personagem. essa função deve retornar "true" caso o item seja adicionado. lembre-se de implementar sua verificação de mochila cheia!
    giveItem = function(src,characterId,itemIndex,itemAmount,notify)
        local bonus = 0.0
        for permission , addBonus in pairs(vipsBonus) do
            if vRP.HasGroup(characterId, permission) and bonus < addBonus then
                bonus = addBonus
            end
        end

        itemAmount = math.max(itemAmount + (itemAmount * bonus))
        
        if (vRP.InventoryWeight(characterId) + itemWeight(itemIndex) * itemAmount) <= vRP.GetWeight(characterId) then
            vRP.GenerateItem(characterId,itemIndex,itemAmount,notify)
            return true
        end
        TriggerClientEvent("Notify",src,"negado","Sem espaço na mochila.",5000)
        return false
    end,
   
}

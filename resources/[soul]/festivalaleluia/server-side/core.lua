-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
FestivalAleluia = {}
Tunnel.bindInterface("festivalaleluia_gift", FestivalAleluia)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONFIG
-----------------------------------------------------------------------------------------------------------------------------------------
local GiftConfig = {
    type = "collection",
    
    item = "",
    amount = 0,
    
    collectionItem = "aleluiadolphin",
    collectionAmount = 1
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- PREPARES
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("festivalaleluia/CheckClaim", "SELECT * FROM festivalaleluia_gifts WHERE Passport = @Passport")
vRP.Prepare("festivalaleluia/RegisterClaim", "INSERT INTO festivalaleluia_gifts (Passport, claimed_at) VALUES (@Passport, @claimed_at)")
vRP.Prepare("festivalaleluia/DeleteClaim", "DELETE FROM festivalaleluia_gifts WHERE Passport = @Passport")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLAIM GIFT
-----------------------------------------------------------------------------------------------------------------------------------------
function FestivalAleluia.ClaimGift()
    local source = source
    local Passport = vRP.Passport(source)
    
    if not Passport then
        return false, "Erro ao identificar seu passaporte."
    end
    
    local checkClaim = vRP.Query("festivalaleluia/CheckClaim", { Passport = Passport })
    
    if checkClaim[1] then
        return false, "Você já resgatou seu presente do Festival Aleluia!"
    end
    
    local success = false
    local itemName = ""
    local itemQty = 0
    
    if GiftConfig.type == "collection" then
        success = exports['dn_collections']:GiveCollectionItem(
            Passport, 
            GiftConfig.collectionItem, 
            GiftConfig.collectionAmount
        )
        itemName = GiftConfig.collectionItem
        itemQty = GiftConfig.collectionAmount
        
        if not success then
            return false, "Erro ao entregar o item da coleção. Tente novamente!"
        end
    else
        if not vRP.MaxItens(Passport, GiftConfig.item, GiftConfig.amount) then
            return false, "Você não tem espaço suficiente no inventário!"
        end
        
        vRP.GenerateItem(Passport, GiftConfig.item, GiftConfig.amount, true)
        success = true
        itemName = GiftConfig.item
        itemQty = GiftConfig.amount
    end
    
    if success then
        vRP.Query("festivalaleluia/RegisterClaim", {
            Passport = Passport,
            claimed_at = os.time()
        })
        
        local Identity = vRP.Identity(Passport)
        local playerName = Identity and (Identity.name .. " " .. Identity.name2) or "Desconhecido"

        
        TriggerClientEvent("Notify", source, "soul", "Festival Aleluia na Soul.<br>Deixamos uma lembrancinha exclusiva pra sua coleção.",  10000)
        
        return true, ""
    else
        return false, "Erro ao processar o presente. Contate um administrador!"
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHARACTERCHOSEN
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("CharacterChosen", function(Passport, source, firstSpawn)
    if Passport and source then
        local checkClaim = vRP.Query("festivalaleluia/CheckClaim", { Passport = Passport })
        
        if checkClaim[1] then
            TriggerClientEvent("festivalaleluia_gift:UpdateStatus", source, true)
        else
            TriggerClientEvent("festivalaleluia_gift:UpdateStatus", source, false)
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RESET
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("resetpresente", function(source, args)
    local Passport = vRP.Passport(source)
    
    if Passport and vRP.HasGroup(Passport, "Admin", 1) then
        if args[1] then
            local targetPassport = parseInt(args[1])
            
            vRP.Query("festivalaleluia/DeleteClaim", { Passport = targetPassport })
            
            local targetSource = vRP.Source(targetPassport)
            if targetSource then
                TriggerClientEvent("festivalaleluia_gift:UpdateStatus", targetSource, false)
            end
            
            TriggerClientEvent("Notify", source, "soul", "Presente resetado para o passaporte " .. targetPassport .. "!", 5000)
        else
            TriggerClientEvent("Notify", source, "soul", "Use: /resetpresente [passaporte]", 5000)
        end
    end
end)

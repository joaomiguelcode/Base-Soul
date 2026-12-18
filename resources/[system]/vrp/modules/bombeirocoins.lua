-----------------------------------------------------------------------------------------------------------------------------------------
-- BOMBEIRO COINS
-----------------------------------------------------------------------------------------------------------------------------------------
local BombeiroCoinsInterval = BombeiroCoinsInterval or 3600
local BombeiroCoinsByCount = BombeiroCoinsByCount or { [1] = 2, [2] = 2 }
local BombeiroCoinsKey = "BombeiroCoins"

-----------------------------------------------------------------------------------------------------------------------------------------
-- GETBOMBEIROCOINS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.GetBombeiroCoins(Passport)
    local data = vRP.UserData(Passport, BombeiroCoinsKey)
    if type(data) == "number" then
        return data
    end
    return 0
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADDBOMBEIROCOINS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.AddBombeiroCoins(Passport, amount)
    amount = parseInt(amount)
    if amount == 0 then return end
    local current = vRP.GetBombeiroCoins(Passport)
    local newAmount = current + amount
    if newAmount < 0 then newAmount = 0 end
    vRP.Query("playerdata/SetData", { Passport = Passport, dkey = BombeiroCoinsKey, dvalue = json.encode(newAmount) })
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- REMOVEBOMBEIROCOINS / PAYMENTBOMBEIROCOINS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.RemoveBombeiroCoins(Passport, amount)
    amount = parseInt(amount)
    if amount <= 0 then return false end
    local current = vRP.GetBombeiroCoins(Passport)
    if current < amount then return false end
    vRP.AddBombeiroCoins(Passport, -amount)
    return true
end

function vRP.PaymentBombeiroCoins(Passport, amount)
    return vRP.RemoveBombeiroCoins(Passport, amount)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- LOOP DE PAGAMENTO
-----------------------------------------------------------------------------------------------------------------------------------------
-- CreateThread(function()
--     while true do
--         Wait(BombeiroCoinsInterval * 1000)
--         local _, bombeiroCount = vRP.NumPermission("Bombeiro", nil, true)
--         local tier = bombeiroCount < 20 and 1 or 2
--         local coinsPerCycle = BombeiroCoinsByCount[tier] or 1

--         if Groups and Groups["Bombeiro"] and Groups["Bombeiro"]["Service"] then
--             for Passport, _ in pairs(Groups["Bombeiro"]["Service"]) do
--                 if vRP.HasGroup(Passport, "Bombeiro") and vRP.HasService(Passport, "Bombeiro") and not vRP.HasAction(Passport) then
--                     vRP.AddBombeiroCoins(Passport, coinsPerCycle)
--                     local source = vRP.Source(Passport)
--                     if source then
--                         TriggerClientEvent("Notify", source, "sucess", "Você recebeu " .. coinsPerCycle .. " Bombeiro Coins.", false, 5000)
--                         TriggerClientEvent("sounds:Private", source, "soundwin", 0.3)
--                     end
--                 end
--             end
--         end
--     end
-- end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO /coinsbombeiro
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("coinsb", function(source)
    if source == 0 then return end
    local Passport = vRP.Passport(source)
    if not Passport then return end
    if not vRP.HasGroup(Passport, "Bombeiro") then
        TriggerClientEvent("Notify", source, "negado", "Apenas bombeiros podem usar este comando.", false, 5000)
        return
    end
    local amount = vRP.GetBombeiroCoins(Passport)
    TriggerClientEvent("Notify", source, "sucess", "Você possui <b>" .. (amount or 0) .. "</b> Bombeiro Coins.", false, 5000)
end, false)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO /resetbombeirocoin [id]
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("resetbombeirocoin", function(source, args)
    if source == 0 then return end
    local Passport = vRP.Passport(source)
    if not Passport then return end
    if not vRP.HasPermission(Passport, "Clevel") then
        TriggerClientEvent("Notify", source, "negado", "Sem permissão.", false, 5000)
        return
    end
    local targetId = args[1] and parseInt(args[1])
    if targetId and targetId > 0 then
        vRP.Query("playerdata/SetData", { Passport = targetId, dkey = BombeiroCoinsKey, dvalue = json.encode(0) })
        TriggerClientEvent("Notify", source, "sucess", "Bombeiro Coins do ID " .. targetId .. " foram zeradas.", false, 5000)
    else
        vRP.Query("playerdata/ResetPoliceCoins", { dkey = BombeiroCoinsKey })
        TriggerClientEvent("Notify", source, "sucess", "Bombeiro Coins de todos os jogadores foram zeradas.", false, 5000)
    end
end, false)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO /vbombeirocoin [id]
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("vbombeirocoin", function(source, args)
    if source == 0 then return end
    local Passport = vRP.Passport(source)
    if not Passport then return end
    if not vRP.HasPermission(Passport, "Clevel") then
        TriggerClientEvent("Notify", source, "negado", "Sem permissão.", false, 5000)
        return
    end
    local targetId = args[1] and parseInt(args[1])
    if not targetId or targetId <= 0 then
        TriggerClientEvent("Notify", source, "negado", "Uso: /vbombeirocoin [id]", false, 5000)
        return
    end
    local amount = vRP.GetBombeiroCoins(targetId)
    TriggerClientEvent("Notify", source, "sucess", "ID <b>" .. targetId .. "</b> possui <b>" .. (amount or 0) .. "</b> Bombeiro Coins.", false, 5000)
end, false)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO /addbombeirocoin [id] [quantidade]
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("addbombeirocoin", function(source, args)
    if source == 0 then return end
    local Passport = vRP.Passport(source)
    if not Passport then return end
    if not vRP.HasPermission(Passport, "Clevel") then
        TriggerClientEvent("Notify", source, "negado", "Sem permissão.", false, 5000)
        return
    end
    local targetId = args[1] and parseInt(args[1])
    local amount = args[2] and parseInt(args[2])
    if not targetId or targetId <= 0 or not amount or amount <= 0 then
        TriggerClientEvent("Notify", source, "negado", "Uso: /addbombeirocoin [id] [quantidade]", false, 5000)
        return
    end
    vRP.AddBombeiroCoins(targetId, amount)
    TriggerClientEvent("Notify", source, "sucess", "Adicionado <b>" .. amount .. "</b> Bombeiro Coins ao ID <b>" .. targetId .. "</b>.", false, 5000)
end, false)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO /rembombeirocoin [id] [quantidade]
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("rembombeirocoin", function(source, args)
    if source == 0 then return end
    local Passport = vRP.Passport(source)
    if not Passport then return end
    if not vRP.HasPermission(Passport, "Clevel") then
        TriggerClientEvent("Notify", source, "negado", "Sem permissão.", false, 5000)
        return
    end
    local targetId = args[1] and parseInt(args[1])
    local amount = args[2] and parseInt(args[2])
    if not targetId or targetId <= 0 or not amount or amount <= 0 then
        TriggerClientEvent("Notify", source, "negado", "Uso: /rembombeirocoin [id] [quantidade]", false, 5000)
        return
    end
    local success = vRP.RemoveBombeiroCoins(targetId, amount)
    if not success then
        local current = vRP.GetBombeiroCoins(targetId)
        TriggerClientEvent("Notify", source, "negado", "ID <b>" .. targetId .. "</b> possui apenas <b>" .. current .. "</b> Bombeiro Coins.", false, 5000)
        return
    end
    TriggerClientEvent("Notify", source, "sucess", "Removido <b>" .. amount .. "</b> Bombeiro Coins do ID <b>" .. targetId .. "</b>.", false, 5000)
end, false)

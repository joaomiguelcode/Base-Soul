-----------------------------------------------------------------------------------------------------------------------------------------
-- POLICE COINS
-----------------------------------------------------------------------------------------------------------------------------------------
local PoliceCoinsInterval = PoliceCoinsInterval or 3600
local PoliceCoinsByCount = PoliceCoinsByCount or { [1] = 2, [2] = 1 }
local PoliceCoinsKey = "PoliceCoins"

-----------------------------------------------------------------------------------------------------------------------------------------
-- GETPOLICECOINS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.GetPoliceCoins(Passport)
    local data = vRP.UserData(Passport, PoliceCoinsKey)
    if type(data) == "number" then
        return data
    end
    return 0
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADDPOLICECOINS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.AddPoliceCoins(Passport, amount)
    amount = parseInt(amount)
    if amount == 0 then return end
    local current = vRP.GetPoliceCoins(Passport)
    local newAmount = current + amount
    if newAmount < 0 then newAmount = 0 end
    vRP.Query("playerdata/SetData", { Passport = Passport, dkey = PoliceCoinsKey, dvalue = json.encode(newAmount) })
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- REMOVEPOLICECOINS / PAYMENTPOLICECOINS 
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.RemovePoliceCoins(Passport, amount)
    amount = parseInt(amount)
    if amount <= 0 then return false end
    local current = vRP.GetPoliceCoins(Passport)
    if current < amount then return false end
    vRP.Query("playerdata/SetData", { Passport = Passport, dkey = PoliceCoinsKey, dvalue = json.encode(current - amount) })
    return true
end

function vRP.PaymentPoliceCoins(Passport, amount)
    return vRP.RemovePoliceCoins(Passport, amount)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- LOOP DE PAGAMENTO 
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
    while true do
        Wait(PoliceCoinsInterval * 1000)
        local _, policeCount = vRP.NumPermission("Police", nil, true)
        local tier = policeCount < 20 and 1 or 2
        local coinsPerCycle = PoliceCoinsByCount[tier] or 1

        if Groups and Groups["Police"] and Groups["Police"]["Service"] then
            for Passport, _ in pairs(Groups["Police"]["Service"]) do
                if vRP.HasGroup(Passport, "Police") and vRP.HasService(Passport, "Police") and not vRP.HasAction(Passport) then
                    vRP.AddPoliceCoins(Passport, coinsPerCycle)
                    local source = vRP.Source(Passport)
                    if source then
                        TriggerClientEvent("Notify", source, "sucess", "Você recebeu " .. coinsPerCycle .. " Police Coins.", false, 5000)
                        TriggerClientEvent("sounds:Private", source, "soundwin", 0.3)
                    end
                end
            end
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO /coins
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("coins", function(source)
    if source == 0 then return end
    local Passport = vRP.Passport(source)
    if not Passport then return end
    if not vRP.HasGroup(Passport, "Police") then
        TriggerClientEvent("Notify", source, "negado", "Apenas policiais podem usar este comando.", false, 5000)
        return
    end
    local amount = vRP.GetPoliceCoins(Passport)
    TriggerClientEvent("Notify", source, "sucess", "Você possui <b>" .. (amount or 0) .. "</b> Police Coins.", false, 5000)
end, false)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO /resetpolicecoins [id]
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("resetpolicecoins", function(source, args, rawCommand)
    if source == 0 then return end
    local Passport = vRP.Passport(source)
    if not Passport then return end
    if not vRP.HasPermission(Passport, "Clevel") then
        TriggerClientEvent("Notify", source, "negado", "Sem permissão.", false, 5000)
        return
    end
    local targetId = args[1] and parseInt(args[1])
    if targetId and targetId > 0 then
        vRP.Query("playerdata/SetData", { Passport = targetId, dkey = PoliceCoinsKey, dvalue = json.encode(0) })
        TriggerClientEvent("Notify", source, "sucess", "Police Coins do ID " .. targetId .. " foram zeradas.", false, 5000)
    else
        vRP.Query("playerdata/ResetPoliceCoins", { dkey = PoliceCoinsKey })
        TriggerClientEvent("Notify", source, "sucess", "Police Coins de todos os jogadores foram zeradas.", false, 5000)
    end
end, false)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO /vpolicecoin [id]
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("vpolicecoin", function(source, args, rawCommand)
    if source == 0 then return end
    local Passport = vRP.Passport(source)
    if not Passport then return end
    if not vRP.HasPermission(Passport, "Clevel") then
        TriggerClientEvent("Notify", source, "negado", "Sem permissão.", false, 5000)
        return
    end
    local targetId = args[1] and parseInt(args[1])
    if not targetId or targetId <= 0 then
        TriggerClientEvent("Notify", source, "negado", "Uso: /vpolicecoin [id]", false, 5000)
        return
    end
    local amount = vRP.GetPoliceCoins(targetId)
    TriggerClientEvent("Notify", source, "sucess", "ID <b>" .. targetId .. "</b> possui <b>" .. (amount or 0) .. "</b> Police Coins.", false, 5000)
end, false)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO /addpolicecoin [id] [quantidade]
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("addpolicecoin", function(source, args, rawCommand)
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
        TriggerClientEvent("Notify", source, "negado", "Uso: /addpolicecoin [id] [quantidade]", false, 5000)
        return
    end
    vRP.AddPoliceCoins(targetId, amount)
    TriggerClientEvent("Notify", source, "sucess", "Adicionado <b>" .. amount .. "</b> Police Coins ao ID <b>" .. targetId .. "</b>.", false, 5000)
end, false)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO /rempolicecoin [id] [quantidade]
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("rempolicecoin", function(source, args, rawCommand)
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
        TriggerClientEvent("Notify", source, "negado", "Uso: /rempolicecoin [id] [quantidade]", false, 5000)
        return
    end
    local success = vRP.RemovePoliceCoins(targetId, amount)
    if not success then
        local current = vRP.GetPoliceCoins(targetId)
        TriggerClientEvent("Notify", source, "negado", "ID <b>" .. targetId .. "</b> possui apenas <b>" .. current .. "</b> Police Coins.", false, 5000)
        return
    end
    TriggerClientEvent("Notify", source, "sucess", "Removido <b>" .. amount .. "</b> Police Coins do ID <b>" .. targetId .. "</b>.", false, 5000)
end, false)

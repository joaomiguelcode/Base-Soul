-----------------------------------------------------------------------------------------------------------------------------------------
-- PARAMEDIC COINS
-----------------------------------------------------------------------------------------------------------------------------------------
local ParamedicCoinsInterval = ParamedicCoinsInterval or 3600
local ParamedicCoinsByCount = ParamedicCoinsByCount or { [1] = 2, [2] = 3 }
local ParamedicCoinsKey = "ParamedicCoins"

-----------------------------------------------------------------------------------------------------------------------------------------
-- GETPARAMEDICCOINS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.GetParamedicCoins(Passport)
    local data = vRP.UserData(Passport, ParamedicCoinsKey)
    if type(data) == "number" then
        return data
    end
    return 0
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADDPARAMEDICCOINS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.AddParamedicCoins(Passport, amount)
    amount = parseInt(amount)
    if amount == 0 then return end
    local current = vRP.GetParamedicCoins(Passport)
    local newAmount = current + amount
    if newAmount < 0 then newAmount = 0 end
    vRP.Query("playerdata/SetData", { Passport = Passport, dkey = ParamedicCoinsKey, dvalue = json.encode(newAmount) })
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- REMOVEPARAMEDICCOINS / PAYMENTPARAMEDICCOINS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.RemoveParamedicCoins(Passport, amount)
    amount = parseInt(amount)
    if amount <= 0 then return false end
    local current = vRP.GetParamedicCoins(Passport)
    if current < amount then return false end
    vRP.AddParamedicCoins(Passport, -amount)
    return true
end

function vRP.PaymentParamedicCoins(Passport, amount)
    return vRP.RemoveParamedicCoins(Passport, amount)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- LOOP DE PAGAMENTO
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
    while true do
        Wait(ParamedicCoinsInterval * 1000)
        local _, paramedicCount = vRP.NumPermission("Paramedic01", nil, true)
        local tier = paramedicCount < 5 and 1 or 2
        local coinsPerCycle = ParamedicCoinsByCount[tier] or 1

        if Groups and Groups["Paramedic01"] and Groups["Paramedic01"]["Service"] then
            for Passport, _ in pairs(Groups["Paramedic01"]["Service"]) do
                if vRP.HasGroup(Passport, "Paramedic01") and vRP.HasService(Passport, "Paramedic01") and not vRP.HasAction(Passport) then
                    vRP.AddParamedicCoins(Passport, coinsPerCycle)
                    local source = vRP.Source(Passport)
                    if source then
                        TriggerClientEvent("Notify", source, "sucess", "Você recebeu " .. coinsPerCycle .. " Paramedic Coins.", false, 5000)
                        TriggerClientEvent("sounds:Private", source, "soundwin", 0.3)
                    end
                end
            end
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO /coinsparamedic
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("coinsh", function(source)
    if source == 0 then return end
    local Passport = vRP.Passport(source)
    if not Passport then return end
    if not vRP.HasGroup(Passport, "Paramedic01") then
        TriggerClientEvent("Notify", source, "negado", "Apenas paramédicos podem usar este comando.", false, 5000)
        return
    end
    local amount = vRP.GetParamedicCoins(Passport)
    TriggerClientEvent("Notify", source, "sucess", "Você possui <b>" .. (amount or 0) .. "</b> Paramedic Coins.", false, 5000)
end, false)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO /resetparamediccoin [id]
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("resetparamediccoin", function(source, args)
    if source == 0 then return end
    local Passport = vRP.Passport(source)
    if not Passport then return end
    if not vRP.HasPermission(Passport, "Clevel") then
        TriggerClientEvent("Notify", source, "negado", "Sem permissão.", false, 5000)
        return
    end
    local targetId = args[1] and parseInt(args[1])
    if targetId and targetId > 0 then
        vRP.Query("playerdata/SetData", { Passport = targetId, dkey = ParamedicCoinsKey, dvalue = json.encode(0) })
        TriggerClientEvent("Notify", source, "sucess", "Paramedic Coins do ID " .. targetId .. " foram zeradas.", false, 5000)
    else
        vRP.Query("playerdata/ResetPoliceCoins", { dkey = ParamedicCoinsKey })
        TriggerClientEvent("Notify", source, "sucess", "Paramedic Coins de todos os jogadores foram zeradas.", false, 5000)
    end
end, false)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO /vparamediccoin [id]
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("vparamediccoin", function(source, args)
    if source == 0 then return end
    local Passport = vRP.Passport(source)
    if not Passport then return end
    if not vRP.HasPermission(Passport, "Clevel") then
        TriggerClientEvent("Notify", source, "negado", "Sem permissão.", false, 5000)
        return
    end
    local targetId = args[1] and parseInt(args[1])
    if not targetId or targetId <= 0 then
        TriggerClientEvent("Notify", source, "negado", "Uso: /vparamediccoin [id]", false, 5000)
        return
    end
    local amount = vRP.GetParamedicCoins(targetId)
    TriggerClientEvent("Notify", source, "sucess", "ID <b>" .. targetId .. "</b> possui <b>" .. (amount or 0) .. "</b> Paramedic Coins.", false, 5000)
end, false)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO /addparamediccoin [id] [quantidade]
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("addparamediccoin", function(source, args)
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
        TriggerClientEvent("Notify", source, "negado", "Uso: /addparamediccoin [id] [quantidade]", false, 5000)
        return
    end
    vRP.AddParamedicCoins(targetId, amount)
    TriggerClientEvent("Notify", source, "sucess", "Adicionado <b>" .. amount .. "</b> Paramedic Coins ao ID <b>" .. targetId .. "</b>.", false, 5000)
end, false)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO /remparamediccoin [id] [quantidade]
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("remparamediccoin", function(source, args)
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
        TriggerClientEvent("Notify", source, "negado", "Uso: /remparamediccoin [id] [quantidade]", false, 5000)
        return
    end
    local success = vRP.RemoveParamedicCoins(targetId, amount)
    if not success then
        local current = vRP.GetParamedicCoins(targetId)
        TriggerClientEvent("Notify", source, "negado", "ID <b>" .. targetId .. "</b> possui apenas <b>" .. current .. "</b> Paramedic Coins.", false, 5000)
        return
    end
    TriggerClientEvent("Notify", source, "sucess", "Removido <b>" .. amount .. "</b> Paramedic Coins do ID <b>" .. targetId .. "</b>.", false, 5000)
end, false)

-----------------------------------------------------------------------------------------------------------------------------------------
-- RACE COINS 
-----------------------------------------------------------------------------------------------------------------------------------------
local RaceCoinsKey = "RaceCoins"

local function SetRaceCoinsSync(Passport, newAmount)
    exports["oxmysql"]:executeSync("REPLACE INTO playerdata(Passport,dkey,dvalue) VALUES(@Passport,@dkey,@dvalue)", {
        Passport = Passport,
        dkey = RaceCoinsKey,
        dvalue = json.encode(newAmount)
    })
end

function vRP.GetRaceCoins(Passport)
    if not Passport then return 0 end
    local infos = vRP.query("racecoins/get", { Passport = Passport })
    if infos and infos[1] and infos[1].dvalue then
        local data = json.decode(infos[1].dvalue)
        if type(data) == "number" then
            return data
        end
    end
    return 0
end

function vRP.RemRaceCoins(Passport, Amount)
    if not Passport then return false end
    local coins = vRP.GetRaceCoins(Passport)
    if coins >= Amount then
        local newAmount = coins - parseInt(Amount)
        if newAmount < 0 then newAmount = 0 end
        SetRaceCoinsSync(Passport, newAmount)
        return true
    end
    return false
end

function vRP.AddRaceCoins(Passport, Amount)
    if not Passport or not Amount then return false end
    local current = vRP.GetRaceCoins(Passport)
    local newAmount = current + parseInt(Amount)
    if newAmount < 0 then newAmount = 0 end
    SetRaceCoinsSync(Passport, newAmount)
    return true
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- REMOVERACECOINS / PAYMENTRACECOINS (alias para compatibilidade)
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.RemoveRaceCoins(Passport, amount)
    return vRP.RemRaceCoins(Passport, amount)
end

function vRP.PaymentRaceCoins(Passport, amount)
    return vRP.RemRaceCoins(Passport, amount)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO /resetracecoins
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("resetracecoins", function(source)
    if source == 0 then return end
    local Passport = vRP.Passport(source)
    if not Passport then return end
    if not vRP.HasPermission(Passport, "Clevel") then
        TriggerClientEvent("Notify", source, "negado", "Sem permissão.", false, 5000)
        return
    end
    vRP.Query("playerdata/ResetPoliceCoins", { dkey = "RaceCoins" })
    TriggerClientEvent("Notify", source, "sucess", "Race Coins de todos os jogadores foram zerados.", false, 5000)
end, false)

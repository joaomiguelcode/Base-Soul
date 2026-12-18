RegisterCommand("resetracecoins", function(source)
    if source == 0 then return end

    local Passport = vRP.Passport(source)
    if not Passport then return end

    if not vRP.HasPermission(Passport, "Clevel") then
        TriggerClientEvent("Notify", source, "negado", "Sem permissão para executar este comando.", false, 4000)
        return
    end

    exports["oxmysql"]:execute(
        "UPDATE playerdata SET dvalue = '0' WHERE dkey = 'RaceCoins'",
        {},
        function()
            local adminName = vRP.FullName(source) or "Admin"
            TriggerClientEvent("Notify", source, "sucess", "Race Coins de todos os jogadores foram zeradas.", false, 5000)
            print("^3[misc/resetracecoins] ^7" .. adminName .. " (ID: " .. tostring(Passport) .. ") zerou todas as Race Coins.")
        end
    )
end, false)

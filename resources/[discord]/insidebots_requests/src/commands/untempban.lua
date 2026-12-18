registerCommand("untempban", function(args)
    local targetID = parseInt(args[1])
    if targetID <= 0 then
        return
    end

    local Identity = vRP.Identity(targetID)
    if not Identity then
        print("^3[AVISO]^0 Nenhuma identidade encontrada para o passaporte " .. targetID .. ".")
        return
    end

    local license = Identity["license"]
    if not license then
        print("^3[AVISO]^0 License não encontrada para o passaporte " .. targetID .. ".")
        return
    end

    vRP._BanTokens(license, 0)
    print("^2[INFO]^0 Banimento temporário removido do passaporte " .. targetID .. " (license: " .. license .. ").")
end)

registerCommand("amarracao", function(args)
    local targetID = parseInt(args[1])
    local tipo = parseInt(args[2])
    local dias = parseInt(args[3])
    local multa = parseInt(args[4] or 0)

    if targetID <= 0 or (tipo ~= 1 and tipo ~= 2) or dias <= 0 or multa < 0 then
        return
    end

    local success, applied = pcall(function()
        return exports["misc"]:ApplyPunicao(targetID, tipo, 0, dias)
    end)

    if not success then
        print("^1[ERRO]^0 Falha ao aplicar punição via misc:ApplyPunicao.")
        return
    end

    if not applied then
        print("^3[AVISO]^0 misc:ApplyPunicao retornou falso para o passaporte " .. targetID .. ".")
        return
    end

    if multa > 0 then
        if GetResourceState("bank") ~= "started" then
            print("^1[ERRO]^0 Resource ^2bank^0 não está iniciado; multa da amarração não aplicada.")
            return
        end
        local okFine, errFine = pcall(function()
            local valor = math.floor(multa)
            local jurosDia = math.max(1, math.floor(valor * 0.15))
            exports.bank:createFine(targetID, "Multa por amarração (punição)", valor, "7d", jurosDia)
        end)
        if okFine then
            print("^2[INFO]^0 Multa (bank) aplicada ao passaporte " .. targetID .. ": $" .. multa .. ".")
        else
            print("^1[ERRO]^0 Falha ao aplicar multa (exports.bank:createFine): " .. tostring(errFine))
        end
    end
end)

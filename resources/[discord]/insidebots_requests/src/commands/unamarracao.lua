registerCommand("unamarracao", function(args)
    local targetID = parseInt(args[1])

    if targetID <= 0 then
        return
    end

    local success, removed = pcall(function()
        return exports["misc"]:RemovePunicao(targetID)
    end)

    if not success then
        print("^1[ERRO]^0 Falha ao remover punição via misc:RemovePunicao.")
        return
    end

    if not removed then
        print("^3[AVISO]^0 misc:RemovePunicao retornou falso para o passaporte " .. targetID .. ".")
        return
    end

    print("^2[INFO]^0 Amarração removida do passaporte " .. targetID .. ".")
end)

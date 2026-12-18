cfg = {}

-- configurações gerais
cfg.debug = true

-- configurações do SQL
cfg.sqlType = 'oxmysql' -- ghmattimysql / oxmysql / mysql-async
cfg.userTable = "characters" -- tabela que vai guardar as informações do booster
cfg.userColumn = "id" -- coluna do id do player, referente a tabela acima

cfg.lang = {
    -- titulo da interface (@jogador irá ser substituído pelo nome do player)
    titulo = "Olá, Cidadão",
    -- texto da interface
    texto = "Obrigado por confiar em nossa cidade e fortalecer com um boost! Aqui, você poderá coletar um carro como recompensa e forma de agradecimento.",
    -- logo da interface
    logo = "https://media.discordapp.net/attachments/889232650496254013/1451446481612574807/LOGO_Soul_512x512_Transparente_-_by_Design_Ideal.png?ex=6946345f&is=6944e2df&hm=f05c6b1ea016ebf41d93edcc2f94efe75b6d11d3ed97d7156c70956000b8e6ab&=&format=webp&quality=lossless&width=563&height=563"
}

cfg.role = {
    ["Booster"] = "971176792243179531" -- NOME DO GRUPO (DENTRO DO JOGO, groups.lua) - ID DO CARGO NO DISCORD
}

-- Lista dos carros (Limite de 5 carros)
cfg.carros = {
    ["Annis Specter C15 Booster"] = {
        normalName = "UPSOULBOOSTER",
        kidName = "UPBOOSTERSMALL"
    },
    ["Ubermacht GS800F Booster"] = {
        normalName = "UP800F",
        kidName = "UP800fsmall"
    },
    ["Ubermacht 6RS Booster"] = {
        normalName = "UP6RSBOOSTER",
        kidName = "UP6RSSM"
    },
    ["Nagasaki TT Booster"] = {
        normalName = "UPTTRBOOSTER",
        kidName = "UPTTRSM"
    },
}


-- FUNÇÃO DE PEGAR SOURCE
cfg.getUserSource = function(player)
    return vRP.Source(player)
end

-- FUNÇÃO DE PEGAR ID
cfg.getUserId = function(player)
    return vRP.Passport(player)
end

-- PERMISSÃO DO GRUPO DE BOOSTER
cfg.hasBoosterPermission = function(user_id)
    return vRP.HasPermission(user_id, "Booster")
end

-- FUNÇÃO DE PEGAR NOME DO JOGADOR
cfg.getAllName = function(user_id)
    return vRP.Identity(user_id).name.." "..vRP.Identity(user_id).name2
end

-- FUNÇÃO DE DAR O BOOSTER
cfg.giveRewards = function(user_id, car, kid)
    local source = cfg.getUserSource(user_id)
	local x,y,z = vCLIENT.getPosition(source)

    vRP.SetPermission(user_id, getBoosterRole())

	TriggerClientEvent("Notify",source,"sucesso","Você coletou suas recompensas de booster!<br>Obrigado por colaborar com a <b>SOUL</b> :)")

    exports["vrp"]:Embed("givereward",
        "**Comando:** Booster Ativado" ..
        "\n**Passaporte:** " .. user_id ..
        "\n**Nome:** " .. cfg.getAllName(user_id) ..
        "\n**Carro:** " .. car ..
        "\n**Ped Criança:** " .. (kid and "Sim" or "Não") ..
        "\n**Local:** " .. x .. ", " .. y .. ", " .. z ..
        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S")
    )

    return true
end

-- FUNÇÃO DE REMOVER O BOOSTER
cfg.removeRewards = function(user_id)
    local source = cfg.getUserSource(user_id)
    local x,y,z = vCLIENT.getPosition(source)

    vRP.RemovePermission(user_id, getBoosterRole())

    TriggerClientEvent("Notify",source,"negado","Seu privilégio de booster acabou, seus direitos foram revogados.")

    exports["vrp"]:Embed("removerewards",
        "**Comando:** Booster Removido" ..
        "\n**Passaporte:** " .. user_id ..
        "\n**Nome:** " .. cfg.getAllName(user_id) ..
        "\n**Carro:** " .. (getBoosterCar(user_id) or "Nenhum") ..
        "\n**Local:** " .. x .. ", " .. y .. ", " .. z ..
        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S")
    )

    return true
end

AddEventHandler('CharacterChosen', function(Passport, source, firstSpawn)
    if Passport and source then
        SetTimeout(10000, function()
            local playerSource = cfg.getUserSource(Passport)
            if playerSource then
                if not firstSpawn then
                    src.removeBoosterRewards(Passport)
                end
            end
        end)
    end
end)
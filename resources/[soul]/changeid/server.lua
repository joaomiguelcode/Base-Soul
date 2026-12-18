local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

vCLIENT = Tunnel.getInterface(GetCurrentResourceName())
SendWebhookMessage = function(webhook,message) if webhook ~= nil and webhook ~= '' then PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({content = message}), { ['Content-Type'] = 'application/json' }) end end


vRP.Prepare("Woods/deletesrvdatas","DELETE FROM vrp_srv_data WHERE dkey = @oldkey")
vRP.Prepare("Woods/settabletdata","UPDATE snt_tablets SET members = @members WHERE name = @name")

function clearid(oldid)
    for k, v in pairs(config.tables) do
        exports["oxmysql"]:execute("DELETE FROM "..v.nameTable.." WHERE "..v.primaryIdentifier.." = @oldid", {oldid = oldid})
        print("DELETE FROM "..v.nameTable.." WHERE "..v.primaryIdentifier.." = @oldid"..' Executado')
    end
end

RegisterCommand('trocarid',function(source,args)
    local Passport = vRP.Passport(source)
    if vRP.HasGroup(Passport,'Admin',1) then
        local inputDialog = vCLIENT.inputDialog(source, "Trocar ID", {
            {
                type = 'number',
                label = 'Atual ID:',
                required = true
            },
            {
                type = 'checkbox',
                label = 'Usar próximo ID disponível (1 após o último criado)',
                default = false
            },
            {
                type = 'number',
                label = 'Novo ID:',
                description = 'Deixe em branco se marcou a opção acima',
                required = false
            }
        })

        if inputDialog then
            local oldid = parseInt(inputDialog[1])
            local useAutoIncrement = inputDialog[2] == true
            local newid

            if not useAutoIncrement then
                newid = parseInt(inputDialog[3])
                if not newid or newid < 1 then
                    TriggerClientEvent('Notify', source, 'negado', 'Informe um Novo ID válido (maior que 0).', 5000)
                    return
                end
            end

            local nsource = vRP.Source(oldid)
            if nsource then
                DropPlayer(nsource, "Seu ID foi alterado, por favor, relogue  na cidade!")
            else
                local checkId = exports["oxmysql"]:executeSync("SELECT id FROM characters WHERE id = @oldid", {oldid = oldid})
                if not checkId or #checkId == 0 then
                    TriggerClientEvent('Notify', source, 'negado','Esse id não está registrado!',5000)
                    return
                end
            end
            Wait(1000)

            local result = exports["oxmysql"]:executeSync("SELECT AUTO_INCREMENT FROM information_schema.TABLES WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'characters'")
            if result and result[1] then
                local autoIncrement = result[1].AUTO_INCREMENT

                if useAutoIncrement then
                    newid = autoIncrement
                else
                    if newid >= autoIncrement then
                        TriggerClientEvent('Notify', source, 'negado','ID inválido! O novo ID não pode ser maior ou igual a '..autoIncrement..' (próximo ID disponível).',5000)
                        return
                    end
                end
            else
                if useAutoIncrement then
                    TriggerClientEvent('Notify', source, 'negado', 'Não foi possível obter o AUTO_INCREMENT da tabela characters.', 5000)
                    return
                end
            end

            customConsults(oldid,newid)
            Wait(500)
            clearid(newid)
            Wait(500)

            for k, v in pairs(config.tables) do
                exports["oxmysql"]:execute("UPDATE "..v.nameTable.." SET "..v.primaryIdentifier.." = @newid WHERE "..v.primaryIdentifier.." = @oldid", {oldid = oldid,newid = newid})
                print("UPDATE "..v.nameTable.." SET "..v.primaryIdentifier.." = @newid WHERE "..v.primaryIdentifier.." = @oldid"..' Executado')
            end

            if useAutoIncrement then
                exports["oxmysql"]:execute("ALTER TABLE characters AUTO_INCREMENT = @next", { next = newid + 1 })
            end

            TriggerClientEvent('Notify',source,'sucesso','ID '..oldid..' alterado para '..newid..' !',5000)
            exports["vrp"]:Embed("trocarid",
                "**Admin:** " .. Passport ..
                "\n**Comando:** trocarid" ..
                "\n**ID Antigo:** " .. oldid ..
                "\n**ID Novo:** " .. newid ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0xa3c846)
        end
    end
end)
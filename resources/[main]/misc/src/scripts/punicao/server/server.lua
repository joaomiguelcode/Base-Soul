vRP._Prepare("punicao/Upsert","INSERT INTO punicoes (passport,tipo,applied_at,expires_at,admin) VALUES (@passport,@tipo,@applied_at,@expires_at,@admin) ON DUPLICATE KEY UPDATE tipo = @tipo, applied_at = @applied_at, expires_at = @expires_at, admin = @admin")
vRP._Prepare("punicao/Remove","DELETE FROM punicoes WHERE passport = @passport")
vRP._Prepare("punicao/Get","SELECT tipo, expires_at FROM punicoes WHERE passport = @passport")
vRP._Prepare("punicao/GetExpired","SELECT passport FROM punicoes WHERE expires_at <= @now")

local function ClearPunicaoState(targetSource)
    if targetSource then
        Player(targetSource)["state"]["Punicao"] = false
        Player(targetSource)["state"]["Punicao2"] = false
        TriggerClientEvent("punicao:reset", targetSource)
    end
end

local function ApplyPunicao(targetPassport,tipo,adminPassport,dias)
    targetPassport = parseInt(targetPassport)
    tipo = parseInt(tipo)
    dias = parseInt(dias)
    adminPassport = parseInt(adminPassport)

    if targetPassport <= 0 or (tipo ~= 1 and tipo ~= 2) or dias <= 0 then
        return false
    end

    local now = os.time()
    local expiresAt = now + (dias * 86400)
    vRP._Query("punicao/Upsert",{ passport = targetPassport, tipo = tipo, applied_at = now, expires_at = expiresAt, admin = adminPassport })

    vRP._RemovePermission(targetPassport,"Punicao")
    vRP._RemovePermission(targetPassport,"Punicao2")

    local permissao = tipo == 1 and "Punicao" or "Punicao2"
    vRP._SetPermission(targetPassport,permissao,1)

    local targetSource = vRP.Source(targetPassport)
    if targetSource then
        Player(targetSource)["state"]["Punicao"] = (tipo == 1)
        Player(targetSource)["state"]["Punicao2"] = (tipo == 2)
        TriggerClientEvent("punicao:reset", targetSource)
    end

    return true
end

local function RemovePunicao(targetPassport)
    targetPassport = parseInt(targetPassport)
    if targetPassport <= 0 then
        return false
    end

    vRP._Query("punicao/Remove",{ passport = targetPassport })
    vRP._RemovePermission(targetPassport,"Punicao")
    vRP._RemovePermission(targetPassport,"Punicao2")
    ClearPunicaoState(vRP.Source(targetPassport))

    return true
end

exports("ApplyPunicao", function(targetPassport,tipo,adminPassport,dias)
    return ApplyPunicao(targetPassport,tipo,adminPassport,dias)
end)

exports("RemovePunicao", function(targetPassport)
    return RemovePunicao(targetPassport)
end)

Citizen.CreateThread(function()
    if config.useScripts.punicao then
        local function OpenPunirDialog(source, Passport)
            local inputDialog = vRPSend.inputDialog(source, "Aplicar Punição", {
                {
                    type = "number",
                    label = "Passaporte:",
                    required = true,
                    min = 1
                },
                {
                    type = "select",
                    label = "Tipo:",
                    required = true,
                    options = {
                        { label = "Tipo 1", value = 1 },
                        { label = "Tipo 2", value = 2 }
                    }
                },
                {
                    type = "number",
                    label = "Dias:",
                    required = true,
                    min = 1
                }
            })

            if not inputDialog then
                return
            end

            local TargetPassport = parseInt(inputDialog[1])
            local TipoPunicao = parseInt(inputDialog[2])
            local Dias = parseInt(inputDialog[3])
            if TargetPassport <= 0 or (TipoPunicao ~= 1 and TipoPunicao ~= 2) or Dias <= 0 then
                TriggerClientEvent("Notify",source,"negado","Preencha os campos corretamente.",5000)
                return
            end

            ApplyPunicao(TargetPassport,TipoPunicao,Passport,Dias)

            TriggerClientEvent("Notify",source,"sucesso","Punição aplicada ao passaporte <b>"..TargetPassport.."</b> por <b>"..Dias.."</b> dia(s).",5000)

            exports["vrp"]:Embed("punir",
                "**Admin:** " .. Passport ..
                "\n**Comando:** punir" ..
                "\n**Alvo:** " .. TargetPassport ..
                "\n**Tipo:** " .. TipoPunicao ..
                "\n**Dias:** " .. Dias ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0xa3c846)
        end

        local function OpenRemPunicaoDialog(source, Passport)
            local inputDialog = vRPSend.inputDialog(source, "Remover Punição", {
                {
                    type = "number",
                    label = "Passaporte:",
                    required = true,
                    min = 1
                }
            })

            if not inputDialog then
                return
            end

            local TargetPassport = parseInt(inputDialog[1])
            if TargetPassport <= 0 then
                TriggerClientEvent("Notify",source,"negado","Informe um passaporte válido.",5000)
                return
            end

            RemovePunicao(TargetPassport)

            TriggerClientEvent("Notify",source,"sucesso","Punição removida do passaporte <b>"..TargetPassport.."</b>.",5000)

            exports["vrp"]:Embed("rempunicao",
                "**Admin:** " .. Passport ..
                "\n**Comando:** rempunicao" ..
                "\n**Alvo:** " .. TargetPassport ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0xa3c846)
        end

        RegisterCommand("punir",function(source)
            local Passport = vRP.Passport(source)
            if not Passport then
                return
            end

            if not vRP.HasPermission(Passport,"RespDenuncias",1) then
                TriggerClientEvent("Notify",source,"negado","Você não tem permissão para usar este comando.",5000)
                return
            end

            OpenPunirDialog(source, Passport)
        end)

        RegisterCommand("rempunir",function(source)
            local Passport = vRP.Passport(source)
            if not Passport then
                return
            end

            if not vRP.HasPermission(Passport,"RespDenuncias",1) then
                TriggerClientEvent("Notify",source,"negado","Você não tem permissão para usar este comando.",5000)
                return
            end

            OpenRemPunicaoDialog(source, Passport)
        end)

        RegisterCommand("rempunicao",function(source)
            local Passport = vRP.Passport(source)
            if not Passport then
                return
            end

            if not vRP.HasPermission(Passport,"Admin",1) then
                TriggerClientEvent("Notify",source,"negado","Você não tem permissão para usar este comando.",5000)
                return
            end

            OpenRemPunicaoDialog(source, Passport)
        end)

        AddEventHandler("Connect",function(Passport, Source)
            local now = os.time()
            local punish = vRP.Query("punicao/Get",{ passport = Passport })
            if punish and punish[1] then
                local tipo = parseInt(punish[1].tipo)
                local expiresAt = parseInt(punish[1].expires_at)
                if expiresAt <= now then
                    RemovePunicao(Passport)
                else
                    Player(Source)["state"]["Punicao"] = (tipo == 1)
                    Player(Source)["state"]["Punicao2"] = (tipo == 2)
                end
                return
            end

            if vRP.HasPermission(Passport,"Punicao") then
                Player(Source)["state"]["Punicao"] = true
            elseif vRP.HasPermission(Passport,"Punicao2") then
                Player(Source)["state"]["Punicao2"] = true
            end
        end)

        Citizen.CreateThread(function()
            while true do
                Citizen.Wait(60000)
                local expired = vRP.Query("punicao/GetExpired",{ now = os.time() })
                for _, row in pairs(expired) do
                    RemovePunicao(parseInt(row.passport))
                end
            end
        end)
    end
end)
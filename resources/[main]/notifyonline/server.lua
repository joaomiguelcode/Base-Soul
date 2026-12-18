-----------------------------------------------------------------------------------------------------------------------------------------
-- NOTIFY PING DISCORD
-----------------------------------------------------------------------------------------------------------------------------------------
local webhook = "" -- Configure seu webhook aqui se desejar

Citizen.CreateThread(function()
    local mode = GetConvar("server_mode","") or ''
    print("^2[SOUL]^7 Modo do servidor: " .. mode)
    
    if mode == "production" and webhook ~= "" then
        local embed = {
            {
                title = "SERVIDOR ONLINE",
                description = "\n**Como conectar:**\n```connect jogar.soulrpgg.com.br```",
                color = 0x56c4f2,
                fields = {
                    {
                        name = "Informações",
                        value = "```prolog\n[STATUS]: Servidor online e operacional```",
                        inline = false
                    }
                },
                footer = {
                    text = "Soul Roleplay • " .. os.date("%d/%m/%Y %H:%M:%S"),
                }
            }
        }

        PerformHttpRequest(webhook, function(err, text, headers)
            if err ~= 200 then
                print("^1[SOUL]^7 Erro ao enviar webhook: " .. tostring(err))
                print("^1[SOUL]^7 Resposta: " .. tostring(text))
            else
                print("^2[SOUL]^7 Webhook enviado com sucesso!")
            end
        end, "POST", json.encode({
            content = "||@everyone||",
            embeds = embed,
            username = "Soul Roleplay",
            avatar_url = "https://cdn.discordapp.com/attachments/1419727551437475861/1447326123158671581/a_85563a1e2fd11142a6856d797f163b47.gif?ex=693736fd&is=6935e57d&hm=f8de84ca6c866c69a41ef633333083bc0104f1625f87f7b1b262458d951d784c&"
        }), { ["Content-Type"] = "application/json" })
    elseif webhook == "" then
        -- Webhook não configurado, ignorando
    else
        print("^3[SOUL]^7 Webhook não enviado - modo não é 'production' (atual: " .. mode .. ")")
    end
end)

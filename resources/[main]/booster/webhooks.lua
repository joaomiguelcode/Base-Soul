
------------------------------------------------------------------------------------------------------------------------------------------------
--- VARIAVEIS
------------------------------------------------------------------------------------------------------------------------------------------------

local debug = false --- VARIAVEL DE DEBUG RECOMENDO DESLIGAR QUANDO FOR RODAR O SERVIDOR 100%

------------------------------------------------------------------------------------------------------------------------------------------------
--- WEBHOOKDS
------------------------------------------------------------------------------------------------------------------------------------------------

local webhooks = {
    ["givereward"] = "https://discord.com/api/webhooks/1448046226254598155/mNeydDTsEQckWpzAkzMkXO41xFxDW1BqxeM77sopTWW5vUHPA7JsLfbvG7C2va5RsheN",
    ["removerewards"] = "https://discord.com/api/webhooks/1448046226254598155/mNeydDTsEQckWpzAkzMkXO41xFxDW1BqxeM77sopTWW5vUHPA7JsLfbvG7C2va5RsheN",
    ["resetbooster"] = "https://ptb.discord.com/api/webhooks/1445268374903984211/MnSMb45uGUBIH9qEl0Q3Oq6dAMjbqq4r2-_5IxZ87ZKgrUOwv7Kn2BKkS6Ucgvra8f8v",
}

------------------------------------------------------------------------------------------------------------------------------------------------
--- retrna a webhook solicitada pelo server
------------------------------------------------------------------------------------------------------------------------------------------------

function GetWebhook(webname)
    if debug  then
        print("webhook solicitada !",webname)
    end
    if webhooks[webname] then  --- VERIFICA SE ESTA WEBHOOK EXISTE
        return webhooks[webname] --- RETORNA PARA O REQUIRENTE A WEBHOOK QUE FOI SOLICITADA!
    end
end
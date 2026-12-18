RegisterServerEvent("mmsmokegrenade:explode", function(coords)
    -- if source and exports["cerberus"]:SafeEvent(source, "mmsmokegrenade:explode", { time = 5, notification = true, noBan = true }) then
    --     return
    -- end

    local source = source
    -- Isso e uma protecao de seguranca contra ataques de spam/redirecionamento de eventos.
    -- FAVOR NAO REMOVER!!!!
    if source and not exports.admin:checkAndRegisterEventUsage(source, 'mmsmokegrenade:explode') then
        return
    end
    
    TriggerClientEvent("mmsmokegrenade:explode", -1, coords)
end)
RegisterServerEvent('InteractSound_SV:PlayOnOne')
AddEventHandler('InteractSound_SV:PlayOnOne', function(clientNetId, soundFile, soundVolume)
    local source = source
    if source and not exports.admin:checkAndRegisterEventUsage(source, 'InteractSound_SV:PlayOnOne') then
        return
    end

    TriggerClientEvent('InteractSound_CL:PlayOnOne', clientNetId, soundFile, soundVolume)
end)

RegisterServerEvent('InteractSound_SV:PlayOnSource')
AddEventHandler('InteractSound_SV:PlayOnSource', function(soundFile, soundVolume)
    local source = source
    if source and not exports.admin:checkAndRegisterEventUsage(source, 'InteractSound_SV:PlayOnSource') then
        return
    end

    TriggerClientEvent('InteractSound_CL:PlayOnOne', source, soundFile, soundVolume)
end)

RegisterServerEvent('InteractSound_SV:PlayOnAll')
AddEventHandler('InteractSound_SV:PlayOnAll', function(soundFile, soundVolume)
    local source = source
    if source and not exports.admin:checkAndRegisterEventUsage(source, 'InteractSound_SV:PlayOnAll') then
        return
    end

    TriggerClientEvent('InteractSound_CL:PlayOnAll', -1, soundFile, soundVolume)
end)

RegisterServerEvent('InteractSound_SV:PlayWithinDistance')
AddEventHandler('InteractSound_SV:PlayWithinDistance', function(maxDistance, soundFile, soundVolume)
    local source = source
    if source and not exports.admin:checkAndRegisterEventUsage(source, 'InteractSound_SV:PlayWithinDistance') then
        return
    end

    TriggerClientEvent('InteractSound_CL:PlayWithinDistance', -1, source, maxDistance, soundFile, soundVolume)
end)
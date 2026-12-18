CreateThread(function()
    local retries = 0
    while retries < 30 do
        Wait(3000)
        local ok, allProperties = pcall(lib.callback.await, 'homes:getAllUserProperties', false)
        if ok and allProperties and allProperties.success then
            TriggerEvent('homes:updatePropertyCache', allProperties.properties)
            return
        end
        retries = retries + 1
    end
end)

local exp = exports

RegisterNuiCallbackType('screenshot_created')

-- Estrutura de resultados
local results = {}
local correlationId = 0

local function registerCorrelation(cb)
    local id = tostring(correlationId)

    results[id] = {
        cb = cb
    }

    correlationId = correlationId + 1

    return id
end

-- Callback NUI
AddEventHandler('__cfx_nui:screenshot_created', function(body, cb)
    cb(true)

    if body ~= nil and body.id ~= nil and results[body.id] then
        results[body.id].cb(body.data)
        results[body.id] = nil
    end
end)

-- requestScreenshot
exp('requestScreenshot', function(options, cb)
    local realOptions
    local realCb

    if cb ~= nil then
        realOptions = options
        realCb = cb
    else
        realOptions = {
            encoding = 'jpg'
        }
        realCb = options
    end

    realOptions.resultURL = nil
    realOptions.targetField = nil
    realOptions.targetURL = ('http://%s/screenshot_created'):format(GetCurrentResourceName())
    realOptions.correlation = registerCorrelation(realCb)

    SendNuiMessage(json.encode({
        request = realOptions
    }))
end)

-- requestScreenshotUpload
exp('requestScreenshotUpload', function(url, field, options, cb)
    local realOptions
    local realCb

    if cb ~= nil then
        realOptions = options
        realCb = cb
    else
        realOptions = {
            headers = {},
            encoding = 'jpg'
        }
        realCb = options
    end

    realOptions.targetURL = url
    realOptions.targetField = field
    realOptions.resultURL = ('http://%s/screenshot_created'):format(GetCurrentResourceName())
    realOptions.correlation = registerCorrelation(realCb)

    SendNuiMessage(json.encode({
        request = realOptions
    }))
end)

-- Evento de rede
RegisterNetEvent('screenshot_basic:requestScreenshot')
AddEventHandler('screenshot_basic:requestScreenshot', function(options, url)
    options.encoding = options.encoding or 'jpg'

    options.targetURL = ('http://%s%s'):format(GetCurrentServerEndpoint(), url)
    options.targetField = 'file'
    options.resultURL = nil
    options.correlation = registerCorrelation(function() end)

    SendNuiMessage(json.encode({
        request = options
    }))
end)
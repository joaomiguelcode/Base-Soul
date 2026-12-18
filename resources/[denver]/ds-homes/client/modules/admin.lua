RegisterCommand("adminhome", function()
    SendNUIMessage({
        action = 'open',
        data = { route = '/admin' }
    })
    SetNuiFocus(true, true)

    if CFG['preferences'].usePhoneAnimation and not IsPedInAnyVehicle(PlayerPedId(), false) then
        local ped = PlayerPedId()
        RequestAnimDict("cellphone@")
        while not HasAnimDictLoaded("cellphone@") do
            Citizen.Wait(0)
        end
        TaskStartScenarioInPlace(ped, "WORLD_HUMAN_STAND_MOBILE", 0, true)
    end
end)

local adminRoutes = {
    ['homes:admin:checkPermission'] = function()
        return lib.callback.await('homes:admin:checkPermission', false)
    end,
    ['homes:admin:getConfigHomes'] = function()
        return lib.callback.await('homes:admin:getConfigHomes', false)
    end,
    ['homes:admin:deleteConfigHome'] = function(data)
        return lib.callback.await('homes:admin:deleteConfigHome', false, data)
    end,
    ['homes:admin:getPlayerHomes'] = function(data)
        return lib.callback.await('homes:admin:getPlayerHomes', false, data)
    end,
    ['homes:admin:deletePlayerHome'] = function(data)
        return lib.callback.await('homes:admin:deletePlayerHome', false, data)
    end,
    ['homes:admin:clearFurniture'] = function(data)
        return lib.callback.await('homes:admin:clearFurniture', false, data)
    end,
    ['homes:admin:clearChest'] = function(data)
        return lib.callback.await('homes:admin:clearChest', false, data)
    end,
    ['homes:admin:clearResidents'] = function(data)
        return lib.callback.await('homes:admin:clearResidents', false, data)
    end,
    ['homes:admin:transferHome'] = function(data)
        return lib.callback.await('homes:admin:transferHome', false, data)
    end,
    ['homes:admin:evictPlayers'] = function(data)
        return lib.callback.await('homes:admin:evictPlayers', false, data)
    end,
    ['homes:admin:setMaxResidents'] = function(data)
        return lib.callback.await('homes:admin:setMaxResidents', false, data)
    end,
    ['homes:admin:getFurnitureList'] = function()
        return lib.callback.await('homes:admin:getFurnitureList', false)
    end,
    ['homes:admin:updateFurnitureStock'] = function(data)
        return lib.callback.await('homes:admin:updateFurnitureStock', false, data)
    end,
    ['homes:admin:updateFurnitureItem'] = function(data)
        return lib.callback.await('homes:admin:updateFurnitureItem', false, data)
    end,
    ['homes:admin:deleteFurnitureItem'] = function(data)
        return lib.callback.await('homes:admin:deleteFurnitureItem', false, data)
    end,
    ['homes:admin:reactivateFurnitureItem'] = function(data)
        return lib.callback.await('homes:admin:reactivateFurnitureItem', false, data)
    end,
    ['homes:admin:createFurnitureItem'] = function(data)
        return lib.callback.await('homes:admin:createFurnitureItem', false, data)
    end,
}

for k, v in pairs(adminRoutes) do
    RegisterNUICallback(k, function(data, cb)
        cb(v(data))
    end)
end

RegisterCommand("delhome", function()
    local playerCoords = GetEntityCoords(PlayerPedId())
    local result = lib.callback.await('homes:admin:deleteNearestHome', false, {
        x = playerCoords.x,
        y = playerCoords.y,
        z = playerCoords.z,
    })
    if result and result.success then
        TriggerEvent("Notify", "sucesso", result.message, 5000)
    else
        TriggerEvent("Notify", "erro", result and result.message or _L('invalid_data'), 5000)
    end
end)

RegisterNetEvent('homes:forceExit', function()
    if insideHome and currentHome then
        exitHome()
        TriggerEvent("Notify", "aviso", _L('admin_force_exit'), 5000)
    end
end)

RegisterNetEvent('homes:furnitureConfigChanged', function()
    SendNUIMessage({
        action = 'furnitureConfigChanged',
        data = {}
    })
end)


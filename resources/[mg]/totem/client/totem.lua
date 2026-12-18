local totemStations = {}
local totemProps = {}

local function getRestaurantById(restaurantId)
    for _, restaurant in ipairs(Config.Restaurants or {}) do
        if restaurant.id == restaurantId then
            return restaurant
        end
    end
    return nil
end

local function buildPayload(station, restaurant)
    return {
        stationId = station.id,
        restaurantId = station.restaurantId,
        stationLabel = station.label,
        restaurantName = restaurant and restaurant.name or "Restaurante",
        restaurantImage = restaurant and restaurant.image or nil
    }
end

local function loadModel(model)
    local modelHash = GetHashKey(model)

    if not IsModelValid(modelHash) then
        return false
    end
    
    RequestModel(modelHash)
    local timeout = 0
    while not HasModelLoaded(modelHash) and timeout < 100 do
        Wait(10)
        timeout = timeout + 1
    end
    
    return HasModelLoaded(modelHash)
end

local function createTotemProp(station)
    if not station.coords then
        return nil
    end

    local propModel = (Config.TotemSettings and Config.TotemSettings.propModel) or "prop_atm_01"
    
    if not loadModel(propModel) then
        -- Modelo customizado ausente (pasta stream/ não existe): usa prop nativo
        local fallbackModel = "prop_atm_01"
        if propModel ~= fallbackModel and loadModel(fallbackModel) then
            propModel = fallbackModel
        else
            print(string.format("^1[iFood Totem] Erro ao carregar modelo: %s^0", propModel))
            return nil
        end
    end

    local coords = station.coords
    local rotation = station.rotation or vector3(0.0, 0.0, 0.0)
    
    local heightOffset = station.heightOffset
    if heightOffset == nil then
        heightOffset = (Config.TotemSettings and Config.TotemSettings.propHeightOffset) or 0.0
    end
    
    local propZ = coords.z + heightOffset
    
    local prop = CreateObject(GetHashKey(propModel), coords.x, coords.y, propZ, false, false, true)
    
    if DoesEntityExist(prop) then
        SetEntityRotation(prop, rotation.x, rotation.y, rotation.z, 2, true)
        FreezeEntityPosition(prop, true)
        SetEntityAsMissionEntity(prop, true, true)
        SetModelAsNoLongerNeeded(GetHashKey(propModel))
        return prop
    end
    
    SetModelAsNoLongerNeeded(GetHashKey(propModel))
    return nil
end

local function initializeStations()
    if not Config.TotemStations then
        return
    end

    for _, station in ipairs(Config.TotemStations) do
        if station.restaurantId and station.coords then
            local coords = station.coords
            local distance = station.distance or (Config.TotemSettings and Config.TotemSettings.hoverfyDistance) or 2.0
            local label = station.label or (Config.TotemSettings and Config.TotemSettings.label) or "Totem de Vendas"
            local stationId = station.id or ("totem_" .. station.restaurantId)

            local prop = createTotemProp(station)
            if prop then
                totemProps[stationId] = prop
            end

            table.insert(totemStations, {
                id = stationId,
                restaurantId = station.restaurantId,
                coords = coords,
                distance = distance,
                label = label
            })

            exports["target"]:AddCircleZone("Totem:"..stationId, coords, distance, {
                name = "Totem:"..stationId,
                heading = 0.0,
                useZ = true
            }, {
                shop = stationId,
                Distance = distance,
                options = {
                    {
                        event = "totem:open",
                        tunnel = "shop",
                        label = label
                    }
                }
            })
        end
    end
end

local function tryOpenStation(station)
    if nuiOpen then
        return
    end

    local response = lib.callback.await('ifood:canUseTotem', false, { restaurantId = station.restaurantId })
    if not response or not response.success then
        local message = (response and response.message) or "Totem indisponível no momento."
        TriggerEvent('Notify', 'negado', message, 5000)
        return
    end

    CreateThread(function()
        local ped = PlayerPedId()
        local animDict = "amb@prop_human_atm@male@idle_a"
        local animName = "idle_a"
        
        RequestAnimDict(animDict)
        local timeout = 0
        while not HasAnimDictLoaded(animDict) and timeout < 50 do
            Wait(10)
            timeout = timeout + 1
        end
        
        if HasAnimDictLoaded(animDict) then
            TaskPlayAnim(ped, animDict, animName, 3.0, 3.0, -1, 49, 0, false, false, false)
        end
    end)
    
    local restaurant = getRestaurantById(station.restaurantId)
    OpenTotemInterface(buildPayload(station, restaurant))
end

RegisterNetEvent("totem:open")
AddEventHandler("totem:open", function(stationId)
    if not stationId then
        return
    end

    local station = nil
    
    for _, s in ipairs(totemStations) do
        if s.id == stationId then
            station = s
            break
        end
    end

    if station then
        tryOpenStation(station)
    end
end)

CreateThread(function()
    Wait(500)
    initializeStations()
end)


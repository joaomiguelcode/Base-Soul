local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

vRP = Proxy.getInterface("vRP")
local func = Tunnel.getInterface("soul_wardrobe")
local fclient = {}
Tunnel.bindInterface("soul_wardrobe", fclient)

local isOpen = false
local nearLocations = {}

local function getCurrentClothing()
    local ped = PlayerPedId()
    local components = {}
    local props = {}

    for _, compId in ipairs(Config.Components) do
        components[tostring(compId)] = {
            drawable = GetPedDrawableVariation(ped, compId),
            texture = GetPedTextureVariation(ped, compId)
        }
    end

    for _, propId in ipairs(Config.Props) do
        props[tostring(propId)] = {
            drawable = GetPedPropIndex(ped, propId),
            texture = GetPedPropTextureIndex(ped, propId)
        }
    end

    return { components = components, props = props }
end

local function applyClothing(data)
    local ped = PlayerPedId()

    if data.components then
        for compId, comp in pairs(data.components) do
            local id = tonumber(compId)
            if id then
                SetPedComponentVariation(ped, id, comp.drawable, comp.texture, 2)
            end
        end
    end

    if data.props then
        for propId, prop in pairs(data.props) do
            local id = tonumber(propId)
            if id then
                if prop.drawable == -1 then
                    ClearPedProp(ped, id)
                else
                    SetPedPropIndex(ped, id, prop.drawable, prop.texture, true)
                end
            end
        end
    end
end

local function openWardrobe()
    if isOpen then return end
    isOpen = true

    local presets, maxSlots, baseSlots = func.loadPresets()

    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "open",
        presets = presets or {},
        maxSlots = maxSlots or Config.DefaultSlots,
        baseSlots = baseSlots or Config.DefaultSlots
    })
end

local function closeWardrobe()
    if not isOpen then return end
    isOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
end

RegisterNUICallback("close", function(_, cb)
    closeWardrobe()
    cb("ok")
end)

RegisterNUICallback("save", function(data, cb)
    local clothing = getCurrentClothing()
    local success, result = func.saveOutfit(data.name, clothing)

    if success then
        cb({ success = true, preset = result })
    else
        cb({ success = false, reason = result })
    end
end)

RegisterNUICallback("delete", function(data, cb)
    local success = func.deleteOutfit(data.id)
    cb({ success = success })
end)

RegisterNUICallback("rename", function(data, cb)
    local success = func.renameOutfit(data.id, data.name)
    cb({ success = success })
end)

RegisterNUICallback("apply", function(data, cb)
    local success, preset = func.applyOutfit(data.id)

    if success and preset then
        applyClothing(preset)
        func.syncClothes({ components = preset.components, props = preset.props })
        cb({ success = true })
    else
        cb({ success = false })
    end
end)

RegisterNUICallback("refresh", function(_, cb)
    local presets, maxSlots, baseSlots = func.loadPresets()
    cb({ presets = presets or {}, maxSlots = maxSlots or Config.DefaultSlots, baseSlots = baseSlots or Config.DefaultSlots })
end)

RegisterNUICallback("upgrade", function(_, cb)
    local success, result, newBase = func.upgradeSlot()
    if success then
        cb({ success = true, maxSlots = result, baseSlots = newBase })
    else
        cb({ success = false, reason = result })
    end
end)

local function scanNearLocations()
    while true do
        if not isOpen then
            local myCoords = GetEntityCoords(PlayerPedId())
            local newNear = {}

            for i, loc in ipairs(Config.Locations) do
                local dist = #(myCoords - loc)
                if dist <= Config.DetectionDistance then
                    newNear[i] = loc
                end
            end

            nearLocations = newNear
        end
        Wait(500)
    end
end

local function mainLoop()
    while true do
        local idle = 500
        local ped = PlayerPedId()

        if not isOpen and GetEntityHealth(ped) > 101 then
            local myCoords = GetEntityCoords(ped)

            for _, loc in pairs(nearLocations) do
                local dist = #(myCoords - loc)
                if dist <= Config.DetectionDistance then
                    idle = 0
                    local mc = Config.MarkerColor
                    DrawMarker(23, loc.x, loc.y, loc.z - 0.95, 0, 0, 0, 0, 0, 0, 0.9, 0.9, 0.6, mc.r, mc.g, mc.b, mc.a, false, false, false, true)

                    if dist <= Config.InteractionDistance and IsDisabledControlJustPressed(0, Config.Key) then
                        openWardrobe()
                    end
                end
            end
        end

        Wait(idle)
    end
end

CreateThread(scanNearLocations)
CreateThread(mainLoop)

RegisterCommand("wardrobe", function()
    openWardrobe()
end, false)

-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local vRP = nil
if module then
    local ok, Proxy = pcall(function()
        return module("vrp", "lib/Proxy")
    end)
    if ok and Proxy then
        vRP = Proxy.getInterface("vRP")
    end
end

local function CanUseHallBuilder(source)
    if not vRP then
        return false
    end
    local Passport = vRP.Passport(source)
    if not Passport then
        return false
    end
    return vRP.HasGroup(Passport, "Admin", 1) or vRP.HasGroup(Passport, "Clevel")
end

lib.callback.register("object_gizmo:hallBuilderAccess", function(source)
    return CanUseHallBuilder(source)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local hallBuilders = {} -- Armazena os halls em construção por source

-----------------------------------------------------------------------------------------------------------------------------------------
-- OBJECT TYPES 
-----------------------------------------------------------------------------------------------------------------------------------------
local ObjectTypes = {
    ['telao'] = 'prop_huge_display_01',
    ['caixa_som'] = 'ba_prop_battle_club_speaker_small', 
    ['telao_pequeno'] = 'prop_huge_display_02'
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNCTIONS
-----------------------------------------------------------------------------------------------------------------------------------------

local function StartHallBuilder(source)
    hallBuilders[source] = {
        objects = {},
        area = nil
    }
end

local function AddObjectToHall(source, objectType, position, rotation)
    if not hallBuilders[source] then
        StartHallBuilder(source)
    end
    
    table.insert(hallBuilders[source].objects, {
        type = objectType,
        position = position,
        rotation = rotation
    })
end

local function SetHallArea(source, center, range)
    if not hallBuilders[source] then
        StartHallBuilder(source)
    end
    
    hallBuilders[source].area = {
        center = center,
        range = range
    }
end

local function GenerateHallLuaCode(hallName, config)
    local code = "\n"
    code = code .. "        ['" .. hallName .. "'] = {\n"
    code = code .. "            ['enabled'] = true,\n"
    code = code .. "            ['autoAdjustTime'] = false,\n"
    code = code .. "            ['permission'] = 'Admin',\n"
    code = code .. "            ['idleWallpaperUrl'] = 'https://cfx-nui-' .. GetCurrentResourceName() .. '/client/dui/images/wallpaper.png',\n"
    code = code .. "            ['maxVolumePercent'] = 150,\n"
    code = code .. "            ['smokeFxMultiplier'] = 3,\n"
    code = code .. "            ['smokeTimeoutMs'] = 5000,\n"
    code = code .. "            ['sparklerFxMultiplier'] = 1,\n"
    code = code .. "            ['sparklerTimeoutMs'] = 1500,\n"
    code = code .. "            ['delayBetweenSmokeChainMs'] = 1500,\n"
    code = code .. "            ['delayToTriggerBassEffectsAfterPlayingMs'] = 2500,\n"
    code = code .. "            ['featureDelayWithControllerInterfaceClosedMs'] = 500,\n"
    code = code .. "         \n"
    code = code .. "             ['bass'] = {\n"
    code = code .. "                ['smoke'] = {\n"
    code = code .. "                    ['cooldownMs'] = 30000,\n"
    code = code .. "                    ['colorWithDynamicSpotlights'] = true\n"
    code = code .. "                },\n"
    code = code .. "         \n"
    code = code .. "                ['sparklers'] = {\n"
    code = code .. "                    ['cooldownMs'] = 30000,\n"
    code = code .. "                    ['colorWithDynamicSpotlights'] = true\n"
    code = code .. "                }\n"
    code = code .. "            },\n"
    code = code .. "         \n"

    if config.area then
        code = code .. "            ['area'] = {\n"
        code = code .. "                ['range'] = " .. config.area.range .. ",\n"
        code = code .. "                ['center'] = vector3(" .. string.format("%.5f", config.area.center.x) .. "," .. string.format("%.5f", config.area.center.y) .. "," .. string.format("%.5f", config.area.center.z) .. "),\n"
        code = code .. "                ['height'] = nil,\n"
        code = code .. "                ['polygons'] = nil,\n"
        code = code .. "            },\n"
    else
        code = code .. "            ['area'] = nil,\n"
    end
    
    code = code .. "            ['disableEmitters'] = nil,\n"
    code = code .. "            ['scaleform'] = nil,\n"
    code = code .. "            ['replacers'] = {\n"
    code = code .. "                ['big_screens'] = 'script_rt_big_disp',\n"
    code = code .. "                ['ba_prop_battle_club_screen'] = 'script_rt_club_tv',\n"
    code = code .. "                ['h4_prop_battle_club_projector'] = 'script_rt_club_projector',\n"
    code = code .. "            },\n"
    code = code .. "        \n"

    local monitors = {}
    local speakers = {}
    
    for _, obj in ipairs(config.objects) do
        if obj.type == 'telao' or obj.type == 'telao_pequeno' then
            table.insert(monitors, {
                hash = ObjectTypes[obj.type] or 'prop_huge_display_01',
                position = obj.position,
                rotation = obj.rotation
            })
        elseif obj.type == 'caixa_som' then
            table.insert(speakers, {
                hash = ObjectTypes['caixa_som'],
                visible = false,
                position = obj.position,
                rotation = obj.rotation,
                heading = nil,
                lodDistance = nil,
                soundOffset = nil,
                distanceOffset = nil,
                maxDistance = 40.0,
                refDistance = 10.0,
                rolloffFactor = 1.25,
                coneInnerAngle = 90,
                coneOuterAngle = 180,
                coneOuterGain = 0.5,
                fadeDurationMs = 250,
                volumeMultiplier = 1.0,
                lowPassGainReductionPercent = 15
            })
        end
    end
    

    if #monitors > 0 then
        code = code .. "            ['monitors'] = {\n"
        for i, monitor in ipairs(monitors) do
            code = code .. "                {\n"
            code = code .. "                    ['hash'] = '" .. monitor.hash .. "',\n"
            code = code .. "                    ['position'] = vector3(" .. string.format("%.5f", monitor.position.x) .. "," .. string.format("%.5f", monitor.position.y) .. "," .. string.format("%.5f", monitor.position.z) .. "),\n"
            code = code .. "                    ['rotation'] = vector3(" .. string.format("%.2f", monitor.rotation.x) .. "," .. string.format("%.2f", monitor.rotation.y) .. "," .. string.format("%.2f", monitor.rotation.z) .. "),\n"
            code = code .. "                    ['heading'] = nil,\n"
            code = code .. "                    ['lodDistance'] = nil\n"
            code = code .. "                }"
            if i < #monitors then
                code = code .. ","
            end
            code = code .. "\n"
        end
        code = code .. "            },\n"
    else
        code = code .. "            ['monitors'] = nil,\n"
    end
    
    code = code .. "\n"
    code = code .. "            ['screens'] = nil,\n"
    code = code .. "\n"
    code = code .. "            ['smokers'] = nil,\n"
    code = code .. "\n"
    code = code .. "            ['sparklers'] = nil,\n"
    code = code .. "\n"
    code = code .. "            ['spotlights'] = nil,\n"
    code = code .. "            \n"
    code = code .. "            ['scaleform'] = nil,\n"
    code = code .. "        \n"
    
    -- Speakers (caixas de som)
    if #speakers > 0 then
        code = code .. "            ['speakers'] = {\n"
        for i, speaker in ipairs(speakers) do
            code = code .. "                {\n"
            code = code .. "                    ['hash'] = '" .. speaker.hash .. "',\n"
            code = code .. "                    ['visible'] = " .. tostring(speaker.visible) .. ",\n"
            code = code .. "                    ['position'] = vector3(" .. string.format("%.5f", speaker.position.x) .. "," .. string.format("%.5f", speaker.position.y) .. "," .. string.format("%.5f", speaker.position.z) .. "),\n"
            code = code .. "                    ['rotation'] = vector3(" .. string.format("%.2f", speaker.rotation.x) .. "," .. string.format("%.2f", speaker.rotation.y) .. "," .. string.format("%.2f", speaker.rotation.z) .. "),\n"
            code = code .. "                    ['heading'] = nil,\n"
            code = code .. "                    ['lodDistance'] = nil,\n"
            code = code .. "                    ['soundOffset'] = nil,\n"
            code = code .. "                    ['distanceOffset'] = nil,\n"
            code = code .. "                    ['maxDistance'] = " .. speaker.maxDistance .. ",\n"
            code = code .. "                    ['refDistance'] = " .. speaker.refDistance .. ",\n"
            code = code .. "                    ['rolloffFactor'] = " .. speaker.rolloffFactor .. ",\n"
            code = code .. "                    ['coneInnerAngle'] = " .. speaker.coneInnerAngle .. ",\n"
            code = code .. "                    ['coneOuterAngle'] = " .. speaker.coneOuterAngle .. ",\n"
            code = code .. "                    ['coneOuterGain'] = " .. speaker.coneOuterGain .. ",\n"
            code = code .. "                    ['fadeDurationMs'] = " .. speaker.fadeDurationMs .. ",\n"
            code = code .. "                    ['volumeMultiplier'] = " .. speaker.volumeMultiplier .. ",\n"
            code = code .. "                    ['lowPassGainReductionPercent'] = " .. speaker.lowPassGainReductionPercent .. "\n"
            code = code .. "                }"
            if i < #speakers then
                code = code .. ","
            end
            code = code .. "\n"
        end
        code = code .. "            },\n"
    else
        code = code .. "            ['speakers'] = nil,\n"
    end
    
    code = code .. "        },\n"
    
    return code
end

local function FinalizeHall(source, hallName)
    if not hallBuilders[source] then
        return
    end
    
    local config = hallBuilders[source]
    
    if not hallName or hallName == "" then
        hallName = "Hall_" .. source .. "_" .. os.time()
    end

    local organizedConfig = {
        objects = config.objects,
        area = config.area
    }
    
    local luaCode = GenerateHallLuaCode(hallName, organizedConfig)

    TriggerClientEvent("hallbuilder:receiveCode", source, hallName, luaCode)

    hallBuilders[source] = nil
end

local function CancelHall(source)
    hallBuilders[source] = nil
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- EVENTS
-----------------------------------------------------------------------------------------------------------------------------------------

RegisterServerEvent("hallbuilder:start")
AddEventHandler("hallbuilder:start", function()
    local source = source
    if not CanUseHallBuilder(source) then
        return
    end
    StartHallBuilder(source)
end)

RegisterServerEvent("hallbuilder:addObject")
AddEventHandler("hallbuilder:addObject", function(objectType, position, rotation)
    local source = source
    if not CanUseHallBuilder(source) then
        return
    end
    AddObjectToHall(source, objectType, position, rotation)
end)

RegisterServerEvent("hallbuilder:setArea")
AddEventHandler("hallbuilder:setArea", function(center, range)
    local source = source
    if not CanUseHallBuilder(source) then
        return
    end
    SetHallArea(source, center, range)
end)

RegisterServerEvent("hallbuilder:finalize")
AddEventHandler("hallbuilder:finalize", function()
    local source = source
    if not CanUseHallBuilder(source) then
        return
    end

    local hallName = "Hall_" .. source .. "_" .. os.time()
    FinalizeHall(source, hallName)
end)

RegisterServerEvent("hallbuilder:cancel")
AddEventHandler("hallbuilder:cancel", function()
    local source = source
    if not CanUseHallBuilder(source) then
        return
    end
    CancelHall(source)
end)

AddEventHandler("playerDropped", function()
    local source = source
    if hallBuilders[source] then
        hallBuilders[source] = nil
    end
end)


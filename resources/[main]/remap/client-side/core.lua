-----------------------------------------------------------------------------------------------------------------------------------------
-- TUNNEL
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")
vSERVER = Tunnel.getInterface("remap")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local remapActive = false
local vehicleRemaps = {}
local defaultValues = Config.GetDefaults()
-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNCTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
local function Notify(msg)
    TriggerEvent("Notify", "importante", msg, 5000)
end

local function GetVehicleIdentifier(vehicle)
    if NetworkGetEntityIsNetworked(vehicle) then
        return NetworkGetNetworkIdFromEntity(vehicle)
    else
        return vehicle
    end
end

local function GetVehicleInfo(vehicle)
    local model = GetEntityModel(vehicle)
    return {
        model = GetDisplayNameFromVehicleModel(model),
        plate = GetVehicleNumberPlateText(vehicle)
    }
end

local function SaveOriginalHandling(vehicle)
    local vehicleId = GetVehicleIdentifier(vehicle)
    
    if not vehicleRemaps[vehicleId] then
        vehicleRemaps[vehicleId] = {
            original = {
                fInitialDriveForce = GetVehicleHandlingFloat(vehicle, "CHandlingData", "fInitialDriveForce"),
                fTractionCurveLateral = GetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionCurveLateral"),
                fBrakeForce = GetVehicleHandlingFloat(vehicle, "CHandlingData", "fBrakeForce"),
                fLowSpeedTractionLossMult = GetVehicleHandlingFloat(vehicle, "CHandlingData", "fLowSpeedTractionLossMult"),
                fTractionBiasFront = GetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionBiasFront"),
                fClutchChangeRateScaleUpShift = GetVehicleHandlingFloat(vehicle, "CHandlingData", "fClutchChangeRateScaleUpShift"),
                fClutchChangeRateScaleDownShift = GetVehicleHandlingFloat(vehicle, "CHandlingData", "fClutchChangeRateScaleDownShift")
            },
            current = nil
        }
    end
end

local function ValidateConfigValue(key, value)
    if Config.Limits[key] then
        local limit = Config.Limits[key]
        return math.max(limit.min, math.min(limit.max, value))
    end
    return value
end

local function ApplyRemap(vehicle, data)
    if not DoesEntityExist(vehicle) then return end
    
    local vehicleId = GetVehicleIdentifier(vehicle)
    SaveOriginalHandling(vehicle)
    
    local validatedData = {}
    for key, value in pairs(data) do
        validatedData[key] = ValidateConfigValue(key, value)
    end
    
    vehicleRemaps[vehicleId].current = validatedData
    
    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fInitialDriveForce", validatedData.motorForce * 1.0)
    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionCurveLateral", validatedData.curveForce * 1.0)
    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fBrakeForce", validatedData.brakeForce * 1.0)
    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fLowSpeedTractionLossMult", validatedData.lowTraction * 1.0)
    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionBiasFront", validatedData.frontTraction * 1.0)
    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fClutchChangeRateScaleUpShift", validatedData.upshiftSpeed * 1.0)
    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fClutchChangeRateScaleDownShift", validatedData.downshiftSpeed * 1.0)
end

local function ResetRemap(vehicle)
    if not DoesEntityExist(vehicle) then return end
    
    local vehicleId = GetVehicleIdentifier(vehicle)
    if not vehicleRemaps[vehicleId] then return end
    
    local original = vehicleRemaps[vehicleId].original
    
    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fInitialDriveForce", original.fInitialDriveForce)
    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionCurveLateral", original.fTractionCurveLateral)
    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fBrakeForce", original.fBrakeForce)
    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fLowSpeedTractionLossMult", original.fLowSpeedTractionLossMult)
    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionBiasFront", original.fTractionBiasFront)
    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fClutchChangeRateScaleUpShift", original.fClutchChangeRateScaleUpShift)
    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fClutchChangeRateScaleDownShift", original.fClutchChangeRateScaleDownShift)
    
    vehicleRemaps[vehicleId] = nil
end

local function TableClone(orig)
    local copy = {}
    for k, v in pairs(orig) do
        if type(v) == "table" then
            copy[k] = TableClone(v)
        else
            copy[k] = v
        end
    end
    return copy
end

local function GenerateShareCode(data)
    local str = string.format("%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f",
        data.motorForce,
        data.curveForce,
        data.brakeForce,
        data.lowTraction,
        data.frontTraction,
        data.upshiftSpeed,
        data.downshiftSpeed
    )
    
    local hash = GetHashKey(str)
    local code = string.format("%08X", hash):sub(1, 8)
    code = code:sub(1, 4) .. "-" .. code:sub(5, 8)
    
    return code, str
end

local function DecodeShareCode(code, configStr)
    local values = {}
    for value in configStr:gmatch("[^,]+") do
        table.insert(values, tonumber(value))
    end
    
    if #values ~= 7 then return nil end
    
    return {
        motorForce = values[1],
        curveForce = values[2],
        brakeForce = values[3],
        lowTraction = values[4],
        frontTraction = values[5],
        upshiftSpeed = values[6],
        downshiftSpeed = values[7]
    }
end

local function GetCurrentVehicleData(vehicle)
    return {
        motorForce = GetVehicleHandlingFloat(vehicle, "CHandlingData", "fInitialDriveForce"),
        curveForce = GetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionCurveLateral"),
        brakeForce = GetVehicleHandlingFloat(vehicle, "CHandlingData", "fBrakeForce"),
        lowTraction = GetVehicleHandlingFloat(vehicle, "CHandlingData", "fLowSpeedTractionLossMult"),
        frontTraction = GetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionBiasFront"),
        upshiftSpeed = GetVehicleHandlingFloat(vehicle, "CHandlingData", "fClutchChangeRateScaleUpShift"),
        downshiftSpeed = GetVehicleHandlingFloat(vehicle, "CHandlingData", "fClutchChangeRateScaleDownShift")
    }
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- THREAD - KEEP REMAP
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
    while true do
        for vehicleId, data in pairs(vehicleRemaps) do
            if data.current then
                local vehicle
                
                if type(vehicleId) == "number" and vehicleId > 65535 then
                    vehicle = NetworkGetEntityFromNetworkId(vehicleId)
                else
                    vehicle = vehicleId
                end

                if DoesEntityExist(vehicle) then
                    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fInitialDriveForce", data.current.motorForce * 1.0)
                    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionCurveLateral", data.current.curveForce * 1.0)
                    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fBrakeForce", data.current.brakeForce * 1.0)
                    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fLowSpeedTractionLossMult", data.current.lowTraction * 1.0)
                    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fTractionBiasFront", data.current.frontTraction * 1.0)
                    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fClutchChangeRateScaleUpShift", data.current.upshiftSpeed * 1.0)
                    SetVehicleHandlingFloat(vehicle, "CHandlingData", "fClutchChangeRateScaleDownShift", data.current.downshiftSpeed * 1.0)
                else
                    vehicleRemaps[vehicleId] = nil
                end
            end
        end
        
        Wait(2000)
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- THREAD - CLEAR VEHICLES
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
    while true do
        Wait(30000)
        
        local toRemove = {}
        
        for vehicleId, data in pairs(vehicleRemaps) do
            local vehicle
            
            if type(vehicleId) == "number" and vehicleId > 65535 then
                vehicle = NetworkGetEntityFromNetworkId(vehicleId)
            else
                vehicle = vehicleId
            end

            if not DoesEntityExist(vehicle) then
                table.insert(toRemove, vehicleId)
            end
        end

        for _, vehicleId in ipairs(toRemove) do
            vehicleRemaps[vehicleId] = nil
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- OPEN PANEL
-----------------------------------------------------------------------------------------------------------------------------------------
function OpenRemapPanel()
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    
    if vehicle == 0 then
        Notify(Config.Messages.NotInVehicle)
        return
    end
    
    if GetPedInVehicleSeat(vehicle, -1) ~= ped then
        Notify(Config.Messages.NotDriver)
        return
    end
    
    vSERVER.RequestRemapAccess()
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- EVENTS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("remap:OpenPanel")
AddEventHandler("remap:OpenPanel", function()
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    
    if vehicle == 0 then
        Notify(Config.Messages.NotInVehicle)
        return
    end
    
    if GetPedInVehicleSeat(vehicle, -1) ~= ped then
        Notify(Config.Messages.NotDriver)
        return
    end
    
    local vehicleId = GetVehicleIdentifier(vehicle)
    SaveOriginalHandling(vehicle)
    
    local currentData
    if vehicleRemaps[vehicleId] and vehicleRemaps[vehicleId].current then
        currentData = TableClone(vehicleRemaps[vehicleId].current)
    else
        currentData = GetCurrentVehicleData(vehicle)
    end
    
    SetNuiFocus(true, true)
    remapActive = true
    
    SendNUIMessage({
        type = "togglemenu",
        state = true,
        data = currentData,
        limits = Config.Limits 
    })
end)

RegisterNetEvent("remap:UseItem")
AddEventHandler("remap:UseItem", function()
    OpenRemapPanel()
end)

RegisterNetEvent("remap:openSystem")
AddEventHandler("remap:openSystem", function()
    OpenRemapPanel()
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- NUI CALLBACKS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback('togglemenu', function(data, cb)
    SetNuiFocus(false, false)
    remapActive = false
    cb('ok')
end)

RegisterNUICallback('save', function(data, cb)
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    
    if vehicle == 0 then
        Notify(Config.Messages.NotInVehicle)
        cb('error')
        return
    end
    
    if GetPedInVehicleSeat(vehicle, -1) ~= ped then
        Notify(Config.Messages.NotDriver)
        cb('error')
        return
    end
    
    ApplyRemap(vehicle, data)
    Notify(Config.Messages.ConfigApplied)
    TriggerServerEvent("remap:LogApply", GetVehicleInfo(vehicle), data)
    cb('ok')
end)

RegisterNUICallback('default', function(data, cb)
    local ped = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(ped, false)
    
    if vehicle ~= 0 then
        ResetRemap(vehicle)
        TriggerServerEvent("remap:LogReset", GetVehicleInfo(vehicle))
    end
    
    SendNUIMessage({
        type = "setDefault",
        data = defaultValues
    })
    
    Notify(Config.Messages.ConfigReset)
    cb('ok')
end)

RegisterNUICallback('generateCode', function(data, cb)
    local code, configStr = GenerateShareCode(data)
    cb({ code = code, configStr = configStr })
end)

RegisterNUICallback('importCode', function(data, cb)
    local config = DecodeShareCode(data.code, data.configStr)
    
    if config then
        local ped = PlayerPedId()
        local vehicle = GetVehiclePedIsIn(ped, false)
        
        if vehicle ~= 0 then
            ApplyRemap(vehicle, config)
            TriggerServerEvent("remap:LogImport", GetVehicleInfo(vehicle), data.code)
        end
        
        SendNUIMessage({
            type = "importConfig",
            data = config
        })
        
        Notify(Config.Messages.ConfigImported)
        cb('ok')
    else
        Notify(Config.Messages.InvalidCode)
        cb('error')
    end
end)
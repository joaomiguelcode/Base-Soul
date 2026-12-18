local cam       = nil
local camActive = false

local pedHashes = {}
for _, name in ipairs(Config.Peds) do
    pedHashes[GetHashKey(name)] = true
end

local function isExcludedFromCampedCamera(model)
    for _, name in ipairs(Config.ExcludeFromCampedCamera or {}) do
        if GetHashKey(name) == model then
            return true
        end
    end
    return false
end

local count = 0
for _ in pairs(pedHashes) do
    count = count + 1
end
print(("^2[camped]^7 %d skins carregadas (fonte: %s)"):format(
    count,
    (Config.pedModels and Config.pedModels.baby) and "dk_animations" or "config.lua"
))

local function getActivePedConfig()
    local model = GetEntityModel(PlayerPedId())
    if isExcludedFromCampedCamera(model) then
        return nil
    end
    if pedHashes[model] then
        return Config.Default
    end
end

local function ensureCam()
    if not cam or not DoesCamExist(cam) then
        cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
        SetCamActive(cam, true)
    end
end

local function setRenderCam(active)
    if active == camActive then return end
    RenderScriptCams(active, false, 0, true, true)
    camActive = active
end

local function destroyCam()
    setRenderCam(false)
    if cam and DoesCamExist(cam) then
        DestroyCam(cam, false)
        cam = nil
    end
end

local function calcCamPosition(coords, rot, dist, height)
    local pitch   = math.rad(rot.x)
    local heading = math.rad(rot.z)
    local horizDist = dist * math.cos(pitch)
    local vertShift = dist * math.sin(pitch)
    return
        coords.x + horizDist * math.sin(heading),
        coords.y - horizDist * math.cos(heading),
        coords.z + height - vertShift
end

local function applyCam(coords, rot, dist, height, fov)
    if not DoesCamExist(cam) then return end
    SetCamCoord(cam, calcCamPosition(coords, rot, dist, height))
    SetCamRot(cam, rot.x, rot.y, rot.z, 2)
    SetCamFov(cam, fov)
end

local function updateOnFoot(cfg)
    local ped      = PlayerPedId()
    local coords   = GetEntityCoords(ped, true)
    local rot      = GetGameplayCamRot(2)
    local viewMode = GetFollowPedCamViewMode()

    if viewMode == 0 then
        SetFollowPedCamViewMode(1)
        viewMode = 1
    end

    if viewMode == 4 then
        setRenderCam(false)
        return
    end

    ensureCam()
    setRenderCam(true)

    local dist   = (viewMode == 1) and cfg.foot.close    or cfg.foot.distance
    local height = (viewMode == 1) and cfg.foot.close_h  or cfg.foot.height
    applyCam(coords, rot, dist, height, cfg.foot.fov)
end

local function updateInVehicle(vehicle, cfg)
    local coords   = GetEntityCoords(vehicle, true)
    local rot      = GetGameplayCamRot(2)
    local viewMode = GetFollowVehicleCamViewMode()

    if viewMode == 0 then
        SetFollowVehicleCamViewMode(1)
        viewMode = 1
    end

    if viewMode == 4 then
        setRenderCam(false)
        return
    end

    ensureCam()
    setRenderCam(true)

    local dist   = (viewMode == 1) and cfg.vehicle.close   or cfg.vehicle.distance
    local height = (viewMode == 1) and cfg.vehicle.close_h or cfg.vehicle.height
    applyCam(coords, rot, dist, height, GetGameplayCamFov())
end

local playerReady = false

RegisterNetEvent("vRP:Active")
AddEventHandler("vRP:Active", function()
    SetTimeout(8000, function()
        playerReady = true
    end)
end)

CreateThread(function()
    if IsPlayerControlOn(PlayerId()) and GetEntityModel(PlayerPedId()) ~= 0 then
        playerReady = true
    else
        repeat Wait(500) until playerReady and IsPlayerControlOn(PlayerId()) and GetEntityModel(PlayerPedId()) ~= 0
    end

    local lastPedCfg = nil

    while true do
        local pedCfg = getActivePedConfig()

        if pedCfg ~= lastPedCfg then
            destroyCam()
            if pedCfg then SetFollowPedCamViewMode(1) end
            lastPedCfg = pedCfg
        end

        if not pedCfg then
            Wait(1000)
        else
            local ped     = PlayerPedId()
            local vehicle = GetVehiclePedIsIn(ped, false)

            if vehicle ~= 0 then
                updateInVehicle(vehicle, pedCfg)
            else
                updateOnFoot(pedCfg)
            end

            Wait(0)
        end
    end
end)

AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() then
        destroyCam()
    end
end)

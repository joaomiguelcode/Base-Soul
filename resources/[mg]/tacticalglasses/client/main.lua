local Tunnel = module("vrp", "lib/Tunnel")
local Proxy  = module("vrp", "lib/Proxy")
vRPS = Tunnel.getInterface("vRP")

local isActive      = false
local activeFreq    = nil
local markers       = {}
local playerMarkers = {}
local renderThread  = nil
local lastPing      = 0


local function RotationToDirection(rotation)
    local r = {
        x = (math.pi / 180) * rotation.x,
        y = (math.pi / 180) * rotation.y,
        z = (math.pi / 180) * rotation.z,
    }
    return {
        x = -math.sin(r.z) * math.abs(math.cos(r.x)),
        y =  math.cos(r.z) * math.abs(math.cos(r.x)),
        z =  math.sin(r.x),
    }
end

local function RayCast(distance)
    local camRot   = GetGameplayCamRot()
    local camCoord = GetGameplayCamCoord()
    local dir      = RotationToDirection(camRot)
    local dest     = {x = camCoord.x + dir.x * distance,y = camCoord.y + dir.y * distance, z = camCoord.z + dir.z * distance,}
    local _, hit, coords, _, entity = GetShapeTestResult(StartShapeTestRay(camCoord.x, camCoord.y, camCoord.z, dest.x, dest.y, dest.z, -1, -1, 1))
    return hit, coords, entity
end


local MARKER_DICT = "markers"
local MARKER_NAME = "marker8"

local function EnsureMarkerDict()
    if HasStreamedTextureDictLoaded(MARKER_DICT) then return true end
    RequestStreamedTextureDict(MARKER_DICT, true)
    local t = 0
    while not HasStreamedTextureDictLoaded(MARKER_DICT) and t < 3000 do
        t = t + 10
        Wait(10)
    end
    return HasStreamedTextureDictLoaded(MARKER_DICT)
end

local function RemovePlayerMarker(src)
    if not playerMarkers[src] then return end
    for i = #markers, 1, -1 do
        if markers[i] and markers[i].source == src then
            table.remove(markers, i)
            break
        end
    end
    playerMarkers[src] = nil
end

local function CreateRenderThread()
    if #markers <= 0 or renderThread then return end
    renderThread = CreateThread(function()
        EnsureMarkerDict()

        local ped          = PlayerPedId()
        local pedCoords    = GetEntityCoords(ped)
        local coordsTimer  = GetGameTimer()

        while #markers > 0 do
            local now = GetGameTimer()

            if now - coordsTimer >= 100 then
                ped         = PlayerPedId()
                pedCoords   = GetEntityCoords(ped)
                coordsTimer = now

                for _, m in ipairs(markers) do
                    local d    = #(pedCoords - m.coords)
                    m.dist     = d
                    m.spriteZ  = m.coords.z + d * 0.01
                    local di   = math.floor(d)
                    if m.distInt ~= di then
                        m.distInt  = di
                        m.distText = di .. "m"
                    end
                end
            end

            for i = #markers, 1, -1 do
                local m = markers[i]
                if m and m.dist then
                    if m.dist <= Config.PING.MAX_RECEIVE_DIST then
                        SetDrawOrigin(m.coords.x, m.coords.y, m.spriteZ, 0)
                        DrawSprite(MARKER_DICT, MARKER_NAME, 0.0, 0.0, 0.018, 0.03, 0.0, 255, 255, 255, 255)
                        ClearDrawOrigin()

                        SetTextScale(0.0, 0.41)
                        SetTextFont(4)
                        SetTextColour(255, 255, 255, 255)
                        SetTextDropShadow()
                        SetTextCentre(true)
                        SetTextProportional(1)
                        SetDrawOrigin(m.coords.x, m.coords.y, m.coords.z, 0)
                        BeginTextCommandDisplayText("STRING")
                        AddTextComponentSubstringPlayerName(m.distText)
                        EndTextCommandDisplayText(0.0, 0.0)
                        ClearDrawOrigin()
                    end
                    if (now - m.now) >= Config.PING.DURATION then
                        playerMarkers[m.source] = nil
                        table.remove(markers, i)
                    end
                end
            end
            Wait(0)
        end
        renderThread = nil
    end)
end


local equipCinematicBusy = false

local GLASSES_DICT = "misscommon@van_put_on_masks"
local GLASSES_CLIP = "put_on_mask_ps"

local function GetVRPCore()
    local ok, core = pcall(function()
        return exports["vrp"]:getCore()
    end)
    if ok and type(core) == "table" then
        return core
    end
    return nil
end

local function PlayPutOnGlassesAnim(ped)
    RequestAnimDict(GLASSES_DICT)
    local n = 0
    while not HasAnimDictLoaded(GLASSES_DICT) and n < 300 do
        RequestAnimDict(GLASSES_DICT)
        Wait(10)
        n = n + 1
    end
    if not HasAnimDictLoaded(GLASSES_DICT) then
        return false
    end
    TaskPlayAnim(ped, GLASSES_DICT, GLASSES_CLIP, 8.0, 8.0, -1, 48, 0.0, false, false, false)
    return true
end

local function CamOffsetBesidePed(ped, fwd, right, zAdd)
    local c = GetEntityCoords(ped)
    local h = GetEntityHeading(ped)
    local rad = math.rad(h)
    local fx, fy = -math.sin(rad), math.cos(rad)
    local rx, ry = math.cos(rad), math.sin(rad)
    return vector3(
        c.x + fx * fwd + rx * right,
        c.y + fy * fwd + ry * right,
        c.z + zAdd
    )
end

local function RunEquipAnimAndProp()
    local ped = PlayerPedId()
    local cfg = Config.EQUIP

    local vrp = GetVRPCore()
    if vrp and vrp.AnimActive then
        vrp.AnimActive()
    end

    PlayPutOnGlassesAnim(ped)

    Wait(cfg.ANIM_MS or 950)

    if vrp and vrp.stopAnim then
        vrp.stopAnim(false)
    else
        ClearPedTasks(ped)
    end
end

RegisterNetEvent("tacticalglasses:equipCinematic")
AddEventHandler("tacticalglasses:equipCinematic", function()
    if equipCinematicBusy then return end
    equipCinematicBusy = true
    TriggerEvent("sounds:Private", "glasses_equip", 0.5)
    CreateThread(function()
        local ped = PlayerPedId()
        if GetEntityHealth(ped) <= 100 then
            equipCinematicBusy = false
            return
        end

        if IsPedInAnyVehicle(ped, false) then
            RunEquipAnimAndProp()
            equipCinematicBusy = false
            return
        end

        local cfg = Config.EQUIP
        local savedMode = GetFollowPedCamViewMode()
        local cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
        local camPos = CamOffsetBesidePed(ped, 0.48, 1.02, 0.58)
        SetCamCoord(cam, camPos.x, camPos.y, camPos.z)
        PointCamAtEntity(cam, ped, 0.0, 0.0, 0.62, true)
        SetCamFov(cam, cfg.FOV or 42.0)
        SetCamActive(cam, true)
        RenderScriptCams(true, true, cfg.CAM_BLEND_IN or 380, true, true)

        Wait(math.max(100, math.floor((cfg.CAM_BLEND_IN or 380) * 0.55)))
        RunEquipAnimAndProp()

        RenderScriptCams(false, true, cfg.CAM_BLEND_OUT or 420, true, true)
        Wait((cfg.CAM_BLEND_OUT or 420) + 50)
        if DoesCamExist(cam) then
            DestroyCam(cam, false)
        end
        SetFollowPedCamViewMode(savedMode)

        equipCinematicBusy = false
    end)
end)


RegisterNetEvent("tacticalglasses:receivePing")
AddEventHandler("tacticalglasses:receivePing", function(coords, senderSrc)
    RemovePlayerMarker(senderSrc)

    local m = { coords = coords, now = GetGameTimer(), source = senderSrc }
    table.insert(markers, m)
    playerMarkers[senderSrc] = m

    if Config.PING.SOUND then
        PlaySoundFrontend(-1, "CONFIRM_BEEP", "HUD_MINI_GAME_SOUNDSET", 1)
    end

    CreateRenderThread()
end)


RegisterNetEvent("tacticalglasses:activated")
AddEventHandler("tacticalglasses:activated", function(freq)
    isActive   = true
    activeFreq = freq
end)

RegisterNetEvent("tacticalglasses:deactivated")
AddEventHandler("tacticalglasses:deactivated", function()
    isActive      = false
    activeFreq    = nil
    markers       = {}
    playerMarkers = {}
end)



Citizen.CreateThread(function()
    while true do
        if isActive then
            if IsDisabledControlJustPressed(0, 348) then
                local now = GetGameTimer()
                if now - lastPing >= Config.PING.COOLDOWN then
                    lastPing = now
                    local _, coords = RayCast(Config.PING.MAX_DIST)
                    if coords then
                        TriggerServerEvent("tacticalglasses:ping", coords)
                    end
                end
            end
            Wait(0)
        else
            Wait(200)
        end
    end
end)

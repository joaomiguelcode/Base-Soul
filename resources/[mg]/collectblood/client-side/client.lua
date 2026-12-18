local collect = {
    active      = false,
    cam         = nil,
    targetSrvId = nil,
    nuiOpen     = false,
    phase       = "idle",   
}

local function loadAnimDict(dict)
    RequestAnimDict(dict)
    local t = 0
    while not HasAnimDictLoaded(dict) and t < 200 do Wait(5); t = t + 1 end
end

local function getArmCoords(ped)
    local bc = GetPedBoneCoords(ped, 61163, 0.0, 0.0, 0.0)
    if bc.x ~= 0.0 or bc.y ~= 0.0 or bc.z ~= 0.0 then
        return bc
    end

    bc = GetPedBoneCoords(ped, 28252, 0.0, 0.0, 0.0)
    if bc.x ~= 0.0 or bc.y ~= 0.0 or bc.z ~= 0.0 then
        return bc
    end

    local pos = GetEntityCoords(ped)
    local hr  = math.rad(GetEntityHeading(ped) + 90)
    return vector3(pos.x + math.cos(hr) * 0.35, pos.y + math.sin(hr) * 0.35, pos.z + 0.25)
end

local function destroyCam()
    if collect.cam then
        RenderScriptCams(false, true, 700, true, false)
        local ref = collect.cam
        collect.cam = nil
        SetTimeout(720, function()
            if DoesEntityExist(ref) then
                SetCamActive(ref, false)
                DestroyCam(ref, false)
            end
        end)
    end
end

local function cleanupDoctor()
    if not collect.active then return end
    collect.active  = false
    collect.phase   = "idle"
    collect.nuiOpen = false
    SetNuiFocus(false, false)
    FreezeEntityPosition(PlayerPedId(), false)
    ClearPedTasks(PlayerPedId())
    destroyCam()
end


RegisterNetEvent("collectblood:StartDoctor")
AddEventHandler("collectblood:StartDoctor", function(targetSrvId)
    if collect.active then return end

    local tgtHandle = GetPlayerFromServerId(targetSrvId)
    local tgtPed    = GetPlayerPed(tgtHandle)

    if not DoesEntityExist(tgtPed) then return end

    collect.active      = true
    collect.targetSrvId = targetSrvId
    collect.phase       = "camera"

    local myPed = PlayerPedId()

    FreezeEntityPosition(myPed, true)
    loadAnimDict("amb@prop_human_parking_meter@female@idle_a")
    TaskPlayAnim(myPed, "amb@prop_human_parking_meter@female@idle_a", "idle_a_female", 8.0, -8.0, -1, 49, 0, false, false, false)

    local armPos = getArmCoords(tgtPed)

    local hr   = math.rad(GetEntityHeading(tgtPed) + 90)
    local camX = armPos.x + math.cos(hr) * 0.42
    local camY = armPos.y + math.sin(hr) * 0.42
    local camZ = armPos.z + 0.12

    collect.cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamCoord(collect.cam, camX, camY, camZ)
    PointCamAtCoord(collect.cam, armPos.x, armPos.y, armPos.z)
    SetCamFov(collect.cam, 32.0)
    SetCamActive(collect.cam, true)
    RenderScriptCams(true, true, 800, true, false)

    SetTimeout(900, function()
        if not collect.active then return end
        collect.phase   = "nui"
        collect.nuiOpen = true
        SetNuiFocus(true, true)
        SendNUIMessage({ action = "open", targetServerId = targetSrvId })
    end)

    Citizen.CreateThread(function()
        while collect.active do
            Wait(0)
            if collect.nuiOpen then
                DisableAllControlActions(0)
                EnableControlAction(0, 200, true)
                if IsDisabledControlJustPressed(0, 200) then
                    SendNUIMessage({ action = "forceClose" })
                    TriggerServerEvent("collectblood:Cancel", collect.targetSrvId)
                    cleanupDoctor()
                    break
                end
            end
        end
    end)

    Citizen.CreateThread(function()
        while collect.active do
            Wait(100)
            if collect.cam and DoesEntityExist(tgtPed) then
                local ap = getArmCoords(tgtPed)
                local h  = math.rad(GetEntityHeading(tgtPed) + 90)
                SetCamCoord(collect.cam,
                    ap.x + math.cos(h) * 0.42,
                    ap.y + math.sin(h) * 0.42,
                    ap.z + 0.12)
                PointCamAtCoord(collect.cam, ap.x, ap.y, ap.z)
            end
        end
    end)
end)

RegisterNUICallback("playSound", function(data, cb)
    TriggerEvent("sounds:Private", data.name, data.volume or 0.25)
    cb("ok")
end)

RegisterNUICallback("complete", function(data, cb)
    collect.nuiOpen = false
    SetNuiFocus(false, false)
    TriggerServerEvent("collectblood:Complete", collect.targetSrvId)
    cleanupDoctor()
    cb("ok")
end)

RegisterNUICallback("cancel", function(data, cb)
    collect.nuiOpen = false
    SetNuiFocus(false, false)
    TriggerServerEvent("collectblood:Cancel", collect.targetSrvId)
    cleanupDoctor()
    cb("ok")
end)


RegisterNetEvent("collectblood:ForceStop")
AddEventHandler("collectblood:ForceStop", function()
    if collect.nuiOpen then SendNUIMessage({ action = "forceClose" }) end
    cleanupDoctor()
end)

AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() then return end
    if collect.active then cleanupDoctor() end
end)

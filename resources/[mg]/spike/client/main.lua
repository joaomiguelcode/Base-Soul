local activeSpikes = {} 
local mySpike      = nil 
local isDeploying  = false


local function LoadAnimDict(dict)
    if not HasAnimDictLoaded(dict) then
        RequestAnimDict(dict)
        while not HasAnimDictLoaded(dict) do Wait(10) end
    end
end

local function LoadModel(hash)
    if not HasModelLoaded(hash) then
        RequestModel(hash)
        while not HasModelLoaded(hash) do Wait(10) end
    end
end

local function DrawText3D(x, y, z, text)
    local onScreen, sx, sy = World3dToScreen2d(x, y, z)
    if not onScreen then return end
    local camPos = GetGameplayCamCoords()
    local dist = #(camPos - vector3(x, y, z))
    if dist > 20.0 then return end
    local scale = (1.0 / dist) * 1.5
    SetTextScale(scale, scale)
    SetTextFont(4)
    SetTextProportional(true)
    SetTextColour(255, 255, 255, 215)
    SetTextOutline()
    SetTextEntry("STRING")
    SetTextCentre(true)
    AddTextComponentString(text)
    DrawText(sx, sy)
end


RegisterNetEvent("spike:deploy")
AddEventHandler("spike:deploy", function()
    if mySpike or isDeploying then
        return
    end

    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) then
        return
    end

    isDeploying = true

    local pos     = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    local rad     = math.rad(heading)

    local dist = Config.DeployForwardDist
    local px = pos.x - math.sin(rad) * dist
    local py = pos.y + math.cos(rad) * dist

    local groundZ = pos.z
    local found, gz = GetGroundZFor_3dCoord(px, py, pos.z + 5.0, false)
    if found then groundZ = gz end

    TriggerServerEvent("spike:placed", px, py, groundZ, heading)
end)

RegisterNetEvent("spike:deployFailed")
AddEventHandler("spike:deployFailed", function()
    isDeploying = false
end)


RegisterNetEvent("spike:created")
AddEventHandler("spike:created", function(id, x, y, z, heading, ownerServerId)
    CreateThread(function()
        local model = GetHashKey(Config.SpikeModel)
        LoadModel(model)

        local obj = CreateObject(model, x, y, z + 1.0, false, false, false)

        SetEntityHeading(obj, heading + 0.0)
        PlaceObjectOnGroundProperly(obj)
        FreezeEntityPosition(obj, true)
        SetEntityCollision(obj, true, true)

        activeSpikes[id] = { obj = obj, x = x, y = y, z = z }

        SetModelAsNoLongerNeeded(model)

        if GetPlayerServerId(PlayerId()) == ownerServerId then
            mySpike     = id
            isDeploying = false
        end
    end)
end)


RegisterNetEvent("spike:destroyed")
AddEventHandler("spike:destroyed", function(id)
    local isOwner = (mySpike == id)

    local spike = activeSpikes[id]
    if spike and DoesEntityExist(spike.obj) then
        if isOwner then
            CreateThread(function()
                local ped = PlayerPedId()
                LoadAnimDict(Config.TakeAnim.dict)
                TaskPlayAnim(ped, Config.TakeAnim.dict, Config.TakeAnim.name,
                    4.0, -4.0, 1800, 0, 0, false, false, false)
                Wait(1800)
                ClearPedTasks(ped)
            end)
        end
        DeleteObject(spike.obj)
        activeSpikes[id] = nil
    end

    if isOwner then
        mySpike     = nil
        isDeploying = false
    end
end)


CreateThread(function()
    while true do
        local sleep   = 500
        local ped     = PlayerPedId()
        local pedPos  = GetEntityCoords(ped)

        if mySpike then
            local spike = activeSpikes[mySpike]
            if spike then
                local dist = #(pedPos - vector3(spike.x, spike.y, spike.z))
                if dist < Config.PickupDist then
                    sleep = 0
                    DrawText3D(spike.x, spike.y, spike.z + 0.55,
                        "[E]")
                    if IsControlJustPressed(0, Config.PickupKey) then
                        TriggerServerEvent("spike:pickup", mySpike)
                    end
                end
            end
        end

        if next(activeSpikes) then
            sleep = math.min(sleep, 200)
            if IsPedInAnyVehicle(ped, false) then
                local veh    = GetVehiclePedIsIn(ped, false)
                local vehPos = GetEntityCoords(veh)
                local speed  = GetEntitySpeed(veh)

                if speed > 1.0 then
                    for id, spike in pairs(activeSpikes) do
                        local dist = #(vehPos - vector3(spike.x, spike.y, spike.z))
                        if dist < Config.TirePopDist then
                            for ti = 0, 3 do
                                SetVehicleTyreBurst(veh, ti, true, 1000.0)
                            end
                            break
                        end
                    end
                end
            end
        end

        Wait(sleep)
    end
end)

local placingGarage = false
local garageEntity = nil
local propertyCoords = nil
local currentPropertyId = nil
local garageBlips = {}
local houseBlips = {}
nearGarage = false
nearGarageInVehicle = false
pendingStoreVehicle = nil
local currentGarageCoords = nil
local garagesCache = {}
local housesCache = {}
local insideGarage = false
local garageExitBlip = nil
local entryGarageCoords = nil
local spawnedVehicles = {}
local vehiclesData = {}

local UpdatePropertyCache

local function DrawText3D(coords, text)
    local onScreen, _x, _y = World3dToScreen2d(coords.x, coords.y, coords.z)
    local px, py, pz = table.unpack(GetGameplayCamCoords())
    local dist = #(vector3(px, py, pz) - coords)
    local scale = (1 / dist) * 2
    local fov = (1 / GetGameplayCamFov()) * 100
    scale = scale * fov

    if onScreen then
        SetTextScale(0.0 * scale, 0.55 * scale)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 255)
        SetTextDropshadow(0, 0, 0, 0, 255)
        SetTextEdge(2, 0, 0, 0, 150)
        SetTextDropShadow()
        SetTextOutline()
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
    end
end

local function GetGroundZ(x, y, z)
    local rayHandle = StartShapeTestRay(x, y, z + 10.0, x, y, z - 10.0, 1, 0, 0)
    local _, hit, endCoords = GetShapeTestResult(rayHandle)

    if hit then
        return endCoords.z
    end

    local _, groundZ = GetGroundZFor_3dCoord(x, y, z + 1000.0, false)
    return groundZ
end

local function RotationToDirection(rotation)
    local adjustedRotation = vector3(
        (math.pi / 180) * rotation.x,
        (math.pi / 180) * rotation.y,
        (math.pi / 180) * rotation.z
    )

    local direction = vector3(
        -math.sin(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        math.cos(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
        math.sin(adjustedRotation.x)
    )

    return direction
end

local function PerformRaycast()
    local playerPed = PlayerPedId()
    local camCoords = GetGameplayCamCoord()
    local camRot = GetGameplayCamRot(2)

    local distance = 10.0
    local direction = RotationToDirection(camRot)
    local destination = vector3(
        camCoords.x + direction.x * distance,
        camCoords.y + direction.y * distance,
        camCoords.z + direction.z * distance
    )

    local rayHandle = StartShapeTestRay(camCoords.x, camCoords.y, camCoords.z, destination.x, destination.y, destination.z, -1, playerPed, 0)
    local _, hit, endCoords, _, _ = GetShapeTestResult(rayHandle)

    if hit == 1 then
        return endCoords
    else
        local defaultDistance = 5.0
        return vector3(
            camCoords.x + direction.x * defaultDistance,
            camCoords.y + direction.y * defaultDistance,
            camCoords.z + direction.z * defaultDistance
        )
    end
end

function StartGaragePlacement(propertyLocation, propertyId)
    if placingGarage then return end

    placingGarage = true
    propertyCoords = propertyLocation
    currentPropertyId = propertyId

    local vehicleModel = `panto`
    local ped = PlayerPedId()

    ClearPedTasks(ped)

    local props = {
        GetHashKey("prop_npc_phone_02"),
        GetHashKey("prop_amb_phone"),
        GetHashKey("prop_phone_ing"),
        GetHashKey("p_amb_phone_01")
    }

    for _, propHash in ipairs(props) do
        local prop = GetClosestObjectOfType(GetEntityCoords(ped), 2.0, propHash, false, false, false)
        if DoesEntityExist(prop) then
            DeleteEntity(prop)
        end
    end

    lib.requestModel(vehicleModel)
    garageEntity = CreateVehicle(vehicleModel, 0, 0, 0, 0.0, false, false)

    if not DoesEntityExist(garageEntity) then
        placingGarage = false
        TriggerEvent("Notify", "negado", _L('error_creating_vehicle'), 5000)
        return
    end

    SetEntityCollision(garageEntity, false, false)
    SetEntityAlpha(garageEntity, 180, false)
    SetEntityCompletelyDisableCollision(garageEntity, false, false)

    local currentHeading = 0.0
    local placing = true
    local confirmed = false
    local maxDistance = CFG['preferences'].maxGarageDistance or 50.0

    lib.showTextUI(_L('textui_placement_controls'), {
        position = "left-center",
        icon = 'fa-solid fa-warehouse'
    })

    CreateThread(function()
        while placing do
            Wait(0)

            DisableControlAction(0, 14, true)
            DisableControlAction(0, 15, true)
            DisableControlAction(0, 191, true)
            DisableControlAction(0, 194, true)
            DisableControlAction(0, 37, true)

            local hitCoords = PerformRaycast()

            SetEntityCoords(garageEntity, hitCoords.x, hitCoords.y, hitCoords.z, false, false, false, false)
            SetEntityHeading(garageEntity, currentHeading)

            local distance = #(vector3(propertyCoords.x, propertyCoords.y, propertyCoords.z) - hitCoords)
            local color = distance <= maxDistance and {0, 255, 0} or {255, 0, 0}

            DrawMarker(28, hitCoords.x, hitCoords.y, hitCoords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.1, 0.1, 0.1, color[1], color[2], color[3], 100, false, false, 2, false, nil, nil, false)

            if IsDisabledControlJustPressed(0, 14) then
                currentHeading = currentHeading - 5.0
                if currentHeading < 0 then currentHeading = 360.0 end
            end

            if IsDisabledControlJustPressed(0, 15) then
                currentHeading = currentHeading + 5.0
                if currentHeading > 360 then currentHeading = 0.0 end
            end

            if IsDisabledControlJustPressed(0, 191) then
                if distance <= maxDistance then
                    confirmed = true
                    placing = false
                else
                    TriggerEvent("Notify", "negado", _L('garage_too_far', distance, maxDistance), 3000)
                end
            end

            if IsDisabledControlJustPressed(0, 194) then
                confirmed = false
                placing = false
            end
        end
    end)

    while placing do
        Wait(100)
    end

    lib.hideTextUI()

    if confirmed and DoesEntityExist(garageEntity) then
        local vehCoords = GetEntityCoords(garageEntity)
        local vehHeading = GetEntityHeading(garageEntity)

        DeleteEntity(garageEntity)
        garageEntity = nil

        ConfirmGaragePlacement(vehCoords, vehHeading)
    else
        CancelGaragePlacement()
    end

    SetModelAsNoLongerNeeded(vehicleModel)
end

function ConfirmGaragePlacement(coords, heading)
    placingGarage = false

    if DoesEntityExist(garageEntity) then
        SetEntityAsMissionEntity(garageEntity, false, true)
        DeleteVehicle(garageEntity)
        DeleteEntity(garageEntity)
        garageEntity = nil
    end

    SetModelAsNoLongerNeeded(`panto`)

    local result = lib.callback.await('homes:setGaragePosition', false, {
        x = coords.x,
        y = coords.y,
        z = coords.z,
        heading = heading,
        propertyId = currentPropertyId
    })

    if result and result.success then
        local propertyId = result.propertyId
        local garageCoords = vector3(coords.x, coords.y, coords.z)

        if garagesCache[propertyId] then
            garagesCache[propertyId].coords = garageCoords
            garagesCache[propertyId].heading = heading
        else
            garagesCache[propertyId] = {
                coords = garageCoords,
                heading = heading,
                name = result.propertyName or "Casa"
            }
        end

        if garageBlips[propertyId] then
            RemoveBlip(garageBlips[propertyId])
        end

        local allProperties = lib.callback.await('homes:getAllUserProperties', false)
        if allProperties and allProperties.success then
            UpdatePropertyCache(allProperties.properties)
        end
    end

    currentPropertyId = nil
end

function CancelGaragePlacement()
    placingGarage = false

    if DoesEntityExist(garageEntity) then
        SetEntityAsMissionEntity(garageEntity, false, true)
        DeleteVehicle(garageEntity)
        DeleteEntity(garageEntity)
        garageEntity = nil
    end

    SetModelAsNoLongerNeeded(`panto`)
end

RegisterNetEvent('homes:startGaragePlacement', function(coords, propertyId)
    if not coords then
        TriggerEvent("Notify", "negado", _L('property_coords_not_found'), 5000)
        return
    end
    StartGaragePlacement(coords, propertyId)
end)

RegisterNetEvent('homes:cancelGaragePlacement', function()
    CancelGaragePlacement()
end)



local function RemoveGarageBlip(propertyId)
    if garageBlips[propertyId] then
        RemoveBlip(garageBlips[propertyId])
        garageBlips[propertyId] = nil
    end
end

local function CreateHouseBlip(coords, houseName)
    local blipConfig = CFG['preferences'].houseBlip
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)

    SetBlipSprite(blip, blipConfig.sprite)
    SetBlipDisplay(blip, 4)
    SetBlipColour(blip, blipConfig.color)
    SetBlipScale(blip, blipConfig.scale)
    SetBlipAsShortRange(blip, true)

    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(houseName)
    EndTextCommandSetBlipName(blip)

    return blip
end

local function RemoveHouseBlip(propertyId)
    if houseBlips[propertyId] then
        RemoveBlip(houseBlips[propertyId])
        houseBlips[propertyId] = nil
    end
end

local function ClearAllBlips()
    for propertyId, _ in pairs(garageBlips) do
        RemoveGarageBlip(propertyId)
    end

    for propertyId, _ in pairs(houseBlips) do
        RemoveHouseBlip(propertyId)
    end

    garagesCache = {}
    housesCache = {}
end

UpdatePropertyCache = function(properties)
    ClearAllBlips()

    for _, property in ipairs(properties) do
        local propertyId = property.id

        if property.garageData and property.garageData.x then
            garagesCache[propertyId] = {
                coords = vector3(property.garageData.x, property.garageData.y, property.garageData.z),
                heading = property.garageData.heading,
                name = property.name
            }
        end

        if property.houseCoords then
            housesCache[propertyId] = {
                coords = property.houseCoords,
                name = property.name
            }

            houseBlips[propertyId] = CreateHouseBlip(property.houseCoords, property.name)
        end
    end
end

RegisterNetEvent('homes:updatePropertyCache', function(properties)
    UpdatePropertyCache(properties)
end)

RegisterNetEvent('homes:removePropertyAccess', function(propertyId)
    RemoveGarageBlip(propertyId)
    RemoveHouseBlip(propertyId)

    garagesCache[propertyId] = nil
    housesCache[propertyId] = nil
end)


local function DespawnGarageVehicles()
    for _, vehicle in ipairs(spawnedVehicles) do
        if DoesEntityExist(vehicle) then
            SetEntityAsMissionEntity(vehicle, false, true)
            DeleteVehicle(vehicle)
            DeleteEntity(vehicle)
        end
    end

    spawnedVehicles = {}
    vehiclesData = {}
end

local function SpawnGarageVehicles()
    DebugPrint('[DEBUG] SpawnGarageVehicles chamado')

    local result = lib.callback.await('homes:getUserVehicles', false)

    if not result or not result.success or not result.vehicles then
        DebugPrint('[DEBUG] Nenhum veículo encontrado')
        return
    end

    local vehicles = result.vehicles
    local garageSpots = CFG['preferences'].garageSpots

    if not garageSpots then
        DebugPrint('[DEBUG] garageSpots não configurado')
        return
    end

    spawnedVehicles = {}
    vehiclesData = {}

    for i, vehicleInfo in ipairs(vehicles) do
        if i > #garageSpots then break end

        local spot = garageSpots[i]

        if vehicleInfo.model then
            local modelHash = GetHashKey(vehicleInfo.model)

            RequestModel(modelHash)
            local timeout = GetGameTimer() + 10000
            while not HasModelLoaded(modelHash) and GetGameTimer() < timeout do
                Wait(10)
            end

            if HasModelLoaded(modelHash) then
                local vehicle = CreateVehicle(modelHash, spot.x, spot.y, spot.z, spot.w or 0.0, false, false)

                if DoesEntityExist(vehicle) then
                    SetVehicleOnGroundProperly(vehicle)
                    FreezeEntityPosition(vehicle, true)
                    SetVehicleDoorsLocked(vehicle, 1)

                    table.insert(spawnedVehicles, vehicle)
                    vehiclesData[vehicle] = vehicleInfo

                    DebugPrint(string.format('[DEBUG] Veículo %s criado na vaga %d', vehicleInfo.model, i))
                end

                SetModelAsNoLongerNeeded(modelHash)
            end
        end
    end
end

CreateThread(function()
    if CFG['preferences'].garageEnabled == false then return end
    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)

        local closestGarage = nil
        local closestDistance = 5.0

        for propertyId, garageData in pairs(garagesCache) do
            local distance = #(coords - garageData.coords)

            if distance < closestDistance then
                closestDistance = distance
                closestGarage = garageData
            end
        end

        if closestGarage then
            sleep = 0
            nearGarage = true
            currentGarageCoords = closestGarage.coords

            local markerConfig = CFG['preferences'].garageMarker
            DrawMarker(
                markerConfig.type,
                closestGarage.coords.x, closestGarage.coords.y, closestGarage.coords.z,
                0.0, 0.0, 0.0,
                0.0, 0.0, 0.0,
                markerConfig.scale.x, markerConfig.scale.y, markerConfig.scale.z,
                markerConfig.r, markerConfig.g, markerConfig.b, markerConfig.a,
                markerConfig.bobUpAndDown,
                markerConfig.faceCamera,
                2,
                markerConfig.rotate,
                nil,
                nil,
                false
            )

            if closestDistance < 2.0 then
                local ped = PlayerPedId()
                local inVehicle = IsPedInAnyVehicle(ped, false)
                nearGarageInVehicle = inVehicle

                if inVehicle then
                    DrawText3D(closestGarage.coords + vector3(0.0, 0.0, 1.0), _L('text3d_store_vehicle'))
                    pendingStoreVehicle = closestGarage
                else
                    pendingStoreVehicle = nil
                    DrawText3D(closestGarage.coords + vector3(0.0, 0.0, 1.0), _L('text3d_access_garage'))
                end
            else
                nearGarageInVehicle = false
                pendingStoreVehicle = nil
            end
        else
            nearGarage = false
            nearGarageInVehicle = false
            pendingStoreVehicle = nil
            currentGarageCoords = nil
        end

        Wait(sleep)
    end
end)

function EnterGarageInterior()
    local interiorConfig = CFG['preferences'].garageInterior
    local exitConfig = CFG['preferences'].garageExit
    local ped = PlayerPedId()

    if currentGarageCoords then
        entryGarageCoords = vector3(currentGarageCoords.x, currentGarageCoords.y, currentGarageCoords.z)
    end

    local vehicleToDelete = nil
    if IsPedInAnyVehicle(ped, false) then
        vehicleToDelete = GetVehiclePedIsIn(ped, false)
        if DoesEntityExist(vehicleToDelete) then
            vehicleToDelete = NetworkGetNetworkIdFromEntity(vehicleToDelete)
        else
            vehicleToDelete = nil
        end
    end

    DoScreenFadeOut(500)
    Wait(500)

    if vehicleToDelete then
        TriggerServerEvent('homes:deleteVehicleBeforeEnterGarage', vehicleToDelete)
        Wait(100)
    end

    DebugPrint('[DEBUG CLIENT] Pedindo para entrar no bucket')
    local enteredBucket = lib.callback.await('homes:enterGarageDimensionSync', false)

    if not enteredBucket then
        DebugPrint('[DEBUG CLIENT] ERRO: Não conseguiu entrar no bucket!')
        DoScreenFadeIn(500)
        return
    end

    DebugPrint('[DEBUG CLIENT] Confirmado: Entrou no bucket', enteredBucket)

    Wait(100)

    DebugPrint('[DEBUG CLIENT] Requisitando colisão do interior')
    RequestCollisionAtCoord(interiorConfig.coords.x, interiorConfig.coords.y, interiorConfig.coords.z)

    local collisionTimeout = GetGameTimer() + 15000
    local collisionLoaded = false

    while GetGameTimer() < collisionTimeout do
        if HasCollisionLoadedAroundEntity(ped) then
            collisionLoaded = true
            DebugPrint('[DEBUG CLIENT] Colisão da garagem carregada com sucesso!')
            break
        end
        Wait(100)
    end

    if not collisionLoaded then
        DebugPrint('[DEBUG CLIENT] AVISO: Timeout ao carregar colisão da garagem!')
    end

    DebugPrint('[DEBUG CLIENT] Teleportando para interior')
    SetEntityCoords(ped, interiorConfig.coords.x, interiorConfig.coords.y, interiorConfig.coords.z, false, false, false,
        false)
    SetEntityHeading(ped, interiorConfig.heading)

    insideGarage = true

    if not garageExitBlip then
        garageExitBlip = AddBlipForCoord(exitConfig.coords.x, exitConfig.coords.y, exitConfig.coords.z)
        SetBlipSprite(garageExitBlip, 357)
        SetBlipColour(garageExitBlip, 1)
        SetBlipScale(garageExitBlip, 0.6)
        SetBlipAsShortRange(garageExitBlip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(_L('blip_garage_exit'))
        EndTextCommandSetBlipName(garageExitBlip)
    end

    Wait(500)
    DoScreenFadeIn(500)

    Wait(500)

    DebugPrint('[DEBUG CLIENT] Chamando SpawnGarageVehicles')
    SpawnGarageVehicles()

    CreateThread(function()
        while insideGarage do
            Wait(500)

            local ped = PlayerPedId()

            if IsPedInAnyVehicle(ped, false) then
                local vehicle = GetVehiclePedIsIn(ped, false)

                if GetPedInVehicleSeat(vehicle, -1) == ped then
                    DebugPrint('[DEBUG CLIENT] Jogador entrou em veículo, iniciando warp')
                    WarpVehicleOutOfGarage(vehicle)
                    break
                end
            end
        end
    end)
end

function ExitGarageInterior()
    local ped = PlayerPedId()

    if not entryGarageCoords then
        return
    end

    DoScreenFadeOut(500)
    Wait(500)

    lib.callback.await('homes:exitGarageDimension', false)

    DespawnGarageVehicles()

    DebugPrint('[DEBUG CLIENT] Requisitando colisão para saída da garagem')
    RequestCollisionAtCoord(entryGarageCoords.x, entryGarageCoords.y, entryGarageCoords.z)

    local collisionTimeout = GetGameTimer() + 10000
    while GetGameTimer() < collisionTimeout do
        if HasCollisionLoadedAroundEntity(ped) then
            DebugPrint('[DEBUG CLIENT] Colisão da saída carregada!')
            break
        end
        Wait(100)
    end

    SetEntityCoords(ped, entryGarageCoords.x, entryGarageCoords.y, entryGarageCoords.z, false, false, false, false)
    SetEntityHeading(ped, 0.0)

    insideGarage = false
    entryGarageCoords = nil

    if garageExitBlip then
        RemoveBlip(garageExitBlip)
        garageExitBlip = nil
    end

    Wait(500)
    DoScreenFadeIn(500)
end

function WarpVehicleOutOfGarage(vehicle)
    if not entryGarageCoords then
        return
    end

    local ped = PlayerPedId()
    local exitConfig = CFG['preferences'].garageExit

    FreezeEntityPosition(vehicle, true)

    local camera = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamActive(camera, true)
    RenderScriptCams(true, true, 1000, true, false)

    local startTime = GetGameTimer()
    local duration = 3000

    CreateThread(function()
        while GetGameTimer() - startTime < duration do
            Wait(0)

            local vehPos = GetEntityCoords(vehicle)
            local vehForward = GetEntityForwardVector(vehicle)

            local camPos = vector3(
                vehPos.x - (vehForward.x * 2.5),
                vehPos.y - (vehForward.y * 2.5),
                vehPos.z + 1.0
            )

            SetCamCoord(camera, camPos.x, camPos.y, camPos.z)
            PointCamAtEntity(camera, vehicle, 0.0, 0.0, 0.0, true)
        end
    end)
    DoScreenFadeOut(1500)
    Wait(duration)

    local selectedVehicleData = vehiclesData[vehicle]
    if not selectedVehicleData then
        local modelHash = GetEntityModel(vehicle)
        selectedVehicleData = { model = modelHash, mods = {} }
    end

    DebugPrint('[DEBUG CLIENT] Teleportando jogador para saída da garagem')
    SetEntityCoords(ped, exitConfig.coords.x, exitConfig.coords.y, exitConfig.coords.z, false, false, false, false)
    SetEntityHeading(ped, exitConfig.heading)

    DebugPrint('[DEBUG CLIENT] Despawnando todos os veículos')
    DespawnGarageVehicles()

    DebugPrint('[DEBUG CLIENT] Deletando camera')
    RenderScriptCams(false, false, 0, true, false)
    DestroyCam(camera, false)

    DebugPrint('[DEBUG CLIENT] Movendo jogador para bucket 0')
    lib.callback.await('homes:exitGarageDimension', false)

    Wait(500)

    DebugPrint('[DEBUG CLIENT] Requisitando colisão para saída externa')
    RequestCollisionAtCoord(entryGarageCoords.x, entryGarageCoords.y, entryGarageCoords.z)

    local collisionTimeout = GetGameTimer() + 10000
    while GetGameTimer() < collisionTimeout do
        if HasCollisionLoadedAroundEntity(ped) then
            DebugPrint('[DEBUG CLIENT] Colisão da saída externa carregada!')
            break
        end
        Wait(100)
    end

    DebugPrint('[DEBUG CLIENT] Teleportando jogador para saída externa')
    SetEntityCoords(ped, entryGarageCoords.x, entryGarageCoords.y, entryGarageCoords.z, false, false, false, false)

    insideGarage = false

    if garageExitBlip then
        RemoveBlip(garageExitBlip)
        garageExitBlip = nil
    end

    vehiclesData = {}

    Wait(500)

    DoScreenFadeIn(500)

    DebugPrint('[DEBUG CLIENT] Triggando evento server ds-homes:createVehicle')
    local success = lib.callback.await('ds-homes:createVehicle', false, selectedVehicleData)

    if success then
        DebugPrint('[DEBUG CLIENT] ✓ Veículo criado com sucesso')
    else
        DebugPrint('[DEBUG CLIENT] ERRO: Falha ao criar veículo')
    end

    entryGarageCoords = nil
end

CreateThread(function()
    if CFG['preferences'].garageEnabled == false then return end
    while true do
        local sleep = 1000

        if insideGarage then
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            local exitConfig = CFG['preferences'].garageExit
            local distance = #(coords - exitConfig.coords)

            if distance < 10.0 then
                sleep = 5

                local markerConfig = CFG['preferences'].garageMarker
                DrawMarker(
                    markerConfig.type,
                    exitConfig.coords.x, exitConfig.coords.y, exitConfig.coords.z,
                    0.0, 0.0, 0.0,
                    0.0, 0.0, 0.0,
                    markerConfig.scale.x, markerConfig.scale.y, markerConfig.scale.z,
                    255, 0, 0, markerConfig.a,
                    markerConfig.bobUpAndDown,
                    markerConfig.faceCamera,
                    2,
                    markerConfig.rotate,
                    nil,
                    nil,
                    false
                )

                if distance < 2.0 then
                    DrawText3D(exitConfig.coords + vector3(0.0, 0.0, 1.0), _L('text3d_exit_garage'))

                    if IsControlJustPressed(0, 38) then
                        ExitGarageInterior()
                    end
                end
            end
        end

        Wait(sleep)
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then
        return
    end

    DespawnGarageVehicles()

    if garageExitBlip then
        RemoveBlip(garageExitBlip)
        garageExitBlip = nil
    end

    for propertyId, _ in pairs(garageBlips) do
        RemoveGarageBlip(propertyId)
    end

    for propertyId, _ in pairs(houseBlips) do
        RemoveHouseBlip(propertyId)
    end
end)

CreateThread(function()
    while true do
        Wait(3000)
        local ok, allProperties = pcall(lib.callback.await, 'homes:getAllUserProperties', false)
        if ok and allProperties and allProperties.success and UpdatePropertyCache then
            UpdatePropertyCache(allProperties.properties)

            local expected = 0
            for _, p in ipairs(allProperties.properties) do
                if p.houseCoords then expected = expected + 1 end
            end

            if expected == 0 then return end

            local actual = 0
            for _ in pairs(houseBlips) do actual = actual + 1 end

            if actual >= expected then return end
        end
    end
end)

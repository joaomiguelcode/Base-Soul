local blips = {}
local crate
local parachute
local particleId = 0
local active = false

local megaBlips = {}
local megaCrate = nil
local megaParachute = nil
local megaParticleId = 0
local megaActive = false

local function requestParticle(dict)
    RequestNamedPtfxAsset(dict)
    while not HasNamedPtfxAssetLoaded(dict) do
        Citizen.Wait(50)
    end

    UseParticleFxAssetNextCall(dict);
end

local function drawParticle(x, y, z, particleDict, particleName)
    requestParticle(particleDict)
    particleId = StartParticleFxLoopedAtCoord(particleName, x, y, z, 0.0, 0.0, 0.0, 2.0, false, false, false, false);
end

local function createAirSupplyBlip(index, delete, x, y, z, sprite, colour, scale, text)
    if not delete then
        blips[index] = AddBlipForCoord(x, y, z)
        SetBlipSprite(blips[index],sprite)
        SetBlipColour(blips[index],colour)
        SetBlipScale(blips[index],scale)
        SetBlipAsShortRange(blips[index],true)

        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(text)
        EndTextCommandSetBlipName(blips[index])
    else
        if DoesBlipExist(blips[index]) then
            RemoveBlip(blips[index])
        end
        blips[index] = nil
    end
end

RegisterNetEvent("common:airsupply:client:stop",function()
    if DoesEntityExist(crate) then
        DeleteEntity(crate)
    end

    if DoesEntityExist(parachute) then
        DeleteEntity(parachute)
    end

    crate = nil
    parachute = nil
    active = false

    LocalPlayer.state["InAirDrop"] = false

    createAirSupplyBlip("airSupplyArea", true)
    createAirSupplyBlip("airSupplyCenterFalling", true)
    createAirSupplyBlip("airSupplyCenterOnFloor", true)

    exports["target"]:RemCircleZone("common:airSupply")
end)

RegisterNetEvent("common:airsupply:client:start",function(_coords)
    TriggerEvent("Notify","airDrop","Um <b>Airdrop</b> de "..Supply.eventsType[_coords.indexEvent].name.." foi lançado, a localização está em seu mapa.",30000)

    local crateObj = GetHashKey("ex_prop_crate_closed_bc")
    local parachuteObj = GetHashKey("p_parachute1_mp_dec")
    local sky = _coords.z + 200
    local floor = _coords.z - 1.0

    crate = CreateObject(crateObj, _coords.x, _coords.y, sky, false, true, false)
    SetEntityLodDist(crate, 450)
    SetEntityAsMissionEntity(crate,true,true)

    parachute = CreateObject(parachuteObj, _coords.x, _coords.y, sky, false, true, false)
    FreezeEntityPosition(crate, true)
    FreezeEntityPosition(parachute, true)
    AttachEntityToEntity(parachute, crate, 0, 0.0, 0.0, 3.4, 0.0, 0.0, 0.0, false, false, false, true, 2, true)

    blips["airSupplyArea"] = AddBlipForRadius(_coords.x, _coords.y, _coords.z, RADIUS_ZONE)
    SetBlipColour(blips["airSupplyArea"], 49)
    SetBlipAlpha(blips["airSupplyArea"], 70)
    
    createAirSupplyBlip("airSupplyCenterFalling", false, _coords.x, _coords.y, _coords.z, 94, 0, 1.0, "~w~Air Supply de "..Supply.eventsType[_coords.indexEvent].name)
    drawParticle(_coords.x, _coords.y, _coords.z-1.0, "core", "exp_grd_flare")

    ThreadZone(_coords)
    active = true

    while sky > floor do
        if not DoesEntityExist(crate) then
            break
        end

        sky = sky - 0.1
        SetEntityCoords(crate, _coords.x, _coords.y, sky, false, false, false, false)

        local ped = PlayerPedId()
        local pedCoords = GetEntityCoords(ped)

        if #(pedCoords - vector3(_coords.x, _coords.y, sky)) <= 1.7 then
            SetEntityHealth(ped,101)
        end

        if sky - floor <= 1 then
            if parachute and DoesEntityExist(parachute) then
                DeleteEntity(parachute)
            end

            createAirSupplyBlip("airSupplyCenterFalling", true)
            createAirSupplyBlip("airSupplyCenterOnFloor", false, _coords.x, _coords.y, _coords.z, 478, 0, 1.0, "~w~Air Supply")
            StopParticleFxLooped(particleId, false)
            SetEntityCoords(crate,_coords.x,_coords.y,floor,false,false,false,false)
            PlaceObjectOnGroundProperly(crate)
            FreezeEntityPosition(crate, true)

            exports["target"]:AddCircleZone("common:airSupply",vector3( _coords.x, _coords.y, _coords.z),2.75,{
                name = "common:airSupply",
                heading = 3374176
            },{
			    shop = "airSupply",
                Distance = 2.0,
                options = {
                    {
                        event = "common:airsupply:Recieve",
                        label = "Abrir",
                        tunnel = "server"
                    }
                }
            })
            break
        end

        Citizen.Wait(260)
    end
end)

local RADIUS_ZONE = 145.0
local RADIUS_ZONE_INNER = 147.0

function ThreadZone(_coords)
    local radius = RADIUS_ZONE * 2
    LocalPlayer.state["InAirDrop"] = false
    local killedForLeavingZone = false

    CreateThread(function()
        while active do
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            local distance = #(coords - vec3(_coords.x, _coords.y, _coords.z))

            if distance <= 850.0 then
                DrawMarker(1, _coords.x, _coords.y, _coords.z - 100.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, radius, radius, 200.0, Supply.eventsType[_coords.indexEvent].color[1], Supply.eventsType[_coords.indexEvent].color[2], Supply.eventsType[_coords.indexEvent].color[3], 250, false, false, 2, false)
                Wait(1)
            else
                Wait(1000)
            end
        end
    end)

    CreateThread(function()
        while active do
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            local distance = #(coords - vec3(_coords.x, _coords.y, _coords.z))

            if distance <= RADIUS_ZONE_INNER then
                killedForLeavingZone = false
                if not LocalPlayer.state["InAirDrop"] then
                    LocalPlayer.state["InAirDrop"] = true
                    TriggerEvent('Notify','airDrop','Entrou na zona do Airdrop, PVP liberado! arma: '..Supply.eventsType[_coords.indexEvent].name,5000)
                end
                if LocalPlayer.state["InAirDrop"] then
                    local _,currentWeapon = GetCurrentPedWeapon(ped)
                    if currentWeapon and currentWeapon ~= GetHashKey("WEAPON_UNARMED") then
                        if not Supply.eventsType[_coords.indexEvent].weapons[currentWeapon] then
                            SetCurrentPedWeapon(ped, GetHashKey("WEAPON_UNARMED"), true)
                            TriggerEvent('Notify','airDrop','Você não pode usar esse armamento nesse evento!',5000)
                        end
                    end
                end
            elseif distance <= RADIUS_ZONE then
                if not LocalPlayer.state["InAirDrop"] then
                    LocalPlayer.state["InAirDrop"] = true
                    TriggerEvent('Notify','airDrop','Entrou na zona do Airdrop, PVP liberado! arma: '..Supply.eventsType[_coords.indexEvent].name,5000)
                end
            else
                if LocalPlayer.state["InAirDrop"] and not killedForLeavingZone then
                    killedForLeavingZone = true
                    local health = GetEntityHealth(ped)
                    if health > 101 and not LocalPlayer.state["Invincible"] then
                        SetEntityHealth(ped,100)
                        TriggerEvent('Notify','airDrop','Voce morreu por sair da zona!',8000)
                    end
                end
            end

            Wait(200)
        end
    end)
end

function cRP.IsPlayingAnim(anim,anim2)
    return IsEntityPlayingAnim(PlayerPedId(),anim,anim2,3)
end

function cRP.isInzone()
    return LocalPlayer.state["InAirDrop"]
end

RegisterNetEvent('reset:inZone',function()
    LocalPlayer.state["InAirDrop"] = false
end)

-- =====================================================================
-- MEGA DROP
-- =====================================================================

RegisterNetEvent("common:megadrop:openUI")
AddEventHandler("common:megadrop:openUI", function()
    SetNuiFocus(true, true)
    SendNUIMessage({ action = "openMegaDrop" })
end)

RegisterNUICallback("closeMegaDrop", function(data, cb)
    SetNuiFocus(false, false)
    cb({ ok = true })
end)

RegisterNUICallback("launchMegaDrop", function(data, cb)
    local coords
    if data.locationType == "custom" then
        coords = { x = data.x, y = data.y, z = data.z }
    else
        local ped = PlayerPedId()
        local c = GetEntityCoords(ped)
        coords = { x = c.x, y = c.y, z = c.z }
    end
    TriggerServerEvent("common:megadrop:launch", coords, data.items)
    SetNuiFocus(false, false)
    cb({ ok = true })
end)

RegisterNetEvent("common:megadrop:client:stop")
AddEventHandler("common:megadrop:client:stop", function()
    if DoesEntityExist(megaCrate) then DeleteEntity(megaCrate) end
    if DoesEntityExist(megaParachute) then DeleteEntity(megaParachute) end
    megaCrate = nil
    megaParachute = nil
    megaActive = false

    for _, blip in pairs(megaBlips) do
        if DoesBlipExist(blip) then RemoveBlip(blip) end
    end
    megaBlips = {}

    if megaParticleId ~= 0 then
        StopParticleFxLooped(megaParticleId, false)
        megaParticleId = 0
    end

    exports["target"]:RemCircleZone("common:megaSupply")
end)

RegisterNetEvent("common:megadrop:client:start")
AddEventHandler("common:megadrop:client:start", function(_coords)
    local crateObj = GetHashKey("xm3_prop_xm3_crate_supp_01a")
    local parachuteObj = GetHashKey("p_parachute1_mp_dec")
    local sky = _coords.z + 200
    local floor = _coords.z - 1.0

    megaCrate = CreateObject(crateObj, _coords.x, _coords.y, sky, false, true, false)
    SetEntityLodDist(megaCrate, 450)
    SetEntityAsMissionEntity(megaCrate, true, true)

    megaParachute = CreateObject(parachuteObj, _coords.x, _coords.y, sky, false, true, false)
    FreezeEntityPosition(megaCrate, true)
    FreezeEntityPosition(megaParachute, true)
    AttachEntityToEntity(megaParachute, megaCrate, 0, 0.0, 0.0, 3.4, 0.0, 0.0, 0.0, false, false, false, true, 2, true)

    megaBlips["area"] = AddBlipForRadius(_coords.x, _coords.y, _coords.z, RADIUS_ZONE)
    SetBlipColour(megaBlips["area"], 5)
    SetBlipAlpha(megaBlips["area"], 70)

    megaBlips["falling"] = AddBlipForCoord(_coords.x, _coords.y, _coords.z)
    SetBlipSprite(megaBlips["falling"], 94)
    SetBlipColour(megaBlips["falling"], 5)
    SetBlipScale(megaBlips["falling"], 1.3)
    SetBlipAsShortRange(megaBlips["falling"], true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("~y~MEGA DROP")
    EndTextCommandSetBlipName(megaBlips["falling"])

    requestParticle("scr_agencyheistb")
    megaParticleId = StartParticleFxLoopedAtCoord("scr_agency3b_blding_smoke", _coords.x, _coords.y, _coords.z - 1.0, 0.0, 0.0, 0.0, 3.0, false, false, false, false)
    SetParticleFxLoopedColour(megaParticleId, 0.0, 0.4, 1.0, false)
    SetParticleFxLoopedAlpha(megaParticleId, 1.0)

    megaActive = true
    ThreadMegaZone(_coords)

    while sky > floor do
        if not DoesEntityExist(megaCrate) then break end

        sky = sky - 0.1
        SetEntityCoords(megaCrate, _coords.x, _coords.y, sky, false, false, false, false)

        local ped = PlayerPedId()
        local pedCoords = GetEntityCoords(ped)
        if #(pedCoords - vector3(_coords.x, _coords.y, sky)) <= 1.7 then
            SetEntityHealth(ped, 101)
        end

        if sky - floor <= 1 then
            if megaParachute and DoesEntityExist(megaParachute) then
                DeleteEntity(megaParachute)
            end

            if DoesBlipExist(megaBlips["falling"]) then RemoveBlip(megaBlips["falling"]) end
            megaBlips["falling"] = nil

            megaBlips["floor"] = AddBlipForCoord(_coords.x, _coords.y, _coords.z)
            SetBlipSprite(megaBlips["floor"], 478)
            SetBlipColour(megaBlips["floor"], 5)
            SetBlipScale(megaBlips["floor"], 1.3)
            SetBlipAsShortRange(megaBlips["floor"], true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString("~y~MEGA DROP")
            EndTextCommandSetBlipName(megaBlips["floor"])

            SetEntityCoords(megaCrate, _coords.x, _coords.y, floor, false, false, false, false)
            PlaceObjectOnGroundProperly(megaCrate)
            FreezeEntityPosition(megaCrate, true)

            exports["target"]:AddCircleZone("common:megaSupply", vector3(_coords.x, _coords.y, _coords.z), 2.75, {
                name = "common:megaSupply",
                heading = 3374176
            }, {
                shop = "megaSupply",
                Distance = 2.0,
                options = {
                    {
                        event = "common:megadrop:Recieve",
                        label = "Abrir Mega Drop",
                        tunnel = "server"
                    }
                }
            })
            break
        end

        Citizen.Wait(260)
    end
end)

RegisterNetEvent("common:megadrop:client:sync")
AddEventHandler("common:megadrop:client:sync", function(_coords)
    local crateObj = GetHashKey("ex_prop_crate_closed_bc")
    local floor = _coords.z - 1.0

    megaCrate = CreateObject(crateObj, _coords.x, _coords.y, floor, false, true, false)
    SetEntityLodDist(megaCrate, 450)
    SetEntityAsMissionEntity(megaCrate, true, true)
    PlaceObjectOnGroundProperly(megaCrate)
    FreezeEntityPosition(megaCrate, true)

    megaBlips["area"] = AddBlipForRadius(_coords.x, _coords.y, _coords.z, RADIUS_ZONE)
    SetBlipColour(megaBlips["area"], 5)
    SetBlipAlpha(megaBlips["area"], 70)

    megaBlips["floor"] = AddBlipForCoord(_coords.x, _coords.y, _coords.z)
    SetBlipSprite(megaBlips["floor"], 478)
    SetBlipColour(megaBlips["floor"], 5)
    SetBlipScale(megaBlips["floor"], 1.3)
    SetBlipAsShortRange(megaBlips["floor"], true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("~y~MEGA DROP")
    EndTextCommandSetBlipName(megaBlips["floor"])

    requestParticle("scr_agencyheistb")
    megaParticleId = StartParticleFxLoopedAtCoord("scr_agency3b_blding_smoke", _coords.x, _coords.y, _coords.z - 1.0, 0.0, 0.0, 0.0, 3.0, false, false, false, false)
    SetParticleFxLoopedColour(megaParticleId, 0.0, 0.4, 1.0, false)
    SetParticleFxLoopedAlpha(megaParticleId, 1.0)

    megaActive = true
    ThreadMegaZone(_coords)

    exports["target"]:AddCircleZone("common:megaSupply", vector3(_coords.x, _coords.y, _coords.z), 2.75, {
        name = "common:megaSupply",
        heading = 3374176
    }, {
        shop = "megaSupply",
        Distance = 2.0,
        options = {
            {
                event = "common:megadrop:Recieve",
                label = "Abrir Mega Drop",
                tunnel = "server"
            }
        }
    })

    TriggerEvent("Notify", "airDrop", "Um <b>MEGA DROP</b> já está ativo no mapa!", 10000)
end)

function ThreadMegaZone(_coords)
    local radius = RADIUS_ZONE * 2
    local inZone = false
    local killedForLeavingZone = false

    CreateThread(function()
        while megaActive do
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            local distance = #(coords - vec3(_coords.x, _coords.y, _coords.z))

            if distance <= 850.0 then
                DrawMarker(1, _coords.x, _coords.y, _coords.z - 100.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, radius, radius, 200.0, 0, 100, 255, 250, false, false, 2, false)
                Wait(1)
            else
                Wait(1000)
            end
        end
    end)

    CreateThread(function()
        while megaActive do
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            local distance = #(coords - vec3(_coords.x, _coords.y, _coords.z))

            if distance <= RADIUS_ZONE then
                killedForLeavingZone = false
                if not inZone then
                    inZone = true
                    TriggerEvent('Notify', 'airDrop', 'Você entrou na zona do MEGA DROP!', 5000)
                end
            else
                if inZone and not killedForLeavingZone then
                    killedForLeavingZone = true
                    inZone = false
                    local health = GetEntityHealth(ped)
                    if health > 101 and not LocalPlayer.state["Invincible"] then
                        SetEntityHealth(ped, 100)
                        TriggerEvent('Notify', 'airDrop', 'Voce morreu por sair da zona!', 8000)
                    end
                end
            end

            Wait(200)
        end
    end)
end
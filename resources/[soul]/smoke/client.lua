local smokeGrenadeHash = GetHashKey("WEAPON_SMOK2GRENADE")
local grenadeObjectHash = 1833597651

Citizen.CreateThread(function()
    if IsWeaponValid(smokeGrenadeHash) then
        AddTextEntry("WT_GNADE_SMKK", Config.WeaponLabel)
    end
end)

local smokeSystemActive = false

RegisterNetEvent("smokegrenade:activate")
AddEventHandler("smokegrenade:activate", function()
    smokeSystemActive = true
    
    local ped = PlayerPedId()
    local weaponHash = GetHashKey("WEAPON_SMOK2GRENADE")
    
    GiveWeaponToPed(ped, weaponHash, 1, false, true)
    Citizen.Wait(100)
    SetCurrentPedWeapon(ped, weaponHash, true)
    
    Citizen.Wait(200)
    SetCurrentPedWeapon(ped, weaponHash, true)
    Citizen.CreateThread(function()
        while smokeSystemActive do
            local playerPed = PlayerPedId()
            local selectedWeapon = GetSelectedPedWeapon(playerPed)
            
            if selectedWeapon == smokeGrenadeHash then
                if IsPedShooting(playerPed) then
                    Citizen.Wait(2000)
                    
                    local playerCoords = GetEntityCoords(playerPed)
                    
                    Citizen.CreateThread(function()
                        Citizen.Wait(Config.ExplodeTime)
                        
                        local closestObject = GetClosestObjectOfType(
                            playerCoords.x, playerCoords.y, playerCoords.z,
                            100.0, grenadeObjectHash, false, false, false
                        )
                        
                        if DoesEntityExist(closestObject) then
                            local objectCoords = GetEntityCoords(closestObject)
                            SetEntityAsMissionEntity(closestObject, false, true)
                            DeleteEntity(closestObject)
                            TriggerServerEvent("mmsmokegrenade:explode", objectCoords)
                        end
                        
                        smokeSystemActive = false
                    end)
                end
            else
                Citizen.Wait(300)
            end
            
            Citizen.Wait(0)
        end
    end)
end)

RegisterNetEvent("mmsmokegrenade:explode")
AddEventHandler("mmsmokegrenade:explode", function(explosionCoords)
    local playerCoords = GetEntityCoords(PlayerPedId())
    local distance = #(playerCoords - explosionCoords)
    
    if distance < Config.SmokeVisibilityDistance then
        RequestNamedPtfxAsset("core")
        while not HasNamedPtfxAssetLoaded("core") do
            Citizen.Wait(0)
        end
        
        UseParticleFxAssetNextCall("core")
        local smokeEffect1 = StartParticleFxLoopedAtCoord(
            "exp_grd_grenade_smoke",
            explosionCoords.x, explosionCoords.y, explosionCoords.z + 0.2,
            0.0, 0.0, 0.0,
            Config.SmokeSize,
            false, false, false, false
        )
        
        local smokeEffect2 = StartParticleFxLoopedAtCoord(
            "weap_smoke_grenade",
            explosionCoords.x, explosionCoords.y, explosionCoords.z - 0.4,
            0.0, 0.0, 0.0,
            Config.SmokeSize,
            false, false, false, false
        )
        
        Citizen.Wait(Config.SmokeTime)
        
        StopParticleFxLooped(smokeEffect1, 0)
        StopParticleFxLooped(smokeEffect2, 0)
    end
end)
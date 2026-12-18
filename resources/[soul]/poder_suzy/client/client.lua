-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
nexte = {}
Tunnel.bindInterface(GetCurrentResourceName(),nexte)
nexte = Tunnel.getInterface(GetCurrentResourceName())
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIAVEIS
-----------------------------------------------------------------------------------------------------------------------------------------

local SuzyMiss = false
local SuzyMissAgua = false
-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNÇÕES --- NÃO MEXER ---
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("next_powers:MetGalaSuzyMiss")
AddEventHandler("next_powers:MetGalaSuzyMiss", function()
    SuzyMiss = not SuzyMiss
    local pedID = PlayerPedId()
    local pedIDCds = GetEntityCoords(pedID)
    RequestNamedPtfxAsset("core")
    while not HasNamedPtfxAssetLoaded("core") do
        Citizen.Wait(0)
    end
    if SuzyMiss then
        Citizen.CreateThread(function()
            while SuzyMiss do
                TriggerServerEvent("next_powers:MetGalaSuzyMiss",pedIDCds, pedID, "core", "sp_fire_trail_heli", 0.2, 6000)
                Citizen.Wait(1000)
            end
        end)
    end
end)
RegisterNetEvent("next_powers:MetGalaSuzyMiss2")
AddEventHandler("next_powers:MetGalaSuzyMiss2", function()
    local pedID = PlayerPedId()
    local pedIDCds = GetEntityCoords(pedID)
    local ped = GetPlayerPed(-1)
    RequestNamedPtfxAsset("scr_rcpaparazzo1")
    while not HasNamedPtfxAssetLoaded("scr_rcpaparazzo1") do
        Citizen.Wait(0)
    end

    if SuzyMiss then
        Citizen.CreateThread(function()
            while SuzyMiss do
                TriggerServerEvent("next_powers:MetGalaSuzyMiss2",pedIDCds, ped, "core", "sp_fire_trail_heli", 0.2, 6000)
                Citizen.Wait(1000)
            end
        end)
    end
end)
RegisterNetEvent("next_powers:Caminhar")
AddEventHandler("next_powers:Caminhar",function(source)
    local pedID = PlayerPedId(-1)
    local pIdCoords = GetEntityCoords(ped)
    local pedIDCds = GetEntityCoords(pedID)
    RequestNamedPtfxAsset("core")
    while not HasNamedPtfxAssetLoaded("core") do
        Citizen.Wait(0)
    end

    if SuzyMiss then
        Citizen.CreateThread(function()
            while SuzyMiss do
                pedIDCds = GetEntityCoords(pedID)
                Citizen.Wait(1)
            end
        end)
        Citizen.CreateThread(function()
            while SuzyMiss do
                TriggerServerEvent("next_powers:particleS", pedIDCds, "scr_xs_props", "scr_xs_oil_jack_fire", 0.5, 1000, "")
                Citizen.Wait(100)
            end
        end)
    end
    
end)
RegisterNetEvent("next_powers:Aguaa")
AddEventHandler("next_powers:Aguaa",function(size)
    SuzyMissAgua = not SuzyMissAgua
    local pedID = PlayerPedId(-1)
    local pIdCoords = GetEntityCoords(ped)
    local pedIDCds = GetEntityCoords(pedID)
    RequestNamedPtfxAsset("core")
    while not HasNamedPtfxAssetLoaded("core") do
        Citizen.Wait(0)
    end
    local siz = tonumber(size) or 1.0
    if SuzyMissAgua then
        Citizen.CreateThread(function()
            while SuzyMissAgua do
                TriggerServerEvent("next_powers:particleS", pedIDCds, "des_train_crash", "ent_ray_train_debris_splash", siz, 1000, "")
                Citizen.Wait(100)
            end
        end)
    end
end)

----------------------------------------------------------------------
-- EVENTOS  ----- NÃO MEXER ---
----------------------------------------------------------------------

RegisterNetEvent("next_particle:MetGalaSuzyMiss2")
AddEventHandler("next_particle:MetGalaSuzyMiss2", function(boneCoords, ped, partDict, particles, size, duration)
    local pIdCoords = GetEntityCoords(PlayerPedId())
	local distance = #(boneCoords - pIdCoords)
    if distance <= 300 then
        local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
        SetPtfxAssetNextCall(partDict)
       ABC(particles, ped, 0.2, -0.1, 0.0, 100.0, 0.0, 0.0, 31086, 0.8, false, false, false)
    end
end)
RegisterNetEvent("next_particle:MetGalaSuzyMiss")
AddEventHandler("next_particle:MetGalaSuzyMiss", function(boneCoords, ped, partDict, particles, size, duration)
    local pIdCoords = GetEntityCoords(PlayerPedId())
	local distance = #(boneCoords - pIdCoords)
    if distance <= 300 then
        setFireJuh1() 
    end
end)
RegisterNetEvent("next_powers:particleC")
AddEventHandler("next_powers:particleC", function(boneCoords, partDict, particles, size, duration, sound, timeout)
    local pIdCoords = GetEntityCoords(PlayerPedId())
	local distance = #(boneCoords - pIdCoords)
    local particlesID = nil
	local attempt = 0
	if not timeout then
		timeout = 300
	end
    if distance <= 300 then
		RequestNamedPtfxAsset(partDict)
		while not HasNamedPtfxAssetLoaded(partDict) and attempt <= 250 do
            Citizen.Wait(1)
			attempt = attempt + 1
        end
        Citizen.SetTimeout(timeout, function()
            UseParticleFxAssetNextCall(partDict)
            particlesID = StartParticleFxLoopedAtCoord(particles, boneCoords.x + 0.2, boneCoords.y, boneCoords.z-0.8, 0.0, 0.0, 0.0, size, false, false, false)
        end)
    end
    if duration then
        Citizen.SetTimeout(duration, function()
            StopParticleFxLooped(particlesID, 0)
        end)
    end
end)

function setFireJuh1()
    if SuzyMiss then
        if SuzyMiss then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")			
            ABC("sp_fire_trail_heli", ped, 0.10, 0.02, 0.0, 100.0, 0.0, 0.0, 0x49D9, 0.40, false, false, false) -- size		
        end
        
        if SuzyMiss then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")				 
            ABC("sp_fire_trail_heli", ped, 0.10, 0.02, 0.00, 100.0, 0.0, 0.0, 0xDEAD, 0.40, false, false, false) -- size
        end
            Wait(100)
        
        
        if SuzyMiss then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.05, 0.01, 0.0, 100.0, 0.0, 0.0, 0x49D9, 0.40, false, false, false) -- size
        end
        
        if SuzyMiss then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.05, 0.01, 0.0, 100.0, 0.0, 0.0, 0xDEAD, 0.40, false, false, false) -- size
        end
            Wait(100)					
        
        if SuzyMiss then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.20, 0.03, 0.08, 100.0, 0.0, 0.0, 0x49D9, 0.40, false, false, false) -- size
        end	
        
        if SuzyMiss then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.20, 0.03, -0.10, 100.0, 0.0, 0.0, 0xDEAD, 0.40, false, false, false) -- size
        end
            Wait(100 * 10)
        
        --
            
        if SuzyMiss then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.20, 0.03, 0.08, 100.0, 0.0, 0.0, 0x49D9, 0.40, false, false, false) -- size
        end	
        
        if SuzyMiss then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.20, 0.03, -0.10, 100.0, 0.0, 0.0, 0xDEAD, 0.40, false, false, false) -- size
        end
            Wait(100)
            
        if SuzyMiss then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.05, 0.01, 0.0, 100.0, 0.0, 0.0, 0x49D9, 0.40, false, false, false) -- size
        end
        
        if SuzyMiss then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.05, 0.01, 0.0, 100.0, 0.0, 0.0, 0xDEAD, 0.40, false, false, false) -- size
        end
            Wait(100)
        
        if SuzyMiss then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")			 
            ABC("sp_fire_trail_heli", ped, 0.10, 0.02, 0.0, 100.0, 0.0, 0.0, 0x49D9, 0.40, false, false, false) -- size			
        end
        
        if SuzyMiss then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")				 
            ABC("sp_fire_trail_heli", ped, 0.10, 0.02, 0.00, 100.0, 0.0, 0.0, 0xDEAD, 0.40, false, false, false) -- size
        end
        if SuzyMiss then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")				 
            ABC("sp_fire_trail_heli", ped, 0.2, -0.2, 0.00, 100.0, 0.0, 0.0, 14201, 0.80, false, false, false) -- pé esquerdo
        end
        if SuzyMiss then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")				 
            ABC("sp_fire_trail_heli", ped, 0.2, -0.2, 0.00, 100.0, 0.0, 0.0, 52301, 0.80, false, false, false) -- pé esquerdo
        end
         Wait(100 * 13)                 
    end
end
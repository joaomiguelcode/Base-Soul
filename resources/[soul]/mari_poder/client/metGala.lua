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
local Estrela = false
local FogoCorpo = false
local FogoJuh = false
local Vouk = false
-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNÇÕES --- NÃO MEXER ---
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("next_powers:MetGalaAreia")
AddEventHandler("next_powers:MetGalaAreia", function()
    local pedID = PlayerPedId()
    local areia = true
    local pedIDCds = GetEntityCoords(pedID)
    Citizen.SetTimeout(4000, function()
        areia = false
    end)
    TriggerServerEvent("next_powers:MetGalaAreia", pedIDCds, "core", "env_dust_devil_rural_lrg", 0.5, 4000, "")
    Citizen.CreateThread(function()
        while areia do
            TriggerServerEvent("next_powers:MetGalaAreia", pedIDCds, "core", "env_dust_devil_rural_lrg", 0.5, 4000, "")
            Citizen.Wait(1000)
        end
    end)
end)
RegisterNetEvent("next_powers:MetGalaFogo")
AddEventHandler("next_powers:MetGalaFogo", function()
    local pedID = PlayerPedId()
    local areia = true
    local pedIDCds = GetEntityCoords(pedID)
    Citizen.SetTimeout(6000, function()
        areia = false
    end)
    TriggerServerEvent("next_powers:MetGalaFogo", pedIDCds, "scr_finale1", "scr_fin_env_trev_sky", 0.8, 6000, "")
    Citizen.CreateThread(function()
        while areia do
            TriggerServerEvent("next_powers:MetGalaFogo", pedIDCds, "scr_finale1", "scr_fin_env_trev_sky", 0.8, 6000, "")
            Citizen.Wait(200)
        end
    end)
end)
RegisterNetEvent("next_powers:MetGalaPetalas")
AddEventHandler("next_powers:MetGalaPetalas", function()
    local pedID = PlayerPedId()
    local petalas = true
    local pedIDCds = GetEntityCoords(pedID)
    
    Citizen.SetTimeout(6000, function()
        petalas = false
    end)
    
    local areaCoords = {
        vector3(pedIDCds.x, pedIDCds.y, pedIDCds.z),
        vector3(pedIDCds.x + 3.0, pedIDCds.y + 3.0, pedIDCds.z),
        vector3(pedIDCds.x + 3.0, pedIDCds.y - 3.0, pedIDCds.z),
        vector3(pedIDCds.x - 3.0, pedIDCds.y + 3.0, pedIDCds.z),
        vector3(pedIDCds.x - 3.0, pedIDCds.y - 3.0, pedIDCds.z),
        vector3(pedIDCds.x + 2.0, pedIDCds.y + 2.0, pedIDCds.z),
        vector3(pedIDCds.x + 2.0, pedIDCds.y - 2.0, pedIDCds.z),
        vector3(pedIDCds.x - 2.0, pedIDCds.y + 2.0, pedIDCds.z),
        vector3(pedIDCds.x - 2.0, pedIDCds.y - 2.0, pedIDCds.z),
        vector3(pedIDCds.x + 1.0, pedIDCds.y + 1.0, pedIDCds.z),
        vector3(pedIDCds.x + 1.0, pedIDCds.y - 1.0, pedIDCds.z),
        vector3(pedIDCds.x - 1.0, pedIDCds.y + 1.0, pedIDCds.z),
        vector3(pedIDCds.x - 1.0, pedIDCds.y - 1.0, pedIDCds.z),
        vector3(pedIDCds.x + 3.0, pedIDCds.y, pedIDCds.z),
        vector3(pedIDCds.x - 3.0, pedIDCds.y, pedIDCds.z),
        vector3(pedIDCds.x, pedIDCds.y + 3.0, pedIDCds.z),
        vector3(pedIDCds.x, pedIDCds.y - 3.0, pedIDCds.z),
        vector3(pedIDCds.x + 2.0, pedIDCds.y, pedIDCds.z),
        vector3(pedIDCds.x - 2.0, pedIDCds.y, pedIDCds.z),
        vector3(pedIDCds.x, pedIDCds.y + 2.0, pedIDCds.z),
        vector3(pedIDCds.x, pedIDCds.y - 2.0, pedIDCds.z)
    }
    
    Citizen.CreateThread(function()
        while petalas do
            for _, coords in pairs(areaCoords) do
                TriggerServerEvent("next_powers:MetGalaPetalas", coords, "core", "ent_amb_falling_cherry_bloss", 1.0, 6000, "")
            end
            Citizen.Wait(2000)
        end
    end)
end)
RegisterNetEvent("next_powers:MetGalaBorboleta")
AddEventHandler("next_powers:MetGalaBorboleta", function()
 
    local pedID = PlayerPedId()
    local borboleta = true
    local pedIDCds = GetEntityCoords(pedID)
    Citizen.SetTimeout(6000, function()
        borboleta = false
    end)
    local areaCoords = {
        vector3(pedIDCds.x, pedIDCds.y, pedIDCds.z),
        vector3(pedIDCds.x + 3.0, pedIDCds.y + 3.0, pedIDCds.z),
        vector3(pedIDCds.x + 3.0, pedIDCds.y - 3.0, pedIDCds.z),
        vector3(pedIDCds.x - 3.0, pedIDCds.y + 3.0, pedIDCds.z),
        vector3(pedIDCds.x - 3.0, pedIDCds.y - 3.0, pedIDCds.z),
        vector3(pedIDCds.x + 2.0, pedIDCds.y + 2.0, pedIDCds.z),
        vector3(pedIDCds.x + 2.0, pedIDCds.y - 2.0, pedIDCds.z),
        vector3(pedIDCds.x - 2.0, pedIDCds.y + 2.0, pedIDCds.z),
        vector3(pedIDCds.x - 2.0, pedIDCds.y - 2.0, pedIDCds.z),
        vector3(pedIDCds.x + 1.0, pedIDCds.y + 1.0, pedIDCds.z),
        vector3(pedIDCds.x + 1.0, pedIDCds.y - 1.0, pedIDCds.z),
        vector3(pedIDCds.x - 1.0, pedIDCds.y + 1.0, pedIDCds.z),
        vector3(pedIDCds.x - 1.0, pedIDCds.y - 1.0, pedIDCds.z),
        vector3(pedIDCds.x + 3.0, pedIDCds.y, pedIDCds.z),
        vector3(pedIDCds.x - 3.0, pedIDCds.y, pedIDCds.z),
        vector3(pedIDCds.x, pedIDCds.y + 3.0, pedIDCds.z),
        vector3(pedIDCds.x, pedIDCds.y - 3.0, pedIDCds.z),
        vector3(pedIDCds.x + 2.0, pedIDCds.y, pedIDCds.z),
        vector3(pedIDCds.x - 2.0, pedIDCds.y, pedIDCds.z),
        vector3(pedIDCds.x, pedIDCds.y + 2.0, pedIDCds.z),
        vector3(pedIDCds.x, pedIDCds.y - 2.0, pedIDCds.z)
    }
    
    Citizen.CreateThread(function()
        while borboleta do
            for _, coords in pairs(areaCoords) do
                TriggerServerEvent("next_powers:MetGalaBorboletas", coords, "core", "ent_amb_butterflys_swarm", 1.0, 6000, "")
            end
            Citizen.Wait(1000)
        end
    end)

end)
RegisterNetEvent("next_powers:MetGalaEstrela")
AddEventHandler("next_powers:MetGalaEstrela", function()
    Estrela = not Estrela
    local pedID = PlayerPedId()
    local pedIDCds = GetEntityCoords(pedID)
    local ped = GetPlayerPed(-1)
    RequestNamedPtfxAsset("scr_rcpaparazzo1")
    while not HasNamedPtfxAssetLoaded("scr_rcpaparazzo1") do
        Citizen.Wait(0)
    end

    if Estrela then
        Citizen.CreateThread(function()
            while Estrela do
                TriggerServerEvent("next_powers:MetGalaEstrela",pedIDCds, ped, "scr_rcpaparazzo1", "scr_mich4_firework_burst_spawn", 0.4, 6000)
                Citizen.Wait(1000)
            end
        end)
    end
end)
RegisterNetEvent("next_powers:MetGalaFogoCorpo")
AddEventHandler("next_powers:MetGalaFogoCorpo", function()
    FogoCorpo = not FogoCorpo
    local pedID = PlayerPedId()
    local pedIDCds = GetEntityCoords(pedID)
    local ped = GetPlayerPed(-1)
    RequestNamedPtfxAsset("core")
    while not HasNamedPtfxAssetLoaded("core") do
        Citizen.Wait(0)
    end

    if FogoCorpo then
        Citizen.CreateThread(function()
            while FogoCorpo do
                TriggerServerEvent("next_powers:MetGalaFogoCorpo",pedIDCds, pedID, "core", "sp_fire_trail_plane", 0.8, 6000)
                Citizen.Wait(1000)
            end
        end)
    end
end)
RegisterNetEvent("next_powers:MetGalaFogoJuh")
AddEventHandler("next_powers:MetGalaFogoJuh", function()
    FogoJuh = not FogoJuh
    local pedID = PlayerPedId()
    local pedIDCds = GetEntityCoords(pedID)
    RequestNamedPtfxAsset("core")
    while not HasNamedPtfxAssetLoaded("core") do
        Citizen.Wait(0)
    end
    if FogoJuh then
        ExecuteCommand("asas9")
        Citizen.CreateThread(function()
            while FogoJuh do
                TriggerServerEvent("next_powers:MetGalaFogoJuh",pedIDCds, pedID, "core", "sp_fire_trail_heli", 0.9, 6000)
                Citizen.Wait(1000)
            end
        end)
    else
        Wait(3000)
        ExecuteCommand("asas")
    end
end)
RegisterNetEvent("next_powers:MetGalaAreia2")
AddEventHandler("next_powers:MetGalaAreia2", function()
    Vouk = not Vouk
    local pedID = PlayerPedId()
    local pedIDCds = GetEntityCoords(pedID)
    local ped = GetPlayerPed(-1)
    RequestNamedPtfxAsset("core")
    while not HasNamedPtfxAssetLoaded("core") do
        Citizen.Wait(0)
    end

    if Vouk then
        Citizen.CreateThread(function()
            while Vouk do
                TriggerServerEvent("next_powers:MetGalaAreia2",pedIDCds, pedID, "core", "ent_amb_smoke_scrap", 0.8, 6000)
                Citizen.Wait(1000)
            end
        end)
    end
end)
----------------------------------------------------------------------
-- FUNÇÕES  ----- NÃO MEXER ---
----------------------------------------------------------------------
RegisterNetEvent("next_particle:MetGalaAreia")
AddEventHandler("next_particle:MetGalaAreia", function(boneCoords, partDict, particles, size, duration, sound, timeout)
	local pIdCoords = GetEntityCoords(PlayerPedId())
	local distance = #(boneCoords - pIdCoords)
    local particlesID = nil
	local attempt = 0
	if not timeout then
		timeout = 500
	end
    if distance <= 300 then
		RequestNamedPtfxAsset(partDict)
		while not HasNamedPtfxAssetLoaded(partDict) and attempt <= 250 do
            Citizen.Wait(1)
			attempt = attempt + 1
        end
        Citizen.SetTimeout(timeout, function()
            UseParticleFxAssetNextCall(partDict)
            particlesID = StartParticleFxLoopedAtCoord(particles, boneCoords.x, boneCoords.y, boneCoords.z - 1.5, 0.0, 0.0, 0.0, size, false, false, false)
        end)
    end
    if duration then
        Citizen.SetTimeout(duration, function()
            StopParticleFxLooped(particlesID, 0)
        end)
    end
end)
RegisterNetEvent("next_particle:MetGalaFogo")
AddEventHandler("next_particle:MetGalaFogo", function(boneCoords, partDict, particles, size, duration, sound, timeout)
	local pIdCoords = GetEntityCoords(PlayerPedId())
	local distance = #(boneCoords - pIdCoords)
    local particlesID = nil
	local attempt = 0
	if not timeout then
		timeout = 500
	end
    if distance <= 300 then
		RequestNamedPtfxAsset(partDict)
		while not HasNamedPtfxAssetLoaded(partDict) and attempt <= 250 do
            Citizen.Wait(1)
			attempt = attempt + 1
        end
        Citizen.SetTimeout(timeout, function()
            UseParticleFxAssetNextCall(partDict)
            particlesID = StartParticleFxLoopedAtCoord(particles, boneCoords.x + 5.0, boneCoords.y - 0.5, boneCoords.z, 0.0, 0.0, 0.0, size, false, false, false)
            SetParticleFxLoopedAlpha(particlesID, 0.5)
        end)
    end
    if duration then
        Citizen.SetTimeout(duration, function()
            StopParticleFxLooped(particlesID, 0)
        end)
    end
end)
RegisterNetEvent("next_particle:MetGalaPetalas")
AddEventHandler("next_particle:MetGalaPetalas", function(boneCoords, partDict, particles, size, duration, sound, timeout)
	local pIdCoords = GetEntityCoords(PlayerPedId())
	local distance = #(boneCoords - pIdCoords)
    local particlesID = nil
	local attempt = 0
	if not timeout then
		timeout = 500
	end
    if distance <= 300 then
		RequestNamedPtfxAsset(partDict)
		while not HasNamedPtfxAssetLoaded(partDict) and attempt <= 250 do
            Citizen.Wait(1)
			attempt = attempt + 1
        end
        Citizen.SetTimeout(timeout, function()
            UseParticleFxAssetNextCall(partDict)
            particlesID = StartParticleFxLoopedAtCoord(particles, boneCoords.x, boneCoords.y, boneCoords.z + 1.5, 0.0, 0.0, 0.0, size, false, false, false)
        end)
    end
    if duration then
        Citizen.SetTimeout(duration, function()
            StopParticleFxLooped(particlesID, 0)
        end)
    end
end)
RegisterNetEvent("next_particle:MetGalaBorboletas")
AddEventHandler("next_particle:MetGalaBorboletas", function(boneCoords, partDict, particles, size, duration, sound, timeout)
	local pIdCoords = GetEntityCoords(PlayerPedId())
	local distance = #(boneCoords - pIdCoords)
    local particlesID = nil
	local attempt = 0
	if not timeout then
		timeout = 500
	end
    if distance <= 300 then
		RequestNamedPtfxAsset(partDict)
		while not HasNamedPtfxAssetLoaded(partDict) and attempt <= 250 do
            Citizen.Wait(1)
			attempt = attempt + 1
        end
        Citizen.SetTimeout(timeout, function()
            UseParticleFxAssetNextCall(partDict)
            particlesID = StartParticleFxLoopedAtCoord(particles, boneCoords.x, boneCoords.y, boneCoords.z - 0.8, 0.0, 0.0, 0.0, size, false, false, false)
        end)
    end
    if duration then
        Citizen.SetTimeout(duration, function()
            StopParticleFxLooped(particlesID, 0)
        end)
    end
end)
RegisterNetEvent("next_particle:MetGalaEstrela")
AddEventHandler("next_particle:MetGalaEstrela", function(boneCoords, ped, partDict, particles, size, duration)
    local pIdCoords = GetEntityCoords(PlayerPedId())
	local distance = #(boneCoords - pIdCoords)
    if distance <= 300 then
        local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
        SetPtfxAssetNextCall(partDict)
       ABC(particles, ped, 0.0, 0.0, 0.4, 100.0, 0.0, 0.0, 6282, 0.4, false, false, false)
    end

end)
RegisterNetEvent("next_particle:MetGalaFogoCorpo")
AddEventHandler("next_particle:MetGalaFogoCorpo", function(boneCoords, ped, partDict, particles, size, duration)
    local pIdCoords = GetEntityCoords(PlayerPedId())
	local distance = #(boneCoords - pIdCoords)
    if distance <= 300 then
       setFireBone()
    end

end)
RegisterNetEvent("next_particle:MetGalaFogoJuh")
AddEventHandler("next_particle:MetGalaFogoJuh", function(boneCoords, ped, partDict, particles, size, duration)
    local pIdCoords = GetEntityCoords(PlayerPedId())
	local distance = #(boneCoords - pIdCoords)
    if distance <= 300 then
        setFireJuh1() 
    end
end)
RegisterNetEvent("next_particle:MetGalaAreia2")
AddEventHandler("next_particle:MetGalaAreia2", function(boneCoords, ped, partDict, particles, size, duration)
    local pIdCoords = GetEntityCoords(PlayerPedId())
	local distance = #(boneCoords - pIdCoords)
    if distance <= 300 then
        setVouk() 
    end
end)

function setFireJuh1()
    if FogoJuh then
        if FogoJuh then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")			
            ABC("sp_fire_trail_heli", ped, 0.10, 0.02, 0.0, 100.0, 0.0, 0.0, 0x49D9, 0.65, false, false, false) -- size		
            SetParticleFxLoopedAlpha(particlesID, 0.1)	
        end
        
        if FogoJuh then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")				 
            ABC("sp_fire_trail_heli", ped, 0.10, 0.02, 0.00, 100.0, 0.0, 0.0, 0xDEAD, 0.65, false, false, false) -- size
        end
            Wait(100)
        
        
        if FogoJuh then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.05, 0.01, 0.0, 100.0, 0.0, 0.0, 0x49D9, 0.65, false, false, false) -- size
        end
        
        if FogoJuh then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.05, 0.01, 0.0, 100.0, 0.0, 0.0, 0xDEAD, 0.65, false, false, false) -- size
        end
            Wait(100)					
        
        if FogoJuh then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.20, 0.03, 0.08, 100.0, 0.0, 0.0, 0x49D9, 0.65, false, false, false) -- size
        end	
        
        if FogoJuh then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.20, 0.03, -0.10, 100.0, 0.0, 0.0, 0xDEAD, 0.65, false, false, false) -- size
        end
            Wait(100 * 10)
        
        --
            
        if FogoJuh then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.20, 0.03, 0.08, 100.0, 0.0, 0.0, 0x49D9, 0.65, false, false, false) -- size
        end	
        
        if FogoJuh then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.20, 0.03, -0.10, 100.0, 0.0, 0.0, 0xDEAD, 0.65, false, false, false) -- size
        end
            Wait(100)
            
        if FogoJuh then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.05, 0.01, 0.0, 100.0, 0.0, 0.0, 0x49D9, 0.65, false, false, false) -- size
        end
        
        if FogoJuh then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.05, 0.01, 0.0, 100.0, 0.0, 0.0, 0xDEAD, 0.65, false, false, false) -- size
        end
            Wait(100)
        
        if FogoJuh then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")			 
            ABC("sp_fire_trail_heli", ped, 0.10, 0.02, 0.0, 100.0, 0.0, 0.0, 0x49D9, 0.65, false, false, false) -- size			
        end
        
        if FogoJuh then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")				 
            ABC("sp_fire_trail_heli", ped, 0.10, 0.02, 0.00, 100.0, 0.0, 0.0, 0xDEAD, 0.65, false, false, false) -- size
        end
        if FogoJuh then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")				 
            ABC("sp_fire_trail_heli", ped, -0.1, -0.2, 0.00, 100.0, 0.0, 0.0, 14201, 0.65, false, false, false) -- pé esquerdo
        end
        if FogoJuh then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")				 
            ABC("sp_fire_trail_heli", ped, 0.0, -0.2, 0.00, 100.0, 0.0, 0.0, 52301, 0.65, false, false, false) -- pé esquerdo
        end
        
            Wait(100 * 13)
        
                            
    end
end
function setVouk()
    local dicionario = "core"
    local particula = "fire_ped_smoulder"
    local size = 1.2

        if Vouk then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset(dicionario)
            while not HasNamedPtfxAssetLoaded(dicionario) do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall(dicionario)				 
            ABC(particula, ped, 0.4, -0.2, 0.0, 100.0, 0.0, 0.0, 14201, size, false, false, false) -- pé esquerdo
        end
        if Vouk then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset(dicionario)
            while not HasNamedPtfxAssetLoaded(dicionario) do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall(dicionario)				 
            ABC(particula, ped, -0.4, -0.2, 0.0, 100.0, 0.0, 0.0, 14201, size, false, false, false) -- pé esquerdo
        end
        if Vouk then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset(dicionario)
            while not HasNamedPtfxAssetLoaded(dicionario) do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall(dicionario)				 
            ABC(particula, ped, 0.4, -0.2, 0.0, 100.0, 0.0, 0.0, 52301, size, false, false, false) -- pé direito
        end
        if Vouk then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset(dicionario)
            while not HasNamedPtfxAssetLoaded(dicionario) do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall(dicionario)				 
            ABC(particula, ped, -0.4, -0.2, 0.0, 100.0, 0.0, 0.0, 52301, size, false, false, false) -- pé direito
        end
        
            Wait(100 * 13)
        
end
function setFireBone()
    if FogoCorpo then
        if FogoCorpo then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")			
            ABC("sp_fire_trail_heli", ped, 0.10, 0.02, 0.0, 100.0, 0.0, 0.0, 0x49D9, 0.55, false, false, false) -- size		
            SetParticleFxLoopedAlpha(particlesID, 0.1)	
        end
        
        if FogoCorpo then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")				 
            ABC("sp_fire_trail_heli", ped, 0.10, 0.02, 0.00, 100.0, 0.0, 0.0, 0xDEAD, 0.55, false, false, false) -- size
        end
            Wait(100)
        
        
        if FogoCorpo then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.05, 0.01, 0.0, 100.0, 0.0, 0.0, 0x49D9, 0.55, false, false, false) -- size
        end
        
        if FogoCorpo then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.05, 0.01, 0.0, 100.0, 0.0, 0.0, 0xDEAD, 0.55, false, false, false) -- size
        end
            Wait(100)					
        
        if FogoCorpo then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.20, 0.03, 0.08, 100.0, 0.0, 0.0, 0x49D9, 0.55, false, false, false) -- size
        end	
        
        if FogoCorpo then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.20, 0.03, -0.10, 100.0, 0.0, 0.0, 0xDEAD, 0.55, false, false, false) -- size
        end
            Wait(100 * 10)
        
        --
            
        if FogoCorpo then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.20, 0.03, 0.08, 100.0, 0.0, 0.0, 0x49D9, 0.55, false, false, false) -- size
        end	
        
        if FogoCorpo then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.20, 0.03, -0.10, 100.0, 0.0, 0.0, 0xDEAD, 0.55, false, false, false) -- size
        end
            Wait(100)
            
        if FogoCorpo then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.05, 0.01, 0.0, 100.0, 0.0, 0.0, 0x49D9, 0.55, false, false, false) -- size
        end
        
        if FogoCorpo then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")		 			
            ABC("sp_fire_trail_heli", ped, -0.05, 0.01, 0.0, 100.0, 0.0, 0.0, 0xDEAD, 0.55, false, false, false) -- size
        end
            Wait(100)
        
        if FogoCorpo then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")			 
            ABC("sp_fire_trail_heli", ped, 0.10, 0.02, 0.0, 100.0, 0.0, 0.0, 0x49D9, 0.55, false, false, false) -- size			
        end
        
        if FogoCorpo then
            local ped = GetPlayerPed(-1)
            local ABC = StartNetworkedParticleFxNonLoopedOnPedBone
            RequestNamedPtfxAsset("core")
            while not HasNamedPtfxAssetLoaded("core") do
                Citizen.Wait(0)
            end
            SetPtfxAssetNextCall("core")				 
            ABC("sp_fire_trail_heli", ped, 0.10, 0.02, 0.00, 100.0, 0.0, 0.0, 0xDEAD, 0.55, false, false, false) -- size
        end
            Wait(100 * 13)
        
                            
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- ASINHAS   NÃO MEXER 
-----------------------------------------------------------------------------------------------------------------------------------------
local object = nil
local animDict = nil
RegisterCommand("bukett", function()
    DeleteEntity(object)
    RemoveAnimDict(animDict)

    local model = "gndwingsgio"
    while not HasModelLoaded(model) do
        RequestModel(model)
        Citizen.Wait(10)
    end

    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)

    object = CreateObject(model, coords.x, coords.y, coords.z, true, true, true)
    SetModelAsNoLongerNeeded(model)
    AttachEntityToEntity(object,PlayerPedId(),GetPedBoneIndex(PlayerPedId(),24818),0.15,-0.24,0.0,-13.66,88.99,180.0,true,true,false,true,1,true)

    animDict = "clip@gndwingsgio" 
    while not HasAnimDictLoaded(animDict) do
        RequestAnimDict(animDict)
        Citizen.Wait(10)
    end
    PlayEntityAnim(object, "gndwingsgio", animDict, 1000.0, true, true, true, 0.0, false)
end)
RegisterCommand("next", function(args, rawCommand,source)
    DeleteEntity(object)
    RemoveAnimDict(animDict)
end)
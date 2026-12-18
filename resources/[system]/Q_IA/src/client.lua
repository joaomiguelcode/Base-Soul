
local DesidadeVeh = 0.0
local DesidadePed = 0.0
local ativo = false

Citizen.CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local coord = GetEntityCoords(ped)
		for k,v in pairs(cfg.areapeds) do
            local distancia = #(vector3(v.x,v.y,v.z) - coord)
			if distancia <= v.raio then
				ativo = true
				DesidadeVeh = v.veh
				DesidadePed = v.ped
			end
		end

		if not ativo then
			DesidadeVeh = cfg.Dveh
			DesidadePed = cfg.Dped
		end
        ativo = false
        Citizen.Wait(1000)
    end
end)

Citizen.CreateThread(function()
    while true do
        Wait(500)
		local ped = PlayerPedId()
        SetRandomBoats(cfg.spawBarcos)
        SetGarbageTrucks(cfg.spawCaminhaoLixo)
        SetCreateRandomCops(cfg.spawVtr)
        SetCreateRandomCopsOnScenarios(cfg.spawVtr)
        SetCreateRandomCopsNotOnScenarios(cfg.spawVtr)
        DisableVehicleDistantlights(cfg.luzesDistanteVeiculos)

        SetEveryoneIgnorePlayer(ped,cfg.interactionAllNPC) 
 		SetPlayerCanBeHassledByGangs(ped,cfg.interactionGangs)
 		SetIgnoreLowPriorityShockingEvents(ped,cfg.interactionPED)

        -- if cfg.procuradoPolicia then
        --     if GetPlayerWantedLevel(ped) ~= 0 then
        --         SetPlayerWantedLevel(ped, 0, false)
        --         SetPlayerWantedLevelNow(ped, false)
        --     end
        -- end

        --  if not cfg.spawArmasPed then
        --     RemoveAllPickupsOfType(GetHashKey("PICKUP_WEAPON_KNIFE"))
        --     RemoveAllPickupsOfType(GetHashKey("PICKUP_WEAPON_PISTOL"))
        --     RemoveAllPickupsOfType(GetHashKey("PICKUP_WEAPON_MINISMG"))
        --     RemoveAllPickupsOfType(GetHashKey("PICKUP_WEAPON_SMG"))
        --     RemoveAllPickupsOfType(GetHashKey("PICKUP_WEAPON_PUMPSHOTGUN"))
        --     RemoveAllPickupsOfType(GetHashKey("PICKUP_WEAPON_CARBINERIFLE"))
        --     RemoveAllPickupsOfType(GetHashKey("PICKUP_WEAPON_COMBATPISTOL"))
        -- end
    end
end)

-- Citizen.CreateThread(function()
-- 	StartAudioScene("CHARACTER_CHANGE_IN_SKY_SCENE")
-- 	SetAudioFlag("PoliceScannerDisabled",true)
--     DistantCopCarSirens(false)
--     SetMaxWantedLevel(0)

--     if cfg.gerartrems then
--         SwitchTrainTrack(0, true)
--         SwitchTrainTrack(3, true)
--         SetRandomTrains(true)
--         SetTrainTrackSpawnFrequency(0,120000)
--     end

--     for k,v in ipairs(cfg.servicos) do
--         EnableDispatchService(k,v[2])
--     end
-- end)

Citizen.CreateThread(function()
    while true do
        if cfg.gerarVeiculos then
            RemoveVehiclesFromGeneratorsInArea(65.95 - 5.0,-1719.34 - 5.0,29.32 - 5.0,65.95 + 5.0,-1719.34 + 5.0,29.32 + 5.0)
            RemoveVehiclesFromGeneratorsInArea(115.57 - 5.0,-1758.6 - 5.0,29.34 - 5.0,115.57 + 5.0,-1758.6 + 5.0,29.34 + 5.0)
            RemoveVehiclesFromGeneratorsInArea(-4.02 - 5.0,-1533.7 - 5.0,29.63 - 5.0,-4.02 + 5.0,-1533.7 + 5.0,29.63 + 5.0)
            RemoveVehiclesFromGeneratorsInArea(100.79 - 5.0,-1605.9 - 5.0,29.52 - 5.0,100.79 + 5.0,-1605.9 + 5.0,29.52 + 5.0)
            RemoveVehiclesFromGeneratorsInArea(43.77 - 5.0,-1288.61 - 5.0,29.15 - 5.0,43.77 + 5.0,-1288.61 + 5.0,29.15 + 5.0)
            RemoveVehiclesFromGeneratorsInArea(169.31 - 5.0,-974.77 - 5.0,30.7 - 5.0,169.31 + 5.0,-974.77 + 5.0,30.7 + 5.0)
        else
            local x,y,z = table.unpack(GetEntityCoords(PlayerPedId()))
            ClearAreaOfVehicles(x, y, z, 1000, false, false, false, false, false)
            RemoveVehiclesFromGeneratorsInArea(x - 500.0, y - 500.0, z - 500.0, x + 500.0, y + 500.0, z + 500.0)
        end
		Wait(100)
    end
end)

Citizen.CreateThread(function()
    while true do
        SetPedDensityMultiplierThisFrame(DesidadePed)
        SetScenarioPedDensityMultiplierThisFrame(DesidadePed, DesidadePed)
        SetVehicleDensityMultiplierThisFrame(DesidadeVeh)
        SetRandomVehicleDensityMultiplierThisFrame(DesidadeVeh)
        SetParkedVehicleDensityMultiplierThisFrame(DesidadeVeh)

        -- if not cfg.armasVeiPolicia then
		--     DisablePlayerVehicleRewards(PlayerId())
        -- end
		Wait(5)
    end
end)

Citizen.CreateThread(function()
    local passiveGroup = GetHashKey("PASSIVE_NPC")
    AddRelationshipGroup("PASSIVE_NPC")
    local playerGroup = GetHashKey("PLAYER")

    SetRelationshipBetweenGroups(1, passiveGroup, playerGroup)
    SetRelationshipBetweenGroups(1, playerGroup, passiveGroup)
    SetRelationshipBetweenGroups(1, passiveGroup, passiveGroup)

	while true do
		Wait(3000)
		if not cfg.pedsArmados then
            local peds = GetGamePool("CPed")
            for _, ped in ipairs(peds) do
                if not IsPedAPlayer(ped) and not IsEntityDead(ped) and IsPedHuman(ped) then
                    SetPedRelationshipGroupHash(ped, passiveGroup)
                    SetPedCombatAttributes(ped, 46, true)  -- Always flee
                    SetPedCombatAttributes(ped, 5, false)  -- NEVER engage unarmed
                    SetPedCombatAttributes(ped, 17, true)  -- Flee from explosions/guns
                    
                    SetPedCombatAbility(ped, 0) -- 0 = Poor
                    SetPedCombatRange(ped, 0)   -- 0 = Near
                    SetPedCombatMovement(ped, 0)-- 0 = Stationary
                    
                    SetPedFleeAttributes(ped, 0, 0) -- Standard flee
                    
                    SetEntityMaxHealth(ped, 200)

                    SetPedDropsWeaponsWhenDead(ped, false)
                end
            end
		end
	end
end)
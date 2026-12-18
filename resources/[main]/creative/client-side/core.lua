local eventCache = { state = false, updatedAt = 0 }

function isPlayingEvent()
	local timeNow = GetGameTimer()

	if timeNow > (eventCache.updatedAt + 1000) then
		eventCache.state = LocalPlayer.state.inPvp or LocalPlayer.state.inLateGame
		eventCache.updatedAt = timeNow
	end
	
	return eventCache.state
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- DRIFTENABLE
-----------------------------------------------------------------------------------------------------------------------------------------
function driftEnable()
	if not IsPauseMenuActive() then
		local Ped = PlayerPedId()
		if IsPedInAnyVehicle(Ped) and not IsPedOnAnyBike(Ped) and not IsPedInAnyHeli(Ped) and not IsPedInAnyBoat(Ped) and not IsPedInAnyPlane(Ped) then
			local Vehicle = GetVehiclePedIsIn(Ped)
			if GetPedInVehicleSeat(Vehicle,-1) == Ped then
				local speed = GetEntitySpeed(Vehicle) * 3.6
				if speed <= 100.0 and speed >= 5.0 then
					SetVehicleReduceGrip(Vehicle,true)

			        if not GetDriftTyresEnabled(Vehicle) then
					   SetDriftTyresEnabled(Vehicle,true)
					--    SetReduceDriftVehicleSuspension(Vehicle,true)
				   end
			   end
			end
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DRIFTDISABLE
-----------------------------------------------------------------------------------------------------------------------------------------
function driftDisable()
	local Ped = PlayerPedId()
	if IsPedInAnyVehicle(Ped) then
	   local Vehicle = GetLastDrivenVehicle()

	   if GetDriftTyresEnabled(Vehicle) then
			SetVehicleReduceGrip(Vehicle,false)
			SetDriftTyresEnabled(Vehicle,false)
			-- SetReduceDriftVehicleSuspension(Vehicle,false)
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ACTIVEDRIFT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("+activeDrift",driftEnable)
RegisterCommand("-activeDrift",driftDisable)
RegisterKeyMapping("+activeDrift","Ativação do drift.","keyboard","LSHIFT")
-----------------------------------------------------------------------------------------------------------------------------------------
-- MAPZOOM
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	SetMapZoomDataLevel(0,0.96,0.9,0.08,0.0,0.0)
	SetMapZoomDataLevel(1,1.6,0.9,0.08,0.0,0.0)
	SetMapZoomDataLevel(2,8.6,0.9,0.08,0.0,0.0)
	SetMapZoomDataLevel(3,12.3,0.9,0.08,0.0,0.0)
	SetMapZoomDataLevel(4,22.3,0.9,0.08,0.0,0.0)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRPS = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Hypex = {}
Tunnel.bindInterface("creative",Hypex)
vSERVER = Tunnel.getInterface("creative")
-----------------------------------------------------------------------------------------------------------------------------------------
-- BLIPS
-----------------------------------------------------------------------------------------------------------------------------------------
local Blips = {
	{ 405.26,3537.51,34.0,676,0,"Creche Soul",0.7 },
	{ 974.95,4401.87,54.83,577,0,"Escoteiros",0.7 },
	-- POLICIA
	{ -609.37,-2326.07,19.83,60,0,"Departamento Policial Soul",0.5 },
	{ -1087.45,-832.12,38.77,303,0,"Departamento Policial Tático",0.5 },
	-- { 3924.39,32.34,39.48,188,0,"Cadeia",0.9 },
	{ 409.53,-1623.27,29.28,375,0,"Impound",0.5 },

	-- HOSPITAL
	{ -2751.6,-19.71,18.6,105,0,"Hospital Sul",0.6 },
	{ -1060.39,-1395.32,5.05,106,0,"Bombeiros",0.5 },
	{ 299.25,-584.59,43.25,489,0,"UPA",0.5 },
	{ -243.36,6324.86,32.42,489,0,"UPA",0.5 },
	{ 1150.91,-1530.31,35.38,489,0,"UPA",0.5 },
	
-- MECANICAS 
	{ 823.05,-937.16,27.48,402,0,"AutoCar Sul",0.8 },
	{ 2711.42,3489.82,55.25,402,0,"AutoCar Norte",0.8 },

   --- Venda Empregos
	{ -57.99,6522.84,31.49,11,3,"Mercado Empregos",0.8 },
	-- CONCESSIONARIA 
	{ -835.89,-2350.91,14.69,56,0,"Soul Cars",0.5 },
	
	-- PETSHOP 
	{ 562.37,2741.49,42.87,273,0,"Petshop",0.5 },

	-- JORNAL 
	{ -583.74,-926.07,36.83,205,0,"Soul News",0.5 }, --

	-- BONDINHO
	{ -747.4,5594.96,41.65,36,0,"Bondinho",0.5 }, --

	
	-- RESTAURANTES
	{ -1820.34,-1197.73,13.11,439,0,"Restaurante | Blesseds",0.5 },
	{ -1394.66,-610.64,29.72,439,0,"Restaurante | Bahamas",0.5 },
	{ -1182.01,-1540.25,4.38,439,0,"Restaurante | Yummy",0.5 },
	{ 129.7,-1300.43,29.23,439,0,"Restaurante | Vanilla",0.5 },
	{ -580.94,-1072.36,22.33,439,0,"Restaurante | Tokyo Café",0.5 },
	{ -376.32,275.13,84.77,439,0,"Restaurante | Hookies",0.5 },
	{ -1228.37,-284.82,37.74,439,0,"Restaurante | Coffeeshop",0.5 },
	{ 1082.47,-697.8,58.54,439,0,"Restaurante | Minichefs",0.5 },

    { 189.47, -3156.96, 7.18,89,0,"Clube 77",0.5 },
     { 611.11,763.69,203.53,79,0,"Tarot",0.5 },

    -- LOJAS DE ROUPAS
	{ 75.35,-1392.92,29.38,73,0,"Loja de Roupas",0.5 },
	{ -710.15,-152.36,37.42,73,0,"Loja de Roupas",0.5 },
	{ -163.73,-303.62,39.74,73,0,"Loja de Roupas",0.5 },
	{ -822.38,-1073.52,11.33,73,0,"Loja de Roupas",0.5 },
	{ -1193.13,-767.93,17.32,73,0,"Loja de Roupas",0.5 },
	{ -1449.83,-237.01,49.82,73,0,"Loja de Roupas",0.5 },
	{ 4.83,6512.44,31.88,73,0,"Loja de Roupas",0.5 },
	{ 1689.49,4824.3,45.97,73,0,"Loja de Roupas",0.5 },
	{ 125.82,-223.82,54.56,73,0,"Loja de Roupas",0.5 },
	{ 614.2,2762.83,42.09,73,0,"Loja de Roupas",0.5 },
	{ 1196.72,2710.26,38.23,73,0,"Loja de Roupas",0.5 },
	{ -3170.53,1043.68,20.87,73,0,"Loja de Roupas",0.5 },
	{ -1101.42,2710.63,19.11,73,0,"Loja de Roupas",0.5 },
	{ 425.6,-806.25,29.5,73,0,"Loja de Roupas",0.5 },

    -- LOJAS DE DEPARTAMENTO
	{ 25.68,-1346.6,29.5,52,0,"Loja de Departamento",0.5 },
	{ 2556.47,382.05,108.63,52,0,"Loja de Departamento",0.5 },
	{ 1163.55,-323.02,69.21,52,0,"Loja de Departamento",0.5 },
	{ -707.31,-913.75,19.22,52,0,"Loja de Departamento",0.5 },
	{ -47.72,-1757.23,29.43,52,0,"Loja de Departamento",0.5 },
	{ 373.89,326.86,103.57,52,0,"Loja de Departamento",0.5 },
	{ -3242.95,1001.28,12.84,52,0,"Loja de Departamento",0.5 },
	{ 1729.3,6415.48,35.04,52,0,"Loja de Departamento",0.5 },
	{ 548.0,2670.35,42.16,52,0,"Loja de Departamento",0.5 },
	{ 1960.69,3741.34,32.35,52,0,"Loja de Departamento",0.5 },
	{ 2677.92,3280.85,55.25,52,0,"Loja de Departamento",0.5 },
	{ 1698.5,4924.09,42.07,52,0,"Loja de Departamento",0.5 },
	{ -1820.82,793.21,138.12,52,0,"Loja de Departamento",0.5 },
	{ 1393.21,3605.26,34.99,52,0,"Loja de Departamento",0.5 },
	{ -2967.78,390.92,15.05,52,0,"Loja de Departamento",0.5 },
	{ -3040.14,585.44,7.91,52,0,"Loja de Departamento",0.5 },
	{ 1135.56,-982.24,46.42,52,0,"Loja de Departamento",0.5 },
	{ 1166.0,2709.45,38.16,52,0,"Loja de Departamento",0.5 },
	{ -1487.21,-378.99,40.17,52,0,"Loja de Departamento",0.5 },
	{ -1222.76,-907.21,12.33,52,0,"Loja de Departamento",0.5 },

	-- LOJA DE ARMAS
	{ 1692.62,3759.50,34.70,110,0,"Loja de Armas",0.4 },
	{ 252.89,-49.25,69.94,110,0,"Loja de Armas",0.4 },
	{ 843.28,-1034.02,28.19,110,0,"Loja de Armas",0.4 },
	{ -331.35,6083.45,31.45,110,0,"Loja de Armas",0.4 },
	{ -663.15,-934.92,21.82,110,0,"Loja de Armas",0.4 },
	{ -1305.18,-393.48,36.69,110,0,"Loja de Armas",0.4 },
	{ -1118.80,2698.22,18.55,110,0,"Loja de Armas",0.4 },
	{ 2568.83,293.89,108.73,110,0,"Loja de Armas",0.4 },
	{ -3172.68,1087.10,20.83,110,0,"Loja de Armas",0.4 },
	{ 21.32,-1106.44,29.79,110,0,"Loja de Armas",0.4 },
	{ 811.19,-2157.67,29.61,110,0,"Loja de Armas",0.4 },

    -- BARBEARIA
	{ -815.12,-184.15,37.57,71,0,"Barbearia",0.5 },
	{ 138.13,-1706.46,29.3,71,0,"Barbearia",0.5 },
	{ -1280.92,-1117.07,7.0,71,0,"Barbearia",0.5 },
	{ 1930.54,3732.06,32.85,71,0,"Barbearia",0.5 },
	{ 1214.2,-473.18,66.21,71,0,"Barbearia",0.5 },
	{ -33.61,-154.52,57.08,71,0,"Barbearia",0.5 },
	{ -276.65,6226.76,31.7,71,0,"Barbearia",0.5 },

    -- LOJAS DE TATUAGEM
	{ 1322.93,-1652.29,52.27,75,0,"Loja de Tatuagem",0.5 },
	{ -1154.42,-1425.9,4.95,75,0,"Loja de Tatuagem",0.5 },
	{ 322.84,180.16,103.58,75,0,"Loja de Tatuagem",0.5 },
	{ -3169.62,1075.8,20.83,75,0,"Loja de Tatuagem",0.5 },
	{ 1864.07,3747.9,33.03,75,0,"Loja de Tatuagem",0.5 },
	{ -293.57,6199.85,31.48,75,0,"Loja de Tatuagem",0.5 },

	-- JURIDICO
	{ 350.11,6632.76,28.75,176,0,"Jurídico",0.5 },

	-- GARAGENS
    { -340.76,265.97,85.67,357,0,"Garagem",0.5 },
    { -2030.01,-465.97,11.60,357,0,"Garagem",0.5 },
	{ -1184.92,-1509.94,4.65,357,0,"Garagem",0.5 },
    { -348.88,-874.02,31.31,357,0,"Garagem",0.5 },
	{ 100.96,-1074.05,29.37,357,0,"Garagem",0.5 },
	{ -73.5,-2004.89,18.27,357,0,"Garagem",0.5 },
	{ 1035.91,-763.8,58.0,357,0,"Garagem",0.5 },
	{ -130.61,6349.05,31.49,357,0,"Garagem",0.5 },
    { 317.07,2622.89,44.45,357,0,"Garagem",0.5 },
	-- -- IMOBILIARIA
	-- { -1379.89, -499.13,33.16,374, 0,  "Imobiliária",0.5 },
	-- EMBARCAÇÕES
	{ -1622.53,-1171.12,1.84,410,0,"Embarcações",0.5 },
	{ 1966.36,3975.86,31.51,410,0,"Embarcações",0.5 },
	{ -776.72,-1495.02,2.29,410,0,"Embarcações",0.5 },
	{ -893.97,5687.78,3.29,410,0,"Embarcações",0.5 },
	{ 2820.02,-1560.17,2.53,410,0,"Embarcações",0.5 },
	{ 2681.5,-1711.1,2.63,410,0,"Embarcações",0.5 },


    -- PONTOS TURISTICOS
	-- { -1103.89,-1711.63,4.31,266,0,"Ponto Turistico",0.5 },
	{ -895.16,6043.01,48.81,266,0,"Ponto Turistico",0.5 },
	{ -983.74, -1436.28, 5.19, 266, 0, "Ponto Turistico", 0.5 },
	{ -1084.7, 5469.22, 2.66, 266, 0, "Ponto Turistico", 0.5 },
	{ 2560.69, 6167.64, 164.12, 266, 0, "Ponto Turistico", 0.5 },
	{ 1553.66, 6653.82, 2.54, 266, 0, "Ponto Turistico", 0.5 },
	{ -654.83, 4410.1, 15.91, 266, 0, "Ponto Turistico", 0.5 },
	{ 2811.51,-1541.27,2.53, 266, 0, "Ponto Turistico", 0.5 },

	-- LATEGAME

	{ -306.39,-1068.23,29.39,303,0,"Late Game",0.5 },

	-- MARIO KART
	-- { -1645.37,-1078.5,13.16,227,0,"Mario Kart",0.4 },
	{ -257.94,6314.75,32.42,89,0,"CASS",0.5 },
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADINIT
-----------------------------------------------------------------------------------------------------------------------------------------
local Emitters = {
	"LOS_SANTOS_AMMUNATION_GUN_RANGE",
	"LOS_SANTOS_VANILLA_UNICORN_01_STAGE",
	"LOS_SANTOS_VANILLA_UNICORN_02_MAIN_ROOM",
    "LOS_SANTOS_VANILLA_UNICORN_03_BACK_ROOM",
	"se_dlc_biker_tequilala_exterior_emitter"
}

local Ambient = {
	{ "AZL_DLC_Hei4_Island_Disabled_Zones",false,true },
	{ "AZL_DLC_Hei4_Island_Zones",true,true }
}

local Scenario = {
	"WORLD_VEHICLE_STREETRACE",
	"WORLD_VEHICLE_SALTON_DIRT_BIKE",
	"WORLD_VEHICLE_SALTON",
	"WORLD_VEHICLE_POLICE_NEXT_TO_CAR",
	"WORLD_VEHICLE_POLICE_CAR",
	"WORLD_VEHICLE_POLICE_BIKE",
	"WORLD_VEHICLE_MILITARY_PLANES_SMALL",
	"WORLD_VEHICLE_MILITARY_PLANES_BIG",
	"WORLD_VEHICLE_MECHANIC",
	"WORLD_VEHICLE_EMPTY",
	"WORLD_VEHICLE_BUSINESSMEN",
	"WORLD_VEHICLE_BIKE_OFF_ROAD_RACE",
}

local AudioScene = {
	"FBI_HEIST_H5_MUTE_AMBIENCE_SCENE",
	"CHARACTER_CHANGE_IN_SKY_SCENE"
}

local AudioFlag = {
	"PlayerOnDLCHeist4Island",
	"PoliceScannerDisabled",
	"DisableFlightMusic"
}

local ClearPeds = {
	
	{ x = -925.42, y = -2029.08, ray = 160.0 }, -- dps
	{ x = 125.28, y = -1294.35, ray = 200.0 }, -- Vanilla 
    { x = -548.32, y = 1170.32, ray = 120.0 }, -- Judiciário 
	{ x = -1081.45, y = 5974.15, ray = 120.0 }, -- Escolinha 
	{ x = 143.15, y = -3050.34, ray = 120.0 }, -- MotoSport (Sul)
   
	{ x = 1394.34, y = -743.26, ray = 250.0 }, -- Arma01 (Favela Helipa)
	{ x = 1553.17, y = -705.6, ray = 200.0 }, -- Arma01 (Favela Helipa)
	{ x = 2073.28, y = 2327.04, ray = 200.0 }, -- Arma03 (Favela Catavento)
	{ x = 2229.82, y = 4630.66, ray = 200.0 }, -- Muni01 (Favela Grapeseed)
	{ x = -1472.43, y = 2580.12, ray = 200.0 }, -- Droga06 (Favela Pantano)
	{ x = 1401.24, y = 1142.43, ray = 160.0 }, -- Lavagem02 (Fazenda)
	{ x = 841.81, y = -2101.3, ray = 160.0 }, -- Desmanche03 (Tunners)
	{ x = 1188.22, y = -168.97, ray = 250.0 }, -- Droga01 (Favela Barragem)
	{ x = -1754.38, y = -89.77, ray = 250.0 }, -- Droga02 (Favela Penha)
	{ x = 324.41, y = -2031.79, ray = 160.0 }, -- Droga03 (Vagos)
	{ x = -2914.69, y = 1409.07, ray = 200.0 }, -- Droga05 (Favela Praia)
    { x = 2585.75, y = 3928.52, ray = 200.0 }, -- (Favela Saara)
	{ x = -2033.4, y = -524.12, ray = 138.9 },


	
	{ x = -163.51, y = 888.14, ray = 120.0 }, -- Mansão 02
	{ x = -64.53, y = 808.73, ray = 120.0 },  -- Mansão 03
	{ x = -78.36, y = 1001.16, ray = 120.0 }, -- Mansão 04


} 

local frames = {
	1,2,3,4,5,6,7,8,9,11,12,13,15,17,18,20,21,22
}

CreateThread(function()
	for i = 1, #frames do
		SetHudComponentPosition(frames[i],  1000.0001, 1000.0001)
	end

	for _,v in pairs(Emitters) do
        SetStaticEmitterEnabled(v,false)
    end

	for _,v in pairs(Ambient) do
        SetAmbientZoneListStatePersistent(v[1],v[2],v[3])
    end

	for _,v in pairs(Scenario) do
        SetScenarioTypeEnabled(v,false)
    end

	for _,v in pairs(AudioScene) do
        StartAudioScene(v)
    end

	for _,v in pairs(AudioFlag) do
        SetAudioFlag(v,true)
    end
	
	SetRandomEventFlag(false)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADTIMERS
-----------------------------------------------------------------------------------------------------------------------------------------
local hurt = false

CreateThread(function()
	while true do
		SetHudComponentPosition(1, -5.0, -5.0)
		SetHudComponentPosition(2, -5.0, -5.0)
		SetHudComponentPosition(3, -5.0, -5.0)
		SetHudComponentPosition(4, -5.0, -5.0)
		SetHudComponentPosition(5, -5.0, -5.0)
		SetHudComponentPosition(6, -5.0, -5.0)
		SetHudComponentPosition(7, -5.0, -5.0)
		SetHudComponentPosition(8, -5.0, -5.0)
		SetHudComponentPosition(9, -5.0, -5.0)
		SetHudComponentPosition(10, -5.0, -5.0)
		SetHudComponentPosition(11, -5.0, -5.0)
		SetHudComponentPosition(12, -5.0, -5.0)
		SetHudComponentPosition(13, -5.0, -5.0)
		SetHudComponentPosition(15, -5.0, -5.0)
		SetHudComponentPosition(16, -5.0, -5.0)
		SetHudComponentPosition(17, -5.0, -5.0)
		SetHudComponentPosition(18, -5.0, -5.0)
		SetHudComponentPosition(21, -5.0, -5.0)
		SetHudComponentPosition(22, -5.0, -5.0)

		-- if not isPlayingEvent() then
		-- 	SetHudComponentPosition(19, -5.0, -5.0)
		-- 	SetHudComponentPosition(20, -5.0, -5.0)

		-- 	SetPedConfigFlag(PlayerPedId(), 48, true) -- bloquear TAB (roda de armas);
		-- else
		-- 	SetHudComponentPosition(19, 1.0, 1.0)
		-- 	SetHudComponentPosition(20, 1.0, 1.0)

		-- 	SetPedConfigFlag(PlayerPedId(), 48, false) -- bloquear TAB (roda de armas);
		-- end

		if not isPlayingEvent() then
			SetPedConfigFlag(PlayerPedId(), 48, true) -- bloquear TAB (roda de armas);
		end


		Wait(10e3)
	end
end)

Citizen.CreateThread(function()
    while true do
        Wait(5e3)

		local ped = PlayerPedId()
        SetCreateRandomCops(false)
        CancelCurrentPoliceReport()
        SetCreateRandomCopsOnScenarios(false)
        SetCreateRandomCopsNotOnScenarios(false)

		if GetPlayerWantedLevel(PlayerId()) ~= 0 then
			ClearPlayerWantedLevel(PlayerId())
		end
        
		RemoveAllPickupsOfType("PICKUP_WEAPON_KNIFE")
		RemoveAllPickupsOfType("PICKUP_WEAPON_PISTOL")
		RemoveAllPickupsOfType("PICKUP_WEAPON_MINISMG")
		RemoveAllPickupsOfType("PICKUP_WEAPON_SMG")
		RemoveAllPickupsOfType("PICKUP_WEAPON_PUMPSHOTGUN")
		RemoveAllPickupsOfType("PICKUP_WEAPON_CARBINERIFLE")
		RemoveAllPickupsOfType("PICKUP_WEAPON_COMBATPISTOL")

		RestorePlayerStamina(PlayerId(), 1.0)
    end
end)

Citizen.CreateThread(function()
	while true do
		Citizen.Wait(1000)
		InvalidateIdleCam() -- REMOVA CAMERA 3D

		SetWeaponDamageModifierThisFrame("WEAPON_SMOKEGRENADE",0.0)
		SetWeaponDamageModifierThisFrame("WEAPON_WATER_CANNON",0.0)
		SetWeaponDamageModifierThisFrame("WEAPON_UNARMED",0.1)
		SetWeaponDamageModifierThisFrame("WEAPON_SNOWBALL",1.0)
		-- SetWeaponDamageModifierThisFrame("WEAPON_BAT",0.25)
		-- SetWeaponDamageModifierThisFrame("WEAPON_KATANA",0.25)
		-- SetWeaponDamageModifierThisFrame("WEAPON_HAMMER",0.25)
		-- SetWeaponDamageModifierThisFrame("WEAPON_WRENCH",0.25)
		-- SetWeaponDamageModifierThisFrame("WEAPON_UNARMED",0.25)
		-- SetWeaponDamageModifierThisFrame("WEAPON_HATCHET",0.0)
		-- SetWeaponDamageModifierThisFrame("WEAPON_CROWBAR",0.0)
		-- SetWeaponDamageModifierThisFrame("WEAPON_MACHETE",0.25)
		-- SetWeaponDamageModifierThisFrame("WEAPON_POOLCUE",0.25)
		-- SetWeaponDamageModifierThisFrame("WEAPON_KNUCKLE",0.25)
		-- SetWeaponDamageModifierThisFrame("WEAPON_PENCIL",0.25)
		-- SetWeaponDamageModifierThisFrame("WEAPON_KARAMBIT",0.25)
		-- SetWeaponDamageModifierThisFrame("WEAPON_GOLFCLUB",0.25)
		-- SetWeaponDamageModifierThisFrame("WEAPON_BATTLEAXE",0.25)
		-- SetWeaponDamageModifierThisFrame("WEAPON_FLASHLIGHT",0.25)
		-- SetWeaponDamageModifierThisFrame("WEAPON_NIGHTSTICK",0.35)
		-- SetWeaponDamageModifierThisFrame("WEAPON_STONE_HATCHET",0.25)

		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_KNIFE"),0.4) -- FACA
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_SWITCHBLADE"),0.3) -- FACA
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_NIGHTSTICK"),0.4) -- CASSETETE
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_HAMMER"),0.4) -- MARTELO
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_BAT"),0.3) -- TACO DE BASEBALL
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_CROWBAR"),0.0) -- PÉ DE CABRA
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_GOLFCLUB"),0.4) -- TACO DE GOLF
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_DAGGER"),0.4) -- ADAGA
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_HATCHET"),0.0) -- MACHADO
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_KNUCKLE"),0.1) -- SOCO INGLÊS
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_MACHETE"),0.4) -- MACHETE
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_FLASHLIGHT"),0.4) -- LANTERNA
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_BATTLEAXE"),0.4) -- MACHADO DE GUERRA
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_POOLCUE"),0.4) -- TACO DE SINUCA
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_WRENCH"),0.0) -- CHAVE INGLESA
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_STONE_HATCHET"),0.4) -- MACHADO DE PEDRA
		N_0x4757f00bc6323cfe(GetHashKey("WEAPON_UNARMED"),0.1) -- soco
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_RAYPISTOL"),0.0)
	
		-- -- DANO DAS PISTOLAS SEMI
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_COMBATPISTOL"),0.6) -- 7 tiros
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_PISTOL_MK2"),0.6) -- 7 tiros
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_SNSPISTOL_MK2"),0.6) -- 7 tiros
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_PISTOL50"),0.6) -- 7 tiros
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_HEAVYPISTOL"),0.5) -- 7 tiros
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_APPISTOL"),0.8) -- 11 tiros  
        -- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_GLOCKRAJADA2"),0.8) -- 11 tiros 
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_REVOLVER"),0.4) -- 4 tiros  
        -- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_MAKAROV"),0.4)
		
		
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_SAWNOFFSHOTGUN"), 0.6) -- dose
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_PUMPSHOTGUN"), 0.9) -- dose
			
		-- -- DANO DAS PISTOLAS AUTO
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_MACHINEPISTOL"),1.5) -- 8 tiros
	
		-- 	--mp5 mk2
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_SMG_MK2"),0.5) -- 8 tiros
		
		-- -- DANO DAS SUB-METRALHADORAS
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_ASSAULTSMG"),0.7) --MTAR - 7 tiros
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_COMBATPDW"),0.7) --SIG - 7 tiros
	
		-- 	-- DANO DOS FUZIS
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_ASSAULTRIFLE"),0.3) --AK-103
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_ASSAULTRIFLE_MK2"),0.3) --AK-47
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_SPECIALCARBINE_MK2"),0.3) --G36
        -- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_FNSCAR"),0.3) --SCAR
        -- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_QBZ83"),0.3) -- Qbz
        -- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_BCM4"),0.3) --AR 15 Mengo
        -- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_COLTXM177"),0.3) -- M16
        -- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_HK_416"),0.3) -- hk
        -- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_AK901"),0.3) --Makarov
        -- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_AKATT"),0.3) --AK Nova
        -- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_G3A"),0.3) --g3 Nova
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_SPECIALCARBINE"),0.3) --FALL
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_BULLPUPRIFLE_MK2"),0.3) --Famas
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_TACTICALRIFLE"),0.4) --M16
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_CARBINERIFLE"),0.3) -- M4A1
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_AR15LONG"),0.3) -- M4A1
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_AUGA1V2"),0.3) -- M4A1
        -- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_CARBINERIFLE_MK2"),0.3) --Mpx
	
		-- -- GRANADAS
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_SMOKEGRENADE"),0.0)
		-- N_0x4757f00bc6323cfe(GetHashKey("WEAPON_BZGAS"),0.0)
		-- if GetPedDrawableVariation(PlayerPedId(),1) == 46 then
		-- 	N_0x4757f00bc6323cfe(GetHashKey("WEAPON_BZGAS"),0.0)
		-- else
		-- 	N_0x4757f00bc6323cfe(GetHashKey("WEAPON_BZGAS"),0.2)
		-- end

		if IsPedInAnyVehicle(PlayerPedId()) then
            SetPedHelmet(PlayerPedId(),false)
        end

		SetPedCanLosePropsOnDamage(PlayerPedId(), false, 0)

		if GetEntityHealth(GetPlayerPed(-1)) <= 129 then
            setHurt()
        elseif hurt and GetEntityHealth(GetPlayerPed(-1)) > 130 then
            setNotHurt()
        end

		if GetVehicleDirtLevel(GetVehiclePedIsUsing(PlayerPedId())) ~= 0.0 then
			SetVehicleDirtLevel(GetVehiclePedIsUsing(PlayerPedId()),0.0)
		end
		-- modo combate (comentar caso queira ativar)
		SetPlayerLockon(PlayerId(), true)
	end
end)

Citizen.CreateThread(function()
	while true do
		local sleep = 1000
		if IsPedArmed(PlayerPedId(),4) then
			sleep = 10
			DisableControlAction(1,140,true)
			DisableControlAction(1,141,true)
			DisableControlAction(1,142,true)
			SetPlayerTargetingMode(3)
		end
		Citizen.Wait(sleep)
	end
end)

function setHurt()
    hurt = true
    RequestAnimSet("move_m@injured")
    SetPedMovementClipset(GetPlayerPed(-1), "move_m@injured", true)
end

function setNotHurt()
    hurt = false
    ResetPedMovementClipset(GetPlayerPed(-1))
    ResetPedWeaponMovementClipset(GetPlayerPed(-1))
    ResetPedStrafeClipset(GetPlayerPed(-1))
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DESABILITAR X NA MOTO
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
    while true do
        local timeDistance = 1000
        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped) then
            local vehicle = GetVehiclePedIsIn(ped)
            if (GetPedInVehicleSeat(vehicle, -1) == ped or GetPedInVehicleSeat(vehicle, 0) == ped) and GetVehicleClass(vehicle) == 8 then
                timeDistance = 4
                DisableControlAction(0, 345, true)
            end
        end
        Citizen.Wait(timeDistance)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TELEPORT
-----------------------------------------------------------------------------------------------------------------------------------------
local Teleport = {
    ["Teleférico Chilliad"] = {
        [1] = vec3(-741.07,5593.13,41.66),
        [2] = vec3(446.19,5568.79,781.19)
    },
    ["Vanilla Sul"] = {
        [1] = vec3(118.5,-1261.91,22.8),
        [2] = vec3(130.0,-1284.06,-84.22)
    },
    ["Pier to Ilha"] = {
        [1] = vec3(-1645.46, -1078.47, 13.16),
        [2] = vec3(4893.05, -2576.38, 376.16)
    },
    ["Ilha to Pier"] = {
        [1] = vec3(4893.05, -2576.38, 376.16),
        [2] = vec3(-1645.46, -1078.47, 13.16)
    },
    ["Evento Kids"] = {
        [1] = vec3(-1698.84,-3149.94,24.31),
        [2] = vec3(-4292.63,-4353.07,149.56)
    }
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADTELEPORT
-----------------------------------------------------------------------------------------------------------------------------------------

---@param name string
---@param coord vector3
---@return vector3 | false
local IsNearPoint = function(name, coord)
    local Point = Teleport[name]
    if Point then
        for pointIndex, pointCoords in pairs(Point) do
            if #(coord - pointCoords) <= 1 then
                return pointIndex == 1 and Point[2] or Point[1]
            end
        end
    end
    return false
end

CreateThread(function()
    local Tables = {}
	for _,v in pairs(Teleport) do
        for _, pointCoords in pairs(v) do
            Tables[#Tables + 1] = { pointCoords[1],pointCoords[2],pointCoords[3],2.5,"E","Porta de Acesso","Pressione para acessar" }
        end
	end
	TriggerEvent("hoverfy:Insert",Tables)

	while true do
		local TimeDistance = 1000
		local Ped = PlayerPedId()
		if not IsPedInAnyVehicle(Ped) then
			local Coords = GetEntityCoords(Ped)

			for name, _ in pairs(Teleport) do
                local isNearCoords = IsNearPoint(name, Coords)
				if isNearCoords then
					TimeDistance = 10

					if IsControlJustPressed(1,38) then
						DoScreenFadeOut(800)
						while not IsScreenFadedOut() do
							Wait(10)
						end
						SetTeleport(isNearCoords[1], isNearCoords[2], isNearCoords[3])
						Wait(200)
						DoScreenFadeIn(800)
					end
				end
			end
		end

		Wait(TimeDistance)
	end
end)

function SetTeleport(x,y,z)
    local ply = PlayerPedId()
    FreezeEntityPosition(ply, true)
    SetEntityCoords(ply, x + 0.0001, y + 0.0001, z + 0.0001, 1, 0, 0, 1)
    while not HasCollisionLoadedAroundEntity(ply) do
        FreezeEntityPosition(ply, true)
        SetEntityCoords(ply, x + 0.0001, y + 0.0001, z + 0.0001, 1, 0, 0, 1)
        RequestCollisionAtCoord(x, y, z)
        Wait(10)
    end
    SetEntityCoords(ply, x + 0.0001, y + 0.0001, z + 0.0001, 1, 0, 0, 1)
    FreezeEntityPosition(ply, false)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ALPHAS
-----------------------------------------------------------------------------------------------------------------------------------------
local Alphas = {
	{ vec3(-1832.59,4686.6,1.31),200,5068,100.0}
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADSTART
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	for Number = 1,#Alphas do
		local Blip = AddBlipForRadius(Alphas[Number][1]["x"],Alphas[Number][1]["y"],Alphas[Number][1]["z"],Alphas[Number][4])
		SetBlipAlpha(Blip,Alphas[Number][2])
		SetBlipColour(Blip,Alphas[Number][3])
	end

	for Number = 1,#Blips do
		local Blip = AddBlipForCoord(Blips[Number][1],Blips[Number][2],Blips[Number][3])
		SetBlipSprite(Blip,Blips[Number][4])
		SetBlipDisplay(Blip,4)
		SetBlipHighDetail(Blip,true)
		SetBlipAsShortRange(Blip,true)
		SetBlipColour(Blip,Blips[Number][5])
		SetBlipScale(Blip,Blips[Number][7])
		BeginTextCommandSetBlipName("STRING")
		AddTextComponentString(Blips[Number][6])
		EndTextCommandSetBlipName(Blip)
	end	
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- REMOVER ARMA ABAIXO DE 40MPH DENTRO DO CARRO DRIVE BY
-----------------------------------------------------------------------------------------------------------------------------------------
local playerFireVehicles = {
	"UPGARH1",
	"buzzard2",
	"littlebird",
	"UP2100GTM",
	"UPTIGREGTM",
	"UPAFRICAROCAM",
	"WRas350",
	"WRb412",
	"b412n",
	"volatus",
	"AGSvolito",
	"WRtiger9002",
	"AGSr1250",
	"AGSec135pm",
	"UPB41216",
	"UPHCHIRIRO",
	"UPpegasus",
	"UPH1",
	"UP350SGRAER",
	"UPB412GRAER",
	"ROCAMNEW1",
	"ROCAMNEW2",
	"ROCAMPHILL",
	"Swift2",
	"supervolito",
	"uh1mash",
	"UPNINE",
	"UP135GAR",
	"UP350SGAR",
	"UPGARLITLE",
	"UPHAWK32",
	"UP09MTROCAM",
	"UPAFRICANEW",
	"UPTRKROCAM",
	"UPTIGRERCM",
	"bell505",
}

local lastEquippedWeapon = 0
local unarmedHash = GetHashKey("WEAPON_UNARMED")

Citizen.CreateThread(function()
	local whitelistVehicles = {}
	for _,v in pairs(playerFireVehicles) do
		whitelistVehicles[GetHashKey(v)] = true
	end

	while true do
		local ped = PlayerPedId()

		if IsPedInAnyVehicle(ped) then
			local vehicle = GetVehiclePedIsIn(ped, false)
			local vehicleModel = GetEntityModel(vehicle)
			local vehicleClass = GetVehicleClass(vehicle)

			if vehicleClass == 8 then
				-- moto: permite drive-by e auto-equipa última arma
				SetPlayerCanDoDriveBy(PlayerId(), true)
				if lastEquippedWeapon ~= 0 and lastEquippedWeapon ~= unarmedHash then
					if GetSelectedPedWeapon(ped) == unarmedHash then
						SetCurrentPedWeapon(ped, lastEquippedWeapon, true)
					end
				end
				Citizen.Wait(200)
			elseif vehicleClass ~= 13 and not whitelistVehicles[vehicleModel] then
				SetPlayerCanDoDriveBy(PlayerId(), false)
				DisablePlayerFiring(PlayerId(), true)
				DisableControlAction(0, 24, true)
				DisableControlAction(0, 25, true)
				DisableControlAction(0, 69, true)
				DisableControlAction(0, 92, true)
				DisableControlAction(0, 140, true)
				DisableControlAction(0, 141, true)
				Citizen.Wait(0)
			else
				SetPlayerCanDoDriveBy(PlayerId(), true)
				Citizen.Wait(500)
			end
		else
			SetPlayerCanDoDriveBy(PlayerId(), true)
			local current = GetSelectedPedWeapon(ped)
			if current ~= unarmedHash then
				lastEquippedWeapon = current
			end
			Citizen.Wait(500)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ISLAND
-----------------------------------------------------------------------------------------------------------------------------------------
local Island = {
	"h4_islandairstrip",
	"h4_islandairstrip_props",
	"h4_islandx_mansion",
	"h4_islandx_mansion_props",
	"h4_islandx_props",
	"h4_islandxdock",
	"h4_islandxdock_props",
	"h4_islandxdock_props_2",
	"h4_islandxtower",
	"h4_islandx_maindock",
	"h4_islandx_maindock_props",
	"h4_islandx_maindock_props_2",
	"h4_IslandX_Mansion_Vault",
	"h4_islandairstrip_propsb",
	"h4_beach",
	"h4_beach_props",
	"h4_beach_bar_props",
	"h4_islandx_barrack_props",
	"h4_islandx_checkpoint",
	"h4_islandx_checkpoint_props",
	"h4_islandx_Mansion_Office",
	"h4_islandx_Mansion_LockUp_01",
	"h4_islandx_Mansion_LockUp_02",
	"h4_islandx_Mansion_LockUp_03",
	"h4_islandairstrip_hangar_props",
	"h4_IslandX_Mansion_B",
	"h4_islandairstrip_doorsclosed",
	"h4_Underwater_Gate_Closed",
	"h4_mansion_gate_closed",
	"h4_aa_guns",
	"h4_IslandX_Mansion_GuardFence",
	"h4_IslandX_Mansion_Entrance_Fence",
	"h4_IslandX_Mansion_B_Side_Fence",
	"h4_IslandX_Mansion_Lights",
	"h4_islandxcanal_props",
	"h4_beach_props_party",
	"h4_islandX_Terrain_props_06_a",
	"h4_islandX_Terrain_props_06_b",
	"h4_islandX_Terrain_props_06_c",
	"h4_islandX_Terrain_props_05_a",
	"h4_islandX_Terrain_props_05_b",
	"h4_islandX_Terrain_props_05_c",
	"h4_islandX_Terrain_props_05_d",
	"h4_islandX_Terrain_props_05_e",
	"h4_islandX_Terrain_props_05_f",
	"h4_islandx_terrain_01",
	"h4_islandx_terrain_02",
	"h4_islandx_terrain_03",
	"h4_islandx_terrain_04",
	"h4_islandx_terrain_05",
	"h4_islandx_terrain_06",
	"h4_ne_ipl_00",
	"h4_ne_ipl_01",
	"h4_ne_ipl_02",
	"h4_ne_ipl_03",
	"h4_ne_ipl_04",
	"h4_ne_ipl_05",
	"h4_ne_ipl_06",
	"h4_ne_ipl_07",
	"h4_ne_ipl_08",
	"h4_ne_ipl_09",
	"h4_nw_ipl_00",
	"h4_nw_ipl_01",
	"h4_nw_ipl_02",
	"h4_nw_ipl_03",
	"h4_nw_ipl_04",
	"h4_nw_ipl_05",
	"h4_nw_ipl_06",
	"h4_nw_ipl_07",
	"h4_nw_ipl_08",
	"h4_nw_ipl_09",
	"h4_se_ipl_00",
	"h4_se_ipl_01",
	"h4_se_ipl_02",
	"h4_se_ipl_03",
	"h4_se_ipl_04",
	"h4_se_ipl_05",
	"h4_se_ipl_06",
	"h4_se_ipl_07",
	"h4_se_ipl_08",
	"h4_se_ipl_09",
	"h4_sw_ipl_00",
	"h4_sw_ipl_01",
	"h4_sw_ipl_02",
	"h4_sw_ipl_03",
	"h4_sw_ipl_04",
	"h4_sw_ipl_05",
	"h4_sw_ipl_06",
	"h4_sw_ipl_07",
	"h4_sw_ipl_08",
	"h4_sw_ipl_09",
	"h4_islandx_mansion",
	"h4_islandxtower_veg",
	"h4_islandx_sea_mines",
	"h4_islandx",
	"h4_islandx_barrack_hatch",
	"h4_islandxdock_water_hatch",
	"h4_beach_party"
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADCAYO
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	local CayoPerico = false

	while true do
		local Ped = PlayerPedId()
		local Coords = GetEntityCoords(Ped)

		if #(Coords - vec3(4840.57,-5174.42,2.0)) <= 2000 then
			if not CayoPerico then
				for _,v in pairs(Island) do
					RequestIpl(v)
				end

				SetIslandHopperEnabled("HeistIsland",true)
				SetAiGlobalPathNodesType(1)
				SetDeepOceanScaler(0.0)
				LoadGlobalWaterType(1)
				CayoPerico = true
			end
		else
			if CayoPerico then
				for _,v in pairs(Island) do
					RemoveIpl(v)
				end

				SetIslandHopperEnabled("HeistIsland",false)
				SetAiGlobalPathNodesType(0)
				SetDeepOceanScaler(1.0)
				LoadGlobalWaterType(0)
				CayoPerico = false
			end
		end

		InvalidateIdleCam()
        InvalidateVehicleIdleCam()      

        SetPedInfiniteAmmoClip(PlayerPedId(),false)

        SetVehicleModelIsSuppressed(GetHashKey("jet"),true)
        SetVehicleModelIsSuppressed(GetHashKey("besra"),true)
        SetVehicleModelIsSuppressed(GetHashKey("luxor"),true)
        SetVehicleModelIsSuppressed(GetHashKey("blimp"),true)
		SetVehicleModelIsSuppressed(GetHashKey("blimp2"),true)
		SetVehicleModelIsSuppressed(GetHashKey("blimp3"),true)
		SetVehicleModelIsSuppressed(GetHashKey("b412n"),true)
        SetVehicleModelIsSuppressed(GetHashKey("polmav"),true)
        SetVehicleModelIsSuppressed(GetHashKey("buzzard2"),true)
        SetVehicleModelIsSuppressed(GetHashKey("mammatus"),true)
		SetVehicleModelIsSuppressed(GetHashKey("ambulance"),true)
        SetVehicleModelIsSuppressed(GetHashKey("firetruk"),true)
        SetPedModelIsSuppressed(GetHashKey("s_m_y_prismuscl_01"),true)
        SetPedModelIsSuppressed(GetHashKey("u_m_y_prisoner_01"),true)
        SetPedModelIsSuppressed(GetHashKey("s_m_y_prisoner_01"),true)

		Wait(1000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADRAPPEL
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		local TimeDistance = 1000
		local Ped = PlayerPedId()
		if IsPedInAnyHeli(Ped) then
			TimeDistance = 10

			local Vehicle = GetVehiclePedIsUsing(Ped)
			if IsControlJustPressed(1,154) and not IsAnyPedRappellingFromHeli(Vehicle) and (GetPedInVehicleSeat(Vehicle,1) == Ped or GetPedInVehicleSeat(Vehicle,2) == Ped) then
				TaskRappelFromHeli(Ped,1)
			end
		end

		Wait(TimeDistance)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- IPLOADER
-----------------------------------------------------------------------------------------------------------------------------------------
local InfoList = {
	{
		["Props"] = {
			"swap_clean_apt",
			"layer_debra_pic",
			"layer_whiskey",
			"swap_sofa_A"
		},
		["Coords"] = vec3(-1150.70,-1520.70,10.60)
	},{
		["Props"] = {
			"csr_beforeMission",
			"csr_inMission"
		},
		["Coords"] = vec3(-47.10,-1115.30,26.50)
	},{
		["Props"] = {
			"V_Michael_bed_tidy",
			"V_Michael_M_items",
			"V_Michael_D_items",
			"V_Michael_S_items",
			"V_Michael_L_Items"
		},
		["Coords"] = vec3(-802.30,175.00,72.80)
	}
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADIPLOADER
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
	for _,v in pairs(InfoList) do
		local Interior = GetInteriorAtCoords(v["Coords"])
		LoadInterior(Interior)

		if v["Props"] then
			for _,i in pairs(v["Props"]) do
				EnableInteriorProp(Interior,i)
			end
		end

		RefreshInterior(Interior)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VEHCAMERA
-----------------------------------------------------------------------------------------------------------------------------------------
local fov_max = 80.0
local fov_min = 10.0
local speed_lr = 3.0
local speed_ud = 3.0
local zoomspeed = 2.0
local vehCamera = false
local fov = (fov_max + fov_min) * 0.5
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADCAMERA
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
	while true do
		local timeDistance = 1000
		local ped = PlayerPedId()
		if IsPedInAnyHeli(ped) then
			timeDistance = 1

			local veh = GetVehiclePedIsUsing(ped)
			SetVehicleRadioEnabled(veh,false)

			if IsControlJustPressed(1,51) then
				TriggerEvent("hudActived",false)
				vehCamera = true
			end

			if IsControlJustPressed(1,154) then
				if GetPedInVehicleSeat(veh,1) == ped or GetPedInVehicleSeat(veh,2) == ped then
					TaskRappelFromHeli(ped,1)
				end
			end

			if vehCamera then
				SetTimecycleModifierStrength(0.3)
				SetTimecycleModifier("heliGunCam")

				local scaleform = RequestScaleformMovie("HELI_CAM")
				while not HasScaleformMovieLoaded(scaleform) do
					Citizen.Wait(1)
				end

				local cam = CreateCam("DEFAULT_SCRIPTED_FLY_CAMERA",true)
				AttachCamToEntity(cam,veh,0.0,0.0,-1.5,true)
				SetCamRot(cam,0.0,0.0,GetEntityHeading(veh))
				SetCamFov(cam,fov)
				RenderScriptCams(true,false,0,1,0)
				PushScaleformMovieFunction(scaleform,"SET_CAM_LOGO")
				PushScaleformMovieFunctionParameterInt(0)
				PopScaleformMovieFunctionVoid()

				while vehCamera do
					if IsControlJustPressed(1,51) then
						TriggerEvent("hudActived",true)
						vehCamera = false
					end

					local zoomvalue = (1.0 / (fov_max - fov_min)) * (fov - fov_min)
					CheckInputRotation(cam,zoomvalue)
					HandleZoom(cam)
					HideHudAndRadarThisFrame()
					HideHudComponentThisFrame(19)
					PushScaleformMovieFunction(scaleform,"SET_ALT_FOV_HEADING")
					PushScaleformMovieFunctionParameterFloat(GetEntityCoords(veh).z)
					PushScaleformMovieFunctionParameterFloat(zoomvalue)
					PushScaleformMovieFunctionParameterFloat(GetCamRot(cam,2).z)
					PopScaleformMovieFunctionVoid()
					DrawScaleformMovieFullscreen(scaleform,255,255,255,255)

					Citizen.Wait(1)
				end

				ClearTimecycleModifier()
				fov = (fov_max + fov_min) * 0.5
				RenderScriptCams(false,false,0,1,0)
				SetScaleformMovieAsNoLongerNeeded(scaleform)
				DestroyCam(cam,false)
				SetNightvision(false)
				SetSeethrough(false)
			end
		end

		Citizen.Wait(timeDistance)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKINPUTROTATION
-----------------------------------------------------------------------------------------------------------------------------------------
function CheckInputRotation(cam,zoomvalue)
	local rightAxisX = GetDisabledControlNormal(0,220)
	local rightAxisY = GetDisabledControlNormal(0,221)
	local rotation = GetCamRot(cam,2)
	if rightAxisX ~= 0.0 or rightAxisY ~= 0.0 then
		new_z = rotation.z + rightAxisX * -1.0 * (speed_ud) * (zoomvalue + 0.1)
		new_x = math.max(math.min(20.0,rotation.x + rightAxisY * -1.0 * (3.0) * (zoomvalue + 0.1)),-89.5)
		SetCamRot(cam,new_x,0.0,new_z,2)
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- HANDLEZOOM
-----------------------------------------------------------------------------------------------------------------------------------------
function HandleZoom(cam)
	if IsControlJustPressed(1,241) then
		fov = math.max(fov - zoomspeed,fov_min)
	end

	if IsControlJustPressed(1,242) then
		fov = math.min(fov + zoomspeed,fov_max)
	end

	local current_fov = GetCamFov(cam)
	if math.abs(fov - current_fov) < 0.1 then
		fov = current_fov
	end

	SetCamFov(cam,current_fov + (fov - current_fov) * 0.05)
end

local runThreadTarget = false

AddStateBagChangeHandler('Target', nil, function(_, _, value)
	runThreadTarget = value
	threadTarget()
end)

function threadTarget()
	CreateThread(function()
		while runThreadTarget do
			DisableControlAction(1,18,true)
			DisableControlAction(1,21,true)
			DisableControlAction(1,55,true)
			DisableControlAction(1,102,true)
			DisableControlAction(1,179,true)
			DisableControlAction(1,203,true)
			DisableControlAction(1,76,true)
			DisableControlAction(1,23,true)
			DisableControlAction(1,24,true)
			DisableControlAction(1,25,true)
			DisableControlAction(1,140,true)
			DisableControlAction(1,142,true)
			DisableControlAction(1,143,true)
			DisableControlAction(1,75,true)
			DisableControlAction(1,22,true)
			DisableControlAction(1,243,true)
			DisableControlAction(1,257,true)
			DisableControlAction(1,263,true)
			DisableControlAction(1,311,true)
			DisablePlayerFiring(PlayerPedId(),true)
			Wait(1)
		end
	end)
end

---------------------------------------------------------------------------
---- DESATIVAR MODO AÇÃO, ACTION MODE
----------------------------------------------------------------------------

Citizen.CreateThread(function()
	while true do
        wait = 500
		local playerPed = PlayerPedId()
		if IsPedUsingActionMode(playerPed) then
			SetPedUsingActionMode(playerPed, false, -1, 'DEFAULT_ACTION')
        end
        Wait(wait)
	end
end)
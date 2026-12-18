-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Weapon = ""
local Timer = GetGameTimer()
-----------------------------------------------------------------------------------------------------------------------------------------
-- DRUNK
-----------------------------------------------------------------------------------------------------------------------------------------
local Drunk = 0
local DrunkTimer = GetGameTimer()
-----------------------------------------------------------------------------------------------------------------------------------------
-- ENERGETIC
-----------------------------------------------------------------------------------------------------------------------------------------
local Energetic = 0
local EnergeticTimer = GetGameTimer()
-----------------------------------------------------------------------------------------------------------------------------------------
-- COCAINE
-----------------------------------------------------------------------------------------------------------------------------------------
local Cocaine = 0
local CocaineTimer = GetGameTimer()
-----------------------------------------------------------------------------------------------------------------------------------------
-- METHAMPHETAMINE
-----------------------------------------------------------------------------------------------------------------------------------------
local Methamphetamine = 0
local MethamphetamineTimer = GetGameTimer()
-----------------------------------------------------------------------------------------------------------------------------------------
-- METH
-----------------------------------------------------------------------------------------------------------------------------------------
local Meth = 0

-----------------------------------------------------------------------------------------------------------------------------------------
-- METADONE
-----------------------------------------------------------------------------------------------------------------------------------------
local Metadone = 0
local MetadoneTimer = GetGameTimer()
-----------------------------------------------------------------------------------------------------------------------------------------
-- HEROIN
-----------------------------------------------------------------------------------------------------------------------------------------
local Heroin = 0
local HeroinTimer = GetGameTimer()
-----------------------------------------------------------------------------------------------------------------------------------------
-- CRACK
-----------------------------------------------------------------------------------------------------------------------------------------
local Crack = 0
local CrackTimer = GetGameTimer()
-----------------------------------------------------------------------------------------------------------------------------------------
-- JOINT
-----------------------------------------------------------------------------------------------------------------------------------------
local Joint = 0
local JointTimer = GetGameTimer()
-----------------------------------------------------------------------------------------------------------------------------------------
-- OXYCONTIN
-----------------------------------------------------------------------------------------------------------------------------------------
local Oxycontin = 0
local OxycontinTimer = GetGameTimer()
-----------------------------------------------------------------------------------------------------------------------------------------
-- COCAINE HIGH
-----------------------------------------------------------------------------------------------------------------------------------------
local CocaineHigh = 0
local CocaineHighTimer = GetGameTimer()
local CocaineHighClones = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADSYSTEM
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		local TimeDistance = 999
		local Ped = PlayerPedId()

		if not IsPedInAnyVehicle(Ped) then
			local Progress = 500
			local Entitys = ClosestPed(2)
			if Entitys and not Entity(Entitys)["state"]["Drugs"] then
				TimeDistance = 10

				if IsControlJustPressed(1, 38) and GetGameTimer() >= Timer and GetVehiclePedIsIn(Entitys, true) == 0 and vSERVER.CheckDrugs() then
					Timer = GetGameTimer() + 500

					ClearPedTasks(Entitys)
					ClearPedSecondaryTask(Entitys)
					ClearPedTasksImmediately(Entitys)

					TaskSetBlockingOfNonTemporaryEvents(Entitys, true)
					SetBlockingOfNonTemporaryEvents(Entitys, true)
					SetEntityAsMissionEntity(Entitys, true, true)
					SetPedDropsWeaponsWhenDead(Entitys, false)
					SetPedSuffersCriticalHits(Entitys, false)
					TaskTurnPedToFaceEntity(Entitys, Ped, 0.0)

					LocalPlayer["state"]:set("Buttons", true, true)
					LocalPlayer["state"]:set("Commands", true, true)
					Entity(Entitys)["state"]:set("Drugs", true, true)

					SetTimeout(500, function()
						if LoadAnim("jh_1_ig_3-2") then
							TaskPlayAnim(Entitys, "jh_1_ig_3-2", "cs_jewelass_dual-2", 8.0, 8.0, -1, 16, 1, 0, 0, 0)
						end
					end)

					while true do
						local Ped = PlayerPedId()
						local Coords = GetEntityCoords(Ped)
						local EntityCoords = GetEntityCoords(Entitys)

						if #(Coords - EntityCoords) <= 2 then
							Progress = Progress - 1

							if Progress <= 0 and LoadModel("prop_anim_cash_note") then
								local Object = CreateObject("prop_anim_cash_note", Coords["x"], Coords["y"], Coords["z"],
									false, false, false)
								AttachEntityToEntity(Object, Entitys, GetPedBoneIndex(Entitys, 28422), 0.0, 0.0, 0.0,
									90.0, 0.0, 0.0, true, true, false, true, 2, true)
								vRP._createObjects("mp_safehouselost@", "package_dropoff", "prop_paper_bag_small", 16,
									28422, 0.0, -0.05, 0.05, 180.0, 0.0, 0.0)
								SetModelAsNoLongerNeeded("prop_anim_cash_note")

								if LoadAnim("mp_safehouselost@") then
									TaskPlayAnim(Entitys, "mp_safehouselost@", "package_dropoff", 8.0, 8.0, -1, 16, 1, 0,
										0, 0)
								end

								Wait(2000)

								if DoesEntityExist(Object) then
									DeleteEntity(Object)
								end

								LocalPlayer["state"]:set("Buttons", false, true)
								LocalPlayer["state"]:set("Commands", false, true)
								TaskWanderStandard(Entitys, 10.0, 10)
								SetEntityAsNoLongerNeeded(Entitys)
								vSERVER.PaymentDrugs()
								vRP._Destroy()

								break
							end
						else
							LocalPlayer["state"]:set("Buttons", false, true)
							LocalPlayer["state"]:set("Commands", false, true)
							TaskWanderStandard(Entitys, 10.0, 10)
							SetEntityAsNoLongerNeeded(Entitys)

							break
						end

						Wait(1)
					end
				end
			end
		end

		Wait(TimeDistance)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLOSESTPED
-----------------------------------------------------------------------------------------------------------------------------------------
function ClosestPed(Radius)
	local Selected = false
	local Ped = PlayerPedId()
	local Radius = Radius + 0.0001
	local Coords = GetEntityCoords(Ped)
	local GamePool = GetGamePool("CPed")

	for _, Entity in pairs(GamePool) do
		if Entity ~= PlayerPedId() and not IsPedAPlayer(Entity) and not IsEntityAMissionEntity(Entity) and not IsEntityDead(Entity) and not IsPedDeadOrDying(Entity, true) and NetworkGetEntityIsNetworked(Entity) and GetPedArmour(Entity) <= 0 and not IsPedInAnyVehicle(Entity) and GetPedType(Entity) ~= 28 then
			local EntityCoords = GetEntityCoords(Entity)
			local EntityDistance = #(Coords - EntityCoords)

			if EntityDistance < Radius then
				Radius = EntityDistance
				Selected = Entity
			end
		end
	end

	return Selected
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- CLEANEFFECTDRUGS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("CleanEffectDrugs")
AddEventHandler("CleanEffectDrugs", function()
	if GetScreenEffectIsActive("Dont_tazeme_bro") then
		StopScreenEffect("Dont_tazeme_bro")
	end

	if GetScreenEffectIsActive("Dont_tazeme_bro") then
		StopScreenEffect("Dont_tazeme_bro")
	end
end)

RegisterNetEvent("CleanEffectDrugs2")
AddEventHandler("CleanEffectDrugs2", function()
	if GetScreenEffectIsActive("DeathFailMPDark") then
		StopScreenEffect("DeathFailMPDark")
	end

	if GetScreenEffectIsActive("DeathFailMPDark") then
		StopScreenEffect("DeathFailMPDark")
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ENERGETIC
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("Energetic")
AddEventHandler("Energetic", function(Timer, Number)
	Energetic = Energetic + Timer
	SetRunSprintMultiplierForPlayer(PlayerId(),Number)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COCAINE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("Cocaine")
AddEventHandler("Cocaine", function()
	if AnimpostfxIsRunning("MinigameTransitionIn") then
		AnimpostfxStop("MinigameTransitionIn")
	end

	AnimpostfxPlay("MinigameTransitionIn", 0, true)
	Cocaine = Cocaine + 30
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- METHAMPHETAMINE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("Methamphetamine")
AddEventHandler("Methamphetamine", function()
	if AnimpostfxIsRunning("Dont_tazeme_bro") then
		AnimpostfxStop("Dont_tazeme_bro")
	end

	AnimpostfxPlay("Dont_tazeme_bro", 0, true)
	Methamphetamine = Methamphetamine + 30
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DRUNK
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("Drunk")
AddEventHandler("Drunk", function()
	if AnimpostfxIsRunning("DrugsDrivingOut") then
		AnimpostfxStop("DrugsDrivingOut")
	end

	AnimpostfxPlay("DrugsDrivingOut", 0, true)
	Drunk = Drunk + 120

	if not LocalPlayer["state"]["Walk"] then
		LocalPlayer["state"]:set("Walk", "move_m@drunk@verydrunk", false)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- METADONE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("Metadone")
AddEventHandler("Metadone", function()
	if AnimpostfxIsRunning("DeathFailMPDark") then
		AnimpostfxStop("DeathFailMPDark")
	end

	AnimpostfxPlay("DeathFailMPDark", 90000, false)

	if not LocalPlayer["state"]["Megazord"] then
		LocalPlayer["state"]:set("Megazord", true, false)
	end

--	SetPlayerMeleeWeaponDamageModifier(PlayerId(), 1.1)
--	SetPlayerWeaponDamageModifier(PlayerId(), 1.1)
--	SetAiMeleeWeaponDamageModifier(7.5)
--	SetAiWeaponDamageModifier(0.75)
	Metadone = Metadone + 600
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- HEROIN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("Heroin")
AddEventHandler("Heroin", function()
	if AnimpostfxIsRunning("DrugsMichaelAliensFight") then
		AnimpostfxStop("DrugsMichaelAliensFight")
	end

	AnimpostfxPlay("DrugsMichaelAliensFight", 90000, false)
	SetEntityMaxHealth(PlayerPedId(), 200)
	SetPedMaxHealth(PlayerPedId(), 200)
	TriggerEvent("Health")

	Heroin = 900
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CRACK
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("Crack")
AddEventHandler("Crack", function()
	if AnimpostfxIsRunning("HeistCelebPassBW") then
		AnimpostfxStop("HeistCelebPassBW")
	end

	AnimpostfxPlay("HeistCelebPassBW", 90000, false)
	TriggerEvent("Hunger", 180000)
	TriggerEvent("Thirst", 180000)
	Crack = 900
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- JOINT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("Joint")
AddEventHandler("Joint", function()
	if AnimpostfxIsRunning("DeathFailMPIn") then
		AnimpostfxStop("DeathFailMPIn")
	end

	AnimpostfxPlay("DeathFailMPIn", 0, true)
	Joint = Joint + 15
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- OXYCONTIN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("Oxycontin")
AddEventHandler("Oxycontin", function()
	if AnimpostfxIsRunning("DrugsMichaelAliensFight") then
		AnimpostfxStop("DrugsMichaelAliensFight")
	end

	AnimpostfxPlay("DrugsMichaelAliensFight", 0, true)
	Oxycontin = 30
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- COCAINE HIGH
-----------------------------------------------------------------------------------------------------------------------------------------
local CocaineScreenEffects = {
	"DrugsTrevorClownsFight",
	"DrugsMichaelAliensFight",
	"HeistCelebPassBW",
	"Dont_tazeme_bro",
	"MinigameTransitionIn",
}

local function SpawnCocaineClones()
	local Ped = PlayerPedId()
	local Model = GetEntityModel(Ped)

	RequestModel(Model)
	local timeout = 0
	while not HasModelLoaded(Model) and timeout < 30 do
		Wait(100)
		timeout = timeout + 1
	end

	if not HasModelLoaded(Model) then return end

	local Coords = GetEntityCoords(Ped)
	local Heading = GetEntityHeading(Ped)

	for i = 1, 10 do
		local angle = math.random(0, 359) + 0.0
		local dist = math.random(5, 18) + 0.0
		local rad = math.rad(angle)
		local offsetX = math.cos(rad) * dist
		local offsetY = math.sin(rad) * dist

		local Clone = CreatePed(26, Model, Coords["x"] + offsetX, Coords["y"] + offsetY, Coords["z"], Heading + math.random(-180, 180) + 0.0, false, false)
		if DoesEntityExist(Clone) then
			ClonePedToTarget(Ped, Clone)
			SetEntityVisible(Clone, true, false)
			SetPedCanRagdoll(Clone, false)
			SetEntityInvincible(Clone, true)
			SetBlockingOfNonTemporaryEvents(Clone, true)
			SetPedFleeAttributes(Clone, 0, false)
			SetPedCombatAttributes(Clone, 17, false)
			table.insert(CocaineHighClones, Clone)
		end

		Wait(80)
	end

	SetModelAsNoLongerNeeded(Model)
end

local function UpdateCocaineClonesChase()
	CreateThread(function()
		while CocaineHigh > 0 do
			local Ped = PlayerPedId()
			local Coords = GetEntityCoords(Ped)

			for _, Clone in pairs(CocaineHighClones) do
				if DoesEntityExist(Clone) then
					local CloneCoords = GetEntityCoords(Clone)
					local Dist = #(Coords - CloneCoords)

					if Dist > 2.5 then
						TaskGoStraightToCoord(Clone, Coords["x"], Coords["y"], Coords["z"], 1.5, -1, GetEntityHeading(Ped), 0.5)
					else
						TaskSmartFleePed(Clone, Ped, 6.0, 2000, false, false)
					end
				end
			end

			Wait(800)
		end
	end)
end

local function RemoveCocaineClones()
	for _, Clone in pairs(CocaineHighClones) do
		if DoesEntityExist(Clone) then
			DeleteEntity(Clone)
		end
	end
	CocaineHighClones = {}
end

local function StopAllCocaineEffects()
	for _, fx in pairs(CocaineScreenEffects) do
		if AnimpostfxIsRunning(fx) then
			AnimpostfxStop(fx)
		end
		if GetScreenEffectIsActive(fx) then
			StopScreenEffect(fx)
		end
	end
end

RegisterNetEvent("CocaineHigh")
AddEventHandler("CocaineHigh", function()
	StopAllCocaineEffects()

	AnimpostfxPlay("DrugsTrevorClownsFight", 0, true)
	AnimpostfxPlay("DrugsMichaelAliensFight", 0, true)
	AnimpostfxPlay("Dont_tazeme_bro", 0, true)

	CocaineHigh = CocaineHigh + 45

	CreateThread(function()
		SpawnCocaineClones()
		UpdateCocaineClonesChase()
	end)

	CreateThread(function()
		while CocaineHigh > 0 do
			local intensity = math.random(10, 45) * 0.01
			local shakeType = (math.random(1, 3) == 1) and "LARGE_EXPLOSION_SHAKE" or "DRUNK_SHAKE"
			ShakeGameplayCam(shakeType, intensity)
			Wait(math.random(400, 1800))
		end
		StopGameplayCamShaking(true)
	end)

	CreateThread(function()
		local flashEffects = { "HeistCelebPassBW", "MinigameTransitionIn" }
		while CocaineHigh > 0 do
			Wait(math.random(6000, 14000))
			if CocaineHigh > 0 then
				local fx = flashEffects[math.random(1, #flashEffects)]
				AnimpostfxPlay(fx, math.random(800, 2500), false)
			end
		end
	end)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- Drogas de colete
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("setMeth")
AddEventHandler("setMeth",function()
    Meth = Meth + 30

    local ped = PlayerPedId()
    local currentArmour = GetPedArmour(ped)
    local newArmour = currentArmour + 30

    if newArmour > 100 then
        newArmour = 100 
    end

    SetPedArmour(ped, newArmour)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADMETH
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		if Meth > 0 then
			Meth = Meth - 1

			if Meth <= 0 or GetEntityHealth(PlayerPedId()) <= 100 then
				Meth = 0
			end
		end

		Wait(1000)
	end
end)


-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADMETH
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		local Pid = PlayerId()
		local Ped = PlayerPedId()

		if Energetic > 0 and GetGameTimer() >= EnergeticTimer then
			Energetic = Energetic - 1
			RestorePlayerStamina(Pid, 1.0)
			EnergeticTimer = GetGameTimer() + 1000

			if Energetic <= 0 or GetEntityHealth(Ped) <= 101 then
				if AnimpostfxIsRunning("HeistTripSkipFade") then
					AnimpostfxStop("HeistTripSkipFade")
				end

				if AnimpostfxIsRunning("MinigameTransitionIn") then
					AnimpostfxStop("MinigameTransitionIn")
				end

				SetRunSprintMultiplierForPlayer(Pid, 1.0)
				EnergeticTimer = GetGameTimer()
				Energetic = 0
			end
		end

		if Drunk > 0 and GetGameTimer() >= DrunkTimer then
			Drunk = Drunk - 1
			DrunkTimer = GetGameTimer() + 1000

			if Drunk <= 0 or GetEntityHealth(Ped) <= 101 then
				if AnimpostfxIsRunning("DrugsDrivingOut") then
					AnimpostfxStop("DrugsDrivingOut")
				end

				if LocalPlayer["state"]["Walk"] then
					LocalPlayer["state"]:set("Walk", false, false)
				end

				DrunkTimer = GetGameTimer()
				Drunk = 0
			end
		end

		if Cocaine > 0 and GetGameTimer() >= CocaineTimer then
			Cocaine = Cocaine - 1
			CocaineTimer = GetGameTimer() + 1000

			if Cocaine <= 0 or GetEntityHealth(Ped) <= 101 then
				if AnimpostfxIsRunning("MinigameTransitionIn") then
					AnimpostfxStop("MinigameTransitionIn")
				end

				CocaineTimer = GetGameTimer()
				Cocaine = 0
			end
		end

		if Methamphetamine > 0 and GetGameTimer() >= MethamphetamineTimer then
			Methamphetamine = Methamphetamine - 1
			MethamphetamineTimer = GetGameTimer() + 1000

			if Methamphetamine <= 0 or GetEntityHealth(Ped) <= 101 then
				if AnimpostfxIsRunning("Dont_tazeme_bro") then
					AnimpostfxStop("Dont_tazeme_bro")
				end

				MethamphetamineTimer = GetGameTimer()
				Methamphetamine = 0
			end
		end

		if Metadone > 0 and GetGameTimer() >= MetadoneTimer then
			Metadone = Metadone - 1
			MetadoneTimer = GetGameTimer() + 1000

			if Metadone <= 0 or GetEntityHealth(Ped) <= 101 then
				if AnimpostfxIsRunning("DeathFailMPDark") then
					AnimpostfxStop("DeathFailMPDark")
				end

				Metadone = 0
				MetadoneTimer = GetGameTimer()
			--	SetAiWeaponDamageModifier(0.5)
			--	SetAiMeleeWeaponDamageModifier(5.0)
			--	SetPlayerWeaponDamageModifier(Pid, 1.0)
			--	SetPlayerMeleeWeaponDamageModifier(Pid, 1.0)
				LocalPlayer["state"]:set("Megazord", false, false)
			end
		end

		if Heroin > 0 and GetGameTimer() >= HeroinTimer then
			Heroin = Heroin - 1
			HeroinTimer = GetGameTimer() + 1000

			if Heroin <= 0 or GetEntityHealth(Ped) <= 101 then
				if AnimpostfxIsRunning("DrugsMichaelAliensFight") then
					AnimpostfxStop("DrugsMichaelAliensFight")
				end

				HeroinTimer = GetGameTimer()
				SetEntityMaxHealth(Ped, 200)
				SetPedMaxHealth(Ped, 200)
				TriggerEvent("Health")
				Heroin = 0
			end
		end

		if Crack > 0 and GetGameTimer() >= CrackTimer then
			Crack = Crack - 1
			CrackTimer = GetGameTimer() + 1000

			if Crack <= 0 or GetEntityHealth(Ped) <= 101 then
				if AnimpostfxIsRunning("HeistCelebPassBW") then
					AnimpostfxStop("HeistCelebPassBW")
				end

				TriggerEvent("Hunger", 90000)
				TriggerEvent("Thirst", 90000)
				CrackTimer = GetGameTimer()
				Crack = 0
			end
		end

		if Joint > 0 and GetGameTimer() >= JointTimer then
			Joint = Joint - 1
			JointTimer = GetGameTimer() + 1000

			if Joint <= 0 or GetEntityHealth(Ped) <= 101 then
				if AnimpostfxIsRunning("DeathFailMPIn") then
					AnimpostfxStop("DeathFailMPIn")
				end

				if LocalPlayer["state"]["Walk"] then
					LocalPlayer["state"]:set("Walk", false, false)
				end

				SetRunSprintMultiplierForPlayer(Pid, 1.0)
				JointTimer = GetGameTimer()
				Joint = 0
			end
		end

		if Oxycontin > 0 and GetGameTimer() >= OxycontinTimer then
			Oxycontin = Oxycontin - 1
			OxycontinTimer = GetGameTimer() + 1000

			if Oxycontin <= 0 or GetEntityHealth(Ped) <= 101 then
				if AnimpostfxIsRunning("DrugsMichaelAliensFight") then
					AnimpostfxStop("DrugsMichaelAliensFight")
				end

				OxycontinTimer = GetGameTimer()
				Oxycontin = 0
			end
		end

		if CocaineHigh > 0 and GetGameTimer() >= CocaineHighTimer then
			CocaineHigh = CocaineHigh - 1
			CocaineHighTimer = GetGameTimer() + 1000

			if CocaineHigh <= 0 or GetEntityHealth(Ped) <= 101 then
				StopAllCocaineEffects()
				StopGameplayCamShaking(true)
				RemoveCocaineClones()
				CocaineHighTimer = GetGameTimer()
				CocaineHigh = 0
			end
		end

		Wait(1000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RECOILS
-----------------------------------------------------------------------------------------------------------------------------------------
-- local Recoils = {
-- 	["WEAPON_PISTOL"] = 0.50,
-- 	["WEAPON_PISTOL_MK2"] = 0.50,
-- 	["WEAPON_COMPACTRIFLE"] = 0.20,
-- 	["WEAPON_APPISTOL"] = 0.35,
-- 	["WEAPON_HEAVYPISTOL"] = 0.50,
-- 	["WEAPON_MACHINEPISTOL"] = 0.35,
-- 	["WEAPON_MICROSMG"] = 0.40,
-- 	["WEAPON_MINISMG"] = 0.35,
-- 	["WEAPON_SNSPISTOL"] = 0.50,
-- 	["WEAPON_SNSPISTOL_MK2"] = 0.50,
-- 	["WEAPON_VINTAGEPISTOL"] = 0.50,
-- 	["WEAPON_PISTOL50"] = 1.25,
-- 	["WEAPON_COMBATPISTOL"] = 0.25,
-- 	["WEAPON_PARAFAL"] = 0.30,
-- 	["WEAPON_VKFAL"] = 0.30,
-- 	["WEAPON_FNFAL"] = 0.30,
-- 	["WEAPON_COLTXM177"] = 0.20,
-- 	["WEAPON_CARBINERIFLE"] = 0.20,
-- 	["WEAPON_CARBINERIFLE_MK2"] = 0.20,
-- 	["WEAPON_ADVANCEDRIFLE"] = 0.20,
-- 	["WEAPON_BULLPUPRIFLE"] = 0.20,
-- 	["WEAPON_BULLPUPRIFLE_MK2"] = 0.20,
-- 	["WEAPON_SPECIALCARBINE"] = 0.20,
-- 	["WEAPON_SPECIALCARBINE_MK2"] = 0.20,
-- 	["WEAPON_PUMPSHOTGUN"] = 1.50,
-- 	["WEAPON_PUMPSHOTGUN_MK2"] = 1.75,
-- 	["WEAPON_MUSKET"] = 2.25,
-- 	["WEAPON_SAUER"] = 2.25,
-- 	["WEAPON_SAWNOFFSHOTGUN"] = 1.50,
-- 	["WEAPON_SMG"] = 0.35,
-- 	["WEAPON_SMG_MK2"] = 0.35,
-- 	["WEAPON_TACTICALRIFLE"] = 0.20,
-- 	["WEAPON_HEAVYRIFLE"] = 0.20,
-- 	["WEAPON_ASSAULTRIFLE"] = 0.20,
-- 	["WEAPON_ASSAULTRIFLE_MK2"] = 0.25,
-- 	["WEAPON_ASSAULTSMG"] = 0.20,
-- 	["WEAPON_GUSENBERG"] = 0.20,
-- 	["WEAPON_SPECIALCARBINE_MK2_2"] = 0.20,
-- }
-----------------------------------------------------------------------------------------------------------------------------------------
-- WEAPON
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Weapon", function(Value)
	Weapon = Value
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CEVENTGUNSHOT
-----------------------------------------------------------------------------------------------------------------------------------------
-- AddEventHandler("CEventGunShot", function(_, OtherPeds)
-- 	if PlayerPedId() == OtherPeds and not IsPedInAnyHeli(OtherPeds) and Weapon ~= "" and Recoils[Weapon] then
-- 		local Recoil = Recoils[Weapon]
-- 		local Camera = GetGameplayCamRelativePitch()

-- 		if Crack > 0 then
-- 			Recoil = Recoil / 2
-- 		end

-- 		SetGameplayCamRelativePitch(Camera + Recoil, 1.0)

-- 		ShakeGameplayCam("JOLT_SHAKE", 0.075)
-- 	end
-- end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:DRUGSBLIPS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:DrugsBlips")
AddEventHandler("inventory:DrugsBlips", function(Coords)
	local Blip = AddBlipForCoord(Coords["x"], Coords["y"], Coords["z"])
	SetBlipSprite(Blip, 126)
	SetBlipDisplay(Blip, 4)
	SetBlipHighDetail(Blip, true)
	SetBlipAsShortRange(Blip, true)
	SetBlipColour(Blip, 5)
	SetBlipScale(Blip, 1.0)
	SetBlipFlashes(Blip, true)
	BeginTextCommandSetBlipName("STRING")
	AddTextComponentString("Traficante Procurado")
	EndTextCommandSetBlipName(Blip)

	SetTimeout(10000, function()
		if DoesBlipExist(Blip) then
			RemoveBlip(Blip)
		end
	end)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SEDATIVO
-----------------------------------------------------------------------------------------------------------------------------------------
local SedativeActive = false

RegisterNetEvent("inventory:Sedativo")
AddEventHandler("inventory:Sedativo", function()
	if SedativeActive then return end
	SedativeActive = true

    local Nocauteado = false
	local ped = PlayerPedId()

    vRP._playAnim(false,{"anim@scripted@data_leak@fixf_fin_ig2_johnnyguns_wounded@","enter"},true)

    CreateThread(function()
		Wait(3000)
		Nocauteado = true
		vRP._stopAnim(true)
		vRP._playAnim(false, { "anim@heists@ornate_bank@hostages@hit", "hit_react_die_loop_ped_a" }, true)
    end)

	CreateThread(function()
		AnimpostfxPlay("DrugsDrivingIn", 0, true)
		Wait(1500)
		AnimpostfxPlay("DeathFailMPDark", 0, true)
		Wait(1500)
		AnimpostfxPlay("DeathFailMPIn", 0, true)
	end)

    CreateThread(function()
        while SedativeActive do
            Wait(10000)
            DoScreenFadeOut(2000)
            Wait(5000)
            DoScreenFadeIn(3000)
        end
    end)

	NetworkSetVoiceActive(false)
	TriggerServerEvent("pma-voice:toggleMute", true)

	CreateThread(function()
		while SedativeActive do
			local ped2 = PlayerPedId()

			if GetEntityHealth(ped2) <= 101 then
				TriggerEvent("inventory:SedativoEnd")
			end

			if not LocalPlayer["state"]["Rope"] then
				DisableAllControlActions(0)
				DisableAllControlActions(1)
				DisableAllControlActions(2)

				if Nocauteado and not IsEntityPlayingAnim(ped2, "anim@heists@ornate_bank@hostages@hit", "hit_react_die_loop_ped_a", 3) then
					vRP._playAnim(false, { "anim@heists@ornate_bank@hostages@hit", "hit_react_die_loop_ped_a" }, true)
				end
			end

			Wait(0)
		end
	end)
end)

RegisterNetEvent("inventory:SedativoEnd")
AddEventHandler("inventory:SedativoEnd", function()
	if not SedativeActive then return end
	SedativeActive = false

	local ped = PlayerPedId()

	AnimpostfxStop("DrugsDrivingIn")
	AnimpostfxStop("DeathFailMPDark")
	AnimpostfxStop("DeathFailMPIn")
	DoScreenFadeIn(3000)

	NetworkSetVoiceActive(true)
	TriggerServerEvent("pma-voice:toggleMute", false)
    vRP._stopAnim(true)
    ClearPedTasks(ped)
end)
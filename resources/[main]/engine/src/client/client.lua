local FUEL_CAN_WEAPON = 883325847
local NOZZLE_MODEL = "prop_cs_fuel_nozle"
local CAN_ANIM_DICT = "weapons@misc@jerrycan@"
local CAN_ANIM_NAME = "fire"

local VEH = {}
local NearPump = nil
local virtualPump = false
local nozzleEntity = nil
local ObjectRope = nil

local nozzleInHand = false
local nozzleOnVehicle = false
local inUse = false
local canInHand = false

local boneMark = nil
local vehicleMark = nil

local refueling = false
local sessionFuelStart = 0.0
local currentCost = 0.0
local nuiVisible = false
local pumpMenuOpen = false

local VehFuels = {}
local CurrentVehicle = {}
local PumpTargetModels = {}

local FUEL_USE_MULTIPLIER = 0.9

local function isFuelCanEquipped()
	return GetSelectedPedWeapon(PlayerPedId()) == FUEL_CAN_WEAPON
end

local function floor(num)
	local mult = 10 ^ 1
	return math.floor(num * mult + 0.5) / mult
end

local setFuelVehicle = function(vehicle, fuel)
	SetVehicleFuelLevel(vehicle, floor(fuel))
end

local saveFuelVehicle = function(Plate, Fuel)
	VehFuels[Plate] = floor(Fuel)
	TriggerServerEvent("engine:tryFuel", Plate, floor(Fuel))
end

local function isValidVehicle(ent)
	if ent == nil or ent == 0 then
		return false
	end
	return DoesEntityExist(ent) and IsEntityAVehicle(ent)
end

local function normalizePlate(plate)
	if type(plate) ~= "string" then
		return ""
	end
	return (plate:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function isElectricVehicle(veh)
	if not isValidVehicle(veh) then
		return true
	end
	local key = string.lower(GetDisplayNameFromVehicleModel(GetEntityModel(veh)))
	return Config.VehicleEletrical[key] == true
end

local function isAircraft(veh)
	if not isValidVehicle(veh) then return false end
	local class = GetVehicleClass(veh)
	return class == 15 or class == 16
end

local function getAircraftTankInfo(veh)
	local bonePriority = { "petroltank", "exhaust", "engine", "chassis_dummy", "chassis" }
	for _, boneName in ipairs(bonePriority) do
		local idx = GetEntityBoneIndexByName(veh, boneName)
		if idx ~= -1 then
			return boneName, GetWorldPositionOfEntityBone(veh, idx)
		end
	end
	-- fallback: centro do veículo
	return "chassis", GetEntityCoords(veh)
end

local function getTankBoneWorldPos(veh, boneKey)
	if not isValidVehicle(veh) or not boneKey then
		return nil
	end
	if boneKey == "petroltank" then
		local idx = GetEntityBoneIndexByName(veh, "petroltank")
		if idx ~= -1 then
			return GetWorldPositionOfEntityBone(veh, idx)
		end
		local wIdx = GetEntityBoneIndexByName(veh, "wheel_lr")
		if wIdx ~= -1 then
			return GetWorldPositionOfEntityBone(veh, wIdx)
		end
		return GetEntityCoords(veh)
	elseif boneKey == "exhaust" or boneKey == "engine" or boneKey == "chassis_dummy" or boneKey == "chassis" then
		local idx = GetEntityBoneIndexByName(veh, boneKey)
		if idx ~= -1 then
			return GetWorldPositionOfEntityBone(veh, idx)
		end
		return GetEntityCoords(veh)
	elseif boneKey == "wheel_lr" then
		local idx = GetEntityBoneIndexByName(veh, "wheel_lr")
		if idx ~= -1 then
			return GetWorldPositionOfEntityBone(veh, idx)
		end
		return GetEntityCoords(veh)
	end
	local idx = GetEntityBoneIndexByName(veh, "wheel_rr")
	if idx ~= -1 then
		return GetWorldPositionOfEntityBone(veh, idx)
	end
	return GetEntityCoords(veh)
end

local function ThreadVehicle(vehicle)
	CreateThread(function()
		while CurrentVehicle.Archetype do
			local sleep = 3000
			local plate = CurrentVehicle.Plate
			local arche = string.lower(CurrentVehicle.Archetype or "")
			if
				not Entity(vehicle).state.inAbandoned
				and not Entity(vehicle).state.inDrift
				and plate
				and VehFuels[plate] ~= nil
				and not Config.VehicleEletrical[arche]
			then
				if GetVehicleFuelLevel(vehicle) >= 1.0 then
					local speed = GetEntitySpeed(vehicle) * 3.6
					if speed >= 1.0 then
						local vehClass = GetVehicleClass(vehicle)
						VehFuels[plate] = (VehFuels[plate] - (VehFuels[floor(GetVehicleCurrentRpm(vehicle))] or 1.0) * (Config.Classes[vehClass] or 1.0) * FUEL_USE_MULTIPLIER / 10)
                        setFuelVehicle(vehicle, VehFuels[plate])
					end
				else
					SetVehicleEngineOn(vehicle, false, true, true)
					sleep = 1
				end
			end
			Wait(sleep)
		end
	end)
end

AddEventHandler("baseevents:vehicle", function(vehicle, vehicleSeat, model, entering)
	if entering and vehicleSeat == -1 and not CurrentVehicle.Plate and isValidVehicle(vehicle) then
		local vehPlate = normalizePlate(GetVehicleNumberPlateText(vehicle))
		local CurrentFuelLevel = API.VehicleFuel(vehPlate) or 50.0
        saveFuelVehicle(vehPlate, CurrentFuelLevel)
		CurrentVehicle.Archetype = GetEntityArchetypeName(vehicle)
        CurrentVehicle.Plate = vehPlate
		setFuelVehicle(vehicle, VehFuels[vehPlate])        
		ThreadVehicle(vehicle)
	elseif not entering and CurrentVehicle.Plate then
        saveFuelVehicle(CurrentVehicle.Plate, VehFuels[CurrentVehicle.Plate] or 50.0)
		CurrentVehicle.Archetype = nil
		CurrentVehicle.Plate = nil
	end
end)

local function nuiUpdateFuel(percent, totalPrice)
	SendNUIMessage({ action = "ui:percentage", data = percent })
	SendNUIMessage({ action = "ui:totalPrice", data = totalPrice })
end

local function closeFuelUi()
	if not nuiVisible then
		if pumpMenuOpen then
			ClosePumpMenu()
		else
			SetNuiFocus(false, false)
		end
		return
	end
	nuiVisible = false
	SendNUIMessage({ action = "ui:visibility", data = false })
	SetNuiFocus(false, false)
end

local function openFuelUi()
	if nuiVisible then
		return
	end
	ClosePumpMenu()
	nuiVisible = true
	SendNUIMessage({ action = "ui:visibility", data = true })
	SendNUIMessage({
		action = "ui:set.nui",
		data = {
			description = "Posto de Gasolina",
			pricePerLitro = Config.valorPorLitro,
			nozzleOnVehicle = nozzleOnVehicle,
		},
	})
	local veh = VEH.vehicle
	local pct = 0
	if isValidVehicle(veh) then
		pct = math.floor(math.min(100.0, math.max(0.0, GetVehicleFuelLevel(veh))))
	end
	SendNUIMessage({ action = "ui:percentage", data = pct })
	SendNUIMessage({ action = "ui:totalPrice", data = 0 })
	SetNuiFocus(true, true)
end

local function buildPumpMenuPayload()
	local guardar = nozzleInHand or nozzleOnVehicle or inUse
	return {
		open = true,
		precoCan = Config.PrecoPetrolCan or 0,
		precoAmmo = Config.PrecoPetrolCanAmmo or 0,
		precoKit = (Config.PrecoPetrolCan or 0) + (Config.PrecoPetrolCanAmmo or 0),
		qtdAmmo = Config.QtdPetrolCanAmmo or 0,
		primaryMode = guardar and "guardar" or "abastecer",
		canDiscard = isFuelCanEquipped(),
	}
end

local function syncPumpMenuNui()
	if not pumpMenuOpen then
		return
	end
	SendNUIMessage({ action = "ui:pumpMenu", data = buildPumpMenuPayload() })
end

function ClosePumpMenu()
	if not pumpMenuOpen then
		return
	end
	pumpMenuOpen = false
	SendNUIMessage({ action = "ui:pumpMenu", data = { open = false } })
	SetNuiFocus(false, false)
end

local function findNearestPumpEntity(maxDist)
	local ped = PlayerPedId()
	local pedCoords = GetEntityCoords(ped)
	local closest, closestDist = nil, maxDist or 5.0
	for _, obj in ipairs(GetGamePool("CObject")) do
		local model = GetEntityModel(obj)
		for _, pumpModel in ipairs(PumpTargetModels) do
			if model == pumpModel then
				local d = #(GetEntityCoords(obj) - pedCoords)
				if d < closestDist then
					closestDist = d
					closest = obj
				end
			end
		end
	end
	return closest
end

local function openPumpMenuFromTarget(selected)
	if not SetTargetPump(selected) then
		local nearest = findNearestPumpEntity(15.0)
		if nearest then
			NearPump = nearest
		else
			TriggerEvent("Notify", "negado", "Não foi possível identificar a bomba. Olhe novamente para o posto.")
			return
		end
	end
	local ped = PlayerPedId()
	if IsPedInAnyVehicle(ped) then
		TriggerEvent("Notify", "negado", "Saia do veículo.")
		return
	end
	pumpMenuOpen = true
	SendNUIMessage({ action = "ui:pumpMenu", data = buildPumpMenuPayload() })
	SetNuiFocus(true, true)
end

local function pumpEquipOrStoreFromMenu()
	if not virtualPump and (not NearPump or not DoesEntityExist(NearPump)) then
		TriggerEvent("Notify", "negado", "Aproxime-se da bomba.")
		return
	end

	local ped = PlayerPedId()
	if IsPedInAnyVehicle(ped) then
		TriggerEvent("Notify", "negado", "Saia do veículo para abastecer.")
		return
	end

	if nozzleInHand or nozzleOnVehicle or inUse then
		CleanupNozzleAndRope()
		return
	end
	
    if EnsureNozzle() then
        AttachNozzleToHand()
        nozzleInHand = true
        inUse = true
        disableControls()
        SpawnRopeToPump()
    end
end

local function discardFuelCanInHands()
	local ped = PlayerPedId()
	if not isFuelCanEquipped() then
		TriggerEvent("Notify", "negado", "Você precisa estar com o galão na mão.")
		return
	end
	RemoveWeaponFromPed(ped, FUEL_CAN_WEAPON)
	SetPedAmmo(ped, FUEL_CAN_WEAPON, 0)
	SetCurrentPedWeapon(ped, "WEAPON_UNARMED", true)
	canInHand = false
	TriggerEvent("Notify", "sucesso", "Galão descartado.")
end

local function finalizePumpFuelSession(vehicle, plateNorm, fuelBefore)
	ClearPedTasks(PlayerPedId())
	local level = isValidVehicle(vehicle) and GetVehicleFuelLevel(vehicle) or fuelBefore
	local cost = math.floor(currentCost + 0.5)
	currentCost = 0.0
	refueling = false

	if cost > 0 then
		local ok = API.PaymentFuel(cost, plateNorm, level)
		if not ok then
			setFuelVehicle(vehicle, fuelBefore)
			
			if plateNorm ~= "" then
				VehFuels[plateNorm] = fuelBefore
			end
			TriggerEvent("Notify", "negado", "Dinheiro insuficiente.")
		else
			if plateNorm ~= "" then
				saveFuelVehicle(plateNorm, level)
			end
		end
	else
		if plateNorm ~= "" and isValidVehicle(vehicle) then
			saveFuelVehicle(plateNorm, level)
		end
	end

	closeFuelUi()
end

local function startPumpFuelLoop()
	CreateThread(function()
		local vehicle = VEH.vehicle
		if not isValidVehicle(vehicle) or (not virtualPump and not NearPump) then
			refueling = false
			closeFuelUi()
			return
		end

        local money = API.GetMoney()

		while refueling do
			if not isValidVehicle(vehicle) or not nozzleOnVehicle or (not virtualPump and (not NearPump or GetEntityHealth(NearPump) <= 0)) then
				break
			end

			local oldFuel = GetVehicleFuelLevel(vehicle)
			local fuelToAdd = Config.valorPorLitro / 40.0
			local extraCost = fuelToAdd / 0.8
			local newFuel = oldFuel + fuelToAdd

			if newFuel >= 100.0 then
				newFuel = 100.0
				refueling = false
			end

			currentCost = currentCost + extraCost
			if currentCost >= money then
				TriggerEvent("Notify", "negado", "Dinheiro insuficiente.")
				refueling = false
				break
			end

			setFuelVehicle(vehicle, newFuel)
			nuiUpdateFuel(math.floor(newFuel), currentCost)

			Wait(5)
		end

		vehicle = VEH.vehicle
		if isValidVehicle(vehicle) then
			finalizePumpFuelSession(vehicle, normalizePlate(GetVehicleNumberPlateText(vehicle)), sessionFuelStart)
		else
			currentCost = 0.0
			closeFuelUi()
		end
	end)
end

function CleanupNozzleAndRope()
	ClosePumpMenu()
	closeFuelUi()
	RopeUnloadTextures()
	if ObjectRope then
		DeleteRope(ObjectRope)
	end
	ObjectRope = nil

	if nozzleEntity and DoesEntityExist(nozzleEntity) then
		DeleteEntity(nozzleEntity)
	end
	nozzleEntity = nil

	nozzleInHand = false
	nozzleOnVehicle = false
	inUse = false

	boneMark = nil
	vehicleMark = nil
	refueling = false
	currentCost = 0.0
	virtualPump = false
	ClearPedTasks(PlayerPedId())
end

function EnsureNozzle()
	if nozzleEntity and DoesEntityExist(nozzleEntity) then
		return true
	end
	local model = NOZZLE_MODEL
	if not HasModelLoaded(model) then
		RequestModel(model)
		local t = GetGameTimer() + 5000
		while not HasModelLoaded(model) and t > GetGameTimer() do
			Wait(10)
		end
		if not HasModelLoaded(model) then
			return false
		end
	end
	local ped = PlayerPedId()
	local c = GetEntityCoords(ped)
	nozzleEntity = CreateObject(model, c.x, c.y, c.z, false, false, false)
	if not nozzleEntity or nozzleEntity == 0 then
		return false
	end
	SetEntityAsMissionEntity(nozzleEntity, true, true)
	return true
end

function AttachNozzleToHand()
	if not EnsureNozzle() then
		return
	end
	local ped = PlayerPedId()
	AttachEntityToEntity(nozzleEntity, ped, GetPedBoneIndex(ped, 60309), 0.055, 0.05, 0.0, -50.0, -90.0, -50.0, 1, 1, 0, 1, 0, 1)
	nozzleOnVehicle = false
end

local function attachNozzleToVehicle(veh, bone)
	if not EnsureNozzle() then
		return
	end
	if not DoesEntityExist(veh) then
		return
	end
	if isAircraft(veh) then
		local fallbacks = { bone, "petroltank", "exhaust", "engine", "chassis_dummy", "chassis" }
		local boneIdx = -1
		for _, b in ipairs(fallbacks) do
			boneIdx = GetEntityBoneIndexByName(veh, b)
			if boneIdx ~= -1 then break end
		end
		if boneIdx == -1 then boneIdx = 0 end
		AttachEntityToEntity(nozzleEntity, veh, boneIdx, 0.0, 0.15, 0.25, -100.0, 0.0, 180.0, 1, 1, 0, 1, 0, 1)
	elseif bone == "wheel_lr" then
		if GetVehicleClass(veh) ~= 8 then
			AttachEntityToEntity(nozzleEntity, veh, GetEntityBoneIndexByName(veh, "brakelight_l"), -0.2, 0.3, 0.2, -50.0, 0.0, -90.0, 1, 1, 0, 1, 0, 1)
		else
			AttachEntityToEntity(nozzleEntity, veh, GetEntityBoneIndexByName(veh, "suspension_lr"), 0.2, 0.3, 0.2, -50.0, 0.0, 90.0, 1, 1, 0, 1, 0, 1)
		end
	elseif bone == "petroltank" then
		AttachEntityToEntity(nozzleEntity, veh, GetEntityBoneIndexByName(veh, bone), 0.0, 0.15, 0.25, -100.0, 0.0, 180.0, 1, 1, 0, 1, 0, 1)
	else
		AttachEntityToEntity(nozzleEntity, veh, GetEntityBoneIndexByName(veh, "brakelight_r"), 0.2, 0.3, 0.2, -50.0, 0.0, 90.0, 1, 1, 0, 1, 0, 1)
	end
	nozzleOnVehicle = true
end

function SpawnRopeToPump()
	if not NearPump or not nozzleEntity or not DoesEntityExist(nozzleEntity) then
		return
	end
	if ObjectRope then
		DeleteRope(ObjectRope)
		ObjectRope = nil
	end
    RopeLoadTextures()
    local t = GetGameTimer() + 3000
	while not RopeAreTexturesLoaded() and t > GetGameTimer() do
		Wait(10)
	end
    if not RopeAreTexturesLoaded() then
        return
    end
	local ped = PlayerPedId()
	local pedPos = GetEntityCoords(ped, false)
	local propPos = GetEntityCoords(NearPump)
	ObjectRope = AddRope(pedPos.x, pedPos.y, pedPos.z, 0.0, 0.0, 0.0, 3.0, 1, 6.0, 6.0, 10, false, false, false, 1.0, true, 0)
	local coords = GetOffsetFromEntityInWorldCoords(nozzleEntity, 0.0, -0.02, -0.175)
	AttachEntitiesToRope(ObjectRope, nozzleEntity, NearPump, coords.x, coords.y, coords.z, propPos.x, propPos.y, propPos.z + 1.2, 4.0, false, false, "", "")
end

function SetTargetPump(selected)
	local entity = selected
	if type(selected) == "table" then
		entity = selected[1]
	end

	if entity and entity ~= 0 and DoesEntityExist(entity) then
		NearPump = entity
	end

	return NearPump and DoesEntityExist(NearPump)
end

local function registerPumpTarget()
	if GetResourceState("target") ~= "started" then
		return
	end

	PumpTargetModels = {}
	for _, model in pairs(Config.PumpModels) do
		PumpTargetModels[#PumpTargetModels + 1] = tonumber(model)
	end

	exports["target"]:AddTargetModel(PumpTargetModels, {
		options = {
			{
				event = "engine:OpenPumpMenu",
				label = "Posto de gasolina",
				tunnel = "client",
			},
		},
		Distance = 1.25,
	})

	for i, v in ipairs(Config.extrablips) do
		exports["target"]:AddCircleZone("engineExtraPump_" .. i, v.coords, 3.0, {
			name = "engineExtraPump_" .. i,
			heading = 0.0,
		}, {
			Distance = 3.0,
			options = {
				{
					event = "engine:OpenVirtualPump",
					label = "Posto de gasolina",
					tunnel = "client",
				},
			},
		})
	end
end

Citizen.CreateThread(function()
	Wait(1000)
    SendNUIMessage({ action = "ui:color", data = {0, 229, 255} })
	registerPumpTarget()
end)

local function DrawText3Ds(x, y, z, text)
	local onScreen, _x, _y = World3dToScreen2d(x, y, z)
	if not onScreen then
		return
	end
	SetTextFont(0)
	SetTextScale(0.38, 0.38)
	SetTextColour(255, 255, 255, 255)
	SetTextEntry("STRING")
	SetTextCentre(1)
	AddTextComponentString(text)
	DrawText(_x, _y)
	local factor = (string.len(text)) / 400
	DrawRect(_x, _y + 0.0125, 0.01 + factor, 0.03, 255, 255, 255, 0)
end

RegisterNUICallback("Start", function(_, cb)
	if not nozzleOnVehicle or not VEH.vehicle or not isValidVehicle(VEH.vehicle) or (not virtualPump and not NearPump) then
		cb({ success = false })
		return
	end
	if refueling then
		cb({ success = true })
		return
	end
	sessionFuelStart = GetVehicleFuelLevel(VEH.vehicle)
	currentCost = 0.0
	nuiUpdateFuel(math.floor(sessionFuelStart), 0)
	refueling = true
	startPumpFuelLoop()
	cb({ success = true })
end)

RegisterNUICallback("Cancel", function(_, cb)
	if refueling then
		refueling = false
	elseif pumpMenuOpen then
		ClosePumpMenu()
	elseif nuiVisible then
		closeFuelUi()
	end
	cb({ success = true })
end)

RegisterNUICallback("removeFocus", function(_, cb)
	if pumpMenuOpen then
		ClosePumpMenu()
	else
		SetNuiFocus(false, false)
	end
	cb({ success = true })
end)

RegisterNUICallback("PumpMenuClose", function(_, cb)
	ClosePumpMenu()
	cb({ ok = true })
end)

RegisterNUICallback("PumpMenuRefuel", function(_, cb)
	ClosePumpMenu()
	pumpEquipOrStoreFromMenu()
	cb({ ok = true })
end)

RegisterNUICallback("CloseGalaoUi", function(_, cb)
	nuiVisible = false
	SendNUIMessage({ action = "ui:visibility", data = false })
	cb({ ok = true })
end)

RegisterNUICallback("RemoveNozzle", function(_, cb)
	if refueling then
		refueling = false
	end
	closeFuelUi()
	if nozzleOnVehicle then
		AttachNozzleToHand()
		if NearPump and inUse then
			SpawnRopeToPump()
		end
		boneMark = nil
		vehicleMark = nil
		nozzleInHand = true
		nozzleOnVehicle = false
		disableControls()
	end
	cb({ ok = true })
end)

local function pumpMenuBuyOnCooldown()
	return GetResourceState("cerberus") == "started"
		and exports["cerberus"]:SetCooldown("engine:pumpBuy", 3000)
end

RegisterNUICallback("PumpMenuBuyPetrolCan", function(_, cb)
	if pumpMenuBuyOnCooldown() then
		cb({ ok = false })
		return
	end
	local resp = API.PurchasePetrolCan()
	syncPumpMenuNui()
	cb({ ok = resp == true })
end)

RegisterNUICallback("PumpMenuBuyPetrolCanAmmo", function(_, cb)
	if pumpMenuBuyOnCooldown() then
		cb({ ok = false })
		return
	end
	local resp = API.PurchasePetrolCanAmmo()
	syncPumpMenuNui()
	cb({ ok = resp == true })
end)

RegisterNUICallback("PumpMenuBuyPetrolCanKit", function(_, cb)
	if pumpMenuBuyOnCooldown() then
		cb({ ok = false })
		return
	end
	local resp = API.PurchasePetrolCanKit()
	syncPumpMenuNui()
	cb({ ok = resp == true })
end)

RegisterNUICallback("PumpMenuDiscard", function(_, cb)
	discardFuelCanInHands()
	syncPumpMenuNui()
	cb({ ok = true })
end)

function disableControls()
    CreateThread(function()
        while nozzleInHand do
            local ped = GetPlayerPed(-1)
            DisableControlAction(ped, 24, true) -- Attack
            DisableControlAction(ped, 25, true) -- Aim (combos de melee)
            DisableControlAction(ped, 140, true) -- Melee light
            DisableControlAction(ped, 141, true) -- Melee heavy
            DisableControlAction(ped, 142, true) -- Melee alt
            DisableControlAction(ped, 143, true) -- Melee block
            DisableControlAction(ped, 257, true) -- Attack 2
            DisableControlAction(ped, 263, true) -- Melee 1
            DisableControlAction(ped, 264, true) -- Melee 2
            Wait(1)
        end
    end)
end

local function ensureCanAnimDict()
	if HasAnimDictLoaded(CAN_ANIM_DICT) then
		return
	end
	RequestAnimDict(CAN_ANIM_DICT)
	local t = GetGameTimer() + 5000
	while not HasAnimDictLoaded(CAN_ANIM_DICT) and t > GetGameTimer() do
		Wait(10)
	end
end

local function refuelWithCan()
	local ped = PlayerPedId()
	local vehicle = VEH.vehicle
	if not isValidVehicle(vehicle) then
		return
	end
	local plateNorm = normalizePlate(GetVehicleNumberPlateText(vehicle))
	TaskTurnPedToFaceCoord(ped, VEH.locBone.x, VEH.locBone.y, VEH.locBone.z, 1000)
	ensureCanAnimDict()
	TaskPlayAnim(ped, CAN_ANIM_DICT, CAN_ANIM_NAME, 2.0, 8.0, -1, 50, 0, 0, 0, 0)

	if not nuiVisible then
		nuiVisible = true
		SendNUIMessage({ action = "ui:visibility", data = true })
		SendNUIMessage({
			action = "ui:set.nui",
			data = {
				description = "Galão de Gasolina",
				pricePerLitro = 0,
				galao = true,
			},
		})
		local pct = math.floor(math.min(100.0, math.max(0.0, GetVehicleFuelLevel(vehicle))))
		local galaoStart = math.floor(GetAmmoInPedWeapon(ped, FUEL_CAN_WEAPON) / 4500 * 100)
		SendNUIMessage({ action = "ui:percentage", data = pct })
		SendNUIMessage({ action = "ui:galaoPercentage", data = galaoStart })
		SendNUIMessage({ action = "ui:totalPrice", data = 0 })
		SendNUIMessage({ action = "ui:running", data = true })
		SetNuiFocus(true, true)
	end

	local tickMs = 5
	local duracaoSeg = math.max(1.0, tonumber(Config.GalaoAbastecerSegundos) or 5.0)
	local ticksTotal = (duracaoSeg * 1000.0) / tickMs
	local fuelPorTick = 100.0 / ticksTotal

	while refueling do
		Wait(tickMs)
		local ammo = GetAmmoInPedWeapon(ped, FUEL_CAN_WEAPON)
		if parseInt(ammo / 4500 * 100, 1) <= 0 then
			refueling = false
			break
		end

		local oldFuel = GetVehicleFuelLevel(vehicle)
		local newFuel = oldFuel + fuelPorTick
		if newFuel > 100.0 then
			newFuel = 100.0
			refueling = false
		end

		SetPedAmmo(ped, FUEL_CAN_WEAPON, math.floor(ammo - fuelPorTick * 20))
		setFuelVehicle(vehicle, newFuel)

		local galaoNow = math.floor(GetAmmoInPedWeapon(ped, FUEL_CAN_WEAPON) / 4500 * 100)
		nuiUpdateFuel(math.floor(newFuel), 0)
		if nuiVisible then
			SendNUIMessage({ action = "ui:galaoPercentage", data = galaoNow })
		end

		if not IsEntityPlayingAnim(ped, CAN_ANIM_DICT, CAN_ANIM_NAME, 3) then
			TaskPlayAnim(ped, CAN_ANIM_DICT, CAN_ANIM_NAME, 2.0, 8.0, -1, 50, 0, 0, 0, 0)
		end

		local num = VEH.bone == "petroltank" and 0.5 or 0.0
		local x, y, z = VEH.locBone.x, VEH.locBone.y, VEH.locBone.z - num
		if not nuiVisible then
			DrawText3Ds(x, y, z + 1.0, "~b~[ G ]~w~ CANCELAR")
			DrawText3Ds(
				x,
				y,
				z + 0.85,
				"GALÃO: ~b~" .. galaoNow .. "%~w~    TANQUE: ~y~" .. math.floor(GetVehicleFuelLevel(vehicle)) .. "%"
			)
		end
		if IsControlJustReleased(0, 47) then
			refueling = false
			break
		end
	end

	closeFuelUi()
	ClearPedTasks(ped)
	if isValidVehicle(vehicle) and plateNorm ~= "" then
		saveFuelVehicle(plateNorm, GetVehicleFuelLevel(vehicle))
	end
end

CreateThread(function()
	while true do
		local waitMs = 1000
		local ped = PlayerPedId()
        
		if NearPump and nozzleEntity and inUse and DoesEntityExist(nozzleEntity) then
			waitMs = 200
			local pumpPos = GetEntityCoords(NearPump)
			local ref = nozzleOnVehicle and GetEntityCoords(ped) or GetEntityCoords(nozzleEntity)
			local maxDist = nozzleOnVehicle and 22.0 or 10.0
			if #(ref - pumpPos) >= maxDist then
				CleanupNozzleAndRope()
			end
		end

		if not refueling and NearPump then
			if not IsPedInAnyVehicle(ped) then
				if (nozzleInHand or nozzleOnVehicle) and VEH.vehicle and isValidVehicle(VEH.vehicle) then
					if nozzleOnVehicle then
						waitMs = 5
						SetVehicleEngineOn(VEH.vehicle, false, true, true)
					end
                    
					if not DoesEntityExist(GetPedInVehicleSeat(VEH.vehicle, -1)) then
						waitMs = 5
                        local pedCoords = GetEntityCoords(ped)
						local dist = #(VEH.locBone - pedCoords)
						local aircraftMode = isAircraft(VEH.vehicle)
						local interactDist = aircraftMode and (Config.AircraftRefuelDistance or 3.0) or 1.7
						local triggerDist = aircraftMode and 2.0 or 1.1

						if dist <= interactDist then
							local num = VEH.bone == "petroltank" and 0.5 or 0.0
							local x, y, z = VEH.locBone.x, VEH.locBone.y, VEH.locBone.z - num

							if not nozzleOnVehicle then
								DrawText3Ds(x, y, z + 1.0, "~b~[ E ]~w~ ENCAIXAR BOMBA")
							elseif VEH.bone == boneMark and vehicleMark == VEH.vehicle then
								if not nuiVisible then
									DrawText3Ds(x, y, z + 1.0, "~b~[ E ]~w~ RETIRAR BOMBA")
								end
							end

							if dist <= triggerDist and IsControlJustReleased(0, 38) then
								if not nozzleOnVehicle then
									boneMark = VEH.bone
									vehicleMark = VEH.vehicle
									attachNozzleToVehicle(VEH.vehicle, VEH.bone)
									nozzleInHand = false
									openFuelUi()
								else
									if VEH.bone == boneMark and vehicleMark == VEH.vehicle then
										if refueling then
											refueling = false
										else
											closeFuelUi()
										end
										AttachNozzleToHand()
										if NearPump and inUse then
											SpawnRopeToPump()
										end
										boneMark = nil
										vehicleMark = nil
										nozzleInHand = true
										nozzleOnVehicle = false
                                        disableControls()
									end
								end
							end
						elseif nozzleOnVehicle and nuiVisible then
							local d2 = #(VEH.locBone - pedCoords)
							local closeThreshold = aircraftMode and 4.5 or 2.5
							if d2 > closeThreshold then
								if refueling then
									refueling = false
								else
									closeFuelUi()
								end
							end
						end
					end
				end
			end
		end
		Wait(waitMs)
	end
end)

CreateThread(function()
	while true do
		local waitMs = 1000
		local ped = PlayerPedId()
		if GetSelectedPedWeapon(ped) == FUEL_CAN_WEAPON then
			canInHand = true
			if VEH.vehicle and VEH.locBone and isValidVehicle(VEH.vehicle) and not isElectricVehicle(VEH.vehicle) then
				local num = VEH.bone == "petroltank" and 0.5 or 0.0
				local x, y, z = VEH.locBone.x, VEH.locBone.y, VEH.locBone.z - num
				local distancia = #(vec3(x, y, z) - GetEntityCoords(ped))
				local canRefuelDist = isAircraft(VEH.vehicle) and (Config.AircraftRefuelDistance or 3.0) or 1.45
				if distancia <= canRefuelDist then
					waitMs = 5
					if not nuiVisible then
						DrawText3Ds(x, y, z + 1.0, "~b~[ E ]~w~ ABASTECER")
					end
					if IsControlJustPressed(1, 38) then
						if parseInt(GetAmmoInPedWeapon(ped, FUEL_CAN_WEAPON) / 4500 * 100, 1) > 0 then
							if GetVehicleFuelLevel(VEH.vehicle) < 100.0 then
								refueling = true
								refuelWithCan()
							else
								TriggerEvent("Notify", "negado", "Veículo está com o tanque cheio.")
							end
						else
							TriggerEvent("Notify", "negado", "Galão vazio.")
						end
					end
				end
			end
		else
            if canInHand then
				canInHand = false
			end
		end
		Wait(waitMs)
	end
end)

CreateThread(function()
	while true do
		local found = nil

		if nozzleOnVehicle and vehicleMark and boneMark and isValidVehicle(vehicleMark) then
			local pos = getTankBoneWorldPos(vehicleMark, boneMark)
			if pos then
				VEH = {
					vehicle = vehicleMark,
					bone = boneMark,
					locBone = pos,
					locVeh = GetEntityCoords(vehicleMark),
				}
			end
		elseif NearPump or canInHand or nozzleInHand then
            local ped = PlayerPedId()
            local pcoords = GetEntityCoords(ped)
			local veh = 0
			local closestVehDist = 7.0
			for _, v in ipairs(GetGamePool("CVehicle")) do
				if isValidVehicle(v) then
					local d = #(GetEntityCoords(v) - pcoords)
					if d < closestVehDist then
						closestVehDist = d
						veh = v
					end
				end
			end
            if not isElectricVehicle(veh) then
                local locTank = {}
                if isAircraft(veh) then
                    local boneName, bonePos = getAircraftTankInfo(veh)
                    locTank[boneName] = bonePos
                elseif GetVehicleClass(veh) == 8 then
                    local boneIdx = GetEntityBoneIndexByName(veh, "petroltank")
                    if boneIdx ~= -1 then
                        locTank.petroltank = GetWorldPositionOfEntityBone(veh, boneIdx)
                    else
                        local wIdx = GetEntityBoneIndexByName(veh, "wheel_lr")
                        if wIdx ~= -1 then
                            locTank.wheel_lr = GetWorldPositionOfEntityBone(veh, wIdx)
                        end
                    end
                else
                    local wlIdx = GetEntityBoneIndexByName(veh, "wheel_lr")
                    local wrIdx = GetEntityBoneIndexByName(veh, "wheel_rr")
                    if wlIdx ~= -1 then locTank.wheel_lr = GetWorldPositionOfEntityBone(veh, wlIdx) end
                    if wrIdx ~= -1 then locTank.wheel_rr = GetWorldPositionOfEntityBone(veh, wrIdx) end
                end

                local closestPumpBone = nil
                if NearPump and DoesEntityExist(NearPump) and not canInHand then
                    local pumpCoords = GetEntityCoords(NearPump)
                    local closestDistance = nil
                    for boneName, pos in pairs(locTank) do
                        local boneDistance = #(pos - pumpCoords)
                        if not closestDistance or boneDistance < closestDistance then
                            closestDistance = boneDistance
                            closestPumpBone = boneName
                        end
                    end
                end

                local refuelDist = isAircraft(veh) and (Config.AircraftRefuelDistance or 3.0) or 1.5
                for boneName, pos in pairs(locTank) do
                    if (not closestPumpBone or boneName == closestPumpBone) and #(pos - pcoords) <= refuelDist then
                        found = {
                            vehicle = veh,
                            bone = boneName,
                            locBone = pos,
                            locVeh = GetEntityCoords(veh),
                        }
                    end
                end
            end

			VEH = found or {}
		end

		Wait(1000)
	end
end)

AddEventHandler("onResourceStop", function(res)
	if res ~= GetCurrentResourceName() then
		return
	end
	CleanupNozzleAndRope()
end)

AddEventHandler("engine:OpenPumpMenu", openPumpMenuFromTarget)

AddEventHandler("engine:OpenVirtualPump", function()
	local ped = PlayerPedId()
	if IsPedInAnyVehicle(ped) then
		TriggerEvent("Notify", "negado", "Saia do veículo.")
		return
	end
	virtualPump = true
	NearPump = nil
	pumpMenuOpen = true
	SendNUIMessage({ action = "ui:pumpMenu", data = buildPumpMenuPayload() })
	SetNuiFocus(true, true)
end)

RegisterCommand("enginefuel0", function()
	local ped = PlayerPedId()
	local veh = GetVehiclePedIsIn(ped, false)
	if veh ~= 0 and GetPedInVehicleSeat(veh, -1) == ped then
		-- veículo atual como motorista
	elseif veh ~= 0 then
		TriggerEvent("Notify", "negado", "Use como motorista ou desça e aponte para o veículo.")
		return
	else
		local c = GetEntityCoords(ped)
		veh = GetClosestVehicle(c.x, c.y, c.z, 10.0, 0, 71)
	end
	if not isValidVehicle(veh) then
		TriggerEvent("Notify", "negado", "Nenhum veículo válido (até 10m).")
		return
	end
	if isElectricVehicle(veh) then
		TriggerEvent("Notify", "negado", "Veículo elétrico — sem tanque de combustível.")
		return
	end
	local plate = normalizePlate(GetVehicleNumberPlateText(veh))
	if plate == "" then
		TriggerEvent("Notify", "negado", "Placa inválida.")
		return
	end
	VehFuels[plate] = 0.0
	setFuelVehicle(veh, 0.0)
	saveFuelVehicle(plate, 0.0)
	TriggerEvent("Notify", "sucesso", "Combustível definido em 0% (" .. plate .. ").")
end, false)

exports("IsFuelCanEquipped", isFuelCanEquipped)

-----------------------------------------------------------------------------------------------------------------------------------------
-- VTUNING
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("engine:vehTuning")
AddEventHandler("engine:vehTuning",function()
	local Vehicle = vRP.ClosestVehicle(5)
	if Vehicle then
		local motor = GetVehicleMod(Vehicle,11)
		local freio = GetVehicleMod(Vehicle,12)
		local transmissao = GetVehicleMod(Vehicle,13)
		local suspensao = GetVehicleMod(Vehicle,15)
		local blindagem = GetVehicleMod(Vehicle,16)
		local body = GetVehicleBodyHealth(Vehicle)
		local engine = GetVehicleEngineHealth(Vehicle)
		local fuel = GetVehicleFuelLevel(Vehicle)
		local plate = GetVehicleNumberPlateText(Vehicle)
        local turbo = IsToggleModOn(Vehicle,18) and "Instalado" or "Desativado"

		if motor == -1 then
			motor = "Desativado"
		elseif motor == 0 then
			motor = "Nível 1 / "..GetVehicleMod(Vehicle,11)
		elseif motor == 1 then
			motor = "Nível 2 / "..GetVehicleMod(Vehicle,11)
		elseif motor == 2 then
			motor = "Nível 3 / "..GetVehicleMod(Vehicle,11)
		elseif motor == 3 then
			motor = "Nível 4 / "..GetVehicleMod(Vehicle,11)
		elseif motor == 4 then
			motor = "Nível 5 / "..GetVehicleMod(Vehicle,11)
		end

		if freio == -1 then
			freio = "Desativado"
		elseif freio == 0 then
			freio = "Nível 1 / "..GetVehicleMod(Vehicle,12)
		elseif freio == 1 then
			freio = "Nível 2 / "..GetVehicleMod(Vehicle,12)
		elseif freio == 2 then
			freio = "Nível 3 / "..GetVehicleMod(Vehicle,12)
		end

		if transmissao == -1 then
			transmissao = "Desativado"
		elseif transmissao == 0 then
			transmissao = "Nível 1 / "..GetVehicleMod(Vehicle,13)
		elseif transmissao == 1 then
			transmissao = "Nível 2 / "..GetVehicleMod(Vehicle,13)
		elseif transmissao == 2 then
			transmissao = "Nível 3 / "..GetVehicleMod(Vehicle,13)
		elseif transmissao == 3 then
			transmissao = "Nível 4 / "..GetVehicleMod(Vehicle,13)
		end

		if suspensao == -1 then
			suspensao = "Desativado"
		elseif suspensao == 0 then
			suspensao = "Nível 1 / "..GetVehicleMod(Vehicle,15)
		elseif suspensao == 1 then
			suspensao = "Nível 2 / "..GetVehicleMod(Vehicle,15)
		elseif suspensao == 2 then
			suspensao = "Nível 3 / "..GetVehicleMod(Vehicle,15)
		elseif suspensao == 3 then
			suspensao = "Nível 4 / "..GetVehicleMod(Vehicle,15)
		elseif suspensao == 4 then
			suspensao = "Nível 5 / "..GetVehicleMod(Vehicle,15)
		end

		if blindagem == -1 then
			blindagem = "Desativado"
		elseif blindagem == 0 then
			blindagem = "Nível 1 / "..GetVehicleMod(Vehicle,16)
		elseif blindagem == 1 then
			blindagem = "Nível 2 / "..GetVehicleMod(Vehicle,16)
		elseif blindagem == 2 then
			blindagem = "Nível 3 / "..GetVehicleMod(Vehicle,16)
		elseif blindagem == 3 then
			blindagem = "Nível 4 / "..GetVehicleMod(Vehicle,16)
		elseif blindagem == 4 then
			blindagem = "Nível 5 / "..GetVehicleMod(Vehicle,16)
		end

		local nitroPercent = (Entity(Vehicle).state["Nitro"] ~= nil) and (math.min(Entity(Vehicle).state["Nitro"],1000) / 10) or 0
		local turboStatus = turbo
		TriggerEvent("Notify","warning","<b>Motor:</b> "..motor.."<br><b>Freio:</b> "..freio.."<br><b>Transmissão:</b> "..transmissao.."<br><b>Suspensão:</b> "..suspensao.."<br><b>Blindagem:</b> "..blindagem.."<br><b>Lataria:</b> "..parseInt(body / 10).."%<br><b>Nitro:</b> "..parseInt(nitroPercent).."%<br><b>Turbo:</b> "..turboStatus.."<br><b>Motor:</b> "..parseInt(engine / 10).."%<br><b>Gasolina:</b> "..parseInt(fuel).."%",10000)
	end
end)


RegisterCommand("vtuning", function()
	TriggerEvent("engine:vehTuning")
end)
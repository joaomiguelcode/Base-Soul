local eventCache = { state = false, updatedAt = 0 }

function isPlayingEvent()
	local timeNow = GetGameTimer()

	if timeNow > (eventCache.updatedAt + 1000) then
		eventCache.state = LocalPlayer.state.inPvp or LocalPlayer.state.inLateGame
		eventCache.updatedAt = timeNow
	end
	
	return eventCache.state
end

function isWeaponSkinReady()
  if IsDuplicityVersion() then 
    return true 
  end 
    
  local isOk, isReady = pcall(function()
    return exports.skins:isWeaponSkinReady()
  end)

  if isOk then 
    return not not isReady
  else 
    return true 
  end 
end

function giveWeaponSkin(weaponResolvable, ammoAmount)
  if IsDuplicityVersion() then 
    return false 
  end 

  local isOk = pcall(function()
    exports.skins:giveWeaponReady(weaponResolvable, ammoAmount)
  end)

  if not isOk then 
    return false 
  end

  return true 
end 

_RegisterCommand = RegisterCommand
function RegisterCommand(command, callback)
    _RegisterCommand(command, function(...)
        if not isPlayingEvent() then
            return callback(...)
        end
    end)
end

_IsControlJustPressed = IsControlJustPressed
function IsControlJustPressed(...)
    if isPlayingEvent() then
        return false
    else
        return _IsControlJustPressed(...)
    end
end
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
Soul = {}
Tunnel.bindInterface("inventory",Soul)
vGARAGE = Tunnel.getInterface("garages")
vSERVER = Tunnel.getInterface("inventory")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Drops = {}
local Types = ""
local Weapon = ""
local Usables = 1
local Actived = false
local Listening = false
local Inventory = false
local TakeWeapon = false
local StoreWeapon = false
local OpenInventory = {}
local Reloaded = GetGameTimer()
local ShotDelay = GetGameTimer()
local UseCooldown = GetGameTimer()
local alcoholEffect = false

function getInventoryStateForDebug()
	return {
		weaponName = Weapon,
		isActived = Actived,
		takeWeaponInProgress = TakeWeapon,
		storeWeaponInProgress = StoreWeapon,
		currentTypes = Types,
		usablesCount = Usables
	}
end

RegisterNetEvent("inventory:AlcoholEffect")
AddEventHandler("inventory:AlcoholEffect", function(duration)
    if not alcoholEffect then
        alcoholEffect = true
        local ped = PlayerPedId()
        
        StartScreenEffect("DrugsMichaelAliensFight", duration, false)
        
        SetPedIsDrunk(ped, true)
        SetPedMotionBlur(ped, true)
        
        ShakeGameplayCam("DRUNK_SHAKE", 2.5)
        
        Citizen.CreateThread(function()
            Citizen.Wait(duration)
            
            StopScreenEffect("DrugsMichaelAliensFight")
            SetPedIsDrunk(ped, false)
            SetPedMotionBlur(ped, false)
            StopGameplayCamShaking(true)
            
            alcoholEffect = false
        end)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- WEAPONS
-----------------------------------------------------------------------------------------------------------------------------------------
exports("Weapons",function()
	return Weapon
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:CANCEL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:Cancel")
AddEventHandler("inventory:Cancel",function()
	vSERVER._Cancel()
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:OBJECTSVERIFY
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:ObjectsVerify")
AddEventHandler("inventory:ObjectsVerify",function(Entity,Service)
	vSERVER._VerifyObjects(Entity,Service)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:STEALTRUNK
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:StealTrunk")
AddEventHandler("inventory:StealTrunk",function(Entity)
	vSERVER._StealTrunk(Entity)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:ANIMALS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:Animals")
AddEventHandler("inventory:Animals",function(Entity)
	vSERVER._Animals(Entity)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:SPRAYVEHICLE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:sprayVehicle")
AddEventHandler("inventory:sprayVehicle", function(Passport, Full, Slot, primaryColor, secondaryColor)
	local ped = PlayerPedId()
	local veh = GetVehiclePedIsIn(ped, false)
	if not veh or veh == 0 then
		veh = vRP.ClosestVehicle(7)
	end
	
	if veh and veh ~= 0 and IsEntityAVehicle(veh) then
		SetVehicleColours(veh, primaryColor, secondaryColor)
		SetVehicleExtraColours(veh, 0, 0)
		if NetworkGetEntityIsNetworked(veh) then
			local vehicleNetId = NetworkGetNetworkIdFromEntity(veh)
			TriggerServerEvent("inventory:sprayVehicleSync", vehicleNetId, primaryColor, secondaryColor)
		end

		TriggerServerEvent("inventory:sprayVehicleConsume", Passport, Full, Slot)
		TriggerEvent("Notify", "sucesso", "Cor do veículo alterada com sucesso!", 5000)
	else
		TriggerEvent("Notify", "negado", "Nenhum veículo próximo encontrado.", 5000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:SPRAYVEHICLESYNC
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:sprayVehicleSync")
AddEventHandler("inventory:sprayVehicleSync", function(vehicleNetId, primaryColor, secondaryColor)
	local veh = NetworkGetEntityFromNetworkId(vehicleNetId)
	
	if veh and veh ~= 0 and DoesEntityExist(veh) and IsEntityAVehicle(veh) then
		SetVehicleColours(veh, primaryColor, secondaryColor)
		SetVehicleExtraColours(veh, 0, 0)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:REMOVETYRES
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:RemoveTyres")
AddEventHandler("inventory:RemoveTyres",function(Entity)
	vSERVER._RemoveTyres(Entity)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DROPS:REMOVERTODOS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("drops:RemoverTodos")
AddEventHandler("drops:RemoverTodos",function()
	if Drops then
		Drops = {}
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:CLEANWEAPONS
-----------------------------------------------------------------------------------------------------------------------------------------
function CleanWeapons(Create)
	local debugId = scheduleDebugRow('CleanWeapons')

	if Weapon ~= "" then
		if Create and Usables <= 5 then
			TriggerEvent("inventory:CreateWeapon",Weapon)
		end

		RemoveAllPedWeapons(PlayerPedId(),true)
	end

	TriggerEvent("hud:Weapon",false)
	TriggerEvent("Weapon","")
	Actived = false
	Weapon = ""
	Types = ""
	createDebugRow(debugId, 'CleanWeapons completed, create=' .. tostring(Create))
end

RegisterNetEvent("inventory:CleanWeapons")
AddEventHandler("inventory:CleanWeapons",function(Create)
	createDebugRow('inventory:CleanWeapons', 'event received, create=' .. tostring(Create))
	CleanWeapons(Create)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADBLOCKBUTTONS
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		local TimeDistance = 999
		if LocalPlayer["state"]["Buttons"] then
			TimeDistance = 1
			DisableControlAction(0,75,true)
			DisableControlAction(0,47,true)
			DisableControlAction(0,257,true)
			DisablePlayerFiring(PlayerPedId(),true)
		end

		Wait(TimeDistance)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THROWABLEWEAPONS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:throwableWeapons")
AddEventHandler("inventory:throwableWeapons",function(weaponName)
	createDebugRow('inventory:throwableWeapons', 'event received, weaponName=' .. tostring(weaponName))
	if isPlayingEvent() or not isWeaponSkinReady() then return end

	currentWeapon = weaponName

	local Ped = PlayerPedId()
	if GetSelectedPedWeapon(Ped) == GetHashKey(currentWeapon) then
		while GetSelectedPedWeapon(Ped) == GetHashKey(currentWeapon) do
			if IsPedShooting(Ped) then
				vSERVER._RemoveThrowing(currentWeapon)
			end

			Wait(1)
		end

		currentWeapon = ""
	else
		Soul.StoreWeapon()
		currentWeapon = ""
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:CLOSE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:Close")
AddEventHandler("inventory:Close",function()
	if Inventory then
		Inventory = false
		SetNuiFocus(false,false)
		SetCursorLocation(0.5,0.5)
		SendNUIMessage({ action = "Close" })
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLOSE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Close",function(Data,Callback)
	TriggerEvent("inventory:Close")

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:USE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:Use")
AddEventHandler("inventory:Use",function(Slot,Amount)
	if not isWeaponSkinReady() then return end 

	if LocalPlayer.state.inHideAndSeek then 
		return 
	end 

	Usables = parseInt(Slot)
	vSERVER._Use(Slot,Amount)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- USE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Use",function(Data,Callback)
	if not isWeaponSkinReady() then return end 

	if GetGameTimer() >= UseCooldown then
		TriggerEvent("inventory:Use",Data["slot"],Data["amount"])
		UseCooldown = GetGameTimer() + 1000
	end

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SEND
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Send",function(Data,Callback)
	if MumbleIsConnected() then
		vSERVER._Send(Data["slot"],Data["amount"])
	end

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TRASH
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Trash",function(Data,Callback)
	vSERVER._Trash(Data["slot"],Data["amount"])

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CRAFT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Craft",function(Data,Callback)
	Backpack = false
	SetNuiFocus(false,false)
	SendNUIMessage({ action = "Close" })

	TriggerEvent("crafting:Inventory")

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- UPDATE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Update",function(Data,Callback)
	vRPS._UpdateInventory(Data["slot"],Data["target"],Data["amount"])

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:UPDATE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:Update")
AddEventHandler("inventory:Update",function(Action)
    if not Inventory then return end

	SendNUIMessage({ action = Action })
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:VERIFYWEAPON
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:verifyWeapon")
AddEventHandler("inventory:verifyWeapon", function(Item)
	if isPlayingEvent() or not isWeaponSkinReady() then
		return createDebugRow('inventory:verifyWeapon', 'aborted (playing event or skin not ready), item=' .. tostring(Item))
	end

	local Split = splitString(Item, "-")
	local Name = Split[1]

	if Weapon == Name or 'POLICE_'..Weapon == Name then
		local isPolice = 'POLICE_'..Weapon == Name and true or false
		local Ped = PlayerPedId()
		local Ammo = GetAmmoInPedWeapon(Ped, Weapon)

		if not vSERVER.VerifyWeapon(isPolice and 'POLICE_'..Weapon or Weapon, Ammo) or not MumbleIsConnected() then
			createDebugRow('inventory:verifyWeapon', 'verify failed, calling CleanWeapons, item=' .. tostring(Item) .. ', currentAmmo=' .. tostring(Ammo) .. ', isPolice=' .. tostring(isPolice))
			
			CleanWeapons( false)
		else
			createDebugRow('inventory:verifyWeapon', 'verify ok, weapon retained, item=' .. tostring(Item) .. ', currentAmmo=' .. tostring(Ammo) .. ', isPolice=' .. tostring(isPolice))
		end
	else
		if Weapon == "" or not MumbleIsConnected() then
			createDebugRow('inventory:verifyWeapon', 'no weapon equipped, calling _VerifyWeapon, name=' .. tostring(Name))
			
			vSERVER._VerifyWeapon(Name)
		else
			createDebugRow('inventory:verifyWeapon', 'mismatch, no action, item=' .. tostring(Item) .. ', equippedWeapon=' .. tostring(Weapon))
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:PREVENTWEAPON
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:preventWeapon")
AddEventHandler("inventory:preventWeapon", function()
	if isPlayingEvent() or not isWeaponSkinReady() then
		return createDebugRow('inventory:preventWeapon', 'aborted (playing event or skin not ready)')
	end

	if Weapon ~= "" then
		local debugId = scheduleDebugRow('inventory:preventWeapon')

		local Ped = PlayerPedId()
		local Ammo = GetAmmoInPedWeapon(Ped, Weapon)

		TriggerEvent("inventory:CreateWeapon", Weapon)
		vSERVER._PreventWeapons(Weapon, Ammo)
		TriggerEvent("hud:Weapon", false)
		RemoveAllPedWeapons(Ped, true)

		Actived = false
		Weapon = ""
		Types = ""

		createDebugRow(debugId, 'preventWeapon completed, capturedAmmo=' .. tostring(Ammo))
	else
		createDebugRow('inventory:preventWeapon', 'no weapon equipped, no action')
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("Inventory",function()
    if SetCooldown("Inventory:openInventory", 5000) then
		return
	end

	if not IsPauseMenuActive() and GetEntityHealth(PlayerPedId()) >= 101 and not LocalPlayer["state"]["Buttons"] and not LocalPlayer["state"]["Commands"] and not LocalPlayer["state"]["Handcuff"] and not IsPlayerFreeAiming(PlayerId()) and not LocalPlayer["state"]["Arena"] then
		Inventory = true
		SetNuiFocus(true,true)
		SetCursorLocation(0.5,0.5)
		local userInfos = vSERVER.playerInformations()

		SendNUIMessage({ action = "Open", name = userInfos[1], wallet = userInfos[2], phone = userInfos[3], weight = userInfos[4], weightBackpack = userInfos[5] })
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- KEYMAPPING
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterKeyMapping("Inventory","Abrir/Fechar a mochila.","keyboard","OEM_3")
-----------------------------------------------------------------------------------------------------------------------------------------
-- PAINTVEHICLE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:paintVehicle")
AddEventHandler("inventory:paintVehicle", function(Index, Plate, Color)
	if NetworkDoesNetworkIdExist(Index) then
		local Vehicle = NetToEnt(Index)
		if DoesEntityExist(Vehicle) then
			if GetVehicleNumberPlateText(Vehicle) == Plate then
				SetVehicleColours(Vehicle, Color, Color)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- REPAIRVEHICLE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:repairVehicle")
AddEventHandler("inventory:repairVehicle", function(Index, Plate)
	if NetworkDoesNetworkIdExist(Index) then
		local Vehicle = NetToEnt(Index)
		if DoesEntityExist(Vehicle) then
			if GetVehicleNumberPlateText(Vehicle) == Plate then
				local Tyres = {}

				for i = 0, 7 do
					local Status = false

					if GetTyreHealth(Vehicle, i) ~= 1000.0 then
						Status = true
					end

					Tyres[i] = Status
				end

				local Fuel = GetVehicleFuelLevel(Vehicle)

				SetVehicleFixed(Vehicle)
				SetVehicleDeformationFixed(Vehicle)

				SetVehicleFuelLevel(Vehicle, Fuel)

				for Tyre, Burst in pairs(Tyres) do
					if Burst then
						SetVehicleTyreBurst(Vehicle, Tyre, true, 1000.0)
					end
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:REPAIRTYRE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:repairTyre")
AddEventHandler("inventory:repairTyre", function(Vehicle, Tyres, Plate)
	if NetworkDoesNetworkIdExist(Vehicle) then
		local Vehicle = NetToEnt(Vehicle)
		if DoesEntityExist(Vehicle) then
			if GetVehicleNumberPlateText(Vehicle) == Plate then
				for i = 0, 7 do
					if GetTyreHealth(Vehicle, i) ~= 1000.0 then
						SetVehicleTyreBurst(Vehicle, i, true, 1000.0)
					end
				end

				SetVehicleTyreFixed(Vehicle, Tyres)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- REPAIRPLAYER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:repairPlayer")
AddEventHandler("inventory:repairPlayer", function(Index, Plate)
	if NetworkDoesNetworkIdExist(Index) then
		local Vehicle = NetToEnt(Index)
		if DoesEntityExist(Vehicle) then
			if GetVehicleNumberPlateText(Vehicle) == Plate then
				SetVehicleEngineHealth(Vehicle, 1000.0)
				SetVehicleBodyHealth(Vehicle, 1000.0)
				SetEntityHealth(Vehicle, 1000)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- REPARAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("fixVehicle")
AddEventHandler("fixVehicle",function()
	local vehicle = vRP.ClosestVehicle(3)
	if IsEntityAVehicle(vehicle) then
		TriggerServerEvent("tryFixVehicle",VehToNet(vehicle))
	end
end)

RegisterNetEvent("syncFix")
AddEventHandler("syncFix",function(index)
	if NetworkDoesNetworkIdExist(index) then
		local v = NetToVeh(index)
		local fuel = GetVehicleFuelLevel(v)
		if DoesEntityExist(v) then
			if IsEntityAVehicle(v) then
				SetVehicleFixed(v)
				SetVehicleDirtLevel(v,0.0)
				SetVehicleUndriveable(v,false)
				Citizen.InvokeNative(0xAD738C3085FE7E11,v,true,true)
				SetVehicleOnGroundProperly(v)
				SetVehicleFuelLevel(v,fuel)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VEHICLEALARM
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:vehicleAlarm")
AddEventHandler("inventory:vehicleAlarm", function(Index,Plate)
	if NetworkDoesNetworkIdExist(Index) then
		local Vehicle = NetToEnt(Index)
		if DoesEntityExist(Vehicle) then
			if GetVehicleNumberPlateText(Vehicle) == Plate then
				SetVehicleAlarm(Vehicle, true)
				StartVehicleAlarm(Vehicle)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PARACHUTE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Parachute()
    local debugId = scheduleDebugRow('Soul.Parachute')
    local ped = PlayerPedId()

    -- remove paraquedas antigo, se tiver
    RemoveWeaponFromPed(ped, GetHashKey("GADGET_PARACHUTE"))

    -- adiciona o paraquedas correto
		local debugSkinSuccess = giveWeaponSkin(GetHashKey("GADGET_PARACHUTE"), 1)
		if not debugSkinSuccess then
	    GiveWeaponToPed(ped, GetHashKey("GADGET_PARACHUTE"), 1, false, true)
		end

    -- força equipar
    SetPedParachuteTintIndex(ped, 6) -- opcional (cor)
    createDebugRow(debugId, 'Soul.Parachute completed, skinSuccess=' .. tostring(debugSkinSuccess))
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- PARACHUTECOLORS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.parachuteColors()
end
-- interface com o server
RegisterNetEvent("Soul:Parachute")
AddEventHandler("Soul:Parachute", function()
	Soul.Parachute()
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- FISHING
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Fishing()
	local Ped = PlayerPedId()
	local Coords = GetEntityCoords(Ped)
	local Fishings = {
		vec3(-1831.6,4660.79,-0.13)
	}

	for i = 1, #Fishings do
		if #(Coords - Fishings[i]) <= 150 and IsEntityInWater(Ped) then
			return true
		end
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ANIMALANIM
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.animalAnim()
	local Ped = PlayerPedId()
	if IsEntityPlayingAnim(Ped, "anim@gangops@facility@servers@bodysearch@", "player_search", 3) then
		return true
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- RETURNWEAPON
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.ReturnWeapon()
	return Weapon ~= "" and Weapon or false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKWEAPON
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.CheckWeapon(Hash)
	return Weapon == Hash and true or false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ATTACHS
-----------------------------------------------------------------------------------------------------------------------------------------
local Attachs = {
	["ATTACH_FLASHLIGHT"] = {
-- Armas padrão com componentes
		["WEAPON_PISTOL"] = "COMPONENT_AT_PI_FLSH",
		["WEAPON_PISTOL_MK2"] = "COMPONENT_AT_PI_FLSH_02",
		["WEAPON_APPISTOL"] = "COMPONENT_AT_PI_FLSH",
		["WEAPON_HEAVYPISTOL"] = "COMPONENT_AT_PI_FLSH",
		["WEAPON_MICROSMG"] = "COMPONENT_AT_PI_FLSH",
		["WEAPON_SNSPISTOL_MK2"] = "COMPONENT_AT_PI_FLSH_03",
		["WEAPON_PISTOL50"] = "COMPONENT_AT_PI_FLSH",
		["WEAPON_COMBATPISTOL"] = "COMPONENT_AT_PI_FLSH",
		["WEAPON_CARBINERIFLE"] = "COMPONENT_AT_AR_FLSH",
		["WEAPON_CARBINERIFLE_MK2"] = "COMPONENT_AT_AR_FLSH",
		["WEAPON_BULLPUPRIFLE"] = "COMPONENT_AT_AR_FLSH",
		["WEAPON_BULLPUPRIFLE_MK2"] = "COMPONENT_AT_AR_FLSH",
		["WEAPON_SPECIALCARBINE"] = "COMPONENT_AT_AR_FLSH",
		["WEAPON_SPECIALCARBINE_MK2"] = "COMPONENT_AT_AR_FLSH",

		-- armas dA polícia
		["WEAPON_PISTOL_MK2_POLICE"] = "COMPONENT_AT_PI_FLSH_02",
		["WEAPON_COMBATPISTOL_POLICE"] = "COMPONENT_AT_PI_FLSH",
		["WEAPON_GLOCKRAJADA2_POLICE"] = "COMPONENT_AT_PI_FLSH",
		["WEAPON_ASSAULTSMG_POLICE"] = "COMPONENT_AT_AR_FLSH",
		["WEAPON_SMG_MK2_POLICE"] = "COMPONENT_AT_AR_FLSH",
		["WEAPON_PUMPSHOTGUN_MK2_POLICE"] = "COMPONENT_AT_AR_FLSH",
		["WEAPON_ASSAULTRIFLE_MK2_LUX_POLICE"] = "COMPONENT_AT_AR_FLSH",


		["WEAPON_PUMPSHOTGUN"] = "COMPONENT_AT_AR_FLSH",
		["WEAPON_PUMPSHOTGUN_MK2"] = "COMPONENT_AT_AR_FLSH",
		["WEAPON_SMG"] = "COMPONENT_AT_AR_FLSH",
		["WEAPON_SMG_MK2"] = "COMPONENT_AT_AR_FLSH",
		["WEAPON_ASSAULTRIFLE"] = "COMPONENT_AT_AR_FLSH",
		["WEAPON_ASSAULTRIFLE_MK2"] = "COMPONENT_AT_AR_FLSH",
		["WEAPON_ASSAULTSMG"] = "COMPONENT_AT_AR_FLSH",
		["WEAPON_TACTICALRIFLE"] = "COMPONENT_AT_AR_FLSH_REH",
		["WEAPON_HEAVYRIFLE"] = "COMPONENT_AT_AR_FLSH",
		["WEAPON_SCARRED"] = "COMPONENT_SCARRED_FLSH"
	},
	["ATTACH_CROSSHAIR"] = {
		["WEAPON_PISTOL_MK2"] = "COMPONENT_AT_PI_RAIL",
		["WEAPON_SNSPISTOL_MK2"] = "COMPONENT_AT_PI_RAIL_02",
		["WEAPON_MICROSMG"] = "COMPONENT_AT_SCOPE_MACRO",
		["WEAPON_CARBINERIFLE"] = "COMPONENT_AT_SCOPE_MEDIUM",
		["WEAPON_CARBINERIFLE_MK2"] = "COMPONENT_AT_SCOPE_MEDIUM_MK2",
		["WEAPON_BULLPUPRIFLE"] = "COMPONENT_AT_SCOPE_SMALL",
		["WEAPON_BULLPUPRIFLE_MK2"] = "COMPONENT_AT_SCOPE_MACRO_02_MK2",
		["WEAPON_SPECIALCARBINE"] = "COMPONENT_AT_SCOPE_MEDIUM",
		["WEAPON_SPECIALCARBINE_MK2"] = "COMPONENT_AT_SCOPE_MEDIUM_MK2",
		["WEAPON_PUMPSHOTGUN_MK2"] = "COMPONENT_AT_SCOPE_SMALL_MK2",
		["WEAPON_SMG"] = "COMPONENT_AT_SCOPE_MACRO",
		["WEAPON_SMG_MK2"] = "COMPONENT_AT_SCOPE_SMALL_SMG_MK2",
		["WEAPON_ASSAULTRIFLE"] = "COMPONENT_AT_SCOPE_MACRO",
		["WEAPON_ASSAULTRIFLE_MK2"] = "COMPONENT_AT_SCOPE_MEDIUM_MK2",
		["WEAPON_ASSAULTSMG"] = "COMPONENT_AT_SCOPE_MACRO",
		["WEAPON_HEAVYRIFLE"] = "COMPONENT_AT_SCOPE_MEDIUM",
		["WEAPON_SCARRED"] = "COMPONENT_SCARRED_SCOPE_MEDIUM",
		["WEAPON_AWRED"] = "COMPONENT_AWRED_SCOPE_LARGE"
	},
	["ATTACH_MAGAZINE"] = {
		["WEAPON_PISTOL"] = "COMPONENT_PISTOL_CLIP_02",
		["WEAPON_PISTOL_MK2"] = "COMPONENT_PISTOL_MK2_CLIP_02",
		["WEAPON_COMPACTRIFLE"] = "COMPONENT_COMPACTRIFLE_CLIP_02",
		["WEAPON_APPISTOL"] = "COMPONENT_APPISTOL_CLIP_02",
		["WEAPON_HEAVYPISTOL"] = "COMPONENT_HEAVYPISTOL_CLIP_02",
		["WEAPON_MACHINEPISTOL"] = "COMPONENT_MACHINEPISTOL_CLIP_02",
		["WEAPON_MICROSMG"] = "COMPONENT_MICROSMG_CLIP_02",
		["WEAPON_MINISMG"] = "COMPONENT_MINISMG_CLIP_02",
		["WEAPON_SNSPISTOL"] = "COMPONENT_SNSPISTOL_CLIP_02",
		["WEAPON_SNSPISTOL_MK2"] = "COMPONENT_SNSPISTOL_MK2_CLIP_02",
		["WEAPON_VINTAGEPISTOL"] = "COMPONENT_VINTAGEPISTOL_CLIP_02",
		["WEAPON_PISTOL50"] = "COMPONENT_PISTOL50_CLIP_02",
		["WEAPON_COMBATPISTOL"] = "COMPONENT_COMBATPISTOL_CLIP_02",
		["WEAPON_CARBINERIFLE"] = "COMPONENT_CARBINERIFLE_CLIP_02",
		["WEAPON_CARBINERIFLE_MK2"] = "COMPONENT_CARBINERIFLE_MK2_CLIP_02",
		["WEAPON_ADVANCEDRIFLE"] = "COMPONENT_ADVANCEDRIFLE_CLIP_02",
		["WEAPON_BULLPUPRIFLE"] = "COMPONENT_BULLPUPRIFLE_CLIP_02",
		["WEAPON_BULLPUPRIFLE_MK2"] = "COMPONENT_BULLPUPRIFLE_MK2_CLIP_02",
		["WEAPON_SPECIALCARBINE"] = "COMPONENT_SPECIALCARBINE_CLIP_02",
		["WEAPON_SMG"] = "COMPONENT_SMG_CLIP_02",
		["WEAPON_SMG_MK2"] = "COMPONENT_SMG_MK2_CLIP_02",
		["WEAPON_ASSAULTRIFLE"] = "COMPONENT_ASSAULTRIFLE_CLIP_02",
		["WEAPON_ASSAULTRIFLE_MK2"] = "COMPONENT_ASSAULTRIFLE_MK2_CLIP_02",
		["WEAPON_ASSAULTSMG"] = "COMPONENT_ASSAULTSMG_CLIP_02",
		["WEAPON_GUSENBERG"] = "COMPONENT_GUSENBERG_CLIP_02",
		["WEAPON_TACTICALRIFLE"] = "COMPONENT_TACTICALRIFLE_CLIP_02",
		["WEAPON_HEAVYRIFLE"] = "COMPONENT_HEAVYRIFLE_CLIP_02",
		["WEAPON_AKCOSMOFLAY"] = "COMPONENT_AKCOSMOFLAY_CLIP_01",
		["WEAPON_AK_MAGMAFLAY"] = "COMPONENT_AK_MAGMAFLAY_CLIP_01",
		["WEAPON_APPISTOL_MAGMAFLAY"] = "COMPONENT_APPISTOL_MAGMAFLAY_CLIP_01",
		["WEAPON_EVO_MAGMAFLAY"] = "COMPONENT_EVO_MAGMAFLAY_CLIP_01",
		["WEAPON_FIVECOSMOFLAY"] = "COMPONENT_FIVECOSMOFLAY_CLIP_01",
		["WEAPON_FIVEMAGMAFLAY"] = "COMPONENT_FIVEMAGMAFLAY_CLIP_01",
		["WEAPON_FIVETOMMY"] = "COMPONENT_FIVETOMMY_CLIP_01",
		["WEAPON_FIVEWANDA"] = "COMPONENT_FIVEWANDA_CLIP_01",
		["WEAPON_G3ALEGRIAFLAY"] = "COMPONENT_G3ALEGRIAFLAY_CLIP_01",
		["WEAPON_G3MAGMAFLAY"] = "COMPONENT_G3MAGMAFLAY_CLIP_01",
		["WEAPON_G3RAIVAFLAY"] = "COMPONENT_G3RAIVAFLAY_CLIP_01",
		["WEAPON_G3SPIDERGREWFLAY"] = "COMPONENT_G3SPIDERGREWFLAY_CLIP_01",
		["WEAPON_G3SPIDERMALESFLAY"] = "COMPONENT_G3SPIDERMALESFLAY_CLIP_01",
		["WEAPON_G3TOMMYFLAY"] = "COMPONENT_G3TOMMYFLAY_CLIP_01",
		["WEAPON_G3TRISTEZADIVERTIDAMENTE"] = "COMPONENT_G3TRISTEZADIVERTIDAMENTE_CLIP_01",
		["WEAPON_GLOCKMAGMAFLAY"] = "COMPONENT_GLOCKMAGMAFLAY_CLIP_01",
		["WEAPON_INVEJADIVERTIDAMENTE"] = "COMPONENT_INVEJADIVERTIDAMENTE_CLIP_01",
		["WEAPON_M4A1MAGNAFLAY"] = "COMPONENT_M4A1MAGNAFLAY_CLIP_01",
		["WEAPON_M4MK2MAGMAFLAY"] = "COMPONENT_M4MK2MAGMAFLAY_CLIP_01",
		["WEAPON_M4WANDAFLAY"] = "COMPONENT_M4WANDAFLAY_CLIP_01",
		["WEAPON_MTARCOSMOFLAY"] = "COMPONENT_MTARCOSMOFLAY_CLIP_01",
		["WEAPON_MTARMAGMAFLAY"] = "COMPONENT_MTARMAGMAFLAY_CLIP_01",
		["WEAPON_MTARTOMMYFLAY"] = "COMPONENT_MTARTOMMYFLAY_CLIP_01",
		["WEAPON_MTARTRISTEZAFLAY"] = "COMPONENT_MTARTRISTEZAFLAY_CLIP_01",
		["WEAPON_MTARVERGONHAFLAY"] = "COMPONENT_MTARVERGONHAFLAY_CLIP_01",
		["WEAPON_MTARWANDAFLAY"] = "COMPONENT_MTARWANDAFLAY_CLIP_01",
	},
	["ATTACH_SILENCER"] = {
	--	["WEAPON_PISTOL"] = "COMPONENT_AT_PI_SUPP_02",
	--	["WEAPON_APPISTOL"] = "COMPONENT_AT_PI_SUPP",
	--	["WEAPON_MACHINEPISTOL"] = "COMPONENT_AT_PI_SUPP",
	--	["WEAPON_BULLPUPRIFLE"] = "COMPONENT_AT_AR_SUPP",
	--	["WEAPON_PUMPSHOTGUN_MK2"] = "COMPONENT_AT_SR_SUPP_03",
	--	["WEAPON_SMG"] = "COMPONENT_AT_PI_SUPP",
	--	["WEAPON_CARBINERIFLE"] = "COMPONENT_AT_AR_SUPP",
	--	["WEAPON_COLTXM177"] = "COMPONENT_COLTXM177_SUPP",
	--	["WEAPON_ASSAULTSMG"] = "COMPONENT_AT_AR_SUPP_02",
	--	["WEAPON_TACTICALRIFLE"] = "COMPONENT_AT_AR_SUPP_02",
		["WEAPON_PISTOL_MK2"] = "COMPONENT_AT_PI_COMP",
	--	["WEAPON_HEAVYRIFLE"] = "COMPONENT_AT_AR_SUPP",
		
		["WEAPON_SCARRED"] = "COMPONENT_SCARRED_SUPP_02",
		["WEAPON_AWRED"] = "COMPONENT_AWRED_SUPP_02"
	},
	["ATTACH_GRIP"] = {
		["WEAPON_CARBINERIFLE"] = "COMPONENT_AT_AR_AFGRIP",
		["WEAPON_CARBINERIFLE_MK2"] = "COMPONENT_AT_AR_AFGRIP_02",
		["WEAPON_BULLPUPRIFLE_MK2"] = "COMPONENT_AT_MUZZLE_01",
		["WEAPON_SPECIALCARBINE"] = "COMPONENT_AT_AR_AFGRIP",
		["WEAPON_SPECIALCARBINE_MK2"] = "COMPONENT_AT_MUZZLE_01",
		["WEAPON_PUMPSHOTGUN_MK2"] = "COMPONENT_AT_MUZZLE_08",
		["WEAPON_SMG_MK2"] = "COMPONENT_AT_MUZZLE_01",
		["WEAPON_ASSAULTRIFLE"] = "COMPONENT_AT_AR_AFGRIP",
		["WEAPON_ASSAULTRIFLE_MK2"] = "COMPONENT_AT_AR_AFGRIP_02",
		["WEAPON_TACTICALRIFLE"] = "COMPONENT_AT_AR_AFGRIP",
		["WEAPON_HEAVYRIFLE"] = "COMPONENT_AT_AR_AFGRIP"
	}
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKATTACHS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.CheckAttachs(nameItem, nameWeapon)
    -- Verifica se a chave nameItem existe na tabela Attachs
    if Attachs[nameItem] then
        -- Verifica se a chave nameWeapon existe dentro de nameItem
        if Attachs[nameItem][nameWeapon] then
            return Attachs[nameItem][nameWeapon]
        else
            return nil
        end
    else
        return nil
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PUTATTACHS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.putAttachs(nameItem, nameWeapon)
    if Attachs[nameItem] then
        if Attachs[nameItem][nameWeapon] then
            GiveWeaponComponentToPed(PlayerPedId(), nameWeapon, Attachs[nameItem][nameWeapon])
        else
            print("Erro: A arma '" .. nameWeapon .. "' não  encontrada em '" .. nameItem .. "' na tabela Attachs.")
        end
    else
        print("Erro: O item '" .. nameItem .. "' não foi encontrado na tabela Attachs.")
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PUTWEAPONHANDS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.TakeWeapon(Name, Ammo, Components, Type, isPolice)	
	if isPlayingEvent() then return end 

	if not TakeWeapon then
		local debugId = scheduleDebugRow('Soul.TakeWeapon')
		local debugSkinSuccessVehicle = false
		local debugSkinSuccessNoVehicle = false
		local debugUsedFallback = false

		Actived = false

		if not Ammo then
			Ammo = 0
		end

		TakeWeapon = true

		while not isWeaponSkinReady() do
			Wait(100)
		end

		LocalPlayer["state"]:set("Cancel", true, true)

		local Ped = PlayerPedId()
		if not IsPedInAnyVehicle(Ped) then
			if LoadAnim("rcmjosh4") then
				TaskPlayAnim(Ped,"rcmjosh4","josh_leadout_cop2",8.0,8.0,-1,48,0,0,0,0)
			end

			Wait(200)

			Weapon = Name
			TriggerEvent("Weapon",Name)
			TriggerEvent("inventory:RemoveWeapon", Name)

			debugSkinSuccessNoVehicle = giveWeaponSkin(Name, Ammo)
			if not debugSkinSuccessNoVehicle then
				debugUsedFallback = true
				GiveWeaponToPed(Ped, Name, Ammo, false, true)
			end

			Wait(300)

			ClearPedTasks(Ped)
		else
			Weapon = Name
			TriggerEvent("Weapon",Name)
			TriggerEvent("inventory:RemoveWeapon", Name)

			debugSkinSuccessVehicle = giveWeaponSkin(Name, Ammo)
			if not debugSkinSuccessVehicle then
				debugUsedFallback = true
				GiveWeaponToPed(Ped, Name, Ammo, false, true)
			end
		end

		if Components and type(Components) == "table" then
			Wait(100)

			for nameItem, _ in pairs(Components) do
				Soul.putAttachs(nameItem, Name)
			end
		end

		if Type then
			Types = Type
		end

		TakeWeapon = false
		LocalPlayer["state"]:set("Cancel", false, true)

		if itemAmmo(Name) then
			TriggerEvent("hud:Weapon", true, Name)
		end

		if Ammo > 0 then
			Actived = true
		end

		createDebugRow(debugId, 'Soul.TakeWeapon completed, name=' .. tostring(Name) .. ', requestedAmmo=' .. tostring(Ammo) .. ', skinSuccessNoVehicle=' .. tostring(debugSkinSuccessNoVehicle) .. ', skinSuccessVehicle=' .. tostring(debugSkinSuccessVehicle) .. ', fallbackUsed=' .. tostring(debugUsedFallback) .. ', isPolice=' .. tostring(isPolice))

		if not MumbleIsConnected() or vSERVER.CheckExistWeapons(Name, isPolice) then
			CleanWeapons(true)
		end

		return true
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- STOREWEAPON
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.StoreWeapon()
	if isPlayingEvent() then return end 

	if not StoreWeapon then
		local debugId = scheduleDebugRow('Soul.StoreWeapon')
		StoreWeapon = true
		Actived = false

		local Last = Weapon
		local Ped = PlayerPedId()
		LocalPlayer["state"]:set("Cancel", true, true)

		if not IsPedInAnyVehicle(Ped) then
			if LoadAnim("weapons@pistol@") then
				TaskPlayAnim(Ped,"weapons@pistol@","aim_2_holster",8.0,8.0,-1,48,0,0,0,0)
			end

			Wait(450)

			ClearPedTasks(Ped)
		end

		local Ammos = GetAmmoInPedWeapon(Ped, Weapon)

		StoreWeapon = false
		createDebugRow(debugId, 'Soul.StoreWeapon completed, lastWeapon=' .. tostring(Last) .. ', capturedAmmo=' .. tostring(Ammos))
		CleanWeapons( true)
		LocalPlayer["state"]:set("Cancel", false, true)

		return true, Ammos, Last
	end

	return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- WEAPONAMMOS
-----------------------------------------------------------------------------------------------------------------------------------------
local weaponAmmos = {
	["WEAPON_PISTOL_AMMO"] = {
		"WEAPON_PISTOL",		
		"WEAPON_MAKAROV",
		"WEAPON_PISTOL_MK2",
		"WEAPON_PISTOL50",
		"WEAPON_SNSPISTOL",
		"WEAPON_SNSPISTOL_MK2",
		"WEAPON_GLOCKRAJADA2",
		"WEAPON_DEAGLE",
		"WEAPON_COMBATPISTOL_1",
		"WEAPON_COMBATPISTOL_2",
		"WEAPON_COMBATPISTOL_3",
		"WEAPON_COMBATPISTOL_4",
		"WEAPON_COMBATPISTOL_5",
		"WEAPON_COMBATPISTOL_6",
		"WEAPON_COMBATPISTOL_7",
		"WEAPON_COMBATPISTOL_8",
		"WEAPON_COMBATPISTOL_9",
		"WEAPON_COMBATPISTOL_10",
		"WEAPON_PL_PENHASHOP_GLOCK_GRAFITE_MK2",
		"PL_GLOCK_R48",
		"WEAPON_PL_GLOCK_GAME",
		"WEAPON_PI_GLOCKDOCEFLAY",
		"WEAPON_PL_PENHASHOP_GLOCK_FADE_MK2",
		"WEAPON_PL_PENHASHOP_GLOCK_ANIME_MK2",
		"WEAPON_GLOCKMAGMAFLAY",
		"WEAPON_PISTOL_MK2_1",
		"WEAPON_PISTOL_MK2_2",
		"WEAPON_PISTOL_MK2_3",
		"WEAPON_PISTOL_MK2_4",
		"WEAPON_PISTOL_MK2_5",
		"WEAPON_PISTOL_MK2_6",
		"WEAPON_PISTOL_MK2_7",
		"WEAPON_PISTOL_MK2_8",
		"WEAPON_PISTOL_MK2_9",
		"WEAPON_PISTOL_MK2_10",
		"WEAPON_PISTOLMK2_REDSTORM",
		"WEAPON_PL_PENHASHOP_PISTOL_GALAXY",
		"WEAPON_PL_PISTOL_LEVELUP_G",
		"WEAPON_PISTOLMK2_CLUTCH",
		"WEAPON_PL_PISTOL_PASCOA_PUDDIN",
		"WEAPON_PISTOLMK2_VERAO",
		"WEAPON_PI_FIVEDOCEFLAY",
		"WEAPON_PISTOLMK2_CHRIS",
		"WEAPON_PI_FIVEELEVENFLAY",
		"WEAPON_PI_PISTOLDEMOFLAY",
		"WEAPON_PI_FIVEVECNAFLAY",
		"WEAPON_FIVE_STRANGERTHINGS",
		"WEAPON_FIVECOSMOFLAY",
		"WEAPON_FIVEMAGMAFLAY",
		"WEAPON_FIVETOMMY",
		"WEAPON_FIVEWANDA",
		"WEAPON_INVEJADIVERTIDAMENTE",
		-- "WEAPON_PISTOLMK2_GOLDSTORM",
		-- "WEAPON_PISTOLMK2_GREENSTORM",
		-- "WEAPON_TIGER_PISTOL",
		"WEAPON_EO_STORM_PISTOL"
	},

	["WEAPON_NAIL_AMMO"] = {
		"WEAPON_NAILGUN"
	},

	["WEAPON_M1922_AMMO"] = {
		"WEAPON_VINTAGEPISTOL",
	},

	["WEAPON_RPG_AMMO"] = {
		"WEAPON_RPG"
	},
	["WEAPON_SMG_AMMO"] = {
        "WEAPON_MINISMG",
		"WEAPON_MICROSMG",
		"WEAPON_GUSENBERG",
		"WEAPON_ASSAULTSMG",
        "WEAPON_MACHINEPISTOL", 
		"WEAPON_APPISTOL",
		"WEAPON_MACHINEPISTOL_1",
		"WEAPON_MACHINEPISTOL_2",
		"WEAPON_MACHINEPISTOL_3",
		"WEAPON_MACHINEPISTOL_4",
		"WEAPON_MACHINEPISTOL_5",
		"WEAPON_MACHINEPISTOL_6",
		"WEAPON_MACHINEPISTOL_7",
		"WEAPON_MACHINEPISTOL_8",
		"WEAPON_MACHINEPISTOL_9",
		"WEAPON_MACHINEPISTOL_10",
		"WEAPON_PL_ARMA_GEL",
		-- "WEAPON_MACHINEPISTOL_GOLDSTORM",
		-- "WEAPON_MACHINEPISTOL_GREENSTORM",
		"WEAPON_SMG_MK2_1",
		"WEAPON_SMG_MK2_2",
		"WEAPON_SMG_MK2_3",
		"WEAPON_SMG_MK2_4",
		"WEAPON_SMG_MK2_5",
		"WEAPON_SMG_MK2_6",
		"WEAPON_SMG_MK2_7",
		"WEAPON_SMG_MK2_8",
		"WEAPON_SMG_MK2_9",
		"WEAPON_SMG_MK2_10",
		"WEAPON_PL_SMG_MK2_PASCOA",
		"WEAPON_EVO_CHRIS",
		"WEAPON_EVO_STRANGERTHINGS",
		"WEAPON_EVO_MAGMAFLAY",
		"WEAPON_RAIJIN",
		"WEAPON_EO_REDFIRE_APPISTOL",
		"WEAPON_PINKFIRE_APPISTOL",
		"WEAPON_PL_PATO",
		"WEAPON_APPISTOL_MAGMAFLAY",
		"WEAPON_EO_CHAMPIONS_APPISTOL",
		"WEAPON_PI_RAJADADOCEFLAY",
		"WEAPON_PI_GLOCKDOCEFLAY",
		"WEAPON_PL_PENHASHOP_MTAR_GALAXY",
		"WEAPON_PL_MTAR_LEVELUP_G",
		"WEAPON_PL_PENHASHOP_GREENLINE",
		"WEAPON_PL_SMG_VERAO_PUDDIN",
		"WEAPON_SMG_MTARDOCEFLAY",
		"WEAPON_EO_REDFIRE_ASSAULTSMG",
		"WEAPON_MTAR_STRANGERTHINGS",
		"WEAPON_SMG_MTARDEMOFLAY",
		"WEAPON_SMG_MTARELEVENFLAY",
		"WEAPON_SMG_MTARVECNAFLAY",
		"WEAPON_MTARCOSMOFLAY",
		"WEAPON_MTARMAGMAFLAY",
		"WEAPON_MTARTOMMYFLAY",
		"WEAPON_MTARTRISTEZAFLAY",
		"WEAPON_MTARVERGONHAFLAY",
		"WEAPON_MTARWANDAFLAY",
		"WEAPON_EO_TOXIC_SMG",
		"WEAPON_SMG_ANIME",
		"WEAPON_PL_MPX_LEGO_V2",
		"WEAPON_SMG_MP5DOCEFLAY",
		"WEAPON_MP5_STAR",
		"WEAPON_EO_ASSAULTSMG_AKSA"
	},
	["WEAPON_RIFLE_AMMO"] = {
		"WEAPON_PARAFAL",
        "WEAPON_G3A",
        "WEAPON_AKATT",
        "WEAPON_AK901",
        "WEAPON_BCM4",
		"WEAPON_FNSCAR",
		"WEAPON_FNFAL",
        "WEAPON_FNFAL2",
		"WEAPON_ASSAULTRIFLE_MK2_LUX",
		"WEAPON_QBZ83",
		"WEAPON_COLTXM177",
		"WEAPON_COMPACTRIFLE",
		"WEAPON_BULLPUPRIFLE",
		"WEAPON_ADVANCEDRIFLE",
		"WEAPON_ASSAULTRIFLE",
		"WEAPON_ASSAULTRIFLE_MK2",
		"WEAPON_SPECIALCARBINE_MK2",
		"WEAPON_AWRED",
		"WEAPON_SCARRED",
        "WEAPON_ASSAULTRIFLE_1",
        "WEAPON_ASSAULTRIFLE_2",
        "WEAPON_ASSAULTRIFLE_3",
        "WEAPON_ASSAULTRIFLE_4",
        "WEAPON_ASSAULTRIFLE_5",
        "WEAPON_ASSAULTRIFLE_6",
        "WEAPON_ASSAULTRIFLE_7",
        "WEAPON_ASSAULTRIFLE_8",
        "WEAPON_ASSAULTRIFLE_9",
        "WEAPON_ASSAULTRIFLE_10",
        "WEAPON_ASSAULTRIFLE_MK2",
        "WEAPON_ASSAULTRIFLE_MK2_1",
        "WEAPON_ASSAULTRIFLE_MK2_2",
        "WEAPON_ASSAULTRIFLE_MK2_3",
        "WEAPON_ASSAULTRIFLE_MK2_4",
        "WEAPON_ASSAULTRIFLE_MK2_5",
        "WEAPON_ASSAULTRIFLE_MK2_6",
        "WEAPON_ASSAULTRIFLE_MK2_7",
        "WEAPON_ASSAULTRIFLE_MK2_8",
        "WEAPON_ASSAULTRIFLE_MK2_9",
        "WEAPON_ASSAULTRIFLE_MK2_10",
        "PL_AK_GAME",
        "WEAPON_ASSAULTRIFLE1_STORM",
        "WEAPON_EO_PACKRGX_ASSAULTRIFLE",
        "WEAPON_PL_AK_MK2_PUDDIN_PASCOA",
        "WEAPON_PL_AK_UNI",
        "WEAPON_AKCOSMOFLAY",
        "WEAPON_AK_MAGMAFLAY",
        "WEAPON_CARBINERIFLE",
        "WEAPON_CARBINERIFLE_1",
        "WEAPON_CARBINERIFLE_2",
        "WEAPON_CARBINERIFLE_3",
        "WEAPON_CARBINERIFLE_4",
        "WEAPON_CARBINERIFLE_5",
        "WEAPON_CARBINERIFLE_6",
        "WEAPON_CARBINERIFLE_7",
        "WEAPON_CARBINERIFLE_8",
        "WEAPON_CARBINERIFLE_9",
        "WEAPON_CARBINERIFLE_10",
        "WEAPON_CARBINERIFLE_MK2",
        "WEAPON_CARBINERIFLE_MK2_1",
        "WEAPON_CARBINERIFLE_MK2_2",
        "WEAPON_CARBINERIFLE_MK2_3",
        "WEAPON_CARBINERIFLE_MK2_4",
        "WEAPON_CARBINERIFLE_MK2_5",
        "WEAPON_CARBINERIFLE_MK2_6",
        "WEAPON_CARBINERIFLE_MK2_7",
        "WEAPON_CARBINERIFLE_MK2_8",
        "WEAPON_CARBINERIFLE_MK2_9",
        "WEAPON_CARBINERIFLE_MK2_10",
        "WEAPON_M4DOCEFLAY",
        "EO_CARBINE_01",
        "WEAPON_PL_M4_ANIME",
        "WEAPON_PL_M4_MK2_PASCOA",
        "PL_M4_GAME",
        "WEAPON_M4ANIME",
        "WEAPON_ONI",
        "WEAPON_M4RADIACAO2",
        "WEAPON_M4A1MAGNAFLAY",
        "WEAPON_M4MK2MAGMAFLAY",
        "WEAPON_M4WANDAFLAY",
        "WEAPON_SPECIALCARBINE",
        "WEAPON_SPECIALCARBINE_1",
        "WEAPON_SPECIALCARBINE_2",
        "WEAPON_SPECIALCARBINE_3",
        "WEAPON_SPECIALCARBINE_4",
        "WEAPON_SPECIALCARBINE_5",
        "WEAPON_SPECIALCARBINE_6",
        "WEAPON_SPECIALCARBINE_7",
        "WEAPON_SPECIALCARBINE_8",
        "WEAPON_SPECIALCARBINE_9",
        "WEAPON_SPECIALCARBINE_10",
        "WEAPON_SPECIALCARBINE_MK2_1",
        "WEAPON_SPECIALCARBINE_MK2_2",
        "WEAPON_SPECIALCARBINE_MK2_3",
        "WEAPON_SPECIALCARBINE_MK2_4",
        "WEAPON_SPECIALCARBINE_MK2_5",
        "WEAPON_SPECIALCARBINE_MK2_6",
        "WEAPON_SPECIALCARBINE_MK2_7",
        "WEAPON_SPECIALCARBINE_MK2_8",
        "WEAPON_SPECIALCARBINE_MK2_9",
        "WEAPON_SPECIALCARBINE_MK2_10",
        "WEAPON_G3DOCEFLAY",
        "WEAPON_FALLNATALFLAY",
        "WEAPON_G3_CHRISTMAS",
        "EO_G36_01",
        "WEAPON_EO_REDFIRE_SPECIALCARBINEMK2",
        "WEAPON_PINKFIRE",
        "WEAPON_G3LCHELLFIRE",
        "WEAPON_G3PHIILFLAY",
        "WEAPON_PL_G3_EGITO",
        "WEAPON_PL_G3_LEVELUP_G",
        "WEAPON_PL_G3_LOVE_H",
        "WEAPON_PL_PENHASHOP_G3_GALAXY",
        "WEAPON_SPECIALCARBINE_STORM",
        "WEAPON_SPECIALCARBINE_TOXIC",
        "WEAPON_G3_STRANGERTHINGS",
        "WEAPON_G3DEMOFLAY",
        "WEAPON_G3ELEVENFLAY",
        "WEAPON_G3VECNAFLAY",
        "WEAPON_G3_SUMMER",
        "WEAPON_G3ALEGRIAFLAY",
        "WEAPON_G3MAGMAFLAY",
        "WEAPON_G3RAIVAFLAY",
        "WEAPON_G3SPIDERGREWFLAY",
        "WEAPON_G3SPIDERMALESFLAY",
        "WEAPON_G3TOMMYFLAY",
        "WEAPON_G3TRISTEZADIVERTIDAMENTE",
        "PL_M4_FADE",
        "PL_M16_CAMO",
        "PL_M4_ROSA",
        "WEAPON_M16_BOBESPONJA",
		"WEAPON_FNFAL_1",
		"WEAPON_FALLNATALFLAY",
		"WEAPON_PL_FAL_PENHASHOP_CORINGA",
		"WEAPON_PL_PENHASHOP_FAL_PINK",
		"WEAPON_PL_PENHASHOP_FAL_TOXIC",
		"WEAPON_FAL_VANILA",
		"WEAPON_EYES",
		"WEAPON_PENHASHOP_M16_FIRE",
		"WEAPON_G36_PHIIL_FLAY",
		"WEAPON_G36MINEIROFLAY",

	},
	["WEAPON_SHOTGUN_AMMO"] = {
		"WEAPON_PUMPSHOTGUN_MK2",
		"WEAPON_SAWNOFFSHOTGUN"
	},
	["WEAPON_POLICE_AMMO"] = {
        "WEAPON_FNSCAR",
		"WEAPON_SMG",
        "WEAPON_SMG_MK2",
		"WEAPON_PISTOL",
		"WEAPON_MINISMG",
        "WEAPON_PARAFAL",
		"WEAPON_FAL_VANILA",
		"WEAPON_PUMPSHOTGUN",
		"WEAPON_CARBINERIFLE",
		"WEAPON_TACTICALRIFLE",
		"WEAPON_COMBATPISTOL",
		"WEAPON_BULLPUPRIFLE_MK2",
		"WEAPON_COMBATPDW",
		"WEAPON_HEAVYRIFLE",
        "WEAPON_HK_416",
		"WEAPON_CARBINERIFLE_MK2",
		"WEAPON_SPECIALCARBINE",
        "WEAPON_AR15LONG",
        "WEAPON_AUGA1V2",
		"WEAPON_HEAVYPISTOL",
		"POLICE_WEAPON_PISTOL_MK2",
        "POLICE_WEAPON_SPECIALCARBINE_MK2",
        "POLICE_WEAPON_SMG",
		"POLICE_WEAPON_FAL_VANILA",
        "POLICE_WEAPON_SMG_MK2",
        "POLICE_WEAPON_APPISTOL",
        "POLICE_WEAPON_TACTICALRIFLE",
        "POLICE_WEAPON_CARBINERIFLE_MK2",
        "POLICE_WEAPON_ASSAULTRIFLE_MK2",
        "POLICE_WEAPON_PARAFAL",
        "POLICE_WEAPON_SAWNOFFSHOTGUN",
        "POLICE_WEAPON_PUMPSHOTGUN_MK2",
        "POLICE_WEAPON_COMBATPISTOL",
		"WEAPON_COMBATPISTOL_1",
		"WEAPON_COMBATPISTOL_2",
		"WEAPON_COMBATPISTOL_3",
		"WEAPON_COMBATPISTOL_4",
		"WEAPON_COMBATPISTOL_5",
		"WEAPON_COMBATPISTOL_6",
		"WEAPON_COMBATPISTOL_7",
		"WEAPON_COMBATPISTOL_8",
		"WEAPON_COMBATPISTOL_9",
		"WEAPON_COMBATPISTOL_10",
		"WEAPON_PL_PENHASHOP_GLOCK_GRAFITE_MK2",
		"PL_GLOCK_R48",
		"WEAPON_PL_GLOCK_GAME",
		"WEAPON_PI_GLOCKDOCEFLAY",
		"WEAPON_PL_PENHASHOP_GLOCK_FADE_MK2",
		"WEAPON_PL_PENHASHOP_GLOCK_ANIME_MK2",
		"WEAPON_GLOCKMAGMAFLAY",
		"WEAPON_PISTOL_MK2_1",
		"WEAPON_PISTOL_MK2_2",
		"WEAPON_PISTOL_MK2_3",
		"WEAPON_PISTOL_MK2_4",
		"WEAPON_PISTOL_MK2_5",
		"WEAPON_PISTOL_MK2_6",
		"WEAPON_PISTOL_MK2_7",
		"WEAPON_PISTOL_MK2_8",
		"WEAPON_PISTOL_MK2_9",
		"WEAPON_PISTOL_MK2_10",
		"WEAPON_PISTOLMK2_REDSTORM",
		"WEAPON_PL_PENHASHOP_PISTOL_GALAXY",
		"WEAPON_PL_PISTOL_LEVELUP_G",
		"WEAPON_PISTOLMK2_CLUTCH",
		"WEAPON_PL_PISTOL_PASCOA_PUDDIN",
		"WEAPON_PISTOLMK2_VERAO",
		"WEAPON_PI_FIVEDOCEFLAY",
		"WEAPON_PISTOLMK2_CHRIS",
		"WEAPON_PI_FIVEELEVENFLAY",
		"WEAPON_PI_PISTOLDEMOFLAY",
		"WEAPON_PI_FIVEVECNAFLAY",
		"WEAPON_FIVE_STRANGERTHINGS",
		"WEAPON_FIVECOSMOFLAY",
		"WEAPON_FIVEMAGMAFLAY",
		"WEAPON_FIVETOMMY",
		"WEAPON_FIVEWANDA",
		"WEAPON_INVEJADIVERTIDAMENTE",
		-- "WEAPON_PISTOLMK2_GOLDSTORM",
		-- "WEAPON_PISTOLMK2_GREENSTORM",
		-- "WEAPON_TIGER_PISTOL",
		"WEAPON_EYES",
		"WEAPON_PENHASHOP_M16_FIRE",
		"WEAPON_EO_ASSAULTSMG_AKSA",
		"WEAPON_G36_PHIIL_FLAY",
		"WEAPON_EO_STORM_PISTOL"
		
	},
	["WEAPON_MUSKET_AMMO"] = {
		"WEAPON_MUSKET",
		"WEAPON_SAUER"
	},
	["WEAPON_PETROLCAN_AMMO"] = {
		"WEAPON_PETROLCAN"
	}
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- RECHARGECHECK
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.InfoWeapon(ammoType)
	local weaponAmmo = 0
	local weaponHash = nil
	local Ped = PlayerPedId()
	local weaponStatus = false

	if weaponAmmos[ammoType] then
		weaponAmmo = GetAmmoInPedWeapon(Ped, Weapon)

		for _, v in pairs(weaponAmmos[ammoType]) do
			if Weapon == v then
				weaponHash = Weapon
				weaponStatus = true
				break
			end
		end
	end

	return weaponStatus, weaponHash, weaponAmmo
end

function Soul.InfoWeaponAmmo()
	while not isWeaponSkinReady() do 
		Wait(100)
	end 

	local Ped = PlayerPedId()

	return GetAmmoInPedWeapon(Ped, Weapon)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- RELOADING
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Reloading(Hash,Ammo)
	while TakeWeapon or StoreWeapon do
		Wait(100)
	end

	while not isWeaponSkinReady() do
		Wait(100)
	end

	local debugId = scheduleDebugRow('Soul.Reloading')

	AddAmmoToPed(PlayerPedId(),Hash,Ammo)
	Actived = true

	createDebugRow(debugId, 'Soul.Reloading completed, hash=' .. tostring(Hash) .. ', addedAmmo=' .. tostring(Ammo))
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADSTOREWEAPON
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		local TimeDistance = 999

		if Actived and Weapon ~= "" and not isPlayingEvent() and isWeaponSkinReady() then
			TimeDistance = 10

			local Ped = PlayerPedId()
			local Ammo = GetAmmoInPedWeapon(Ped, Weapon)

			if GetGameTimer() >= Reloaded and IsPedReloading(Ped) then
				vSERVER._PreventWeapons(Weapon, Ammo)
				Reloaded = GetGameTimer() + 100
			end

			if Ammo <= 0 or (Weapon == "WEAPON_PETROLCAN" and Ammo <= 135 and IsPedShooting(Ped)) or IsPedSwimming(Ped) then
				local pedShootingState = IsPedShooting(Ped)
				local pedSwimmingState = IsPedSwimming(Ped)

				createDebugRow('threadStoreWeapon', 'cleanup triggered, weapon=' .. tostring(Weapon) .. ', ammo=' .. tostring(Ammo) .. ', types=' .. tostring(Types) .. ', isShooting=' .. tostring(pedShootingState) .. ', isSwimming=' .. tostring(pedSwimmingState))
				
				if Types ~= "" then
					vSERVER._RemoveThrowing(Types)
				else
					vSERVER._PreventWeapons(Weapon, Ammo)
				end

				CleanWeapons(true)
			end
		end

		Wait(TimeDistance)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLANDESTINE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Clandestine()
	local Ped = PlayerPedId()
	local Coords = GetEntityCoords(Ped)
	local Clandestines = vec3(-471.87,6287.56,13.63)

	if #(Coords - Clandestines) <= 5 then
		return true
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKFOUNTAIN
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.checkFountain()
	local Ped = PlayerPedId()
	local Coords = GetEntityCoords(Ped)

	if DoesObjectOfTypeExistAtCoords(Coords, 0.7, GetHashKey("prop_watercooler"), true) or DoesObjectOfTypeExistAtCoords(Coords, 0.7, GetHashKey("prop_watercooler_dark"), true) then
		return true, "fountain"
	end

	if IsEntityInWater(Ped) then
		return true, "floor"
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADRELOCATES
-----------------------------------------------------------------------------------------------------------------------------------------
local AdreLocates = {
	{ -471.94,6287.48,14.63,4 }
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADREDISTANCE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.AdreDistance()
	local Ped = PlayerPedId()
	local Coords = GetEntityCoords(Ped)

	for k, v in pairs(AdreLocates) do
		local Distance = #(Coords - vec3(v[1], v[2], v[3]))
		if Distance <= v[4] then
			return true
		end
	end

	return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- FIRECRACKER
-----------------------------------------------------------------------------------------------------------------------------------------
local Firecracker = GetGameTimer()
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKCRACKER
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.checkCracker()
	return GetGameTimer() <= Firecracker and true or false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- FIRECRACKER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:Firecracker")
AddEventHandler("inventory:Firecracker", function()
	if LoadPtfxAsset("scr_indep_fireworks") then
		Firecracker = GetGameTimer() + (5 * 60000)

		local Explosive = 25
		local Ped = PlayerPedId()
		local Coords = GetOffsetFromEntityInWorldCoords(Ped, 0.0, 0.6, 0.0)
		local Progression, Network = vRPS.CreateObject("ind_prop_firework_03", Coords["x"], Coords["y"], Coords["z"])
		if Progression then
			local Entity = LoadNetwork(Network)
			if Entity then
				FreezeEntityPosition(Entity, true)
				PlaceObjectOnGroundProperly(Entity)
				SetModelAsNoLongerNeeded("ind_prop_firework_03")
			end

			Wait(8000)

			repeat
				Wait(2000)
				Explosive = Explosive - 1
				UseParticleFxAssetNextCall("scr_indep_fireworks")
				StartNetworkedParticleFxNonLoopedAtCoord("scr_indep_firework_trailburst", Coords["x"], Coords["y"], Coords["z"], 0.0, 0.0, 0.0, 2.5, false, false, false, false)
			until Explosive <= 0

			TriggerServerEvent("DeleteObject", Network)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- WATER
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Water()
	return IsEntityInWater(PlayerPedId())
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DROPS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:Drops")
AddEventHandler("inventory:Drops",function(Table)
	Drops = Table
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DROPSREMOVER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:DropsRemover")
AddEventHandler("inventory:DropsRemover",function(Number)
	if Drops and Drops[Number] then
		Drops[Number] = nil
	end
end)

RegisterNetEvent("inventory:dropRemoveBatch", function(expiredDrops)
    if Drops then
        for i = 1, #expiredDrops do
            local Number = expiredDrops[i]
            if Drops[Number] then
                Drops[Number] = nil
            end
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DROPSATUALIZAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:DropsAtualizar")
AddEventHandler("inventory:DropsAtualizar",function(Number,Amount)
	if Drops and Drops[Number] then
		Drops[Number][3] = Amount
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DROPSADICIONAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:DropsAdicionar")
AddEventHandler("inventory:DropsAdicionar",function(Number,Table)
	Drops[Number] = Table
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DROPS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Drops",function(Data,Callback)  
	if not TakeWeapon and not StoreWeapon and MumbleIsConnected() then
		local Ped = PlayerPedId()
		local Coords = GetEntityCoords(Ped)
		local _,Z = GetGroundZFor_3dCoord(Coords["x"],Coords["y"],Coords["z"])
		vSERVER._Drops(Data["item"],Data["slot"],Data["amount"],Coords["x"],Coords["y"],Z)
	end

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADDROPS
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		local TimeDistance = 999
		local Ped = PlayerPedId()
		if not IsPedInAnyVehicle(Ped) and Drops then
			local Coords = GetEntityCoords(Ped)

			for _,v in pairs(Drops) do
				local Distance = #(Coords - vec3(v[8][1],v[8][2],v[8][3]))
				if Distance <= 50 then
					TimeDistance = 1
					DrawMarker(21,v[8][1],v[8][2],v[8][3] + 0.25,0.0,0.0,0.0,0.0,180.0,0.0,0.20,0.20,0.20,86,196,242,100,0,0,0,1)
				end
			end
		end

		Wait(TimeDistance)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY
-----------------------------------------------------------------------------------------------------------------------------------------
local cooldowns = {}
function SetCooldown(name, time, hits)
    local currentTime = GetGameTimer()
    if cooldowns[name] then
        if hits then
            cooldowns[name].hit += 1
            if cooldowns[name].hit >= hits then
                if cooldowns[name].time > currentTime then
                    TriggerEvent("Notify", "amarelo", "Aguarde " .. math.ceil((cooldowns[name].time - currentTime) / 1000) .. " segundos para executar a ação novamente.", 5000)
                    return true
                else
                    cooldowns[name] = nil
                end
            end
        else
            if cooldowns[name].time > currentTime then
                TriggerEvent("Notify", "amarelo", "Aguarde " .. math.ceil((cooldowns[name].time - currentTime) / 1000) .. " segundos para executar a ação novamente.", 5000)
                return true
            else
                cooldowns[name] = nil
            end
        end
    else
        cooldowns[name] = { time = currentTime + time, hit = 1 }
    end

    return false
end

RegisterNUICallback("Inventory",function(Data,Callback)
	local Inventory,Weight,MaxWeight = vSERVER.Inventory()
	if Inventory then
		local DropList = {}
		local Ped = PlayerPedId()
		if not IsPedInAnyVehicle(Ped) and Drops then
			local Coords = GetEntityCoords(Ped)

			for Index,v in pairs(Drops) do
				local Distance = #(vec3(Coords["x"],Coords["y"],Coords["z"] - 1.0) - vec3(v[8][1],v[8][2],v[8][3]))
				if Distance <= 0.9 then
					DropList[#DropList + 1] = v
				end
			end
		end

		Callback({ Inventory = Inventory, Drops = DropList, Weight = Weight, MaxWeight = MaxWeight })
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PICKUP
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Pickup",function(Data,Callback)
	if MumbleIsConnected() then
		vSERVER._Pickup(Data["id"],Data["route"],Data["target"],Data["amount"])
	end

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:EXPLODETYRES
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:explodeTyres")
AddEventHandler("inventory:explodeTyres", function(Network, Plate, Tyre)
	if NetworkDoesNetworkIdExist(Network) then
		local Vehicle = NetToEnt(Network)
		if DoesEntityExist(Vehicle) then
			if GetVehicleNumberPlateText(Vehicle) == Plate then
				SetVehicleTyreBurst(Vehicle, Tyre, true, 1000.0)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TYRELIST
-----------------------------------------------------------------------------------------------------------------------------------------
local TyreList = {
	["wheel_lf"] = 0,
	["wheel_rf"] = 1,
	["wheel_lm"] = 2,
	["wheel_rm"] = 3,
	["wheel_lr"] = 4,
	["wheel_rr"] = 5
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- TYRESTATUS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.tyreStatus()
	local Ped = PlayerPedId()
	if not IsPedInAnyVehicle(Ped) then
		local Vehicle = vRP.ClosestVehicle(7)
		if IsEntityAVehicle(Vehicle) then
			local Coords = GetEntityCoords(Ped)

			for Index, Tyre in pairs(TyreList) do
				local Selected = GetEntityBoneIndexByName(Vehicle, Index)
				if Selected ~= -1 then
					local CoordsWheel = GetWorldPositionOfEntityBone(Vehicle, Selected)
					if #(Coords - CoordsWheel) <= 1.0 and GetTyreHealth(Vehicle, Tyre) ~= 1000.0 then
						return Vehicle, Tyre, VehToNet(Vehicle), GetVehicleNumberPlateText(Vehicle)
					end
				end
			end
		end
	end

	return false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- TYREHEALTH
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.tyreHealth(Network,Tyre)
	if NetworkDoesNetworkIdExist(Network) then
		local Vehicle = NetToEnt(Network)
		if DoesEntityExist(Vehicle) then
			return GetTyreHealth(Vehicle,Tyre)
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- OBJECTEXIST
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.ObjectExists(Coords,Hash)
	return DoesObjectOfTypeExistAtCoords(Coords["x"],Coords["y"],Coords["z"],0.35,Hash,true)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKINTERIOR
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.CheckInterior()
	local Ped = PlayerPedId()
	return GetInteriorFromEntity(Ped) ~= 0
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:LISTEN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:Listen")
AddEventHandler("inventory:Listen", function(Number)
	if Listening then
		TriggerEvent("Notify", "important", "Saiu da frequência <b>" .. Number .. "</b>.", "Atenção", 5000)
		TriggerEvent("sounds:Private", "radiooff", 1.0)
		exports["pma-voice"]:removePlayerFromRadio()
		TriggerEvent("hud:Radio", "Offline")
		TriggerEvent("radio:outServers")
		Listening = false
	else
		TriggerEvent("Notify", "sucess", "Entrou na frequência <b>" .. Number .. "</b>.", "Sucesso", 5000)
		TriggerEvent("sounds:Private", "radioon", 0.5)
		exports["pma-voice"]:setRadioChannel(Number)
		TriggerEvent("hud:Radio", Number)
		Listening = true
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKMODS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.CheckMods(Vehicle, Mod)
	return GetNumVehicleMods(Vehicle, Mod) - 1
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKCAR
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.CheckCar(Vehicle)
	local Model = GetEntityModel(Vehicle)
	return IsThisModelACar(Model)
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- ACTIVEMODS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.ActiveMods(Vehicle, Plate, Mod, Number)
	if NetworkDoesNetworkIdExist(Vehicle) then
		local Vehicle = NetToEnt(Vehicle)
		if DoesEntityExist(Vehicle) then
			if GetVehicleNumberPlateText(Vehicle) == Plate then
				SetVehicleMod(Vehicle, Mod, Number)
			end
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ENTIITYCOORDSZ
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.EntityCoordsZ()
	local Ped = PlayerPedId()
	local Coords = GetEntityCoords(Ped)
	local _,GroundZ = GetGroundZFor_3dCoord(Coords["x"],Coords["y"],Coords["z"])

	return vec3(Coords["x"],Coords["y"],GroundZ)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- OPENSKINS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback('OpenSkins', function(data, cb)
    ExecuteCommand("skins")
    cb('ok')
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- OPENDONATIONS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback('OpenDonations', function(data, cb)
    TriggerEvent('openDonationUrl')
    cb('ok')
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- OPENCOLLECTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback('OpenCollections', function(data, cb)
    TriggerEvent('dnc:collections:open', 'collections')
    cb('ok')
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- OPENLEADERBOARD
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback('OpenLeaderboard', function(data, cb)
    ExecuteCommand("leaderboard")
    cb('ok')
end)
-------------------
RegisterNetEvent("inventory:useFlanela")
AddEventHandler("inventory:useFlanela", function()
    local ped = PlayerPedId()

    if IsPedInAnyVehicle(ped, false) then
        TriggerEvent("Notify", "amarelo", "Saia do veículo para usar a flanela!", 5000)
        return
    end

    local vehicle = vRP.ClosestVehicle(7)
    
    if not vehicle or vehicle == 0 then
        TriggerEvent("Notify", "amarelo", "Nenhum veículo próximo!", 5000)
        return
    end

    local netId = VehToNet(vehicle)

    if not netId then
        TriggerEvent("Notify", "amarelo", "Erro ao processar o veículo!", 5000)
        return
    end

    if LocalPlayer.state.Buttons then
        TriggerEvent("Notify", "amarelo", "Você já está limpando um veículo!", 5000)
        return
    end

    LocalPlayer.state.Buttons = true
    TriggerEvent("inventory:Close")
    TriggerEvent("Progress", "Limpando veículo...", 10000)

    local dict = "amb@world_human_maid_clean@"
    local anim = "base"
    local prop = "prop_sponge_01"
    local bone = 28422
    local offX, offY, offZ = 0.0, -0.01, 0.0
    local rotX, rotY, rotZ = 90.0, 0.0, 0.0

    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(10)
    end

    local coord = GetEntityCoords(ped)
    local obj = CreateObject(GetHashKey(prop), coord.x, coord.y, coord.z + 0.2, true, true, true)

    AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, bone), offX, offY, offZ, rotX, rotY, rotZ, true, true, false, true, 1, true)

    TaskPlayAnim(ped, dict, anim, 8.0, 8.0, -1, 49, 0, false, false, false)

    SetTimeout(10000, function()
        TriggerServerEvent("CleanVehicle", netId)

        StopAnimTask(ped, dict, anim, 1.0)
        DeleteObject(obj)

        LocalPlayer.state.Buttons = false

        -- Notificar o jogador que o veículo foi limpo
        TriggerEvent("Notify", "verde", "Veículo limpo com sucesso!", 5000)
    end)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
ScubaMask = nil
ScubaTank = nil
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:SCUBAREMOVE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:ScubaRemove")
AddEventHandler("inventory:ScubaRemove",function()
	if ScubaMask and DoesEntityExist(ScubaMask) then
		TriggerServerEvent("DeleteObject",ObjToNet(ScubaMask))
		ScubaMask = nil
	end

	if ScubaTank and DoesEntityExist(ScubaTank) then
		TriggerServerEvent("DeleteObject",ObjToNet(ScubaTank))
		ScubaTank = nil
	end

	SetEnableScuba(PlayerPedId(),false)
	SetPedMaxTimeUnderwater(PlayerPedId(),10.0)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:SCUBA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:Scuba")
AddEventHandler("inventory:Scuba",function()
	if ScubaMask or ScubaTank then
		TriggerEvent("inventory:ScubaRemove")
	else
		local Ped = PlayerPedId()
		local Coords = GetEntityCoords(Ped)

		local Network = vRPS.CreateObject("p_s_scuba_tank_s",Coords["x"],Coords["y"],Coords["z"])
		if Network then
			ScubaTank = LoadNetwork(Network)
			if ScubaTank then
				AttachEntityToEntity(ScubaTank,Ped,GetPedBoneIndex(Ped,24818),-0.28,-0.24,0.0,180.0,90.0,0.0,true,true,false,true,2,true)
				SetModelAsNoLongerNeeded("p_s_scuba_tank_s")
				SetEntityLodDist(ScubaTank,0xFFFF)
			end
		end

		local Network = vRPS.CreateObject("p_s_scuba_mask_s",Coords["x"],Coords["y"],Coords["z"])
		if Network then
			ScubaMask = LoadNetwork(Network)
			if ScubaMask then
				AttachEntityToEntity(ScubaMask,Ped,GetPedBoneIndex(Ped,12844),0.0,0.0,0.0,180.0,90.0,0.0,true,true,false,true,2,true)
				SetModelAsNoLongerNeeded("p_s_scuba_mask_s")
				SetEntityLodDist(ScubaMask,0xFFFF)
			end
		end

		SetEnableScuba(Ped,true)
		SetPedMaxTimeUnderwater(Ped,9999.0)
	end
end)

RegisterNetEvent("player:VehicleDoors")
AddEventHandler("player:VehicleDoors", function(netId, action)
    local vehicle = NetToVeh(netId)
    if DoesEntityExist(vehicle) then
        if action == "open" then
            SetVehicleDoorOpen(vehicle, 5, false, false) -- 5 = trunk
        elseif action == "close" then
            SetVehicleDoorShut(vehicle, 5, false)
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- WET ITEMS DETECTION
-----------------------------------------------------------------------------------------------------------------------------------------
-- local eventCacheIlegal = { state = false, updatedAt = 0 }
-- CheckIlegal = function()
--     local timeNow = GetGameTimer()

--     if timeNow > (eventCacheIlegal.updatedAt + 5000) then
--         eventCacheIlegal.state = vSERVER.InIlegal()
--         eventCacheIlegal.updatedAt = timeNow
--     end

--     return eventCacheIlegal.state
-- end

CreateThread(function()
	local wasInWater = false
	while true do
		local ped = PlayerPedId()
		if IsEntityInWater(ped) and (IsPedSwimming(ped) or IsPedSwimmingUnderWater(ped)) then
			if not wasInWater then
				wasInWater = true
				TriggerServerEvent("inventory:PlayerInWater")
			end
		else
			wasInWater = false
		end
		Wait(1000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RTX WATER ACTIVITIES: EXECUTE COMMAND
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("rtx_wateractivities:ExecuteCommand")
AddEventHandler("rtx_wateractivities:ExecuteCommand", function(command)
	if command then
		ExecuteCommand(command)
	end
end)
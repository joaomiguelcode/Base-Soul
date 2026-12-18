local Tunnel = module("vrp", "lib/Tunnel")

local lightsSrv = Tunnel.getInterface("lights")

local isOpen = false
local placedRegistry = {}
local activeSlotsByRowKey = {}
local panelFilterInventoryItem = nil

-----------------------------------------------------------------------------------------------------------------------------------------
-- GETCOORDSFROMCAM
-----------------------------------------------------------------------------------------------------------------------------------------
local function GetCoordsFromCam(distance, coords)
	local rotation = GetGameplayCamRot()
	local adjustedRotation = vec3((math.pi / 180) * rotation["x"], (math.pi / 180) * rotation["y"], (math.pi / 180) * rotation["z"])
	local direction = vec3(
		-math.sin(adjustedRotation[3]) * math.abs(math.cos(adjustedRotation[1])),
		math.cos(adjustedRotation[3]) * math.abs(math.cos(adjustedRotation[1])),
		math.sin(adjustedRotation[1])
	)

	return vec3(coords[1] + direction[1] * distance, coords[2] + direction[2] * distance, coords[3] + direction[3] * distance)
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- DICAS DE POSICIONAMENTO
-----------------------------------------------------------------------------------------------------------------------------------------
local function setPlacementHintsVisible(visible)
	SendNUIMessage({
		action = "placementHints",
		show = visible and true or false,
	})
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- OBJECTCOORDS
-----------------------------------------------------------------------------------------------------------------------------------------
local function objectCoords(model)
	local ped = PlayerPedId()
	local objectProgress = true
	local aplicationObject = false
	local mHash = GetHashKey(model)

	RequestModel(mHash)
	while not HasModelLoaded(mHash) do
		Wait(1)
	end

	local coords = GetEntityCoords(ped)
	local pedHeading = GetEntityHeading(ped)
	local newObject = CreateObject(mHash, coords["x"], coords["y"], coords["z"], false, false, false)
	SetEntityCollision(newObject, false, false)
	SetEntityHeading(newObject, pedHeading)
	SetEntityAlpha(newObject, 100, false)

	setPlacementHintsVisible(true)

	while objectProgress do
		ped = PlayerPedId()
		local cam = GetGameplayCamCoord()
		local handle = StartExpensiveSynchronousShapeTestLosProbe(cam, GetCoordsFromCam(10.0, cam), -1, ped, 4)
		local _, _, hitCoords = GetShapeTestResult(handle)

		SetEntityCoordsNoOffset(newObject, hitCoords["x"], hitCoords["y"], hitCoords["z"], true, 0, 0)

		if IsControlJustPressed(1, 38) then
			aplicationObject = true
			objectProgress = false
		end

		if IsControlJustPressed(1, 49) then
			objectProgress = false
		end

		if IsControlJustPressed(1, 180) then
			local headObject = GetEntityHeading(newObject)
			SetEntityHeading(newObject, headObject + 2.5)
		end

		if IsControlJustPressed(1, 181) then
			local headObject = GetEntityHeading(newObject)
			SetEntityHeading(newObject, headObject - 2.5)
		end

		Wait(1)
	end

	setPlacementHintsVisible(false)

	local headObject = GetEntityHeading(newObject)
	local coordsObject = GetEntityCoords(newObject)

	DeleteEntity(newObject)

	local newCoords = {
		["x"] = coordsObject["x"],
		["y"] = coordsObject["y"],
		["z"] = coordsObject["z"],
	}

	return aplicationObject, newCoords, headObject
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- NUI
-----------------------------------------------------------------------------------------------------------------------------------------
local function closeNui()
	if not isOpen then
		return
	end
	isOpen = false
	panelFilterInventoryItem = nil
	SetNuiFocus(false, false)
	SendNUIMessage({ action = "close" })
end

local function rowKeyOf(L)
	return (L and L.key) or (L and L.id)
end

local function lightHasActiveSlots(rowKey)
	local stack = activeSlotsByRowKey[rowKey]
	return stack and #stack > 0
end

local function pushPlacedSlot(rowKey, slotKey)
	if not activeSlotsByRowKey[rowKey] then
		activeSlotsByRowKey[rowKey] = {}
	end
	table.insert(activeSlotsByRowKey[rowKey], slotKey)
end

local function popAndRemoveLight(rowKey)
	local stack = activeSlotsByRowKey[rowKey]
	if not stack or #stack == 0 then
		return false
	end
	local slotKey = table.remove(stack, #stack)
	placedRegistry[slotKey] = nil
	TriggerEvent("objects:Remover", slotKey)
	return true
end

local function buildLightsPayload(filterInventoryItem)
	local list = {}
	for _, L in ipairs(Config.Lights) do
		if not filterInventoryItem or L.inventoryItem == filterInventoryItem then
			local rowKey = rowKeyOf(L)
			list[#list + 1] = {
				id = rowKey,
				label = L.label,
				image = L.image,
				active = lightHasActiveSlots(rowKey),
			}
		end
	end
	return list
end

local function refreshOpenNuiLights()
	if isOpen then
		SendNUIMessage({
			action = "updateLights",
			lights = buildLightsPayload(panelFilterInventoryItem),
		})
	end
end

local function tryOpenPanel(filterInventoryItem)
	if isOpen then
		return
	end

	local allowed = lightsSrv.canOpen()
	if not allowed then
		TriggerEvent("Notify", "negado", "Você não tem permissão para usar o painel de luzes.")
		return
	end

	local payload = buildLightsPayload(filterInventoryItem)
	if filterInventoryItem and #payload == 0 then
		TriggerEvent("Notify", "negado", "Este item não corresponde a nenhuma luz configurada.")
		return
	end

	panelFilterInventoryItem = filterInventoryItem
	isOpen = true
	SetNuiFocus(true, true)
	SendNUIMessage({
		action = "open",
		lights = payload,
	})
end

RegisterNUICallback("close", function(_, cb)
	closeNui()
	cb({ ok = true })
end)

local function findLightDefByRowKey(rowKey)
	if not rowKey or type(rowKey) ~= "string" then
		return nil
	end
	for _, L in ipairs(Config.Lights) do
		if rowKeyOf(L) == rowKey then
			return L
		end
	end
	return nil
end

local function registerPlacedObject(def, coords, heading)
	local Number = 0
	repeat
		Number = Number + 1
	until placedRegistry[tostring(Number)] == nil

	local entry = {
		x = mathLength(coords["x"]),
		y = mathLength(coords["y"]),
		z = mathLength(coords["z"]),
		h = heading,
		object = def.model,
		item = def.inventoryItem,
		Distance = def.distance or 50,
		mode = def.mode or "1",
	}

	local slotKey = tostring(Number)
	placedRegistry[slotKey] = entry
	pushPlacedSlot(rowKeyOf(def), slotKey)
	TriggerEvent("objects:Adicionar", slotKey, entry)
end

RegisterNUICallback("pick", function(data, cb)
	closeNui()
	cb({ ok = true })

	local rowKey = data and data.id
	if not rowKey or type(rowKey) ~= "string" then
		return
	end

	Wait(150)

	local def = findLightDefByRowKey(rowKey)
	if not def or not def.model then
		return
	end

	local application, coords, heading = objectCoords(def.model)
	if application then
		registerPlacedObject(def, coords, heading)
	end
end)

RegisterNUICallback("remove", function(data, cb)
	local rowKey = data and data.id
	if not rowKey or type(rowKey) ~= "string" then
		cb({ ok = false })
		return
	end

	if not findLightDefByRowKey(rowKey) then
		cb({ ok = false })
		return
	end

	if popAndRemoveLight(rowKey) then
		refreshOpenNuiLights()
		cb({ ok = true })
	else
		cb({ ok = false })
	end
end)

RegisterCommand(Config.Command, function()
	tryOpenPanel(nil)
end, false)

RegisterNetEvent("lights:OpenMenuForItem")
AddEventHandler("lights:OpenMenuForItem", function(inventoryItem)
	if inventoryItem ~= nil and type(inventoryItem) ~= "string" then
		inventoryItem = nil
	end
	tryOpenPanel(inventoryItem)
end)

exports("OpenLightsMenu", function(filterInventoryItem)
	if filterInventoryItem ~= nil and type(filterInventoryItem) ~= "string" then
		filterInventoryItem = nil
	end
	tryOpenPanel(filterInventoryItem)
end)

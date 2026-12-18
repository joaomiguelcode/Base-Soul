local debugRowBuffer = {}
local debugRowSequence = 0
local debugPendingSchedules = {}
local debugPendingSequence = 0
local debugLastFlushGameTimer = 0
local debugHasFlushedAtLeastOnce = false

local DEBUG_FLUSH_COOLDOWN_MS = 30000

local function getCurrentGameTimerSeconds()
	return GetGameTimer() // 1000
end

local function captureWeaponAmmoSnapshot()
	local ped = PlayerPedId()
	local selectedHash = GetSelectedPedWeapon(ped)
	local selectedAmmo = GetAmmoInPedWeapon(ped, selectedHash)

	local inventoryState = nil

	if getInventoryStateForDebug ~= nil then
		inventoryState = getInventoryStateForDebug()
	end

	local globalWeaponName = inventoryState and inventoryState.weaponName or ''
	local globalWeaponAmmo = 0

	if globalWeaponName ~= '' then
		globalWeaponAmmo = GetAmmoInPedWeapon(ped, globalWeaponName)
	end

	local isActived = inventoryState and inventoryState.isActived == true
	local takeWeaponInProgress = inventoryState and inventoryState.takeWeaponInProgress == true
	local storeWeaponInProgress = inventoryState and inventoryState.storeWeaponInProgress == true
	local currentTypes = inventoryState and inventoryState.currentTypes or ''
	local usablesCount = inventoryState and inventoryState.usablesCount or 0

	local skinReady = true
	
	if isWeaponSkinReady ~= nil then
		skinReady = isWeaponSkinReady()
	end

	return {
		selectedHash = selectedHash,
		selectedAmmo = selectedAmmo,
		globalWeaponName = globalWeaponName,
		globalWeaponAmmo = globalWeaponAmmo,
		isActived = isActived,
		takeWeaponInProgress = takeWeaponInProgress,
		storeWeaponInProgress = storeWeaponInProgress,
		currentTypes = currentTypes,
		usablesCount = usablesCount,
		weaponSkinReady = skinReady
	}
end

local function formatSnapshotInline(snapshot)
	return 'selectedHash=' .. snapshot.selectedHash
		.. ', selectedAmmo=' .. snapshot.selectedAmmo
		.. ', globalWeapon=' .. snapshot.globalWeaponName
		.. ', globalAmmo=' .. snapshot.globalWeaponAmmo
		.. ', isActived=' .. tostring(snapshot.isActived)
		.. ', takeWeaponInProgress=' .. tostring(snapshot.takeWeaponInProgress)
		.. ', storeWeaponInProgress=' .. tostring(snapshot.storeWeaponInProgress)
		.. ', types=' .. snapshot.currentTypes
		.. ', usables=' .. snapshot.usablesCount
		.. ', weaponSkinReady=' .. tostring(snapshot.weaponSkinReady)
end

local function appendRowToBuffer(category, message)
	debugRowSequence = debugRowSequence + 1

	debugRowBuffer[#debugRowBuffer + 1] = {
		seq = debugRowSequence,
		gameTimer = getCurrentGameTimerSeconds(),
		category = category,
		message = message
	}
end

local function showNotification(noticeKind, text)
	TriggerEvent('Notify', noticeKind, text, 5000)
end

local function isFlushOnCooldown()
	if not debugHasFlushedAtLeastOnce then
		return false
	end
	return (GetGameTimer() - debugLastFlushGameTimer) < DEBUG_FLUSH_COOLDOWN_MS
end

local function getFlushCooldownRemainingSeconds()
	local remainingMs = DEBUG_FLUSH_COOLDOWN_MS - (GetGameTimer() - debugLastFlushGameTimer)
	return math.ceil(remainingMs / 1000)
end

function scheduleDebugRow(category)
	debugPendingSequence = debugPendingSequence + 1
	local pendingId = debugPendingSequence
	debugPendingSchedules[pendingId] = {
		scheduledAt = getCurrentGameTimerSeconds(),
		category = category,
		snapshotBefore = captureWeaponAmmoSnapshot()
	}
	return pendingId
end

function createDebugRow(categoryOrScheduleId, message)
	if type(categoryOrScheduleId) == 'number' then
		local pendingEntry = debugPendingSchedules[categoryOrScheduleId]
		if not pendingEntry then return end
		debugPendingSchedules[categoryOrScheduleId] = nil
		local snapshotAfter = captureWeaponAmmoSnapshot()
		local finalizedAt = getCurrentGameTimerSeconds()
		local beforeInline = formatSnapshotInline(pendingEntry.snapshotBefore)
		local afterInline = formatSnapshotInline(snapshotAfter)
		local fullMessage = '[' .. pendingEntry.scheduledAt .. '→' .. finalizedAt .. '] ' .. message .. ' | before: ' .. beforeInline .. ' | after: ' .. afterInline
		appendRowToBuffer(pendingEntry.category, fullMessage)
	else
		local snapshot = captureWeaponAmmoSnapshot()
		local snapshotInline = formatSnapshotInline(snapshot)
		local fullMessage = '[' .. getCurrentGameTimerSeconds() .. '] ' .. message .. ' | ' .. snapshotInline
		appendRowToBuffer(categoryOrScheduleId, fullMessage)
	end
end

function clearDebug()
	debugRowBuffer = {}
	debugRowSequence = 0
	debugPendingSchedules = {}
	debugPendingSequence = 0
end

RegisterCommand('muni', function()
	if isFlushOnCooldown() then
		local remainingSeconds = getFlushCooldownRemainingSeconds()

		return showNotification('negado', 'Aguarde ' .. remainingSeconds .. ' segundos para enviar novamente')
	end

	local bufferSize = #debugRowBuffer

	if bufferSize == 0 then
		return showNotification('aviso', 'Nenhum debug capturado para enviar')
	end

	local payload = { events = debugRowBuffer }

	clearDebug()

	debugLastFlushGameTimer = GetGameTimer()
	debugHasFlushedAtLeastOnce = true

	TriggerLatentServerEvent('inventory:debugUpload', 50000, payload)

	showNotification('sucesso', 'Debug enviado ao servidor (' .. bufferSize .. ' eventos)')
end, false)
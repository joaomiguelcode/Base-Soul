local DEBUG_OUTPUT_DIRECTORY = '.debug'

local function buildDebugPayload(passport, sourceId, eventList)
	return {
		passport = passport,
		source = sourceId,
		receivedAt = os.time(),
		events = eventList
	}
end

local function buildDebugFilename(passport)
	return DEBUG_OUTPUT_DIRECTORY .. '/' .. passport .. '_' .. os.time() .. '.json'
end

local function persistDebugPayloadToFile(passport, payload)
	local encodedPayload = json.encode(payload)
	local outputFilename = buildDebugFilename(passport)

	SaveResourceFile(GetCurrentResourceName(), outputFilename, encodedPayload, -1)
end

RegisterNetEvent('inventory:debugUpload')
AddEventHandler('inventory:debugUpload', function(payload)
	local sourceId = source
	local passport = vRP.Passport(sourceId)
	if not passport then return end
	if not payload or not payload.events then return end
	local debugPayload = buildDebugPayload(passport, sourceId, payload.events)
	persistDebugPayloadToFile(passport, debugPayload)
end)

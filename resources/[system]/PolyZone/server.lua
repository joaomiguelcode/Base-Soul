local eventPrefix = '__PolyZone__:'

function triggerZoneEvent(eventName, ...)
  local source = source
  if source and not exports.admin:checkAndRegisterEventUsage(source, 'PolyZone:TriggerZoneEvent') then
      return
  end

  TriggerClientEvent(eventPrefix .. eventName, -1, ...)
end

RegisterServerEvent("PolyZone:TriggerZoneEvent")
AddEventHandler("PolyZone:TriggerZoneEvent", triggerZoneEvent)

exports("TriggerZoneEvent", triggerZoneEvent)
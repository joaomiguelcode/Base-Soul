local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

registerTunnel = {}
Tunnel.bindInterface(GetCurrentResourceName(), registerTunnel)
vTunnel = Tunnel.getInterface(GetCurrentResourceName())

local Active = false
local Status = false

registerTunnel.TaskBar = function(repeatCount, time)
  local Seconds = 0

  if Active then
    return
  end

  SendNUIMessage({ action = 'init', repeatCount = repeatCount, time = time })
  SetNuiFocus(true, true)

  Active = true

  while Active do
    Citizen.Wait(100)
  end
  
  return Status
end
exports("task", registerTunnel.TaskBar)

RegisterNUICallback('fail', function(data,cb)
  Active = false
  Status = false
  SendNUIMessage({ action = 'close' })
  SetNuiFocus(false, false)
  cb(true)
end)

RegisterNUICallback('success', function(data,cb)
  Active = false
  Status = true
  SendNUIMessage({ action = 'close' })
  SetNuiFocus(false, false)
  cb(true)
end)

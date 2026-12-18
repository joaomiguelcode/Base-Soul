local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

registerTunnel = {}
Tunnel.bindInterface(GetCurrentResourceName(), registerTunnel)
vTunnel = Tunnel.getInterface(GetCurrentResourceName())

exports("Taskbar", function(source, repeatCount, time)
  return vTunnel.TaskBar(source, repeatCount, time)
end)


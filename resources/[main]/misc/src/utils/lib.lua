local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")

vRPC = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")

vKEYBOARD = Tunnel.getInterface("keyboard")

vRPclient = vRPC

vRPReceiver = {}
Tunnel.bindInterface('misc',vRPReceiver)
vRPSend = Tunnel.getInterface("misc")
config = {}

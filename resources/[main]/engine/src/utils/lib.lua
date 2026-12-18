local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPC = Tunnel.getInterface("vRP")
CurrentResource = GetCurrentResourceName()

API = Tunnel.getInterface(CurrentResource)
APIC = {}
Tunnel.bindInterface(CurrentResource,APIC)
Config = {}
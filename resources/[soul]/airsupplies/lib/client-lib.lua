local Tunnel = module("vrp","lib/Tunnel")
cRP = {}
Tunnel.bindInterface(GetCurrentResourceName(),cRP)
vSERVER = Tunnel.getInterface(GetCurrentResourceName())
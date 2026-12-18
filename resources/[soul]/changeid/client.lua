local Tunnel = module("vrp","lib/Tunnel")

src = {}
Tunnel.bindInterface(GetCurrentResourceName(), src)

function src.inputDialog(title, rows) 
	return lib.inputDialog(title, rows)
end
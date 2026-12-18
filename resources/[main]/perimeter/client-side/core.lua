-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
vSERVER = Tunnel.getInterface("perimeter")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Blip = {}
local Perimeter = {}
local WasInside = false
-----------------------------------------------------------------------------------------------------------------------------------------
-- PERIMETER:DYNAMIC
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("perimeter:Dynamic",function()
	exports["dynamic"]:SubMenu("Perimetros","Visualizar/Gerenciar perimetros.","perimeter")
	exports["dynamic"]:AddButton("Adicionar","Demarcar novo local no mapa.","perimeter:New","","perimeter",true)

	local Perimeters = vSERVER.Perimeters()
	for Selected,v in pairs(Perimeters) do
		exports["dynamic"]:AddButton(v.Name,"Remover local demarcado no mapa.","perimeter:Remove",Selected,"perimeter",true)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PERIMETER:REMOVE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("perimeter:Remove")
AddEventHandler("perimeter:Remove",function(Selected)
	if Blip[Selected] then
		if DoesBlipExist(Blip[Selected]) then
			RemoveBlip(Blip[Selected])
		end

		Blip[Selected] = nil
	end
	
	if Perimeter[Selected] then
		Perimeter[Selected] = nil
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PERIMETER:ADD
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("perimeter:Add")
AddEventHandler("perimeter:Add",function(Selected,Table)
	Perimeter[Selected] = Table

	if not Blip[Selected] then
		Blip[Selected] = AddBlipForRadius(Table.Coords,Table.Distance + 0.0)
		SetBlipAlpha(Blip[Selected],100)
		SetBlipColour(Blip[Selected],1)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PERIMETER:LIST
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("perimeter:List")
AddEventHandler("perimeter:List",function(Table)
	for Selected,v in pairs(Blip) do
		if DoesBlipExist(v) then
			RemoveBlip(v)
		end
	end
	Blip = {}
	
	Perimeter = Table

	for Selected,v in pairs(Perimeter) do
		Blip[Selected] = AddBlipForRadius(v.Coords,v.Distance + 0.0)
		SetBlipAlpha(Blip[Selected],200)
		SetBlipColour(Blip[Selected],1)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADSYSTEM
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		local Ped = PlayerPedId()
		local Coords = GetEntityCoords(Ped)
		local InsideNow = false
		
		for Selected,v in pairs(Blip) do
			if Perimeter[Selected] and v and DoesBlipExist(v) then
				local BlipCoords = GetBlipCoords(v)
				if BlipCoords then
					local Distance = #(Coords - BlipCoords)
					if Distance <= Perimeter[Selected].Distance then
						InsideNow = true
					end
				end
			else
				if DoesBlipExist(v) then
					RemoveBlip(v)
				end
				Blip[Selected] = nil
			end
		end
		
		if InsideNow and not WasInside then
			TriggerEvent("Notify","important","Você entrou em uma área onde a circulação está restrita, pedimos que se dirija a um local autorizado ou siga as orientações para garantir sua segurança e a de todos, agradecemos pela compreensão.",10000)
		elseif not InsideNow and WasInside then
			TriggerEvent("Notify","sucesso","Você saiu de uma área onde a circulação estava restrita, agradecemos por seguir as orientações e garantir a segurança de todos, se precisar de mais informações estamos à disposição.",10000)
		end
		WasInside = InsideNow

		Wait(1000)
	end
end)
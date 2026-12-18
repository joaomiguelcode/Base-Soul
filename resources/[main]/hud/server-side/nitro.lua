RegisterServerEvent("hud:UpdateNitro", function(Network,Fuel)
	local Vehicle = NetworkGetEntityFromNetworkId(Network)
	if Vehicle and DoesEntityExist(Vehicle) then
		Entity(Vehicle).state:set("Nitro",Fuel,true)
	end
end)

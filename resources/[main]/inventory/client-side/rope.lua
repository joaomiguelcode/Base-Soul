-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:CARRY
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inventory:Carry")
AddEventHandler("inventory:Carry",function(OtherSource,Mode,Hancuff)
	local Ped = PlayerPedId()

	if Mode == "Attach" then
		local OtherServer = GetPlayerFromServerId(OtherSource)

		if Hancuff then
			AttachEntityToEntity(Ped,GetPlayerPed(OtherServer),11816,0.0,0.5,0.0,0.0,0.0,0.0,true,true,false,true,2,true)
		else
			AttachEntityToEntity(Ped,GetPlayerPed(OtherServer),0,0.20,0.12,0.63,0.5,0.5,0.0,false,false,false,false,2,false)
		end
	elseif Mode == "Detach" then
		DetachEntity(Ped,false,false)
	end
end)
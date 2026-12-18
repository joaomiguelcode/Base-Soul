local threadInVehicle = false

local function threadVehicle(veh, seat, model)
    CreateThread(function()
        while threadInVehicle do
            Wait(1000)
            if not IsPedInAnyVehicle(PlayerPedId()) then
                TriggerEvent("baseevents:vehicle", veh, seat, model,false)
                threadInVehicle = false
            end
        end
    end)
end

local function GetPedVehicleSeat(ped, vehicle)
	if not vehicle or not DoesEntityExist(vehicle) then
		vehicle = GetVehiclePedIsIn(ped, false)
	end
    for i=-2,GetVehicleMaxNumberOfPassengers(vehicle) do
        if(GetPedInVehicleSeat(vehicle, i) == ped) then return i end
    end
    return -2
end

AddEventHandler("gameEventTriggered", function(eventName, args)
	if eventName == "CEventNetworkPlayerEnteredVehicle" then
		if args[1] == PlayerId() and not threadInVehicle then
            local veh = args[2]
            local seat = GetPedVehicleSeat(PlayerPedId(), veh)
            local model = GetEntityModel(veh)
            TriggerEvent("baseevents:vehicle", veh, seat, model, true)
            threadInVehicle = true
            threadVehicle(veh, seat, model)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local inTowed = nil
local vehTower = nil
-----------------------------------------------------------------------------------------------------------------------------------------
-- TOWDRIVER:INVOKETOW
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("towdriver:invokeTow")
AddEventHandler("towdriver:invokeTow",function()
	local ped = PlayerPedId()
	local vehicle = GetLastDrivenVehicle()
	if IsVehicleModel(vehicle,GetHashKey("flatbed")) or IsVehicleModel(vehicle,GetHashKey("slamtruck")) or IsVehicleModel(vehicle,GetHashKey("UPFLATSUL")) or IsVehicleModel(vehicle,GetHashKey("UPFLATNORTE")) and not IsPedInAnyVehicle(ped) then
		local vehTowed = vRP.ClosestVehicle(10)

		if DoesEntityExist(vehicle) and DoesEntityExist(vehTowed) then
			local vehCoords01 = GetEntityCoords(vehicle)
			local vehCoords02 = GetEntityCoords(vehTowed)
			local vehDistance = #(vehCoords01 - vehCoords02)

			if vehDistance <= 15 then
				if inTowed then
					Entity(vehicle).state:set('tow', { tow = VehToNet(inTowed), mode = 'out'}, true)
					vehTower = nil
					inTowed = nil
				else
					if vehicle ~= vehTowed then
						RequestAnimDict("mini@repair")
						while not HasAnimDictLoaded("mini@repair") do
							Citizen.Wait(1)
						end

						vehTower = vehTowed
						LocalPlayer["state"]["Cancel"] = true
						TriggerEvent("sounds:Private","tow",0.5)
						TaskTurnPedToFaceEntity(ped,vehTowed,5000)
						LocalPlayer["state"]["Commands"] = true
						TaskPlayAnim(ped,"mini@repair","fixing_a_player",3.0,3.0,-1,50,0,0,0,0)

						Citizen.Wait(4500)

						inTowed = vehTowed
						LocalPlayer["state"]["Cancel"] = false
						LocalPlayer["state"]["Commands"] = false
						StopAnimTask(ped,"mini@repair","fixing_a_player",2.0)

						Entity(vehicle).state:set('tow', { tow = VehToNet(vehTowed), mode = 'in'}, true)
					end
				end
			else
				TriggerEvent("Notify","important","Reboque precisa estar próximo do veículo.",3000)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SYNCTOW
-----------------------------------------------------------------------------------------------------------------------------------------
AddStateBagChangeHandler('tow', nil, function(bagName, key, value)
	local entity = GetEntityFromStateBagName(bagName)

	if entity == 0 then return end

	while not HasCollisionLoadedAroundEntity(entity) do
        -- The entity went out of our scope before the collision loaded
        if not DoesEntityExist(entity) then return end
        Wait(250)
    end

	local vehicle = entity
	local veh02 = value.tow
	local mode = value.mode

	if NetworkDoesNetworkIdExist(veh02) then
		local vehTowed = NetToEnt(veh02)
		if DoesEntityExist(vehicle) and DoesEntityExist(vehTowed) then

			if mode == "in" then
				local min,max = GetModelDimensions(GetEntityModel(vehTowed))
				AttachEntityToEntity(vehTowed,vehicle,GetEntityBoneIndexByName(vehicle,"bodyshell"),0,-2.2,0.4 - min["z"],0,0,0,1,1,0,1,0,1)
			elseif mode == "out" then
				DetachEntity(vehTowed,false,false)

				local vehHeading = GetEntityHeading(vehicle)
				local vehCoords = GetOffsetFromEntityInWorldCoords(vehicle,0.0,-10.0,0.0)
				SetEntityCoords(vehTowed,vehCoords["x"],vehCoords["y"],vehCoords["z"],1,0,0,0)
				SetEntityHeading(vehTowed,vehHeading)
				SetVehicleOnGroundProperly(vehTowed)
			end
		end
	end
end)
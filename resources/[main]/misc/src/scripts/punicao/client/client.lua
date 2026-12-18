if vRPReceiver and lib then
    function vRPReceiver.inputDialog(title, rows)
        return lib.inputDialog(title, rows)
    end
end

Citizen.CreateThread(function()
    if config.useScripts.punicao then
        local unDrive = false
        local unFire = false

        Citizen.CreateThread(function()
            while true do
                wait = 1000
                if LocalPlayer["state"]["Punicao2"] then
                    local ped = PlayerPedId()
                    local jaqueta = GetPedDrawableVariation(ped,11)
                    
                    if GetEntityModel(ped) == 1885233650 then --homem
                        if jaqueta ~= 601 then
                            SetPedComponentVariation(ped,11,626,0,2)
                            SetPedComponentVariation(ped,3,7,0,2)
                        end
                    else --mulher
                        if jaqueta ~= 781 then
                            SetPedComponentVariation(ped,11,873,0,2)
                            SetPedComponentVariation(ped,3,8,0,2)
                        end
                    end
                    unFire = true
                else
                    unFire = false
                end
               Citizen.Wait(wait)
            end
        end)

        RegisterNetEvent("punicao:reset")
        AddEventHandler("punicao:reset", function()
            local ped = PlayerPedId()
            SetPedComponentVariation(ped,11,0,0,2)
            SetPedComponentVariation(ped,3,0,0,2)
        end)


        Citizen.CreateThread(function()
            while true do
                if LocalPlayer["state"]["Punicao"] then
                    unDrive = true
                else
                    unDrive = false
                end
                Citizen.Wait(1000)
            end
        end)

        
        Citizen.CreateThread(function()
            while true do
                wait = 1000
                if unFire then
                    wait = 5
                    DisablePlayerFiring(PlayerPedId(), true) 
                    DisableControlAction(0,21,true) 
                    DisableControlAction(0,22,true) 
                    DisableControlAction(0,25,true) 
                    DisableControlAction(0,140,true) 
                end
                Citizen.Wait(wait)
            end
        end)

        Citizen.CreateThread(function()
            while true do
                wait = 1000
                if unDrive then
                    local ped = PlayerPedId()
                    if IsPedInAnyVehicle(ped) then
                        local veh = GetVehiclePedIsIn(ped, false)
                        if GetPedInVehicleSeat(veh,-1) == ped then
                            wait = 5
                            SetVehicleEngineOn(veh,false,true,true)
                            SetVehicleUndriveable(veh,false)
                        end
                    end
                end
                Citizen.Wait(wait)
            end
        end)

    end
end)
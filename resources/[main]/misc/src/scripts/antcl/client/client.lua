if config.useScripts.antcl then

    local show3DText = false

    RegisterNetEvent("yaga_antcl:show")
    AddEventHandler("yaga_antcl:show", function()
        if show3DText then
            show3DText = false
        else
            show3DText = true
            if config.antcl.AutoDisableDrawing then
                if tonumber(config.antcl.AutoDisableDrawing) then
                    Citizen.Wait(config.antcl.AutoDisableDrawingTime)
                else
                    Citizen.Wait(15000)
                end
                show3DText = false
            end
        end
    end)

    RegisterNetEvent("yaga_antcl")
    AddEventHandler("yaga_antcl", function(id, crds, reason)
        Display(id, crds, reason)
    end)

    function Display(id, crds, reason)
        local displaying = true

        Citizen.CreateThread(function()
            Wait(config.antcl.DrawingTime)
            displaying = false
        end)
        
        Citizen.CreateThread(function()
            while displaying do
                Wait(5)
                local pcoords = GetEntityCoords(PlayerPedId())
                if GetDistanceBetweenCoords(crds.x, crds.y, crds.z, pcoords.x, pcoords.y, pcoords.z, true) < 15.0 and show3DText then
                    DrawText3DSecond(crds.x, crds.y, crds.z+0.15, "Player deu CL")
                    DrawText3D(crds.x, crds.y, crds.z, "ID: "..id.." \nReason: "..reason)
                else
                    Citizen.Wait(2000)
                end
            end
        end)
    end

    function DrawText3DSecond(x,y,z, text)
        local onScreen,_x,_y=World3dToScreen2d(x,y,z)
        local px,py,pz=table.unpack(GetGameplayCamCoords())
        SetTextScale(0.45, 0.45)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(config.antcl.AlertTextColor.r, config.antcl.AlertTextColor.g, config.antcl.AlertTextColor.b, 215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x,_y)
    end

    function DrawText3D(x,y,z, text)
        local onScreen,_x,_y=World3dToScreen2d(x,y,z)
        local px,py,pz=table.unpack(GetGameplayCamCoords())
        SetTextScale(0.45, 0.45)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(config.antcl.TextColor.r, config.antcl.TextColor.g, config.antcl.TextColor.b, 215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x,_y)
    end
end
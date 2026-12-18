local show3DText = false

RegisterNetEvent("vex_systemlog:show")
AddEventHandler("vex_systemlog:show", function(on)
    if on ~= nil then
        show3DText = not show3DText
        return
    end
    if show3DText then
        TriggerEvent("Notify","vermelho","Sistema Desativado.",5000)
        show3DText = false
    else
        TriggerEvent("Notify","vermelho","Sistema Ativado.",5000)
        show3DText = true
        if Config.AutoDisableDrawing then
            if tonumber(Config.AutoDisableDrawing) then
                Citizen.Wait(Config.AutoDisableDrawingTime)
            else
                Citizen.Wait(20000)
            end
            show3DText = false
            TriggerEvent("Notify","vermelho","Sistema Desativado.",5000)
        end
    end
end)

--[[ RegisterCommand("clteste",function()
    TriggerServerEvent("cl:teste")
end) ]]

RegisterNetEvent("vex_systemlog")
AddEventHandler("vex_systemlog", function(id, crds, identifier, reason)
    if show3DText then
        local Message = ("Um jogador deu CL ID: %s"):format(id)
        TriggerEvent("Notify", "sucesso", Message,5000)
    end

    Display(id, crds, identifier, reason)
end)
local count = 0
local cl_table = {}

Citizen.CreateThread(function()
    while true do
        local idle = 1000
        if show3DText then
            idle = 4
            for k,v in pairs(cl_table) do
                local crds = v[2]
                local pcoords = GetEntityCoords(PlayerPedId())
                if GetDistanceBetweenCoords(crds.x, crds.y, crds.z, pcoords.x, pcoords.y, pcoords.z, true) < 50.0 then
                    if v[4] == "Respawnou" then
                        DrawText3DSecond(crds.x, crds.y, crds.z+0.15, "RESPAWN")
                        DrawText3D(crds.x, crds.y, crds.z, "ID: "..v[1].."\nReason: "..v[4])
                    else
                        DrawText3DSecond(crds.x, crds.y, crds.z+0.15, "Soul Group: Player deu CL")
                        DrawText3D(crds.x, crds.y, crds.z, v[1].." ("..v[3]..")\nReason: "..v[4])
                    end
                end
            end
        end
        Citizen.Wait(idle)
    end
end)

function Display(id, crds, identifier, reason)
    count = count + 1
    cl_table[count] = {id, crds, identifier, reason}
    Citizen.CreateThread(function()
        local index = count
        Wait(Config.DrawingTime)
        cl_table[count] = nil
    end)
end

function DrawText3DSecond(x,y,z, text)
    local onScreen,_x,_y=World3dToScreen2d(x,y,z)
    local px,py,pz=table.unpack(GetGameplayCamCoords())
    SetTextScale(0.45, 0.45)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(Config.AlertTextColor.r, Config.AlertTextColor.g, Config.AlertTextColor.b, 215)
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
    SetTextColour(Config.TextColor.r, Config.TextColor.g, Config.TextColor.b, 215)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(text)
    DrawText(_x,_y)
end
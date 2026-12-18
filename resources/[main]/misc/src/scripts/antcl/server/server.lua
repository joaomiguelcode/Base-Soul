if config.useScripts.antcl then
    local show = true
    RegisterCommand("cl", function(source)
        TriggerClientEvent("yaga_antcl:show", source)
        if show then
            TriggerClientEvent("Notify", source, "importante", "Você ativou o modo Anti-CL")
            show = false
        else
            TriggerClientEvent("Notify", source, "importante", "Você desativou o modo Anti-CL") 
            show = true
        end
    end)
    -----------------------------------------------------------------------------------------------------------------------------------------
    -- PLAYERDROPPED
    -----------------------------------------------------------------------------------------------------------------------------------------
    AddEventHandler("playerDropped", function(reason)
        local Passport = vRP.Passport(source)
        local crds = GetEntityCoords(GetPlayerPed(source))

        TriggerClientEvent("yaga_antcl",-1,Passport,crds,reason)
    end)
end

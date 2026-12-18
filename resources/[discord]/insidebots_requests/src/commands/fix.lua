registerCommand("fix", function(args)
    local targetID = parseInt(args[1])
    local target = vRP.Source(targetID)
    if target then
        local Vehicle = vRPclient.ClosestVehicle(target,7)
        if Vehicle then    
            TriggerClientEvent("fixVehicle",target,Vehicle)
        end
    end
end)
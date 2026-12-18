registerCommand("remcar", function(args)
    local targetID = parseInt(args[1])
    local carro = args[2]
    vRP._Query("vehicles/removeVehicles",{ Passport = targetID, vehicle = carro})
end)
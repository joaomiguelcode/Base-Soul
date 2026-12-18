registerCommand("addcar", function(args)
    local targetID = parseInt(args[1])
    local carro = args[2]
    vRP._Query("vehicles/addVehicles",{ Passport = targetID, vehicle = carro, plate = vRP.GeneratePlate(), work = tostring(false) })
end)
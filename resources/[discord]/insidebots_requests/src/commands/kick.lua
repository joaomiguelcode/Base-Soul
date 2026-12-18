registerCommand("kick", function(args)
    local targetID = parseInt(args[1])
    local target = vRP.Source(targetID)
    if target then
        vRP._Kick(target,"Expulso da cidade.")
    end
end)
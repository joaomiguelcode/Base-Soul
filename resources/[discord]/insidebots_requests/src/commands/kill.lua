registerCommand("kill", function(args)
    local targetID = parseInt(args[1])
    local target = vRP.Source(targetID)
    if target then
        vRP._Revive(target,100)
    end
end)
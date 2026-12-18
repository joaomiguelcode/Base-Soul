registerCommand("god", function(args)
    local targetID = parseInt(args[1])
    local target = vRP.Source(targetID)
    if target then
        vRP._Revive(target,200)
        vRP._UpgradeThirst(targetID,100)
        vRP._UpgradeHunger(targetID,100)
        TriggerClientEvent("hud:Active",target,true)
    end
end)
local coordsBlock = nil

exports('playerSurvivalBlock', function()
    return vSERVER.playerSurvivalBlock()
end)

exports('playerSurvivalUnblock', function()
    return vSERVER.playerSurvivalUnblock()
end)

exports('isPlayerSurvivalBlock', function()
    return vSERVER.isPlayerSurvivalBlock()
end)

exports('setSurvivalClothes', function()
    return vSERVER.setSurvivalClothes()
end)

RegisterNetEvent("SurvivalBlock:activeSurvivalBlock", function(coordsRange, distanceRange)
    if coordsBlock then 
        return 
    end

    coordsBlock = coordsRange

    local Ped = PlayerPedId()
    local wasWithinRange = false
    while coordsBlock do
        local isInTraining = false
        pcall(function()
            isInTraining = exports['training-tablet']:IsInTrainingClient()
        end)

        if not isInTraining then
            local coords = GetEntityCoords(Ped)
            local distance = #(coords - coordsBlock)
            if distance < distanceRange then
                if not wasWithinRange then
                    createDebugRow('SurvivalBlock:thread', 'entered survival block range, removing all weapons, distance=' .. tostring(distance) .. ', distanceRange=' .. tostring(distanceRange))
                    wasWithinRange = true
                end
                RemoveAllPedWeapons(Ped, true)
            else
                wasWithinRange = false
            end
        end

        Wait(1000)
    end
end)

function Soul.cancelSurvivalBlock()
    coordsBlock = nil
end

local Groups = exports['admin']:getExtraGroups()

registerCommand("ungroup", function(args)
    local targetID = parseInt(args[1])
    local grupo = args[2]
    
    vRP._RemovePermission(targetID, grupo)

    if Groups[grupo] then
        
        if Groups[grupo]["Group"] then
            vRP._RemovePermission(targetID, Groups[grupo]["Group"])
        end

        if Groups[grupo]["Vehicle"] then
            local vehData = Groups[grupo]["Vehicle"]
            local vehicles = type(vehData) == "table" and vehData or { vehData }
            for _, veh in ipairs(vehicles) do
                exports["oxmysql"]:query_async(
                    "DELETE FROM vehicles WHERE Passport = @Passport AND vehicle = @vehicle",
                    {
                        Passport = targetID,
                        vehicle = veh
                    }
                )
            end
        end

        if Groups[grupo]["Item"] then
            local itemData = Groups[grupo]["Item"]
            
            if type(itemData) == "table" then
                for _, item in ipairs(itemData) do
                    vRP._TakeItem(targetID, item, 1, true)
                end
            else
                vRP._TakeItem(targetID, itemData, 1, true)
            end
            PendingItems.Remove(targetID, "Grupo: " .. grupo)
        end
    end

    if grupo == "StreamerT1Ped" or grupo == "StreamerT2Ped" or 
       grupo == "StreamerT3Ped" or grupo == "StreamerT4Ped" then
        
        local pedVehicles = { "UPjesySmall", "UP2msmall", "UPevoSakurakids", "UP35RSmall" }
        
        for _, vehicle in ipairs(pedVehicles) do
            exports["oxmysql"]:query_async(
                "DELETE FROM vehicles WHERE Passport = @Passport AND vehicle = @vehicle",
                {
                    Passport = targetID,
                    vehicle = vehicle
                }
            )
        end
    end
end)
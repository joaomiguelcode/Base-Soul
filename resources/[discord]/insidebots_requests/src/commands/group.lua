local Groups = exports['admin']:getExtraGroups()

registerCommand("group", function(args)
    local targetID = parseInt(args[1])
    local grupo = args[2]
    local hierarquia = args[3]
    
    vRP._SetPermission(targetID, grupo, hierarquia)

    local targetSource = vRP.Source(targetID)
    local isOnline = targetSource ~= nil

    if Groups[grupo] then
        if Groups[grupo]["Group"] then
            vRP._SetPermission(targetID, Groups[grupo]["Group"], 1)
        end

        if Groups[grupo]["Vehicle"] then
            local vehData = Groups[grupo]["Vehicle"]
            local vehicles = type(vehData) == "table" and vehData or { vehData }
            for _, veh in ipairs(vehicles) do
                exports["oxmysql"]:query_async(
                    "INSERT IGNORE INTO vehicles(Passport,vehicle,plate,work,tax,removed) VALUES(@Passport,@vehicle,@plate,@work,@tax,1)",
                    {
                        Passport = targetID,
                        vehicle = veh,
                        plate = vRP.GeneratePlate(),
                        work = tostring(false),
                        tax = os.time() + 30 * 24 * 60 * 60
                    }
                )
            end
        end

        if Groups[grupo]["Item"] then
            local itemData = Groups[grupo]["Item"]
            if isOnline then
                if type(itemData) == "table" then
                    for _, item in ipairs(itemData) do
                        vRP._GiveItem(targetID, item, 1, true)
                    end
                else
                    vRP._GiveItem(targetID, itemData, 1, true)
                end
            else
                PendingItems.Add(targetID, itemData, "Grupo: " .. grupo)
            end
        end 
    end
end)
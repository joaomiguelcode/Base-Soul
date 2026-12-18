function customConsults(oldId,newId)
    --- TrunkChest
    local dataTrunkChest = [[`dkey` LIKE "Trunkchest:]] .. oldId .. [[:%"]]
    local TrunkChestText = [[SELECT * FROM `entitydata` WHERE ]] .. dataTrunkChest
    vRP.Prepare("woods/get_TrunkChest_data", TrunkChestText)
    local TrunkChestQuery = vRP.query('woods/get_TrunkChest_data',{})
    if TrunkChestQuery[1] then
        for k,v in pairs(TrunkChestQuery) do
            vRP.setSData(v.dkey,json.encode({}))
            vRP.Query("entitydata/SetData",{ dkey = v.dkey, dvalue = json.encode({}) })
            local splitName = splitString(v.dkey,":")
            local newName = 'Trunkchest:'..newId..':'..splitName[3]
            print(v.dkey,'atualizado para:',newName)
            vRP.Query("entitydata/SetData",{ dkey = newName, dvalue = v.dvalue })
        end
    end

    local groups = vRP.Groups()

    for group, infos in pairs(groups) do
        local dataGroup = vRP.DataGroups(group)
        local changed = false

        if dataGroup[tostring(oldId)] then
            dataGroup[tostring(newId)] = dataGroup[tostring(oldId)]
            dataGroup[tostring(oldId)] = nil
            changed = true
        end

        if changed then
            vRP.SetSrvData("Permissions:"..group, dataGroup)
        end
    end
end
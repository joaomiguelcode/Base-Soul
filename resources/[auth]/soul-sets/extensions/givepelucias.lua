AddEventHandler("centralcart.ready", function()
    local CentralCart = exports[GetCurrentResourceName()]

    CentralCart:registerCommand("givepelucias", function(user_id, ...)
        local args = {...}
        local item_key = args[1]
        local qty = tonumber(args[2]) or 1

        if not item_key or item_key == "" then
            print(("[SOUL-SETS] givepelucias: item_key não informado para user_id %s"):format(tostring(user_id)))
            return "ERROR"
        end

        local passport = tonumber(user_id)
        if not passport or passport <= 0 then
            print(("[SOUL-SETS] givepelucias: user_id inválido: %s"):format(tostring(user_id)))
            return "ERROR"
        end

        if qty < 1 then
            qty = 1
        end

        local success, err = exports["dn_collections"]:GiveCollectionItem(passport, item_key, qty)

        if success then
            print(("[SOUL-SETS] givepelucias: %s x%d entregue para ID %d"):format(item_key, qty, passport))
            return "OK"
        else
            print(("[SOUL-SETS] givepelucias: Erro ao entregar %s para ID %d - %s"):format(item_key, passport, tostring(err)))
            return "ERROR"
        end
    end)
end)

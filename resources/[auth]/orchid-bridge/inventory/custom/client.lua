-- Custom inventory bridge (client) — integração com vRP via cache local.
-- O servidor sincroniza a contagem via evento "orchid:syncItemCount".
local itemCounts = {}

RegisterNetEvent("orchid:syncItemCount")
AddEventHandler("orchid:syncItemCount", function(item, count)
    itemCounts[item] = count
end)

return {
    GetItemCount = function(self, item, metadata)
        return itemCounts[item] or 0
    end,
    Search = function(self, search, item, metadata)
        if search == "count" then
            return itemCounts[item] or 0
        end
        return nil
    end,
    CanCarryItem = function(self, item, count)
        return true
    end,
}

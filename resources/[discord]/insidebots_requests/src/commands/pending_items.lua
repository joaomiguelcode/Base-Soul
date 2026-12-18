PendingItems = {}

function PendingItems.Add(passport, items, reason)
    local dataJson = json.encode(items)
    exports["oxmysql"]:query_async(
        "INSERT INTO pending_items (passport, item_data, reason) VALUES (@passport, @data, @reason)",
        { passport = passport, data = dataJson, reason = reason or "Sistema automático" }
    )
end

function PendingItems.Remove(passport, reason)
    return exports["oxmysql"]:query_async(
        "DELETE FROM pending_items WHERE passport = @passport AND reason LIKE @reason",
        { passport = passport, reason = reason .. "%" }
    )
end
Database = {}

local function executeQuery(query, params, callback, queryType)
    queryType = queryType or "execute"
    
    if MySQL and MySQL.Async then
        if queryType == "fetchAll" then
            MySQL.Async.fetchAll(query, params, callback)
        elseif queryType == "insert" then
            MySQL.Async.insert(query, params, callback)
        elseif queryType == "fetchScalar" then
            MySQL.Async.fetchScalar(query, params, callback)
        else
            MySQL.Async.execute(query, params, callback)
        end
    elseif exports.oxmysql then
        if queryType == "fetchAll" then
            exports.oxmysql:fetch_all(query, params, callback)
        elseif queryType == "insert" then
            exports.oxmysql:insert(query, params, callback)
        elseif queryType == "fetchScalar" then
            exports.oxmysql:fetch_scalar(query, params, callback)
        else
            exports.oxmysql:execute(query, params, callback)
        end
    else
        if callback then callback(false) end
    end
end

function Database.AddRestaurantEmployee(restaurantId, userId, role, cb)
    local query = [[
        INSERT INTO ifood_restaurant_employees 
        (restaurant_id, user_id, role) 
        VALUES (?, ?, ?)
        ON DUPLICATE KEY UPDATE role = VALUES(role)
    ]]
    
    local params = {restaurantId, userId, role}
    executeQuery(query, params, function(result)
        if cb then cb(result) end
    end, "insert")
end

function Database.RemoveRestaurantEmployee(restaurantId, userId, cb)
    local query = "DELETE FROM ifood_restaurant_employees WHERE restaurant_id = ? AND user_id = ?"
    local params = {restaurantId, userId}
    
    executeQuery(query, params, function(result)
        if cb then cb(result and result > 0) end
    end)
end

function Database.GetRestaurantEmployees(restaurantId, cb)
    local query = "SELECT * FROM ifood_restaurant_employees WHERE restaurant_id = ?"
    local params = {restaurantId}
    
    executeQuery(query, params, function(result)
        if cb then cb(result or {}) end
    end, "fetchAll")
end

function Database.IsRestaurantEmployee(restaurantId, userId, cb)
    local query = "SELECT COUNT(*) as count FROM ifood_restaurant_employees WHERE restaurant_id = ? AND user_id = ?"
    local params = {restaurantId, userId}
    
    executeQuery(query, params, function(result)
        if cb then cb(tonumber(result or 0) > 0) end
    end, "fetchScalar")
end

function Database.GetTotemStock(restaurantId, cb)
    local query = "SELECT product_id, quantity FROM ifood_totem_stock WHERE restaurant_id = ?"
    local params = {restaurantId}

    executeQuery(query, params, function(result)
        if cb then cb(result or {}) end
    end, "fetchAll")
end

function Database.GetTotemStockItem(restaurantId, productId, cb)
    local query = "SELECT quantity FROM ifood_totem_stock WHERE restaurant_id = ? AND product_id = ? LIMIT 1"
    local params = {restaurantId, productId}

    executeQuery(query, params, function(result)
        local quantity = 0
        if result and result[1] then
            quantity = tonumber(result[1].quantity) or 0
        end
        if cb then cb(quantity) end
    end, "fetchAll")
end

function Database.SetTotemStock(restaurantId, productId, quantity, cb)
    local query = [[
        INSERT INTO ifood_totem_stock (restaurant_id, product_id, quantity)
        VALUES (?, ?, ?)
        ON DUPLICATE KEY UPDATE quantity = VALUES(quantity), updated_at = CURRENT_TIMESTAMP
    ]]
    local params = {restaurantId, productId, quantity}

    executeQuery(query, params, function(result)
        if cb then cb(result ~= false) end
    end)
end

function Database.LogTotemTransaction(data, cb)
    local query = [[
        INSERT INTO ifood_totem_logs (restaurant_id, product_id, user_id, action, quantity, notes)
        VALUES (?, ?, ?, ?, ?, ?)
    ]]
    local params = {
        data.restaurant_id,
        data.product_id,
        data.user_id,
        data.action,
        data.quantity,
        data.notes
    }

    executeQuery(query, params, function(result)
        if cb then cb(result) end
    end)
end

function Database.IncreaseTotemStock(restaurantId, productId, quantity, maxQuantity, cb)
    local query = [[
        INSERT INTO ifood_totem_stock (restaurant_id, product_id, quantity)
        VALUES (?, ?, LEAST(?, ?))
        ON DUPLICATE KEY UPDATE quantity = LEAST(quantity + VALUES(quantity), ?), updated_at = CURRENT_TIMESTAMP
    ]]
    local params = {restaurantId, productId, quantity, maxQuantity, maxQuantity}

    executeQuery(query, params, function(result)
        if cb then cb(result ~= false) end
    end)
end

function Database.DecreaseTotemStock(restaurantId, productId, quantity, cb)
    local query = [[
        UPDATE ifood_totem_stock
        SET quantity = quantity - ?
        WHERE restaurant_id = ? AND product_id = ? AND quantity >= ?
    ]]
    local params = {quantity, restaurantId, productId, quantity}

    executeQuery(query, params, function(result)
        if cb then cb(result and result > 0) end
    end)
end

_G.iFoodDatabase = Database
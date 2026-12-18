local Totem = {}

local locks = {}

local totemBankCache = {}
local CACHE_TTL = 300 

Citizen.CreateThread(function()
    exports["oxmysql"]:query([[
        CREATE TABLE IF NOT EXISTS `totem_bank` (
            `restaurant_id` INT(11) NOT NULL,
            `balance` DECIMAL(15,2) NOT NULL DEFAULT 0.00,
            `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
            PRIMARY KEY (`restaurant_id`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ]])
    
    exports["oxmysql"]:query([[
        CREATE TABLE IF NOT EXISTS `totem_transactions` (
            `id` INT(11) NOT NULL AUTO_INCREMENT,
            `restaurant_id` INT(11) NOT NULL,
            `type` ENUM('deposit','withdraw','sale') NOT NULL,
            `amount` DECIMAL(15,2) NOT NULL,
            `description` VARCHAR(255) NULL DEFAULT NULL,
            `user_id` INT(11) NULL DEFAULT NULL,
            `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
            PRIMARY KEY (`id`),
            INDEX `idx_restaurant_id` (`restaurant_id`),
            INDEX `idx_created_at` (`created_at`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
    ]])
end)

local function splitString(str, delimiter)
    local result = {}
    local pattern = "(.-)" .. delimiter
    local lastEnd = 1
    local s, e, cap = str:find(pattern, 1)
    while s do
        if s ~= 1 or cap ~= "" then
            table.insert(result, cap)
        end
        lastEnd = e + 1
        s, e, cap = str:find(pattern, lastEnd)
    end
    if lastEnd <= #str then
        cap = str:sub(lastEnd)
        table.insert(result, cap)
    end
    return result
end

local function validadeItem(inventory, item)
    for _, v in pairs(inventory) do
        if splitString(v["item"], "-")[1] == item then
            return v["item"]
        end
    end
    return item
end

local function takeItemByBaseName(userId, baseItemName, amount, notify)
    local source = vRP.Source(userId)
    if not source or amount <= 0 then
        return false
    end
    
    local Inventory = vRP.Inventory(userId)
    if not Inventory then
        return false
    end
    
    local fullItemName = validadeItem(Inventory, baseItemName)
    
    local success = vRP.TakeItem(userId, fullItemName, amount, notify)
    
    if success then
        TriggerClientEvent("inventory:Update", source, "Backpack")
    end
    
    return success
end

local function getRestaurantConfig(restaurantId)
    for _, restaurant in ipairs(Config.Restaurants) do
        if restaurant.id == restaurantId then
            return restaurant
        end
    end
    return nil
end

local function TransferSaleToTotemBank(restaurantId, totalPrice)
    if not restaurantId or totalPrice <= 0 then
        return
    end

    local restaurant = getRestaurantConfig(restaurantId)
    if not restaurant then
        return
    end

    local bankCheck = exports["oxmysql"]:query_async("SELECT balance FROM totem_bank WHERE restaurant_id = ?", { restaurantId })
    
    if not bankCheck or not bankCheck[1] then
        exports["oxmysql"]:query_async("INSERT INTO totem_bank (restaurant_id, balance) VALUES (?, ?)", { restaurantId, totalPrice })
    else
        exports["oxmysql"]:query_async("UPDATE totem_bank SET balance = balance + ? WHERE restaurant_id = ?", { totalPrice, restaurantId })
    end
    
    exports["oxmysql"]:query_async("INSERT INTO totem_transactions (restaurant_id, type, amount, description, user_id) VALUES (?, ?, ?, ?, ?)", { 
        restaurantId, 
        "sale", 
        totalPrice, 
        "Venda do Totem - " .. (restaurant.name or "Restaurante"), 
        0 
    })

    if totemBankCache[restaurantId] then
        totemBankCache[restaurantId] = nil
    end
end

-- ============================================
-- FUNÇÕES DE CACHE
-- ============================================

local function isCacheValid(restaurantId)
    if not totemBankCache[restaurantId] then
        return false
    end
    
    local cacheTime = totemBankCache[restaurantId].timestamp
    local currentTime = os.time()
    local age = currentTime - cacheTime
    
    return age < CACHE_TTL
end

local function getCachedBankData(restaurantId)
    if isCacheValid(restaurantId) then
        return totemBankCache[restaurantId].data
    end
    return nil
end

local function setCachedBankData(restaurantId, data)
    totemBankCache[restaurantId] = {
        data = data,
        timestamp = os.time()
    }
end

local function invalidateBankCache(restaurantId)
    if totemBankCache[restaurantId] then
        totemBankCache[restaurantId] = nil
    end
end

local function withLock(restaurantId, handler)
    local timeout = GetGameTimer() + 5000
    while locks[restaurantId] do
        if GetGameTimer() > timeout then
            return false, { message = "Tempo limite ao acessar o estoque." }
        end
        Citizen.Wait(5)
    end

    locks[restaurantId] = true
    local ok, response = pcall(handler)
    locks[restaurantId] = nil

    if not ok then
        print(string.format("^1[iFood Totem] Erro: %s^0", response))
        return false, { message = "Erro interno ao acessar o estoque." }
    end

    return true, response
end

local function getProductFromRestaurant(restaurant, productId)
    if not restaurant or not restaurant.products then
        return nil
    end
    for _, product in ipairs(restaurant.products) do
        if product.id == productId then
            return product
        end
    end
    return nil
end

local function getProductQuantity(restaurantId, productId)
    local p = promise.new()
    iFoodDatabase.GetTotemStockItem(restaurantId, productId, function(quantity)
        p:resolve(quantity or 0)
    end)
    return Citizen.Await(p) or 0
end

local function setProductQuantity(restaurantId, productId, quantity)
    local p = promise.new()
    iFoodDatabase.SetTotemStock(restaurantId, productId, quantity, function(success)
        p:resolve(success)
    end)
    return Citizen.Await(p)
end

function Totem.HasStaffOnDuty()
    if not Config.TotemSettings or not Config.TotemSettings.requireNoStaff then
        return false
    end

    local permission = Config.TotemSettings.staffPermission or "Restaurants"
    local _, amount = vRP.NumPermission(permission)
    return amount > 0
end

function Totem.HasStaffOnDutyForRestaurant(restaurantId)
    if not Config.TotemSettings or not Config.TotemSettings.requireNoStaff then
        return false
    end

    local restaurant = getRestaurantConfig(restaurantId)
    if not restaurant then
        return false
    end

    if restaurant.inservice == false then
        return false
    end

    local restaurantGroup = restaurant.ownerGroup or Config.TotemSettings.staffPermission or "Restaurants"
    local _, amount = vRP.NumPermission(restaurantGroup)

    return amount and amount > 0
end

local function restaurantParticipatesInStaffPricing(restaurant)
    if not restaurant or not restaurant.products then
        return false
    end
    for _, p in ipairs(restaurant.products) do
        if p.staffPrice ~= nil then
            return true
        end
    end
    return false
end

function Totem.AnyStaffInServiceForTotemPricing()
    if not Config.TotemSettings or not Config.TotemSettings.requireNoStaff then
        return false
    end

    local fallback = Config.TotemSettings.staffPermission or "Restaurants"

    for _, restaurant in ipairs(Config.Restaurants or {}) do
        if restaurantParticipatesInStaffPricing(restaurant) then
            local group = restaurant.ownerGroup or fallback
            local _, amount = vRP.NumPermission(group)
            if amount and amount > 0 then
                return true
            end
        end
    end

    return false
end

local function isRestaurantEmployee(userId, restaurantId)
    local p = promise.new()
    iFoodDatabase.IsRestaurantEmployee(restaurantId, userId, function(isEmployee)
        p:resolve(isEmployee)
    end)
    return Citizen.Await(p)
end

function Totem.IsAuthorized(source, restaurantId)
    if iFoodRestaurants.IsOwner(source, restaurantId) then
        return true
    end

    local userId = vRP.getUserId(source)
    if not userId then
        return false
    end

    return isRestaurantEmployee(userId, restaurantId)
end

local function buildStockPayload(restaurantId, source)
    local restaurant = getRestaurantConfig(restaurantId)
    if not restaurant then
        return nil
    end

    local p = promise.new()
    iFoodDatabase.GetTotemStock(restaurantId, function(rows)
        p:resolve(rows or {})
    end)
    local stockRows = Citizen.Await(p)
    local stockMap = {}

    for _, row in ipairs(stockRows) do
        stockMap[tonumber(row.product_id)] = tonumber(row.quantity) or 0
    end

    local elevatedComboPricing = Totem.AnyStaffInServiceForTotemPricing()
    local products = {}
    for _, product in ipairs(restaurant.products or {}) do
        local totemPrice = product.totemPrice or product.price
        local staffP = product.staffPrice
        local isComboStaff = product.category == "COMBOS" and staffP ~= nil
        local displayPrice = (elevatedComboPricing and isComboStaff) and staffP or totemPrice
        local indexValue = itemIndex(product.item) or product.item

        local entry = {
            id = product.id,
            name = product.name,
            description = product.description,
            image = product.image or "",
            price = displayPrice,
            totemPrice = totemPrice,
            available = stockMap[product.id] or 0,
            capacity = Config.TotemSettings and Config.TotemSettings.maxStockPerProduct or 200,
            item = product.item,
            category = product.category or "OUTROS",
            index = indexValue
        }
        if staffP ~= nil then
            entry.staffPrice = staffP
        end
        table.insert(products, entry)
    end

    return {
        restaurant = {
            id = restaurant.id,
            name = restaurant.name,
            image = restaurant.image,
            banner = restaurant.banner
        },
        products = products,
        hasStaffOnDuty = elevatedComboPricing,
        canManage = source and Totem.IsAuthorized(source, restaurantId) or false
    }
end

function Totem.GetStockPayload(restaurantId, source)
    return buildStockPayload(restaurantId, source)
end

function Totem.GetStationDataByRestaurant(restaurantId)
    for _, station in ipairs(Config.TotemStations or {}) do
        if station.restaurantId == restaurantId then
            return station
        end
    end
    return nil
end

function Totem.Deposit(source, data)
    local userId = vRP.getUserId(source)
    if not userId then
        return { success = false, message = "Usuário não encontrado." }
    end

    local restaurantId = tonumber(data.restaurantId)
    local productId = tonumber(data.productId)
    local amount = tonumber(data.quantity or 0)

    if not restaurantId or not productId or amount <= 0 then
        return { success = false, message = "Dados inválidos." }
    end

    if Config.TotemSettings and Config.TotemSettings.maxDepositPerTransaction then
        if amount > Config.TotemSettings.maxDepositPerTransaction then
            return {
                success = false,
                message = string.format("Depósito máximo de %d unidades por vez.", Config.TotemSettings.maxDepositPerTransaction)
            }
        end
    end

    local restaurant = getRestaurantConfig(restaurantId)
    if not restaurant then
        return { success = false, message = "Restaurante não encontrado." }
    end

    local product = getProductFromRestaurant(restaurant, productId)
    if not product then
        return { success = false, message = "Produto inválido." }
    end

    if not product.item then
        return { success = false, message = "Produto sem item configurado." }
    end

    local maxStock = Config.TotemSettings and Config.TotemSettings.maxStockPerProduct or 200

    local ok, response = withLock(restaurantId, function()
        local currentQuantity = getProductQuantity(restaurantId, productId)
        if currentQuantity >= maxStock then
            return { success = false, message = "Estoque do totem já está cheio." }
        end

        local spaceAvailable = maxStock - currentQuantity
        local playerAmount = vRP.getInventoryItemAmount(userId, product.item) or 0

        if playerAmount <= 0 then
            return { success = false, message = "Você não possui esse item em mãos." }
        end

        local depositAmount = math.min(amount, spaceAvailable, playerAmount)
        if depositAmount <= 0 then
            return { success = false, message = "Quantidade solicitada indisponível." }
        end

        if not takeItemByBaseName(userId, product.item, depositAmount, true) then
            return { success = false, message = "Você não possui essa quantidade em mãos." }
        end

        local newQuantity = currentQuantity + depositAmount
        local success = setProductQuantity(restaurantId, productId, newQuantity)

        if not success then
            local shouldSpawn = product.spawn ~= false 
            if shouldSpawn then
                vRP.GenerateItem(userId, product.item, depositAmount, true)
            else
                vRP.GiveItem(userId, product.item, depositAmount, true)
            end
            return { success = false, message = "Erro ao atualizar estoque. Itens devolvidos." }
        end

        iFoodDatabase.LogTotemTransaction({
            restaurant_id = restaurantId,
            product_id = productId,
            user_id = userId,
            action = "deposit",
            quantity = depositAmount,
            notes = string.format("Deposito manual - source %s", source)
        })

        return {
            success = true,
            quantity = newQuantity,
            added = depositAmount
        }
    end)

    return response or { success = false, message = "Erro ao processar depósito." }
end

function Totem.Withdraw(source, data)
    local userId = vRP.getUserId(source)
    if not userId then
        return { success = false, message = "Usuário não encontrado." }
    end

    local restaurantId = tonumber(data.restaurantId)
    local productId = tonumber(data.productId)
    local amount = tonumber(data.quantity or 0)

    if not restaurantId or not productId or amount <= 0 then
        return { success = false, message = "Dados inválidos." }
    end

    local restaurant = getRestaurantConfig(restaurantId)
    if not restaurant then
        return { success = false, message = "Restaurante não encontrado." }
    end

    local product = getProductFromRestaurant(restaurant, productId)
    if not product or not product.item then
        return { success = false, message = "Produto inválido." }
    end

    local ok, response = withLock(restaurantId, function()
        local currentQuantity = getProductQuantity(restaurantId, productId)
        if currentQuantity <= 0 then
            return { success = false, message = "Não há estoque para retirar." }
        end

        local withdrawAmount = math.min(amount, currentQuantity)

        if vRP.MaxItens(userId, product.item, withdrawAmount) then
            return { success = false, message = "Espaço insuficiente no inventário." }
        end

        local newQuantity = currentQuantity - withdrawAmount
        local success = setProductQuantity(restaurantId, productId, newQuantity)

        if not success then
            return { success = false, message = "Erro ao atualizar estoque." }
        end

        local shouldSpawn = product.spawn ~= false
        if shouldSpawn then
            vRP.GenerateItem(userId, product.item, withdrawAmount, true)
        else
            vRP.GiveItem(userId, product.item, withdrawAmount, true)
        end

        iFoodDatabase.LogTotemTransaction({
            restaurant_id = restaurantId,
            product_id = productId,
            user_id = userId,
            action = "withdraw",
            quantity = withdrawAmount,
            notes = string.format("Retirada manual - source %s", source)
        })

        return {
            success = true,
            quantity = newQuantity,
            removed = withdrawAmount
        }
    end)

    return response or { success = false, message = "Erro ao processar retirada." }
end

function Totem.Purchase(source, data)
    local userId = vRP.getUserId(source)
    if not userId then
        return { success = false, message = "Usuário não encontrado." }
    end

    local restaurantId = tonumber(data.restaurantId)
    local productId = tonumber(data.productId)
    local amount = tonumber(data.quantity or 1)

    if not restaurantId or not productId or amount <= 0 then
        return { success = false, message = "Dados inválidos." }
    end

    local restaurant = getRestaurantConfig(restaurantId)
    if not restaurant then
        return { success = false, message = "Restaurante não encontrado." }
    end

    local product = getProductFromRestaurant(restaurant, productId)
    if not product or not product.item then
        return { success = false, message = "Produto inválido." }
    end

    local isComboWithStaffPrice = product.category == "COMBOS" and product.staffPrice ~= nil

    if Totem.HasStaffOnDutyForRestaurant(restaurantId) and not Totem.IsAuthorized(source, restaurantId) then
        return { success = false, message = "Há funcionários em serviço. Procure um atendente.", blocked = true }
    end

    if vRP.MaxItens(userId, product.item, amount) then
        return { success = false, message = "Espaço insuficiente no inventário." }
    end

    local ok, response = withLock(restaurantId, function()
        local currentQuantity = getProductQuantity(restaurantId, productId)
        if currentQuantity <= 0 then
            return { success = false, message = "Item indisponível no totem." }
        end

        if currentQuantity < amount then
            return { success = false, message = "Quantidade indisponível no estoque." }
        end

        local totemPrice = product.totemPrice or product.price
        local elevated = Totem.AnyStaffInServiceForTotemPricing()
        local chargePrice = (elevated and isComboWithStaffPrice and product.staffPrice) or totemPrice
        local total = chargePrice * amount
        local repasse = totemPrice * amount
        local newQuantity = currentQuantity - amount

        local success = setProductQuantity(restaurantId, productId, newQuantity)
        if not success then
            return { success = false, message = "Erro ao atualizar estoque." }
        end

        local source = vRP.Source(userId)
        local paid = false

        if vRP.ConsultItem(userId, "dollars", total) then
            vRP.TakeItem(userId, "dollars", total, false)
            paid = true
        elseif vRP.PaymentBank(userId, total) then
            paid = true
        end

        if not paid then
            setProductQuantity(restaurantId, productId, currentQuantity)
            return { success = false, message = "Saldo insuficiente." }
        end

        local shouldSpawn = product.spawn ~= false 
        if shouldSpawn then
            vRP.GenerateItem(userId, product.item, amount, true)
        else
            vRP.GiveItem(userId, product.item, amount, true)
        end

        TransferSaleToTotemBank(restaurantId, repasse)

        iFoodDatabase.LogTotemTransaction({
            restaurant_id = restaurantId,
            product_id = productId,
            user_id = userId,
            action = "purchase",
            quantity = amount,
            notes = string.format("Compra totem - source %s", source)
        })

        return {
            success = true,
            quantity = newQuantity
        }
    end)

    return response or { success = false, message = "Erro ao processar compra." }
end

function Totem.GetBankData(restaurantId, source)
    local userId = vRP.getUserId(source)
    if not userId then
        return { success = false, message = "Usuário não encontrado." }
    end

    local restaurant = getRestaurantConfig(restaurantId)
    if not restaurant then
        return { success = false, message = "Restaurante não encontrado." }
    end

    if not Totem.IsAuthorized(source, restaurantId) then
        return { success = false, message = "Sem permissão." }
    end

    local cachedData = getCachedBankData(restaurantId)
    if cachedData then
        return {
            success = true,
            data = cachedData
        }
    end

    local bankQuery = exports["oxmysql"]:query_async("SELECT balance FROM totem_bank WHERE restaurant_id = ?", { restaurantId })
    local balance = 0
    if bankQuery and bankQuery[1] then
        balance = tonumber(bankQuery[1]["balance"]) or 0
    end

    local oneMonthAgo = os.date("%Y-%m-%d %H:%M:%S", os.time() - (30 * 24 * 60 * 60))
    local transactionsQuery = exports["oxmysql"]:query_async(
        "SELECT * FROM totem_transactions WHERE restaurant_id = ? AND created_at >= ? ORDER BY created_at DESC LIMIT 50",
        { restaurantId, oneMonthAgo }
    )

    local transactions = {}
    if transactionsQuery then
        for _, transaction in ipairs(transactionsQuery) do
            table.insert(transactions, {
                id = transaction.id or 0,
                type = transaction.type or "sale",
                amount = tonumber(transaction.amount) or 0,
                description = transaction.description or "Transação",
                date = transaction.created_at or os.date("%Y-%m-%d %H:%M:%S"),
                user_id = tonumber(transaction.user_id) or 0
            })
        end
    end

    local bankData = {
        balance = balance,
        transactions = transactions,
        restaurant = {
            id = restaurant.id,
            name = restaurant.name
        }
    }

    setCachedBankData(restaurantId, bankData)

    return {
        success = true,
        data = bankData
    }
end

function Totem.BankAction(source, data)
    local userId = vRP.getUserId(source)
    if not userId then
        return { success = false, message = "Usuário não encontrado." }
    end

    local restaurantId = tonumber(data.restaurantId)
    local actionType = data.type
    local amount = tonumber(data.amount)

    if not restaurantId or not actionType or not amount or amount <= 0 then
        return { success = false, message = "Dados inválidos." }
    end

    local restaurant = getRestaurantConfig(restaurantId)
    if not restaurant then
        return { success = false, message = "Restaurante não encontrado." }
    end

    if not Totem.IsAuthorized(source, restaurantId) then
        return { success = false, message = "Sem permissão." }
    end

    if actionType == "deposit" then
        if not vRP.PaymentBank(userId, amount) then
            return { success = false, message = "Saldo insuficiente no banco." }
        end
        
        local bankCheck = exports["oxmysql"]:query_async("SELECT balance FROM totem_bank WHERE restaurant_id = ?", { restaurantId })
        
        if not bankCheck or not bankCheck[1] then
            exports["oxmysql"]:query_async("INSERT INTO totem_bank (restaurant_id, balance) VALUES (?, ?)", { restaurantId, amount })
        else
            exports["oxmysql"]:query_async("UPDATE totem_bank SET balance = balance + ? WHERE restaurant_id = ?", { amount, restaurantId })
        end
        
        exports["oxmysql"]:query_async("INSERT INTO totem_transactions (restaurant_id, type, amount, description, user_id) VALUES (?, ?, ?, ?, ?)", { 
            restaurantId, 
            "deposit", 
            amount, 
            "Depósito no Totem - " .. (restaurant.name or "Restaurante") .. " (ID: " .. userId .. ")", 
            userId 
        })

        invalidateBankCache(restaurantId)

        return { success = true, message = "Depósito realizado com sucesso." }
    elseif actionType == "withdraw" then    
        local bankQuery = exports["oxmysql"]:query_async("SELECT balance FROM totem_bank WHERE restaurant_id = ?", { restaurantId })
        local totemBalance = 0
        if bankQuery and bankQuery[1] then
            totemBalance = tonumber(bankQuery[1]["balance"]) or 0
        end

        if totemBalance < amount then
            return { success = false, message = "Saldo insuficiente no banco do totem." }
        end

        exports["oxmysql"]:query_async("UPDATE totem_bank SET balance = balance - ? WHERE restaurant_id = ?", { amount, restaurantId })
        
        vRP.GiveBank(userId, amount)
        
        exports["oxmysql"]:query_async("INSERT INTO totem_transactions (restaurant_id, type, amount, description, user_id) VALUES (?, ?, ?, ?, ?)", { 
            restaurantId, 
            "withdraw", 
            amount, 
            "Saque do Totem - " .. (restaurant.name or "Restaurante") .. " (ID: " .. userId .. ")", 
            userId 
        })

        invalidateBankCache(restaurantId)

        return { success = true, message = "Saque realizado com sucesso." }
    else
        return { success = false, message = "Tipo de ação inválido." }
    end
end

_G.iFoodTotem = Totem


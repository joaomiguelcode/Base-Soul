Cache = {}

Cache.userHomes = {}
Cache.userFurniture = {}
Cache.occupiedHomes = { data = {}, timestamp = 0 }
Cache.marketplace = { data = {}, timestamp = 0 }
Cache.salesBalance = {}

Cache.TTL = {
    userHomes = 120,
    userFurniture = 60,
    occupiedHomes = 180,
    marketplace = 45,
    salesBalance = 120
}

local function isValid(timestamp, ttl)
    if not timestamp then return false end
    return (os.time() - timestamp) < ttl
end

function Cache.getUserHome(user_id)
    local cached = Cache.userHomes[user_id]
    if cached and isValid(cached.timestamp, Cache.TTL.userHomes) then
        return cached.data
    end
    return nil
end

function Cache.setUserHome(user_id, data)
    Cache.userHomes[user_id] = {
        data = data,
        timestamp = os.time()
    }
end

function Cache.invalidateUserHome(user_id)
    Cache.userHomes[user_id] = nil
end

function Cache.clearUserHomesCache()
    Cache.userHomes = {}
end

function Cache.getUserFurniture(user_id)
    local cached = Cache.userFurniture[user_id]
    if cached and isValid(cached.timestamp, Cache.TTL.userFurniture) then
        return cached.data
    end
    return nil
end

function Cache.setUserFurniture(user_id, data)
    Cache.userFurniture[user_id] = {
        data = data,
        timestamp = os.time()
    }
end

function Cache.invalidateUserFurniture(user_id)
    Cache.userFurniture[user_id] = nil
end

function Cache.clearUserFurnitureCache()
    Cache.userFurniture = {}
end

function Cache.getOccupiedHomes()
    if isValid(Cache.occupiedHomes.timestamp, Cache.TTL.occupiedHomes) then
        return Cache.occupiedHomes.data
    end
    return nil
end

function Cache.setOccupiedHomes(data)
    Cache.occupiedHomes = {
        data = data,
        timestamp = os.time()
    }
end

function Cache.invalidateOccupiedHomes()
    Cache.occupiedHomes = { data = {}, timestamp = 0 }
end

function Cache.getMarketplace()
    if isValid(Cache.marketplace.timestamp, Cache.TTL.marketplace) then
        return Cache.marketplace.data
    end
    return nil
end

function Cache.setMarketplace(data)
    Cache.marketplace = {
        data = data,
        timestamp = os.time()
    }
end

function Cache.invalidateMarketplace()
    Cache.marketplace = { data = {}, timestamp = 0 }
end

function Cache.getSalesBalance(user_id)
    local cached = Cache.salesBalance[user_id]
    if cached and isValid(cached.timestamp, Cache.TTL.salesBalance) then
        return cached.balance
    end
    return nil
end

function Cache.setSalesBalance(user_id, balance)
    Cache.salesBalance[user_id] = {
        balance = balance,
        timestamp = os.time()
    }
end

function Cache.invalidateSalesBalance(user_id)
    Cache.salesBalance[user_id] = nil
end

function Cache.clearSalesBalanceCache()
    Cache.salesBalance = {}
end

function Cache.invalidateUser(user_id)
    Cache.invalidateUserHome(user_id)
    Cache.invalidateUserFurniture(user_id)
    Cache.invalidateSalesBalance(user_id)
end

function Cache.invalidateGlobal()
    Cache.invalidateOccupiedHomes()
    Cache.invalidateMarketplace()
end

function Cache.clearAll()
    Cache.clearUserHomesCache()
    Cache.clearUserFurnitureCache()
    Cache.invalidateOccupiedHomes()
    Cache.invalidateMarketplace()
    Cache.clearSalesBalanceCache()
    DebugPrint("^2[DS-HOMES]^7 Todos os caches foram limpos", info)
end

function Cache.getStats()
    local stats = {
        userHomes = 0,
        userFurniture = 0,
        occupiedHomes = Cache.occupiedHomes.data and 1 or 0,
        marketplace = Cache.marketplace.data and 1 or 0,
        salesBalance = 0
    }

    for _ in pairs(Cache.userHomes) do
        stats.userHomes = stats.userHomes + 1
    end

    for _ in pairs(Cache.userFurniture) do
        stats.userFurniture = stats.userFurniture + 1
    end

    for _ in pairs(Cache.salesBalance) do
        stats.salesBalance = stats.salesBalance + 1
    end

    return stats
end

function Cache.printStats()
    local stats = Cache.getStats()
    DebugPrint("^3[DS-HOMES Estatísticas do Cache]^7", info)
    DebugPrint(("  Residências do Usuário: ^2%d^7 entradas"):format(stats.userHomes), info)
    DebugPrint(("  Móveis do Usuário: ^2%d^7 entradas"):format(stats.userFurniture), info)
    DebugPrint(("  Residências Ocupadas: ^2%d^7 entradas"):format(stats.occupiedHomes), info)
    DebugPrint(("  Marketplace: ^2%d^7 entradas"):format(stats.marketplace), info)
    DebugPrint(("  Saldo de Vendas: ^2%d^7 entradas"):format(stats.salesBalance), info)
end

function Cache.cleanup()
    local now = os.time()
    local removed = 0

    for user_id, cached in pairs(Cache.userHomes) do
        if not isValid(cached.timestamp, Cache.TTL.userHomes) then
            Cache.userHomes[user_id] = nil
            removed = removed + 1
        end
    end

    for user_id, cached in pairs(Cache.userFurniture) do
        if not isValid(cached.timestamp, Cache.TTL.userFurniture) then
            Cache.userFurniture[user_id] = nil
            removed = removed + 1
        end
    end

    for user_id, cached in pairs(Cache.salesBalance) do
        if not isValid(cached.timestamp, Cache.TTL.salesBalance) then
            Cache.salesBalance[user_id] = nil
            removed = removed + 1
        end
    end

    if removed > 0 then
        DebugPrint(("^3[DS-HOMES]^7 Cache cleanup: ^2%d^7 entradas expiradas removidas"):format(removed), info)
    end
end

CreateThread(function()
    while true do
        Wait(300000)
        Cache.cleanup()
    end
end)

DebugPrint("^2[DS-HOMES]^7 Sistema de cache inicializado com sucesso", info)

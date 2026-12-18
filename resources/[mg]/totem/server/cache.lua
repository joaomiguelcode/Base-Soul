Cache = {
    restaurantStatus = {},
    orders = {},
    userOrders = {},
    restaurantOrders = {}
}

local CACHE_DURATION = Config.CacheDuration or 300000
local MAX_CACHE_SIZE = Config.MaxCacheSize or 1000


function Cache.Get(cacheType, key)
    if cacheType == "restaurantStatus" then
        if Cache[cacheType] and Cache[cacheType][key] ~= nil then
            return Cache[cacheType][key]
        end
        return nil
    end
    
    local currentTime = GetGameTimer()
    
    if Cache[cacheType] and Cache[cacheType][key] and 
       (currentTime - Cache[cacheType][key].lastUpdate < CACHE_DURATION) then
        return Cache[cacheType][key].data
    end
    
    return nil
end

function Cache.Set(cacheType, key, data)
    if not Cache[cacheType] then 
        Cache[cacheType] = {} 
    end
    
    if cacheType == "restaurantStatus" then
        Cache[cacheType][key] = data
        return
    end
    
    Cache[cacheType][key] = {
        data = data,
        lastUpdate = GetGameTimer()
    }
    
    local cacheSize = 0
    for _ in pairs(Cache[cacheType]) do
        cacheSize = cacheSize + 1
    end
    
    if cacheSize > MAX_CACHE_SIZE then
        local oldestKey = nil
        local oldestTime = GetGameTimer()
        
        for k, v in pairs(Cache[cacheType]) do
            if type(v) == "table" and v.lastUpdate and v.lastUpdate < oldestTime then
                oldestTime = v.lastUpdate
                oldestKey = k
            end
        end
        
        if oldestKey then
            Cache[cacheType][oldestKey] = nil
        end
    end
end

function Cache.Invalidate(cacheType, key)
    if Cache[cacheType] and Cache[cacheType][key] then
        Cache[cacheType][key] = nil
    end
end

function Cache.Clear(cacheType)
    if Cache[cacheType] then
        Cache[cacheType] = {}
    end
end

function Cache.ClearAll()
    Cache.restaurantStatus = {}
    Cache.orders = {}
    Cache.userOrders = {}
    Cache.restaurantOrders = {}
end

_G.Cache = Cache
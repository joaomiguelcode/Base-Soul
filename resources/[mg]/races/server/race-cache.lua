Cache = {
    playerProfiles = {},
    activeRaces = {},
    raceHistory = {},
    leaderboard = {},
    userRaces = {},
    playersWithTablet = {}
}

-- ============================================
-- CONFIGURAÇÕES DE CACHE
-- ============================================

local CACHE_DURATION = {
    playerProfiles = 120000,    
    activeRaces = 5000,         
    raceHistory = 60000,        
    leaderboard = 30000,        
    userRaces = 60000           
}
local MAX_CACHE_SIZE = 100

-- ============================================
-- CACHE FUNCTIONS
-- ============================================
function Cache.Get(cacheType, key)
    if not Cache[cacheType] then
        return nil
    end
    
    local entry = Cache[cacheType][key]
    if not entry then
        return nil
    end
    
    local currentTime = GetGameTimer()
    local age = currentTime - entry.lastUpdate

    local duration = type(CACHE_DURATION) == "table" and CACHE_DURATION[cacheType] or 120000
    
    if age >= duration then
        Cache[cacheType][key] = nil
        return nil
    end
    
    return entry.data
end

function Cache.Set(cacheType, key, data)
    if not Cache[cacheType] then 
        Cache[cacheType] = {} 
    end
    
    Cache[cacheType][key] = {
        data = data,
        lastUpdate = GetGameTimer()
    }

    if math.random(100) <= 5 then 
        Cache.CleanupOldEntries(cacheType)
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
    Cache.playerProfiles = {}
    Cache.activeRaces = {}
    Cache.raceHistory = {}
    Cache.leaderboard = {}
    Cache.userRaces = {}
end

-- ============================================
-- LIMPEZA AUTOMÁTICA
-- ============================================

function Cache.CleanupOldEntries(cacheType)
    if not Cache[cacheType] then return end
    
    local currentTime = GetGameTimer()
    local entries = {}
    
    local duration = type(CACHE_DURATION) == "table" and CACHE_DURATION[cacheType] or 120000

    for key, entry in pairs(Cache[cacheType]) do
        if type(entry) == "table" and entry.lastUpdate then
            table.insert(entries, { key = key, age = currentTime - entry.lastUpdate })
        end
    end
    
    local cacheSize = #entries
    
    if cacheSize > MAX_CACHE_SIZE then
        table.sort(entries, function(a, b)
            return a.age > b.age
        end)
        
        local toRemove = math.ceil(cacheSize * 0.2)
        for i = 1, toRemove do
            if entries[i] then
                Cache[cacheType][entries[i].key] = nil
            end
        end
    end
    
    for _, entry in ipairs(entries) do
        if entry.age >= duration then
            Cache[cacheType][entry.key] = nil
        end
    end
end

-- ============================================
-- LIMPEZA PERIÓDICA AUTOMÁTICA
-- ============================================

CreateThread(function()
    while true do
        Wait(60000)
        
        for cacheType in pairs(Cache) do
            if type(Cache[cacheType]) == "table" and cacheType ~= "CleanupOldEntries" and cacheType ~= "Get" and cacheType ~= "Set" and cacheType ~= "Invalidate" and cacheType ~= "Clear" and cacheType ~= "ClearAll" then
                Cache.CleanupOldEntries(cacheType)
            end
        end
    end
end)

_G.Cache = Cache

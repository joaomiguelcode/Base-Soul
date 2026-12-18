local Cache = {}
local CacheTTL = {}
local CacheCallbacks = {}


---@namespace string
---@callback function
---@return boolean
local function Register(namespace, callback)
    if type(callback) ~= "function" then return false end
    CacheCallbacks[namespace] = callback
    return true
end

-- Função genérica para buscar dados do banco
local function DefaultDBFetch(query, params)
    return exports.oxmysql:query_async(query, params) or {}
end

---@param namespace string
---@param key string
---@param value any
---@param ttl number
---@return boolean
function SetCache(namespace, key, value, ttl)
    if not Cache[namespace] then Cache[namespace] = {} end
    Cache[namespace][key] = value
    if ttl then
        CacheTTL[namespace.."_"..key] = os.time() + ttl
    end
end

---@class CacheOptions
---@field ttl number
---@field run function
---@field forceRefresh boolean
---@field logger boolean
---@field default any
---@field query table

---@param namespace string
---@param key string
---@param opts? CacheOptions
---@return any
function GetCache(namespace, key, opts)
    opts = opts or {}
    local ttl = opts.ttl
    local runProcess = opts.run or nil
    local forceRefresh = opts.forceRefresh or false
    local default = opts.default or nil
    

    local ttlKey = namespace.."_"..key
    local cached = Cache[namespace] and Cache[namespace][key]

    local expired = ttlKey and CacheTTL[ttlKey] and os.time() > CacheTTL[ttlKey]

    if not cached or expired or forceRefresh then
        local query = opts.query or nil
        local logger = opts.logger or nil

        local fetched = nil
        -- elseif CacheCallbacks[namespace] then
        --     fetched = CacheCallbacks[namespace](key)
        if query and type(query) == 'table' then
            local ok, result = pcall(DefaultDBFetch, query[1], query[2])
            if not ok then
                print("Error fetching data for namespace: " .. namespace .. " and key: " .. key .. " " .. result)
                return default
            end

            if runProcess and type(runProcess) == 'function' then
                local ok, result = pcall(runProcess, result)
                if not ok then
                    print("Error running callback for namespace: " .. namespace .. " and key: " .. key .. " " .. result)
                    return default
                end
                fetched = result
            else
                fetched = result
            end
        end

        if fetched ~= nil then
            Cache[namespace] = Cache[namespace] or {}
            Cache[namespace][key] = fetched
            if ttl then
                CacheTTL[ttlKey] = os.time() + ttl
            end
            return fetched
        end

        if logger then
            print("No cache for namespace: " .. namespace .. " and key: " .. key .. " " .. ( query and "query returned nil" or "it is recommended to use the query"))
        end

        return default
    end

    return cached
end

---@param namespace string
---@param key string
---@return boolean
function DeleteCache(namespace, key)
    if Cache[namespace] and Cache[namespace][key] then
        Cache[namespace][key] = nil
    end
    if CacheTTL[namespace.."_"..key] then
        CacheTTL[namespace.."_"..key] = nil
    end
end

---@param namespace string
---@return boolean
function FlushNamespace(namespace)
    Cache[namespace] = {}
end

---@param namespace string
---@return table
function GetNamespace(namespace)
    return Cache[namespace]
end

CreateThread(function()
    while true do
        local now = os.time()
        for k,v in pairs(CacheTTL) do
            if now > v then
                local ns, key = k:match("(.+)_(.+)")
                if ns and key and Cache[ns] then
                    Cache[ns][key] = nil
                end
                CacheTTL[k] = nil
            end
        end
        Wait(60000)
    end
end)

exports("Set", SetCache)
exports("Get", GetCache)
exports("Delete", DeleteCache)
exports("FlushNamespace", FlushNamespace)
exports("GetNamespace", GetNamespace)

print("^2[cache_service]^7 iniciado com sucesso.")

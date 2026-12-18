Database = {}

-- ============================================
-- QUERY EXECUTOR
-- ============================================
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

-- ============================================
-- UTILITY FUNCTIONS
-- ============================================

local function decodeJSON(jsonString)
    if type(jsonString) == "string" then
        local success, decoded = pcall(json.decode, jsonString)
        if success and decoded then
            return decoded
        end
    end
    return jsonString
end

local function processRaceData(race)
    race.id = tostring(race.id)
    race.creator_id = tonumber(race.creator_id)
    race.max_players = tonumber(race.max_players) or race.maxPlayers or 8
    race.laps = tonumber(race.laps) or 1
    race.reward_amount = tonumber(race.reward_amount) or race.rewardAmount or 5000
    race.maxPlayers = race.max_players
    race.rewardAmount = race.reward_amount
    race.status = race.status or 'waiting'
    race.category = race.category or ''
    race.rewardType = race.reward_type or race.rewardType or 'clean'
    race.reward_type = race.rewardType
    race.timeLimit = tonumber(race.time_limit) or race.timeLimit
    
    race.startPosition = decodeJSON(race.start_position) or race.startPosition
    race.startPositions = decodeJSON(race.start_positions) or race.startPositions
    
    if race.checkpoints and type(race.checkpoints) == "string" then
        race.checkpoints = decodeJSON(race.checkpoints) or {}
    elseif not race.checkpoints then
        race.checkpoints = {}
    end
    
    return race
end

-- ============================================
-- PLAYER PROFILES
-- ============================================
function Database.GetPlayerProfile(userId, cb)
    local query = [[
        SELECT 
            user_id,
            name,
            avatar,
            banner,
            total_races as totalRaces,
            wins,
            podiums,
            total_distance as totalDistance,
            best_lap_time as bestLapTime,
            favorite_category as favoriteCategory,
            rank,
            rank_icon as rankIcon
        FROM races_player_profiles 
        WHERE user_id = ? 
        LIMIT 1
    ]]
    local params = {userId}
    
    executeQuery(query, params, function(result)
        if result and result[1] then
            if cb then cb(result[1]) end
        else
            if cb then cb(nil) end
        end
    end, "fetchAll")
end

function Database.CreatePlayerProfile(userId, name, cb)
    local query = [[
        INSERT INTO races_player_profiles 
        (user_id, name, avatar, banner, total_races, wins, podiums, total_distance, best_lap_time, favorite_category, rank, rank_icon) 
        VALUES (?, ?, '', 'default', 0, 0, 0, 0, 0, '', 'Iniciante', '🏁')
    ]]
    local params = {userId, name}
    
    executeQuery(query, params, function(result)
        if cb then cb(result) end
    end, "insert")
end

function Database.UpdatePlayerProfile(userId, data, cb)
    local query = [[
        UPDATE races_player_profiles 
        SET name = ?, avatar = ?, banner = ?, updated_at = NOW()
        WHERE user_id = ?
    ]]
    local params = {data.name, data.avatar or '', data.banner or 'default', userId}
    
    executeQuery(query, params, function(result)
        if cb then cb(result and result > 0) end
    end)
end

-- ============================================
-- RACES CRUD
-- ============================================
function Database.CreateRace(raceData, cb)
    local query = [[
        INSERT INTO races 
        (creator_id, name, category, max_players, laps, reward_amount, reward_type, status, start_position, start_positions, checkpoints, time_limit) 
        VALUES (?, ?, ?, ?, ?, ?, ?, 'waiting', ?, ?, ?, ?)
    ]]
    
    local creatorId = tonumber(raceData.creator_id) or raceData.creator_id
    local checkpointsJson = json.encode(raceData.checkpoints or {}) or "[]"
    local startPositionJson = json.encode(raceData.startPosition or {}) or "null"
    local startPositionsJson = json.encode(raceData.startPositions or {}) or "[]"
    
    local params = {
        creatorId,
        raceData.name,
        raceData.category,
        raceData.maxPlayers,
        raceData.laps,
        raceData.rewardAmount,
        raceData.rewardType,
        startPositionJson,
        startPositionsJson,
        checkpointsJson,
        raceData.timeLimit
    }
    
    executeQuery(query, params, function(result)
        if cb then cb(result) end
    end, "insert")
end

function Database.GetRaceById(raceId, cb)
    local query = "SELECT * FROM races WHERE id = ? LIMIT 1"
    local params = {raceId}
    
    executeQuery(query, params, function(result)
        if result and result[1] then
            local race = processRaceData(result[1])
            if cb then cb(race) end
        else
            if cb then cb(nil) end
        end
    end, "fetchAll")
end

function Database.GetUserRaces(userId, cb)
    local query = [[ SELECT * FROM races ORDER BY created_at DESC LIMIT 35 ]]
    local params = {}
    
    executeQuery(query, params, function(result)
        if result then
            for i, race in ipairs(result) do
                result[i] = processRaceData(race)
            end
        end
        if cb then cb(result or {}) end
    end, "fetchAll")
end

function Database.UpdateRace(raceId, raceData, cb)
    local updateFields = {}
    local params = {}
    
    if raceData.name then
        table.insert(updateFields, "name = ?")
        table.insert(params, raceData.name)
    end
    
    if raceData.category then
        table.insert(updateFields, "category = ?")
        table.insert(params, raceData.category)
    end
    
    if raceData.maxPlayers then
        table.insert(updateFields, "max_players = ?")
        table.insert(params, raceData.maxPlayers)
    end
    
    if raceData.laps then
        table.insert(updateFields, "laps = ?")
        table.insert(params, raceData.laps)
    end
    
    if raceData.rewardAmount then
        table.insert(updateFields, "reward_amount = ?")
        table.insert(params, raceData.rewardAmount)
    end
    
    if raceData.rewardType then
        table.insert(updateFields, "reward_type = ?")
        table.insert(params, raceData.rewardType)
    end
    
    if raceData.checkpoints then
        table.insert(updateFields, "checkpoints = ?")
        table.insert(params, json.encode(raceData.checkpoints))
    end
    
    if raceData.startPositions then
        table.insert(updateFields, "start_positions = ?")
        table.insert(params, json.encode(raceData.startPositions))
    end
    
    if raceData.timeLimit ~= nil then
        table.insert(updateFields, "time_limit = ?")
        table.insert(params, raceData.timeLimit)
    end
    
    if #updateFields == 0 then
        if cb then cb(false) end
        return
    end
    
    table.insert(updateFields, "updated_at = NOW()")
    table.insert(params, raceId)
    
    local query = "UPDATE races SET " .. table.concat(updateFields, ", ") .. " WHERE id = ?"
    
    executeQuery(query, params, function(result)
        if cb then cb(result and result > 0) end
    end)
end

function Database.DeleteRace(raceId, cb)
    local query = "DELETE FROM races WHERE id = ? LIMIT 1"
    local params = {raceId}
    
    executeQuery(query, params, function(result)
        if cb then cb(result and result > 0) end
    end)
end

function Database.GetActiveRaces(cb)

    local cached = Cache.Get("activeRaces", "all")
    if cached then
        if cb then cb(cached) end
        return
    end
    
    local query = [[ SELECT * FROM races WHERE status IN ('waiting', 'starting', 'active') ORDER BY created_at DESC LIMIT 50]]
    
    executeQuery(query, {}, function(result)
        if result then
            for i, race in ipairs(result) do
                result[i] = processRaceData(race)
            end
            Cache.Set("activeRaces", "all", result)
        end
        if cb then cb(result or {}) end
    end, "fetchAll")
end

-- ============================================
-- RACE HISTORY & STATS
-- ============================================

function Database.GetRaceHistory(userId, cb)

    local cacheKey = tostring(userId)
    local cached = Cache.Get("raceHistory", cacheKey)
    if cached then
        if cb then cb(cached) end
        return
    end
    
    local query = [[
        SELECT 
            race_number,
            race_id,
            race_name as name,
            category,
            position,
            total_players as totalPlayers,
            time,
            prize,
            DATE_FORMAT(created_at, '%d/%m/%Y') as date
        FROM races_history 
        WHERE user_id = ? 
        ORDER BY created_at DESC 
        LIMIT 50
    ]]
    local params = {userId}
    
    executeQuery(query, params, function(result)
        if result then
            Cache.Set("raceHistory", cacheKey, result)
        end
        if cb then cb(result or {}) end
    end, "fetchAll")
end

function Database.GetLeaderboard(category, cb)
    if type(category) == "function" then
        cb = category
        category = nil
    end
    
    if category == "all" or category == nil or category == "" then
        local cached = Cache.Get("leaderboard", "global")
        if cached then
            if cb then cb(cached) end
            return
        end
        
        local query = [[
            SELECT 
                user_id,
                name,
                avatar,
                wins,
                total_races as totalRaces,
                best_lap_time as bestTime,
                CASE 
                    WHEN total_races > 0 THEN (wins * 100.0 / total_races)
                    ELSE 0 
                END as winRate
            FROM races_player_profiles
            WHERE total_races > 0
            ORDER BY wins DESC, winRate DESC, best_lap_time ASC
            LIMIT 100
        ]]
        
        executeQuery(query, {}, function(result)
            if result then
                Cache.Set("leaderboard", "global", result)
            end
            if cb then cb(result or {}) end
        end, "fetchAll")
    else
        local cacheKey = "leaderboard_" .. tostring(category)
        local cached = Cache.Get("leaderboard", cacheKey)
        if cached then
            if cb then cb(cached) end
            return
        end
        
        local query = [[
            SELECT 
                rpp.user_id,
                COALESCE(rpp.name, 'Jogador') as name,
                rpp.avatar,
                COUNT(rh.id) as totalRaces,
                SUM(CASE WHEN rh.position = 1 THEN 1 ELSE 0 END) as wins,
                MIN(rh.time) as bestTime,
                CASE 
                    WHEN COUNT(rh.id) > 0 THEN (SUM(CASE WHEN rh.position = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(rh.id))
                    ELSE 0 
                END as winRate
            FROM races_player_profiles rpp
            INNER JOIN races_history rh ON rpp.user_id = rh.user_id
            WHERE rh.category = ?
            GROUP BY rpp.user_id, rpp.name, rpp.avatar
            HAVING COUNT(rh.id) > 0
            ORDER BY wins DESC, winRate DESC, bestTime ASC
            LIMIT 100
        ]]
        
        local params = {category}
        
        executeQuery(query, params, function(result)
            if result then
                Cache.Set("leaderboard", cacheKey, result)
            end
            if cb then cb(result or {}) end
        end, "fetchAll")
    end
end

function Database.GetRaceTopPlayers(raceId, cb)
    local query = [[
        SELECT 
            rh.user_id,
            COALESCE(rpp.name, 'Jogador') as name,
            rh.position,
            rh.time,
            rh.prize
        FROM races_history rh
        LEFT JOIN races_player_profiles rpp ON rh.user_id = rpp.user_id
        WHERE rh.race_id = ?
        ORDER BY rh.time ASC
        LIMIT 3
    ]]
    local params = {raceId}
    
    executeQuery(query, params, function(result)
        if cb then cb(result or {}) end
    end, "fetchAll")
end


local raceNumberCache = {}

function Database.SaveRaceHistory(data, cb)

    local cacheKey = "raceNumber_" .. data.user_id
    local raceNumber = raceNumberCache[cacheKey] or 0
    raceNumber = raceNumber + 1
    raceNumberCache[cacheKey] = raceNumber
    
    local insertQuery = [[
        INSERT INTO races_history 
        (race_number, race_id, user_id, race_name, category, position, total_players, time, prize, created_at) 
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())
    ]]
    
    local params = {
        raceNumber,
        data.race_id,
        data.user_id,
        data.race_name,
        data.category,
        data.position,
        data.total_players,
        data.time,
        data.prize
    }
    
    executeQuery(insertQuery, params, function(insertResult)

        Cache.Invalidate("raceHistory", tostring(data.user_id))
        
        if cb then cb(insertResult and true or false, raceNumber) end
    end, "insert")
end


CreateThread(function()
    Wait(2000) 
    local query = "SELECT user_id, COALESCE(MAX(race_number), 0) as max_number FROM races_history GROUP BY user_id"
    executeQuery(query, {}, function(result)
        if result then
            for _, row in ipairs(result) do
                raceNumberCache["raceNumber_" .. row.user_id] = row.max_number
            end
        end
    end, "fetchAll")
end)


local statsUpdateQueue = {}
local statsUpdateTimer = nil

function Database.UpdatePlayerStats(userId, data, cb)

    if not statsUpdateQueue[userId] then
        statsUpdateQueue[userId] = {
            wins = 0,
            podiums = 0,
            races = 0,
            bestLapTime = nil
        }
    end
    
    local queue = statsUpdateQueue[userId]
    queue.races = queue.races + 1
    queue.wins = queue.wins + (data.position == 1 and not data.eliminated and 1 or 0)
    queue.podiums = queue.podiums + (data.position <= 3 and not data.eliminated and 1 or 0)
    
    local lapTime = data.time or 0
    if lapTime > 0 then
        if not queue.bestLapTime or lapTime < queue.bestLapTime then
            queue.bestLapTime = lapTime
        end
    end
    

    Cache.Invalidate("playerProfiles", tostring(userId))
    

    if not statsUpdateTimer then
        statsUpdateTimer = SetTimeout(2000, function() 
            local updates = {}
            for uid, stats in pairs(statsUpdateQueue) do
                table.insert(updates, {userId = uid, stats = stats})
            end
            statsUpdateQueue = {}
            statsUpdateTimer = nil
            

            for _, update in ipairs(updates) do
                local query = [[
                    UPDATE races_player_profiles 
                    SET 
                        total_races = total_races + ?,
                        wins = wins + ?,
                        podiums = podiums + ?,
                        best_lap_time = CASE 
                            WHEN best_lap_time = 0 OR ? < best_lap_time THEN ?
                            ELSE best_lap_time
                        END,
                        updated_at = NOW()
                    WHERE user_id = ?
                ]]
                
                local params = {
                    update.stats.races,
                    update.stats.wins,
                    update.stats.podiums,
                    update.stats.bestLapTime or 0,
                    update.stats.bestLapTime or 0,
                    update.userId
                }
                
                executeQuery(query, params, nil)
            end
        end)
    end
    
    if cb then cb(true) end
end

_G.RacesDatabase = Database

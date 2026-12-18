Database = {}

local function executeQuery(query, params, callback, queryType)
    queryType = queryType or "execute"
    
    if MySQL and MySQL.Async then
        if queryType == "fetchAll" then
            MySQL.Async.fetchAll(query, params, callback)
        elseif queryType == "insert" then
            MySQL.Async.insert(query, params, callback)
        else
            MySQL.Async.execute(query, params, callback)
        end
    elseif exports.oxmysql then
        if queryType == "fetchAll" then
            exports.oxmysql:fetch_all(query, params, callback)
        elseif queryType == "insert" then
            exports.oxmysql:insert(query, params, callback)
        else
            exports.oxmysql:execute(query, params, callback)
        end
    else
        print("^1[ActionMenu]^7 ERRO: MySQL não encontrado!")
        if callback then callback(false) end
    end
end

function Database.CreateAction(data, createdBy, cb)
    local query = "INSERT INTO police_actions (name, radio, member_limit, created_by) VALUES (?, ?, ?, ?)"
    executeQuery(query, {data.name, data.radio, data.memberLimit, createdBy}, function(result)
        if result then
            local memberQuery = "INSERT INTO police_action_members (action_id, user_id, status) VALUES (?, ?, 'escalated')"
            executeQuery(memberQuery, {result, createdBy}, function()
                if cb then cb(result) end
            end)
        else
            if cb then cb(result) end
        end
    end, "insert")
end

function Database.GetActions(cb)
    local actionsQuery = [[
        SELECT
            pa.id, pa.name, pa.radio, pa.member_limit AS memberLimit, pa.status, pa.created_by AS createdById,
            pa.created_at,
            u_creator.name as creatorName, u_creator.name2 as creatorName2
        FROM police_actions pa
        LEFT JOIN characters u_creator ON u_creator.id = pa.created_by
        WHERE pa.status NOT IN ('completed', 'cancelled', 'expired')
        ORDER BY pa.created_at DESC
    ]]

    executeQuery(actionsQuery, {}, function(actions)
        if not actions or #actions == 0 then
            if cb then cb({}) end
            return
        end

        local ids = {}
        local actionsById = {}
        for _, action in ipairs(actions) do
            action.members = {}
            actionsById[action.id] = action
            ids[#ids + 1] = action.id
        end

        local placeholders = string.rep("?,", #ids):sub(1, -2)
        local memberQuery = string.format([[
            SELECT pam.user_id as id, pam.action_id, pam.status, pam.responsibility, u.name, u.name2
            FROM police_action_members pam
            LEFT JOIN characters u ON u.id = pam.user_id
            WHERE pam.action_id IN (%s)
        ]], placeholders)

        executeQuery(memberQuery, ids, function(members)
            if members then
                for _, m in ipairs(members) do
                    local a = actionsById[m.action_id]
                    if a then
                        a.members[#a.members + 1] = m
                    end
                end
            end
            if cb then cb(actions) end
        end, "fetchAll")
    end, "fetchAll")
end

function Database.ApplyToAction(actionId, userId, cb)
    local query = "INSERT INTO police_action_members (action_id, user_id, status) VALUES (?, ?, 'candidate')"
    executeQuery(query, {actionId, userId}, function()
        if cb then cb() end
    end)
end

function Database.UpdateMemberStatus(actionId, userId, status, cb)
    local query = "UPDATE police_action_members SET status = ? WHERE action_id = ? AND user_id = ?"
    executeQuery(query, {status, actionId, userId}, function()
        if cb then cb() end
    end)
end

function Database.RemoveMember(actionId, userId, cb)
    local query = "DELETE FROM police_action_members WHERE action_id = ? AND user_id = ?"
    executeQuery(query, {actionId, userId}, function()
        if cb then cb() end
    end)
end

function Database.UpdateActionStatus(actionId, status, result, cb)
    local query
    local params
    if status == 'completed' and (result == 'victory' or result == 'defeat') then
        query = "UPDATE police_actions SET status = ?, result = ? WHERE id = ?"
        params = {status, result, actionId}
    else
        query = "UPDATE police_actions SET status = ? WHERE id = ?"
        params = {status, actionId}
    end
    executeQuery(query, params, function()
        if cb then cb() end
    end)
end

function Database.GetActionById(actionId, cb)
    local query = [[
        SELECT 
            pa.id, pa.name, pa.radio, pa.member_limit AS memberLimit, pa.status, pa.created_by AS createdById,
            pa.created_at,
            u_creator.name as creatorName, u_creator.name2 as creatorName2
        FROM police_actions pa
        LEFT JOIN characters u_creator ON u_creator.id = pa.created_by
        WHERE pa.id = ?
    ]]
    
    executeQuery(query, {actionId}, function(result)
        if result and result[1] then
            if cb then cb(result[1]) end
        else
            if cb then cb(nil) end
        end
    end, "fetchAll")
end

function Database.GetEscalatedMembers(actionId, cb)
    local query = [[
        SELECT pam.user_id as id
        FROM police_action_members pam
        WHERE pam.action_id = ? AND pam.status = 'escalated'
    ]]
    
    executeQuery(query, {actionId}, function(result)
        local members = {}
        if result then
            for _, row in ipairs(result) do
                table.insert(members, tonumber(row.id))
            end
        end
        if cb then cb(members) end
    end, "fetchAll")
end

function Database.GetEscalatedMembersWithResponsibilities(actionId, cb)
    local query = [[
        SELECT pam.user_id as id, pam.responsibility
        FROM police_action_members pam
        WHERE pam.action_id = ? AND pam.status = 'escalated'
    ]]
    
    executeQuery(query, {actionId}, function(result)
        local members = {}
        if result then
            for _, row in ipairs(result) do
                table.insert(members, {
                    id = tonumber(row.id),
                    responsibility = row.responsibility or "Sem responsabilidade"
                })
            end
        end
        if cb then cb(members) end
    end, "fetchAll")
end

function Database.UpdateMemberResponsibility(actionId, userId, responsibility, cb)
    local query = "UPDATE police_action_members SET responsibility = ? WHERE action_id = ? AND user_id = ?"
    executeQuery(query, {responsibility, actionId, userId}, function(result)
        if cb then cb(result) end
    end)
end


function Database.GetUserStats(userId, cb)
    local query = [[
        SELECT
            COUNT(DISTINCT pa.id) AS total_participations,
            COUNT(DISTINCT CASE WHEN pa.status = 'completed' AND pa.result = 'victory' THEN pa.id END) AS victories,
            COUNT(DISTINCT CASE WHEN pa.status = 'completed' AND pa.result = 'defeat' THEN pa.id END) AS defeats
        FROM police_actions pa
        WHERE YEARWEEK(pa.created_at, 1) = YEARWEEK(NOW(), 1)
           AND (
                pa.created_by = ?
           OR EXISTS (
                SELECT 1
                FROM police_action_members pam
                WHERE pam.action_id = pa.id
                  AND pam.status = 'escalated'
                  AND pam.user_id = ?
           ))
    ]]

    executeQuery(query, {userId, userId}, function(result)
        if result and result[1] then
            if cb then
                cb({
                    total = tonumber(result[1].total_participations) or 0,
                    victories = tonumber(result[1].victories) or 0,
                    defeats = tonumber(result[1].defeats) or 0
                })
            end
        else
            if cb then cb({ total = 0, victories = 0, defeats = 0 }) end
        end
    end, "fetchAll")
end

function Database.GetGlobalStats(cb)
    local query = [[
        SELECT 
            COUNT(*) AS total_completed,
            SUM(CASE WHEN result = 'victory' THEN 1 ELSE 0 END) AS victories,
            SUM(CASE WHEN result = 'defeat' THEN 1 ELSE 0 END) AS defeats
        FROM police_actions
        WHERE status = 'completed' AND YEARWEEK(created_at, 1) = YEARWEEK(NOW(), 1)
    ]]

    executeQuery(query, {}, function(result)
        if result and result[1] then
            if cb then
                cb({
                    total = tonumber(result[1].total_completed) or 0,
                    victories = tonumber(result[1].victories) or 0,
                    defeats = tonumber(result[1].defeats) or 0
                })
            end
        else
            if cb then cb({ total = 0, victories = 0, defeats = 0 }) end
        end
    end, "fetchAll")
end

function Database.GetActionStats(actionName, cb)
    local query = [[
        SELECT 
            COUNT(*) AS total_completed,
            SUM(CASE WHEN result = 'victory' THEN 1 ELSE 0 END) AS victories,
            SUM(CASE WHEN result = 'defeat' THEN 1 ELSE 0 END) AS defeats
        FROM police_actions
        WHERE name = ? AND status = 'completed' AND YEARWEEK(created_at, 1) = YEARWEEK(NOW(), 1)
    ]]

    executeQuery(query, {actionName}, function(result)
        if result and result[1] then
            if cb then
                cb({
                    total = tonumber(result[1].total_completed) or 0,
                    victories = tonumber(result[1].victories) or 0,
                    defeats = tonumber(result[1].defeats) or 0
                })
            end
        else
            if cb then cb({ total = 0, victories = 0, defeats = 0 }) end
        end
    end, "fetchAll")
end


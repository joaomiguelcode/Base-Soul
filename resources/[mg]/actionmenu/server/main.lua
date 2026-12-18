local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

local Cache = {
    players = {},
    actions = {},
    robberyActions = {},
    userIdentities = {},
    userStats = {},
    globalStats = nil,
    actionStats = {},
    lastUpdate = {
        actions = 0,
        robberyActions = 0,
        userIdentities = 0,
        userStats = 0,
        globalStats = 0,
        actionStats = 0
    }
}

local SearchCooldown = {
    last = {},
    duration = 3000 
}

local CACHE_DURATION = 3600000



function GetUserInfo(user_id, cb)
    local currentTime = GetGameTimer()
    local cacheKey = tostring(user_id)

    if Cache.userIdentities[cacheKey] and (currentTime - Cache.lastUpdate.userIdentities < CACHE_DURATION) then
        local cachedInfo = Cache.userIdentities[cacheKey]
        if cb then cb(cachedInfo) end
        return
    end

    local identity = vRP.getUserIdentity(user_id)
    if not identity then
        if cb then cb(nil) end
        return
    end

    local rank = GetUserRank(user_id)
    local displayNameForDIP = Config.policeUnits and type(Config.policeUnits["DIP"]) == "string" and Config.policeUnits["DIP"] or "Agente Dip"
    local name = (vRP.HasGroup(user_id, "DIP") and displayNameForDIP) or (identity.name and identity.name2 and (identity.name .. " " .. identity.name2) or identity.name or "Nome Indefinido")
    local userInfo = {
        id = user_id,
        name = name,
        firstname = identity.name,
        lastname = identity.name2,
        rank = rank
    }

    Cache.userIdentities[cacheKey] = {
        id = userInfo.id,
        name = userInfo.name,
        firstname = userInfo.firstname,
        lastname = userInfo.lastname,
        rank = userInfo.rank
    }
    Cache.lastUpdate.userIdentities = currentTime

    if cb then cb(userInfo) end
end

function HasPermission(source)
    local user_id = vRP.getUserId(source)
    if not user_id then return false end

    local ped = GetPlayerPed(source)
    if ped and GetEntityHealth(ped) <= 100 then
        return false
    end

    for _, permission in ipairs(Config.Permissions) do
        if vRP.hasPermission(user_id, permission) then
            return true
        end
    end
    return false
end

function HasCreateActionPermission(source)
    local user_id = vRP.getUserId(source)
    if not user_id then return false end

    if not vRP.HasGroup then return false end

    if Config.CreateActionPermissions then
        for group, minLevel in pairs(Config.CreateActionPermissions) do
            if vRP.HasGroup(user_id, group, minLevel) then
                return true
            end
        end
    end

    return false
end

function HasAdminPermission(source)
    if not vRP then return false end
    if not vRP.getUserId then return false end

    local user_id = vRP.getUserId(source)
    if not user_id then return false end

    if not vRP.HasGroup then return false end

    local hasPolice7 = vRP.HasGroup(user_id, "Police", 7)
    if hasPolice7 then return true end

    local hasCore1 = vRP.HasGroup(user_id, "Core", 1)
    if hasCore1 then return true end

    if Config.AdminPermissions and #Config.AdminPermissions > 0 then
        for _, permission in ipairs(Config.AdminPermissions) do
            if vRP.hasPermission and vRP.hasPermission(user_id, permission) then
                return true
            end
        end
    end

    if Config.AdminIDs and #Config.AdminIDs > 0 then
        for _, adminId in ipairs(Config.AdminIDs) do
            if user_id == adminId then
                return true
            end
        end
    end

    return false
end

function GetUserRank(user_id)
    -- if vRP.HasGroup(user_id, "Core") then
    --     if vRP.HasGroup(user_id, "Core", 1) then
    --         return "Comando Core"
    --     elseif vRP.HasGroup(user_id, "Core", 2) then
    --         return "Instrutor Core"
    --     elseif vRP.HasGroup(user_id, "Core", 3) then
    --         return "Core"
    --     else
    --         return "Core"
    --     end
    -- end
    if Config.policeUnits then
        for perm, displayName in pairs(Config.policeUnits) do
            if vRP.HasGroup(user_id, perm) then
                if type(displayName) == "string" and displayName ~= "" then
                    return displayName
                end
                return perm
            end
        end
    end

    if vRP.HasGroup(user_id, "Police") then
        local policeHierarchy = {
            "Comando Geral", "Sub-Comando", "Coronel", "Tenente-Coronel", "Major",
            "Capitão", "Aspirante-Capitão", "Tenente", "Sub-Tenente", "Sargento",
            "Cabo", "Soldado", "Recruta"
        }

        for level = 1, #policeHierarchy do
            if vRP.HasGroup(user_id, "Police", level) then
                return policeHierarchy[level]
            end
        end

        return "Oficial"
    end

    return "Oficial"
end

function BroadcastNotificationToAllPlayers(notificationType, message, duration)
    TriggerClientEvent("Notify", -1, notificationType, message, duration or 5000)
end

function GetAllActionParticipants(actionId, callback)
    Database.GetActionById(actionId, function(actionData)
        if not actionData then
            if callback then callback({}) end
            return
        end

        local participants = {}
        local creatorId = tonumber(actionData.createdById)
        
        if creatorId then
            table.insert(participants, {id = creatorId, responsibility = "Criador"})
        end

        Database.GetEscalatedMembersWithResponsibilities(actionId, function(escalatedMembers)
            for _, member in ipairs(escalatedMembers) do
                local isDuplicate = false
                for _, existingParticipant in ipairs(participants) do
                    if existingParticipant.id == member.id then
                        isDuplicate = true
                        break
                    end
                end
                
                if not isDuplicate then
                    table.insert(participants, {id = member.id, responsibility = member.responsibility})
                end
            end
            
            if callback then callback(participants) end
        end)
    end)
end

function SendDiscordLog(webhookType, title, description, color, fields)
    if not Config.Discord or not Config.Discord.WebhookEnabled then
        return
    end

    local webhookUrl = nil

    if webhookType == "actionCreated" and Config.Discord.Webhooks.ActionCreated and Config.Discord.Webhooks.ActionCreated ~= "https://discord.com/api/webhooks/WEBHOOK_ACAO_CRIADA_AQUI" then
        webhookUrl = Config.Discord.Webhooks.ActionCreated
    elseif webhookType == "victory" and Config.Discord.Webhooks.Victory and Config.Discord.Webhooks.Victory ~= "https://discord.com/api/webhooks/WEBHOOK_VITORIA_AQUI" then
        webhookUrl = Config.Discord.Webhooks.Victory
    elseif webhookType == "defeat" and Config.Discord.Webhooks.Defeat and Config.Discord.Webhooks.Defeat ~= "https://discord.com/api/webhooks/WEBHOOK_DERROTA_AQUI" then
        webhookUrl = Config.Discord.Webhooks.Defeat
    elseif webhookType == "cancelled" and Config.Discord.Webhooks.Cancelled and Config.Discord.Webhooks.Cancelled ~= "https://discord.com/api/webhooks/WEBHOOK_CANCELADA_AQUI" then
        webhookUrl = Config.Discord.Webhooks.Cancelled
    end

    if not webhookUrl then
        return
    end

    local message = {
        {
            title = title,
            description = description,
            fields = fields or {},
            color = color or 3553599,
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
        }
    }

    PerformHttpRequest(webhookUrl, function(err, text, headers) end, 'POST', json.encode({ embeds = message }),
        { ['Content-Type'] = 'application/json' })

    if webhookType == "victory" or webhookType == "defeat" then
        local lines = {}
        for _, field in ipairs(fields or {}) do
            local val = tostring(field.value or ""):gsub("```", "")
            table.insert(lines, "**" .. tostring(field.name) .. ":** " .. val)
        end
        exports["vrp"]:Embed("action_resultado", table.concat(lines, "\n"))
    end
end

function HasFinalizePermission(source)
    local user_id = vRP.getUserId(source)
    if not user_id then return false end

    if vRP.HasGroup(user_id, "Core", 3) then
        return true
    end

    if vRP.HasGroup(user_id, "Police", 6) then
        return true
    end

    return false
end

function HasManageAnyActionPermission(source)
    local user_id = vRP.getUserId(source)
    if not user_id then return false end
    if not Config.ManageAnyActionGroups then return false end
    if not vRP.HasGroup then return false end

    for _, entry in ipairs(Config.ManageAnyActionGroups) do
        if type(entry) == "string" then
            if vRP.HasGroup(user_id, entry) then
                return true
            end
        elseif type(entry) == "table" and entry[1] and entry[2] then
            if vRP.HasGroup(user_id, entry[1], entry[2]) then
                return true
            end
        end
    end
    return false
end

function HasGraficsPermission(source)
    local user_id = vRP.getUserId(source)
    if not user_id then return false end

    if not vRP.HasGroup then return false end

    if Config.CanViewGrafics then
        for group, minLevel in pairs(Config.CanViewGrafics) do
            if vRP.HasGroup(user_id, group, minLevel) then
                return true
            end
        end
    end

    return false
end

function CheckAndCloseExpiredActions()
    Database.GetActions(function(actions)
        if not actions or #actions == 0 then return end
        
        local currentTimestamp = os.time()
        
        for _, action in ipairs(actions) do
            if action.created_at then
                local createdTimestamp = nil
                if type(action.created_at) == "number" then
                    createdTimestamp = math.floor(action.created_at / 1000) 
                elseif type(action.created_at) == "string" then
                    local year, month, day, hour, min, sec = string.match(action.created_at, "(%d+)-(%d+)-(%d+) (%d+):(%d+):(%d+)")
                    if year then
                        createdTimestamp = os.time({
                            year = tonumber(year),
                            month = tonumber(month),
                            day = tonumber(day),
                            hour = tonumber(hour),
                            min = tonumber(min),
                            sec = tonumber(sec)
                        })
                    end
                end
                
                if createdTimestamp then
                    local elapsedSeconds = currentTimestamp - createdTimestamp
                    
                    if elapsedSeconds >= 3600 then
                        Database.UpdateActionStatus(action.id, "expired", nil, function()
                            Cache.actions = {}
                            Cache.lastUpdate.actions = 0
                            
                            local currentTime = GetGameTimer()
                            loadAndCacheActions(currentTime, function(formattedActions)
                                Cache.actions = formattedActions
                                Cache.lastUpdate.actions = currentTime
                                
                                for Source, _ in pairs(Cache.players) do
                                    TriggerClientEvent('police:syncActions', Source, formattedActions)
                                    Wait(10)
                                end
                            end)
                            
                            local creatorId = tonumber(action.createdById or action.created_by)
                            if creatorId then
                                vRP._SetAction(creatorId, false)
                                local creatorSource = vRP.getUserSource(creatorId)
                                if creatorSource then
                                    TriggerClientEvent("service:actionModeStatus", creatorSource, false)
                                end
                            end
                            
                            Database.GetEscalatedMembers(action.id, function(escalatedMembers)
                                if escalatedMembers then
                                    for _, memberId in ipairs(escalatedMembers) do
                                        if memberId then
                                            vRP._SetAction(memberId, false)
                                            local memberSource = vRP.getUserSource(memberId)
                                            if memberSource then
                                                TriggerClientEvent("service:actionModeStatus", memberSource, false)
                                            end
                                        end
                                    end
                                end
                            end)
                        end)
                    end
                end
            end
        end
    end)
end

function SyncActionsForPlayer(source)
    local currentTime = GetGameTimer()

    if Cache.actions and Cache.lastUpdate.actions > 0 and (currentTime - Cache.lastUpdate.actions < CACHE_DURATION) then
        TriggerClientEvent('police:syncActions', source, Cache.actions)
    else
        if not Cache.actions or Cache.lastUpdate.actions == 0 then
            loadAndCacheActions(currentTime, function(formattedActions)
                TriggerClientEvent('police:syncActions', source, formattedActions)
            end)
        else
            TriggerClientEvent('police:syncActions', source, Cache.actions)
        end
    end
    if Cache.robberyActions and Cache.lastUpdate.robberyActions > 0 and (currentTime - Cache.lastUpdate.robberyActions < CACHE_DURATION) then
        local robberyActionsArray = {}
        for _, action in pairs(Cache.robberyActions) do
            table.insert(robberyActionsArray, action)
        end
        TriggerClientEvent('police:syncRobberyActions', source, robberyActionsArray)
    end
end

function loadAndCacheActions(currentTime, callback)
    Database.GetActions(function(actions)
        local userIds = {}
        local userIdSet = {}

        for _, action in ipairs(actions) do
            local creatorId = tostring(action.createdById or action.created_by)
            if not userIdSet[creatorId] then
                table.insert(userIds, creatorId)
                userIdSet[creatorId] = true
            end

            if action.members then
                for _, member in ipairs(action.members) do
                    local memberId = tostring(member.id)
                    if not userIdSet[memberId] then
                        table.insert(userIds, memberId)
                        userIdSet[memberId] = true
                    end
                end
            end
        end

        local formattedActions = {}

        for _, action in ipairs(actions) do
            local candidates = {}
            local escalated = {}

            if action.members then
                for _, member in ipairs(action.members) do
                    local memberId = tonumber(member.id)
                    local displayNameForDIP = Config.policeUnits and type(Config.policeUnits["DIP"]) == "string" and Config.policeUnits["DIP"] or "Agente Dip"
                    local memberName = (vRP.HasGroup(memberId, "DIP") and displayNameForDIP) or (member.name and member.name2 and (member.name .. " " .. member.name2) or member.name or "Nome Indefinido")
                    local memberData = {
                        id = tostring(member.id),
                        name = memberName,
                        rank = GetUserRank(memberId),
                        responsibility = member.responsibility or nil
                    }

                    if member.status == 'candidate' then
                        table.insert(candidates, memberData)
                    elseif member.status == 'escalated' then
                        table.insert(escalated, memberData)
                    end
                end
            end

            local frontendStatus = "Escalação Pendente"
            if action.status == "active" then
                frontendStatus = "Em Andamento"
            elseif action.status == "expired" then
                frontendStatus = "Expirada"
            end

            local creatorId = tostring(action.createdById or action.created_by)
            local creatorIdNum = tonumber(creatorId)
            local displayNameForDIP = Config.policeUnits and type(Config.policeUnits["DIP"]) == "string" and Config.policeUnits["DIP"] or "Agente Dip"
            local creatorName = (vRP.HasGroup(creatorIdNum, "DIP") and displayNameForDIP) or (action.creatorName and action.creatorName2 and (action.creatorName .. " " .. action.creatorName2) or action.creatorName or "Nome Indefinido")
            table.insert(formattedActions, {
                id = tostring(action.id),
                name = action.name,
                radio = action.radio,
                memberLimit = action.memberLimit,
                status = frontendStatus,
                createdAt = action.created_at or os.date('%Y-%m-%d %H:%M:%S'),
                createdBy = {
                    id = creatorId,
                    name = creatorName,
                    rank = GetUserRank(creatorIdNum)
                },
                candidates = candidates,
                escalated = escalated
            })
        end

        Cache.actions = formattedActions
        Cache.lastUpdate.actions = currentTime

        if callback then callback(formattedActions) end
    end)
end

function NotifyAllPlayersActionUpdate()
    local currentTime = GetGameTimer()

    if Cache.actions and Cache.lastUpdate.actions > 0 and (currentTime - Cache.lastUpdate.actions < CACHE_DURATION) then
        for Source, _ in ipairs(Cache.players) do
            TriggerClientEvent('police:syncActions', Source, Cache.actions)
            Wait(50)
        end
    else
        loadAndCacheActions(currentTime, function(formattedActions)
            for Source, _ in ipairs(Cache.players) do
                TriggerClientEvent('police:syncActions', Source, formattedActions)
                Wait(50)
            end
        end)
    end
end

AddEventHandler('Connect', function(source)
    local user_id = vRP.getUserId(source)
    if user_id and HasPermission(source) then
        local hasAction = vRP.HasAction(user_id)
        TriggerClientEvent("service:actionModeStatus", source, hasAction)
        Cache.players[source] = user_id
    end
end)

AddEventHandler('Disconnect', function(Passport,source)
    if Cache.players[source] then
        Cache.players[source] = nil
    end
end)

-- Remonta a Cache em caso de reinicialização
Citizen.CreateThread(function()
    local Player = GetPlayers()
    for _, player in ipairs(Player) do
        local user_id = vRP.getUserId(player)
        if user_id and HasPermission(player) then
            Cache.players[player] = user_id
            local hasAction = vRP.HasAction(user_id)
            TriggerClientEvent("service:actionModeStatus", player, hasAction)
        end
    end
end)

RegisterNetEvent('police:requestData')
AddEventHandler('police:requestData', function()
    local source = source

    local user_id = vRP.getUserId(source)

    local userData = nil

    if user_id then
        GetUserInfo(user_id, function(userInfo)
            if userInfo then
                userData = {
                    id = tostring(userInfo.id),
                    name = userInfo.name,
                    rank = userInfo.rank or "Oficial"
                }
            else
                userData = {
                    id = tostring(source),
                    name = "Policial #" .. source,
                    rank = "Oficial"
                }

                TriggerClientEvent("Notify", source, "dps",
                    "Dados temporários carregados. Contate um administrador se persistir.", 5000)
            end

            TriggerClientEvent('police:syncCurrentUser', source, userData)

            local hasAction = vRP.HasAction(user_id)
            TriggerClientEvent("service:actionModeStatus", source, hasAction)

            SyncActionsForPlayer(source)
        end)
    else
        userData = {
            id = tostring(source),
            name = "Policial #" .. source,
            rank = "Oficial"
        }

        TriggerClientEvent("Notify", source, "dps", "Dados temporários carregados. Contate um administrador se persistir.", 5000)
        TriggerClientEvent('police:syncCurrentUser', source, userData)
        SyncActionsForPlayer(source)
    end
end)

lib.callback.register('police:checkPermission', function(source, data)
    return HasPermission(source)
end)

lib.callback.register('police:createAction', function(source, data)
    if not HasCreateActionPermission(source) then
        TriggerClientEvent("Notify", source, "dps", "Você não tem permissão para criar ações!", 5000)
        return false
    end

    local user_id = vRP.getUserId(source)
    if not user_id then return false end

    if Config.ActionTypes then
        local validType = false
        for _, sizeCategory in pairs(Config.ActionTypes) do
            for _, actionType in ipairs(sizeCategory) do
                if data.name == actionType then
                    validType = true
                    break
                end
            end
            if validType then break end
        end
        if not validType then
            TriggerClientEvent("Notify", source, "dps", "Tipo de ação inválido!", 5000)
            return false
        end
    end

    Database.CreateAction(data, user_id, function(insertId)
        if insertId then
            Cache.actions = {}
            Cache.lastUpdate.actions = 0
            
            local currentTime = GetGameTimer()
            loadAndCacheActions(currentTime, function(formattedActions)
                Cache.actions = formattedActions
                Cache.lastUpdate.actions = currentTime
                
                for Source, _ in pairs(Cache.players) do
                    TriggerClientEvent('police:syncActions', Source, formattedActions)
                    Wait(10)
                end
            end)
            
            TriggerClientEvent("Notify", source, "dps", "Ação criada com sucesso!", 5000)

            local identity = vRP.Identity(user_id)
            if identity then
                local coords = vRP.GetEntityCoords(source)
                local fields = {
                    {
                        name = "Criador",
                        value = "```" .. identity.name .. " " .. identity.name2 .. " #" .. user_id .. "```",
                        inline = true
                    },
                    {
                        name = "Nome da Ação",
                        value = "```" .. data.name .. "```",
                        inline = true
                    },
                    {
                        name = "Rádio",
                        value = "```" .. (data.radio or "N/A") .. "```",
                        inline = true
                    },
                    {
                        name = "Limite de Membros",
                        value = "```" .. (data.memberLimit or "N/A") .. "```",
                        inline = true
                    },
                    {
                        name = "Localização",
                        value = string.format("```%.2f, %.2f, %.2f```", coords.x, coords.y, coords.z),
                        inline = true
                    },
                    {
                        name = "Data/Hora",
                        value = "```" .. os.date("%d/%m/%Y às %H:%M:%S") .. "```",
                        inline = true
                    }
                }

                SendDiscordLog("actionCreated", "🎮 Logs - Action Menu", "```prolog\nNova Ação Criada```", 65280, fields)
            end


            for Source, _ in ipairs(Cache.players) do
                TriggerClientEvent("Notify", Source, "dps", "Nova ação disponível: " .. data.name, 5000)
                Wait(50)
            end
        else
            TriggerClientEvent("Notify", source, "dps", "Erro ao criar ação!", 5000)
        end
    end)

    return true
end)

lib.callback.register('police:applyToAction', function(source, data)
    if not HasPermission(source) then
        TriggerClientEvent("Notify", source, "dps", "Você não tem permissão para isso!", 5000)
        return false
    end

    local user_id = vRP.getUserId(source)
    if not user_id then return false end


    Database.ApplyToAction(data.actionId, user_id, function()
        Cache.actions = {}
        Cache.lastUpdate.actions = 0
        NotifyAllPlayersActionUpdate()
        TriggerClientEvent("Notify", source, "dps", "Candidatura enviada com sucesso!", 5000)
    end)

    return true
end)

lib.callback.register('police:escalateUser', function(source, data)
    if not HasPermission(source) then
        TriggerClientEvent("Notify", source, "dps", "Você não tem permissão para isso!", 5000)
        return false
    end

    local user_id = vRP.getUserId(source)
    if not user_id then return false end

    local p = promise.new()
    Database.GetActionById(data.actionId, function(actionData)
        if not actionData then
            TriggerClientEvent("Notify", source, "dps", "Ação não encontrada!", 5000)
            p:resolve(false)
            return
        end
        local creatorId = tonumber(actionData.createdById)
        local isCreator = (user_id == creatorId)
        if not isCreator and not HasManageAnyActionPermission(source) then
            TriggerClientEvent("Notify", source, "dps", "Apenas o criador ou Alto comando/GOT podem escalar.", 5000)
            p:resolve(false)
            return
        end
        Database.UpdateMemberStatus(data.actionId, data.userId, 'escalated', function()
            Cache.actions = {}
            Cache.lastUpdate.actions = 0
            NotifyAllPlayersActionUpdate()
            TriggerClientEvent("Notify", source, "dps", "Usuário escalado com sucesso!", 5000)

            local target = vRP.getUserSource(tonumber(data.userId))
            if target then
                TriggerClientEvent("Notify", target, "dps", "Você foi escalado para uma ação!", 5000)
            end
        end)
        p:resolve(true)
    end)
    return Citizen.Await(p)
end)

lib.callback.register('police:removeUser', function(source, data)
    if not HasPermission(source) then
        TriggerClientEvent("Notify", source, "dps", "Você não tem permissão para isso!", 5000)
        return false
    end

    local user_id = vRP.getUserId(source)
    if not user_id then return false end

    local p = promise.new()
    Database.GetActionById(data.actionId, function(actionData)
        if not actionData then
            TriggerClientEvent("Notify", source, "dps", "Ação não encontrada!", 5000)
            p:resolve(false)
            return
        end
        local creatorId = tonumber(actionData.createdById)
        local isCreator = (user_id == creatorId)
        if not isCreator and not HasManageAnyActionPermission(source) then
            TriggerClientEvent("Notify", source, "dps", "Apenas o criador ou Alto comando/GOT podem remover.", 5000)
            p:resolve(false)
            return
        end
        Database.RemoveMember(data.actionId, data.userId, function()
            Cache.actions = {}
            Cache.lastUpdate.actions = 0
            NotifyAllPlayersActionUpdate()
            TriggerClientEvent("Notify", source, "dps", "Oficial removido da ação!", 5000)

            local target = vRP.getUserSource(tonumber(data.userId))
            if target then
                TriggerClientEvent("Notify", target, "dps", "Você foi removido de uma ação!", 5000)
            end
        end)
        p:resolve(true)
    end)
    return Citizen.Await(p)
end)

lib.callback.register('police:updateActionStatus', function(source, data)
    if not HasPermission(source) then
        TriggerClientEvent("Notify", source, "dps", "Você não tem permissão para isso!", 5000)
        return false
    end

    local user_id = vRP.getUserId(source)
    if not user_id then return false end

    local function doUpdate()
        Database.UpdateActionStatus(data.actionId, data.status, data.result, function()
        Cache.actions = {}
        Cache.lastUpdate.actions = 0
        Cache.userStats = {}
        Cache.lastUpdate.userStats = 0
        Cache.globalStats = nil
        Cache.lastUpdate.globalStats = 0
        Cache.actionStats = {}
        Cache.lastUpdate.actionStats = 0
        
        local currentTime = GetGameTimer()
        loadAndCacheActions(currentTime, function(formattedActions)
            Cache.actions = formattedActions
            Cache.lastUpdate.actions = currentTime
            
            for Source, _ in pairs(Cache.players) do
                TriggerClientEvent('police:syncActions', Source, formattedActions)
                Wait(10)
            end
        end)

        local statusText = "atualizada"
        if data.status == "active" then
            statusText = "iniciada"

            Database.GetActionById(data.actionId, function(actionData)
                if actionData and actionData.radio then
                    local function connectToRadio(userId, playerSource, userType)
                        if playerSource then
                            TriggerClientEvent('police:connectToRadio', playerSource, actionData.radio)
                            TriggerClientEvent("sounds:Private", playerSource, "crime", 0.5)

                            TriggerClientEvent("Notify", playerSource, "dpf", "Conectado automaticamente na rádio " .. actionData.radio .. " da ação!", 5000)
                        else
                        end
                    end

                    local usersConnected = {}

                    local creatorId = tonumber(actionData.createdById)
                    local creatorSource = vRP.getUserSource(creatorId)
                    if creatorSource then
                        connectToRadio(creatorId, creatorSource, "CRIADOR")
                        usersConnected[creatorId] = true

                        if not vRP.HasAction(creatorId) then
                            vRP._SetAction(creatorId, true)
                            TriggerClientEvent("service:actionModeStatus", creatorSource, true)
                        end
                    end

                    Database.GetEscalatedMembers(data.actionId, function(escalatedMembers)
                        for _, memberId in ipairs(escalatedMembers) do
                            if not usersConnected[memberId] then
                                local memberSource = vRP.getUserSource(memberId)
                                connectToRadio(memberId, memberSource, "MEMBRO")
                                usersConnected[memberId] = true
                            end

                            if not vRP.HasAction(memberId) then
                                vRP._SetAction(memberId, true)
                                local memberSource = vRP.getUserSource(memberId)
                                if memberSource then
                                    TriggerClientEvent("service:actionModeStatus", memberSource, true)
                                end
                            end
                        end

                        BroadcastNotificationToAllPlayers("dps", "QTI para a ação " .. actionData.name, 10000)
                    end)
                else
                    local creatorId = tonumber(actionData.createdById)
                    if not vRP.HasAction(creatorId) then
                        vRP._SetAction(creatorId, true)
                        local creatorSource = vRP.getUserSource(creatorId)
                        if creatorSource then
                            TriggerClientEvent("service:actionModeStatus", creatorSource, true)
                        end
                    end

                    Database.GetEscalatedMembers(data.actionId, function(escalatedMembers)
                        for _, memberId in ipairs(escalatedMembers) do
                            if not vRP.HasAction(memberId) then
                                vRP._SetAction(memberId, true)
                                local memberSource = vRP.getUserSource(memberId)
                                if memberSource then
                                    TriggerClientEvent("service:actionModeStatus", memberSource, true)
                                end
                            end
                        end

                        BroadcastNotificationToAllPlayers("dps", "QTI para a ação " .. actionData.name, 5000)
                    end)
                end
            end)
        elseif data.status == "completed" then
            statusText = "finalizada"

            Database.GetActionById(data.actionId, function(actionData)
                if actionData then
                    local finalizerId = vRP.getUserId(source)
                    local finalizerIdentity = vRP.Identity(finalizerId)
                    local creatorId = tonumber(actionData.createdById)
                    local creatorIdentity = vRP.Identity(creatorId)

                    local webhookType = data.result == "victory" and "victory" or "defeat"
                    local resultText = data.result == "victory" and "Vitória" or "Derrota"
                    local color = data.result == "victory" and 65280 or
                        16711680

                    GetAllActionParticipants(data.actionId, function(participants)
                        local participantsText = ""
                        if #participants > 0 then
                            local participantLines = {}
                            for _, participant in ipairs(participants) do
                                local responsibilityText = ""
                                if participant.responsibility == "P1" then
                                    responsibilityText = " (Resp P1)"
                                elseif participant.responsibility == "P2" then
                                    responsibilityText = " (Resp P2)"
                                elseif participant.responsibility == "C" then
                                    responsibilityText = " (Comandante Ação)"
                                elseif participant.responsibility == "Criador" then
                                    responsibilityText = " (Criador)"
                                end
                                table.insert(participantLines, "#" .. participant.id .. responsibilityText)
                            end
                            participantsText = table.concat(participantLines, "\n")
                        else
                            participantsText = "Nenhum participante encontrado"
                        end

                        local fields = {
                            {
                                name = "Nome da Ação",
                                value = "```" .. actionData.name .. "```",
                                inline = true
                            },
                            {
                                name = "Criador",
                                value = "```" ..
                                    (creatorIdentity and (creatorIdentity.name .. " " .. creatorIdentity.name2) or "N/A") ..
                                    " #" .. creatorId .. "```",
                                inline = true
                            },
                            {
                                name = "Finalizado por",
                                value = "```" ..
                                    (finalizerIdentity and (finalizerIdentity.name .. " " .. finalizerIdentity.name2) or "N/A") ..
                                    " #" .. finalizerId .. "```",
                                inline = true
                            },
                            {
                                name = "Participantes",
                                value = "```" .. participantsText .. "```",
                                inline = false
                            },
                            {
                                name = "Rádio",
                                value = "```" .. (actionData.radio or "N/A") .. "```",
                                inline = true
                            },
                            {
                                name = "Data/Hora",
                                value = "```" .. os.date("%d/%m/%Y às %H:%M:%S") .. "```",
                                inline = true
                            }
                        }

                        SendDiscordLog(webhookType, "🎮 Logs - Action Menu", "```prolog\nAção " .. resultText .. "```",
                            color, fields)
                    end)

                    local creatorId = tonumber(actionData.createdById)
                    vRP._SetAction(creatorId, false)

                    local creatorSource = vRP.getUserSource(creatorId)
                    if creatorSource then
                        TriggerClientEvent("service:actionModeStatus", creatorSource, false)
                    end

                    Database.GetEscalatedMembers(data.actionId, function(escalatedMembers)
                        for _, memberId in ipairs(escalatedMembers) do
                            vRP._SetAction(memberId, false)

                            local memberSource = vRP.getUserSource(memberId)
                            if memberSource then
                                TriggerClientEvent("service:actionModeStatus", memberSource, false)
                            end
                        end
                    end)
                end
            end)
        elseif data.status == "cancelled" then
            statusText = "cancelada"

            Database.GetActionById(data.actionId, function(actionData)
                if actionData then
                    local cancellerId = vRP.getUserId(source)
                    local cancellerIdentity = vRP.Identity(cancellerId)
                    local creatorId = tonumber(actionData.createdById)
                    local creatorIdentity = vRP.Identity(creatorId)

                    GetAllActionParticipants(data.actionId, function(participants)
                        local participantsText = ""
                        if #participants > 0 then
                            local participantLines = {}
                            for _, participant in ipairs(participants) do
                                local responsibilityText = ""
                                if participant.responsibility == "P1" then
                                    responsibilityText = " (Resp P1)"
                                elseif participant.responsibility == "P2" then
                                    responsibilityText = " (Resp P2)"
                                elseif participant.responsibility == "C" then
                                    responsibilityText = " (Comandante Ação)"
                                elseif participant.responsibility == "Criador" then
                                    responsibilityText = " (Criador)"
                                end
                                table.insert(participantLines, "#" .. participant.id .. responsibilityText)
                            end
                            participantsText = table.concat(participantLines, "\n")
                        else
                            participantsText = "Nenhum participante encontrado"
                        end

                        local fields = {
                            {
                                name = "Nome da Ação",
                                value = "```" .. actionData.name .. "```",
                                inline = true
                            },
                            {
                                name = "Criador",
                                value = "```" ..
                                    (creatorIdentity and (creatorIdentity.name .. " " .. creatorIdentity.name2) or "N/A") ..
                                    " #" .. creatorId .. "```",
                                inline = true
                            },
                            {
                                name = "Cancelado por",
                                value = "```" ..
                                    (cancellerIdentity and (cancellerIdentity.name .. " " .. cancellerIdentity.name2) or "N/A") ..
                                    " #" .. cancellerId .. "```",
                                inline = true
                            },
                            {
                                name = "Participantes",
                                value = "```" .. participantsText .. "```",
                                inline = false
                            },
                            {
                                name = "Rádio",
                                value = "```" .. (actionData.radio or "N/A") .. "```",
                                inline = true
                            },
                            {
                                name = "Data/Hora",
                                value = "```" .. os.date("%d/%m/%Y às %H:%M:%S") .. "```",
                                inline = true
                            }
                        }

                        SendDiscordLog("cancelled", "🎮 Logs - Action Menu", "```prolog\nAção Cancelada```",
                            16753920, fields)
                    end)
                    vRP._SetAction(creatorId, false)
                    local creatorSource = vRP.getUserSource(creatorId)
                    if creatorSource then
                        TriggerClientEvent("service:actionModeStatus", creatorSource, false)
                    end

                    Database.GetEscalatedMembers(data.actionId, function(escalatedMembers)
                        for _, memberId in ipairs(escalatedMembers) do
                            vRP._SetAction(memberId, false)
                            local memberSource = vRP.getUserSource(memberId)
                            if memberSource then
                                TriggerClientEvent("service:actionModeStatus", memberSource, false)
                            end
                        end
                    end)
                end
            end)
        end

        TriggerClientEvent("Notify", source, "dps", "Ação " .. statusText .. " com sucesso!", 5000)
    end)
    end

    if data.status == "active" or data.status == "completed" or data.status == "cancelled" then
        Database.GetActionById(data.actionId, function(actionData)
            if not actionData then
                TriggerClientEvent("Notify", source, "dps", "Ação não encontrada!", 5000)
                return
            end
            local creatorId = tonumber(actionData.createdById)
            local isCreator = (user_id == creatorId)
            local hasFinalize = HasFinalizePermission(source)
            local hasManage = HasManageAnyActionPermission(source)
            if data.status == "active" then
                if not isCreator and not hasManage then
                    TriggerClientEvent("Notify", source, "dps", "Apenas o criador ou Alto comando/GOT podem iniciar a ação!", 5000)
                    return
                end
            elseif data.status == "cancelled" then
                if not isCreator and not hasFinalize and not hasManage then
                    TriggerClientEvent("Notify", source, "dps", "Apenas o criador da ação ou oficiais autorizados podem cancelar!", 5000)
                    return
                end
            elseif data.status == "completed" then
                if not isCreator and not hasFinalize and not hasManage then
                    TriggerClientEvent("Notify", source, "dps", "Apenas o criador da ação ou oficiais autorizados podem finalizar!", 5000)
                    return
                end
            end
            doUpdate()
        end)
    else
        doUpdate()
    end

    return true
end)

RegisterCommand('escalacao', function(source)
    if HasPermission(source) then
        SyncActionsForPlayer(source)
    else
        local ped = GetPlayerPed(source)
        if ped and GetEntityHealth(ped) <= 100 then
            TriggerClientEvent("Notify", source, "dps", "Você precisa estar vivo para usar este comando!", 5000)
        else
            TriggerClientEvent("Notify", source, "dps", "Você não tem permissão para usar este comando!", 5000)
        end
    end
end, false)

CreateThread(function()
    Wait(2000)
    while true do
        Wait(30000)
        NotifyAllPlayersActionUpdate()

        local currentTime = GetGameTimer()
        if currentTime - Cache.lastUpdate.actions >= CACHE_DURATION then
            Cache.actions = {}
            Cache.lastUpdate.actions = 0
        end
        if currentTime - Cache.lastUpdate.robberyActions >= CACHE_DURATION then
            Cache.robberyActions = {}
            Cache.lastUpdate.robberyActions = 0
        end
        if currentTime - Cache.lastUpdate.userIdentities >= CACHE_DURATION then
            Cache.userIdentities = {}
            Cache.lastUpdate.userIdentities = 0
        end
        if currentTime - Cache.lastUpdate.userStats >= CACHE_DURATION then
            Cache.userStats = {}
            Cache.lastUpdate.userStats = 0
        end
        if currentTime - (Cache.lastUpdate.globalStats or 0) >= CACHE_DURATION then
            Cache.globalStats = nil
            Cache.lastUpdate.globalStats = 0
        end
        if currentTime - (Cache.lastUpdate.actionStats or 0) >= CACHE_DURATION then
            Cache.actionStats = {}
            Cache.lastUpdate.actionStats = 0
        end
    end
end)

-- Thread para verificar e fechar ações expiradas a cada 10 minutos
CreateThread(function()
    Wait(5000) -- Espera inicial de 5 segundos
    while true do
        Wait(600000) -- 10 minutos (600000ms)
        CheckAndCloseExpiredActions()
    end
end)



lib.callback.register('testCallback', function(source, data)
    return true
end)

lib.callback.register('checkAdminPermission', function(source, data)
    if not source then return false end
    if not HasAdminPermission then return false end

    local result = HasAdminPermission(source)
    return result == true
end)

lib.callback.register('police:getUserStats', function(source, data)
    local userId = tonumber(data and data.userId)
    if not userId then return { ok = false } end

    local now = GetGameTimer()
    local requesterId = vRP.getUserId(source) or tostring(source)
    local lastTime = SearchCooldown.last[requesterId] or 0
    if (now - lastTime) < SearchCooldown.duration then
        local remaining = SearchCooldown.duration - (now - lastTime)
        return { ok = false, message = "Aguarde um pouco para fazer outra pesquisa", waitMs = remaining }
    end
    SearchCooldown.last[requesterId] = now
    local key = tostring(userId)
    if Cache.userStats[key] and (now - (Cache.lastUpdate.userStats or 0) < CACHE_DURATION) then
        return { ok = true, stats = Cache.userStats[key] }
    end

    local done = promise.new()
    Database.GetUserStats(userId, function(stats)
        Cache.userStats[key] = stats
        Cache.lastUpdate.userStats = now
        done:resolve(stats)
    end)
    local stats = Citizen.Await(done)
    return { ok = true, stats = stats }
end)

lib.callback.register('police:getGlobalStats', function(source, data)
    local now = GetGameTimer()
    if Cache.globalStats and (now - (Cache.lastUpdate.globalStats or 0) < CACHE_DURATION) then
        return { ok = true, stats = Cache.globalStats }
    end

    local done = promise.new()
    Database.GetGlobalStats(function(stats)
        Cache.globalStats = stats
        Cache.lastUpdate.globalStats = now
        done:resolve(stats)
    end)
    local stats = Citizen.Await(done)
    return { ok = true, stats = stats }
end)

lib.callback.register('checkFinalizePermission', function(source, data)
    if not source then return false end
    if not HasFinalizePermission then return false end

    local result = HasFinalizePermission(source)
    return result == true
end)

lib.callback.register('checkManageAnyActionPermission', function(source, data)
    if not source then return false end
    if not HasManageAnyActionPermission then return false end

    local result = HasManageAnyActionPermission(source)
    return result == true
end)

lib.callback.register('checkGraficsPermission', function(source, data)
    if not source then return false end
    if not HasGraficsPermission then return false end

    local result = HasGraficsPermission(source)
    return result == true
end)

lib.callback.register('getActionTypes', function(source, data)
    if not Config.ActionTypes then
        return { ok = false, types = {} }
    end
    return { ok = true, types = Config.ActionTypes }
end)

lib.callback.register('police:notifyActionAvailable', function(source, data)
    if not HasPermission(source) then
        TriggerClientEvent("Notify", source, "dps", "Você não tem permissão para isso!", 5000)
        return false
    end

    local user_id = vRP.getUserId(source)
    if not user_id then return false end

    Database.GetActionById(data.actionId, function(actionData)
        if actionData then
            local creatorId = tonumber(actionData.createdById)
            local isCreator = (user_id == creatorId)

            if not isCreator and not HasManageAnyActionPermission(source) then
                TriggerClientEvent("Notify", source, "dps", "Apenas o criador da ação ou Alto comando/GOT podem notificar!", 5000)
                return false
            end

            for Source, _ in ipairs(Cache.players) do
                TriggerClientEvent("Notify", Source, "dps", "Nova ação disponível: " .. actionData.name, 8000)
                Wait(50)
            end

            TriggerClientEvent("Notify", source, "dps", "Notificação enviada para todos os policiais!", 5000)
        else
            TriggerClientEvent("Notify", source, "dps", "Ação não encontrada!", 5000)
        end
    end)

    return true
end)

lib.callback.register('police:finalizeRobbery', function(source, data)
    if not HasPermission(source) then
        TriggerClientEvent("Notify", source, "dps", "Você não tem permissão para isso!", 5000)
        return false
    end

    local robberyId = data.robberyId
    if not robberyId then
        TriggerClientEvent("Notify", source, "dps", "ID do roubo inválido!", 5000)
        return false
    end

    if Cache.robberyActions[robberyId] then
        Cache.robberyActions[robberyId] = nil
        Cache.lastUpdate.robberyActions = GetGameTimer()

        NotifyAllPlayersRobberyUpdate()
        
        TriggerClientEvent("Notify", source, "dps", "Roubo finalizado com sucesso!", 5000)
        return true
    else
        TriggerClientEvent("Notify", source, "dps", "Roubo não encontrado!", 5000)
        return false
    end
end)

function CreateRobberyAction(robberyData)
    
    local currentTime = GetGameTimer()
    local robberyAction = {
        id = "robbery_" .. robberyData.robberyId,
        name = "Roubo: " .. robberyData.name,
        type = "robbery",
        status = "active",
        robberyId = robberyData.robberyId,
        startTime = robberyData.startTime,
        robberyType = robberyData.type,
        createdAt = os.date('%Y-%m-%d %H:%M:%S')
    }
    
    Cache.robberyActions[robberyAction.id] = robberyAction
    Cache.lastUpdate.robberyActions = currentTime
    

    NotifyAllPlayersRobberyUpdate()

end

function CompleteRobberyAction(robberyId, result)
    local actionId = "robbery_" .. robberyId
    if Cache.robberyActions[actionId] then
        Cache.robberyActions[actionId].status = "completed"
        Cache.robberyActions[actionId].result = result
        Cache.lastUpdate.robberyActions = GetGameTimer()

        NotifyAllPlayersRobberyUpdate()


        SetTimeout(300000, function()
            Cache.robberyActions[actionId] = nil
        end)
    end
end

function NotifyAllPlayersRobberyUpdate()
    local currentTime = GetGameTimer()
    
    if Cache.robberyActions and Cache.lastUpdate.robberyActions > 0 and (currentTime - Cache.lastUpdate.robberyActions < CACHE_DURATION) then

        local robberyActionsArray = {}
        for _, action in pairs(Cache.robberyActions) do
            table.insert(robberyActionsArray, action)
        end
        
        local notifiedCount = 0
        for Source, _ in ipairs(Cache.players) do
            TriggerClientEvent('police:syncRobberyActions', Source, robberyActionsArray)
            notifiedCount = notifiedCount + 1
            Wait(50)
        end
    end
end

RegisterNetEvent('robberys:createActionMenuAction')
AddEventHandler('robberys:createActionMenuAction', function(robberyData)
    CreateRobberyAction(robberyData)
end)

RegisterNetEvent('robberys:completeActionMenuAction')
AddEventHandler('robberys:completeActionMenuAction', function(data)
    CompleteRobberyAction(data.robberyId, data.result)
end)

lib.callback.register('police:updateMemberResponsibility', function(source, data)
    if not HasPermission(source) then
        TriggerClientEvent("Notify", source, "dps", "Você não tem permissão para isso!", 5000)
        return false
    end

    local user_id = vRP.getUserId(source)
    if not user_id then return false end

    if not data or not data.actionId or not data.userId or not data.responsibility then
        TriggerClientEvent("Notify", source, "dps", "Dados inválidos!", 5000)
        return false
    end

    local validResponsibilities = {"P1", "P2", "C"}
    local isValidResponsibility = false
    for _, validResp in ipairs(validResponsibilities) do
        if data.responsibility == validResp then
            isValidResponsibility = true
            break
        end
    end

    if not isValidResponsibility then
        TriggerClientEvent("Notify", source, "dps", "Responsabilidade inválida!", 5000)
        return false
    end

    local p = promise.new()
    Database.GetActionById(data.actionId, function(actionData)
        if not actionData then
            TriggerClientEvent("Notify", source, "dps", "Ação não encontrada!", 5000)
            p:resolve(false)
            return
        end
        local creatorId = tonumber(actionData.createdById)
        local isCreator = (user_id == creatorId)
        if not isCreator and not HasManageAnyActionPermission(source) then
            TriggerClientEvent("Notify", source, "dps", "Apenas o criador ou Alto comando/GOT podem designar responsabilidade.", 5000)
            p:resolve(false)
            return
        end
        Database.UpdateMemberResponsibility(data.actionId, data.userId, data.responsibility, function(result)
            Cache.actions = {}
            Cache.lastUpdate.actions = 0
            NotifyAllPlayersActionUpdate()
            
            local responsibilityText = ""
            if data.responsibility == "P1" then
                responsibilityText = "Resp P1"
            elseif data.responsibility == "P2" then
                responsibilityText = "Resp P2"
            elseif data.responsibility == "C" then
                responsibilityText = "Comandante Ação"
            end
            
            TriggerClientEvent("Notify", source, "dps", "Responsabilidade " .. responsibilityText .. " designada!", 5000)
            
            local target = vRP.getUserSource(tonumber(data.userId))
            if target then
                TriggerClientEvent("Notify", target, "dpf", "Você foi designado como " .. responsibilityText .. "!", 5000)
            end
        end)
        p:resolve(true)
    end)
    return Citizen.Await(p)
end)

lib.callback.register('police:getActionStats', function(source, data)
    if not HasPermission(source) then
        TriggerClientEvent("Notify", source, "dps", "Você não tem permissão para isso!", 5000)
        return { ok = false, message = "Sem permissão" }
    end

    local requester = source
    local currentTime = GetGameTimer()
    local lastSearch = SearchCooldown.last[requester] or 0

    if currentTime - lastSearch < SearchCooldown.duration then
        local remaining = math.ceil((SearchCooldown.duration - (currentTime - lastSearch)) / 1000)
        return { 
            ok = false, 
            message = "Aguarde " .. remaining .. " segundos para fazer outra pesquisa" 
        }
    end

    SearchCooldown.last[requester] = currentTime

    if not data or not data.actionName or data.actionName == "" then
        return { ok = false, message = "Nome da ação inválido" }
    end

    local actionName = data.actionName
    local p = promise.new()

    if Cache.actionStats[actionName] and Cache.actionStats[actionName].data then
        p:resolve({ ok = true, stats = Cache.actionStats[actionName].data })
    else
        Database.GetActionStats(actionName, function(stats)
            Cache.actionStats[actionName] = {
                data = stats,
                timestamp = GetGameTimer()
            }
            Cache.lastUpdate.actionStats = GetGameTimer()
            p:resolve({ ok = true, stats = stats })
        end)
    end

    return Citizen.Await(p)
end)

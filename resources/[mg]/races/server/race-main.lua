local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

local playerIdentityCache = {}
local illegalRacesTracking = {}
local raceTimerThreadRunning = false
local raceCooldowns = {}
local raceFinishCounters = {}

local function SendRaceLog(webhook, description, color)
    exports["vrp"]:Embed(webhook, description, color)
end
-- ============================================
-- CACHE DE JOGADORES COM TABLET
-- ============================================

local PlayersWithTablet = {
    list = {},             
    lastUpdate = 0,
    updateInterval = Config.TabletCache.updateInterval or 30000
}

CreateThread(function()
    while true do
        Wait(60000) 
        local currentTime = GetGameTimer()
        for raceId, endTime in pairs(raceCooldowns) do
            if currentTime >= endTime then
                raceCooldowns[raceId] = nil
            end
        end
    end
end)

local policeCache = {
    data = {},
    lastUpdate = 0,
    updateInterval = Config.Police.updateCooldown
}

local function getOnDutyPolice()
    local currentTime = GetGameTimer()

    if currentTime - policeCache.lastUpdate < policeCache.updateInterval then
        return policeCache.data
    end

    local Service = vRP.NumPermission("Police")
    policeCache.data = Service or {}
    policeCache.lastUpdate = currentTime

    local count = 0
    for _ in pairs(policeCache.data) do count = count + 1 end
    
    return policeCache.data
end

local function getOnDutyPoliceCount()
    local policeService = getOnDutyPolice()
    local count = 0
    for _ in pairs(policeService) do
        count = count + 1
    end
    return count
end

local function hasEnoughPoliceOfficers()
    local policeCount = getOnDutyPoliceCount()
    return policeCount >= Config.MinPoliceOfficers
end 
local POLICE_UPDATE_COOLDOWN = Config.Police.updateCooldown 

local function NotificarTodos(source, eventName, cooldownTime, ...)
    if not source then
        TriggerClientEvent(eventName, -1, ...)
        return true
    end
    
    local hasCerberus = GetResourceState('cerberus') == 'started'
    if hasCerberus then
        local blocked = exports.cerberus:Cooldown(source, "notificar_" .. eventName, cooldownTime or 5, 3)
        
        if blocked then 
            return false
        end
    end
    
    TriggerClientEvent(eventName, -1, ...)
    return true
end

local function NotificarParticipantes(raceId, eventName, ...)
    local race = ActiveRaces.Get(raceId)
    if not race or not race.participants then return end
    
    for userId, participant in pairs(race.participants) do
        if participant.source and GetPlayerPing(participant.source) > 0 then
            TriggerClientEvent(eventName, participant.source, ...)
        end
    end
end

-- ============================================
-- FUNÇÕES DE CACHE DE TABLET
-- ============================================

local function UpdatePlayersWithTabletCache()
    if not Config.TabletCache.enabled then return end
    
    local currentTime = GetGameTimer()
    
    if (currentTime - PlayersWithTablet.lastUpdate) < PlayersWithTablet.updateInterval then
        return
    end
    
    PlayersWithTablet.list = {}
    
    local players = GetPlayers()
    
    for _, playerId in ipairs(players) do
        local playerSource = tonumber(playerId)
        if playerSource then
            local userId = vRP.getUserId(playerSource)
            if userId then  
                local hasTablet = vRP.getInventoryItemAmount(userId, "tabletcorrida")
                if type(hasTablet) == "table" then
                    hasTablet = hasTablet[1]
                end
                
                if (hasTablet or 0) > 0 then
                    PlayersWithTablet.list[playerSource] = userId
                end
            end
        end
    end
    
    PlayersWithTablet.lastUpdate = currentTime
end

local function InvalidateTabletCache()
    PlayersWithTablet.lastUpdate = 0
end

local function AddPlayerToTabletCache(source)
    if not Config.TabletCache.enabled then return end
    
    local userId = vRP.getUserId(source)
    if userId then
        local hasTablet = vRP.getInventoryItemAmount(userId, "tabletcorrida")
        if type(hasTablet) == "table" then
            hasTablet = hasTablet[1]
        end
        
        if (hasTablet or 0) > 0 then
            PlayersWithTablet.list[source] = userId
        end
    end
end

local function RemovePlayerFromTabletCache(source)
    if PlayersWithTablet.list[source] then
        PlayersWithTablet.list[source] = nil
    end
end

local function NotifyPlayersWithTabletEvent(eventName, ...)
    if not Config.TabletCache.enabled then
        TriggerClientEvent(eventName, -1, ...)
        return
    end

    UpdatePlayersWithTabletCache()

    for playerSource, userId in pairs(PlayersWithTablet.list) do
        if GetPlayerPing(playerSource) > 0 then
            TriggerClientEvent(eventName, playerSource, ...)
        end
    end
end

CreateThread(function()
    while true do
        Wait(PlayersWithTablet.updateInterval)
        if Config.TabletCache.enabled then
            UpdatePlayersWithTabletCache()
        end
    end
end)

AddEventHandler("races:invalidateTabletCache", function()
    InvalidateTabletCache()
end)

local function NotifyPlayersWithTablet(raceId, race)
    local startPos = race.startPosition
    if not startPos and race.startPositions and #race.startPositions > 0 then
        startPos = race.startPositions[1]
    end
    
    if not startPos then return end
    
    local players = GetPlayers()
    for _, playerId in ipairs(players) do
        local playerSource = tonumber(playerId)
        if playerSource then
            local playerUserId = vRP.getUserId(playerSource)
            if playerUserId then
                local hasTablet = vRP.getInventoryItemAmount(playerUserId, "tabletcorrida")
                if type(hasTablet) == "table" then
                    hasTablet = hasTablet[1]
                end
                
                if (hasTablet or 0) > 0 then
                    TriggerClientEvent('races:raceStartedNotification', playerSource, {raceId = raceId, raceName = race.name or "Corrida", startPosition = startPos, waitingTime = Config.WaitingTime })
                end
            end
        end
    end
end

-- ============================================
-- UTILITY FUNCTIONS
-- ============================================

local function GetPlayerName(userId)
    local name = nil
    
    local success, identity = pcall(function() return vRP.getUserIdentity(userId) end)
    if success and identity and identity.name then
        name = identity.name
        playerIdentityCache[userId] = name
    elseif playerIdentityCache[userId] then
        name = playerIdentityCache[userId]
    else
        name = "Corredor " .. userId
    end
    
    return name
end

local function CalculateRacePositions(raceId)
    local raceData = ActiveRaces.Get(raceId)
    if not raceData then return {}, {}, {} end
    
    local participantsList = {}
    for userId, participant in pairs(raceData.participants) do
        if not participant.finished then
            table.insert(participantsList, {
                userId = userId,
                source = participant.source,
                name = GetPlayerName(userId),
                checkpoints = participant.checkpoints or 0,
                lap = participant.lap or 1,
                startTime = participant.startTime or 0,
                currentTime = participant.startTime and (GetGameTimer() - participant.startTime) or 0
            })
        end
    end
    
    table.sort(participantsList, function(a, b)
        if a.checkpoints ~= b.checkpoints then
            return a.checkpoints > b.checkpoints
        end
        return a.currentTime < b.currentTime
    end)

    local positions = {}
    local top3 = {}
    local top5 = {}
    
    for i, participant in ipairs(participantsList) do
        participant.position = i
        positions[participant.userId] = i
        
        if i <= 3 then
            table.insert(top3, {position = i, name = participant.name, checkpoints = participant.checkpoints, currentTime = participant.currentTime})
        end
        
        if i <= 5 then
            table.insert(top5, {
                position = i,
                name = participant.name,
                checkpoints = participant.checkpoints,
                currentTime = participant.currentTime
            })
        end
    end
    
    return positions, top3, top5
end

-- ============================================
-- LOAD ACTIVE RACES
-- ============================================

CreateThread(function()
    Wait(5000)
    
    RacesDatabase.GetActiveRaces(function(dbRaces)
        if dbRaces and #dbRaces > 0 then
            for _, dbRace in ipairs(dbRaces) do
                local race = RaceStructure.FromDatabase(dbRace)
                ActiveRaces.Create(race)
                NotifyPlayersWithTabletEvent('races:raceCreated', RaceStructure.ForClient(race))
            end
        end
    end)
end)

AddEventHandler('CharacterChosen', function(Passport, source)
    CreateThread(function()
        Wait(3000)
        
        AddPlayerToTabletCache(source)

        local activeRaces = ActiveRaces.GetAll()
        if activeRaces then
            for raceId, race in pairs(activeRaces) do
                TriggerClientEvent('races:raceCreated', source, RaceStructure.ForClient(race))
            end
        end
    end)
end)

-- ============================================
-- PLAYER DATA
-- ============================================

lib.callback.register('races:hasTabletItem', function(source)
    local user_id = vRP.getUserId(source)
    if not user_id then
        return false
    end
    
    local itemAmount = vRP.getInventoryItemAmount(user_id, "tabletcorrida")
    if type(itemAmount) == "table" then
        itemAmount = itemAmount[1]
    end
    
    return (itemAmount or 0) > 0
end)

lib.callback.register('races:getPlayerData', function(source)
    local userId = vRP.getUserId(source)
    if not userId then
        return {success = false, message = "Usuário não autenticado"}
    end
    
    local cacheKey = tostring(userId)
    local cached = Cache.Get("playerProfiles", cacheKey)
    if cached then
        cached.permissions = {
            canCreate = Config.VRP.permissions.create == nil or vRP.hasPermission(userId, Config.VRP.permissions.create),
            canManage = Config.VRP.permissions.manage == nil or vRP.hasPermission(userId, Config.VRP.permissions.manage),
            isAdmin = Config.VRP.permissions.admin and vRP.hasPermission(userId, Config.VRP.permissions.admin) or false
        }
        cached.raceCoins = vRP.GetRaceCoins(userId)
        return {success = true, data = cached}
    end
    
    local result = promise.new()
    RacesDatabase.GetPlayerProfile(userId, function(profile)
        if profile then
            profile.permissions = {
                canCreate = Config.VRP.permissions.create == nil or vRP.hasPermission(userId, Config.VRP.permissions.create),
                canManage = Config.VRP.permissions.manage == nil or vRP.hasPermission(userId, Config.VRP.permissions.manage),
                isAdmin = Config.VRP.permissions.admin and vRP.hasPermission(userId, Config.VRP.permissions.admin) or false
            }
            profile.raceCoins = vRP.GetRaceCoins(userId)
            Cache.Set("playerProfiles", cacheKey, profile)
            result:resolve({success = true, data = profile})
        else
            local playerName = GetPlayerName(userId)
            RacesDatabase.CreatePlayerProfile(userId, playerName, function()
                RacesDatabase.GetPlayerProfile(userId, function(newProfile)
                    if newProfile then
                        newProfile.permissions = {
                            canCreate = Config.VRP.permissions.create == nil or vRP.hasPermission(userId, Config.VRP.permissions.create),
                            canManage = Config.VRP.permissions.manage == nil or vRP.hasPermission(userId, Config.VRP.permissions.manage),
                            isAdmin = Config.VRP.permissions.admin and vRP.hasPermission(userId, Config.VRP.permissions.admin) or false
                        }
                        newProfile.raceCoins = vRP.GetRaceCoins(userId)
                        Cache.Set("playerProfiles", cacheKey, newProfile)
                        result:resolve({success = true, data = newProfile})
                    else
                        result:resolve({success = false, message = "Erro ao criar perfil"})
                    end
                end)
            end)
        end
    end)
    
    return Citizen.Await(result)
end)

lib.callback.register('races:updateProfile', function(source, data)
    local userId = vRP.getUserId(source)
    if not userId then
        return {success = false, message = "Usuário não autenticado"}
    end
    
    local result = promise.new()
    RacesDatabase.UpdatePlayerProfile(userId, data, function(success)
        if success then
            Cache.Invalidate("playerProfiles", tostring(userId))
            TriggerClientEvent('Notify', source, 'success', 'Perfil atualizado com sucesso!', 5000)
            result:resolve({success = true})
        else
            TriggerClientEvent('Notify', source, 'negado', 'Erro ao atualizar perfil', 5000)
            result:resolve({success = false, message = "Erro ao atualizar perfil"})
        end
    end)
    
    return Citizen.Await(result)
end)

-- ============================================
-- LOJA (SHOP)
-- ============================================

lib.callback.register('races:getShopVehicles', function(source)
    local list = Config.ShopVehicles or {}
    return { success = true, vehicles = list }
end)

lib.callback.register('races:buyShopVehicle', function(source, index)
    local userId = vRP.getUserId(source)
    if not userId then
        return { success = false, message = "Usuário não autenticado" }
    end
    local list = Config.ShopVehicles or {}
    local item = list[index]
    if not item or not item.spawn or not item.raceCoins then
        return { success = false, message = "Veículo inválido" }
    end
    local price = parseInt(item.raceCoins)
    if price <= 0 then
        return { success = false, message = "Preço inválido" }
    end
    local currentCoins = vRP.GetRaceCoins(userId)
    if currentCoins < price then
        return { success = false, message = "Race Coins insuficientes" }
    end
    if not vRP.PaymentRaceCoins(userId, price) then
        return { success = false, message = "Race Coins insuficientes" }
    end
    local plate = vRP.GeneratePlate()
    local spawn = item.spawn
    if item.permanent then
        vRP.Query("vehicles/addVehicles", { Passport = userId, vehicle = spawn, plate = plate, work = "false" })
    else
        local durationSeconds = parseInt(item.durationSeconds or 604800)
        local rentalExpiry = os.time() + durationSeconds
        vRP.Query("vehicles/addVehiclesRental", { Passport = userId, vehicle = spawn, plate = plate, work = "false", rental = rentalExpiry })
    end
    Cache.Invalidate("playerProfiles", tostring(userId))
    TriggerClientEvent("Notify", source, "sucess", "Veículo comprado com sucesso! Verifique sua garagem.", false, 5000)
    return { success = true, raceCoins = currentCoins - price }
end)

-- ============================================
-- ACTIVE RACES
-- ============================================

lib.callback.register('races:getActiveRaces', function(source)
    local userId = vRP.getUserId(source)
    if not userId then
        return {success = false, message = "Usuário não autenticado"}
    end
    
    local cached = Cache.Get("activeRaces", "all")
    if cached then
        return {success = true, races = cached}
    end
    
    local result = promise.new()
    RacesDatabase.GetActiveRaces(function(races)
        Cache.Set("activeRaces", "all", races)
        result:resolve({success = true, races = races})
    end)
    
    return Citizen.Await(result)
end)

-- ============================================
-- RACE CREATION & MANAGEMENT
-- ============================================

lib.callback.register('races:createRace', function(source, data)
    local userId = vRP.getUserId(source)
    if not userId then
        return {success = false, message = "Usuário não autenticado"}
    end

    if not data.name or not data.category then
        return {success = false, message = "Dados inválidos"}
    end

    local allCheckpoints = {}
    
    if data.startPosition then
        table.insert(allCheckpoints, {x = data.startPosition.x, y = data.startPosition.y, z = data.startPosition.z, index = 0})
    end

    if data.checkpoints and #data.checkpoints > 0 then
        for i, checkpoint in ipairs(data.checkpoints) do
            table.insert(allCheckpoints, {
                x = checkpoint.x,
                y = checkpoint.y,
                z = checkpoint.z,
                index = i
            })
        end
    end

    local raceData = {
        creator_id = userId,
        name = data.name,
        category = data.category,
        maxPlayers = data.maxPlayers or 8,
        laps = data.laps or 1,
        rewardAmount = data.rewardAmount or 5000,
        rewardType = data.rewardType or 'clean',
        checkpoints = allCheckpoints,
        startPosition = data.startPosition,
        startPositions = data.startPositions or {},
        timeLimit = data.timeLimit and tonumber(data.timeLimit) or nil
    }

    local result = promise.new()
    RacesDatabase.CreateRace(raceData, function(raceId)
        if raceId then
            Cache.Invalidate("activeRaces", "all")
            
            SendRaceLog("criacaorace",
                "**[CRIAÇÃO DE CORRIDA]**\n" ..
                "**Criador:** " .. userId .. " (" .. GetPlayerName(userId) .. ")\n" ..
                "**Nome da Corrida:** " .. data.name .. "\n" ..
                "**ID:** " .. raceId .. "\n" ..
                "**Categoria:** " .. data.category .. "\n" ..
                "**Máx. Jogadores:** " .. (data.maxPlayers or 8) .. "\n" ..
                "**Voltas:** " .. (data.laps or 1) .. "\n" ..
                "**Recompensa:** $" .. (data.rewardAmount or 5000) .. " (" .. (data.rewardType or 'clean') .. ")\n" ..
                "**Checkpoints:** " .. #allCheckpoints .. "\n" ..
                "**Posições de Largada:** " .. #(data.startPositions or {}) .. "\n" ..
                "**Tempo Limite:** " .. (data.timeLimit and (data.timeLimit .. "s") or "Sem limite") .. "\n" ..
                "**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0x3498db)
            
            TriggerClientEvent('Notify', source, 'success', 'Corrida criada com sucesso!', 5000)

            RacesDatabase.GetRaceById(raceId, function(dbRace)
                if dbRace then
                    local race = RaceStructure.FromDatabase(dbRace)
                    NotifyPlayersWithTabletEvent('races:raceCreated', RaceStructure.ForClient(race))
                end
            end)

            result:resolve({success = true, raceId = raceId})
        else
            TriggerClientEvent('Notify', source, 'negado', 'Erro ao criar corrida', 5000)
            result:resolve({success = false, message = "Erro ao criar corrida"})
        end
    end)

    return Citizen.Await(result)
end)

lib.callback.register('races:getUserRaces', function(source, data)
    local userId = vRP.getUserId(source)
    if not userId then
        return {success = false, message = "Usuário não autenticado"}
    end
    
    local forceRefresh = data and data.forceRefresh or false
    local cacheKey = "all"
    
    if not forceRefresh then
        local cached = Cache.Get("userRaces", cacheKey)
        if cached then
            return {success = true, races = cached}
        end
    end
    
    local result = promise.new()
    
    local success, err = pcall(function()
        RacesDatabase.GetUserRaces(userId, function(races)
            if races then
                Cache.Set("userRaces", cacheKey, races)
                result:resolve({success = true, races = races})
            else
                result:resolve({success = true, races = {}})
            end
        end)
    end)
    
    if not success then
        return {success = false, message = "Erro ao buscar corridas", races = {}}
    end
    
    return Citizen.Await(result)
end)

lib.callback.register('races:updateRace', function(source, data)
    local userId = vRP.getUserId(source)
    if not userId then
        return {success = false, message = "Usuário não autenticado"}
    end
    
    if not data or not data.raceId then
        return {success = false, message = "ID da corrida não fornecido"}
    end
    
    local raceId = tostring(data.raceId)
    
    local result = promise.new()
    
    local success, err = pcall(function()
        RacesDatabase.GetRaceById(raceId, function(race)
            if not race then
                result:resolve({success = false, message = "Corrida não encontrada"})
                return
            end
            
            local oldMaxPlayers = race.max_players
            local activeRace = ActiveRaces.Get(raceId)
            local oldActiveMaxPlayers = activeRace and activeRace.maxPlayers or nil
            
            local raceData = {
                name = data.name ~= nil and data.name or race.name,
                category = data.category ~= nil and data.category or race.category,
                maxPlayers = data.maxPlayers ~= nil and data.maxPlayers or race.max_players,
                laps = data.laps ~= nil and data.laps or race.laps,
                rewardAmount = data.rewardAmount ~= nil and data.rewardAmount or race.reward_amount,
                rewardType = data.rewardType ~= nil and data.rewardType or race.reward_type,
                timeLimit = nil
            }
            
            if race.category == 'time_attack' or race.category == 'explosive' then
                if data.timeLimit ~= nil then
                    local timeLimitValue = tonumber(data.timeLimit)
                    if timeLimitValue and timeLimitValue > 0 then
                        raceData.timeLimit = timeLimitValue
                    else
                        raceData.timeLimit = nil
                    end
                elseif race.time_limit then
                    raceData.timeLimit = tonumber(race.time_limit) or nil
                end
            end
            
            local maxPlayersChanged = false
            if data.maxPlayers ~= nil and oldMaxPlayers ~= nil then
                if tonumber(data.maxPlayers) ~= tonumber(oldMaxPlayers) then
                    maxPlayersChanged = true
                end
            end
            
            RacesDatabase.UpdateRace(raceId, raceData, function(success)
                if success then
                    Cache.Invalidate("activeRaces", "all")
                    Cache.Invalidate("userRaces", "all")
                    
                    if maxPlayersChanged then
                        if activeRace then
                            ActiveRaces.Remove(raceId)
                        end
                        
                        Wait(100)
                        
                        RacesDatabase.GetRaceById(raceId, function(dbRace)
                            if dbRace then
                                local normalized = RaceStructure.FromDatabase(dbRace)
                                local newActiveRace = ActiveRaces.Create(normalized)
                                
                                NotifyPlayersWithTabletEvent('races:raceCreated', RaceStructure.ForClient(newActiveRace))
                                
                                local raceForClient = RaceStructure.ForClient(newActiveRace)
                                raceForClient.raceId = raceForClient.id
                                
                                TriggerClientEvent('races:closeTablet', source)
                                Wait(100)
                                TriggerClientEvent('races:startGridEdit', source, raceForClient)
                                
                                TriggerClientEvent('Notify', source, 'success', 'Quantidade de jogadores alterada! Defina as novas posições de largada.', 5000)
                            end
                        end)
                    else
                        if activeRace then
                            activeRace.name = raceData.name
                            activeRace.category = raceData.category
                            activeRace.maxPlayers = raceData.maxPlayers
                            activeRace.laps = raceData.laps
                            activeRace.rewardAmount = raceData.rewardAmount
                            activeRace.rewardType = raceData.rewardType
                            if raceData.timeLimit ~= nil then
                                activeRace.timeLimit = raceData.timeLimit
                            end
                            
                            for participantUserId, participant in pairs(activeRace.participants) do
                                TriggerClientEvent('races:raceUpdated', participant.source, RaceStructure.ForClient(activeRace))
                            end
                        end
                        
                        RacesDatabase.GetRaceById(raceId, function(dbRace)
                            if dbRace then
                                local normalized = RaceStructure.FromDatabase(dbRace)
                                NotifyPlayersWithTabletEvent('races:raceCreated', RaceStructure.ForClient(normalized))
                            end
                        end)
                        
                        TriggerClientEvent('Notify', source, 'success', 'Corrida atualizada com sucesso!', 5000)
                    end
                    
                    result:resolve({success = true})
                else
                    TriggerClientEvent('Notify', source, 'negado', 'Erro ao atualizar corrida', 5000)
                    result:resolve({success = false, message = "Erro ao atualizar corrida"})
                end
            end)
        end)
    end)
    
    if not success then
        return {success = false, message = "Erro interno ao atualizar corrida"}
    end
    
    return Citizen.Await(result)
end)

lib.callback.register('races:requestConfirmation', function(source, message)
    return vRP.Request(source, "Tem certeza que deseja apagar esta corrida?", 30)
end)

lib.callback.register('races:deleteRace', function(source, data)
    local userId = vRP.getUserId(source)
    if not userId then
        return {success = false, message = "Usuário não autenticado"}
    end
    
    if not data or not data.raceId then
        return {success = false, message = "ID da corrida não fornecido"}
    end
    
    local raceId = tonumber(data.raceId) or data.raceId
    
    local result = promise.new()
    
    local success, err = pcall(function()
        RacesDatabase.GetRaceById(raceId, function(race)
            if not race then
                result:resolve({success = false, message = "Corrida não encontrada"})
                return
            end
            
            RacesDatabase.DeleteRace(raceId, function(success)
                if success then
                    Cache.Invalidate("activeRaces", "all")
                    Cache.Invalidate("userRaces", "all")

                    SendRaceLog("exclusaorace",
                        "**[EXCLUSÃO DE CORRIDA]**\n" ..
                        "**Admin/Jogador:** " .. userId .. " (" .. GetPlayerName(userId) .. ")\n" ..
                        "**Corrida Deletada:** " .. race.name .. "\n" ..
                        "**ID:** " .. raceId .. "\n" ..
                        "**Categoria:** " .. race.category .. "\n" ..
                        "**Criador Original:** " .. race.creator_id .. "\n" ..
                        "**Status no Momento:** " .. (race.status or "N/A") .. "\n" ..
                        "**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                    0xe74c3c)

                    NotifyPlayersWithTabletEvent('races:raceDeleted', raceId)
                    TriggerClientEvent('Notify', source, 'success', 'Corrida deletada com sucesso!', 5000)
                    result:resolve({success = true})
                else
                    TriggerClientEvent('Notify', source, 'negado', 'Erro ao deletar corrida', 5000)
                    result:resolve({success = false, message = "Erro ao deletar corrida"})
                end
            end)
        end)
    end)
    
    if not success then
        return {success = false, message = "Erro interno ao deletar corrida"}
    end
    
    return Citizen.Await(result)
end)

-- ============================================
-- RACE HISTORY
-- ============================================

lib.callback.register('races:getRaceHistory', function(source)
    local userId = vRP.getUserId(source)
    if not userId then
        return {success = false, message = "Usuário não autenticado"}
    end
    
    local cacheKey = tostring(userId)
    local cached = Cache.Get("raceHistory", cacheKey)
    if cached then
        return {success = true, history = cached}
    end
    
    local result = promise.new()
    RacesDatabase.GetRaceHistory(userId, function(history)
        Cache.Set("raceHistory", cacheKey, history)
        result:resolve({success = true, history = history})
    end)
    
    return Citizen.Await(result)
end)

-- ============================================
-- LEADERBOARD
-- ============================================

lib.callback.register('races:getLeaderboard', function(source, data)
    local userId = vRP.getUserId(source)
    if not userId then
        return {success = false, message = "Usuário não autenticado"}
    end
    
    local category = data and data.category or "all"
    local cacheKey = category == "all" and "all" or ("all_" .. tostring(category))
    
    local cached = Cache.Get("leaderboard", cacheKey)
    if cached then
        return {success = true, leaderboard = cached}
    end
    
    local result = promise.new()
    RacesDatabase.GetLeaderboard(category, function(leaderboard)
        for i, entry in ipairs(leaderboard) do
            entry.position = i
        end
        Cache.Set("leaderboard", cacheKey, leaderboard)
        result:resolve({success = true, leaderboard = leaderboard})
    end)
    
    return Citizen.Await(result)
end)

-- ============================================
-- RACE DETAILS
-- ============================================

lib.callback.register('races:getRaceTopPlayers', function(source, data)
    local userId = vRP.getUserId(source)
    if not userId then
        return {success = false, message = "Usuário não autenticado"}
    end
    
    local result = promise.new()
    RacesDatabase.GetRaceTopPlayers(data.raceId, function(players)
        result:resolve({success = true, players = players})
    end)
    
    return Citizen.Await(result)
end)

-- ============================================
-- RACE TIMER THREAD
-- ============================================

function StartRaceTimerThread()
    if raceTimerThreadRunning then return end
    
    raceTimerThreadRunning = true
    
    CreateThread(function()
        while raceTimerThreadRunning do
            local hasActiveWaitingRaces = false
            
            for raceId, race in pairs(ActiveRaces.GetAll()) do
                if race.status == 'waiting' and race.startTime then
                    hasActiveWaitingRaces = true
                    UpdateRaceWaitingTimer(raceId)
                    
                    local timeLeft = math.ceil((race.startTime - GetGameTimer()) / 1000)
                    if timeLeft <= 0 then
                        StartRace(raceId)
                    end
                end
            end
            
            if not hasActiveWaitingRaces then
                raceTimerThreadRunning = false
                break
            end
            
            Wait(1000)
        end
    end)
end

-- ============================================
-- RACE MECHANICS
-- ============================================

lib.callback.register('races:joinRace', function(source, data)
    local userId = vRP.getUserId(source)
    if not userId then
        return {success = false, message = "Usuário não autenticado"}
    end
    
    if not data or not data.raceId then
        return {success = false, message = "ID da corrida não fornecido"}
    end
    
    local raceId = tostring(data.raceId)
    local result = promise.new()
    
    RacesDatabase.GetRaceById(raceId, function(dbRace)
        if not dbRace then
            result:resolve({success = false, message = "Corrida não encontrada"})
            return
        end
        
        if raceCooldowns[raceId] and GetGameTimer() < raceCooldowns[raceId] then
            local timeLeft = math.ceil((raceCooldowns[raceId] - GetGameTimer()) / 1000)
            local minutes = math.floor(timeLeft / 60)
            local seconds = timeLeft % 60
            TriggerClientEvent('Notify', source, 'negado', 'Esta corrida está em cooldown. Aguarde ' .. minutes .. ':' .. string.format("%02d", seconds), 5000)
            result:resolve({success = false, message = "Corrida em cooldown"})
            return
        end
        
        local hasTablet = vRP.getInventoryItemAmount(userId, "tabletcorrida")
        if type(hasTablet) == "table" then
            hasTablet = hasTablet[1]
        end
        if (hasTablet or 0) == 0 then
            TriggerClientEvent('Notify', source, 'negado', 'Você precisa de um tablet de corridas para participar!', 5000)
            result:resolve({success = false, message = "Você precisa de um tablet de corridas"})
            return
        end
        
        if dbRace.category ~= 'training' then
            local hasCredential = vRP.ItemAmount(userId, "credential") > 0
            if not hasCredential then
                TriggerClientEvent('Notify', source, 'negado', 'Você precisa de uma Credencial para participar da corrida!', 5000)
                result:resolve({success = false, message = "Você precisa de uma Credencial"})
                return
            end
        end
        
        local race = ActiveRaces.Get(raceId)
        if not race then
            local normalized = RaceStructure.FromDatabase(dbRace)
            race = ActiveRaces.Create(normalized)
        end
        
        if not race then
            result:resolve({success = false, message = "Erro ao criar corrida"})
            return
        end

        if race.status == 'starting' or race.status == 'active' then
            TriggerClientEvent('Notify', source, 'negado', 'Esta corrida já iniciou!', 5000)
            result:resolve({success = false, message = "Corrida já iniciou"})
            return
        end
        
        if race.participants and race.participants[userId] then
            TriggerClientEvent('Notify', source, 'negado', 'Você já está nesta corrida!', 5000)
            result:resolve({success = false, message = "Você já está nesta corrida"})
            return
        end
        
        local participantsCount = ActiveRaces.GetParticipantsCount(raceId)
        
        if participantsCount >= race.maxPlayers then
            result:resolve({success = false, message = "Corrida cheia"})
            return
        end
        
        local assignedPosition = nil
        local positionIndex = participantsCount + 1
        
        if #race.startPositions > 0 and positionIndex <= #race.startPositions then
            assignedPosition = race.startPositions[positionIndex]
        elseif race.startPosition then
            assignedPosition = race.startPosition
        end
        if not race.startTime then
            if not hasEnoughPoliceOfficers() then
                local policeCount = getOnDutyPoliceCount()
                TriggerClientEvent('Notify', source, 'negado', 'Não há oficiais suficientes em serviço para iniciar a corrida. Necessário: ' .. Config.MinPoliceOfficers, 5000)
                result:resolve({success = false, message = "Oficiais insuficientes em serviço"})
                return
            end
        end
        
        GetPlayerName(userId)
        
        ActiveRaces.AddParticipant(raceId, userId, source, assignedPosition)
        
        local isGrid1 = (positionIndex == 1)
        
        TriggerClientEvent('races:raceJoined', source, RaceStructure.ForClient(race), assignedPosition, isGrid1)

        if not race.startTime then
            race.startTime = GetGameTimer() + (Config.WaitingTime * 1000)
            StartRaceTimerThread()
            NotifyPlayersWithTablet(raceId, race)
        else
            UpdateRaceWaitingTimer(raceId)
        end
        
        result:resolve({success = true, startPosition = assignedPosition})
    end)
    
    return Citizen.Await(result)
end)

function StartRace(raceId)
    local race = ActiveRaces.Get(raceId)
    if not race then return end
    
    local participantsCount = 0
    for _ in pairs(race.participants) do
        participantsCount = participantsCount + 1
    end
    
    if participantsCount == 0 then
        ActiveRaces.Remove(raceId)
        return
    end

    if participantsCount < Config.MinPlayers then
        local participantsToRemove = {}
        for userId, participant in pairs(race.participants) do
            table.insert(participantsToRemove, {userId = userId, source = participant.source})
        end
        
        for _, participantData in ipairs(participantsToRemove) do
            ActiveRaces.RemoveParticipant(raceId, participantData.userId)
            TriggerClientEvent('races:insufficientPlayers', participantData.source)
            TriggerClientEvent('Notify', participantData.source, 'negado', 'Corredores insuficientes para iniciar a corrida', 5000)
        end

        race.startTime = nil
        
        return
    end

    if not hasEnoughPoliceOfficers() then
        local policeCount = getOnDutyPoliceCount()
        local participantsToRemove = {}
        for userId, participant in pairs(race.participants) do
            table.insert(participantsToRemove, {userId = userId, source = participant.source})
        end
        
        for _, participantData in ipairs(participantsToRemove) do
            ActiveRaces.RemoveParticipant(raceId, participantData.userId)
            TriggerClientEvent('races:insufficientPlayers', participantData.source)
            TriggerClientEvent('Notify', participantData.source, 'negado', 'Não há oficiais suficientes em serviço para iniciar a corrida. Necessário: ' .. Config.MinPoliceOfficers, 5000)
        end

        race.startTime = nil
        
        return
    end
    
    race.status = 'starting'
    
    NotifyPlayersWithTabletEvent('races:raceStatusChanged', raceId, 'starting')
    
    local participantSources = {}
    for userId, participant in pairs(race.participants) do
        table.insert(participantSources, participant.source)
    end
    
    CreateThread(function()
        for countdown = 3, 0, -1 do
            for _, playerSource in ipairs(participantSources) do
                TriggerClientEvent('races:raceCountdown', playerSource, countdown)
            end
            Wait(1000)
        end
        
        if ActiveRaces.Get(raceId) then
            race.status = 'active'
            local startTimestamp = GetGameTimer()
            
            NotifyPlayersWithTabletEvent('races:raceStatusChanged', raceId, 'active')
            
            local participantsList = {}
            for userId, _ in pairs(race.participants) do
                table.insert(participantsList, tostring(userId))
            end
            
            RacesDatabase.GetRaceById(raceId, function(dbRace)
                local creatorId = dbRace and dbRace.creator_id or "Desconhecido"
                
                SendRaceLog("inciorace",
                    "**[🏁 INÍCIO DE CORRIDA]**\n" ..
                    "**Corrida:** " .. race.name .. " (ID: " .. raceId .. ")\n" ..
                    "**Categoria:** " .. race.category .. "\n" ..
                    "**Criador:** " .. creatorId .. "\n" ..
                    "**Total de Participantes:** " .. participantsCount .. "/" .. race.maxPlayers .. "\n" ..
                    "**Voltas:** " .. race.laps .. "\n" ..
                    "**Checkpoints:** " .. #race.checkpoints .. "\n" ..
                    "**Recompensa Total:** $" .. race.rewardAmount .. " (" .. race.rewardType .. ")\n" ..
                    "**Tempo Limite:** " .. (race.timeLimit and (race.timeLimit .. "s") or "Sem limite") .. "\n" ..
                    "**Participantes:**\n" .. table.concat(participantsList, "\n") .. "\n" ..
                    "**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                0x00ff00)
            end)
            
            for userId, participant in pairs(race.participants) do
                participant.startTime = startTimestamp

                if race.category ~= 'training' then
                    vRP.TakeItem(userId, "credential", 1, true)
                end
                
                TriggerClientEvent('races:raceActive', participant.source, RaceStructure.ForClient(race), startTimestamp, participantSources)
            end
            
            CreateThread(function()
                local lastUpdate = GetGameTimer()
                while ActiveRaces.Get(raceId) and race.status == 'active' do
                    local currentTime = GetGameTimer()
                    
                    if (currentTime - lastUpdate) >= 2000 then
                        lastUpdate = currentTime
                        
                        local positions, top3, top5 = CalculateRacePositions(raceId)
                        
                        local totalPlayers = ActiveRaces.GetParticipantsCount(raceId)
                        
                        for userId2, participant2 in pairs(race.participants) do
                            if not participant2.finished then
                                local position = positions[userId2] or 1
                                TriggerClientEvent('races:updateRacePosition', participant2.source, position, totalPlayers, top3, top5)
                            end
                        end
                    end
                    
                    Wait(500)
                end
            end)
        end
    end)
end

function UpdateRaceWaitingTimer(raceId)
    local race = ActiveRaces.Get(raceId)
    if not race or not race.startTime then return end
    
    local timeLeft = math.ceil((race.startTime - GetGameTimer()) / 1000)
    if timeLeft < 0 then timeLeft = 0 end
    
    local participantsCount = ActiveRaces.GetParticipantsCount(raceId)
    
    local maxPlayers = race.maxPlayers or 8
    
    for userId, participant in pairs(race.participants) do
        TriggerClientEvent('races:raceWaiting', participant.source, timeLeft, participantsCount, maxPlayers)
    end
end

lib.callback.register('races:passCheckpoint', function(source, data)
    local userId = vRP.getUserId(source)
    if not userId then return end
    
    if not data or not data.raceId then return end
    
    local raceId = tostring(data.raceId)
    local race = ActiveRaces.Get(raceId)
    
    if not race or not race.participants[userId] then return end
    
    local participant = race.participants[userId]
    participant.checkpoints = data.checkpoint or participant.checkpoints + 1
    participant.lap = data.lap or participant.lap
    
    local positions, top3, top5 = CalculateRacePositions(raceId)
    
    local totalPlayers = ActiveRaces.GetParticipantsCount(raceId)
    
    for userId2, participant2 in pairs(race.participants) do
        if not participant2.finished then
            local position = positions[userId2] or 1
            TriggerClientEvent('races:updateRacePosition', participant2.source, position, totalPlayers, top3, top5)
        end
    end
    
    return {success = true, position = positions[userId] or 1}
end)

lib.callback.register('races:getRacePositions', function(source, data)
    local userId = vRP.getUserId(source)
    if not userId then return {success = false} end
    
    if not data or not data.raceId then return {success = false} end
    
    local raceId = tostring(data.raceId)
    local race = ActiveRaces.Get(raceId)
    
    if not race or not race.participants[userId] then return {success = false} end
    
    local positions, top3, top5 = CalculateRacePositions(raceId)
    
    local currentPosition = positions[userId] or 1
    local playerName = GetPlayerName(userId)
    
    local currentPlayer = nil
    local isInTop5 = currentPosition <= 5
    
    if not isInTop5 and currentPosition > 5 then
        currentPlayer = { position = currentPosition, name = playerName }
    end
    
    local totalPlayers = 0
    for _ in pairs(race.participants) do
        totalPlayers = totalPlayers + 1
    end
    
    return {success = true, top5 = top5 or {}, currentPlayer = currentPlayer, totalPlayers = totalPlayers}
end)

lib.callback.register('races:eliminatePlayer', function(source, data)
    local userId = vRP.getUserId(source)
    if not userId then return {success = false} end
    
    if not data or not data.raceId then return {success = false} end
    
    local raceId = tostring(data.raceId)
    local race = ActiveRaces.Get(raceId)
    
    if not race or not race.participants[userId] then return {success = false} end
    
    local participant = race.participants[userId]
    
    if participant.finished then
        return {success = true}
    end
    
    local finishTime = data.time or 0
    
    if not raceFinishCounters[raceId] then
        raceFinishCounters[raceId] = 0
    end
    
    raceFinishCounters[raceId] = raceFinishCounters[raceId] + 1
    participant.finishOrder = raceFinishCounters[raceId]
    participant.finished = true
    participant.eliminated = true
    participant.finishTime = finishTime
    
    local allPlayers = {}
    
    for userId2, participant2 in pairs(race.participants) do
        local playerTime = participant2.finishTime or 0
        if not participant2.finished and participant2.startTime then
            playerTime = GetGameTimer() - participant2.startTime
        end
        
        table.insert(allPlayers, {
            userId = userId2,
            name = GetPlayerName(userId2),
            time = playerTime,
            finished = participant2.finished or false,
            eliminated = participant2.eliminated or false,
            finishOrder = participant2.finishOrder or 999999
        })
    end
    
    table.sort(allPlayers, function(a, b)
        if a.finished and not a.eliminated and b.finished and not b.eliminated then
            if a.finishOrder and b.finishOrder and a.finishOrder ~= b.finishOrder then
                return a.finishOrder < b.finishOrder
            end
            return a.time < b.time
        end
        if a.eliminated and b.eliminated then
            if a.finishOrder and b.finishOrder and a.finishOrder ~= b.finishOrder then
                return a.finishOrder < b.finishOrder
            end
            return a.time < b.time
        end
        if a.finished and not a.eliminated then
            return true
        end
        if b.finished and not b.eliminated then
            return false
        end
        if a.eliminated then
            return true
        end
        if b.eliminated then
            return false
        end
        return a.time < b.time
    end)
    
    local position = 1
    for i, player in ipairs(allPlayers) do
        if player.userId == userId then
            position = i
            break
        end
    end
    
    participant.finishPosition = position
    
    local top3 = {}
    local winnerTime = finishTime
    
    for _, player in ipairs(allPlayers) do
        if player.finished and not player.eliminated then
            if player.time < winnerTime then
                winnerTime = player.time
            end
        end
    end
    
    for i = 1, math.min(3, #allPlayers) do
        local player = allPlayers[i]
        local timeDiff = player.finished and ((player.time - winnerTime) / 1000) or 0
        
        table.insert(top3, {position = i,name = player.name,timeDiff = timeDiff})
    end

    local raceInstance = race
    RacesDatabase.GetRaceById(raceId, function(dbRace)
        if dbRace then
            local totalPlayers = 0
            for _ in pairs(raceInstance.participants) do
                totalPlayers = totalPlayers + 1
            end
            
            local historyData = {race_id = raceId,user_id = userId,race_name = dbRace.name,category = dbRace.category,position = position,total_players = totalPlayers,time = finishTime,prize = 0}
            
            RacesDatabase.SaveRaceHistory(historyData, function(success)
                if success then
                    Cache.Invalidate("raceHistory", tostring(userId))
                    
                    local eliminationReasons = {
                        vehicle_exit = "Saiu do Veículo",
                        time_expired = "Tempo Expirado",
                        explosion = "Explosão (Corrida Explosive)",
                        disconnect = "Desconexão"
                    }
                    
                    SendRaceLog("eliminacaorace",
                        "**[ELIMINAÇÃO EM CORRIDA]**\n" ..
                        "**Jogador:** " .. userId .. " (" .. GetPlayerName(userId) .. ")\n" ..
                        "**Corrida:** " .. (dbRace and dbRace.name or "N/A") .. " (ID: " .. raceId .. ")\n" ..
                        "**Categoria:** " .. (dbRace and dbRace.category or "N/A") .. "\n" ..
                        "**Motivo:** " .. (eliminationReasons[data.eliminationReason] or data.eliminationReason or "Desconhecido") .. "\n" ..
                        "**Posição Final:** " .. position .. "º de " .. totalPlayers .. "\n" ..
                        "**Tempo até Eliminação:** " .. string.format("%.2f", finishTime / 1000) .. "s\n" ..
                        "**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                    0xe67e22)
                    
                    local statsData = { position = position, time = finishTime, eliminated = true}
                    
                    RacesDatabase.UpdatePlayerStats(userId, statsData, function(statsSuccess)
                        if statsSuccess then
                            Cache.Invalidate("playerProfiles", tostring(userId))
                            Cache.Invalidate("leaderboard", "all")
                            if dbRace and dbRace.category then
                                Cache.Invalidate("leaderboard", "all_" .. tostring(dbRace.category))
                            end
                        end
                    end)
                end
            end)
        end
    end)
    
    if source and GetPlayerPing(source) > 0 then
        TriggerClientEvent('races:raceFinished', source, { finishTime = finishTime, position = position, top3 = top3, eliminated = true})
    end
    
    local remaining = 0
    for _, participant2 in pairs(race.participants) do
        if not participant2.finished then
            remaining = remaining + 1
        end
    end
    
    if remaining == 0 then
        raceFinishCounters[raceId] = nil
        raceCooldowns[raceId] = GetGameTimer() + (Config.RaceCooldown * 1000)
        if Config.Police.enabled then
            local Service = getOnDutyPolice()
            for _Passports, Sources in pairs(Service or {}) do
                TriggerClientEvent('races:removePoliceBlipsForRace', Sources, tonumber(raceId) or raceId)
            end
        end
        RacesDatabase.GetRaceById(raceId, function(dbRace)
            if dbRace then
                local normalized = RaceStructure.FromDatabase(dbRace)
                local race = ActiveRaces.Create(normalized)
                NotifyPlayersWithTabletEvent('races:raceCreated', RaceStructure.ForClient(race))
            else
                ActiveRaces.Remove(raceId)
            end
        end)
    end
    
    return {success = true}
end)

lib.callback.register('races:finishRace', function(source, data)
    local userId = vRP.getUserId(source)
    if not userId then return {success = false} end
    
    if not data or not data.raceId then return {success = false} end
    
    local raceId = tostring(data.raceId)
    local raceData = ActiveRaces.Get(raceId)
    
    if not raceData or not raceData.participants[userId] then return {success = false} end
    
    local participant = raceData.participants[userId]
        
    if participant.finished then
        return {success = true}
    end
    
    local finishTime = data.time or 0
    
    if not raceFinishCounters[raceId] then
        raceFinishCounters[raceId] = 0
    end
    
    raceFinishCounters[raceId] = raceFinishCounters[raceId] + 1
    participant.finishOrder = raceFinishCounters[raceId]
    participant.finished = true
    participant.finishTime = finishTime
    
    local allPlayers = {}
    
    for userId2, participant2 in pairs(raceData.participants) do
        local playerTime = participant2.finishTime or 0
        if not participant2.finished and participant2.startTime then
            playerTime = GetGameTimer() - participant2.startTime
        end
        
        table.insert(allPlayers, {
            userId = userId2,
            name = GetPlayerName(userId2),
            time = playerTime,
            finished = participant2.finished or false,
            eliminated = participant2.eliminated or false,
            finishOrder = participant2.finishOrder or 999999
        })
    end
    
    table.sort(allPlayers, function(a, b)
        if a.finished and not a.eliminated and b.finished and not b.eliminated then
            if a.finishOrder and b.finishOrder and a.finishOrder ~= b.finishOrder then
                return a.finishOrder < b.finishOrder
            end
            return a.time < b.time
        end
        if a.eliminated and b.eliminated then
            if a.finishOrder and b.finishOrder and a.finishOrder ~= b.finishOrder then
                return a.finishOrder < b.finishOrder
            end
            return a.time < b.time
        end
        if a.finished and not a.eliminated then
            return true
        end
        if b.finished and not b.eliminated then
            return false
        end
        if a.eliminated then
            return true
        end
        if b.eliminated then
            return false
        end
        return a.time < b.time
    end)
    
    local position = 1
    for i, player in ipairs(allPlayers) do
        if player.userId == userId then
            position = i
            break
        end
    end
    
    participant.finishPosition = position
    
    local top3 = {}
    local winnerTime = finishTime
    
    for _, player in ipairs(allPlayers) do
        if player.finished and not player.eliminated and player.time < winnerTime then
            winnerTime = player.time
        end
    end
    
    for i = 1, math.min(3, #allPlayers) do
        local player = allPlayers[i]
        local timeDiff = player.finished and ((player.time - winnerTime) / 1000) or 0
        
        table.insert(top3, { position = i, name = player.name, timeDiff = timeDiff })
    end
    
    RacesDatabase.GetRaceById(raceId, function(race)
        if race then
            local totalPlayers = 0
            for _ in pairs(raceData.participants) do
                totalPlayers = totalPlayers + 1
            end
            
            local prize = 0
            if race.category ~= 'training' and race.reward_amount and race.reward_amount > 0 then
                local multiplier = Config.RewardDistribution[position] or Config.RewardDistribution.default
                prize = math.floor(race.reward_amount * multiplier)
            end
                
            if prize > 0 then
                local itemName = (race.reward_type == 'clean' or race.rewardType == 'clean') and Config.VRP.cleanMoney or Config.VRP.dirtyMoney
                vRP.GenerateItem(userId, itemName, prize, true)
                
                SendRaceLog("premiacaorace",
                    "**[PREMIAÇÃO DE CORRIDA]**\n" ..
                    "**Jogador:** " .. userId .. " (" .. GetPlayerName(userId) .. ")\n" ..
                    "**Corrida:** " .. race.name .. " (ID: " .. raceId .. ")\n" ..
                    "**Categoria:** " .. race.category .. "\n" ..
                    "**Posição:** " .. position .. "º lugar\n" ..
                    "**Tempo:** " .. string.format("%.2f", finishTime / 1000) .. "s\n" ..
                    "**Prêmio:** $" .. prize .. " (" .. ((race.reward_type == 'clean' or race.rewardType == 'clean') and "Limpo" or "Sujo") .. ")\n" ..
                    "**Tipo Item:** " .. itemName .. "\n" ..
                    "**Total de Participantes:** " .. totalPlayers .. "\n" ..
                    "**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                0x2ecc71)
            end

            if position >= 1 then
                local raceCoinsPodium = Config.RaceCoinsPodium or {}
                local raceCoinsAmount = raceCoinsPodium[position] or raceCoinsPodium.default or 0
                if raceCoinsAmount and raceCoinsAmount > 0 then
                    vRP.AddRaceCoins(userId, raceCoinsAmount)
                    if source and GetPlayerPing(source) > 0 then
                        TriggerClientEvent("Notify", source, "sucess", "Você ganhou " .. tostring(raceCoinsAmount) .. " Race Coins por ficar em " .. position .. "º lugar!", false, 5000)
                    end
                    Cache.Invalidate("playerProfiles", tostring(userId))
                end
            end

            local historyData = {race_id = raceId, user_id = userId, race_name = race.name, category = race.category,position = position, total_players = totalPlayers, time = finishTime, prize = prize }
            
            RacesDatabase.SaveRaceHistory(historyData, function(success)
                if success then
                    Cache.Invalidate("raceHistory", tostring(userId))
                    
                    local statsData = { position = position, time = finishTime, eliminated = false }
                    
                    RacesDatabase.UpdatePlayerStats(userId, statsData, function(statsSuccess)
                        if statsSuccess then
                            Cache.Invalidate("playerProfiles", tostring(userId))
                            Cache.Invalidate("leaderboard", "all")
                            if dbRace and dbRace.category then
                                Cache.Invalidate("leaderboard", "all_" .. tostring(dbRace.category))
                            end
                        end
                    end)
                end
            end)
        end
    end)
    
    if source and GetPlayerPing(source) > 0 then
        TriggerClientEvent('races:raceFinished', source, { finishTime = finishTime, position = position, top3 = top3, eliminated = false })
    end
    
    local remaining = 0
    for _, participant2 in pairs(raceData.participants) do
        if not participant2.finished then
            remaining = remaining + 1
        end
    end
    
    if remaining == 0 then
        raceFinishCounters[raceId] = nil
        raceCooldowns[raceId] = GetGameTimer() + (Config.RaceCooldown * 1000)
        if Config.Police.enabled then
            local Service = getOnDutyPolice()
            for _Passports, Sources in pairs(Service or {}) do
                TriggerClientEvent('races:removePoliceBlipsForRace', Sources, tonumber(raceId) or raceId)
            end
        end
        RacesDatabase.GetRaceById(raceId, function(dbRace)
            if dbRace then
                local normalized = RaceStructure.FromDatabase(dbRace)
                local race = ActiveRaces.Create(normalized)
                NotifyPlayersWithTabletEvent('races:raceCreated', RaceStructure.ForClient(race))
            else
                ActiveRaces.Remove(raceId)
            end
        end)
    end
    
    return {success = true}
end)

lib.callback.register('races:leaveRace', function(source, data)
    local userId = vRP.getUserId(source)
    if not userId then
        return {success = false, message = "Usuário não autenticado"}
    end
    
    if not data or not data.raceId then
        return {success = false, message = "ID da corrida não fornecido"}
    end
    
    local raceId = tostring(data.raceId)
    local race = ActiveRaces.Get(raceId)
    
    if not race then
        return {success = true, message = "Corrida não encontrada"}
    end
    
    if not race.participants[userId] then
        return {success = true, message = "Você não está nesta corrida"}
    end
    
    if race.status == 'starting' or race.status == 'active' then
        return {success = false, message = "Não é possível sair após o countdown começar"}
    end
    
    ActiveRaces.RemoveParticipant(raceId, userId)
    
    local participantsCount = ActiveRaces.GetParticipantsCount(raceId)
    
    if participantsCount == 0 then
        race.startTime = nil
    else
        UpdateRaceWaitingTimer(raceId)
        
        NotificarParticipantes(raceId, 'races:raceWaiting', 
            math.ceil((race.startTime - GetGameTimer()) / 1000), 
            participantsCount, 
            race.maxPlayers or 8
        )
    end
    
    return {success = true}
end)

lib.callback.register('races:removeFromRaceOnVehicleExit', function(source, data)
    local userId = vRP.getUserId(source)
    if not userId then
        return {success = false, message = "Usuário não autenticado"}
    end
    
    if not data or not data.raceId then
        return {success = false, message = "ID da corrida não fornecido"}
    end
    
    local raceId = tostring(data.raceId)
    local race = ActiveRaces.Get(raceId)
    
    if not race then
        return {success = false, message = "Corrida não encontrada"}
    end
    
    if not race.participants[userId] then
        return {success = false, message = "Você não está nesta corrida"}
    end

    if race.status ~= 'waiting' then
        return {success = false, message = "Corrida não está em período de espera"}
    end
    
    -- if race.category ~= 'training' then
    --     vRP.GenerateItem(userId, "credential", 1, true)
    -- end
    
    ActiveRaces.RemoveParticipant(raceId, userId)
    
    local participantsCount = ActiveRaces.GetParticipantsCount(raceId)
    
    if participantsCount == 0 then
        race.startTime = nil
    else
        UpdateRaceWaitingTimer(raceId)
        
        NotificarParticipantes(raceId, 'races:raceWaiting',  math.ceil((race.startTime - GetGameTimer()) / 1000), participantsCount, race.maxPlayers or 8)
    end
    
    return {success = true}
end)

lib.callback.register('races:startRace', function(source, data)
    return {success = false, message = "Em desenvolvimento"}
end)

lib.callback.register('races:cancelRace', function(source, data)
    return {success = false, message = "Em desenvolvimento"}
end)

lib.callback.register('races:updateGridPositions', function(source, data)
    local userId = vRP.getUserId(source)
    if not userId then
        return {success = false, message = "Usuário não autenticado"}
    end
    
    if not data or not data.raceId or not data.startPositions then
        return {success = false, message = "Dados inválidos"}
    end
    
    local raceId = tostring(data.raceId)
    
    local result = promise.new()
    
    RacesDatabase.GetRaceById(raceId, function(race)
        if not race then
            result:resolve({success = false, message = "Corrida não encontrada"})
            return
        end
        
        local raceData = { startPositions = data.startPositions }
        
        RacesDatabase.UpdateRace(raceId, raceData, function(success)
            if success then
                Cache.Invalidate("activeRaces", "all")
                Cache.Invalidate("userRaces", "all")

                ActiveRaces.Remove(raceId)

                Wait(100)
                
                RacesDatabase.GetRaceById(raceId, function(dbRace)
                    if dbRace then
                        local normalized = RaceStructure.FromDatabase(dbRace)
                        local newActiveRace = ActiveRaces.Create(normalized)

                        NotifyPlayersWithTabletEvent('races:raceCreated', RaceStructure.ForClient(newActiveRace))
                    end
                end)
                
                TriggerClientEvent('Notify', source, 'success', 'Posições de grid atualizadas!', 5000)
                result:resolve({success = true})
            else
                TriggerClientEvent('Notify', source, 'negado', 'Erro ao atualizar grid', 5000)
                result:resolve({success = false, message = "Erro ao atualizar grid"})
            end
        end)
    end)
    
    return Citizen.Await(result)
end)

-- ============================================
-- RACE SYNCHRONIZATION
-- ============================================

RegisterNetEvent('races:requestActiveRaces', function()
    local source = source
    local userId = vRP.getUserId(source)
    if not userId then return end
    
    RacesDatabase.GetActiveRaces(function(races)
        if races then
            TriggerClientEvent('races:forceResyncRaces', source, races)
        end
    end)
end)

-- ============================================
-- SISTEMA DE NOTIFICAÇÃO POLICIAL
-- ============================================

RegisterNetEvent('races:notifyPoliceIllegalRace', function(data)
    if not Config.Police.enabled then return end
    
    local source = source
    local userId = vRP.getUserId(source)
    
    if not userId or not data or not data.raceId then return end
    
    local raceId = tonumber(data.raceId)
    if not raceId then return end


    if data.category == 'training' then
        return
    end

    if not illegalRacesTracking[raceId] then
        illegalRacesTracking[raceId] = { lastUpdate = 0, lastCoords = nil, raceName = data.raceName or 'Corrida', category = data.category or 'unknown'}
    end

    local ped = GetPlayerPed(source)
    local coords = GetEntityCoords(ped)

    local Service = getOnDutyPolice()
    local notifiedCount = 0
    
    for Passports, Sources in pairs(Service) do
        async(function()
            TriggerClientEvent("NotifyPush", Sources, { code = Config.Police.notificationCode, title = "Corrida Ilegal em Andamento", x = coords.x, y = coords.y, z = coords.z, criminal = "Corredor: " .. GetPlayerName(source), vehicle = data.raceName or "Corrida Ilegal", time = "Recebido às " .. os.date("%H:%M"), blipColor = Config.Police.blipColor })
            notifiedCount = notifiedCount + 1
        end)
    end


    illegalRacesTracking[raceId].lastCoords = {x = coords.x, y = coords.y, z = coords.z}
    illegalRacesTracking[raceId].lastUpdate = 0
end)

CreateThread(function()
    while true do
        Wait(2000) 
        
        if Config.Police.enabled then
            for raceId, tracking in pairs(illegalRacesTracking) do
                local raceIdStr = tostring(raceId)
                local race = ActiveRaces.Get(raceIdStr)
                if race and race.status == 'active' and race.participants then
                    local Service = getOnDutyPolice()
                    
                    for userId, participant in pairs(race.participants) do
                        if participant.source and GetPlayerPing(participant.source) > 0 and not participant.finished then
                            local ped = GetPlayerPed(participant.source)
                            if ped and ped ~= 0 and DoesEntityExist(ped) then
                                local coords = GetEntityCoords(ped)
                                
                                for Passports, Sources in pairs(Service) do
                                    TriggerClientEvent("races:updatePoliceBlip", Sources, {
                                        source = participant.source,
                                        raceId = raceId,
                                        raceName = tracking.raceName or "Corrida Ilegal",
                                        x = coords.x,
                                        y = coords.y,
                                        z = coords.z
                                    })
                                end
                                
                                tracking.lastCoords = {x = coords.x, y = coords.y, z = coords.z}
                                tracking.lastUpdate = GetGameTimer()
                            end
                        end
                    end
                end
            end
        end
    end
end)

RegisterNetEvent('races:updatePoliceLocation', function(data)
    --  mantido para compatibilidade, mas thread acima q é usada
end)

AddEventHandler('races:raceFinished', function(raceId)
    if illegalRacesTracking[raceId] then
        illegalRacesTracking[raceId] = nil
    end
end)

-- ============================================
-- HANDLER DE DESCONEXÃO
-- ============================================

AddEventHandler("Disconnect", function(Passport, source)
    if not Passport then return end

    RemovePlayerFromTabletCache(source)
    
    local userId = Passport
    local activeRaces = ActiveRaces.GetAll()
    
    if not activeRaces then return end

    for raceId, race in pairs(activeRaces) do
        if race and race.participants and race.participants[userId] then
            local participant = race.participants[userId]
            
            if race.status == 'waiting' then
                ActiveRaces.RemoveParticipant(raceId, userId)
                
                local participantsCount = ActiveRaces.GetParticipantsCount(raceId)
                
                if participantsCount == 0 then
                    race.startTime = nil
                else
                    UpdateRaceWaitingTimer(raceId)
                end
            elseif race.status == 'active' or race.status == 'starting' then
                if not participant.finished then
                    local finishTime = 0
                    if participant.startTime then
                        finishTime = GetGameTimer() - participant.startTime
                    end
                    
                    participant.finished = true
                    participant.eliminated = true
                    participant.finishTime = finishTime
                    
                    local allPlayers = {}
                    
                    for userId2, participant2 in pairs(race.participants) do
                        local playerTime = participant2.finishTime or 0
                        if not participant2.finished and participant2.startTime then
                            playerTime = GetGameTimer() - participant2.startTime
                        end
                        
                        table.insert(allPlayers, {
                            userId = userId2,
                            name = GetPlayerName(userId2),
                            time = playerTime,
                            finished = participant2.finished or false,
                            eliminated = participant2.eliminated or false
                        })
                    end
                    
                    table.sort(allPlayers, function(a, b)
                        if a.finished and not a.eliminated and b.finished and not b.eliminated then
                            return a.time < b.time
                        end
                        if a.eliminated and b.eliminated then
                            return a.time < b.time
                        end
                        if a.finished and not a.eliminated then
                            return true
                        end
                        if b.finished and not b.eliminated then
                            return false
                        end
                        if a.eliminated then
                            return true
                        end
                        if b.eliminated then
                            return false
                        end
                        return a.time < b.time
                    end)
                    
                    local position = 1
                    for i, player in ipairs(allPlayers) do
                        if player.userId == userId then
                            position = i
                            break
                        end
                    end
                    
                    participant.finishPosition = position
                    
                    RacesDatabase.GetRaceById(raceId, function(dbRace)
                        if dbRace then
                            local totalPlayers = 0
                            for _ in pairs(race.participants) do
                                totalPlayers = totalPlayers + 1
                            end
                            
                            local historyData = {
                                race_id = raceId,
                                user_id = userId,
                                race_name = dbRace.name,
                                category = dbRace.category,
                                position = position,
                                total_players = totalPlayers,
                                time = finishTime,
                                prize = 0
                            }
                            
                            RacesDatabase.SaveRaceHistory(historyData, function(success)
                                if success then
                                    Cache.Invalidate("raceHistory", tostring(userId))
                                    
                                    local statsData = {
                                        position = position,
                                        time = finishTime,
                                        eliminated = true
                                    }
                                    
                                    RacesDatabase.UpdatePlayerStats(userId, statsData, function(statsSuccess)
                                        if statsSuccess then
                                            Cache.Invalidate("playerProfiles", tostring(userId))
                                            Cache.Invalidate("leaderboard", "all")
                                            if dbRace and dbRace.category then
                                                Cache.Invalidate("leaderboard", "all_" .. tostring(dbRace.category))
                                            end
                                        end
                                    end)
                                end
                            end)
                        end
                    end)
                end
            end
            
            ActiveRaces.RemoveParticipant(raceId, userId)
            
            local positions, top3, top5 = CalculateRacePositions(raceId)
            local totalPlayers = ActiveRaces.GetParticipantsCount(raceId)
            
            for userId2, participant2 in pairs(race.participants) do
                if participant2.source and GetPlayerPing(participant2.source) > 0 then
                    local position = positions[userId2] or 1
                    TriggerClientEvent('races:updateRacePosition', participant2.source, position, totalPlayers, top3, top5)
                end
            end
            
            local remaining = 0
            for _, participant2 in pairs(race.participants) do
                if not participant2.finished then
                    remaining = remaining + 1
                end
            end
            
            if remaining == 0 or totalPlayers == 0 then
                raceCooldowns[raceId] = GetGameTimer() + (Config.RaceCooldown * 1000)

                race.startTime = nil
                race.status = 'waiting'
            end
        end
    end
end)

-- ============================================
-- COMANDO: Resetar Ranking de Corridas
-- ============================================
RegisterCommand('resetracing', function(source, args, rawCommand)
    local userId = vRP.Passport(source)
    if not userId then return end

    local adminPermission = Config.VRP.permissions.admin
    if not adminPermission or not vRP.HasPermission(userId, adminPermission) then
        TriggerClientEvent("Notify", source, "negado", "Sem permissão para executar este comando.", false, 4000)
        return
    end

    exports.oxmysql:execute(
        "UPDATE races_player_profiles SET wins = 0, podiums = 0, total_races = 0, best_lap_time = 0, `rank` = 'Iniciante', rank_icon = '🏁', updated_at = NOW()",
        {},
        function()
            exports.oxmysql:execute("DELETE FROM races_history", {}, function()
                Cache.ClearAll()

                local adminName = vRP.FullName(source) or "Admin"
                TriggerClientEvent("Notify", source, "sucess", "Ranking de corridas resetado com sucesso!", false, 5000)
                print("^3[races] ^7Ranking resetado por " .. adminName .. " (ID: " .. tostring(userId) .. ")")
            end)
        end
    )
end, false)
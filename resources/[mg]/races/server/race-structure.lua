RaceStructure = {}

function RaceStructure.FromDatabase(dbRace)
    if not dbRace then return nil end
    
    local race = {
        id = tostring(dbRace.id),
        name = dbRace.name,
        category = dbRace.category,
        maxPlayers = dbRace.max_players or 8,
        laps = dbRace.laps or 1,
        rewardAmount = dbRace.reward_amount or 0,
        rewardType = dbRace.reward_type or 'clean',
        timeLimit = tonumber(dbRace.time_limit),
        creatorId = dbRace.creator_id,
        status = 'waiting'
    }
    
    race.checkpoints = RaceStructure.DecodeField(dbRace.checkpoints) or {}
    race.startPosition = RaceStructure.DecodeField(dbRace.start_position)
    race.startPositions = RaceStructure.DecodeField(dbRace.start_positions) or {}
    
    return race
end

function RaceStructure.ToDatabase(race)
    if not race then return nil end
    
    return {
        id = race.id,
        name = race.name,
        category = race.category,
        max_players = race.maxPlayers,
        laps = race.laps,
        reward_amount = race.rewardAmount,
        reward_type = race.rewardType,
        time_limit = race.timeLimit,
        creator_id = race.creatorId,
        checkpoints = json.encode(race.checkpoints or {}),
        start_position = race.startPosition and json.encode(race.startPosition) or nil,
        start_positions = json.encode(race.startPositions or {})
    }
end

function RaceStructure.ForClient(race)
    if not race then return nil end
    
    local clientRace = {
        id = race.id,
        name = race.name,
        category = race.category,
        maxPlayers = race.maxPlayers,
        laps = race.laps,
        rewardAmount = race.rewardAmount,
        rewardType = race.rewardType,
        timeLimit = race.timeLimit,
        status = race.status or 'waiting',
        startPosition = race.startPosition,
        startPositions = race.startPositions,
        checkpoints = race.checkpoints
    }
    
    return clientRace
end

function RaceStructure.DecodeField(field)
    if type(field) == "table" then
        return field
    end
    
    if type(field) == "string" then
        local success, decoded = pcall(json.decode, field)
        if success and decoded then
            return decoded
        end
    end
    
    return nil
end

ActiveRaces = {}
local activeRacesData = {}

function ActiveRaces.Get(raceId)
    return activeRacesData[raceId]
end

function ActiveRaces.Set(raceId, race)
    activeRacesData[raceId] = race
end

function ActiveRaces.Remove(raceId)
    activeRacesData[raceId] = nil
end

function ActiveRaces.GetAll()
    return activeRacesData
end

function ActiveRaces.Create(race)
    local raceId = race.id
    
    activeRacesData[raceId] = {
        id = race.id,
        name = race.name,
        category = race.category,
        maxPlayers = race.maxPlayers,
        laps = race.laps,
        rewardAmount = race.rewardAmount,
        rewardType = race.rewardType,
        timeLimit = race.timeLimit,
        startPosition = race.startPosition,
        startPositions = race.startPositions,
        checkpoints = race.checkpoints,
        status = 'waiting',
        startTime = nil,
        participants = {}
    }
    
    return activeRacesData[raceId]
end

function ActiveRaces.AddParticipant(raceId, userId, source, startPosition)
    local race = activeRacesData[raceId]
    if not race then return false end
    
    race.participants[userId] = {
        source = source,
        position = 1,
        checkpoints = 0,
        lap = 1,
        startTime = nil,
        startPosition = startPosition,
        finished = false,
        eliminated = false
    }
    
    return true
end

function ActiveRaces.RemoveParticipant(raceId, userId)
    local race = activeRacesData[raceId]
    if not race then return false end
    
    race.participants[userId] = nil
    return true
end

function ActiveRaces.GetParticipantsCount(raceId)
    local race = activeRacesData[raceId]
    if not race then return 0 end
    
    local count = 0
    for _ in pairs(race.participants) do
        count = count + 1
    end
    
    return count
end

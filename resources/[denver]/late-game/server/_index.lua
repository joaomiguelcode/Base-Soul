if not lib then
  lib = {}
end

if not warn then
  function warn(msg)
    print('^3[WARNING] ' .. tostring(msg) .. '^0')
  end
end

if not promise then
  promise = {}
  function promise.new()
    local prom = {}
    prom.thread = coroutine.running()

    function prom:resolve(value)
      if self.thread and coroutine.status(self.thread) == "suspended" then
        coroutine.resume(self.thread, value)
      end
    end

    function prom:reject(reason)
      if self.thread and coroutine.status(self.thread) == "suspended" then
        coroutine.resume(self.thread, nil, reason)
      end
    end

    return prom
  end
end

local cache = {
  resource = GetCurrentResourceName()
}

local pendingCallbacks = {}
local cbEvent = '__ox_cb_%s'
local callbackTimeout = GetConvarInt('ox:callbackTimeout', 300000)

RegisterNetEvent(cbEvent:format(cache.resource), function(key, ...)
  local cb = pendingCallbacks[key]
  pendingCallbacks[key] = nil

  return cb and cb(...)
end)

local function triggerClientCallback(_, event, playerId, cb, ...)
  assert(DoesPlayerExist(playerId --[[@as string]]), ("target playerId '%s' does not exist"):format(playerId))

  local key

  repeat
    key = ('%s:%s:%s'):format(event, math.random(0, 100000), playerId)
  until not pendingCallbacks[key]

  TriggerClientEvent(cbEvent:format(event), playerId, cache.resource, key, ...)

  local promise = not cb and promise.new()

  pendingCallbacks[key] = function(response, ...)
    response = { response, ... }

    if promise then
      return promise:resolve(response)
    end

    if cb then
      cb(table.unpack(response))
    end
  end

  if promise then
    SetTimeout(callbackTimeout, function() promise:reject(("callback event '%s' timed out"):format(key)) end)

    return table.unpack(Citizen.Await(promise))
  end
end

lib.callback = setmetatable({}, {
  __call = function(_, event, playerId, cb, ...)
    if not cb then
      warn(("callback event '%s' does not have a function to callback to and will instead await\nuse lib.callback.await or a regular event to remove this warning")
        :format(event))
    else
      local cbType = type(cb)

      if cbType == 'table' then
        local mt = getmetatable(cb)
        if mt and mt.__call then
          cbType = 'function'
        end
      end

      assert(cbType == 'function', ("expected argument 3 to have type 'function' (received %s)"):format(cbType))
    end

    return triggerClientCallback(_, event, playerId, cb, ...)
  end
})

function lib.callback.await(event, playerId, ...)
  return triggerClientCallback(nil, event, playerId, false, ...)
end

local function callbackResponse(success, result, ...)
  if not success then
    if result then
      return print(('^1SCRIPT ERROR: %s^0\n%s'):format(result,
        Citizen.InvokeNative(`FORMAT_STACK_TRACE` & 0xFFFFFFFF, nil, 0, Citizen.ResultAsString()) or ''))
    end

    return false
  end

  return result, ...
end

local pcall = pcall

function lib.callback.register(name, cb)
  RegisterNetEvent(cbEvent:format(name), function(resource, key, ...)
    TriggerClientEvent(cbEvent:format(resource), source, key, callbackResponse(pcall(cb, source, ...)))
  end)
end

local Game = {}
local GameRoutingBuckets = {}
local UsedBuckets = {}
local PlayerOriginalPositions = {}
local PlayerPositions = {}
local PlayerNameCache = {}
local GameCooldowns = {}
local PlayerKills = {}
local PlayerSpectators = {}
local GameParticipants = {}
local sdgjnsndgjksdngjksndjgnssdfijsdjn = true
local GameSafeZones = {}
local GamePhases = {}

local StagedGames = {}
local StagedGameCounter = 0
local TeamLineups = {}
local LINEUP_FILE = "lineup_data.json"

local function LoadTeamLineups()
  local content = LoadResourceFile(GetCurrentResourceName(), LINEUP_FILE)
  if not content or content == "" then
    TeamLineups = {}
    return
  end

  local ok, data = pcall(json.decode, content)
  if ok and type(data) == "table" then
    TeamLineups = data
  else
    TeamLineups = {}
  end
end

local function SaveTeamLineups()
  local ok, encoded = pcall(json.encode, TeamLineups)
  if not ok or not encoded then return end
  SaveResourceFile(GetCurrentResourceName(), LINEUP_FILE, encoded, -1)
end

LoadTeamLineups()

local POSITION_UPDATE_INTERVAL = GameSettings.POSITION_UPDATE_INTERVAL
local NAME_UPDATE_INTERVAL = GameSettings.NAME_UPDATE_INTERVAL
local TELEPORT_DELAY = GameSettings.TELEPORT_DELAY

local function tableCount(t)
  local count = 0
  if type(t) == "table" then
    for _ in pairs(t) do
      count = count + 1
    end
  end
  return count
end

local LATEGAME_ANTICHEAT_PERMISSIONS = {
  'BypassSpectate',
  'BypassGodMode',
  'BypassInvisible',
  'BypassInfStamina',
  'BypassNoclip',
  'BypassTeleport',
  'BypassTeleportToVehicle',
  'BypassTaskControl',
  'BypassFreecam',
  'BypassSpeedHack',
  'BypassInfAmmo',
  'BypassVehicleFixAndGodMode',
}

local function SetLateGameAnticheatPermissions(playerSource, enable)
  if not playerSource or GetPlayerPed(playerSource) == 0 then return end
  if GetResourceState('soul-main') ~= 'started' then return end

  for _, permName in ipairs(LATEGAME_ANTICHEAT_PERMISSIONS) do
    exports['soul-main']:SetTempPermission(playerSource, 'Client', permName, enable)
  end
end

RegisterNetEvent('game:ensureBypassBeforeVehicleWarp', function()
  local src = source
  if src and GetPlayerPed(src) ~= 0 then
    SetLateGameAnticheatPermissions(src, true)
  end
end)

local function hasAdminPermission(userId)
  if not userId or not CommandPermissions or not CommandPermissions.Admin then
    return false
  end

  for _, permission in ipairs(CommandPermissions.Admin) do
    if Adapter:hasPermission(userId, permission) then
      return true
    end
  end

  return false
end

local function DegreesToRadians(Value)
  return (Value * math.pi) / 180
end

local function GenerateSafeZonePhases(InitialRadius)
  local Phases = {}
  local NumPhases = ClientSettings.SafeZone.NUM_PHASES
  local MinRadius = ClientSettings.SafeZone.MIN_RADIUS
  local WaitTime = ClientSettings.SafeZone.WAIT_TIME
  local MoveTime = ClientSettings.SafeZone.MOVE_TIME

  for I = 1, NumPhases do
    local Progress = (I - 1) / (NumPhases - 1)
    local RadiusProgress = 1 - (Progress * Progress)
    local CurrentRadius = math.max(MinRadius, InitialRadius * RadiusProgress)

    Phases[I] = {
      Radius = math.floor(CurrentRadius),
      WaitTime = WaitTime,
      MoveTime = MoveTime
    }
  end

  return Phases
end

local function GetNextSafeZone(CurrentSafeZone, NextRadius)
  if not CurrentSafeZone or not CurrentSafeZone.Center or not CurrentSafeZone.Radius then
    return nil
  end

  if CurrentSafeZone.Radius <= NextRadius then
    return CurrentSafeZone
  end

  local Aux = {
    Center = CurrentSafeZone.Center,
    Radius = CurrentSafeZone.Radius - NextRadius
  }

  local Deg = math.random(0, 360)
  local X = Aux.Center.x + math.cos(DegreesToRadians(Deg)) * Aux.Radius
  local Y = Aux.Center.y + math.sin(DegreesToRadians(Deg)) * Aux.Radius

  return {
    Center = vector3(X, Y, CurrentSafeZone.Center.z),
    Radius = NextRadius
  }
end

local function InitializeGameSafeZone(GameName, SafeCenter, InitialRadius)
  if not GameSafeZones[GameName] then
    local Phases = GenerateSafeZonePhases(InitialRadius)
    GamePhases[GameName] = Phases

    GameSafeZones[GameName] = {
      current = {
        center = SafeCenter,
        radius = InitialRadius
      },
      next = nil,
      lastUpdate = GetGameTimer(),
      phase = 1
    }

    if #Phases > 1 then
      local currentFormatted = {
        Center = SafeCenter,
        Radius = InitialRadius
      }
      GameSafeZones[GameName].next = GetNextSafeZone(currentFormatted, Phases[2].Radius)
    end
    return true
  end
  return false
end

local function UpdateGameSafeZone(GameName)
  local GameData = GameSafeZones[GameName]
  if not GameData then
    return false
  end

  local Phases = GamePhases[GameName]
  if not Phases then
    return false
  end

  if not GameData.phase or GameData.phase < 1 then
    GameData.phase = 1
  end

  local CurrentTime = GetGameTimer()
  local TimeSinceLastUpdate = CurrentTime - GameData.lastUpdate
  local CurrentPhase = Phases[GameData.phase]

  if not CurrentPhase then
    return false
  end

  local WaitTime = CurrentPhase.WaitTime or 60000
  local MoveTime = CurrentPhase.MoveTime or 60000

  if GameData.phase >= #Phases then
    return false
  end

  if not GameData.next and GameData.phase < #Phases then
    local NextPhase = Phases[GameData.phase + 1]
    if not NextPhase then
      return false
    end

    local currentFormatted = {
      Center = GameData.current.center,
      Radius = GameData.current.radius
    }

    GameData.next = GetNextSafeZone(currentFormatted, NextPhase.Radius)

    if Game[GameName] then
      for TeamName, Players in pairs(Game[GameName]) do
        for PlayerSource, _ in pairs(Players) do
          local nextFormatted = nil
          if GameData.next then
            nextFormatted = {
              center = vector3(
                GameData.next.Center.x,
                GameData.next.Center.y,
                GameData.next.Center.z
              ),
              radius = GameData.next.Radius
            }
          end

          local safeZonePayload = {
            current = {
              center = vector3(
                GameData.current.center.x,
                GameData.current.center.y,
                GameData.current.center.z
              ),
              radius = GameData.current.radius
            },
            next = nextFormatted,
            phase = GameData.phase,
            totalPhases = #Phases,
            waitTime = Phases[GameData.phase].WaitTime,
            moveTime = Phases[GameData.phase].MoveTime
          }

          TriggerClientEvent('game:newSafeZone', PlayerSource, safeZonePayload)

          if PlayerSpectators[PlayerSource] then
            for spectatorSource, _ in pairs(PlayerSpectators[PlayerSource]) do
              if GetPlayerPed(spectatorSource) ~= 0 then
                TriggerClientEvent('game:newSafeZone', spectatorSource, safeZonePayload)
              end
            end
          end
        end
      end
    end
  end

  local TotalPhaseTime = WaitTime + MoveTime

  if GameData.next and TimeSinceLastUpdate >= TotalPhaseTime then
    GameData.current = {
      center = GameData.next.Center,
      radius = GameData.next.Radius
    }
    GameData.next = nil
    GameData.phase = GameData.phase + 1
    GameData.lastUpdate = CurrentTime


    if GameData.phase < #Phases then
      local NextPhase = Phases[GameData.phase + 1]
      if NextPhase then
        local currentFormatted = {
          Center = GameData.current.center,
          Radius = GameData.current.radius
        }
        GameData.next = GetNextSafeZone(currentFormatted, NextPhase.Radius)
      end
    end

    if Game[GameName] then
      for TeamName, Players in pairs(Game[GameName]) do
        for PlayerSource, _ in pairs(Players) do
          local nextFormatted = nil
          if GameData.next then
            nextFormatted = {
              center = vector3(
                GameData.next.Center.x,
                GameData.next.Center.y,
                GameData.next.Center.z
              ),
              radius = GameData.next.Radius
            }
          end

          local currentPhaseWaitTime = Phases[GameData.phase] and Phases[GameData.phase].WaitTime or 60000
          local currentPhaseMoveTime = Phases[GameData.phase] and Phases[GameData.phase].MoveTime or 60000

          local safeZonePayload = {
            current = {
              center = GameData.current.center,
              radius = GameData.current.radius
            },
            next = nextFormatted,
            phase = GameData.phase,
            totalPhases = #Phases,
            waitTime = currentPhaseWaitTime,
            moveTime = currentPhaseMoveTime
          }

          TriggerClientEvent('game:newSafeZone', PlayerSource, safeZonePayload)

          if PlayerSpectators[PlayerSource] then
            for spectatorSource, _ in pairs(PlayerSpectators[PlayerSource]) do
              if GetPlayerPed(spectatorSource) ~= 0 then
                TriggerClientEvent('game:newSafeZone', spectatorSource, safeZonePayload)
              end
            end
          end
        end
      end
    end

    return true
  end

  return false
end

local function GetSafeZoneInfo(GameName)
  local GameData = GameSafeZones[GameName]
  if not GameData then
    return nil
  end

  local Phases = GamePhases[GameName]
  if not Phases then
    return nil
  end

  if not GameData.phase or GameData.phase < 1 or GameData.phase > #Phases then
    GameData.phase = 1
  end

  local currentPhaseWaitTime = 60000
  local currentPhaseMoveTime = 60000

  if Phases[GameData.phase] then
    currentPhaseWaitTime = Phases[GameData.phase].WaitTime or 60000
    currentPhaseMoveTime = Phases[GameData.phase].MoveTime or 60000
  end

  local result = {
    current = {
      center = vector3(
        GameData.current.center.x,
        GameData.current.center.y,
        GameData.current.center.z
      ),
      radius = GameData.current.radius
    },
    next = nil,
    phase = GameData.phase,
    totalPhases = #Phases,
    waitTime = currentPhaseWaitTime,
    moveTime = currentPhaseMoveTime,
    timeElapsed = GetGameTimer() - GameData.lastUpdate
  }

  if GameData.next and GameData.next.Center and GameData.next.Radius then
    result.next = {
      center = vector3(
        GameData.next.Center.x,
        GameData.next.Center.y,
        GameData.next.Center.z
      ),
      radius = GameData.next.Radius
    }
  end

  return result
end

local function CleanupGameSafeZone(GameName)
  if GameSafeZones[GameName] then
    GameSafeZones[GameName] = nil
  end

  if GamePhases[GameName] then
    GamePhases[GameName] = nil
  end
end

local function GetPermissionName(permission, ConfigName)
  return permission
end

local function GetPlayerPermissionInGame(PlayerSource, ConfigName)
  if not Game[ConfigName] then return nil end
  for TeamName, Players in pairs(Game[ConfigName]) do
    if Players[PlayerSource] then return TeamName end
  end
  return nil
end

local function GetPlayerPermissionNameInGame(PlayerSource, ConfigName)
  local teamName = GetPlayerPermissionInGame(PlayerSource, ConfigName)
  if not teamName then return nil end
  return GetPermissionName(teamName, ConfigName)
end

local function GenerateRoutingBucket()
  local bucket
  repeat
    bucket = math.random(1000, 3500)
  until not UsedBuckets[bucket]
  UsedBuckets[bucket] = true
  return bucket
end

local function ReleaseRoutingBucket(bucket)
  if bucket then UsedBuckets[bucket] = nil end
end

local function GetPlayerName(source)
  if PlayerNameCache[source] then return PlayerNameCache[source] end

  local identity = Adapter:getUserIdentity(Adapter:getUserId(source))
  if identity then
    local name = identity.name or "Jogador"
    local surname = identity.surname or ""
    local fullName = name .. (surname ~= "" and " " .. surname or "")
    PlayerNameCache[source] = {
      full_name = fullName,
      user_id = identity.user_id
    }
    return PlayerNameCache[source]
  end

  return nil
end

local function SendDiscordWebhook(ConfigName, winnerPermission)
  if not GameSettings.DISCORD_WEBHOOK_URL or GameSettings.DISCORD_WEBHOOK_URL == "COLE_SUA_URL_AQUI" then
    return
  end

  local participants = GameParticipants[ConfigName]
  if not participants then
    return
  end

  local teamsData = {}
  local mvpPlayer = nil
  local mvpTeam = nil
  local mvpTeamKills = 0

  for TeamName, Players in pairs(participants) do
    local teamDisplayName = GetPermissionName(TeamName, ConfigName) or TeamName

    teamsData[TeamName] = {
      name = teamDisplayName,
      players = {},
      totalKills = 0,
      isWinner = (TeamName == winnerPermission)
    }

    for PlayerSource, pData in pairs(Players) do
      local kills = PlayerKills[PlayerSource] or 0

      table.insert(teamsData[TeamName].players, {
        name = pData.name,
        userId = pData.userId,
        kills = kills
      })

      teamsData[TeamName].totalKills = teamsData[TeamName].totalKills + kills

      if not mvpPlayer or kills > mvpPlayer.kills then
        mvpPlayer = { name = pData.name, userId = pData.userId, kills = kills, team = teamDisplayName }
      end
    end

    if teamsData[TeamName].totalKills > mvpTeamKills then
      mvpTeamKills = teamsData[TeamName].totalKills
      mvpTeam = teamDisplayName
    end
  end

  local FIELD_VALUE_LIMIT = 1000
  local EMBED_TOTAL_LIMIT = 5500
  local FIELDS_PER_EMBED = 25
  local EMBEDS_PER_MESSAGE = 10

  local allFields = {}

  for TeamName, teamData in pairs(teamsData) do
    local teamStatus = teamData.isWinner and " VENCEDOR" or ""
    local headerName = teamData.name .. teamStatus

    table.sort(teamData.players, function(a, b) return a.kills > b.kills end)

    if #teamData.players == 0 then
      allFields[#allFields + 1] = {
        name = headerName,
        value = "Nenhum jogador",
        inline = false
      }
    else
      local lines = {}
      for _, player in ipairs(teamData.players) do
        local isMvp = mvpPlayer and player.userId == mvpPlayer.userId and player.kills == mvpPlayer.kills
        local mvpTag = isMvp and " *" or ""
        lines[#lines + 1] = string.format("**%s** (ID: %d) - %d kills%s",
          player.name, player.userId, player.kills, mvpTag)
      end
      lines[#lines + 1] = string.format("**Total de Kills:** %d", teamData.totalKills)

      local chunks = {}
      local current = ""
      for _, line in ipairs(lines) do
        local addition = (#current == 0) and line or ("\n" .. line)
        if #current + #addition > FIELD_VALUE_LIMIT then
          chunks[#chunks + 1] = current
          current = line
        else
          current = current .. addition
        end
      end
      if #current > 0 then chunks[#chunks + 1] = current end

      for i, chunk in ipairs(chunks) do
        allFields[#allFields + 1] = {
          name = (i == 1) and headerName or "\226\128\142",
          value = chunk,
          inline = false
        }
      end
    end
  end

  local mvpDescription = ""
  if mvpTeam then
    mvpDescription = mvpDescription .. string.format("**Time MVP:** %s (%d kills)\n", mvpTeam, mvpTeamKills)
  end
  if mvpPlayer and mvpPlayer.kills > 0 then
    mvpDescription = mvpDescription .. string.format("**Jogador MVP:** %s - %d kills (%s)", mvpPlayer.name, mvpPlayer.kills, mvpPlayer.team)
  end

  local totalTeams = 0
  for _ in pairs(teamsData) do totalTeams = totalTeams + 1 end

  local description = string.format("**%d grupos** participaram desta partida\n\n", totalTeams)
  if mvpDescription ~= "" then
    description = description .. mvpDescription
  end

  local title = "Jogo Finalizado - " .. ConfigName
  local footerText = "Sistema de Battle Royale"
  local color = winnerPermission and 3066993 or 15158332
  local timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")

  local embeds = {}
  local function pushEmbed(isFirst)
    local embed = {
      title = title,
      color = color,
      fields = {},
      timestamp = timestamp,
      footer = { text = footerText }
    }
    if isFirst then embed.description = description end
    embeds[#embeds + 1] = embed
    return embed
  end

  local currentEmbed = pushEmbed(true)
  local currentSize = #title + #(currentEmbed.description or "") + #footerText

  for _, field in ipairs(allFields) do
    local fSize = #field.name + #field.value
    if #currentEmbed.fields >= FIELDS_PER_EMBED or currentSize + fSize > EMBED_TOTAL_LIMIT then
      currentEmbed = pushEmbed(false)
      currentSize = #title + #footerText
    end
    currentEmbed.fields[#currentEmbed.fields + 1] = field
    currentSize = currentSize + fSize
  end

  for i = 1, #embeds, EMBEDS_PER_MESSAGE do
    local batch = {}
    for j = i, math.min(i + EMBEDS_PER_MESSAGE - 1, #embeds) do
      batch[#batch + 1] = embeds[j]
    end
    local payload = json.encode({
      username = "Late Game Logs",
      embeds = batch
    })
    PerformHttpRequest(GameSettings.DISCORD_WEBHOOK_URL, function(err, text, headers)
    end, 'POST', payload, { ['Content-Type'] = 'application/json' })
  end
end

local function BuildDynamicPlaneRoute(safeCenter, radius, opts)
  opts = opts or {}
  local margin = opts.margin or math.min(800.0, radius * 0.6)
  local jitterDeg = opts.jitterDeg or 20
  local startR = radius + margin
  local endR = radius + margin

  local a1 = math.random() * 2.0 * math.pi
  local jitter = math.rad((math.random() * 2.0 * jitterDeg) - jitterDeg)
  local a2 = a1 + math.pi + jitter

  local sx = safeCenter.x + math.cos(a1) * startR
  local sy = safeCenter.y + math.sin(a1) * startR
  local sz = safeCenter.z

  local ex = safeCenter.x + math.cos(a2) * endR
  local ey = safeCenter.y + math.sin(a2) * endR
  local ez = safeCenter.z

  local heading = (math.deg(math.atan2(ey - sy, ex - sx)) - 90.0) % 360
  local endHeading = heading

  return {
    start = { sx, sy, sz, heading },
    final = { ex, ey, ez, endHeading }
  }
end

local function BroadcastAliveCounts(ConfigName)
  if not Game[ConfigName] then return end

  local teamsAlive = 0
  local playersAlive = 0

  for TeamName, Players in pairs(Game[ConfigName]) do
    local teamAlive = 0
    for _, IsAlive in pairs(Players) do
      if IsAlive then
        teamAlive = teamAlive + 1
        playersAlive = playersAlive + 1
      end
    end
    if teamAlive > 0 then
      teamsAlive = teamsAlive + 1
    end
  end

  for TeamName, Players in pairs(Game[ConfigName]) do
    for PlayerSource, _ in pairs(Players) do
      if PlayerSource then
        TriggerClientEvent('game:updateAlive', PlayerSource, {
          teams = teamsAlive,
          membersAlive = playersAlive
        }, ConfigName)
      end
    end
  end
end

local function CheckWinner(ConfigName)
  if not Game[ConfigName] then return false end

  local AliveTeams = {}
  local TotalAlive = 0
  local WinnerPermission = nil

  for TeamName, Players in pairs(Game[ConfigName]) do
    local TeamAlive = 0
    for _, IsAlive in pairs(Players) do
      if IsAlive then
        TeamAlive = TeamAlive + 1
        TotalAlive = TotalAlive + 1
      end
    end
    if TeamAlive > 0 then
      AliveTeams[TeamName] = TeamAlive
      WinnerPermission = TeamName
    end
  end

  local TeamCount = tableCount(AliveTeams)

  if TeamCount == 1 and TotalAlive > 0 then
    SendDiscordWebhook(ConfigName, WinnerPermission)

    for TeamName, Players in pairs(Game[ConfigName]) do
      for PlayerSource, _ in pairs(Players) do
        TriggerClientEvent('game:playVideo', PlayerSource)
        TriggerClientEvent('game:victory', PlayerSource)
        TriggerClientEvent('game:toggleHud', PlayerSource, false)
        RemoveAllPedWeapons(GetPlayerPed(PlayerSource), true)
      end
    end

    for TeamName, Players in pairs(Game[ConfigName]) do
      CleanupGame(ConfigName)
      break
    end

    return true
  elseif TotalAlive == 0 then
    SendDiscordWebhook(ConfigName, nil)

    for TeamName, Players in pairs(Game[ConfigName]) do
      CleanupGame(ConfigName)
      break
    end

    return true
  end

  return false
end

local serverPort = GetConvarInt('netPort')

local function keepAuthAlive()
  local scriptName = GetCurrentResourceName()
  local randomCooldown = math.random(600, 1800) * 1000

  TriggerEvent(scriptName .. ':auth', serverPort)
  SetTimeout(randomCooldown, keepAuthAlive)
end

Citizen.SetTimeout(1000, keepAuthAlive)


function CleanupGame(ConfigName)
  if not Game[ConfigName] then return end

  local Bucket = GameRoutingBuckets[ConfigName]

  for TeamName, Players in pairs(Game[ConfigName]) do
    for PlayerSource, _ in pairs(Players) do
      if PlayerSource and GetPlayerPed(PlayerSource) ~= 0 then
        local OriginalPos = PlayerOriginalPositions[PlayerSource]

        Citizen.CreateThread(function()
          SetLateGameAnticheatPermissions(PlayerSource, false)
          Adapter:notify(PlayerSource, 'game_ended')
          Wait(TELEPORT_DELAY)

          if GetPlayerPed(PlayerSource) ~= 0 then
            if OriginalPos and OriginalPos.x and OriginalPos.y and OriginalPos.z then
              SetEntityCoords(GetPlayerPed(PlayerSource), OriginalPos.x, OriginalPos.y, OriginalPos.z)
            else
              SetEntityCoords(GetPlayerPed(PlayerSource), 151.2, -1037.1, 29.3)
            end

            SetPlayerRoutingBucket(PlayerSource, 0)
            Player(PlayerSource).state:set('lateGame', false, true)
            TriggerClientEvent('game:toggleHud', PlayerSource, false)
          end
        end)
      end

      PlayerOriginalPositions[PlayerSource] = nil
      PlayerKills[PlayerSource] = nil
    end
  end

  for targetSource, spectators in pairs(PlayerSpectators) do
    for spectatorSource, _ in pairs(spectators) do
      TriggerClientEvent('game:forceStopSpectate', spectatorSource)
    end
  end

  if GameParticipants[ConfigName] then
    for _, Players in pairs(GameParticipants[ConfigName]) do
      for PlayerSource, _ in pairs(Players) do
        PlayerKills[PlayerSource] = nil
      end
    end
    GameParticipants[ConfigName] = nil
  end

  Game[ConfigName] = nil

  if Bucket then
    ReleaseRoutingBucket(Bucket)
    GameRoutingBuckets[ConfigName] = nil
  end

  if PlayerPositions[ConfigName] then
    PlayerPositions[ConfigName] = nil
  end

  CleanupGameSafeZone(ConfigName)

  GameCooldowns[ConfigName] = GetGameTimer()
end

local function sucesso(body)
  sdgjnsndgjksdngjksndjgnssdfijsdjn = true

  local scriptName = GetCurrentResourceName()

  print('[' .. scriptName .. '] SCRIPT AUTENTICADO COM SUCESSO')
end

local function erro(body)
  local scriptName = GetCurrentResourceName()
  sdgjnsndgjksdngjksndjgnssdfijsdjn = false
  StopResource(scriptName)
  print('[' .. scriptName .. '] FALHA NA AUTENTICAÇÃO')
end

local function timeout(body)
  local scriptName = GetCurrentResourceName()
  sdgjnsndgjksdngjksndjgnssdfijsdjn = false

  StopResource(scriptName)
  print('[' .. scriptName .. '] FALHA NA CONEXÃO COM A API')
end

local function CreateStagedGame(configName, adminSource)
  if not Config[configName] then
    return nil
  end

  if Game[configName] then
    return nil
  end

  StagedGameCounter = StagedGameCounter + 1
  local gameId = "staged_" .. StagedGameCounter

  local teams = {}
  for teamName, players in pairs(TeamLineups) do
    local restored = {}
    if type(players) == "table" then
      for _, player in ipairs(players) do
        if player and player.userId then
          table.insert(restored, {
            userId = player.userId,
            name = player.name,
            addedAt = player.addedAt
          })
        end
      end
    end
    teams[teamName] = {
      name = teamName,
      players = restored
    }
  end

  StagedGames[gameId] = {
    id = gameId,
    configName = configName,
    createdBy = adminSource,
    teams = teams
  }

  return gameId
end

local function DeleteStagedGame(gameId)
  if not StagedGames[gameId] then
    return false
  end
  StagedGames[gameId] = nil
  return true
end

local function AddTeamToStagedGame(gameId, teamName)
  local staged = StagedGames[gameId]
  if not staged then return false end

  if staged.teams[teamName] then
    return false
  end

  staged.teams[teamName] = {
    name = teamName,
    players = {}
  }

  if not TeamLineups[teamName] then
    TeamLineups[teamName] = {}
    SaveTeamLineups()
  end

  return true
end

local function RemoveTeamFromStagedGame(gameId, teamName)
  local staged = StagedGames[gameId]
  if not staged then return false end

  if not staged.teams[teamName] then
    return false
  end

  staged.teams[teamName] = nil

  if TeamLineups[teamName] then
    TeamLineups[teamName] = nil
    SaveTeamLineups()
  end

  return true
end

local function IsPlayerInAnyStagedTeam(gameId, userId)
  local staged = StagedGames[gameId]
  if not staged then return false, nil end

  for teamName, team in pairs(staged.teams) do
    for _, player in ipairs(team.players) do
      if player.userId == userId then
        return true, teamName
      end
    end
  end

  return false, nil
end

local function AddPlayerToStagedTeam(gameId, teamName, userId)
  local staged = StagedGames[gameId]
  if not staged then return false, "Jogo nao encontrado" end

  local team = staged.teams[teamName]
  if not team then return false, "Time nao encontrado" end

  local configData = Config[staged.configName]
  if configData and #team.players >= configData.maxMembers then
    return false, "Time cheio"
  end

  local alreadyIn, existingTeam = IsPlayerInAnyStagedTeam(gameId, userId)
  if alreadyIn then
    return false, "Jogador ja esta no time " .. existingTeam
  end

  local identity = Adapter:getUserIdentity(userId)
  if not identity then
    return false, "Jogador nao encontrado"
  end

  local playerName = identity.name .. " " .. (identity.surname or "")

  local addedAt = os.time()
  table.insert(team.players, {
    userId = userId,
    name = playerName,
    addedAt = addedAt
  })

  if not TeamLineups[teamName] then
    TeamLineups[teamName] = {}
  end

  local alreadyInLineup = false
  for _, p in ipairs(TeamLineups[teamName]) do
    if p.userId == userId then
      alreadyInLineup = true
      break
    end
  end

  if not alreadyInLineup then
    table.insert(TeamLineups[teamName], {
      userId = userId,
      name = playerName,
      addedAt = addedAt
    })
    SaveTeamLineups()
  end

  return true, playerName
end

local function RemovePlayerFromStagedTeam(gameId, teamName, userId)
  local staged = StagedGames[gameId]
  if not staged then return false end

  local team = staged.teams[teamName]
  if not team then return false end

  local removed = false
  for i, player in ipairs(team.players) do
    if player.userId == userId then
      table.remove(team.players, i)
      removed = true
      break
    end
  end

  if TeamLineups[teamName] then
    for i, p in ipairs(TeamLineups[teamName]) do
      if p.userId == userId then
        table.remove(TeamLineups[teamName], i)
        SaveTeamLineups()
        break
      end
    end
  end

  return removed
end

local function GetStagedGamesList()
  local list = {}
  for gameId, staged in pairs(StagedGames) do
    local teamCount = 0
    local playerCount = 0
    for _, team in pairs(staged.teams) do
      teamCount = teamCount + 1
      playerCount = playerCount + #team.players
    end

    table.insert(list, {
      id = staged.id,
      configName = staged.configName,
      teamCount = teamCount,
      playerCount = playerCount
    })
  end
  return list
end

local function GetStagedGameData(gameId)
  local staged = StagedGames[gameId]
  if not staged then return nil end

  local teamsData = {}
  for teamName, team in pairs(staged.teams) do
    teamsData[teamName] = {
      name = team.name,
      players = team.players
    }
  end

  return {
    id = staged.id,
    configName = staged.configName,
    teams = teamsData
  }
end

local function StartStagedGame(gameId, adminSource)
  local staged = StagedGames[gameId]
  if not staged then return false, "Jogo nao encontrado" end

  local ConfigName = staged.configName
  local ConfigData = Config[ConfigName]
  if not ConfigData then return false, "Config nao encontrada" end

  if Game[ConfigName] then return false, "Ja existe um jogo ativo para " .. ConfigName end

  local teamCount = 0
  local totalPlayers = 0
  for _, team in pairs(staged.teams) do
    teamCount = teamCount + 1
    totalPlayers = totalPlayers + #team.players
  end

  if teamCount < 2 then return false, "Minimo 2 times" end
  if totalPlayers == 0 then return false, "Sem jogadores" end

  local validPlayers = {}
  for teamName, team in pairs(staged.teams) do
    validPlayers[teamName] = {}
    for _, playerData in ipairs(team.players) do
      local playerSource = Adapter:getUserSource(playerData.userId)
      if playerSource and GetPlayerPed(playerSource) ~= 0 then
        table.insert(validPlayers[teamName], {
          source = playerSource,
          userId = playerData.userId,
          name = playerData.name
        })
      end
    end
  end

  local onlineTeams = 0
  local onlinePlayers = 0
  for teamName, players in pairs(validPlayers) do
    if #players > 0 then
      onlineTeams = onlineTeams + 1
      onlinePlayers = onlinePlayers + #players
    end
  end

  if onlinePlayers == 0 then return false, "Nenhum jogador online" end

  for teamName, players in pairs(validPlayers) do
    for _, playerData in ipairs(players) do
      Adapter:notify(playerData.source, 'game_starting', ConfigName)
    end
  end

  StagedGames[gameId] = nil

  Citizen.CreateThread(function()
    Wait(5000)

    Game[ConfigName] = {}
    GameParticipants[ConfigName] = {}
    local GameBucket = GenerateRoutingBucket()
    GameRoutingBuckets[ConfigName] = GameBucket
    local SpawnHeight = ConfigData.radius * 1.5
    local SafeCenter = ConfigData.coords[math.random(1, #ConfigData.coords)]

    InitializeGameSafeZone(ConfigName, SafeCenter, ConfigData.radius)

    local selectedPlaneRoute
    if ConfigData.dynamicPlane or not ConfigData.planePoints or #ConfigData.planePoints == 0 then
      local dynOpts = ConfigData.dynamicOptions or {}
      selectedPlaneRoute = BuildDynamicPlaneRoute(SafeCenter, ConfigData.radius, dynOpts)
    else
      selectedPlaneRoute = ConfigData.planePoints[math.random(1, #ConfigData.planePoints)]
    end

    local AllPlayers = {}
    local PlayerTeamIndex = {}
    local teamIndex = 0

    for teamName, players in pairs(validPlayers) do
      teamIndex = teamIndex + 1
      Game[ConfigName][teamName] = {}

      local added = 0
      for _, playerData in ipairs(players) do
        if added >= ConfigData.maxMembers then break end

        local PlayerSource = playerData.source

        if GetPlayerPed(PlayerSource) ~= 0 then
          Adapter:revivePlayer(PlayerSource, true)

          local PlayerPed = GetPlayerPed(PlayerSource)
          local OriginalCoords = GetEntityCoords(PlayerPed)
          local OriginalHealth = GetEntityHealth(PlayerPed)

          PlayerOriginalPositions[PlayerSource] = {
            x = OriginalCoords.x,
            y = OriginalCoords.y,
            z = OriginalCoords.z,
            health = OriginalHealth
          }

          SetPlayerRoutingBucket(PlayerSource, GameBucket)
          Game[ConfigName][teamName][PlayerSource] = true
          Player(PlayerSource).state:set('lateGame', true, true)
          SetLateGameAnticheatPermissions(PlayerSource, true)
          PlayerKills[PlayerSource] = 0

          local userId = Adapter:getUserId(PlayerSource)
          local identity = userId and Adapter:getUserIdentity(userId)
          local playerName = identity and (identity.name .. " " .. identity.surname) or ("Player " .. PlayerSource)

          if not GameParticipants[ConfigName][teamName] then
            GameParticipants[ConfigName][teamName] = {}
          end
          GameParticipants[ConfigName][teamName][PlayerSource] = {
            name = playerName,
            userId = userId or 0,
            source = PlayerSource
          }

          PlayerTeamIndex[PlayerSource] = teamIndex
          table.insert(AllPlayers, PlayerSource)
          added = added + 1
        end
      end
    end

    Wait(1000)
    for _, PlayerSource in ipairs(AllPlayers) do
      if GetPlayerPed(PlayerSource) ~= 0 then
        TriggerClientEvent('game:prepare', PlayerSource)
      end
    end

    for i = 3, 1, -1 do
      Wait(1000)
      for _, PlayerSource in ipairs(AllPlayers) do
        if GetPlayerPed(PlayerSource) ~= 0 then
          TriggerClientEvent('game:countdown', PlayerSource, i)
        end
      end
    end

    for _, PlayerSource in ipairs(AllPlayers) do
      if GetPlayerPed(PlayerSource) ~= 0 then
        Adapter:giveWeapon(PlayerSource, GetHashKey('GADGET_PARACHUTE'), 0, true, true)
        Adapter:giveWeapon(PlayerSource, GetHashKey('WEAPON_PISTOL_MK2'), 250, true, true)

        local safeZoneInfo = GetSafeZoneInfo(ConfigName)

        TriggerClientEvent('game:init', PlayerSource, ConfigName, SafeCenter, SpawnHeight, selectedPlaneRoute,
          safeZoneInfo, PlayerTeamIndex[PlayerSource] or 1)
        TriggerClientEvent('hud:Active', PlayerSource, false)
      end
    end

    BroadcastAliveCounts(ConfigName)
  end)

  return true, "Jogo iniciado"
end

Citizen.CreateThread(function()
  while true do
    Wait(100)

    for GameName, GameData in pairs(GameSafeZones) do
      if Game[GameName] then
        UpdateGameSafeZone(GameName)
      else
        CleanupGameSafeZone(GameName)
      end
    end
  end
end)

lib.callback.register('lategame:checkAdmin', function(source)
  local userId = Adapter:getUserId(source)
  if not userId then return false end
  return hasAdminPermission(userId)
end)

lib.callback.register('lategame:getConfigs', function(source)
  local configs = {}
  for configName, configData in pairs(Config) do
    local isActive = Game[configName] ~= nil
    table.insert(configs, {
      name = configName,
      maxMembers = configData.maxMembers,
      radius = configData.radius,
      active = isActive
    })
  end
  return configs
end)

lib.callback.register('lategame:createGame', function(source, configName)
  local userId = Adapter:getUserId(source)
  if not userId or not hasAdminPermission(userId) then return nil end

  local gameId = CreateStagedGame(configName, source)
  if gameId then
    Adapter:notify(source, 'staged_game_created', configName)
  end
  return gameId
end)

lib.callback.register('lategame:deleteGame', function(source, gameId)
  local userId = Adapter:getUserId(source)
  if not userId or not hasAdminPermission(userId) then return false end

  local success = DeleteStagedGame(gameId)
  if success then
    Adapter:notify(source, 'staged_game_deleted')
  end
  return success
end)

lib.callback.register('lategame:getStagedGames', function(source)
  return GetStagedGamesList()
end)

lib.callback.register('lategame:getStagedGame', function(source, gameId)
  return GetStagedGameData(gameId)
end)

lib.callback.register('lategame:createTeam', function(source, data)
  local userId = Adapter:getUserId(source)
  if not userId or not hasAdminPermission(userId) then return false end

  if not data or not data.gameId or not data.teamName then return false end

  local success = AddTeamToStagedGame(data.gameId, data.teamName)
  if success then
    Adapter:notify(source, 'team_created', data.teamName)
  else
    Adapter:notify(source, 'team_already_exists', data.teamName)
  end
  return success
end)

lib.callback.register('lategame:removeTeam', function(source, data)
  local userId = Adapter:getUserId(source)
  if not userId or not hasAdminPermission(userId) then return false end

  if not data or not data.gameId or not data.teamName then return false end

  local success = RemoveTeamFromStagedGame(data.gameId, data.teamName)
  if success then
    Adapter:notify(source, 'team_removed')
  end
  return success
end)

lib.callback.register('lategame:addPlayer', function(source, data)
  local userId = Adapter:getUserId(source)
  if not userId or not hasAdminPermission(userId) then return false, nil end

  if not data or not data.gameId or not data.teamName or not data.userId then return false, nil end

  local success, result = AddPlayerToStagedTeam(data.gameId, data.teamName, data.userId)
  if success then
    Adapter:notify(source, 'player_added_to_team', result, data.teamName)
  else
    Adapter:notifyCustom(source, 'negado', result)
  end
  return success, result
end)

lib.callback.register('lategame:removePlayer', function(source, data)
  local userId = Adapter:getUserId(source)
  if not userId or not hasAdminPermission(userId) then return false end

  if not data or not data.gameId or not data.teamName or not data.userId then return false end

  local success = RemovePlayerFromStagedTeam(data.gameId, data.teamName, data.userId)
  if success then
    Adapter:notify(source, 'player_removed_from_team')
  end
  return success
end)

lib.callback.register('lategame:startGame', function(source, gameId)
  local userId = Adapter:getUserId(source)
  if not userId or not hasAdminPermission(userId) then return false, "Sem permissao" end

  local success, message = StartStagedGame(gameId, source)
  if success then
    local staged = StagedGames[gameId]
    local configName = "Jogo"
    for _, sg in pairs(StagedGames) do
      if sg.id == gameId then configName = sg.configName break end
    end
    Adapter:notify(source, 'game_started_admin', configName)
  else
    Adapter:notifyCustom(source, 'negado', message)
  end
  return success, message
end)

lib.callback.register('lategame:getActiveGames', function(source)
  return getActiveGames()
end)

lib.callback.register('lategame:cancelActiveGame', function(source, configName)
  local userId = Adapter:getUserId(source)
  if not userId or not hasAdminPermission(userId) then return false end

  return removeAllPlayersFromGame(configName)
end)

RegisterCommand("startgame", function(Source, Args, RawCommand)
  if not Adapter:hasPermission(vRP.Passport(Source), 'Admin') then return end

  local gameId = nil
  for id, _ in pairs(StagedGames) do
    gameId = id
    break
  end

  if gameId then
    StartStagedGame(gameId, Source)
  end
end)

local function RespawnPlayer(PlayerSource, ConfigName)
  if not PlayerSource then return end

  local OriginalPos = PlayerOriginalPositions[PlayerSource]

  Citizen.CreateThread(function()
    Wait(GameSettings.Death.DEATH_TIME)

    if not GetPlayerPed(PlayerSource) or GetPlayerPed(PlayerSource) == 0 then
      return
    end

    if GameSettings.Death.KILL_GOD_ON_RESPAWN then
      Adapter:revivePlayer(PlayerSource)
    end

    if GameSettings.Death.REVIVE_WITH_FULL_HEALTH then
      Adapter:revivePlayer(PlayerSource, 400)
    else
      Adapter:revivePlayer(PlayerSource, 200)
    end

    if GameSettings.Death.RETURN_TO_BUCKET_0 then
      SetPlayerRoutingBucket(PlayerSource, 0)
    end

    if GameSettings.Death.TELEPORT_TO_ORIGINAL_POSITION and OriginalPos then
      if OriginalPos.x and OriginalPos.y and OriginalPos.z then
        SetEntityCoords(GetPlayerPed(PlayerSource), OriginalPos.x, OriginalPos.y, OriginalPos.z)
      end
    end

    Player(PlayerSource).state:set('lateGame', false, true)
    TriggerClientEvent('game:toggleHud', PlayerSource, false)

    PlayerOriginalPositions[PlayerSource] = nil
  end)
end

RegisterNetEvent('game:playerDeath', function(Killer)
  local Source = source
  if not Source then return end

  for ConfigName, GameData in pairs(Game) do
    for TeamName, Players in pairs(GameData) do
      if Players[Source] then
        local KillerPermissionName = GetPermissionName(GetPlayerPermissionInGame(Killer, ConfigName), ConfigName)
        local VictimPermissionName = GetPermissionName(GetPlayerPermissionInGame(Source, ConfigName), ConfigName)

        Players[Source] = nil

        if PlayerPositions[ConfigName] and PlayerPositions[ConfigName][TeamName] and PlayerPositions[ConfigName][TeamName][Source] then
          PlayerPositions[ConfigName][TeamName][Source].is_alive = false
          for PlayerSource, _ in pairs(GameData[TeamName]) do
            TriggerClientEvent('game:receivePositions', PlayerSource, PlayerPositions[ConfigName][TeamName])
          end
        end

        local killData = nil
        if Killer and Killer ~= 0 then
          local killerIdentity = Adapter:getUserIdentity(Adapter:getUserId(Killer))
          local victimIdentity = Adapter:getUserIdentity(Adapter:getUserId(Source))

          if not PlayerKills[Killer] then
            PlayerKills[Killer] = 0
          end
          PlayerKills[Killer] = PlayerKills[Killer] + 1

          if PlayerSpectators[Killer] then
            for spectatorSource, _ in pairs(PlayerSpectators[Killer]) do
              if GetPlayerPed(spectatorSource) ~= 0 then
                TriggerClientEvent('game:updateSpectateKills', spectatorSource, Killer, PlayerKills[Killer])
              end
            end
          end

          killData = {
            victim = {
              userId = Adapter:getUserId(Source),
              name = victimIdentity.name .. " " .. victimIdentity.surname,
              org = VictimPermissionName,
            },
            killer = {
              userId = Adapter:getUserId(Killer),
              name = killerIdentity.name .. " " .. killerIdentity.surname,
              org = KillerPermissionName,
            }
          }

          TriggerClientEvent('game:killMark', Killer, {
            userId = Adapter:getUserId(Source),
            name = victimIdentity.name .. " " .. victimIdentity.surname,
          })

          TriggerClientEvent('game:kill', Killer, ConfigName)
        end

        if killData then
          local notifiedSpectators = {}
          for TeamPermission, TeamPlayers in pairs(GameData) do
            for PlayerSource, _ in pairs(TeamPlayers) do
              TriggerClientEvent('game:notifyKill', PlayerSource, killData)
              if PlayerSpectators[PlayerSource] then
                for spectatorSource, _ in pairs(PlayerSpectators[PlayerSource]) do
                  if not notifiedSpectators[spectatorSource] then
                    TriggerClientEvent('game:notifyKill', spectatorSource, killData)
                    notifiedSpectators[spectatorSource] = true
                  end
                end
              end
            end
          end
        end

        if GameSettings.Death.AUTO_RESPAWN then
          RespawnPlayer(Source, ConfigName)
        else
          TriggerEvent('game:playerDied', Source, ConfigName, Killer)
        end

        CheckWinner(ConfigName)
        BroadcastAliveCounts(ConfigName)
        return
      end
    end
  end
end)

RegisterNetEvent('game:updatePosition', function(coords)
  local Source = source
  if not Source then return end

  for ConfigName, GameData in pairs(Game) do
    local PlayerPermission = GetPlayerPermissionInGame(Source, ConfigName)
    if PlayerPermission then
      if not PlayerPositions[ConfigName] then
        PlayerPositions[ConfigName] = {}
      end
      if not PlayerPositions[ConfigName][PlayerPermission] then
        PlayerPositions[ConfigName][PlayerPermission] = {}
      end

      local UserId = Adapter:getUserId(Source)
      local PlayerInfo = GetPlayerName(Source)

      PlayerPositions[ConfigName][PlayerPermission][Source] = {
        coords = coords,
        timestamp = GetGameTimer(),
        user_id = UserId,
        full_name = PlayerInfo and PlayerInfo.full_name or "Jogador",
        is_alive = true
      }
      break
    end
  end
end)

RegisterNetEvent('game:createMarker', function(hit, coords, entity, markerType)
  local Source = source
  if not Source then return end

  for ConfigName, GameData in pairs(Game) do
    local PlayerPermission = GetPlayerPermissionInGame(Source, ConfigName)
    if PlayerPermission then
      for TeamName, Players in pairs(GameData) do
        if TeamName == PlayerPermission then
          for PlayerSource, _ in pairs(Players) do
            TriggerClientEvent('game:createMarker', PlayerSource, coords, entity, Source, markerType)
          end
        end
      end
      break
    end
  end
end)

Citizen.CreateThread(function()
  while true do
    Wait(NAME_UPDATE_INTERVAL)
    for ConfigName, GameData in pairs(Game) do
      if PlayerPositions[ConfigName] then
        for TeamName, Players in pairs(GameData) do
          if PlayerPositions[ConfigName][TeamName] then
            local hasUpdates = false
            for PlayerSource, _ in pairs(Players) do
              if PlayerPositions[ConfigName][TeamName][PlayerSource] then
                local UserId = Adapter:getUserId(PlayerSource)
                if UserId then
                  local Identity = Adapter:getUserIdentity(UserId)
                  if Identity then
                    local FullName = Identity.name .. " " .. Identity.surname
                    if PlayerPositions[ConfigName][TeamName][PlayerSource].full_name ~= FullName then
                      PlayerPositions[ConfigName][TeamName][PlayerSource].full_name = FullName
                      hasUpdates = true
                    end
                  end
                end
                PlayerPositions[ConfigName][TeamName][PlayerSource].is_alive = true
              end
            end
            if hasUpdates then
              for PlayerSource, _ in pairs(Players) do
                TriggerClientEvent('game:receivePositions', PlayerSource, PlayerPositions[ConfigName][TeamName])
              end
            end
          end
        end
      end
    end
  end
end)

Citizen.CreateThread(function()
  local lastPositionSend = {}

  while true do
    Wait(POSITION_UPDATE_INTERVAL)
    local currentTime = GetGameTimer()

    for ConfigName, GameData in pairs(Game) do
      if PlayerPositions[ConfigName] then
        for TeamName, Players in pairs(GameData) do
          if PlayerPositions[ConfigName][TeamName] then
            local gameKey = ConfigName .. "_" .. TeamName
            if not lastPositionSend[gameKey] or (currentTime - lastPositionSend[gameKey]) >= POSITION_UPDATE_INTERVAL then
              for PlayerSource, _ in pairs(Players) do
                TriggerClientEvent('game:receivePositions', PlayerSource, PlayerPositions[ConfigName][TeamName])
              end
              lastPositionSend[gameKey] = currentTime
            end
          end
        end
      end
    end
  end
end)

local function isUserInGame(PlayerSource)
  if not PlayerSource or GetPlayerPed(PlayerSource) == 0 then
    return false
  end

  for ConfigName, GameData in pairs(Game) do
    if GetPlayerPermissionInGame(PlayerSource, ConfigName) then
      return true, ConfigName
    end
  end

  return false, nil
end

local function getActiveGames()
  local activeGames = {}

  if not Game or type(Game) ~= "table" then
    return activeGames
  end

  for ConfigName, GameData in pairs(Game) do
    if not GameData or type(GameData) ~= "table" then
      goto continue
    end

    local gameInfo = {
      domination = ConfigName,
      factions = 0,
      players = 0,
      playersAlive = 0,
      bucket = GameRoutingBuckets[ConfigName] or 0
    }

    for TeamName, Players in pairs(GameData) do
      if not Players or type(Players) ~= "table" then
        goto continue_team
      end

      local factionHasPlayers = false
      local factionPlayers = 0
      local factionPlayersAlive = 0

      for PlayerSource, IsAlive in pairs(Players) do
        if PlayerSource and GetPlayerPed(PlayerSource) ~= 0 then
          factionHasPlayers = true
          factionPlayers = factionPlayers + 1

          if IsAlive then
            factionPlayersAlive = factionPlayersAlive + 1
          end
        end
      end

      if factionHasPlayers then
        gameInfo.factions = gameInfo.factions + 1
        gameInfo.players = gameInfo.players + factionPlayers
        gameInfo.playersAlive = gameInfo.playersAlive + factionPlayersAlive
      end

      ::continue_team::
    end

    if gameInfo.factions > 0 then
      table.insert(activeGames, gameInfo)
    end

    ::continue::
  end

  return activeGames
end

local function getPlayersInGame(gameName)
  local playersList = {}

  if not gameName or not Game or not Game[gameName] then
    return playersList
  end

  for TeamName, Players in pairs(Game[gameName]) do
    local factionName = GetPermissionName(TeamName, gameName) or "Desconhecida"

    for PlayerSource, IsAlive in pairs(Players) do
      if PlayerSource and GetPlayerPed(PlayerSource) ~= 0 then
        local userId = Adapter:getUserId(PlayerSource)
        if userId then
          local identity = Adapter:getUserIdentity(userId)

          if identity then
            table.insert(playersList, {
              userId = userId,
              name = identity.name .. " " .. identity.surname,
              faction = factionName,
              isAlive = IsAlive or false,
              source = PlayerSource,
              kills = PlayerKills[PlayerSource] or 0
            })
          end
        end
      end
    end
  end

  return playersList
end

local function getGameInfo(gameName)
  if not gameName or not Game or not Game[gameName] then
    return nil
  end

  local gameInfo = {
    name = gameName,
    bucket = GameRoutingBuckets[gameName] or 0,
    factions = 0,
    players = 0,
    playersAlive = 0,
    safeZone = GameSafeZones[gameName] or nil
  }

  for TeamName, Players in pairs(Game[gameName]) do
    if Players and type(Players) == "table" then
      local factionAlive = 0

      for PlayerSource, IsAlive in pairs(Players) do
        if PlayerSource and GetPlayerPed(PlayerSource) ~= 0 then
          gameInfo.players = gameInfo.players + 1

          if IsAlive then
            factionAlive = factionAlive + 1
            gameInfo.playersAlive = gameInfo.playersAlive + 1
          end
        end
      end

      if factionAlive > 0 then
        gameInfo.factions = gameInfo.factions + 1
      end
    end
  end

  return gameInfo
end

lib.callback.register('game:userIsInGame', function(source)
  return isUserInGame(source)
end)

exports('userIsInGame', function(PlayerSource)
  local inGame, gameName = isUserInGame(PlayerSource)
  return inGame
end)

lib.callback.register('game:checkAdminPermission', function(source)
  local userId = Adapter:getUserId(source)
  if not userId then return false end

  return hasAdminPermission(userId)
end)

lib.callback.register('game:getMatches', function(source)
  return getActiveGames()
end)

exports('getActiveGames', function()
  return getActiveGames()
end)

lib.callback.register('game:playersMatch', function(source, gameName)
  if not gameName then
    return {}
  end
  return getPlayersInGame(gameName)
end)

exports('getPlayersInGame', function(gameName)
  return getPlayersInGame(gameName)
end)

lib.callback.register('game:getGameInfo', function(source, gameName)
  return getGameInfo(gameName)
end)

exports('getGameInfo', function(gameName)
  return getGameInfo(gameName)
end)

local function removePlayerByUserId(userId)
  if not userId then return false end

  local playerSource = Adapter:getUserSource(userId)
  if not playerSource then return false end

  local removed = false

  for ConfigName, GameData in pairs(Game) do
    for TeamName, Players in pairs(GameData) do
      if Players[playerSource] then
        Players[playerSource] = nil

        if playerSource > 0 and GetPlayerPed(playerSource) ~= 0 then
          local originalPosData = PlayerOriginalPositions[playerSource]

          Citizen.CreateThread(function()
            SetLateGameAnticheatPermissions(playerSource, false)
            Adapter:notify(playerSource, 'teleport_warning')
            Wait(TELEPORT_DELAY)

            if GetPlayerPed(playerSource) ~= 0 then
              if originalPosData and originalPosData.x and originalPosData.y and originalPosData.z then
                SetEntityCoords(GetPlayerPed(playerSource), originalPosData.x, originalPosData.y, originalPosData.z)
              else
                SetEntityCoords(GetPlayerPed(playerSource), 151.2, -1037.1, 29.3)
              end

              SetPlayerRoutingBucket(playerSource, 0)
              Player(playerSource).state:set('lateGame', false, true)
              Adapter:notify(playerSource, 'player_kicked')
              TriggerClientEvent('game:toggleHud', playerSource, false)
            end
          end)
        end

        PlayerOriginalPositions[playerSource] = nil
        PlayerKills[playerSource] = nil

        if PlayerPositions[ConfigName] and PlayerPositions[ConfigName][TeamName] then
          PlayerPositions[ConfigName][TeamName][playerSource] = nil
        end

        if PlayerSpectators[playerSource] then
          for spectatorSource, _ in pairs(PlayerSpectators[playerSource]) do
            TriggerClientEvent('game:forceStopSpectate', spectatorSource)
          end
          PlayerSpectators[playerSource] = nil
        end

        CheckWinner(ConfigName)
        BroadcastAliveCounts(ConfigName)

        removed = true
        break
      end
    end

    if removed then break end
  end

  return removed
end

local function removeAllPlayersFromGame(gameName)
  if not gameName or not Game[gameName] then
    return false, 0
  end

  local removedPlayers = 0
  local playerSources = {}

  for TeamName, Players in pairs(Game[gameName]) do
    for PlayerSource, _ in pairs(Players) do
      table.insert(playerSources, PlayerSource)
    end
  end

  for _, PlayerSource in ipairs(playerSources) do
    local playerIsConnected = PlayerSource > 0 and GetPlayerPed(PlayerSource) ~= 0

    if not playerIsConnected then
      PlayerOriginalPositions[PlayerSource] = nil

      for TeamName, _ in pairs(Game[gameName]) do
        if PlayerPositions[gameName] and PlayerPositions[gameName][TeamName] then
          PlayerPositions[gameName][TeamName][PlayerSource] = nil
        end
      end

      goto continue
    end

    local originalPosData = PlayerOriginalPositions[PlayerSource]
    PlayerOriginalPositions[PlayerSource] = nil

    for TeamName, _ in pairs(Game[gameName]) do
      if PlayerPositions[gameName] and PlayerPositions[gameName][TeamName] then
        PlayerPositions[gameName][TeamName][PlayerSource] = nil
      end
    end

    Citizen.CreateThread(function()
      SetLateGameAnticheatPermissions(PlayerSource, false)
      Adapter:notify(PlayerSource, 'game_cancelled')

      if GetPlayerPed(PlayerSource) ~= 0 then
        Player(PlayerSource).state:set('lateGame', false, true)
        Wait(TELEPORT_DELAY)

        if originalPosData and originalPosData.x and originalPosData.y and originalPosData.z then
          SetEntityCoords(GetPlayerPed(PlayerSource), originalPosData.x, originalPosData.y, originalPosData.z)
        else
          SetEntityCoords(GetPlayerPed(PlayerSource), 151.2, -1037.1, 29.3)
        end

        SetPlayerRoutingBucket(PlayerSource, 0)
        Adapter:notify(PlayerSource, 'game_cancelled_admin')
        TriggerClientEvent('game:toggleHud', PlayerSource, false)
      end
    end)

    removedPlayers = removedPlayers + 1

    ::continue::
  end

  for TeamName, _ in pairs(Game[gameName]) do
    Game[gameName][TeamName] = {}
  end

  if GameRoutingBuckets[gameName] then
    ReleaseRoutingBucket(GameRoutingBuckets[gameName])
    GameRoutingBuckets[gameName] = nil
  end

  return removedPlayers > 0, removedPlayers
end

exports('removePlayerByUserId', function(userId)
  return removePlayerByUserId(userId)
end)

exports('removeAllPlayersFromGame', function(gameName)
  return removeAllPlayersFromGame(gameName)
end)

lib.callback.register('game:kickPlayer', function(source, data)
  if not data or not data.userId then return false end
  local requesterId = Adapter:getUserId(source)
  if not requesterId then return false end

  if not hasAdminPermission(requesterId) then return false end

  return removePlayerByUserId(data.userId)
end)

lib.callback.register('game:cancelGame', function(source, data)
  local requesterId = Adapter:getUserId(source)
  if not requesterId then return false end

  local domination = data

  if type(data) == "table" and data.gameName then
    domination = data.gameName
  elseif type(data) == "table" and data.domination then
    domination = data.domination
  end

  return removeAllPlayersFromGame(domination)
end)

RegisterCommand("forcesafezoneupdate", function(source, args, rawCommand)
  if not Adapter:hasPermission(vRP.Passport(source), 'Admin') then return end

  local gameName = args[1]

  if not gameName then
    return
  end

  if not GameSafeZones[gameName] then
    return
  end

  if GameSafeZones[gameName] and GamePhases[gameName] then
    local gameData = GameSafeZones[gameName]
    local phases = GamePhases[gameName]

    if gameData.phase < #phases then
      local phaseDuration = phases[gameData.phase].Duration
      gameData.lastUpdate = GetGameTimer() - phaseDuration - 1000
    end
  end
end)

RegisterCommand("debugsafezone", function(source, args, rawCommand)
  if not Adapter:hasPermission(vRP.Passport(source), 'Admin') then return end

  local gameName = args[1]

  if gameName then
    local gameData = GameSafeZones[gameName]
    local phases = GamePhases[gameName]
    local gameActive = Game[gameName] and true or false

    if gameData then
      local timeElapsed = GetGameTimer() - gameData.lastUpdate
      local currentPhaseDuration = phases and phases[gameData.phase] and phases[gameData.phase].Duration or 60000
    end

    if phases then
      for i, phase in ipairs(phases) do
        local marker = (gameData and gameData.phase == i) and " <- ATUAL" or ""
      end
    end

    if Game[gameName] then
      local totalPlayers = 0
      for teamName, players in pairs(Game[gameName]) do
        local count = 0
        for _ in pairs(players) do count = count + 1 end
        totalPlayers = totalPlayers + count
      end
    end
  end
end)

Citizen.CreateThread(function()
  Wait(1000)
  for _, Source in pairs(GetPlayers()) do
    if Source then
      Player(Source).state:set('lateGame', false, true)
    end
  end
end)

AddEventHandler('playerDropped', function(reason)
  local Source = source
  if not Source then return end

  if PlayerSpectators[Source] then
    PlayerSpectators[Source] = nil
  end

  for targetSource, spectators in pairs(PlayerSpectators) do
    if spectators[Source] then
      spectators[Source] = nil
    end
  end

  for ConfigName, GameData in pairs(Game) do
    for TeamName, Players in pairs(GameData) do
      if Players[Source] then
        SetLateGameAnticheatPermissions(Source, false)
        Players[Source] = nil

        if PlayerOriginalPositions[Source] then
          PlayerOriginalPositions[Source] = nil
        end
        PlayerKills[Source] = nil
        if PlayerNameCache[Source] then
          PlayerNameCache[Source] = nil
        end
        if PlayerPositions[ConfigName] and PlayerPositions[ConfigName][TeamName] then
          PlayerPositions[ConfigName][TeamName][Source] = nil
        end

        CheckWinner(ConfigName)

        if PlayerPositions[ConfigName] and PlayerPositions[ConfigName][TeamName] then
          for PlayerSource, _ in pairs(Players) do
            if PlayerSource ~= Source then
              TriggerClientEvent('game:receivePositions', PlayerSource, PlayerPositions[ConfigName][TeamName])
            end
          end
        end

        BroadcastAliveCounts(ConfigName)
        return
      end
    end
  end
end)

lib.callback.register('game:spectatePlayer', function(source, data)
  if not data or not data.userId then
    return false, nil
  end

  local spectatorSource = source
  local targetUserId = data.userId

  local targetSource = Adapter:getUserSource(targetUserId)

  if not targetSource or GetPlayerPed(targetSource) == 0 then
    return false, nil
  end

  local targetPing = GetPlayerPing(targetSource)

  if targetPing < 0 then
    return false, nil
  end

  local targetInGame = false
  local targetConfigName = nil
  local targetTeamName = nil

  for ConfigName, GameData in pairs(Game) do
    for TeamName, Players in pairs(GameData) do
      if Players[targetSource] then
        targetInGame = true
        targetConfigName = ConfigName
        targetTeamName = TeamName
        break
      end
    end
    if targetInGame then break end
  end

  if not targetInGame then
    return false, nil
  end

  local targetIdentity = Adapter:getUserIdentity(targetUserId)

  if not targetIdentity then
    return false, nil
  end

  local targetOrgName = GetPermissionName(targetTeamName, targetConfigName) or "Desconhecida"
  local targetKills = PlayerKills[targetSource] or 0
  targetPing = GetPlayerPing(targetSource)

  local targetBucket = GameRoutingBuckets[targetConfigName]

  if not targetBucket then
    return false, nil
  end

  local spectatorOriginalBucket = GetPlayerRoutingBucket(spectatorSource)
  local spectatorPed = GetPlayerPed(spectatorSource)
  local spectatorOriginalCoords = GetEntityCoords(spectatorPed)

  local targetPed = GetPlayerPed(targetSource)
  local targetCoords = GetEntityCoords(targetPed)

  SetPlayerRoutingBucket(spectatorSource, targetBucket)

  local spectatorPed = GetPlayerPed(spectatorSource)
  if spectatorPed ~= 0 and targetCoords then
    SetEntityCoords(spectatorPed, targetCoords.x, targetCoords.y, targetCoords.z)
    FreezeEntityPosition(spectatorPed, true)
  end

  local gamePlayers = {}
  for ConfigName, GameData in pairs(Game) do
    if ConfigName == targetConfigName then
      for TeamName, Players in pairs(GameData) do
        for pSource, _ in pairs(Players) do
          if pSource ~= spectatorSource and GetPlayerPed(pSource) ~= 0 then
            local pUserId = Adapter:getUserId(pSource)
            if pUserId then
              table.insert(gamePlayers, { source = pSource, userId = pUserId })
            end
          end
        end
      end
    end
  end

  local userData = {
    org = targetOrgName,
    name = targetIdentity.name .. " " .. targetIdentity.surname,
    userId = targetUserId,
    kills = targetKills,
    ping = targetPing,
    originalBucket = spectatorOriginalBucket,
    originalCoords = spectatorOriginalCoords,
    configName = targetConfigName,
    safeZone = GetSafeZoneInfo(targetConfigName),
    gamePlayers = gamePlayers
  }

  if not PlayerSpectators[targetSource] then
    PlayerSpectators[targetSource] = {}
  end
  PlayerSpectators[targetSource][spectatorSource] = true

  Wait(3000)

  TriggerClientEvent('game:activateSpectate', spectatorSource, targetSource, userData)

  return true, userData
end)

lib.callback.register('game:spectateSwitch', function(source, data)
  if not data or not data.userId or not data.configName then return false end

  local spectatorSource = source
  local targetUserId = data.userId
  local targetSource = Adapter:getUserSource(targetUserId)

  if not targetSource or GetPlayerPed(targetSource) == 0 then return false end

  local targetInGame = false
  for ConfigName, GameData in pairs(Game) do
    if ConfigName == data.configName then
      for TeamName, Players in pairs(GameData) do
        if Players[targetSource] then
          targetInGame = true
          break
        end
      end
    end
  end

  if not targetInGame then return false end

  for tSource, spectators in pairs(PlayerSpectators) do
    if spectators[spectatorSource] then
      spectators[spectatorSource] = nil
    end
  end

  local targetIdentity = Adapter:getUserIdentity(targetUserId)
  if not targetIdentity then return false end

  local targetTeamName = nil
  for ConfigName, GameData in pairs(Game) do
    if ConfigName == data.configName then
      for TeamName, Players in pairs(GameData) do
        if Players[targetSource] then
          targetTeamName = TeamName
          break
        end
      end
    end
  end

  local targetOrgName = GetPermissionName(targetTeamName, data.configName) or "Desconhecida"
  local targetKills = PlayerKills[targetSource] or 0
  local targetPing = GetPlayerPing(targetSource)

  local targetPed = GetPlayerPed(targetSource)
  local targetCoords = GetEntityCoords(targetPed)

  local spectatorPed = GetPlayerPed(spectatorSource)
  if spectatorPed ~= 0 and targetCoords then
    SetEntityCoords(spectatorPed, targetCoords.x, targetCoords.y, targetCoords.z)
  end

  local gamePlayers = {}
  for ConfigName, GameData in pairs(Game) do
    if ConfigName == data.configName then
      for TeamName, Players in pairs(GameData) do
        for pSource, _ in pairs(Players) do
          if pSource ~= spectatorSource and GetPlayerPed(pSource) ~= 0 then
            local pUserId = Adapter:getUserId(pSource)
            if pUserId then
              table.insert(gamePlayers, { source = pSource, userId = pUserId })
            end
          end
        end
      end
    end
  end

  if not PlayerSpectators[targetSource] then
    PlayerSpectators[targetSource] = {}
  end
  PlayerSpectators[targetSource][spectatorSource] = true

  return {
    targetSource = targetSource,
    org = targetOrgName,
    name = targetIdentity.name .. " " .. targetIdentity.surname,
    userId = targetUserId,
    kills = targetKills,
    ping = targetPing,
    configName = data.configName,
    gamePlayers = gamePlayers
  }
end)

RegisterNetEvent('game:stopSpectate', function(originalBucket, originalCoords)
  local source = source

  if originalBucket and type(originalBucket) == "number" then
    SetPlayerRoutingBucket(source, originalBucket)
  else
    SetPlayerRoutingBucket(source, 0)
  end

  if originalCoords and type(originalCoords) == "vector3" then
    local ped = GetPlayerPed(source)
    if ped ~= 0 then
      SetEntityCoords(ped, originalCoords.x, originalCoords.y, originalCoords.z)
    end
  end

  for targetSource, spectators in pairs(PlayerSpectators) do
    if spectators[source] then
      spectators[source] = nil
    end
  end
end)

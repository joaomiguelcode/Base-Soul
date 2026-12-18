RegisterNetEvent('game:receivePositions', function(positions)
  TeamPositions = positions or {}
  CachedTeamData = positions or {}
  TeamPlayerIds = {}
  AllySources = {}

  for playerId, data in pairs(TeamPositions) do
    if data.is_alive ~= false then
      TeamPlayerIds[playerId] = true
      AllySources[playerId] = true

      AllyNames[playerId] = {
        full_name = data.full_name or "Jogador",
        user_id = data.user_id or playerId
      }
    end
  end
end)

local relationships = nil

local markers = {}
local playerMarkers = {}
local createdMarkerThread = nil
local markerCooldown = {}

local MarkerConfig = ClientSettings.Markers

local function DrawMarkerText3D(coords, text, colourData)
  colourData = colourData or { 255, 255, 255, 255 }
  local scale = 0.75
  SetTextScale(0.0 * scale, 0.55 * scale)
  SetTextFont(4)
  SetTextColour(colourData[1], colourData[2], colourData[3], colourData[4])
  SetTextDropShadow()
  SetTextCentre(true)
  SetTextProportional(1)
  SetDrawOrigin(coords, 0)
  BeginTextCommandDisplayText('STRING')
  AddTextComponentSubstringPlayerName(text)
  EndTextCommandDisplayText(0.0, 0.0)
  ClearDrawOrigin()
end

local function DrawMarkerSprite3d(data)
  local scale = 0.3
  SetDrawOrigin(data.pos.x, data.pos.y, data.pos.z, 0)
  if not HasStreamedTextureDictLoaded(data.textureDict) then
    local timer = 1000
    RequestStreamedTextureDict(data.textureDict, true)
    while not HasStreamedTextureDictLoaded(data.textureDict) and timer > 0 do
      timer = timer - 1
      Citizen.Wait(100)
    end
  end
  DrawSprite(
    data.textureDict,
    data.textureName,
    (data.x or 0) * scale,
    (data.y or 0) * scale,
    data.width * scale,
    data.height * scale,
    data.heading or 0,
    data.r or 0,
    data.g or 0,
    data.b or 0,
    data.a or 255
  )
  ClearDrawOrigin()
end

local function RotationToDirection(rotation)
  local adjustedRotation = {
    x = (math.pi / 180) * rotation.x,
    y = (math.pi / 180) * rotation.y,
    z = (math.pi / 180) * rotation.z
  }
  local direction = {
    x = -math.sin(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
    y = math.cos(adjustedRotation.z) * math.abs(math.cos(adjustedRotation.x)),
    z = math.sin(adjustedRotation.x)
  }
  return direction
end

local function RayCastGamePlayCamera(distance)
  local cameraRotation = GetGameplayCamRot()
  local cameraCoord = GetGameplayCamCoord()
  local direction = RotationToDirection(cameraRotation)
  local destination = {
    x = cameraCoord.x + direction.x * distance,
    y = cameraCoord.y + direction.y * distance,
    z = cameraCoord.z + direction.z * distance
  }
  local a, b, c, d, e = GetShapeTestResult(StartShapeTestRay(cameraCoord.x, cameraCoord.y, cameraCoord.z, destination.x,
    destination.y, destination.z, -1, -1, 1))
  return b, c, e
end

local function CreateMarkerThread()
  if #markers <= 0 or createdMarkerThread then return end
  createdMarkerThread = CreateThread(function()
    while #markers > 0 do
      for i = #markers, 1, -1 do
        if markers[i] then
          local dist = #(GetEntityCoords(PlayerPedId()) - markers[i].coords)
          DrawMarkerSprite3d({
            pos = markers[i].coords + vector3(0.0, 0.0, dist / 100),
            textureDict = 'markers',
            textureName = markers[i].markerType or "marker8",
            width = 0.06,
            height = 0.1,
            r = 255,
            g = 10,
            b = 10,
            a = 200
          })
          DrawMarkerText3D(markers[i].coords, tostring(math.floor(dist)) .. 'm')
        end
        if ((GetGameTimer() - markers[i].now) >= MarkerConfig.SHOW_TIME * 1000) then
          markers[i].markerActive = false
          if playerMarkers[markers[i].source] then
            playerMarkers[markers[i].source] = nil
          end
          if markers[i].blip then
            RemoveBlip(markers[i].blip)
          end
          table.remove(markers, i)
        end
      end
      Wait(0)
    end
    createdMarkerThread = nil
  end)
end

local function IsMarkerOnCooldown(playerId)
  if markerCooldown[playerId] then
    local timeSinceLastMarker = GetGameTimer() - markerCooldown[playerId]
    if timeSinceLastMarker < MarkerConfig.COOLDOWN_TIME then
      local remainingTime = math.ceil((MarkerConfig.COOLDOWN_TIME - timeSinceLastMarker) / 1000)
      return true, remainingTime
    end
  end
  return false, 0
end

local function SetMarkerCooldown(playerId)
  markerCooldown[playerId] = GetGameTimer()
end

local function ShowCooldownNotification(remainingTime)
  TriggerEvent('chat:addMessage', {
    color = { 255, 165, 0 },
    multiline = true,
    args = { "LATE-GAME", "⏱️ Marker em cooldown! Aguarde " .. remainingTime .. " segundos" }
  })
  SetNotificationTextEntry("STRING")
  AddTextComponentString("Marker em cooldown: " .. remainingTime .. "s")
  DrawNotification(false, false)
end

local function RemovePlayerMarker(playerId)
  if playerMarkers[playerId] then
    for i = #markers, 1, -1 do
      if markers[i] and markers[i].source == playerId then
        if markers[i].blip then
          RemoveBlip(markers[i].blip)
        end
        table.remove(markers, i)
        break
      end
    end
    playerMarkers[playerId] = nil
  end
end

RegisterNetEvent("game:createMarker", function(coords, entity, src, markerType)
  if TeamPlayerIds[src] then
    RemovePlayerMarker(src)
    local newMarker = {
      coords = coords,
      entity = entity,
      now = GetGameTimer(),
      source = src,
      markerType = markerType or "marker8"
    }
    table.insert(markers, newMarker)
    playerMarkers[src] = newMarker
    if MarkerConfig.PLAY_SOUND then
      PlaySoundFrontend(-1, "CONFIRM_BEEP", "HUD_MINI_GAME_SOUNDSET", 1)
    end
    CreateMarkerThread()
  end
end)

RegisterCommand("+latemark", function()
  if not LocalPlayer.state.lateGame then
    return
  end
  local localPlayerId = GetPlayerServerId(PlayerId())
  local isOnCooldown, remainingTime = IsMarkerOnCooldown(localPlayerId)
  if isOnCooldown then
    ShowCooldownNotification(remainingTime)
    return
  end
  RemovePlayerMarker(localPlayerId)
  local _, coords, entity = RayCastGamePlayCamera(MarkerConfig.MAX_DISTANCE)
  if coords then
    SetMarkerCooldown(localPlayerId)
    TriggerServerEvent("game:createMarker", _, coords, entity, "marker8")
  end
end)

RegisterKeyMapping('+latemark', 'Criar Marker Late-Game', 'MOUSE_BUTTON', "MOUSE_MIDDLE")

RegisterCommand("+jumpplane", function()
  if LocalPlayer.state.lateGame and PlayerAttachedToPlane and not BlackScreenActive then
    JumpFromPlane()
  end
end)

RegisterKeyMapping('+jumpplane', 'Pular do Avião Titan', 'keyboard', 'F')

Citizen.CreateThread(function()
  while true do
    if LocalPlayer.state.lateGame and isActive then
      local localPlayerId = GetPlayerServerId(PlayerId())
      local teamMembers = {}
      for playerId, _ in pairs(TeamPlayerIds) do
        table.insert(teamMembers, playerId)
      end
      if #teamMembers > 0 then
        local allyGroup = GetHashKey("LATE_GAME_ALLY")
        AddRelationshipGroup("LATE_GAME_ALLY")
        SetPedRelationshipGroupHash(PlayerPedId(), allyGroup)
        SetEntityCanBeDamagedByRelationshipGroup(PlayerPedId(), false, allyGroup)
        for _, src in pairs(teamMembers) do
          if src ~= localPlayerId then
            local pid = GetPlayerFromServerId(src)
            local targetPed = GetPlayerPed(pid)
            if targetPed and targetPed ~= 0 and DoesEntityExist(targetPed) then
              SetPedRelationshipGroupHash(targetPed, allyGroup)
              SetEntityCanBeDamagedByRelationshipGroup(targetPed, false, allyGroup)
            end
          end
        end
        local enemyGroup = GetHashKey("LATE_GAME_ENEMY")
        AddRelationshipGroup("LATE_GAME_ENEMY")
        SetRelationshipBetweenGroups(5, allyGroup, enemyGroup)
        SetRelationshipBetweenGroups(5, enemyGroup, allyGroup)
        for i = 0, 31 do
          if i ~= PlayerId() then
            local targetPed = GetPlayerPed(i)
            if targetPed and targetPed ~= 0 and DoesEntityExist(targetPed) then
              local targetServerId = GetPlayerServerId(i)
              if not TeamPlayerIds[targetServerId] then
                SetPedRelationshipGroupHash(targetPed, enemyGroup)
                SetEntityCanBeDamagedByRelationshipGroup(targetPed, true, enemyGroup)
              end
            end
          end
        end
        NetworkSetFriendlyFireOption(true)
        SetEntityCanBeDamagedByRelationshipGroup(PlayerPedId(), true, enemyGroup)
        for i = 0, 31 do
          if i ~= PlayerId() then
            local targetPed = GetPlayerPed(i)
            if targetPed and targetPed ~= 0 and DoesEntityExist(targetPed) then
              local targetServerId = GetPlayerServerId(i)
              if not TeamPlayerIds[targetServerId] then
                SetEntityCanBeDamaged(targetPed, true)
                SetEntityInvincible(targetPed, false)
              end
            end
          end
        end
      end
    end
    Wait(2000)
  end
end)

AddEventHandler("gameEventTriggered", function(Event, Args)
  if Event == "CEventNetworkEntityDamage" and LocalPlayer.state.lateGame and isActive then
    local Ped = PlayerPedId()
    local Victim = Args[1]
    local Attacker = Args[2]
    if Victim == Ped and Attacker ~= Ped and GetEntityHealth(Victim) <= 101 then
      if GetEntityHealth(Ped) <= 101 or IsEntityDead(Ped) then
        local Index = NetworkGetPlayerIndexFromPed(Attacker)
        local Killer = GetPlayerServerId(Index)
        TriggerServerEvent('game:playerDeath', Killer)
      end
    end
    if Victim == Ped then
      if (Attacker == 0 or Attacker == Ped or not DoesEntityExist(Attacker)) and (GetEntityHealth(Ped) <= 101 or IsEntityDead(Ped)) then
        TriggerServerEvent('game:playerDeath', 0)
      end
    end
  end
end)

RegisterNetEvent('game:kill', function(gameType)
  if gameType and gameType ~= CurrentGameType then return end
  KillCount = KillCount + 1
  SendNUIMessage({ action = 'game:topInfos', data = { kills = KillCount } })
end)

RegisterNetEvent('game:updateAlive', function(data, gameType)
  if gameType and gameType ~= CurrentGameType then return end
  local updated = false
  if data then
    if type(data.teams) == 'number' and data.teams ~= TeamsAlive then
      TeamsAlive = data.teams
      updated = true
    end
    if type(data.membersAlive) == 'number' and data.membersAlive ~= PlayersAlive then
      PlayersAlive = data.membersAlive
      updated = true
    end
  end
  if updated then
    SendNUIMessage({ action = 'game:topInfos', data = { teams = TeamsAlive, players = PlayersAlive } })
  end
end)

AddEventHandler('onResourceStart', function(resource)
  if resource == GetCurrentResourceName() then
    cleanupRelationshipGroups()
  end
end)

AddEventHandler('onResourceStop', function(resource)
  if resource == GetCurrentResourceName() then
    CleanupTitanPlane()
  end
end)

Citizen.CreateThread(function()
  while true do
    if LocalPlayer.state.lateGame and PlayerAttachedToPlane and LOCK_VEHICLE_VIEW_MODE and DoesEntityExist(TitanPlane) then
      if GetFollowVehicleCamViewMode() ~= PLANE_FIXED_VIEW_MODE then
        SetFollowVehicleCamViewMode(PLANE_FIXED_VIEW_MODE)
      end

      DisableControlAction(0, 0, true)
      DisableControlAction(0, 75, true)
      DisableControlAction(0, 199, true)
    end
    Wait(0)
  end
end)

RegisterNetEvent('game:notifyKill', function(payload)
  SendNUIMessage({
    action = 'game:notifyKill',
    data = payload
  })
end)

RegisterNetEvent('game:killMark', function(payload)
  SendNUIMessage({
    action = 'game:playerDeath',
    data = payload
  })
end)


RegisterNUICallback('close', function(data, cb)
  SetNuiFocus(false, false)
  SendNUIMessage({ action = 'close' })
  cb(true)
end)

RegisterNUICallback('game:playersMatch', function(data, cb)
  if not data or not data.match then
    cb({})
    return
  end

  local players = lib.callback.await('game:playersMatch', false, data.match)
  cb(players or {})
end)

RegisterNUICallback('game:matchStop', function(data, cb)
  if not data or not data.match or not data.match.domination then
    cb(false)
    return
  end

  SendNUIMessage({ action = 'close' })
  SetNuiFocus(false, false)

  local success = lib.callback.await('game:cancelGame', false, data.match.domination)

  cb(success or false)
end)

RegisterNUICallback('game:matches', function(data, cb)
  local matches = lib.callback.await('game:getMatches', false)
  cb(matches or {})
end)

RegisterCommand("ggame", function(_, args, rawCommand)
  local hasPermission = lib.callback.await('game:checkAdminPermission', false)

  if hasPermission then
    SendNUIMessage({ action = 'open' })
    SendNUIMessage({ action = 'navigate', data = '/match-manager' })
    SetNuiFocus(true, true)
  else
    TriggerEvent('Notify', 'negado', 'Sem permissao')
  end
end)

local function OpenTeamMenu(gameId, teamName)
  local data = lib.callback.await('lategame:getStagedGame', false, gameId)
  if not data or not data.teams[teamName] then
    OpenStagedGameMenu(gameId)
    return
  end

  local team = data.teams[teamName]
  local options = {
    {
      title = 'Adicionar Jogador',
      description = 'Adicionar por ID',
      icon = 'user-plus',
      onSelect = function()
        local input = lib.inputDialog('Adicionar Jogador - ' .. teamName, {
          { type = 'input', label = 'IDs dos Jogadores (separados por vírgula ou espaço)', required = true }
        })
        if input and input[1] then
          for id in string.gmatch(input[1], '%d+') do
            local userId = tonumber(id)
            if userId and userId >= 1 then
              lib.callback.await('lategame:addPlayer', false, {
                gameId = gameId,
                teamName = teamName,
                userId = userId
              })
            end
          end
        end
        Wait(200)
        OpenTeamMenu(gameId, teamName)
      end
    },
    {
      title = 'Remover Time',
      description = 'Remover este time',
      icon = 'trash',
      onSelect = function()
        local confirm = lib.alertDialog({
          header = 'Remover Time',
          content = 'Remover o time ' .. teamName .. '?',
          centered = true,
          cancel = true
        })
        if confirm == 'confirm' then
          lib.callback.await('lategame:removeTeam', false, {
            gameId = gameId,
            teamName = teamName
          })
          Wait(200)
          OpenTeamsList(gameId)
          return
        end
        OpenTeamMenu(gameId, teamName)
      end
    }
  }

  for _, player in ipairs(team.players) do
    table.insert(options, {
      title = player.name,
      description = 'ID: ' .. player.userId,
      icon = 'user',
      metadata = { { label = 'ID', value = player.userId } },
      onSelect = function()
        local confirm = lib.alertDialog({
          header = 'Remover Jogador',
          content = 'Remover ' .. player.name .. ' do time?',
          centered = true,
          cancel = true
        })
        if confirm == 'confirm' then
          lib.callback.await('lategame:removePlayer', false, {
            gameId = gameId,
            teamName = teamName,
            userId = player.userId
          })
        end
        Wait(200)
        OpenTeamMenu(gameId, teamName)
      end
    })
  end

  lib.registerContext({
    id = 'lategame_team',
    title = teamName .. ' (' .. #team.players .. ' jogadores)',
    menu = 'lategame_teams',
    options = options
  })
  lib.showContext('lategame_team')
end

function OpenTeamsList(gameId)
  local data = lib.callback.await('lategame:getStagedGame', false, gameId)
  if not data then
    OpenStagedGamesList()
    return
  end

  local options = {}
  for teamName, team in pairs(data.teams) do
    table.insert(options, {
      title = team.name,
      description = #team.players .. ' jogadores',
      icon = 'users',
      arrow = true,
      onSelect = function()
        OpenTeamMenu(gameId, teamName)
      end
    })
  end

  if #options == 0 then
    table.insert(options, {
      title = 'Nenhum time criado',
      icon = 'circle-info',
      disabled = true
    })
  end

  lib.registerContext({
    id = 'lategame_teams',
    title = 'Times - ' .. data.configName,
    menu = 'lategame_staged_game',
    options = options
  })
  lib.showContext('lategame_teams')
end

function OpenStagedGameMenu(gameId)
  local data = lib.callback.await('lategame:getStagedGame', false, gameId)
  if not data then
    OpenStagedGamesList()
    return
  end

  local teamCount = 0
  local playerCount = 0
  for _, team in pairs(data.teams) do
    teamCount = teamCount + 1
    playerCount = playerCount + #team.players
  end

  lib.registerContext({
    id = 'lategame_staged_game',
    title = data.configName .. ' - Preparacao',
    menu = 'lategame_staged_list',
    options = {
      {
        title = 'Criar Time',
        description = 'Adicionar novo time',
        icon = 'plus',
        onSelect = function()
          local input = lib.inputDialog('Criar Time', {
            { type = 'input', label = 'Nome do Time', required = true, placeholder = 'Ex: Alpha' }
          })
          if input and input[1] and input[1] ~= '' then
            lib.callback.await('lategame:createTeam', false, {
              gameId = gameId,
              teamName = input[1]
            })
          end
          Wait(200)
          OpenStagedGameMenu(gameId)
        end
      },
      {
        title = 'Ver Times (' .. teamCount .. ')',
        description = playerCount .. ' jogadores no total',
        icon = 'users',
        arrow = true,
        onSelect = function()
          OpenTeamsList(gameId)
        end
      },
      {
        title = 'Iniciar Jogo',
        description = teamCount .. ' times, ' .. playerCount .. ' jogadores',
        icon = 'play',
        onSelect = function()
          local confirm = lib.alertDialog({
            header = 'Iniciar Jogo',
            content = 'Iniciar o jogo ' ..
                data.configName .. ' com ' .. teamCount .. ' times e ' .. playerCount .. ' jogadores?',
            centered = true,
            cancel = true
          })
          if confirm == 'confirm' then
            lib.callback.await('lategame:startGame', false, gameId)
          end
        end
      },
      {
        title = 'Cancelar Jogo',
        description = 'Remover este jogo preparado',
        icon = 'xmark',
        onSelect = function()
          local confirm = lib.alertDialog({
            header = 'Cancelar Jogo',
            content = 'Cancelar o jogo ' .. data.configName .. '?',
            centered = true,
            cancel = true
          })
          if confirm == 'confirm' then
            lib.callback.await('lategame:deleteGame', false, gameId)
            Wait(200)
            OpenStagedGamesList()
            return
          end
          OpenStagedGameMenu(gameId)
        end
      }
    }
  })
  lib.showContext('lategame_staged_game')
end

function OpenStagedGamesList()
  local staged = lib.callback.await('lategame:getStagedGames', false)
  local options = {}

  if staged and #staged > 0 then
    for _, game in ipairs(staged) do
      table.insert(options, {
        title = game.configName,
        description = game.teamCount .. ' times, ' .. game.playerCount .. ' jogadores',
        icon = 'gamepad',
        arrow = true,
        onSelect = function()
          OpenStagedGameMenu(game.id)
        end
      })
    end
  else
    table.insert(options, {
      title = 'Nenhum jogo preparado',
      icon = 'circle-info',
      disabled = true
    })
  end

  lib.registerContext({
    id = 'lategame_staged_list',
    title = 'Jogos Preparados',
    menu = 'lategame_main',
    options = options
  })
  lib.showContext('lategame_staged_list')
end

local function OpenActiveGamesList()
  local games = lib.callback.await('lategame:getActiveGames', false)
  local options = {}

  if games and #games > 0 then
    for _, game in ipairs(games) do
      table.insert(options, {
        title = game.domination,
        description = game.factions .. ' times, ' .. game.playersAlive .. '/' .. game.players .. ' vivos',
        icon = 'bolt',
        onSelect = function()
          local confirm = lib.alertDialog({
            header = 'Cancelar Jogo Ativo',
            content = 'Cancelar o jogo ' .. game.domination .. '? Todos os jogadores serao removidos.',
            centered = true,
            cancel = true
          })
          if confirm == 'confirm' then
            lib.callback.await('lategame:cancelActiveGame', false, game.domination)
          end
          Wait(200)
          OpenActiveGamesList()
        end
      })
    end
  else
    table.insert(options, {
      title = 'Nenhum jogo ativo',
      icon = 'circle-info',
      disabled = true
    })
  end

  lib.registerContext({
    id = 'lategame_active',
    title = 'Jogos Ativos',
    menu = 'lategame_main',
    options = options
  })
  lib.showContext('lategame_active')
end

local function OpenCreateGameMenu()
  local configs = lib.callback.await('lategame:getConfigs', false)
  if not configs or #configs == 0 then
    TriggerEvent('Notify', 'negado', 'Nenhuma config disponivel')
    return
  end

  local selectOptions = {}
  for _, cfg in ipairs(configs) do
    local label = cfg.name
    if cfg.active then
      label = label .. ' (ATIVO)'
    end
    table.insert(selectOptions, { value = cfg.name, label = label })
  end

  local input = lib.inputDialog('Criar Jogo', {
    { type = 'select', label = 'Modo de Jogo', options = selectOptions, required = true }
  })

  if input and input[1] then
    local gameId = lib.callback.await('lategame:createGame', false, input[1])
    if gameId then
      Wait(200)
      OpenStagedGameMenu(gameId)
      return
    end
  end
  Wait(200)
  OpenMainMenu()
end

function OpenMainMenu()
  lib.registerContext({
    id = 'lategame_main',
    title = 'Late Game - Admin',
    options = {
      {
        title = 'Criar Jogo',
        description = 'Criar um novo jogo',
        icon = 'plus',
        onSelect = function()
          OpenCreateGameMenu()
        end
      },
      {
        title = 'Jogos Preparados',
        description = 'Gerenciar jogos em preparacao',
        icon = 'list',
        arrow = true,
        onSelect = function()
          OpenStagedGamesList()
        end
      },
      {
        title = 'Jogos Ativos',
        description = 'Gerenciar jogos em andamento',
        icon = 'bolt',
        arrow = true,
        onSelect = function()
          OpenActiveGamesList()
        end
      }
    }
  })
  lib.showContext('lategame_main')
end

RegisterCommand("lategame", function()
  local isAdmin = lib.callback.await('lategame:checkAdmin', false)
  -- print(1)
  if not isAdmin then
    -- print(2)
    TriggerEvent('Notify', 'negado', 'Sem permissao')
    return
  end
  -- print(3)
  OpenMainMenu()
end)

RegisterNUICallback('game:spectatePlayer', function(data, cb)
  SendNUIMessage({ action = 'close' })
  SetNuiFocus(false, false)
  DoScreenFadeOut(500)

  local payload, user = lib.callback.await('game:spectatePlayer', false, { userId = data.userId })
  if payload then
    isSpecting = true
    cb(true)
  else
    DoScreenFadeIn(500)
    SendNUIMessage({ action = 'open' })
    SendNUIMessage({ action = 'navigate', data = '/match-manager' })
    SetNuiFocus(true, true)
    cb(false)
  end
end)

local function cleanupSpectate()
  isSpecting = false
  spectateTargetSource = nil
  spectateGamePlayers = {}
  spectateConfigName = nil
  spectateCurrentUserData = nil
  local playerPed = PlayerPedId()
  NetworkSetInSpectatorMode(false, playerPed)
  FreezeEntityPosition(playerPed, false)
  SetEntityVisible(playerPed, true, false)
  SetEntityCollision(playerPed, true, false)
  SetEntityInvincible(playerPed, false)

  if DoesBlipExist(Blip) then
    RemoveBlip(Blip)
    Blip = nil
  end
  if DoesBlipExist(NextBlip) then
    RemoveBlip(NextBlip)
    NextBlip = nil
  end
  CurrentSafeZone = nil
  NextSafeZone = nil

  if spectateOriginalCoords then
    SetEntityCoords(playerPed, spectateOriginalCoords.x, spectateOriginalCoords.y, spectateOriginalCoords.z)
  end

  TriggerServerEvent('game:stopSpectate', spectateOriginalBucket, spectateOriginalCoords)
  spectateOriginalBucket = 0
  spectateOriginalCoords = nil
end

local function updateSpectateUserData(userData, targetPlayer)
  spectateCurrentUserData = {
    user = {
      org = userData.org,
      name = userData.name,
      userId = userData.userId,
      kills = userData.kills,
      ping = 0
    }
  }
end

RegisterNUICallback('game:getSpectateData', function(data, cb)
  cb(spectateCurrentUserData or {})
end)

local function resolveTargetPed(targetSource)
  local targetPlayer = GetPlayerFromServerId(tonumber(targetSource))

  if targetPlayer <= 0 then
    local attempts = 0
    while targetPlayer <= 0 and attempts < 30 do
      attempts = attempts + 1
      Wait(500)
      targetPlayer = GetPlayerFromServerId(tonumber(targetSource))
    end
  end

  if targetPlayer <= 0 then return nil, nil end

  local targetPed = GetPlayerPed(targetPlayer)

  if not targetPed or targetPed == 0 or not DoesEntityExist(targetPed) then
    local pedAttempts = 0
    while (not targetPed or targetPed == 0 or not DoesEntityExist(targetPed)) and pedAttempts < 30 do
      pedAttempts = pedAttempts + 1
      Wait(500)
      targetPed = GetPlayerPed(targetPlayer)
    end
  end

  if not targetPed or targetPed == 0 or not DoesEntityExist(targetPed) then return targetPlayer, nil end

  return targetPlayer, targetPed
end

local function setupSafeZoneBlips(safeZone)
  if not safeZone then return end
  local sz = safeZone
  if sz.current and sz.current.center then
    CurrentSafeZone = {
      center = type(sz.current.center) == "vector3" and sz.current.center or
          vector3(sz.current.center.x, sz.current.center.y, sz.current.center.z),
      radius = sz.current.radius
    }
    if DoesBlipExist(Blip) then RemoveBlip(Blip) end
    Blip = AddBlipForRadius(CurrentSafeZone.center.x, CurrentSafeZone.center.y, CurrentSafeZone.center.z,
      CurrentSafeZone.radius + 0.0)
    SetBlipSprite(Blip, 9)
    SetBlipColour(Blip, 1)
    SetBlipAlpha(Blip, 200)
  end
  if sz.next and sz.next.center then
    NextSafeZone = {
      center = type(sz.next.center) == "vector3" and sz.next.center or
          vector3(sz.next.center.x, sz.next.center.y, sz.next.center.z),
      radius = sz.next.radius
    }
    if DoesBlipExist(NextBlip) then RemoveBlip(NextBlip) end
    NextBlip = AddBlipForRadius(NextSafeZone.center.x, NextSafeZone.center.y, NextSafeZone.center.z,
      NextSafeZone.radius + 0.0)
    SetBlipSprite(NextBlip, 9)
    SetBlipColour(NextBlip, 3)
    SetBlipAlpha(NextBlip, 180)
  end
end

RegisterNetEvent('game:activateSpectate', function(targetSource, userData)
  if not targetSource then
    isSpecting = false
    DoScreenFadeIn(500)
    SendNUIMessage({ action = 'open' })
    SendNUIMessage({ action = 'navigate', data = '/match-manager' })
    SetNuiFocus(true, true)
    return
  end

  Wait(2000)

  local targetPlayer, targetPed = resolveTargetPed(targetSource)

  if not targetPlayer or targetPlayer <= 0 then
    isSpecting = false
    DoScreenFadeIn(500)
    TriggerEvent('Notify', 'negado', 'Não foi possível espectar o jogador. Tente novamente.')
    SendNUIMessage({ action = 'open' })
    SendNUIMessage({ action = 'navigate', data = '/match-manager' })
    SetNuiFocus(true, true)
    if userData and userData.originalBucket then
      TriggerServerEvent('game:stopSpectate', userData.originalBucket)
    end
    return
  end

  if not targetPed then
    isSpecting = false
    DoScreenFadeIn(500)
    TriggerEvent('Notify', 'negado', 'Jogador alvo não encontrado no mundo.')
    SendNUIMessage({ action = 'open' })
    SendNUIMessage({ action = 'navigate', data = '/match-manager' })
    SetNuiFocus(true, true)
    if userData and userData.originalBucket then
      TriggerServerEvent('game:stopSpectate', userData.originalBucket)
    end
    return
  end

  spectateOriginalBucket = userData.originalBucket or 0
  spectateOriginalCoords = userData.originalCoords
  spectateTargetSource = targetSource
  spectateConfigName = userData.configName
  spectateGamePlayers = userData.gamePlayers or {}

  local playerPed = PlayerPedId()
  FreezeEntityPosition(playerPed, false)
  SetEntityVisible(playerPed, false, false)
  NetworkSetInSpectatorMode(true, targetPed)

  setupSafeZoneBlips(userData.safeZone)

  updateSpectateUserData(userData, targetPlayer)

  DoScreenFadeIn(500)
  TriggerEvent('Notify', 'sucesso', 'Você está espectando ' .. userData.name)

  SetNuiFocus(true, true)
  SendNUIMessage({ action = 'open' })
  SendNUIMessage({ action = 'navigate', data = '/spectate' })

  local myTargetSource = targetSource

  Citizen.CreateThread(function()
    while isSpecting do
      SetGameplayCamRelativeHeading(0.0)
      Wait(0)
    end
  end)

  Citizen.CreateThread(function()
    while isSpecting and spectateTargetSource == myTargetSource do
      local currentTargetPlayer = GetPlayerFromServerId(tonumber(myTargetSource))
      local currentTargetPed = currentTargetPlayer and currentTargetPlayer > 0 and GetPlayerPed(currentTargetPlayer) or 0

      if currentTargetPed == 0 or not DoesEntityExist(currentTargetPed) or IsEntityDead(currentTargetPed) then
        if #spectateGamePlayers >= 2 and spectateCurrentUserData and spectateCurrentUserData.user then
          local currentUserId = spectateCurrentUserData.user.userId
          local nextUserId = nil
          for i, p in ipairs(spectateGamePlayers) do
            if tostring(p.userId) ~= tostring(currentUserId) then
              nextUserId = p.userId
              break
            end
          end

          if nextUserId then
            DoScreenFadeOut(300)
            Wait(300)

            local result = lib.callback.await('game:spectateSwitch', false, {
              userId = nextUserId,
              configName = spectateConfigName
            })

            if result then
              local newTargetPlayer, newTargetPed = resolveTargetPed(result.targetSource)
              if newTargetPlayer and newTargetPed then
                NetworkSetInSpectatorMode(false, playerPed)
                Wait(100)
                NetworkSetInSpectatorMode(true, newTargetPed)

                myTargetSource = result.targetSource
                spectateTargetSource = result.targetSource
                spectateGamePlayers = result.gamePlayers or spectateGamePlayers

                spectateCurrentUserData = {
                  user = {
                    org = result.org,
                    name = result.name,
                    userId = result.userId,
                    kills = result.kills,
                    ping = 0
                  }
                }

                DoScreenFadeIn(300)
                TriggerEvent('Notify', 'sucesso', 'Espectando ' .. result.name)

                SendNUIMessage({
                  action = 'spectate:update',
                  data = spectateCurrentUserData
                })
              else
                DoScreenFadeIn(300)
                isSpecting = false
                break
              end
            else
              DoScreenFadeIn(300)
              isSpecting = false
              break
            end
          else
            isSpecting = false
            break
          end
        else
          isSpecting = false
          break
        end
      end

      Wait(2000)
    end

    if not isSpecting then
      NetworkSetInSpectatorMode(false, playerPed)
      FreezeEntityPosition(playerPed, false)
      SetEntityVisible(playerPed, true, false)
      SetEntityCollision(playerPed, true, false)
      SetEntityInvincible(playerPed, false)

      if DoesBlipExist(Blip) then
        RemoveBlip(Blip)
        Blip = nil
      end
      if DoesBlipExist(NextBlip) then
        RemoveBlip(NextBlip)
        NextBlip = nil
      end
      CurrentSafeZone = nil
      NextSafeZone = nil

      TriggerServerEvent('game:stopSpectate', spectateOriginalBucket)
      spectateOriginalBucket = 0
      spectateTargetSource = nil
      spectateGamePlayers = {}
      spectateConfigName = nil
      spectateCurrentUserData = nil
    end
  end)
end)

RegisterNetEvent('game:updateSpectateKills', function(targetSource, newKills)
  if isSpecting then
    SendNUIMessage({
      action = 'spectate:updateKills',
      data = {
        kills = newKills
      }
    })
  end
end)

RegisterNetEvent('game:forceStopSpectate', function()
  if not isSpecting then return end
  cleanupSpectate()
  TriggerEvent('Notify', 'negado', 'O jogador que você estava espectando saiu da partida.')
  SendNUIMessage({ action = 'open' })
  SendNUIMessage({ action = 'navigate', data = '/match-manager' })
  SetNuiFocus(true, true)
end)

RegisterNUICallback('game:cancelSpectate', function(data, cb)
  if isSpecting then
    cleanupSpectate()
    SendNUIMessage({ action = 'close' })
    SetNuiFocus(false, false)
  end
  cb(true)
end)

RegisterNUICallback('game:spectateNext', function(data, cb)
  if not isSpecting or #spectateGamePlayers < 2 then
    cb(false)
    return
  end

  local currentIndex = nil
  for i, p in ipairs(spectateGamePlayers) do
    if tostring(p.userId) == tostring(data.currentUserId) then
      currentIndex = i
      break
    end
  end

  if not currentIndex then
    cb(false)
    return
  end

  local direction = data.direction or 1
  local nextIndex = currentIndex + direction
  if nextIndex > #spectateGamePlayers then nextIndex = 1 end
  if nextIndex < 1 then nextIndex = #spectateGamePlayers end

  local nextPlayer = spectateGamePlayers[nextIndex]
  if not nextPlayer then
    cb(false)
    return
  end

  DoScreenFadeOut(300)
  Wait(300)

  local result = lib.callback.await('game:spectateSwitch', false, {
    userId = nextPlayer.userId,
    configName = spectateConfigName
  })

  if not result then
    DoScreenFadeIn(300)
    TriggerEvent('Notify', 'negado', 'Não foi possível trocar de jogador.')
    cb(false)
    return
  end

  local targetPlayer, targetPed = resolveTargetPed(result.targetSource)

  if not targetPlayer or not targetPed then
    DoScreenFadeIn(300)
    TriggerEvent('Notify', 'negado', 'Jogador não encontrado.')
    cb(false)
    return
  end

  local playerPed = PlayerPedId()
  NetworkSetInSpectatorMode(false, playerPed)
  Wait(100)
  NetworkSetInSpectatorMode(true, targetPed)

  spectateTargetSource = result.targetSource
  spectateGamePlayers = result.gamePlayers or spectateGamePlayers

  spectateCurrentUserData = {
    user = {
      org = result.org,
      name = result.name,
      userId = result.userId,
      kills = result.kills,
      ping = 0
    }
  }

  DoScreenFadeIn(300)

  SendNUIMessage({
    action = 'spectate:update',
    data = spectateCurrentUserData
  })

  cb(true)
end)

RegisterNUICallback('game:kickPlayer', function(data, cb)
  if not data or not data.player then
    cb(false)
    return
  end

  local payload = lib.callback.await('game:kickPlayer', false, data.player)
  SendNUIMessage({ action = 'update', data = 'game:playersMatch' })

  if payload then
    TriggerEvent('Notify', 'sucesso', 'Jogador expulso com sucesso.')
  else
    TriggerEvent('Notify', 'negado', 'Não foi possível expulsar o jogador.')
  end

  if isSpecting then
    cleanupSpectate()
    SendNUIMessage({ action = 'open' })
    SendNUIMessage({ action = 'navigate', data = '/match-manager' })
    SetNuiFocus(true, true)
  end
  cb(true)
end)

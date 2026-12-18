RegisterNetEvent('game:init', function(Type, Coords, SpawnHeight, PlaneRoute, SafeZoneData, TeamIndex)
  GameStarted = true
  LocalTeamIndex = TeamIndex or 1
  ParachuteForced = false
  GroundedPlayer = false
  AntiTKEnabled = true
  TeamPlayerIds = {}
  CurrentPhase = 1
  KillCount = 0
  CurrentGameType = Type
  ReportedDeath = false
  setupAntiTK()
  local GameConfig = Config[Type]
  local GameCoords = Coords

  if SafeZoneData and SafeZoneData.current then
    if type(SafeZoneData.current.center) == "vector3" then
      CurrentSafeZone = {
        center = SafeZoneData.current.center,
        radius = SafeZoneData.current.radius
      }
    elseif type(SafeZoneData.current.center) == "table" and SafeZoneData.current.center.x then
      CurrentSafeZone = {
        center = vector3(
          SafeZoneData.current.center.x,
          SafeZoneData.current.center.y,
          SafeZoneData.current.center.z
        ),
        radius = SafeZoneData.current.radius
      }
    else
      SafeZonePhases = GenerateSafeZonePhases(GameConfig.radius)
      CurrentSafeZone = {
        center = GameCoords,
        radius = SafeZonePhases[1].Radius
      }
    end

    if SafeZoneData.next then
      if type(SafeZoneData.next.center) == "vector3" then
        NextSafeZone = {
          center = SafeZoneData.next.center,
          radius = SafeZoneData.next.radius
        }
      elseif type(SafeZoneData.next.center) == "table" and SafeZoneData.next.center.x then
        NextSafeZone = {
          center = vector3(
            SafeZoneData.next.center.x,
            SafeZoneData.next.center.y,
            SafeZoneData.next.center.z
          ),
          radius = SafeZoneData.next.radius
        }
      end
    end

    CurrentPhase = SafeZoneData.phase or 1

    if SafeZoneData.waitTime and SafeZoneData.moveTime then
      CurrentWaitTime = SafeZoneData.waitTime
      CurrentMoveTime = SafeZoneData.moveTime
    end
  else
    SafeZonePhases = GenerateSafeZonePhases(GameConfig.radius)
    if SafeZonePhases and #SafeZonePhases > 0 then
      CurrentPhaseDuration = SafeZonePhases[1].Duration
    end
    CurrentSafeZone = {
      center = GameCoords,
      radius = SafeZonePhases[1].Radius
    }
  end
  if not GameConfig or not GameConfig.radius then
    return
  end
  if not GameCoords or not GameCoords.x or not GameCoords.y or not GameCoords.z then
    return
  end

  if CurrentSafeZone then
    Radius = CurrentSafeZone.radius
  end

  CreateTitanPlane(GameCoords, SpawnHeight, PlaneRoute)

  Wait(300)
  BlackScreenActive = false
  if IsScreenFadedOut() or IsScreenFadingOut() then
    DoScreenFadeIn(500)
  end
  SendNUIMessage({ action = 'open' })
  SendNUIMessage({ action = 'navigate', data = '/' })
  TriggerEvent('hudActived', false)
  SendNUIMessage({ action = 'game:topInfos', data = { teams = TeamsAlive, players = PlayersAlive, kills = KillCount } })

  Citizen.CreateThread(function()
    while GameStarted do
      if not LocalPlayer.state.lateGame then
        GameStarted = false
        SendNUIMessage({ action = 'close' })
        TriggerEvent('hud:Active', false)
        break
      end
      if CurrentSafeZone and CurrentSafeZone.radius and CurrentSafeZone.radius > 0 and CurrentSafeZone.center then
        DrawMarker(
          1,
          CurrentSafeZone.center.x, CurrentSafeZone.center.y, CurrentSafeZone.center.z - 20.0,
          0.0, 0.0, 0.0,
          0.0, 0.0, 0.0,
          CurrentSafeZone.radius * 2.0,
          CurrentSafeZone.radius * 2.0,
          1000.0,
          255, 0, 0, 100,
          false,
          true,
          2,
          false,
          nil,
          nil,
          false
        )
      end
      DisplayRadar(true)
      local camRot = GetGameplayCamRot()
      SendNUIMessage({ action = 'game:heading', data = math.round(360 - ((camRot.z + 360.0) % 360.0)) })
      Wait(0)
    end
  end)

  Citizen.CreateThread(function()
    local DamageCooldown = GetGameTimer()
    local PhaseStartTime = GetGameTimer()
    local SafeZoneStartTime = GetGameTimer()
    local CurrentSafeZoneStart = CurrentSafeZone
    local TargetSafeZone = CurrentSafeZone
    local IsTransitioning = false
    local WaitTime = CurrentWaitTime or ClientSettings.SafeZone.WAIT_TIME
    local MoveTime = CurrentMoveTime or ClientSettings.SafeZone.MOVE_TIME
    local warned30 = false
    local phaseNotifications = {}


    while GameStarted do
      if not LocalPlayer.state.lateGame then
        GameStarted = false
        break
      end
      local Now = GetGameTimer()
      local PhaseTime = Now - PhaseStartTime
      local timeUntilShrink = WaitTime - PhaseTime

      if not IsTransitioning and not warned30 and timeUntilShrink <= ClientSettings.SafeZone.WARNING_TIME and NextSafeZone then
        warned30 = true
        SendNUIMessage({ action = 'game:gasClosing' })
        -- Adicionar som de aviso
        -- PlaySoundFrontend(-1, "5_SEC_WARNING", "HUD_MINI_GAME_SOUNDSET", 1)
      end

      -- Iniciar movimento do círculo quando o tempo de espera acabar
      if not IsTransitioning and PhaseTime >= WaitTime and NextSafeZone then
        IsTransitioning = true
        SafeReducing = true
        SafeZoneStartTime = Now
        CurrentSafeZoneStart = CurrentSafeZone
        TargetSafeZone = NextSafeZone
        SendNUIMessage({ action = 'game:gasMoving' })
        -- PlaySoundFrontend(-1, "FLIGHT_SCHOOL_LESSON_PASSED", "HUD_AWARDS", 1)
      end

      if IsTransitioning then
        local elapsedMove = (Now - SafeZoneStartTime)
        if elapsedMove >= MoveTime then
          IsTransitioning = false
          SafeReducing = false
          CurrentSafeZone = TargetSafeZone
          Radius = TargetSafeZone and TargetSafeZone.radius or Radius
          CurrentPhase = CurrentPhase + 1

          warned30 = false

          PhaseStartTime = Now

          if CurrentWaitTime and CurrentMoveTime then
            WaitTime = CurrentWaitTime
            MoveTime = CurrentMoveTime
          end
        else
          local t = Clamp(elapsedMove / MoveTime, 0.0, 1.0)
          local NewX = Lerp(CurrentSafeZoneStart.center.x, TargetSafeZone.center.x, t)
          local NewY = Lerp(CurrentSafeZoneStart.center.y, TargetSafeZone.center.y, t)
          local NewZ = Lerp(CurrentSafeZoneStart.center.z, TargetSafeZone.center.z, t)
          local NewRadius = Lerp(CurrentSafeZoneStart.radius, TargetSafeZone.radius, t)
          CurrentSafeZone = { center = vector3(NewX, NewY, NewZ), radius = NewRadius }
          Radius = NewRadius
        end
      end

      local remainingMs
      local statusText = ""

      if IsTransitioning then
        remainingMs = MoveTime - (Now - SafeZoneStartTime)
        statusText = "Círculo reduzindo"
      else
        remainingMs = WaitTime - PhaseTime
        statusText = "Próximo círculo"

        if (remainingMs % 10000) < 100 then
          local secondsLeft = math.floor(remainingMs / 1000)
        end
      end

      SendNUIMessage({
        action = 'game:topInfos',
        data = {
          time = (FormatTimeMMSS(remainingMs)),
          teams = TeamsAlive,
          players = PlayersAlive,
          kills = KillCount,
          status = statusText
        }
      })

      local PlayerPed = PlayerPedId()
      local PlayerCoords = GetEntityCoords(PlayerPed)

      if CurrentSafeZone and CurrentSafeZone.center and CurrentSafeZone.radius then
        local safetyMargin = ClientSettings.SafeZone.SAFETY_MARGIN
        local effectiveRadius = CurrentSafeZone.radius - safetyMargin
        local Dist = #(vector2(PlayerCoords.x, PlayerCoords.y) - vector2(CurrentSafeZone.center.x, CurrentSafeZone.center.y))

        if Dist > effectiveRadius then
          if (Now - DamageCooldown > ClientSettings.SafeZone.DAMAGE_INTERVAL) then
            local Health = GetEntityHealth(PlayerPed)
            local newHealth = Health - ClientSettings.SafeZone.DAMAGE_AMOUNT

            if newHealth > 0 then
              SetEntityHealth(PlayerPed, newHealth)
            end

            DamageCooldown = Now
          end
        end
      end

      Wait(1000)
    end
    AntiTKEnabled = false
    disableAntiTK()
    TeamPlayerIds = {}
    CleanupTitanPlane()
  end)

  Citizen.CreateThread(function()
    while GameStarted do
      if DoesBlipExist(Blip) then
        RemoveBlip(Blip)
      end

      if CurrentSafeZone and CurrentSafeZone.center and CurrentSafeZone.radius then
        Blip = AddBlipForRadius(CurrentSafeZone.center.x, CurrentSafeZone.center.y, CurrentSafeZone.center.z,
          CurrentSafeZone.radius + 0.0)
        SetBlipSprite(Blip, 10)
        SetBlipColour(Blip, 1)
        SetBlipAlpha(Blip, 200)
      end

      if DoesBlipExist(NextBlip) then
        RemoveBlip(NextBlip)
      end

      if NextSafeZone and NextSafeZone.center and NextSafeZone.radius then
        NextBlip = AddBlipForRadius(NextSafeZone.center.x, NextSafeZone.center.y, NextSafeZone.center.z,
          NextSafeZone.radius + 0.0)
        SetBlipSprite(NextBlip, 10)
        SetBlipColour(NextBlip, 0)
        SetBlipAlpha(NextBlip, 255)
      end

      Wait(500)
    end

    if DoesBlipExist(Blip) then
      RemoveBlip(Blip)
    end
    if DoesBlipExist(NextBlip) then
      RemoveBlip(NextBlip)
    end
  end)

  Citizen.CreateThread(function()
    local lastPositionUpdate = 0
    local positionCooldown = ClientSettings.Allies.POSITION_UPDATE_INTERVAL

    while GameStarted do
      if LocalPlayer.state.lateGame then
        local currentTime = GetGameTimer()

        if (currentTime - lastPositionUpdate) >= positionCooldown then
          local PlayerPed = PlayerPedId()
          local PlayerCoords = GetEntityCoords(PlayerPed)
          TriggerServerEvent('game:updatePosition', PlayerCoords)
          lastPositionUpdate = currentTime
        end
      end
      Wait(1000)
    end
  end)

  Citizen.CreateThread(function()
    while GameStarted do
      if LocalPlayer.state.lateGame then
        local PlayerCoords = GetEntityCoords(PlayerPedId())
        if not PlayerAttachedToPlane then
          for playerId, _ in pairs(AllySources) do
            if playerId ~= GetPlayerServerId(PlayerId()) then
              local targetPlayer = GetPlayerFromServerId(playerId)
              if targetPlayer ~= -1 then
                local targetPed = GetPlayerPed(targetPlayer)
                if targetPed and targetPed ~= 0 and DoesEntityExist(targetPed) then
                  local coords = GetEntityCoords(targetPed)
                  local distance = #(PlayerCoords - coords)
                  if distance <= ClientSettings.Allies.MAX_DISPLAY_DISTANCE then
                    local allyInfo = AllyNames[playerId]
                    local fullName = allyInfo and allyInfo.full_name or "Jogador"
                    local colorData = ClientSettings.TeamColors[LocalTeamIndex] or ClientSettings.TeamColors[1]
                    local displayText = '[' .. math.floor(distance) .. 'm] - ' .. colorData.text .. fullName
                    DrawText3D(coords.x, coords.y, coords.z + 1.2, displayText)
                  end
                end
              end
            end
          end
        end
      end
      Wait(0)
    end
  end)

  Citizen.CreateThread(function()
    while GameStarted do
      if LocalPlayer.state.lateGame then
        local PlayerPed = PlayerPedId()
        local PlayerCoords = GetEntityCoords(PlayerPed)
        local HeightAboveGround = GetEntityHeightAboveGround(PlayerPed)
        if HeightAboveGround <= ClientSettings.Landing.MAX_HEIGHT and HeightAboveGround > ClientSettings.Landing.MIN_HEIGHT and not GroundedPlayer then
          local ParachuteState = GetPedParachuteState(PlayerPed)
          if ParachuteState ~= 0 then
            ClearPedTasks(PlayerPed)
            ClearPedTasksImmediately(PlayerPed)
          end
          ClearPedTasks(PlayerPed)
          ClearPedTasksImmediately(PlayerPed)
          local Hit, _, _, _, GroundZ = GetGroundZFor_3dCoord(PlayerCoords.x, PlayerCoords.y, PlayerCoords.z, false)
          if Hit and GroundZ then
            SetEntityCoords(PlayerPed, PlayerCoords.x, PlayerCoords.y, GroundZ + ClientSettings.Landing.GROUND_OFFSET,
              false, false, false, true)
          else
            local NewZ = PlayerCoords.z - HeightAboveGround + ClientSettings.Landing.GROUND_OFFSET
            SetEntityCoords(PlayerPed, PlayerCoords.x, PlayerCoords.y, NewZ, false, false, false, true)
          end
          Wait(100)
          ClearPedTasks(PlayerPed)
          GroundedPlayer = true
          ParachuteForced = true
        end
      end

      local weapons = {
        [GetHashKey('weapon_pistol')] = 'weapon_pistol',
        [GetHashKey('weapon_pistol_mk2')] = 'weapon_pistol_mk2',
        [GetHashKey('weapon_combatpistol')] = 'weapon_combatpistol',
        [GetHashKey('weapon_appistol')] = 'weapon_appistol',
        [GetHashKey('weapon_stungun')] = 'weapon_stungun',
        [GetHashKey('weapon_pistol50')] = 'weapon_pistol50',
        [GetHashKey('weapon_snspistol')] = 'weapon_snspistol',
        [GetHashKey('weapon_snspistol_mk2')] = 'weapon_snspistol_mk2',
        [GetHashKey('weapon_heavypistol')] = 'weapon_heavypistol',
        [GetHashKey('weapon_vintagepistol')] = 'weapon_vintagepistol',
        [GetHashKey('weapon_flaregun')] = 'weapon_flaregun',
        [GetHashKey('weapon_marksmanpistol')] = 'weapon_marksmanpistol',
        [GetHashKey('weapon_revolver')] = 'weapon_revolver',
        [GetHashKey('weapon_revolver_mk2')] = 'weapon_revolver_mk2',
        [GetHashKey('weapon_doubleaction')] = 'weapon_doubleaction',
        [GetHashKey('weapon_raypistol')] = 'weapon_raypistol',
        [GetHashKey('weapon_ceramicpistol')] = 'weapon_ceramicpistol',
        [GetHashKey('weapon_navyrevolver')] = 'weapon_navyrevolver',
        [GetHashKey('weapon_gadgetpistol')] = 'weapon_gadgetpistol',

        [GetHashKey('weapon_microsmg')] = 'weapon_microsmg',
        [GetHashKey('weapon_smg')] = 'weapon_smg',
        [GetHashKey('weapon_smg_mk2')] = 'weapon_smg_mk2',
        [GetHashKey('weapon_assaultsmg')] = 'weapon_assaultsmg',
        [GetHashKey('weapon_combatpdw')] = 'weapon_combatpdw',
        [GetHashKey('weapon_machinepistol')] = 'weapon_machinepistol',
        [GetHashKey('weapon_minismg')] = 'weapon_minismg',
        [GetHashKey('weapon_raycarbine')] = 'weapon_raycarbine',

        [GetHashKey('weapon_pumpshotgun')] = 'weapon_pumpshotgun',
        [GetHashKey('weapon_pumpshotgun_mk2')] = 'weapon_pumpshotgun_mk2',
        [GetHashKey('weapon_sawnoffshotgun')] = 'weapon_sawnoffshotgun',
        [GetHashKey('weapon_assaultshotgun')] = 'weapon_assaultshotgun',
        [GetHashKey('weapon_bullpupshotgun')] = 'weapon_bullpupshotgun',
        [GetHashKey('weapon_musket')] = 'weapon_musket',
        [GetHashKey('weapon_heavyshotgun')] = 'weapon_heavyshotgun',
        [GetHashKey('weapon_dbshotgun')] = 'weapon_dbshotgun',
        [GetHashKey('weapon_autoshotgun')] = 'weapon_autoshotgun',
        [GetHashKey('weapon_combatshotgun')] = 'weapon_combatshotgun',

        [GetHashKey('weapon_assaultrifle')] = 'weapon_assaultrifle',
        [GetHashKey('weapon_assaultrifle_mk2')] = 'weapon_assaultrifle_mk2',
        [GetHashKey('weapon_carbinerifle')] = 'weapon_carbinerifle',
        [GetHashKey('weapon_carbinerifle_mk2')] = 'weapon_carbinerifle_mk2',
        [GetHashKey('weapon_advancedrifle')] = 'weapon_advancedrifle',
        [GetHashKey('weapon_specialcarbine')] = 'weapon_specialcarbine',
        [GetHashKey('weapon_specialcarbine_mk2')] = 'weapon_specialcarbine_mk2',
        [GetHashKey('weapon_bullpuprifle')] = 'weapon_bullpuprifle',
        [GetHashKey('weapon_bullpuprifle_mk2')] = 'weapon_bullpuprifle_mk2',
        [GetHashKey('weapon_compactrifle')] = 'weapon_compactrifle',
        [GetHashKey('weapon_militaryrifle')] = 'weapon_militaryrifle',
        [GetHashKey('weapon_heavyrifle')] = 'weapon_heavyrifle',
        [GetHashKey('weapon_tacticalrifle')] = 'weapon_tacticalrifle',

        [GetHashKey('weapon_mg')] = 'weapon_mg',
        [GetHashKey('weapon_combatmg')] = 'weapon_combatmg',
        [GetHashKey('weapon_combatmg_mk2')] = 'weapon_combatmg_mk2',
        [GetHashKey('weapon_gusenberg')] = 'weapon_gusenberg',

        [GetHashKey('weapon_sniperrifle')] = 'weapon_sniperrifle',
        [GetHashKey('weapon_heavysniper')] = 'weapon_heavysniper',
        [GetHashKey('weapon_heavysniper_mk2')] = 'weapon_heavysniper_mk2',
        [GetHashKey('weapon_marksmanrifle')] = 'weapon_marksmanrifle',
        [GetHashKey('weapon_marksmanrifle_mk2')] = 'weapon_marksmanrifle_mk2',

        [GetHashKey('weapon_dagger')] = 'weapon_dagger',
        [GetHashKey('weapon_bat')] = 'weapon_bat',
        [GetHashKey('weapon_bottle')] = 'weapon_bottle',
        [GetHashKey('weapon_crowbar')] = 'weapon_crowbar',
        [GetHashKey('weapon_unarmed')] = 'weapon_unarmed',
        [GetHashKey('weapon_flashlight')] = 'weapon_flashlight',
        [GetHashKey('weapon_golfclub')] = 'weapon_golfclub',
        [GetHashKey('weapon_hammer')] = 'weapon_hammer',
        [GetHashKey('weapon_hatchet')] = 'weapon_hatchet',
        [GetHashKey('weapon_knuckle')] = 'weapon_knuckle',
        [GetHashKey('weapon_knife')] = 'weapon_knife',
        [GetHashKey('weapon_machete')] = 'weapon_machete',
        [GetHashKey('weapon_switchblade')] = 'weapon_switchblade',
        [GetHashKey('weapon_nightstick')] = 'weapon_nightstick',
        [GetHashKey('weapon_wrench')] = 'weapon_wrench',
        [GetHashKey('weapon_battleaxe')] = 'weapon_battleaxe',
        [GetHashKey('weapon_poolcue')] = 'weapon_poolcue',
        [GetHashKey('weapon_stone_hatchet')] = 'weapon_stone_hatchet',

        [GetHashKey('weapon_grenade')] = 'weapon_grenade',
        [GetHashKey('weapon_bzgas')] = 'weapon_bzgas',
        [GetHashKey('weapon_molotov')] = 'weapon_molotov',
        [GetHashKey('weapon_stickybomb')] = 'weapon_stickybomb',
        [GetHashKey('weapon_proxmine')] = 'weapon_proxmine',
        [GetHashKey('weapon_snowball')] = 'weapon_snowball',
        [GetHashKey('weapon_pipebomb')] = 'weapon_pipebomb',
        [GetHashKey('weapon_ball')] = 'weapon_ball',
        [GetHashKey('weapon_smokegrenade')] = 'weapon_smokegrenade',
        [GetHashKey('weapon_flare')] = 'weapon_flare',
        [GetHashKey('weapon_petrolcan')] = 'weapon_petrolcan',
        [GetHashKey('weapon_fireextinguisher')] = 'weapon_fireextinguisher',
        [GetHashKey('weapon_hazardcan')] = 'weapon_hazardcan'
      }

      local playerPed = PlayerPedId()
      local health = GetEntityHealth(playerPed)
      local maxHealth = GetEntityMaxHealth(playerPed)
      local weaponIsUsing = weapons[GetSelectedPedWeapon(playerPed)] and weapons[GetSelectedPedWeapon(playerPed)] or
          'weapon_unarmed'
      local armor = GetPedArmour(playerPed)

      local healthPercentage = ((health - 100) / (maxHealth - 100)) * 100
      local amoutAmmo = GetAmmoInPedWeapon(playerPed, weaponIsUsing)
      local _, ammo = GetAmmoInClip(playerPed, weaponIsUsing)
      local ammoInClip = amoutAmmo - ammo
      SendNUIMessage({
        action = 'game:playerInfos',
        data = {
          health = healthPercentage,
          hotkey = 1,
          weapon = weaponIsUsing,
          ammo = ammo,
          inClip = ammoInClip,
          armor = armor
        }
      })
      Wait(1)
    end
  end)

  Citizen.CreateThread(function()
    while GameStarted do
      if LocalPlayer.state.lateGame then
        for playerId, blip in pairs(TeamBlips) do
          if DoesBlipExist(blip) then
            RemoveBlip(blip)
          end
        end
        TeamBlips = {}
        if not PlayerAttachedToPlane then
          for playerId, _ in pairs(AllySources) do
            if playerId ~= GetPlayerServerId(PlayerId()) then
              local targetPlayer = GetPlayerFromServerId(playerId)
              if targetPlayer ~= -1 then
                local targetPed = GetPlayerPed(targetPlayer)
                if targetPed and targetPed ~= 0 and DoesEntityExist(targetPed) then
                  local blip = AddBlipForEntity(targetPed)
                  SetBlipSprite(blip, 1)
                  local colorData = ClientSettings.TeamColors[LocalTeamIndex] or ClientSettings.TeamColors[1]
                  SetBlipColour(blip, colorData.blip)
                  SetBlipScale(blip, 0.7)
                  SetBlipShowCone(blip, true)
                  SetBlipAsShortRange(blip, false)
                  SetBlipDisplay(blip, 6)
                  BeginTextCommandSetBlipName("STRING")
                  local allyInfo = AllyNames[playerId]
                  local fullName = allyInfo and allyInfo.full_name or "Jogador"
                  local userId = allyInfo and allyInfo.user_id or playerId
                  AddTextComponentString(fullName .. " (#" .. userId .. ")")
                  EndTextCommandSetBlipName(blip)
                  TeamBlips[playerId] = blip
                end
              end
            end
          end
        end
      end
      Wait(ClientSettings.Allies.BLIP_UPDATE_INTERVAL)
    end
    for playerId, blip in pairs(TeamBlips) do
      if DoesBlipExist(blip) then
        RemoveBlip(blip)
      end
    end
    TeamBlips = {}
  end)

  Citizen.CreateThread(function()
    local lastParachuteForce = 0
    local parachuteForceInterval = ClientSettings.Parachute.CHECK_INTERVAL

    while GameStarted do
      if LocalPlayer.state.lateGame and not PlayerAttachedToPlane then
        local ped = PlayerPedId()
        local inFall = IsPedInParachuteFreeFall(ped) or IsPedFalling(ped)
        local currentTime = GetGameTimer()

        if inFall and not GroundedPlayer then
          if not HasPedGotWeapon(ped, GetHashKey("GADGET_PARACHUTE"), false) then
            GiveWeaponToPed(ped, GetHashKey("GADGET_PARACHUTE"), 1000, true, true)
          end

          local hag = GetEntityHeightAboveGround(ped)
          local pState = GetPedParachuteState(ped) or 0

          if (currentTime - lastParachuteForce) >= parachuteForceInterval then
            if hag <= ClientSettings.Parachute.FORCE_OPEN_HEIGHT and pState ~= 2 and pState ~= 3 then
              ForcePedToOpenParachute(ped)
              TaskParachute(ped, true)
              ParachuteForced = true
              lastParachuteForce = currentTime
            end
          end
        end
      end
      Wait(50)
    end
  end)
end)

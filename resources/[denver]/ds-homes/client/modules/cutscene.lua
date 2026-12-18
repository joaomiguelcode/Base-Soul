function startCutscene(clonedPed)
  local ped = PlayerPedId()
  for i = 0, 12 do
    SetPedComponentVariation(clonedPed, i, GetPedDrawableVariation(ped, i), GetPedTextureVariation(ped, i),
      GetPedPaletteVariation(ped, i))
  end

  for i = 0, 9 do
    local propIndex = GetPedPropIndex(ped, i)
    if propIndex ~= -1 then
      SetPedPropIndex(clonedPed, i, propIndex, GetPedPropTextureIndex(ped, i), true)
    end
  end

  SetPedHairColor(clonedPed, GetPedHairColor(ped), GetPedHairHighlightColor(ped))

  RequestCutscene("fix_agy_int1", 8)
  DoScreenFadeIn(0)
  local timeout = GetGameTimer() + 10000
  while not CanRequestAssetsForCutsceneEntity() and GetGameTimer() < timeout do
    Wait(0)
  end

  if CanRequestAssetsForCutsceneEntity() then
    SetCutsceneEntityStreamingFlags("MP_1", 0, 1)
    RegisterEntityForCutscene(clonedPed, "MP_1", 0, 0, 64)

    timeout = GetGameTimer() + 10000
    while not HasCutsceneLoaded() and GetGameTimer() < timeout do
      Wait(0)
    end

    if HasCutsceneLoaded() then
      StartCutscene(4)
      CreateThread(function()
        Wait(100)
        if IsCutsceneActive() then
          local coords = GetWorldCoordFromScreenCoord(0.5, 0.5)
          NewLoadSceneStartSphere(coords.x, coords.y, coords.z, 1000, 0)
        end
      end)
      SetTimeout(4000, function()
        if IsCutsceneActive() then
          StopCutsceneImmediately()
        end
        if DoesEntityExist(clonedPed) then
          DeleteEntity(clonedPed)
        end
      end)
    end
  end
end

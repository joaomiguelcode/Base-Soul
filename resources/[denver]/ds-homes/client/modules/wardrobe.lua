nearWardrobe = false

function GetPedAppearanceData()
  local ped = PlayerPedId()
  local data = { components = {}, props = {} }

  for i = 0, 11 do
    data.components[tostring(i)] = {
      drawable = GetPedDrawableVariation(ped, i),
      texture = GetPedTextureVariation(ped, i),
    }
  end

  for i = 0, 8 do
    data.props[tostring(i)] = {
      drawable = GetPedPropIndex(ped, i),
      texture = GetPedPropTextureIndex(ped, i),
    }
  end

  return data
end

RegisterNetEvent('homes:applyOutfitClient', function(data)
  if not data then return end
  local ped = PlayerPedId()

  if data.components then
    for i, comp in pairs(data.components) do
      SetPedComponentVariation(ped, tonumber(i), comp.drawable, comp.texture, 0)
    end
  end

  if data.props then
    for i, prop in pairs(data.props) do
      if prop.drawable >= 0 then
        SetPedPropIndex(ped, tonumber(i), prop.drawable, prop.texture, true)
      else
        ClearPedProp(ped, tonumber(i))
      end
    end
  end
end)

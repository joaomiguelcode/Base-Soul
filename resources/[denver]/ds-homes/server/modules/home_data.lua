RPC.register('homes:getHomeDataWithInterior', function(source, homeName, ownerId)
  local user_id = Adapter:getUserId(source)
  if not user_id then
    DebugPrint("[GET HOME DATA] User ID não encontrado!", "error")
    return nil
  end

  local effectiveOwnerId = ownerId or user_id

  local buildingName = homeName
  if homeName:match(" %- Apt %d+") then
    buildingName = homeName:match("(.+) %- Apt %d+")
  end

  DebugPrint(string.format("[GET HOME DATA] Buscando casa: homeName='%s', buildingName='%s', effectiveOwnerId=%d",
    homeName or "nil", buildingName or "nil", effectiveOwnerId), "info")

  local homeConfig = nil
  for _, home in ipairs(CFG['homes']) do
    if home.name == buildingName then
      homeConfig = home
      break
    end
  end

  if not homeConfig then
    DebugPrint(string.format("Casa '%s' não encontrada no config!", buildingName), "error")
    return nil
  end

  local userHome = exports.oxmysql:query_async(
    "SELECT interior FROM ds_homes WHERE user_id = ? AND (name = ? OR building_name = ?)", {
      effectiveOwnerId,
      homeName,
      buildingName
    })

  DebugPrint(string.format("[GET HOME DATA] Query retornou: %s registros", userHome and #userHome or "nil"), "info")

  local customInterior = nil
  if userHome and userHome[1] then
    customInterior = userHome[1].interior
    DebugPrint(string.format("[GET HOME DATA] Interior do banco: '%s'", customInterior or "NULL"), "info")
  else
    DebugPrint(string.format("[GET HOME DATA] Nenhum registro encontrado no banco para user_id=%d", effectiveOwnerId),
      "warning")
  end

  local homeDataCopy = {}
  for k, v in pairs(homeConfig) do
    homeDataCopy[k] = v
  end

  if customInterior and customInterior ~= "" then
    homeDataCopy.interior = customInterior
    DebugPrint(
    string.format("[GET HOME DATA] Usando interior customizado '%s' para casa '%s'", customInterior, homeName), "success")
  else
    DebugPrint(
    string.format("[GET HOME DATA] Usando interior padrão '%s' para casa '%s'", homeConfig.interior, homeName), "info")
  end

  return homeDataCopy
end)

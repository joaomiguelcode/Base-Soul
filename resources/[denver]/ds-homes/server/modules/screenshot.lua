local screenshotInProgress = false
local currentHomeIndex = 1
local totalScreenshots = 0
local failedScreenshots = 0

local SCREENSHOT_FOLDER = "screenshots/homes/"

local function getPlayerForScreenshot()
  local players = GetPlayers()
  if #players > 0 then
    return tonumber(players[1])
  end
  return nil
end

local function sanitizeFileName(name)
  local sanitized = name:gsub("[^%w%s%-]", "")
  sanitized = sanitized:gsub("%s+", "_")
  return sanitized
end

local function captureHomeScreenshot(homeIndex, callback)
  local home = CFG['homes'][homeIndex]
  if not home then
    return callback(false, "Casa não encontrada")
  end

  local player = getPlayerForScreenshot()
  if not player then
    return callback(false, "Nenhum jogador online para tirar screenshot")
  end

  print(string.format("[SCREENSHOT] Preparando screenshot para casa %d/%d: %s", homeIndex, #CFG['homes'], home.name))

  local result = lib.callback.await('homes:screenshot:prepare', player, home)

  if not result or not result.success then
    print(string.format("[SCREENSHOT] Erro ao preparar câmera: %s", result and result.error or "Erro desconhecido"))
    return callback(false, result and result.error or "Erro desconhecido")
  end

  Wait(1500)

  local fileName = SCREENSHOT_FOLDER .. sanitizeFileName(home.name) .. ".jpg"

  exports['screenshot-basic']:requestClientScreenshot(player, {
    fileName = fileName,
    encoding = 'jpg',
    quality = 0.95
  }, function(err, data)
    TriggerClientEvent('homes:screenshot:cleanup', player)

    if err then
      print(string.format("[SCREENSHOT] Erro ao capturar screenshot: %s", err))
      return callback(false, err)
    end

    print(string.format("[SCREENSHOT] Screenshot salva: %s", fileName))
    callback(true)
  end)
end

local function processNextScreenshot()
  if currentHomeIndex > #CFG['homes'] then
    screenshotInProgress = false
    print(string.format("[SCREENSHOT] Processo finalizado! Total: %d | Sucesso: %d | Falhas: %d",
      #CFG['homes'], totalScreenshots, failedScreenshots))
    return
  end

  captureHomeScreenshot(currentHomeIndex, function(success, error)
    if success then
      totalScreenshots = totalScreenshots + 1
    else
      failedScreenshots = failedScreenshots + 1
      print(string.format("[SCREENSHOT] Falha na casa %d: %s", currentHomeIndex, error or "Erro desconhecido"))
    end

    currentHomeIndex = currentHomeIndex + 1
    Wait(2000)
    processNextScreenshot()
  end)
end

RegisterCommand('screenshot:homes', function(source, args, rawCommand)
  if screenshotInProgress then
    print("[SCREENSHOT] Já existe um processo de screenshot em andamento")
    if source ~= 0 then
      TriggerClientEvent("Notify", source, "aviso", _L('screenshot_already_in_progress'), 5000)
    end
    return
  end

  local player = getPlayerForScreenshot()
  if not player then
    print("[SCREENSHOT] Nenhum jogador online para tirar screenshots")
    if source ~= 0 then
      TriggerClientEvent("Notify", source, "negado", _L('screenshot_no_player'), 5000)
    end
    return
  end

  screenshotInProgress = true
  currentHomeIndex = 1
  totalScreenshots = 0
  failedScreenshots = 0

  print(string.format("[SCREENSHOT] Iniciando processo de screenshot de %d casas", #CFG['homes']))
  if source ~= 0 then
    TriggerClientEvent("Notify", source, "sucesso", _L('screenshot_starting', #CFG['homes']), 5000)
  end

  processNextScreenshot()
end, false)

RegisterCommand('screenshot:home', function(source, args, rawCommand)
  local homeIndex = tonumber(args[1])
  if not homeIndex then
    print("[SCREENSHOT] Uso: screenshot:home <índice da casa>")
    if source ~= 0 then
      TriggerClientEvent("Notify", source, "aviso", _L('screenshot_usage'), 5000)
    end
    return
  end

  local player = getPlayerForScreenshot()
  if not player then
    print("[SCREENSHOT] Nenhum jogador online para tirar screenshot")
    if source ~= 0 then
      TriggerClientEvent("Notify", source, "negado", _L('screenshot_single_no_player'), 5000)
    end
    return
  end

  captureHomeScreenshot(homeIndex, function(success, error)
    if success then
      print(string.format("[SCREENSHOT] Screenshot da casa %d enviada com sucesso!", homeIndex))
      if source ~= 0 then
        TriggerClientEvent("Notify", source, "sucesso", _L('screenshot_single_success', homeIndex), 5000)
      end
    else
      print(string.format("[SCREENSHOT] Erro na casa %d: %s", homeIndex, error or "Erro desconhecido"))
      if source ~= 0 then
        TriggerClientEvent("Notify", source, "negado", _L('screenshot_error', error or "Erro desconhecido"), 5000)
      end
    end
  end)
end, false)

local furnitureScreenshotInProgress = false
local currentFurnitureIndex = 1
local totalFurnitureScreenshots = 0
local failedFurnitureScreenshots = 0

local FURNITURE_SCREENSHOT_FOLDER = "screenshots/furniture/"

local function captureFurnitureScreenshot(furnitureIndex, callback)
  local furniture = CFG['furniture'][furnitureIndex]
  if not furniture then
    return callback(false, "Mobília não encontrada")
  end

  local player = getPlayerForScreenshot()
  if not player then
    return callback(false, "Nenhum jogador online para tirar screenshot")
  end

  print(string.format("[SCREENSHOT] [%d/%d] %s", furnitureIndex, #CFG['furniture'], furniture.name))

  local result = lib.callback.await('homes:screenshot:furniture:prepare', player, furniture)

  if not result or not result.success then
    print(string.format("[SCREENSHOT] Pulando mobília %d: %s", furnitureIndex, result and result.error or "Erro desconhecido"))
    TriggerClientEvent('homes:screenshot:furniture:cleanup', player)
    return callback(false, result and result.error or "Erro desconhecido")
  end

  Wait(300)

  local fileName = FURNITURE_SCREENSHOT_FOLDER .. furniture.id .. "_" .. sanitizeFileName(furniture.name) .. ".jpg"

  exports['screenshot-basic']:requestClientScreenshot(player, {
    fileName = fileName,
    encoding = 'jpg',
    quality = 0.92
  }, function(err, data)
    TriggerClientEvent('homes:screenshot:furniture:cleanup', player)

    if err then
      print(string.format("[SCREENSHOT] Erro ao capturar: %s", err))
      return callback(false, err)
    end

    callback(true)
  end)
end

local function processNextFurnitureScreenshot()
  if currentFurnitureIndex > #CFG['furniture'] then
    furnitureScreenshotInProgress = false
    print(string.format("[SCREENSHOT] ========== CONCLUÍDO =========="))
    print(string.format("[SCREENSHOT] Total: %d | Sucesso: %d | Falhas: %d", #CFG['furniture'], totalFurnitureScreenshots, failedFurnitureScreenshots))
    print(string.format("[SCREENSHOT] ================================"))
    return
  end

  captureFurnitureScreenshot(currentFurnitureIndex, function(success, error)
    if success then
      totalFurnitureScreenshots = totalFurnitureScreenshots + 1
    else
      failedFurnitureScreenshots = failedFurnitureScreenshots + 1
    end

    currentFurnitureIndex = currentFurnitureIndex + 1
    Wait(500)
    processNextFurnitureScreenshot()
  end)
end

RegisterCommand('screenshot:furniture', function(source, args, rawCommand)
  if furnitureScreenshotInProgress then
    print("[SCREENSHOT] Já existe um processo de screenshot de mobílias em andamento")
    if source ~= 0 then
      TriggerClientEvent("Notify", source, "aviso", _L('screenshot_already_in_progress'), 5000)
    end
    return
  end

  local player = getPlayerForScreenshot()
  if not player then
    print("[SCREENSHOT] Nenhum jogador online para tirar screenshots")
    if source ~= 0 then
      TriggerClientEvent("Notify", source, "negado", _L('screenshot_no_player'), 5000)
    end
    return
  end

  local folderPath = GetResourcePath(GetCurrentResourceName()) .. "/" .. FURNITURE_SCREENSHOT_FOLDER
  os.execute('mkdir "' .. folderPath:gsub("/", "\\") .. '"')

  furnitureScreenshotInProgress = true
  currentFurnitureIndex = 1
  totalFurnitureScreenshots = 0
  failedFurnitureScreenshots = 0

  print(string.format("[SCREENSHOT] Iniciando processo de screenshot de %d mobílias", #CFG['furniture']))
  if source ~= 0 then
    TriggerClientEvent("Notify", source, "sucesso", _L('screenshot_starting_furniture', #CFG['furniture']), 5000)
  end

  processNextFurnitureScreenshot()
end, false)

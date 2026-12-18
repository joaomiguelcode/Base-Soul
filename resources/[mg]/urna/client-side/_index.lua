RPC = lib.callback
local Cooldown
local UrnObjects = {}
local UrnHoverInserted = false

local function urnHoverTables()
  local tables = {}

  for _, pos in pairs(Config.urnPositions) do
    tables[#tables + 1] = { pos.x, pos.y, pos.z, 2.5, "E", "Urna Eleitoral", "Pressione para votar" }
  end

  return tables
end

local function insertUrnHover()
  if UrnHoverInserted then return end

  TriggerEvent("hoverfy:Insert", urnHoverTables())
  UrnHoverInserted = true
end

local function removeUrnHover()
  if not UrnHoverInserted then return end

  TriggerEvent("hoverfy:Remove", urnHoverTables())
  UrnHoverInserted = false
end

local function loadUrnModel()
  local model = Config.prop
  local hash = type(model) == 'number' and model or GetHashKey(model)

  if not IsModelValid(hash) then
    print(('[urna] Modelo de prop inválido: %s'):format(tostring(model)))
    return false
  end

  RequestModel(hash)

  local timeout = GetGameTimer() + 5000
  while not HasModelLoaded(hash) and GetGameTimer() < timeout do
    Wait(10)
  end

  if not HasModelLoaded(hash) then
    print(('[urna] Falha ao carregar modelo de prop: %s'):format(tostring(model)))
    return false
  end

  return hash
end

local function removeUrnProps()
  for _, object in pairs(UrnObjects) do
    if DoesEntityExist(object) then
      DeleteEntity(object)
    end
  end

  UrnObjects = {}
  removeUrnHover()
end

local function createUrnProps()
  removeUrnProps()

  local hash = loadUrnModel()
  if not hash then return end

  local created = 0
  for index, pos in pairs(Config.urnPositions) do
    local object = CreateObjectNoOffset(hash, pos.x, pos.y, pos.z, false, false, false)

    if DoesEntityExist(object) then
      SetEntityHeading(object, pos.w or 0.0)
      FreezeEntityPosition(object, true)
      SetEntityCollision(object, true, true)
      UrnObjects[index] = object
      created = created + 1
    end
  end

  SetModelAsNoLongerNeeded(hash)

  if created > 0 then
    insertUrnHover()
  end
end

local function refreshUrnProps(active)
  if active then
    createUrnProps()
  else
    removeUrnProps()
  end
end

local function handleUrnInteraction()
  if Cooldown and Cooldown > GetGameTimer() then
    return
  end

  if GlobalState.urnaEleicaoAtiva == false then
    TriggerEvent('Notify', 'importante', 'A urna está desativada no momento.', 8000)
    return
  end

  if GlobalState.urnaPropsCriados ~= true then
    return
  end

  local gate = RPC.await('urn.canVote')
  if not gate or not gate.can then
    if gate and gate.reason == 'already_voted' then
      TriggerEvent('Notify', 'negado', 'Você já registrou seu voto nesta eleição.', 8000)
    elseif gate and gate.reason == 'result_day' then
      TriggerEvent('Notify', 'importante', 'A votação não está disponível (dia do resultado).', 8000)
    elseif gate and gate.reason == 'urn_disabled' then
      TriggerEvent('Notify', 'importante', 'A urna está desativada no momento.', 8000)
    elseif gate and gate.reason == 'no_character' then
      TriggerEvent('Notify', 'negado', 'Personagem não encontrado.', 5000)
    end
    return
  end

  TaskStartScenarioInPlace(PlayerPedId(), 'PROP_HUMAN_ATM', 0, true)
  local candidates = RPC.await('urn.getCandidates')
  Cooldown = GetGameTimer() + 5000
  SetNuiFocus(true, true)
  SendNUIMessage({
    type = 'open',
    payload = {
      tickets = candidates.tickets or {}
    }
  })
end

AddEventHandler("onClientResourceStart", function(resourceName)
  if resourceName ~= GetCurrentResourceName() then return end
  refreshUrnProps(GlobalState.urnaPropsCriados == true)
end)

AddEventHandler('onClientResourceStop', function(resourceName)
  if resourceName ~= GetCurrentResourceName() then return end
  removeUrnProps()
end)

AddStateBagChangeHandler('urnaPropsCriados', 'global', function(_, _, value)
  refreshUrnProps(value == true)
end)

CreateThread(function()
  while true do
    local wait = 999
    local playerCoords = GetEntityCoords(PlayerPedId())
    for _, pos in pairs(Config.urnPositions) do
      local distance = #(playerCoords - vector3(pos.x, pos.y, pos.z))
      if distance < 2.5 then
        wait = 10
        if IsControlJustPressed(0, 38) then
          handleUrnInteraction()
        end
      end
    end
    Wait(wait)
  end
end)

RegisterNUICallback('CLOSE', function(data, cb)
  SetNuiFocus(false, false)
  ClearPedTasksImmediately(PlayerPedId())
  SendNUIMessage({ type = 'reset' })
  cb('ok')
end)

RegisterNUICallback('VOTE', function(data, cb)
  local voteOk = false
  pcall(function()
    voteOk = RPC.await('urn.vote', false, data) == true
  end)

  local delay = (Config.voteFinishDelayMs and tonumber(Config.voteFinishDelayMs)) or 4500
  if not voteOk then
    delay = math.min(delay, 800)
  end

  Wait(delay)
  ClearPedTasksImmediately(PlayerPedId())
  SetNuiFocus(false, false)
  SendNUIMessage({ type = 'reset' })
  cb('ok')
end)

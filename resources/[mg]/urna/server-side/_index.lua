RPC = lib.callback
Cache = {}

local UrnActive = Config.urnEnabled ~= false
local UrnPropsCreated = false

local function clearVoteCache(passport)
  if passport then
    Cache[passport] = nil
  end
end

local function canManageUrna(source)
  if source == 0 then
    return true
  end
  local passport = Adapter:GetUserId(source)
  if not passport then
    return false
  end
  return Adapter:IsAdmin(passport) or Config.debug
end

local function setUrnPropsState(source, created)
  if not canManageUrna(source) then
    Adapter:Error('Sem permissão', source, 'Sem permissão para criar/remover urnas.')
    return
  end

  UrnPropsCreated = created
  GlobalState.urnaPropsCriados = UrnPropsCreated

  Adapter:Notify(
    source,
    created and 'sucesso' or 'importante',
    created and 'Urnas eleitorais criadas.' or 'Urnas eleitorais removidas.',
    8000
  )
end

RegisterCommand('criarurna', function(source)
  setUrnPropsState(source, true)
end)

RegisterCommand('removerurna', function(source)
  setUrnPropsState(source, false)
end)

RPC.register('urn.getCandidates', function()
  local candidates = exports.oxmysql:query_async('SELECT * FROM urn_candidates ORDER BY digit ASC, role ASC')

  local byDigit = {}
  for _, row in pairs(candidates or {}) do
    byDigit[row.digit] = byDigit[row.digit] or {}
    byDigit[row.digit][row.role] = { name = row.name, image = row.image }
  end

  local tickets = {}
  for digit, roles in pairs(byDigit) do
    local mayorRow, viceRow = roles.mayor, roles.vice
    if mayorRow and viceRow then
      tickets[#tickets + 1] = {
        digit = digit,
        mayorName = mayorRow.name,
        mayorImage = mayorRow.image,
        viceName = viceRow.name,
        viceImage = viceRow.image
      }
    end
  end

  table.sort(tickets, function(a, b)
    return tostring(a.digit) < tostring(b.digit)
  end)

  return { tickets = tickets }
end)

RPC.register('urn.canVote', function()
  local source = source
  local user_id = Adapter:GetUserId(source)

  if not user_id then
    return { can = false, reason = 'no_character' }
  end

  if not UrnActive then
    return { can = false, reason = 'urn_disabled' }
  end

  if os.date('%dd/%mm/%yyyy') == Config.resultDay then
    return { can = false, reason = 'result_day' }
  end

  if Cache[user_id] ~= nil then
    return { can = false, reason = 'already_voted' }
  end

  local row = exports.oxmysql:single_async('SELECT vote FROM urn_votes WHERE player_id = ?', { user_id })
  if row then
    Cache[user_id] = row.vote
    return { can = false, reason = 'already_voted' }
  end

  return { can = true }
end)

RPC.register('urn.vote', function(_, data)
  local source = source
  local user_id = Adapter:GetUserId(source)

  if not user_id then
    Adapter:Error('Sem personagem', source, 'Personagem não encontrado.')
    return false
  end

  if not UrnActive then
    Adapter:Error('Urna desativada', source, 'A urna está desativada no momento.')
    return false
  end

  if not data or type(data) ~= 'table' then
    Adapter:Error('O voto deve ser uma tabela', source, 'Erro ao processar o voto. Tente novamente.')
    return false
  end

  local stored

  if data.nulo == true then
    stored = { nulo = true }
  elseif type(data.digit) == 'string' and #data.digit == 2 then
    local rows = exports.oxmysql:query_async('SELECT role FROM urn_candidates WHERE digit = ?', { data.digit })
    local hasMayor, hasVice = false, false
    for _, r in pairs(rows or {}) do
      if r.role == 'mayor' then hasMayor = true end
      if r.role == 'vice' then hasVice = true end
    end
    if not (hasMayor and hasVice) then
      Adapter:Error(
        string.format('# %s - Chapa inexistente para o número %s', user_id, data.digit),
        source,
        'Número de chapa inválido ou incompleto.'
      )
      return false
    end
    stored = { digit = data.digit }
  elseif type(data.mayor) == 'string' and type(data.vice) == 'string' then
    if data.mayor == data.vice and #data.mayor == 2 then
      stored = { digit = data.mayor }
    else
      stored = { mayor = data.mayor, vice = data.vice }
    end
  else
    Adapter:Error('Voto inválido', source, 'Voto inválido. Confira o número ou tente de novo.')
    return false
  end

  if Cache[user_id] ~= nil then
    Adapter:Error(string.format('# %s - Voto duplicado bloqueado', user_id), source, 'Você já votou nesta eleição.')
    return false
  end

  local existing = exports.oxmysql:single_async('SELECT 1 FROM urn_votes WHERE player_id = ?', { user_id })
  if existing then
    Cache[user_id] = stored
    Adapter:Error(string.format('# %s - Voto duplicado bloqueado (DB)', user_id), source, 'Você já votou nesta eleição.')
    return false
  end

  local success = exports.oxmysql:query_async('INSERT INTO urn_votes (player_id, vote) VALUES (?, ?)', {
    user_id,
    json.encode(stored)
  })

  if not success then
    Adapter:Error(string.format('# %s - Falha ao salvar voto', user_id), source, 'Não foi possível registrar seu voto.')
    return false
  end

  Cache[user_id] = stored
  return true
end)

local function cmdExcluirChapa(source, args, rawCommand)
  if not canManageUrna(source) then
    Adapter:Error('Sem permissão', source, 'Sem permissão para excluir chapa.')
    return
  end

  local digit = args[1] and tostring(args[1]):gsub('%s+', '')
  if not digit or #digit ~= 2 then
    Adapter:Notify(source, 'negado', 'Uso: /excluirchapa [número] ou /deletarcandidato [número] (ex.: 21)', 8000)
    return
  end

  exports.oxmysql:query_async('DELETE FROM urn_candidates WHERE digit = ?', { digit })
  Adapter:Notify(source, 'sucesso', string.format('Chapa nº %s removida (prefeito e vice).', digit), 8000)
end

RegisterCommand('excluirchapa', cmdExcluirChapa)
RegisterCommand('deletarcandidato', cmdExcluirChapa)

RegisterCommand('removervoto', function(source, args, rawCommand)
  if not canManageUrna(source) then
    Adapter:Error('Sem permissão', source, 'Sem permissão para remover voto.')
    return
  end

  local targetPassport = tonumber(args[1])
  if not targetPassport or targetPassport < 1 then
    Adapter:Notify(source, 'negado', 'Uso: /removervoto [passaporte]', 8000)
    return
  end

  exports.oxmysql:query_async('DELETE FROM urn_votes WHERE player_id = ?', { targetPassport })
  clearVoteCache(targetPassport)

  Adapter:Notify(
    source,
    'sucesso',
    string.format('Voto do passaporte %s removido. A pessoa pode votar novamente.', targetPassport),
    10000
  )

  local targetSource = vRP.Source(targetPassport)
  if targetSource then
    TriggerClientEvent(
      'Notify',
      targetSource,
      'importante',
      'Seu voto na eleição foi anulado por um administrador. Você pode votar novamente.',
      12000
    )
  end
end)

RegisterCommand('urna', function(source, args, rawCommand)
  if not canManageUrna(source) then
    Adapter:Error('Sem permissão', source, 'Sem permissão para ativar/desativar a urna.')
    return
  end

  local mode = args[1] and string.lower(tostring(args[1]))
  if mode == 'on' or mode == 'ativar' or mode == '1' or mode == 'true' then
    UrnActive = true
  elseif mode == 'off' or mode == 'desativar' or mode == '0' or mode == 'false' then
    UrnActive = false
  else
    UrnActive = not UrnActive
  end

  GlobalState.urnaEleicaoAtiva = UrnActive
  Adapter:Notify(
    source,
    'importante',
    UrnActive and 'Urna eleitoral ativada.' or 'Urna eleitoral desativada.',
    8000
  )
end)

RegisterCommand("criarcanditado", function(source, args, rawCommand)
  local user_id = Adapter:GetUserId(source)

  if not canManageUrna(source) then
    Adapter:Error(
      string.format('Sem permissão (passaporte %s)', user_id or 0),
      source,
      'Você não tem permissão para registrar chapas.'
    )
    return
  end

  local input = RPC.await('urn.input', source, 'Registrar chapa (Prefeito + Vice)', {
    {
      type = 'input',
      label = 'Número da chapa (2 dígitos)',
      placeholder = '00'
    },
    {
      type = 'input',
      label = 'Nome do Prefeito',
      placeholder = 'João Silva'
    },
    {
      type = 'input',
      label = 'Imagem do Prefeito (URL https)',
      placeholder = 'https://github.com/joao.png'
    },
    {
      type = 'input',
      label = 'Nome do Vice-Prefeito',
      placeholder = 'Maria Santos'
    },
    {
      type = 'input',
      label = 'Imagem do Vice (URL https)',
      placeholder = 'https://github.com/maria.png'
    }
  })

  if not input then return end

  local digit = input[1]
  local mayorName = input[2]
  local mayorImage = input[3]
  local viceName = input[4]
  local viceImage = input[5]

  if not digit or not mayorName or not mayorImage or not viceName or not viceImage then
    Adapter:Error('Todos os campos são obrigatórios', source, 'Preencha todos os campos.')
    return false
  end

  if #digit ~= 2 then
    Adapter:Error('O número da chapa deve ter 2 dígitos', source, 'O número da chapa deve ter exatamente 2 dígitos.')
    return false
  end

  if not string.find(mayorImage, 'https://') or not string.find(viceImage, 'https://') then
    Adapter:Error('Imagens devem ser URLs https://', source, 'As imagens precisam ser links https:// válidos.')
    return false
  end

  local inUse = exports.oxmysql:query_async('SELECT 1 FROM urn_candidates WHERE digit = ? LIMIT 1', { digit })
  if inUse and inUse[1] then
    Adapter:Error(
      string.format('# %s - O número %s já está em uso', user_id, digit),
      source,
      string.format('O número %s já está em uso por outra chapa.', digit)
    )
    return false
  end

  local okMayor = exports.oxmysql:query_async(
    'INSERT INTO urn_candidates (digit, name, image, role) VALUES (?, ?, ?, ?)',
    { digit, mayorName, mayorImage, 'mayor' }
  )

  if not okMayor then
    Adapter:Error(string.format('# %s - Falha ao criar prefeito da chapa', user_id), source, 'Erro ao salvar o prefeito. Tente novamente.')
    return false
  end

  local okVice = exports.oxmysql:query_async(
    'INSERT INTO urn_candidates (digit, name, image, role) VALUES (?, ?, ?, ?)',
    { digit, viceName, viceImage, 'vice' }
  )

  if not okVice then
    exports.oxmysql:query_async('DELETE FROM urn_candidates WHERE digit = ? AND role = ?', { digit, 'mayor' })
    Adapter:Error(
      string.format('# %s - Falha ao criar vice da chapa (prefeito removido)', user_id),
      source,
      'Erro ao salvar o vice. A chapa não foi registrada.'
    )
    return false
  end

  Adapter:Notify(source, 'sucesso', string.format('Chapa nº %s registrada (Prefeito + Vice).', digit), 8000)
  return true
end)

RegisterCommand("verificarvotos", function(source, args, rawCommand)
  if not canManageUrna(source) then
    Adapter:Error('Sem permissão (verificarvotos)', source, 'Você não tem permissão para usar este comando.')
    return
  end

  local votes = exports.oxmysql:query_async('SELECT * FROM urn_votes')
  local candidates = exports.oxmysql:query_async('SELECT * FROM urn_candidates')

  local voteCounts = {}
  local nuloVotes = 0

  for _, vote in pairs(votes or {}) do
    local ok, voteData = pcall(json.decode, vote.vote)
    if ok and type(voteData) == 'table' then
      if voteData.nulo == true then
        nuloVotes = nuloVotes + 1
      elseif type(voteData.digit) == 'string' and #voteData.digit == 2 then
        voteCounts[voteData.digit] = (voteCounts[voteData.digit] or 0) + 1
      elseif voteData.mayor and voteData.vice then
        if voteData.mayor == voteData.vice then
          voteCounts[voteData.mayor] = (voteCounts[voteData.mayor] or 0) + 1
        else
          voteCounts[voteData.mayor] = (voteCounts[voteData.mayor] or 0) + 1
          voteCounts[voteData.vice] = (voteCounts[voteData.vice] or 0) + 1
        end
      elseif type(voteData.mayor) == 'string' and #voteData.mayor == 2 then
        voteCounts[voteData.mayor] = (voteCounts[voteData.mayor] or 0) + 1
      end
    end
  end

  local byDigit = {}
  for _, row in pairs(candidates or {}) do
    byDigit[row.digit] = byDigit[row.digit] or {}
    byDigit[row.digit][row.role] = { name = row.name, image = row.image }
  end

  local tickets = {}
  for digit, roles in pairs(byDigit) do
    local m, v = roles.mayor, roles.vice
    if m and v then
      tickets[#tickets + 1] = {
        digit = digit,
        mayorName = m.name,
        viceName = v.name,
        votes = voteCounts[digit] or 0
      }
    end
  end

  local function getWinner(list)
    if not list[1] then return nil end
    local winner = list[1]
    for _, row in ipairs(list) do
      if row.votes > winner.votes then
        winner = row
      end
    end
    return winner
  end

  local chapaWinner = getWinner(tickets)

  if chapaWinner then
    Adapter:Notify(
      source,
      'importante',
      string.format(
        'Apuração: chapa vencedora nº %s — %s + %s (%d voto(s)). Votos nulos: %d.',
        chapaWinner.digit,
        chapaWinner.mayorName,
        chapaWinner.viceName,
        chapaWinner.votes,
        nuloVotes
      ),
      12000
    )
  else
    Adapter:Notify(
      source,
      'importante',
      string.format('Apuração: nenhuma chapa completa cadastrada. Votos nulos: %d.', nuloVotes),
      8000
    )
  end
end)

AddEventHandler('onResourceStart', function(resourceName)
  if resourceName ~= GetCurrentResourceName() then return end
  GlobalState.urnaEleicaoAtiva = UrnActive
  GlobalState.urnaPropsCriados = UrnPropsCreated
end)

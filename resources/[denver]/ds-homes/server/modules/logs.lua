Logs = {}

local colors = {
  green = 3066993,
  red = 15158332,
  blue = 3447003,
  orange = 15105570,
  yellow = 16776960,
  purple = 10181046,
}

local function getIdentityLabel(user_id)
  if not user_id then return "Desconhecido" end
  local identity = Adapter:getUserIdentity(user_id)
  if identity then
    return string.format("%s %s (ID: %d)", identity.name or "", identity.surname or "", user_id)
  end
  return string.format("ID: %d", user_id)
end

local function sendWebhook(webhookUrl, embed)
  if not webhookUrl or webhookUrl == "" then return end

  local payload = json.encode({
    username = "DS-Homes",
    embeds = { embed }
  })

  PerformHttpRequest(webhookUrl, function(err, text, headers) end, 'POST', payload, {
    ['Content-Type'] = 'application/json'
  })
end

local function getWebhook(category)
  local webhooks = CFG['preferences'] and CFG['preferences'].webhooks
  if not webhooks or not webhooks.enabled then return nil end
  return webhooks[category] or webhooks.default
end

function Logs.send(category, title, fields, color)
  local webhookUrl = getWebhook(category)
  if not webhookUrl then return end

  local embed = {
    title = title,
    color = colors[color] or colors.blue,
    fields = fields,
    timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
    footer = { text = "DS-Homes Logs" }
  }

  sendWebhook(webhookUrl, embed)
end

function Logs.property(action, user_id, propertyName, extraFields)
  local fields = {
    { name = "Jogador", value = getIdentityLabel(user_id), inline = true },
    { name = "Propriedade", value = propertyName or "N/A", inline = true },
  }
  if extraFields then
    for _, field in ipairs(extraFields) do
      table.insert(fields, field)
    end
  end

  local colorMap = {
    compra = "green",
    venda_governo = "red",
    venda_jogador = "blue",
    transferencia = "orange",
  }

  Logs.send("properties", "Propriedade | " .. action, fields, colorMap[action] or "blue")
end

function Logs.chest(action, user_id, ownerID, homeName, extraFields)
  local fields = {
    { name = "Jogador", value = getIdentityLabel(user_id), inline = true },
    { name = "Dono da Casa", value = getIdentityLabel(ownerID), inline = true },
    { name = "Casa", value = homeName or "N/A", inline = true },
  }
  if extraFields then
    for _, field in ipairs(extraFields) do
      table.insert(fields, field)
    end
  end

  local colorMap = {
    guardar_item = "green",
    retirar_item = "red",
    upgrade = "purple",
  }

  Logs.send("chest", "Baú | " .. action, fields, colorMap[action] or "blue")
end

function Logs.resident(action, user_id, residentId, propertyName, extraFields)
  local fields = {
    { name = "Dono", value = getIdentityLabel(user_id), inline = true },
    { name = "Morador", value = getIdentityLabel(residentId), inline = true },
    { name = "Propriedade", value = propertyName or "N/A", inline = true },
  }
  if extraFields then
    for _, field in ipairs(extraFields) do
      table.insert(fields, field)
    end
  end

  local colorMap = {
    adicionar = "green",
    remover = "red",
    permissao = "yellow",
  }

  Logs.send("residents", "Morador | " .. action, fields, colorMap[action] or "blue")
end

function Logs.furniture(action, user_id, extraFields)
  local fields = {
    { name = "Jogador", value = getIdentityLabel(user_id), inline = true },
  }
  if extraFields then
    for _, field in ipairs(extraFields) do
      table.insert(fields, field)
    end
  end

  local colorMap = {
    comprar = "green",
    posicionar = "blue",
    remover = "red",
    limpar_config = "orange",
  }

  Logs.send("furniture", "Mobília | " .. action, fields, colorMap[action] or "blue")
end

function Logs.marketplace(action, user_id, extraFields)
  local fields = {
    { name = "Jogador", value = getIdentityLabel(user_id), inline = true },
  }
  if extraFields then
    for _, field in ipairs(extraFields) do
      table.insert(fields, field)
    end
  end

  local colorMap = {
    criar_anuncio = "green",
    editar_anuncio = "yellow",
    deletar_anuncio = "red",
    comprar = "green",
    sacar_saldo = "purple",
  }

  Logs.send("marketplace", "Marketplace | " .. action, fields, colorMap[action] or "blue")
end

function Logs.financial(action, user_id, propertyName, extraFields)
  local fields = {
    { name = "Jogador", value = getIdentityLabel(user_id), inline = true },
    { name = "Propriedade", value = propertyName or "N/A", inline = true },
  }
  if extraFields then
    for _, field in ipairs(extraFields) do
      table.insert(fields, field)
    end
  end

  local colorMap = {
    pagar_iptu = "yellow",
    alugar = "green",
    pagar_aluguel = "yellow",
    encerrar_aluguel = "red",
    listar_aluguel = "blue",
    financiar = "green",
    pagar_parcela = "yellow",
    quitar_financiamento = "purple",
  }

  Logs.send("financial", "Financeiro | " .. action, fields, colorMap[action] or "yellow")
end

function Logs.admin(action, admin_id, extraFields)
  local fields = {
    { name = "Admin", value = getIdentityLabel(admin_id), inline = true },
  }
  if extraFields then
    for _, field in ipairs(extraFields) do
      table.insert(fields, field)
    end
  end

  Logs.send("admin", "Admin | " .. action, fields, "orange")
end

function Logs.interior(action, user_id, propertyName, extraFields)
  local fields = {
    { name = "Jogador", value = getIdentityLabel(user_id), inline = true },
    { name = "Propriedade", value = propertyName or "N/A", inline = true },
  }
  if extraFields then
    for _, field in ipairs(extraFields) do
      table.insert(fields, field)
    end
  end

  Logs.send("interior", "Interior | " .. action, fields, "purple")
end

function Logs.garage(action, user_id, propertyName, extraFields)
  local fields = {
    { name = "Jogador", value = getIdentityLabel(user_id), inline = true },
    { name = "Propriedade", value = propertyName or "N/A", inline = true },
  }
  if extraFields then
    for _, field in ipairs(extraFields) do
      table.insert(fields, field)
    end
  end

  Logs.send("garage", "Garagem | " .. action, fields, "green")
end

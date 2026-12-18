load(LoadResourceFile('vrp', 'lib/utils.lua'))()
local Proxy = module('lib/Proxy')
vRP = Proxy.getInterface('vRP')

local Queue = {}
local Processing = {}
local LastSend = {}
local DirectUrls = {}
local currentResource = GetCurrentResourceName()
local CONFIG_JSON = "config.json"
local IsProduction = true

--- Cores console FiveM (^0 sempre no fim do trecho colorido)
local C = { r = "^1", g = "^2", y = "^3", p = "^5", c = "^6", w = "^7", x = "^0" }
local WH = C.p .. "[Webhook]" .. C.x

local DEFAULT_QUEUE = {
    BatchSize = 10,
    MinInterval = 1000,
    MaxQueueSize = 100,
    RetryDelay = 5000,
}

local function shallowCopy(t)
    local o = {}
    for k, v in pairs(t) do
        o[k] = v
    end
    return o
end

--- Escape conteúdo de string JSON (sem aspas externas).
local function jsonEscapeStr(s)
    return (tostring(s):gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("\n", "\\n"):gsub("\r", "\\r"):gsub("\t", "\\t"))
end

--- Serializa valor em JSON legível (indentação 2 espaços).
---@param val any
---@param depth number|nil
---@return string
local function encodeJsonPretty(val, depth)
    depth = depth or 0
    local pad = string.rep("  ", depth)
    local padIn = string.rep("  ", depth + 1)
    local t = type(val)

    if val == nil then
        return "null"
    elseif t == "boolean" then
        return val and "true" or "false"
    elseif t == "number" then
        if val ~= val or val == math.huge or val == -math.huge then
            return "null"
        end
        if math.floor(val) == val then
            return string.format("%.0f", val)
        end
        return tostring(val)
    elseif t == "string" then
        return '"' .. jsonEscapeStr(val) .. '"'
    elseif t == "table" then
        local n = 0
        local isArray = true
        for k in pairs(val) do
            if type(k) ~= "number" or k < 1 or k ~= math.floor(k) then
                isArray = false
                break
            end
            if k > n then
                n = k
            end
        end
        if isArray and n > 0 then
            for i = 1, n do
                if val[i] == nil then
                    isArray = false
                    break
                end
            end
        end
        if isArray and n > 0 then
            local parts = {}
            for i = 1, n do
                parts[#parts + 1] = padIn .. encodeJsonPretty(val[i], depth + 1)
            end
            return "[\n" .. table.concat(parts, ",\n") .. "\n" .. pad .. "]"
        end

        local keys = {}
        for k in pairs(val) do
            keys[#keys + 1] = k
        end
        table.sort(keys, function(a, b)
            return tostring(a) < tostring(b)
        end)
        if #keys == 0 then
            return "{}"
        end
        local parts = {}
        for _, k in ipairs(keys) do
            local keyJson
            if type(k) == "string" then
                keyJson = '"' .. jsonEscapeStr(k) .. '"'
            elseif type(k) == "number" then
                keyJson = string.format("%.0f", k)
            else
                keyJson = '"' .. jsonEscapeStr(tostring(k)) .. '"'
            end
            parts[#parts + 1] = padIn .. keyJson .. ": " .. encodeJsonPretty(val[k], depth + 1)
        end
        return "{\n" .. table.concat(parts, ",\n") .. "\n" .. pad .. "}"
    end
    return "null"
end

local function ApplyDefaults()
    Config = {
        ServerName = "Rise",
        Color = 3379460,
        AvatarUrl = "",
        Queue = shallowCopy(DEFAULT_QUEUE),
        Webhooks = {},
    }
end

---@param data table
---@return boolean
local function ApplyConfig(data)
    if type(data) ~= "table" then
        return false
    end
    Config = Config or {}
    Config.ServerName = tostring(data.ServerName or Config.ServerName or "Rise")
    Config.Color = tonumber(data.Color) or Config.Color or 3379460
    Config.AvatarUrl = tostring(data.AvatarUrl or Config.AvatarUrl or "")
    Config.Queue = {}
    local q = data.Queue or {}
    for k, v in pairs(DEFAULT_QUEUE) do
        Config.Queue[k] = q[k] ~= nil and q[k] or v
    end
    Config.Webhooks = shallowCopy(data.Webhooks or {})
    return true
end

---@return table|nil
local function LoadConfigJson()
    local raw = LoadResourceFile(currentResource, CONFIG_JSON)
    if not raw or raw == "" then
        print(WH .. " " .. C.y .. "AVISO:" .. C.x .. " " .. CONFIG_JSON .. " vazio ou ausente.")
        return nil
    end
    local ok, data = pcall(json.decode, raw)
    if not ok or type(data) ~= "table" then
        print(WH .. " " .. C.r .. CONFIG_JSON .. " inválido ou corrompido." .. C.x)
        return nil
    end
    return data
end

---@param data table
local function SaveConfigJson(data)
    local str = encodeJsonPretty(data, 0) .. "\n"
    SaveResourceFile(currentResource, CONFIG_JSON, str, #str)
end

---@return boolean
local function ReloadConfig()
    local data = LoadConfigJson()
    if data == nil then
        if not Config or not Config.ServerName then
            ApplyDefaults()
        end
        return false
    end
    return ApplyConfig(data)
end

---@param url string
---@return boolean
local function IsValidDiscordWebhookUrl(url)
    if type(url) ~= "string" or url == "" then
        return false
    end
    if not (url:match("^https://") or url:match("^http://")) then
        return false
    end
    return url:match("^https?://[%w%.%-]*discord%.com/api/webhooks/") ~= nil
        or url:match("^https?://[%w%.%-]*discordapp%.com/api/webhooks/") ~= nil
end

local function isConsoleOnly(source)
    return source == 0
end

---@return number
local function GetTime()
    return GetGameTimer()
end

---@param url string
---@return string
local function MaskDiscordWebhookUrl(url)
    if type(url) ~= "string" or url == "" then
        return "?"
    end
    local base, token = url:match("^(https?://[^/]+/api/webhooks/%d+)/(.+)$")
    if not base or not token then
        local u = url
        if #u > 96 then
            return u:sub(1, 96) .. "..."
        end
        return u
    end
    local tail = #token >= 4 and token:sub(-4) or "****"
    return base .. "/****" .. tail
end

---@param code any
---@return string
local function HttpStatusLabelPt(code)
    local c = tonumber(code)
    if not c then
        return "sem código"
    end
    if c == 400 then return "Pedido inválido"
    elseif c == 401 then return "Não autorizado"
    elseif c == 403 then return "Proibido"
    elseif c == 404 then return "Não encontrado"
    elseif c == 413 then return "Conteúdo grande demais"
    elseif c == 429 then return "Muitas requisições"
    elseif c >= 500 and c <= 599 then return "Erro no servidor (Discord)"
    end
    return "HTTP " .. tostring(c)
end

---@param code any
---@return string
local function DescribeDiscordWebhookStatus(code)
    local c = tonumber(code)
    if c == nil or c == 0 then
        return "Sem resposta HTTP ou falha de rede; verifique DNS/firewall ou tente novamente."
    end
    if c == 400 then
        return "Corpo JSON inválido ou embed incompatível com os limites da API."
    elseif c == 401 or c == 403 then
        return "Token do webhook inválido ou sem permissão."
    elseif c == 404 then
        return "Webhook inexistente — ID/token errados ou webhook removido no canal/servidor Discord."
    elseif c == 413 then
        return "Payload excede o tamanho máximo; reduza texto ou quantidade de embeds no lote."
    elseif c >= 500 and c <= 599 then
        return "Falha temporária nos servidores do Discord; vale repetir o envio mais tarde."
    end
    return "Consulte o significado do código HTTP na API do Discord."
end

---@param s string|nil
---@param max number|nil
---@return string
local function TruncateLog(s, max)
    max = max or 200
    s = tostring(s or "")
    if #s <= max then
        return s
    end
    return s:sub(1, max) .. "..."
end

---@param responseText string|nil
---@return string|nil
local function DiscordErrorSnippet(responseText)
    if not responseText or responseText == "" then
        return nil
    end
    local ok, decoded = pcall(json.decode, responseText)
    if ok and type(decoded) == "table" and decoded.message then
        return TruncateLog(decoded.message, 200)
    end
    return TruncateLog(responseText, 200)
end

---@param item table
---@return table
local function NormalizeQueueItem(item)
    if type(item) ~= "table" then
        return {
            embed = { title = "?", description = "?" },
            meta = { invokingResource = "cache/legado", title = "?", sendMode = "legacy" },
        }
    end
    if item.embed ~= nil and type(item.embed) == "table" then
        item.meta = item.meta or {}
        item.meta.invokingResource = item.meta.invokingResource or "desconhecido"
        item.meta.title = item.meta.title or "?"
        item.meta.sendMode = item.meta.sendMode or "named"
        return item
    end
    return {
        embed = item,
        meta = {
            invokingResource = "cache/legado",
            title = tostring(item.title or "?"),
            sendMode = "legacy",
        },
    }
end

local function NormalizeWebhookQueue()
    for _, items in pairs(Queue) do
        if type(items) == "table" then
            for i = 1, #items do
                items[i] = NormalizeQueueItem(items[i])
            end
        end
    end
end

---@param Hook string
---@param statusCode any
---@param webhookUrl string
---@param meta table|nil
---@param responseText string|nil
local function LogWebhookHttpError(Hook, statusCode, webhookUrl, meta, responseText)
    local m = meta or {}
    local label = HttpStatusLabelPt(statusCode)
    local hint = DescribeDiscordWebhookStatus(statusCode)
    local snippet = DiscordErrorSnippet(responseText)
    -- recurso em destaque na 1ª linha (GetInvokingResource gravado no enqueue)
    print(WH .. " " .. C.g .. "recurso:" .. C.x .. " " .. tostring(m.invokingResource or "?"))
    print(WH .. " " .. C.r .. "Falha " .. label .. " (" .. tostring(statusCode) .. ")" .. C.x .. " — " .. hint)
    print(WH .. " " .. C.c .. "detalhe:" .. C.x .. " modo=" .. tostring(m.sendMode or "?")
        .. " | titulo=" .. tostring(m.title or "?")
        .. " | hook_id=" .. Hook)
    print(WH .. " " .. C.w .. "url:" .. C.x .. " " .. MaskDiscordWebhookUrl(webhookUrl))
    if snippet then
        print(WH .. " " .. C.y .. "discord:" .. C.x .. " " .. snippet)
    end
end

---@param Title string
---@param Fields table|string
---@return table
local function CreateEmbed(Title, Fields)
    if type(Fields) == "string" then
        return {
            color = Config.Color,
            title = Title,
            description = Fields,
            footer = {
                text = os.date("%d/%m/%Y  %H:%M:%S"),
            }
        }
    else
        return {
            type = "rich",
            color = Config.Color,
            title = Title,
            fields = Fields,
            footer = {
                text = os.date("%d/%m/%Y  %H:%M:%S"),
            }
        }
    end
end

---@param Hook string
local function InitQueue(Hook)
    if not Queue[Hook] then
        Queue[Hook] = {}
    end
    if Processing[Hook] == nil then
        Processing[Hook] = false
    end
    if not LastSend[Hook] then
        LastSend[Hook] = 0
    end
end

local ProcessQueue

---@param Hook string
---@param batchItems table
---@param callback function
local function SendBatch(Hook, batchItems, callback)
    local webhookUrl = DirectUrls[Hook] or Config.Webhooks[Hook]
    if not webhookUrl or webhookUrl == "" then
        print(WH .. " " .. C.r .. "URL não configurada" .. C.x .. " para: " .. Hook)
        if callback then callback(false) end
        return
    end

    local embeds = {}
    for i = 1, #batchItems do
        embeds[#embeds + 1] = batchItems[i].embed
    end
    local firstMeta = batchItems[1] and batchItems[1].meta

    local payload = json.encode({
        username = Config.ServerName,
        avatar_url = Config.AvatarUrl,
        embeds = embeds
    })

    PerformHttpRequest(webhookUrl, function(statusCode, responseText, headers)
        if statusCode == 429 then
            local retryAfter = Config.Queue.RetryDelay

            if headers and headers["Retry-After"] then
                retryAfter = tonumber(headers["Retry-After"]) * 1000 or Config.Queue.RetryDelay
            elseif responseText then
                local okDec, decoded = pcall(json.decode, responseText)
                if okDec and decoded and decoded.retry_after then
                    retryAfter = math.ceil(decoded.retry_after * 1000)
                end
            end

            print(WH .. " " .. C.y .. "Rate limited" .. C.x .. " em " .. Hook .. ", aguardando " .. retryAfter .. "ms")

            InitQueue(Hook)
            for i = #batchItems, 1, -1 do
                table.insert(Queue[Hook], 1, batchItems[i])
            end

            SetTimeout(retryAfter, function()
                if callback then callback(true) end
            end)
            return
        end

        if statusCode ~= 200 and statusCode ~= 204 then
            LogWebhookHttpError(Hook, statusCode, webhookUrl, firstMeta, responseText)
        end

        LastSend[Hook] = GetTime()
        if callback then callback(true) end
    end, "POST", payload, { ["Content-Type"] = "application/json" })
end

---@param Hook string
ProcessQueue = function(Hook)
    InitQueue(Hook)

    if Processing[Hook] or #Queue[Hook] == 0 then
        return
    end

    Processing[Hook] = true

    local timeSinceLastSend = GetTime() - LastSend[Hook]
    local delay = 0

    if timeSinceLastSend < Config.Queue.MinInterval then
        delay = Config.Queue.MinInterval - timeSinceLastSend
    end

    SetTimeout(delay, function()
        local batchItems = {}
        local count = math.min(#Queue[Hook], Config.Queue.BatchSize)

        for i = 1, count do
            table.insert(batchItems, table.remove(Queue[Hook], 1))
        end

        if #batchItems == 0 then
            Processing[Hook] = false
            return
        end

        SendBatch(Hook, batchItems, function(shouldContinue)
            Processing[Hook] = false

            if shouldContinue and #Queue[Hook] > 0 then
                ProcessQueue(Hook)
            end
        end)
    end)
end

---@param Hook string
---@param embed table
---@param meta table|nil
---@return boolean
local function AddToQueue(Hook, embed, meta)
    InitQueue(Hook)

    meta = meta or {}
    meta.invokingResource = meta.invokingResource or "desconhecido"
    meta.title = meta.title or "?"
    meta.sendMode = meta.sendMode or "named"

    if #Queue[Hook] >= Config.Queue.MaxQueueSize then
        print(WH .. " " .. C.y .. "Fila cheia" .. C.x .. " para " .. Hook .. ", descartando mensagem")
        return false
    end

    table.insert(Queue[Hook], { embed = embed, meta = meta })

    if not Processing[Hook] then
        ProcessQueue(Hook)
    end

    return true
end

---@param url string
---@return boolean
local function IsValidUrl(url)
    if not url or url == "" or type(url) ~= "string" then
        return false
    end

    return url:match("^https?://") ~= nil or url:match("^http?://") ~= nil
end

---@param Url string
---@param Title string
---@param Fields table|string
---@return boolean
local function SendDirect(Url, Title, Fields)
    if not IsValidUrl(Url) then
        local resourceName = GetInvokingResource() or "unknown"
        print(WH .. " " .. C.r .. "URL inválida" .. C.x .. " Name: " .. Title .. " Resource: " .. resourceName .. " URL: " .. tostring(Url))
        return false
    end

    local hookId = "direct_" .. string.sub(Url, -20)

    DirectUrls[hookId] = Url

    local embed = CreateEmbed(Title, Fields)
    local resourceName = GetInvokingResource() or "desconhecido"

    return AddToQueue(hookId, embed, {
        invokingResource = resourceName,
        title = Title,
        sendMode = "direct_url",
    })
end

---@param Hook string
---@param Title string
---@param Fields table|string
---@return boolean
exports("Send", function(Hook, Title, Fields)
    if not IsProduction then
        return true
    end
    if not Hook or not Title or not Fields then
        print(WH .. " " .. C.r .. "Parâmetros inválidos" .. C.x .. " Hook: " .. tostring(Hook) .. " - Title: " .. tostring(Title) .. " - Fields: " .. tostring(Fields))
        return false
    end
    if IsValidUrl(Hook) then
        return SendDirect(Hook, Title, Fields)
    end

    if not Config.Webhooks[Hook] then
        local resourceName = GetInvokingResource() or "unknown"
        print(WH .. " " .. C.r .. "Webhook não cadastrado" .. C.x .. " Hook: " .. Hook .. " - Resource: " .. resourceName)
        return false
    end

    if not IsValidUrl(Config.Webhooks[Hook]) then
        local resourceName = GetInvokingResource() or "unknown"
        print(WH .. " " .. C.r .. "URL inválida" .. C.x .. " para Hook: " .. Hook .. " - Resource: " .. resourceName .. " - URL: " .. tostring(Config.Webhooks[Hook]))
        return false
    end

    local embed = CreateEmbed(Title, Fields)
    local resourceName = GetInvokingResource() or "desconhecido"

    return AddToQueue(Hook, embed, {
        invokingResource = resourceName,
        title = Title,
        sendMode = "named",
    })
end)

RegisterCommand("webhook_reload", function(source)
    if not isConsoleOnly(source) then
        return
    end
    if ReloadConfig() then
        print(WH .. " " .. C.g .. "Config recarregada" .. C.x .. " a partir de " .. CONFIG_JSON .. ".")
    end
end, true)

RegisterCommand("webhook_set", function(source, args)
    if not isConsoleOnly(source) then
        return
    end
    if not args[1] or not args[2] then
        print(WH .. " Uso: webhook_set <nome> <url>")
        return
    end
    local name = args[1]
    local url = table.concat(args, " ", 2)
    if not IsValidDiscordWebhookUrl(url) then
        print(WH .. " URL inválida. Use uma URL https de webhook do Discord (discord.com/api/webhooks/...).")
        return
    end
    local data = LoadConfigJson()
    if not data then
        print(WH .. " Corrija " .. CONFIG_JSON .. " antes de editar.")
        return
    end
    if type(data.Webhooks) ~= "table" then
        data.Webhooks = {}
    end
    data.Webhooks[name] = url
    SaveConfigJson(data)
    ReloadConfig()
    print(WH .. " " .. C.g .. "Salvo e aplicado:" .. C.x .. " " .. name)
end, true)

RegisterCommand("webhook_remove", function(source, args)
    if not isConsoleOnly(source) then
        return
    end
    if not args[1] then
        print(WH .. " Uso: webhook_remove <nome>")
        return
    end
    local name = args[1]
    local data = LoadConfigJson()
    if not data then
        print(WH .. " Corrija " .. CONFIG_JSON .. " antes de editar.")
        return
    end
    if type(data.Webhooks) ~= "table" or data.Webhooks[name] == nil then
        print(WH .. " Webhook não encontrado em " .. CONFIG_JSON .. ": " .. name)
        return
    end
    data.Webhooks[name] = nil
    SaveConfigJson(data)
    ReloadConfig()
    print(WH .. " " .. C.g .. "Removido de" .. C.x .. " " .. CONFIG_JSON .. ": " .. name)
end, true)

local function trimStr(s)
    if type(s) ~= "string" then
        return ""
    end
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

--- Feedback no cliente (ox_lib já deve estar rodando para o inputDialog funcionar).
---@param source number
---@param ok boolean
---@param description string
local function notifyWebhookClient(source, ok, description)
    TriggerClientEvent("ox_lib:notify", source, {
        title = "[Webhook]",
        description = description,
        type = ok and "success" or "error",
        duration = 6500,
    })
end

--- Painel in-game: recarregar / salvar / remover via `exports.ox_lib:inputDialog` (sem importar lib).
--- Conceda ACE, ex.: `add_ace group.admin command.webhook_painel allow` no server.cfg.
RegisterCommand("webhook_painel", function(source)
    if source == 0 then
        print(WH .. " Comando apenas no jogo. No console use webhook_reload, webhook_set ou webhook_remove.")
        return
    end

    local user_id = vRP.getUserId(source)
    if not user_id then
        return
    end
    if not vRP.hasGroup(user_id, "admin") then
        notifyWebhookClient(source, false, "Sem permissão para usar este comando.")
        return
    end

    if GetResourceState("ox_lib") ~= "started" then
        notifyWebhookClient(source, false, "Resource ox_lib não está iniciado.")
        return
    end

    local inputDialog = exports.ox_lib["inputDialog"]
    if type(inputDialog) ~= "function" then
        notifyWebhookClient(source, false, "Export inputDialog do ox_lib indisponível.")
        return
    end

    local passo1 = inputDialog(source, "Webhooks — " .. CONFIG_JSON, {
        {
            type = "select",
            label = "Ação",
            required = true,
            options = {
                { value = "reload", label = "Recarregar config (config.json)" },
                { value = "set", label = "Salvar webhook (nome + URL do Discord)" },
                { value = "remove", label = "Remover webhook (nome)" },
            },
        },
    })
    if not passo1 or not passo1[1] then
        return
    end

    local acao = passo1[1]

    if acao == "reload" then
        if ReloadConfig() then
            notifyWebhookClient(source, true, "Config recarregada a partir de " .. CONFIG_JSON .. ".")
        else
            notifyWebhookClient(source, false, "Falha ao recarregar. Corrija " .. CONFIG_JSON .. " e tente de novo.")
        end
        return
    end

    if acao == "set" then
        local passo2 = inputDialog(source, "Salvar webhook", {
            { type = "input", label = "Nome (identificador)", placeholder = "ex.: anticheat", required = true },
            { type = "input", label = "URL do Discord", placeholder = "https://discord.com/api/webhooks/...", required = true },
        })
        if not passo2 then
            return
        end
        local nome = trimStr(passo2[1])
        local url = trimStr(passo2[2])
        if nome == "" or url == "" then
            notifyWebhookClient(source, false, "Nome e URL são obrigatórios.")
            return
        end
        if not IsValidDiscordWebhookUrl(url) then
            notifyWebhookClient(source, false, "URL inválida. Use uma URL https de webhook do Discord (discord.com/api/webhooks/…).")
            return
        end
        local data = LoadConfigJson()
        if not data then
            notifyWebhookClient(source, false, "Corrija " .. CONFIG_JSON .. " antes de editar.")
            return
        end
        if type(data.Webhooks) ~= "table" then
            data.Webhooks = {}
        end
        data.Webhooks[nome] = url
        SaveConfigJson(data)
        ReloadConfig()
        notifyWebhookClient(source, true, "Salvo e aplicado: " .. nome)
        return
    end

    if acao == "remove" then
        local passo2 = inputDialog(source, "Remover webhook", {
            { type = "input", label = "Nome", placeholder = "identificador cadastrado", required = true },
        })
        if not passo2 then
            return
        end
        local nome = trimStr(passo2[1])
        if nome == "" then
            notifyWebhookClient(source, false, "Informe o nome do webhook.")
            return
        end
        local data = LoadConfigJson()
        if not data then
            notifyWebhookClient(source, false, "Corrija " .. CONFIG_JSON .. " antes de editar.")
            return
        end
        if type(data.Webhooks) ~= "table" or data.Webhooks[nome] == nil then
            notifyWebhookClient(source, false, "Webhook não encontrado em " .. CONFIG_JSON .. ": " .. nome)
            return
        end
        data.Webhooks[nome] = nil
        SaveConfigJson(data)
        ReloadConfig()
        notifyWebhookClient(source, true, "Removido de " .. CONFIG_JSON .. ": " .. nome)
        return
    end
end, false)

Citizen.CreateThread(function()
    local mode = GetConvar("server_mode","") or ''
    if mode ~= "production" then
        IsProduction = false
    end
    ReloadConfig()
    if GetResourceState("cacheaside") == "started" then
        local Cache = exports["cacheaside"]
        Queue = Cache:Get("webhook", "Queue") or {}
        LastSend = Cache:Get("webhook", "LastSend") or {}
        DirectUrls = Cache:Get("webhook", "DirectUrls") or {}

        NormalizeWebhookQueue()

        local queueCount = 0
        for _, embeds in pairs(Queue) do
            queueCount = queueCount + #embeds
        end

        if queueCount > 0 then
            print(WH .. " " .. C.c .. "Recuperados " .. queueCount .. " logs da cache" .. C.x)
            Wait(2000)
            for hook, _ in pairs(Queue) do
                Processing[hook] = false
                ProcessQueue(hook)
            end
        end
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if currentResource ~= resourceName then return end
    local Cache = exports["cacheaside"]

    Cache:Set("webhook", "Queue", Queue, 10)
    Cache:Set("webhook", "LastSend", LastSend, 10)
    Cache:Set("webhook", "DirectUrls", DirectUrls, 10)
end)

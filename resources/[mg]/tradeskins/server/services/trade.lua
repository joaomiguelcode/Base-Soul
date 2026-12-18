TradeService = {}

local sessions = {}
local playerSession = {}
local invitesByTarget = {}
local cooldowns = {}
local nextTradeId = 1

local function now()
    return os.time()
end

local function sortSkins(list)
    table.sort(list, function(a, b)
        return (a.name or a.skinId) < (b.name or b.skinId)
    end)
end

local function decodeJson(value)
    if type(value) ~= "string" or value == "" then
        return {}
    end
    local ok, parsed = pcall(function()
        return json.decode(value)
    end)
    if ok and type(parsed) == "table" then
        return parsed
    end
    return {}
end

local function historyCacheKey(passport)
    return tostring(passport)
end

local function formatOfferForHistory(offerMap)
    local list = {}
    for skinId in pairs(offerMap) do
        local skin = exports.skins:getWeaponSkin(skinId)
        if skin then
            list[#list + 1] = {
                skinId = skinId,
                name = skin.name or skinId,
                weaponModel = skin.weaponModel or ""
            }
        end
    end
    sortSkins(list)
    return list
end

local function invalidateHistoryCache(passport)
    if GetResourceState("cacheaside") == "started" then
        exports.cacheaside:Delete("tradeskins:history", historyCacheKey(passport))
    end
end

local function queryHistory(passport)
    local rows = exports.oxmysql:query_async([[
        SELECT
            id,
            passport_a,
            passport_b,
            offer_a_json,
            offer_b_json,
            created_at
        FROM tradeskins_history
        WHERE passport_a = ? OR passport_b = ?
        ORDER BY id DESC
        LIMIT ?
    ]], { passport, passport, Config.HistoryLimit or 25 }) or {}

    local history = {}
    for _, row in ipairs(rows) do
        local isA = tonumber(row.passport_a) == tonumber(passport)
        local selfPassport = isA and row.passport_a or row.passport_b
        local otherPassport = isA and row.passport_b or row.passport_a
        local selfOffer = decodeJson(isA and row.offer_a_json or row.offer_b_json)
        local otherOffer = decodeJson(isA and row.offer_b_json or row.offer_a_json)

        history[#history + 1] = {
            id = row.id,
            selfPassport = selfPassport,
            otherPassport = otherPassport,
            selfOffer = selfOffer,
            otherOffer = otherOffer,
            createdAt = row.created_at
        }
    end

    return history
end

local function saveCompletedTrade(session)
    local offerA = formatOfferForHistory(session.offers[session.aPassport])
    local offerB = formatOfferForHistory(session.offers[session.bPassport])

    exports.oxmysql:execute([[
        INSERT INTO tradeskins_history
            (passport_a, passport_b, offer_a_json, offer_b_json, created_at)
        VALUES
            (?, ?, ?, ?, ?)
    ]], {
        session.aPassport,
        session.bPassport,
        json.encode(offerA),
        json.encode(offerB),
        os.time()
    })

    invalidateHistoryCache(session.aPassport)
    invalidateHistoryCache(session.bPassport)
end

local function notify(source, messageType, message)
    if source and source > 0 then
        TriggerClientEvent("Notify", source, messageType, message, false, 5000)
    end
end

local function setSafeEvent(source, eventName)
    local ok, result = pcall(function()
        return exports["cerberus"]:SafeEvent(source, eventName, { time = 1 })
    end)

    if not ok then
        return true
    end

    return result ~= false
end

local function enterCooldown(passport, key)
    local map = cooldowns[passport]
    if not map then
        map = {}
        cooldowns[passport] = map
    end

    local lockUntil = map[key] or 0
    local current = now()
    if lockUntil > current then
        return false
    end

    map[key] = current + (Config.ActionCooldownSeconds or 1)
    return true
end

local function getSessionByPassport(passport)
    local tradeId = playerSession[passport]
    if not tradeId then
        return nil
    end

    local session = sessions[tradeId]
    if not session then
        playerSession[passport] = nil
        return nil
    end

    return session
end

local function removeInviteForPassport(passport)
    invitesByTarget[passport] = nil
end

local function cleanupSession(session)
    sessions[session.id] = nil
    playerSession[session.aPassport] = nil
    playerSession[session.bPassport] = nil
end

local function sessionPlayers(session)
    return {
        { passport = session.aPassport, source = session.aSource },
        { passport = session.bPassport, source = session.bSource }
    }
end

local function isParticipant(session, passport)
    return passport == session.aPassport or passport == session.bPassport
end

local function otherPassport(session, passport)
    if passport == session.aPassport then
        return session.bPassport
    end

    return session.aPassport
end

local function getOfferArray(session, passport)
    local array = {}
    for skinId in pairs(session.offers[passport]) do
        local skin = exports.skins:getWeaponSkin(skinId)
        if skin then
            array[#array + 1] = {
                skinId = skinId,
                name = skin.name or skinId,
                weaponModel = skin.weaponModel or "",
                imageURL = skin.imageURL or ""
            }
        end
    end
    sortSkins(array)
    return array
end

local function buildSessionState(passport, includeInventory)
    local session = getSessionByPassport(passport)
    local pendingInvite = invitesByTarget[passport]
    local inventory = {}

    if includeInventory then
        inventory = select(1, SkinsService.GetInventory(passport))
    end

    local payload = {
        inventory = inventory,
        session = nil,
        pendingInvite = nil
    }

    if pendingInvite and pendingInvite.expiresAt <= now() then
        invitesByTarget[passport] = nil
        pendingInvite = nil
    end

    if pendingInvite then
        payload.pendingInvite = {
            fromPassport = pendingInvite.fromPassport,
            fromName = pendingInvite.fromName,
            expiresAt = pendingInvite.expiresAt
        }
    end

    if not session then
        return payload
    end

    local other = otherPassport(session, passport)
    payload.session = {
        id = session.id,
        status = session.status,
        expiresAt = session.expiresAt,
        selfPassport = passport,
        otherPassport = other,
        selfOffer = getOfferArray(session, passport),
        otherOffer = getOfferArray(session, other),
        selfConfirmed = session.confirmed[passport] == true,
        otherConfirmed = session.confirmed[other] == true,
        selfLocked = session.locked[passport] == true,
        otherLocked = session.locked[other] == true,
        canAddSkins = true
    }

    return payload
end

local function pushState(session, includeInventory)
    for _, item in ipairs(sessionPlayers(session)) do
        if item.source and item.source > 0 then
            TriggerClientEvent("tradeskins:state", item.source, buildSessionState(item.passport, includeInventory == true))
        end
    end
end

local function startSession(inviterPassport, inviterSource, targetPassport, targetSource, tradeCoinsPaid)
    local id = nextTradeId
    nextTradeId = nextTradeId + 1

    local session = {
        id = id,
        status = "active",
        aPassport = inviterPassport,
        bPassport = targetPassport,
        aSource = inviterSource,
        bSource = targetSource,
        offers = {
            [inviterPassport] = {},
            [targetPassport] = {}
        },
        confirmed = {
            [inviterPassport] = false,
            [targetPassport] = false
        },
        locked = {
            [inviterPassport] = false,
            [targetPassport] = false
        },
        expiresAt = now() + (Config.TradeTimeoutSeconds or 180),
        tradeCoinsPaid = tradeCoinsPaid or {}
    }

    sessions[id] = session
    playerSession[inviterPassport] = id
    playerSession[targetPassport] = id
    removeInviteForPassport(targetPassport)
    pushState(session, true)

    return session
end

local function closeSession(session, reason, notifyText)
    local players = sessionPlayers(session)

    if reason ~= "completed" and session.tradeCoinsPaid then
        local tradeCoinItem = Config.TradeCoinItem or "tradecoin"
        for passport, paid in pairs(session.tradeCoinsPaid) do
            if paid then
                vRP.GiveItem(passport, tradeCoinItem, 1, true)
                local src = vRP.Source(passport)
                if src and src > 0 then
                    notify(src, "important", "Trade Coin devolvida por cancelamento da troca.")
                end
            end
        end
    end

    cleanupSession(session)

    for _, item in ipairs(players) do
        if item.source and item.source > 0 then
            if reason == "completed" then
                TriggerClientEvent("tradeskins:success", item.source)
            end
            TriggerClientEvent("tradeskins:closed", item.source, reason or "closed")
            if notifyText and notifyText ~= "" then
                notify(item.source, "important", notifyText)
            end
        end
    end
end

local function validateOfferOwnership(session)
    for skinId in pairs(session.offers[session.aPassport]) do
        if not SkinsService.HasSkin(session.aPassport, skinId) then
            return false, session.aPassport, "missing_skin"
        end
    end

    for skinId in pairs(session.offers[session.bPassport]) do
        if not SkinsService.HasSkin(session.bPassport, skinId) then
            return false, session.bPassport, "missing_skin"
        end
    end

    for skinId in pairs(session.offers[session.aPassport]) do
        local hasConflict = SkinsService.HasSkinForSameWeapon(session.bPassport, skinId)
        if hasConflict then
            return false, session.bPassport, "duplicate_weapon"
        end
    end

    for skinId in pairs(session.offers[session.bPassport]) do
        local hasConflict = SkinsService.HasSkinForSameWeapon(session.aPassport, skinId)
        if hasConflict then
            return false, session.aPassport, "duplicate_weapon"
        end
    end

    return true
end

local function transferDirectional(fromPassport, toPassport, offerMap, moved)
    for skinId in pairs(offerMap) do
        local ok = SkinsService.Transfer(fromPassport, toPassport, skinId)
        if not ok then
            return false
        end
        moved[#moved + 1] = {
            fromPassport = fromPassport,
            toPassport = toPassport,
            skinId = skinId
        }
    end
    return true
end

local function rollbackTransfers(moved)
    for i = #moved, 1, -1 do
        local item = moved[i]
        SkinsService.Transfer(item.toPassport, item.fromPassport, item.skinId)
    end
end

local function finalizeSession(session)
    local valid, owner, errorType = validateOfferOwnership(session)
    if not valid then
        return false, owner, errorType
    end

    local moved = {}
    local first = transferDirectional(session.aPassport, session.bPassport, session.offers[session.aPassport], moved)
    if not first then
        rollbackTransfers(moved)
        return false
    end

    local second = transferDirectional(session.bPassport, session.aPassport, session.offers[session.bPassport], moved)
    if not second then
        rollbackTransfers(moved)
        return false
    end

    return true
end

function TradeService.Tick()
    local current = now()

    for target, invite in pairs(invitesByTarget) do
        if invite.expiresAt <= current then
            invitesByTarget[target] = nil
            local src = vRP.Source(target)
            if src then
                TriggerClientEvent("tradeskins:state", src, buildSessionState(target, false))
            end
        end
    end

    for _, session in pairs(sessions) do
        if session.expiresAt <= current then
            closeSession(session, "timeout", "Troca encerrada por tempo.")
        end
    end
end

function TradeService.GetHistory(passport)
    if not passport then
        return {}
    end

    if GetResourceState("cacheaside") == "started" then
        local key = historyCacheKey(passport)
        local cached = exports.cacheaside:Get("tradeskins:history", key)
        if cached ~= nil then
            return cached
        end

        local history = queryHistory(passport)
        exports.cacheaside:Set("tradeskins:history", key, history, Config.HistoryCacheTtl or 60)
        return history
    end

    return queryHistory(passport)
end

function TradeService.GetState(passport, includeInventory)
    return buildSessionState(passport, includeInventory == true)
end

function TradeService.RequestInvite(source, passport, targetPassport)
    targetPassport = parseInt(targetPassport)
    if not targetPassport or targetPassport <= 0 then
        return false, "Passaporte inválido."
    end

    if targetPassport == passport then
        return false, "Você não pode iniciar troca com você mesmo."
    end

    if getSessionByPassport(passport) then
        return false, "Você já está em uma troca."
    end

    if getSessionByPassport(targetPassport) then
        return false, "O alvo já está em uma troca."
    end

    if not enterCooldown(passport, "invite") then
        return false, "Aguarde alguns segundos para convidar novamente."
    end

    local targetSource = vRP.Source(targetPassport)
    if not targetSource or targetSource < 1 then
        return false, "Player offline."
    end

    local tradeCoinItem = Config.TradeCoinItem or "tradecoin"
    if not vRP.ConsultItem(passport, tradeCoinItem, 1) then
        return false, "Você precisa de um Trade Coin para iniciar uma troca."
    end

    if not vRP.ConsultItem(targetPassport, tradeCoinItem, 1) then
        return false, "O jogador alvo não possui um Trade Coin."
    end

    local inviterName = vRP.FullName(source) or ("#"..passport)
    local accepted = vRP.Request(targetSource, inviterName .. " deseja iniciar uma troca de skins com você. Aceitar?", "Aceitar", "Recusar")
    if not accepted then
        notify(source, "important", "O jogador recusou sua solicitação de troca.")
        return false, "O jogador recusou sua solicitação."
    end

    if getSessionByPassport(passport) or getSessionByPassport(targetPassport) then
        return false, "Um dos jogadores já entrou em outra troca."
    end

    if not vRP.TakeItem(passport, tradeCoinItem, 1, true) then
        notify(source, "negado", "Não foi possível consumir o Trade Coin do invitador.")
        return false, "Não foi possível consumir o Trade Coin."
    end

    if not vRP.TakeItem(targetPassport, tradeCoinItem, 1, true) then
        vRP.GiveItem(passport, tradeCoinItem, 1, true)
        notify(source, "negado", "Não foi possível consumir o Trade Coin do alvo. Troca cancelada.")
        notify(targetSource, "negado", "Não foi possível consumir seu Trade Coin. Troca cancelada.")
        return false, "Não foi possível consumir o Trade Coin do alvo."
    end

    local tradeCoinsPaid = { [passport] = true, [targetPassport] = true }
    startSession(passport, source, targetPassport, targetSource, tradeCoinsPaid)
    notify(source, "success", "Troca iniciada com sucesso.")
    notify(targetSource, "success", "Você aceitou a troca de skins.")
    return true, "Troca iniciada com sucesso."
end

function TradeService.RespondInvite(source, passport, accept)
    local invite = invitesByTarget[passport]
    if not invite then
        return false, "Nenhum convite pendente."
    end

    if invite.expiresAt <= now() then
        removeInviteForPassport(passport)
        return false, "Convite expirado."
    end

    local inviterPassport = invite.fromPassport
    local inviterSource = vRP.Source(inviterPassport)
    if not inviterSource then
        removeInviteForPassport(passport)
        return false, "O jogador que convidou está offline."
    end

    if getSessionByPassport(passport) or getSessionByPassport(inviterPassport) then
        removeInviteForPassport(passport)
        return false, "Um dos jogadores já entrou em outra troca."
    end

    if not accept then
        removeInviteForPassport(passport)
        notify(inviterSource, "important", "Seu convite de troca foi recusado.")
        return true
    end

    local tradeCoinItem = Config.TradeCoinItem or "tradecoin"
    if not vRP.ConsultItem(inviterPassport, tradeCoinItem, 1) then
        removeInviteForPassport(passport)
        notify(source, "negado", "O jogador que convidou não possui mais um Trade Coin.")
        notify(inviterSource, "negado", "Você não possui Trade Coin suficiente para iniciar a troca.")
        return false, "O invitador não possui Trade Coin."
    end

    if not vRP.ConsultItem(passport, tradeCoinItem, 1) then
        removeInviteForPassport(passport)
        notify(source, "negado", "Você precisa de um Trade Coin para aceitar a troca.")
        notify(inviterSource, "important", "O jogador alvo não possui Trade Coin.")
        return false, "Você não possui Trade Coin."
    end

    if not vRP.TakeItem(inviterPassport, tradeCoinItem, 1, true) then
        removeInviteForPassport(passport)
        notify(inviterSource, "negado", "Não foi possível consumir seu Trade Coin.")
        return false, "Não foi possível consumir o Trade Coin do invitador."
    end

    if not vRP.TakeItem(passport, tradeCoinItem, 1, true) then
        vRP.GiveItem(inviterPassport, tradeCoinItem, 1, true)
        removeInviteForPassport(passport)
        notify(source, "negado", "Não foi possível consumir seu Trade Coin. Troca cancelada.")
        notify(inviterSource, "negado", "Não foi possível consumir o Trade Coin do alvo. Troca cancelada.")
        return false, "Não foi possível consumir o Trade Coin do alvo."
    end

    local tradeCoinsPaid = { [inviterPassport] = true, [passport] = true }
    startSession(inviterPassport, inviterSource, passport, source, tradeCoinsPaid)
    notify(inviterSource, "success", "Troca iniciada com sucesso.")
    notify(source, "success", "Você aceitou o convite de troca.")
    return true
end

function TradeService.AddSkin(source, passport, skinId)
    local session = getSessionByPassport(passport)
    if not session then
        return false, "Nenhuma troca ativa."
    end

    if not isParticipant(session, passport) then
        return false, "Sem permissão."
    end

    if session.locked[passport] then
        return false, "Sua oferta está bloqueada após confirmar."
    end

    if type(skinId) ~= "string" or skinId == "" then
        return false, "Skin inválida."
    end

    local ownOffer = session.offers[passport]
    local total = 0
    for _ in pairs(ownOffer) do
        total = total + 1
    end

    if total >= (Config.MaxOfferSkins or 20) then
        return false, "Você atingiu o limite de skins na oferta."
    end

    if ownOffer[skinId] then
        return false, "Skin já adicionada na oferta."
    end

    if not SkinsService.HasSkin(passport, skinId) then
        return false, "Você não possui essa skin."
    end

    ownOffer[skinId] = true
    session.expiresAt = now() + (Config.TradeTimeoutSeconds or 180)
    pushState(session, true)
    return true
end

function TradeService.RemoveSkin(source, passport, skinId)
    local session = getSessionByPassport(passport)
    if not session then
        return false, "Nenhuma troca ativa."
    end

    if session.locked[passport] then
        return false, "Sua oferta está bloqueada após confirmar."
    end

    local ownOffer = session.offers[passport]
    if not ownOffer[skinId] then
        return false, "Skin não está na sua oferta."
    end

    ownOffer[skinId] = nil
    session.expiresAt = now() + (Config.TradeTimeoutSeconds or 180)
    pushState(session, true)
    return true
end

function TradeService.Confirm(source, passport)
    local session = getSessionByPassport(passport)
    if not session then
        return false, "Nenhuma troca ativa."
    end

    session.confirmed[passport] = true
    session.locked[passport] = true
    session.expiresAt = now() + (Config.TradeTimeoutSeconds or 180)
    pushState(session, true)

    local other = otherPassport(session, passport)
    if session.confirmed[passport] and session.confirmed[other] then
        local success, owner, errorType = finalizeSession(session)
        if not success then
            local offenderSource = owner and vRP.Source(owner) or nil

            if offenderSource then
                local errorMessage = "Você não possui mais todas as skins ofertadas."
                if errorType == "duplicate_weapon" then
                    errorMessage = "Você já possui uma skin para essa arma."
                end
                notify(offenderSource, "negado", errorMessage)
            end

            local closeMessage = "A troca falhou na validação final."
            if errorType == "duplicate_weapon" then
                closeMessage = "A troca falhou: um dos jogadores já possui skin para a mesma arma."
            end
            closeSession(session, "failed", closeMessage)
            return false, "Falha ao finalizar a troca."
        end

        saveCompletedTrade(session)
        closeSession(session, "completed", "Troca concluída com sucesso.")
    end

    return true
end

function TradeService.Cancel(passport, reason)
    local session = getSessionByPassport(passport)
    if not session then
        return false, "Nenhuma troca ativa."
    end

    closeSession(session, reason or "cancelled", "Troca cancelada.")
    return true
end

function TradeService.UpdatePlayerSource(passport, source)
    local session = getSessionByPassport(passport)
    if not session then
        return
    end

    if session.aPassport == passport then
        session.aSource = source
    elseif session.bPassport == passport then
        session.bSource = source
    end
end

function TradeService.OnDisconnect(passport)
    removeInviteForPassport(passport)
    local session = getSessionByPassport(passport)
    if session then
        closeSession(session, "disconnect", "Troca encerrada por desconexão.")
    end
end

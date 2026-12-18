local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

local RESOURCE_NAME = GetCurrentResourceName()

local TradeServer = {}
Tunnel.bindInterface(RESOURCE_NAME, TradeServer)
vCLIENT = Tunnel.getInterface(RESOURCE_NAME)

local function packResult(ok, message, payload)
    return {
        ok = ok == true,
        message = message or "",
        payload = payload or {}
    }
end

local function getPassport(source)
    return vRP.Passport(source)
end

function TradeServer.Open()
    local source = source
    local passport = getPassport(source)
    if not passport then
        return packResult(false, "Passaporte inválido.")
    end

    TradeService.UpdatePlayerSource(passport, source)
    local state = TradeService.GetState(passport, true)
    return packResult(true, "", state)
end

function TradeServer.GetState()
    local source = source
    local passport = getPassport(source)
    if not passport then
        return packResult(false, "Passaporte inválido.")
    end

    local state = TradeService.GetState(passport, true)
    return packResult(true, "", state)
end

function TradeServer.RequestInvite(targetPassport)
    local source = source
    local passport = getPassport(source)
    if not passport then
        return packResult(false, "Passaporte inválido.")
    end

    local ok, message = TradeService.RequestInvite(source, passport, targetPassport)
    local state = TradeService.GetState(passport, true)
    return packResult(ok, message, state)
end

function TradeServer.RespondInvite(accept)
    local source = source
    local passport = getPassport(source)
    if not passport then
        return packResult(false, "Passaporte inválido.")
    end

    local ok, message = TradeService.RespondInvite(source, passport, accept == true)
    local state = TradeService.GetState(passport, true)
    return packResult(ok, message, state)
end

function TradeServer.AddSkin(skinId)
    local source = source
    local passport = getPassport(source)
    if not passport then
        return packResult(false, "Passaporte inválido.")
    end

    local ok, message = TradeService.AddSkin(source, passport, skinId)
    local state = TradeService.GetState(passport, true)
    return packResult(ok, message, state)
end

function TradeServer.RemoveSkin(skinId)
    local source = source
    local passport = getPassport(source)
    if not passport then
        return packResult(false, "Passaporte inválido.")
    end

    local ok, message = TradeService.RemoveSkin(source, passport, skinId)
    local state = TradeService.GetState(passport, true)
    return packResult(ok, message, state)
end

function TradeServer.Confirm()
    local source = source
    local passport = getPassport(source)
    if not passport then
        return packResult(false, "Passaporte inválido.")
    end

    local ok, message = TradeService.Confirm(source, passport)
    local state = TradeService.GetState(passport, true)
    return packResult(ok, message, state)
end

function TradeServer.Cancel()
    local source = source
    local passport = getPassport(source)
    if not passport then
        return packResult(false, "Passaporte inválido.")
    end

    local ok, message = TradeService.Cancel(passport, "cancelled")
    local state = TradeService.GetState(passport, true)
    return packResult(ok, message, state)
end

function TradeServer.GetHistory()
    local source = source
    local passport = getPassport(source)
    if not passport then
        return {
            ok = false,
            message = "Passaporte inválido.",
            history = {}
        }
    end

    return {
        ok = true,
        message = "",
        history = TradeService.GetHistory(passport)
    }
end

CreateThread(function()
    exports.oxmysql:execute([[
        CREATE TABLE IF NOT EXISTS tradeskins_history (
            id INT NOT NULL AUTO_INCREMENT,
            passport_a INT NOT NULL,
            passport_b INT NOT NULL,
            offer_a_json LONGTEXT NOT NULL,
            offer_b_json LONGTEXT NOT NULL,
            created_at INT NOT NULL,
            PRIMARY KEY (id),
            INDEX idx_tradeskins_history_a (passport_a),
            INDEX idx_tradeskins_history_b (passport_b)
        )
    ]])

    while true do
        TradeService.Tick()
        Wait(1000)
    end
end)

AddEventHandler("Disconnect", function(passport, _source)
    local disconnected = parseInt(passport)
    if disconnected and disconnected > 0 then
        TradeService.OnDisconnect(disconnected)
    end
end)

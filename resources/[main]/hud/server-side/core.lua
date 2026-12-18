local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRPC = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")
vKEYBOARD = Tunnel.getInterface("keyboard")

Hypex = {}
Tunnel.bindInterface("hud", Hypex)

AddEventHandler("Connect", function(Passport, source)
    TriggerClientEvent("hud:setPassport", source, Passport)
end)

RegisterNetEvent("hud:requestPassport")
AddEventHandler("hud:requestPassport", function()
    local source = source
    local Passport = vRP.Passport(source)
    if Passport then
        TriggerClientEvent("hud:setPassport", source, Passport)
    end
end)

function Hypex.getPassport(source)
    return vRP.Passport(source) or 0
end

function Hypex.getHungerThirst(source)
    local Passport = vRP.Passport(source)
    if Passport then
        local Datatable = vRP.Datatable(Passport)
        if Datatable then
            return Datatable.Hunger or 100, Datatable.Thirst or 100
        end
    end
    return 100, 100
end

local Weather = 'EXTRASUNNY'
local Blackout = false
local freezeTime = false

RegisterCommand('apagao', function(source)
    local source = source or 0
    local Passport = vRP.Passport(source)
	if Passport and vRP.HasGroup(Passport, 'Clevel') or source == 0 then
		Blackout = not Blackout
        TriggerClientEvent("hud:requestBlackout", -1, Blackout)
	end
end)

RegisterCommand('time', function(source, args)
    local Passport = vRP.Passport(source)

    if Passport and (vRP.HasGroup(Passport, 'Admin', 1) or vRP.HasGroup(Passport, 'Eventos', 1)) then
        local hour = tonumber(args[1])
        local minute = tonumber(args[2])
        local weather = args[3]

        if hour and minute then
            defineServerTime(hour, minute)
        end

        if weather then
            Weather = weather
            TriggerClientEvent("hud:setWeather", -1, Weather)
        end

        exports["vrp"]:Embed("timeadmin",
            "**Passaporte:** " .. Passport ..
            "\n**Comando:** time" ..
            "\n**Hora:** " .. (hour or "N/A") ..
            "\n**Minuto:** " .. (minute or "N/A") ..
            "\n**Clima:** " .. (weather or "N/A") ..
            "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
        0xa3c846)
    end
end)

RegisterCommand("congelar", function(source,Message)
    local Passport = vRP.Passport(source)

    if Passport and vRP.HasGroup(Passport,"Admin",1) then
        freezeTime = not freezeTime
        if freezeTime then
            TriggerClientEvent("Notify",source,"important","Tempo congelado com sucesso!")
        else
            TriggerClientEvent("Notify",source,"important","Tempo descongelado com sucesso!")
        end
    end
end)

local WeatherTypes = {
    [1] = "EXTRASUNNY",
    [2] = "CLEAR",
    [3] = "CLOUDS",
    [4] = "OVERCAST",
    [5] = "RAIN",
    [6] = "THUNDER",
    [7] = "CLEARING",
    [8] = "NEUTRAL",
    [9] = "SMOG",
    [10] = "FOGGY",
    [11] = "XMAS",
    [12] = "SNOWLIGHT",
    [13] = "BLIZZARD"
}

RegisterCommand("clima", function(source)
    local Passport = vRP.Passport(source)

    if Passport then
        if vRP.HasGroup(Passport, "Admin", 1) or vRP.HasService(Passport, "Fotografo") or vRP.HasGroup(Passport, "Tiktok01") or vRP.HasGroup(Passport, "Tiktok02") then
            local Keyboard = vKEYBOARD.keyTriple(source, "Hora (0-23)", "Minuto (0-59)", "Clima (1-13)")

            if Keyboard then
                local hour = tonumber(Keyboard[1])
                local minute = tonumber(Keyboard[2])
                local weatherNumber = tonumber(Keyboard[3])

                if not hour or hour < 0 or hour > 23 then
                    TriggerClientEvent("Notify", source, "negado", "Hora inválida! Use valores entre 0 e 23.", 5000)
                    return
                end

                if not minute or minute < 0 or minute > 59 then
                    TriggerClientEvent("Notify", source, "negado", "Minuto inválido! Use valores entre 0 e 59.", 5000)
                    return
                end

                if not weatherNumber or not WeatherTypes[weatherNumber] then
                    TriggerClientEvent("Notify", source, "negado",
                        "Clima inválido! Use números de 1 a 13:<br>" ..
                        "<b>1</b> - Ensolarado | <b>2</b> - Limpo | <b>3</b> - Nublado<br>" ..
                        "<b>4</b> - Encoberto | <b>5</b> - Chuva | <b>6</b> - Trovão<br>" ..
                        "<b>7</b> - Clarear | <b>8</b> - Neutro | <b>9</b> - Poluído<br>" ..
                        "<b>10</b> - Neblina | <b>11</b> - Natal | <b>12</b> - Neve Leve<br>" ..
                        "<b>13</b> - Nevasca",
                    10000)
                    return
                end

                local weather = WeatherTypes[weatherNumber]

                TriggerClientEvent("hud:setPersonalTime", source, hour, minute, weather)

                TriggerClientEvent("Notify", source, "sucesso",
                    "Clima e horário alterados com sucesso!<br>" ..
                    "Hora: <b>" .. string.format("%02d:%02d", hour, minute) .. "</b><br>" ..
                    "Clima: <b>" .. weather .. "</b>",
                    8000
                )

                exports["vrp"]:Embed("timefotografo",
                    "**Passaporte:** " .. Passport ..
                    "\n**Comando:** clima" ..
                    "\n**Hora:** " .. hour ..
                    "\n**Minuto:** " .. minute ..
                    "\n**Clima:** " .. weather .. " (" .. weatherNumber .. ")" ..
                    "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                0xa3c846)
            end
        else
            TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este comando.", 5000)
        end
    end
end)

RegisterCommand("rclima", function(source)
    local Passport = vRP.Passport(source)

    if Passport then
        if vRP.HasGroup(Passport, "Admin", 1) or vRP.HasService(Passport, "Fotografo") or vRP.HasGroup(Passport, "Tiktok01") or vRP.HasGroup(Passport, "Tiktok02") then
            TriggerClientEvent("hud:resetPersonalTime", source)
            TriggerClientEvent("Notify", source, "sucesso", "Clima e horário pessoais voltaram ao padrão do servidor.", 5000)

            exports["vrp"]:Embed("timefotografo",
                "**Passaporte:** " .. Passport ..
                "\n**Comando:** rclima" ..
                "\n**Ação:** Resetou clima e horário pessoal" ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0xa3c846)
        else
            TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este comando.", 5000)
        end
    end
end)

RegisterCommand("resettime", function(source)
    local Passport = vRP.Passport(source)

    if Passport then
        if vRP.HasGroup(Passport, "Admin", 1) or vRP.HasService(Passport, "Fotografo") then
            TriggerClientEvent("hud:resetPersonalTime", source)
            TriggerClientEvent("Notify", source, "sucesso", "Clima e horário resetados para o padrão do servidor.", 5000)

                exports["vrp"]:Embed("resettime",
                "**Passaporte:** " .. Passport ..
                "\n**Comando:** resettime" ..
                "\n**Ação:** Resetou clima e horário pessoal" ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0xa3c846)
        else
            TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este comando.", 5000)
        end
    end
end)

GlobalState.subtractFromTime = 0

function getMsToSubtractForTime(hour, minute, timeInMs, secondsPerMinute)
    secondsPerMinute = secondsPerMinute or 5

    local currentSeconds = math.floor(timeInMs / 1000)
    local currentVirtualMinutes = math.floor(currentSeconds / secondsPerMinute)
    local targetVirtualMinutes = hour * 60 + minute
    local diffMinutes = currentVirtualMinutes - targetVirtualMinutes
    local diffSeconds = diffMinutes * secondsPerMinute
    local diffMs = diffSeconds * 1000

    return diffMs
end

function defineServerTime(hour, minute)
	GlobalState.subtractFromTime = getMsToSubtractForTime(hour, minute, GetGameTimer())
end

exports('defineServerTime', defineServerTime)

function msToHourMinute(ms, secondsPerMinute)
    secondsPerMinute = secondsPerMinute or 10

    local totalSeconds = math.floor(ms / 1000)
    local totalMinutes = math.floor(totalSeconds / secondsPerMinute)
    local hours = math.floor(totalMinutes / 60) % 24
    local minutes = totalMinutes % 60

    return {
        hour = hours,
        minute = minutes
    }
end

function getServerClock()
    local timeNow = GetGameTimer() - GlobalState.subtractFromTime
    local clockData = msToHourMinute(timeNow, secondsPerMinute)
    return clockData
end

exports('getServerClock', getServerClock)

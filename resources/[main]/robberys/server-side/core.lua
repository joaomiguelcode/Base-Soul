-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRPC = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Soul = {}
Tunnel.bindInterface("robberys", Soul)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Robberype = {}
local ActiveRobberies = {} 
-----------------------------------------------------------------------------------------------------------------------------------------
-- ROBBERYS:INIT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("robberys:Init")
AddEventHandler("robberys:Init", function(Number)
    local source = source
    local Passport = vRP.Passport(source)
    if Passport then
        local playerBucket = GetPlayerRoutingBucket(source)
        if playerBucket ~= 0 then
            TriggerClientEvent("Notify", source, "negado", "Você não pode roubar enquanto estiver em uma dimensão diferente.", 5000)
            return
        end

        if Robberys[Number] then
            if not Robberys[Number]["avaiable"] then
                if not Robberype[Number] then
                    Robberype[Number] = os.time()
                end

                if os.time() >= Robberype[Number] then
                    local Consult = vRP.InventoryItemAmount(Passport, Robberys[Number]["need"]["item"])
                    if Consult[1] >= Robberys[Number]["need"]["amount"] then
                        if not vRP.CheckDamaged(Consult[2]) then
                            local membersAvailable = false
                            for _, group in ipairs(Robberys[Number]["group"]) do
                                local _, groupTotal = vRP.NumPermission(group)
                                if groupTotal >= Robberys[Number]["population"] then
                                    membersAvailable = true
                                    break
                                end
                            end

                            if membersAvailable then
                                if vRP.TakeItem(Passport, Consult[2], Robberys[Number]["need"]["amount"]) then
                                    Robberype[Number] = os.time() + Robberys[Number]["cooldown"]
                                    Robberys[Number]["timavaiable"] = os.time() + Robberys[Number]["duration"]
                                    Robberys[Number]["avaiable"] = true
                                        
                                    ActiveRobberies[Number] = {passport = Passport, source = source, startTime = os.time()}

                                    local coords = GetEntityCoords(GetPlayerPed(source))
                                    local coordText = string.format("%.2f, %.2f, %.2f", coords.x, coords.y, coords.z)
                                    local startMessage = "**ID:** " .. parseFormat(Passport) ..
                                        "\n**Iniciou o roubo:** " .. Robberys[Number]["name"] ..
                                        "\n**ID Roubo:** " .. Number ..
                                        "\n**Horário do início:** " .. os.date("%H:%M:%S") ..
                                        "\n**CDS:** " .. coordText ..
                                        os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S")
                                    exports["vrp"]:Embed("robberysStaff", startMessage, 0xa3c846)
                                    exports["vrp"]:Embed("robberysPolice", startMessage, 0xa3c846)

                                    local alertMessage = "**ALERTA DE ROUBO**" ..
                                        "\n**ID:** " .. parseFormat(Passport) ..
                                        "\n**Local:** " .. Robberys[Number]["name"] ..
                                        "\n**ID Roubo:** " .. Number ..
                                        "\n**CDS:** " .. coordText ..
                                        os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S")
                                    exports["vrp"]:Embed("robberysPolice", alertMessage, 0xff0000)



                                    for _, group in ipairs(Robberys[Number]["group"]) do
                                        local groupService, _ = vRP.NumPermission(group, nil, true)
                                        for Passports, Sources in pairs(groupService) do
                                            TriggerClientEvent("NotifyPush", Sources,
                                                {
                                                    code = "QRU",
                                                    title = Robberys[Number]["name"],
                                                    x = Robberys[Number]
                                                        ["Coords"]["x"],
                                                    y = Robberys[Number]["Coords"]["y"],
                                                    z = Robberys
                                                        [Number]["Coords"]["z"],
                                                    time = "Recebido às " .. os.date("%H:%M"),
                                                    blipColor = 22
                                                })
                                            vRPC._PlaySound(Sources, "Beep_Green", "DLC_HEIST_HACKING_SNAKE_SOUNDS")
                                        end
                                    end

                                    if Robberys[Number].centralBank then
                                        exports['leste-apocalypse']:initRobbery()
                                    end

                                    TriggerClientEvent("Notify", source, "sucesso",
                                        "Progresso de roubo iniciado, estará concluído em <b>" ..
                                        Robberys[Number]["duration"] .. "</b> segundos.", 5000)
                                    
                                    TriggerClientEvent("robberys:StartAnimation", source, Number, Robberys[Number]["duration"])
                                end
                            else
                                TriggerClientEvent("Notify", source, "negado", "Contingente indisponível.", 5000)
                            end
                        else
                            TriggerClientEvent("Notify", source, "negado",
                                "<b>" .. itemName(Robberys[Number]["need"]["item"]) .. "</b> danificado.", 5000)
                        end
                    else
                        TriggerClientEvent("Notify", source, "importante",
                            "Precisa de <b>" ..
                            Robberys[Number]["need"]["amount"] ..
                            "x " .. itemName(Robberys[Number]["need"]["item"]) .. "</b>.", 5000)
                    end
                else
                    local Cooldown = parseInt(Robberype[Number] - os.time())
                    TriggerClientEvent("Notify", source, "azul",
                        "Cofre está vazio, aguarde <b>" .. Cooldown .. "</b> segundos.", 5000)
                end
            else
                if os.time() >= Robberys[Number]["timavaiable"] then
                    if ActiveRobberies[Number] then
                        ProcessRobberyCompletion(Number, ActiveRobberies[Number].source, ActiveRobberies[Number].passport)
                    end
                else
                    local Cooldown = parseInt(Robberys[Number]["timavaiable"] - os.time())
                    TriggerClientEvent("Notify", source, "azul",
                        "Roubo em andamento, aguarde <b>" .. Cooldown .. "</b> segundos.", 5000)
                end
            end
        end
    end
end)
---------------------------------------------------------------------
-- Ritakill — BÔNUS DE 10% EM ROUBOS POR 30 MINUTOS
---------------------------------------------------------------------
local drugEffect = {}

RegisterNetEvent("Ritakill:use")
AddEventHandler("Ritakill:use", function()
    local source = source
    drugEffect[source] = os.time() + (30 * 60) -- 30 minutos

    TriggerClientEvent("Notify", source, "sucesso","Você tomou <b>Ritakill</b>. (+10% em ganhos de roubos por 15 minutos)", 7000)
end)

function HasDrugEffect(source)
    if drugEffect[source] and drugEffect[source] > os.time() then
        return true
    end
    return false
end
-------------------------------------------------------------
-- METAFURY — BOOST 5% EM ROUBOS PEQUENOS
-------------------------------------------------------------
local metafuryEffect = {}

RegisterNetEvent("Metafury:use")
AddEventHandler("Metafury:use", function(playerSource)
    local source = playerSource or source
    if not source or source == 0 then 
        return 
    end
    
    metafuryEffect[source] = os.time() + (10 * 60)
    -- TriggerClientEvent("Notify", source, "azul", "Você tomou <b>Metafury</b>. (+5% em roubos pequenos por 10 minutos)", 7000)
end)

function HasMetafury(source)
    return metafuryEffect[source] and metafuryEffect[source] > os.time()
end

exports('HasMetafury', HasMetafury)
-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNÇÃO: PROCESSAR CONCLUSÃO DO ROUBO
-----------------------------------------------------------------------------------------------------------------------------------------
function ProcessRobberyCompletion(Number, source, Passport)
    if not Robberys[Number] or not ActiveRobberies[Number] then
        return
    end

    Robberys[Number]["avaiable"] = false

    TriggerClientEvent("robberys:StopAnimation", source)

    local total_receiv = ""
    local totalBonusAmount = 0

    local bonus = 1.0
    if HasDrugEffect(source) then
        bonus = 1.10
    end

    local blockedMetafuryTypes = {
        mazebank = true,
        bancocentral = true,
        bancopaleto = true,
        fortzancudo = true,
        madeireira = true,
        niobio = true,
        porto = true
    }

    local robberyType = Robberys[Number] and Robberys[Number]["type"]
    local canUseMetafury = not (robberyType and blockedMetafuryTypes[robberyType] == true)

    local hasMetafury = canUseMetafury and HasMetafury(source) or false
    local bonusBeforeMetafury = bonus
    if hasMetafury then
        bonus = bonus * 1.05
    end

    for k, v in pairs(Robberys[Number]["payment"]) do
        local amount = math.random(v["min"], v["max"])
        local amountWithoutMetafury = math.floor(amount * bonusBeforeMetafury)
        local finalAmount = math.floor(amount * bonus)
        
        if hasMetafury then
            local metafuryBonus = finalAmount - amountWithoutMetafury
            totalBonusAmount = totalBonusAmount + metafuryBonus
        end

        if total_receiv == "" then
            total_receiv = "Item: " .. v["item"] .. " Quantia: " .. finalAmount
        else
            total_receiv = total_receiv .. "\nItem: " .. v["item"] .. " Quantia: " .. finalAmount
        end

        vRP._GenerateItem(Passport, v["item"], finalAmount, true)
    end
    
    if hasMetafury and totalBonusAmount > 0 then
        TriggerClientEvent("Notify", source, "sucesso", "Você recebeu <b>$"..totalBonusAmount.."</b> em bônus por estar sob efeito do <b>Metafury</b>.", 5000)
    end

    local coords = GetEntityCoords(GetPlayerPed(source))
    local coordText = string.format("%.2f, %.2f, %.2f", coords.x, coords.y, coords.z)
    local itemsLine = tostring(total_receiv):gsub("\n", " | ")
    local finishMessage = "**ID:** " .. parseFormat(Passport) ..
        "\n**Concluiu o roubo:** " .. Robberys[Number]["name"] ..
        "\n**ID Roubo:** " .. Number ..
        "\n**Itens recebidos:** " .. itemsLine ..
        "\n**Puxou o dinheiro:** " .. GetPlayerName(source) ..
        "\n**Horário:** " .. os.date("%H:%M:%S") ..
        "\n**CDS:** " .. coordText ..
        os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S")
    exports["vrp"]:Embed("robberysStaff", finishMessage, 0x2ecc71)
    exports["vrp"]:Embed("robberysPolice", finishMessage, 0x2ecc71)

    ActiveRobberies[Number] = nil
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- THREAD: VERIFICAR TIMER DOS ROUBOS ATIVOS
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
    while true do
        Wait(1000) 
        for Number, robberyData in pairs(ActiveRobberies) do
            if Robberys[Number] and Robberys[Number]["avaiable"] then
                if os.time() >= Robberys[Number]["timavaiable"] then
                    local source = robberyData.source
                    local Passport = robberyData.passport

                    if GetPlayerName(source) then
                        ProcessRobberyCompletion(Number, source, Passport)
                    else
                        Robberys[Number]["avaiable"] = false
                        ActiveRobberies[Number] = nil
                    end
                end
            end
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- ROBBERYS:CANCEL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("robberys:Cancel")
AddEventHandler("robberys:Cancel", function(Number)
    local source = source
    local Passport = vRP.Passport(source)
    if Passport and ActiveRobberies[Number] then
        if ActiveRobberies[Number].passport == Passport then
            Robberys[Number]["avaiable"] = false
            Robberys[Number]["timavaiable"] = 0
            
            TriggerClientEvent("Notify", source, "importante", "Roubo cancelado por distanciamento.", 5000)
            
            TriggerClientEvent("robberys:StopAnimation", source)
            
            ActiveRobberies[Number] = nil
            
            local coords = GetEntityCoords(GetPlayerPed(source))
            local coordText = string.format("%.2f, %.2f, %.2f", coords.x, coords.y, coords.z)
            local cancelMessage = "**ID:** " .. parseFormat(Passport) ..
                "\n**Cancelou o roubo:** " .. Robberys[Number]["name"] ..
                "\n**ID Roubo:** " .. Number ..
                "\n**Motivo:** Distanciamento" ..
                "\n**Horário:** " .. os.date("%H:%M:%S") ..
                "\n**CDS:** " .. coordText ..
                os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S")
            exports["vrp"]:Embed("robberysStaff", cancelMessage, 0xffcc00)
        end
    end
end)
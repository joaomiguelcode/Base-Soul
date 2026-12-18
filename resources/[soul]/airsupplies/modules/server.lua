local activeAirSupply = false

local finishTime = os.time()
local function stopAirSupply(type)
    activeAirSupply = false
    Supply.Properties[type].coords = nil
    TriggerClientEvent(Supply.Config[type]["eventName"][2],-1)
end

local allEvents = {
    "melee_event",
    "pistol_event",
    "smg_event",
    "rifle_event"
}

local function initAirSupply(type, eventType)
    activeAirSupply = true

    local index = math.random(#Supply.Config[type]["positions"])
    if not eventType or eventType == "random" then
        eventType = allEvents[math.random(#allEvents)]
    end
    local data = Supply.Config[type]["positions"][index]
    Supply.Properties[type].coords = data.coords
    Supply.Properties[type].typeEvent = eventType
    TriggerClientEvent(Supply.Config[type]["eventName"][1],-1,{ x = data.coords.x, y = data.coords.y, z = data.coords.z,indexEvent = Supply.Properties[type].typeEvent  })
end



RegisterCommand("start-supply",function(source)
    local userId = vRP.Passport(source)
    if vRP.HasGroup(userId,"Admin") then
        if activeAirSupply then
            TriggerClientEvent('Notify',source,'important','Já existe um Airdrop lançado!',5000)
            return
        end
        initAirSupply("airSupply")

        finishTime = os.time() + (60 * 30)
        timerToEndSupply()
    end
end,false)

RegisterCommand("airdrop",function(source,args,rawCmd)
    local userId = vRP.Passport(source)
    if not vRP.HasGroup(userId,"Clevel") then
        return
    end
    
    if activeAirSupply then
        TriggerClientEvent('Notify',source,'important','Já existe um Airdrop lançado!',5000)
        return
    end
    
    if not args[1] or args[1] == "" then
        TriggerClientEvent('Notify',source,'important','Use: /airdrop [evento]\nEventos disponíveis: melee_event, pistol_event, smg_event, rifle_event',5000)
        return
    end
    
    local eventType = args[1]
    local isValidEvent = false
    
    for _, event in ipairs(allEvents) do
        if event == eventType then
            isValidEvent = true
            break
        end
    end
    
    if not isValidEvent then
        TriggerClientEvent('Notify',source,'important','Evento inválido! Eventos disponíveis: melee_event, pistol_event, smg_event, rifle_event',5000)
        return
    end
    
    initAirSupply("airSupply", eventType)
    finishTime = os.time() + (60 * 30)
    timerToEndSupply()
    TriggerClientEvent('Notify',source,'sucesso','Airdrop iniciado com evento: '..eventType,5000)
end,false)

RegisterCommand("stop-supply",function(source,args,rawCmd)
    local userId = vRP.Passport(source)
    if vRP.HasGroup(userId,"Admin") then
        if not activeAirSupply then
            TriggerClientEvent('Notify',source,'important','Não há nenhum Airdrop ativo no momento!',5000)
            return
        end
        stopAirSupply("airSupply")
        TriggerClientEvent('Notify',source,'sucesso','Airdrop cancelado com sucesso!',5000)
        TriggerClientEvent('Notify',-1,'amarelo','O Airdrop foi cancelado por um administrador!',10000)
    end
end,false)

RegisterCommand("cancelar-airdrop",function(source,args,rawCmd)
    local userId = vRP.Passport(source)
    if vRP.HasGroup(userId,"Admin") then
        if not activeAirSupply then
            TriggerClientEvent('Notify',source,'important','Não há nenhum Airdrop ativo no momento!',5000)
            return
        end
        stopAirSupply("airSupply")
        TriggerClientEvent('Notify',source,'sucesso','Airdrop cancelado com sucesso!',5000)
        TriggerClientEvent('Notify',-1,'amarelo','O Airdrop foi cancelado por um administrador!',10000)
    end
end,false)

function timerToEndSupply()
    CreateThread(function()
        while activeAirSupply do
            if os.time() >= finishTime then
                stopAirSupply("airSupply")
            end
            Wait(60000)
        end
    end)
end

Citizen.CreateThread(function()
    while true do
        local hour = os.date("%H:%M")
        if Supply.autoStarts[hour] then
            initAirSupply("airSupply", Supply.autoStarts[hour])
        end
        Citizen.Wait(60000)
    end
end)

local Active = {}
local collectingSource = nil

local activeMegaDrop = false
local megaDropCoords = nil
local megaDropItems = {}
local megaCollectingSource = nil
local megaActiveCollect = {}
local megaDropLanded = false
RegisterServerEvent("common:airsupply:Recieve",function()
	local source = source
    -- if source and exports["cerberus"]:SafeEvent(source, "common:airsupply:Recieve", { time = 60, notification = true, noBan = true }) then
    --     return
    -- end
	local user_id = vRP.Passport(source)
	if not user_id then return end

	if Active[user_id] then return end

	if collectingSource ~= nil then
		TriggerClientEvent("Notify", source, "negado", "Alguém já está coletando o Airdrop!", 5000)
		return
	end

	if not vRP.GetUserType(user_id, "Work") then
		TriggerClientEvent("Notify", source, "negado", "É impossível coletar o Airdrop sem estar em uma organização.", 5000)
		return
	end

    local tipo = "airSupply"
    local rescued = false
    collectingSource = source
    Active[user_id] = os.time() + 60
    TriggerClientEvent("Progress",source,"Coletando air drop",60000)
    TriggerClientEvent("inventory:Buttons",source,true)
    vRPC.playAnim(source,false,{"amb@medic@standing@tendtodead@idle_a","idle_a"},true)
    local animGraceEnd = os.time() + 3

    repeat
        if os.time() >= parseInt(Active[user_id]) then
            Active[user_id] = nil
            collectingSource = nil
            rescued = true
            vRPC._stopAnim(source,false)
            TriggerClientEvent("inventory:Buttons",source,false)
            local randomReward = Supply.Properties[tipo].typeEvent
            local selectedReward = Supply.Config[tipo]["rewards"][randomReward]

            local identity = vRP.Identity(user_id)
            local playerName = identity and identity.name .. " " .. identity.name2 or "Desconhecido"
            local coords = Supply.Properties[tipo].coords
            local itemsLog = {}
            for _, data in pairs(selectedReward) do
                table.insert(itemsLog, data.item .. " x" .. data.amount)
                vRP._GenerateItem(user_id,data.item,data.amount,true)
            end

            exports["vrp"]:Embed("airdropreward",
                "**Passaporte:** " .. user_id ..
                "\n**Nome:** " .. playerName ..
                "\n**Evento:** " .. (randomReward or "N/A") ..
                "\n**Itens Recebidos:** " .. table.concat(itemsLog, ", ") ..
                "\n**Local:** " .. (coords and ("X: " .. math.floor(coords.x) .. " Y: " .. math.floor(coords.y) .. " Z: " .. math.floor(coords.z)) or "N/A") ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0xa3c846)

            TriggerClientEvent("Notify",-1,"amarelo","O Airdrop foi coletado, o confronto foi finalizado!",30000)
            stopAirSupply("airSupply")
        end

        if os.time() >= animGraceEnd and not vCLIENT.IsPlayingAnim(source,"amb@medic@standing@tendtodead@idle_a","idle_a") then
            Active[user_id] = nil
            collectingSource = nil
            TriggerClientEvent("clearprogress",source)
        end

        Citizen.Wait(100)
    until Active[user_id] == nil or rescued

    Active[user_id] = nil
    collectingSource = nil
    TriggerClientEvent("inventory:Buttons",source,false)
    vRPC._stopAnim(source,false)
end)


exports('inZone',function(source)
    return vCLIENT.isInzone(source)
end)

RegisterCommand('inzone',function(source)
    print(exports['common']:inZone(source))
end,false)

AddEventHandler('Connect', function(userId, source)
    if activeAirSupply then
        local type = "airSupply"
        local coords = Supply.Properties[type].coords
        if coords then
            TriggerClientEvent(Supply.Config[type]["eventName"][1], source, {x = coords.x,y = coords.y,z = coords.z,indexEvent = Supply.Properties[type].typeEvent})
        end
    end

    if activeMegaDrop and megaDropCoords then
        if megaDropLanded then
            TriggerClientEvent("common:megadrop:client:sync", source, {x = megaDropCoords.x, y = megaDropCoords.y, z = megaDropCoords.z})
        else
            TriggerClientEvent("common:megadrop:client:start", source, {x = megaDropCoords.x, y = megaDropCoords.y, z = megaDropCoords.z})
        end
    end
end)

-- =====================================================================
-- MEGA DROP
-- =====================================================================

local function stopMegaDrop()
    activeMegaDrop = false
    megaDropLanded = false
    megaDropCoords = nil
    megaDropItems = {}
    TriggerClientEvent("common:megadrop:client:stop", -1)
end

RegisterCommand("criarmegadrop", function(source, args, rawCmd)
    local userId = vRP.Passport(source)
    if not userId then return end
    if not vRP.HasGroup(userId, "Admin") and not vRP.HasGroup(userId, "Clevel") then
        TriggerClientEvent('Notify', source, 'negado', 'Você não tem permissão para usar este comando.', 5000)
        return
    end
    TriggerClientEvent("common:megadrop:openUI", source)
end, false)

RegisterCommand("cancelarmegadrop", function(source, args, rawCmd)
    local userId = vRP.Passport(source)
    if not userId then return end
    if not vRP.HasGroup(userId, "Admin") and not vRP.HasGroup(userId, "Clevel") then return end
    if not activeMegaDrop then
        TriggerClientEvent('Notify', source, 'important', 'Não há nenhum Mega Drop ativo no momento.', 5000)
        return
    end
    stopMegaDrop()
    TriggerClientEvent('Notify', source, 'sucesso', 'Mega Drop cancelado com sucesso.', 5000)
    TriggerClientEvent('Notify', -1, 'amarelo', 'O Mega Drop foi cancelado por um administrador.', 10000)
end, false)

RegisterServerEvent("common:megadrop:launch")
AddEventHandler("common:megadrop:launch", function(coords, items)
    local source = source
    local userId = vRP.Passport(source)
    if not userId then return end
    if not vRP.HasGroup(userId, "Admin") and not vRP.HasGroup(userId, "Clevel") then return end

    if activeMegaDrop then
        TriggerClientEvent('Notify', source, 'important', 'Já existe um Mega Drop ativo no momento.', 5000)
        return
    end

    if not items or #items == 0 then
        TriggerClientEvent('Notify', source, 'important', 'Adicione pelo menos um item ao Mega Drop.', 5000)
        return
    end

    activeMegaDrop = true
    megaDropLanded = false
    megaDropCoords = coords
    megaDropItems = items

    TriggerClientEvent("common:megadrop:client:start", -1, {x = coords.x, y = coords.y, z = coords.z})
    TriggerClientEvent('Notify', -1, 'airDrop', 'Um <b>MEGA DROP</b> foi lançado! Confira o mapa.', 30000)

    CreateThread(function()
        Wait(525000)
        if activeMegaDrop then
            megaDropLanded = true
        end
    end)

    -- Timer de 30 minutos
    local endTime = os.time() + (60 * 30)
    CreateThread(function()
        while activeMegaDrop do
            if os.time() >= endTime then
                stopMegaDrop()
            end
            Wait(60000)
        end
    end)
end)

RegisterServerEvent("common:megadrop:Recieve")
AddEventHandler("common:megadrop:Recieve", function()
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return end
    if not activeMegaDrop then return end

    if megaActiveCollect[user_id] then return end

    if megaCollectingSource ~= nil then
        TriggerClientEvent("Notify", source, "negado", "Alguém já está coletando o Mega Drop!", 5000)
        return
    end

    if not vRP.GetUserType(user_id, "Work") then
        TriggerClientEvent("Notify", source, "negado", "É impossível coletar o Mega Drop sem estar em uma organização.", 5000)
        return
    end

    local rescued = false
    megaCollectingSource = source
    megaActiveCollect[user_id] = os.time() + 60
    TriggerClientEvent("Progress", source, "Coletando Mega Drop", 60000)
    TriggerClientEvent("inventory:Buttons", source, true)
    vRPC.playAnim(source, false, {"amb@medic@standing@tendtodead@idle_a", "idle_a"}, true)
    local animGraceEnd = os.time() + 3

    repeat
        if os.time() >= parseInt(megaActiveCollect[user_id]) then
            megaActiveCollect[user_id] = nil
            megaCollectingSource = nil
            rescued = true
            vRPC._stopAnim(source, false)
            TriggerClientEvent("inventory:Buttons", source, false)

            local identity = vRP.Identity(user_id)
            local playerName = identity and identity.name .. " " .. identity.name2 or "Desconhecido"
            local coords = megaDropCoords
            local itemsLog = {}

            for _, data in ipairs(megaDropItems) do
                local n = data and data.item and data.amount and tonumber(data.amount)
                if n and n > 0 then
                    local amt = math.floor(n)
                    table.insert(itemsLog, data.item .. " x" .. amt)
                    vRP._GenerateItem(user_id, data.item, amt, true)
                end
            end

            exports["vrp"]:Embed("airdropreward",
                "**[MEGA DROP]**" ..
                "\n**Passaporte:** " .. user_id ..
                "\n**Nome:** " .. playerName ..
                "\n**Itens Recebidos:** " .. table.concat(itemsLog, ", ") ..
                "\n**Local:** " .. (coords and ("X: " .. math.floor(coords.x) .. " Y: " .. math.floor(coords.y) .. " Z: " .. math.floor(coords.z)) or "N/A") ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0x0080ff)

            TriggerClientEvent("Notify", -1, "amarelo", "O Mega Drop foi coletado!", 30000)
            stopMegaDrop()
        end

        if os.time() >= animGraceEnd and not vCLIENT.IsPlayingAnim(source, "amb@medic@standing@tendtodead@idle_a", "idle_a") then
            megaActiveCollect[user_id] = nil
            megaCollectingSource = nil
            TriggerClientEvent("clearprogress", source)
        end

        Citizen.Wait(100)
    until megaActiveCollect[user_id] == nil or rescued

    megaActiveCollect[user_id] = nil
    megaCollectingSource = nil
    TriggerClientEvent("inventory:Buttons", source, false)
    vRPC._stopAnim(source, false)
end)
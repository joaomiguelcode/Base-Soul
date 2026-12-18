----------------------------------------------------------------------------------------------------
-- vRP
----------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

vCLIENT = Tunnel.getInterface("wall")

src = {}
Tunnel.bindInterface("wall",src)

----------------------------------------------------------------------------------------------------
-- Wall
----------------------------------------------------------------------------------------------------
RegisterCommand("wall",function(source)
    local Passport = vRP.getUserId(source)

    if Passport and (vRP.hasGroup(Passport,"Admin") or vRP.hasgroup(Passport, "Artista")) then
        local Identity = vRP.Identity(Passport)
        local PlayerName = Identity and (Identity["name"] or "") .. " " .. (Identity["name2"] or "") or vRP.FullName(source) or "Desconhecido"

        if Player(source)["state"]["_wallStatus"] then
            Player(source)["state"]:set("_wallStatus",false,true)
            TriggerClientEvent("Notify",source,"negado","Sistema de <b>wall</b> desativado.",8000)
            exports["vrp"]:Embed("wall", "**Passaporte:** " .. Passport .. "\n**Nome:** " .. PlayerName .. "\n**Ação:** Wall desativado\n**Source:** " .. source .. " " .. os.date("\n**Data:** %d/%m/%Y **Hora:** %H:%M:%S"))
        else
            Player(source)["state"]:set("_wallStatus",true,true)
            TriggerClientEvent("Notify",source,"sucesso","Sistema de <b>wall</b> ativado.",8000)
            exports["vrp"]:Embed("wall", "**Passaporte:** " .. Passport .. "\n**Nome:** " .. PlayerName .. "\n**Ação:** Wall ativado\n**Source:** " .. source .. " " .. os.date("\n**Data:** %d/%m/%Y **Hora:** %H:%M:%S"))
        end

        vCLIENT.ToogleWall(source,Player(source)["state"]["_wallStatus"])
    end
end)

----------------------------------------------------------------------------------------------------
-- State bags
----------------------------------------------------------------------------------------------------
CreateThread(function()
    Wait(20000)
    
    local players = GetPlayers()
    local total = #players
    local configured = 0
    local batchSize = 50
    local delayBetweenBatches = 2000
    
    for i = 1, total, batchSize do
        for j = i, math.min(i + batchSize - 1, total) do
            local source = tonumber(players[j])
            local Passport = vRP.Passport(source) or vRP.getUserId(source)
            
            if Passport then
                local Identity = vRP.FullName(source)
                local PlayerJob = "Desempregado"
                
                if vRP.GetUserType then
                    PlayerJob = vRP.GetUserType(Passport, "Work") or "Desempregado"
                elseif vRP.getUserJob then
                    PlayerJob = vRP.getUserJob(Passport) or "Desempregado"
                elseif vRP.getUserGroupByType then
                    PlayerJob = vRP.getUserGroupByType(Passport, "job") or "Desempregado"
                end
                
                local PlayerName = Identity or "Desconhecido"
                if PlayerName and #PlayerName > 25 then
                    PlayerName = string.sub(PlayerName, 1, 25)
                end
                
                Player(source)["state"]:set("_wall", { Passport, PlayerName, PlayerJob }, true)
                
                if Player(source)["state"]["_wallStatus"] == nil then
                    Player(source)["state"]:set("_wallStatus", false, true)
                end
                
                configured = configured + 1
            end
        end
        
        if i + batchSize <= total then
            Wait(delayBetweenBatches)
        end
    end
end)

----------------------------------------------------------------------------------------------------
-- Event
----------------------------------------------------------------------------------------------------
AddEventHandler("CharacterChosen", function(Passport, source, firstSpawn)
    if source and Passport then
        Wait(2000)
        
        local Identity = vRP.FullName(source)
        local PlayerJob = "Desempregado"
        
        if vRP.GetUserType then
            PlayerJob = vRP.GetUserType(Passport, "Work") or "Desempregado"
        elseif vRP.getUserJob then
            PlayerJob = vRP.getUserJob(Passport) or "Desempregado"
        elseif vRP.getUserGroupByType then
            PlayerJob = vRP.getUserGroupByType(Passport, "job") or "Desempregado"
        end
        
        local PlayerName = Identity or "Desconhecido"
        if PlayerName and #PlayerName > 25 then
            PlayerName = string.sub(PlayerName, 1, 25)
        end
        
        Player(source)["state"]:set("_wall", { Passport, PlayerName, PlayerJob }, true)
        if Player(source)["state"]["_wallStatus"] == nil then
            Player(source)["state"]:set("_wallStatus", false, true)
        end
    end
end)

----------------------------------------------------------------------------------------------------
-- Disconnect
----------------------------------------------------------------------------------------------------
AddEventHandler("Disconnect", function(Passport, source)
    if source then
        Player(source)["state"]:set("_wall", nil, true)
        Player(source)["state"]:set("_wallStatus", nil, true)
    end
end)
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

vSERVER = {}
Tunnel.bindInterface(GetCurrentResourceName(), vSERVER)

vCLIENT = Tunnel.getInterface(GetCurrentResourceName())
vKEYBOARD = Tunnel.getInterface("keyboard")

local command = splitString(config["Command"], " ")
local calls = {}
local firefighterCalls = {}

local staffStatsTable = config["StaffStatsTable"] or "calladmin_stats"
vRP.Prepare("calladmin/upsertStaffStats", "INSERT INTO `" .. staffStatsTable .. "` (id_staff, quantity) VALUES (@id_staff, 1) ON DUPLICATE KEY UPDATE quantity = quantity + 1")

local function getDiscordId(source)
	for _, id in ipairs(GetPlayerIdentifiers(source)) do
		if string.match(id, "discord:") then
			return string.gsub(id, "discord:", "")
		end
	end
	return nil
end

local function formatCoords(coords)
	if not coords then return "N/A" end
	return string.format("%.2f, %.2f, %.2f", coords.x, coords.y, coords.z)
end

RegisterCommand("call", function(source, args)
    local Passport = vRP.Passport(source)
    local identity = vRP.Identity(Passport)
    local Coords = vRP.GetEntityCoords(source)

    if args[1] == "adm" then
        for i, v in ipairs(calls) do
            if v.id == Passport then
                local remainingTime = config["Timeout"] - (os.time() - (v.openTimestamp or os.time()))
                if remainingTime > 0 then
                    local time = secondsToTimeDesc(remainingTime)
                    TriggerClientEvent("Notify", source, "negado", "Você já possui um chamado aberto, aguarde"..(time[3] > 0 and " "..time[3].."h" or "")..(time[2] > 0 and " "..time[2].."m" or "").." "..time[1].."s",5000)
                else
                    table.remove(calls, i)
                end
                return
            end
        end
        
        local Keyboard = vKEYBOARD.keySingle(source,"Descrição:", "")

        if Keyboard ~= false then
            if #Keyboard[1] > 100 then
                TriggerClientEvent("Notify", source, "negado", "Você ultrapassou o limite de 100 caracteres!",5000)
                return
            end
            
            local playerCoords = vRP.GetEntityCoords(source)
            local openDateTime = os.date("%d/%m/%Y %H:%M:%S")
            
            table.insert(calls, {
                id = Passport, 
                description = Keyboard, 
                name = identity.name.." "..identity.name2, 
                position = GetEntityCoords(GetPlayerPed(source)), 
                coords = playerCoords,
                time = os.date("%H:%M"),
                openDate = openDateTime,
                openTimestamp = os.time()
            })
            
            SetTimeout(config["Timeout"] * 1000, function()
                for i, v in ipairs(calls) do
                    if v.id == Passport then
                        table.remove(calls, i)
                        break
                    end
                end
            end)
            
            vCLIENT._countTime(source)
            
            local getPermission = vRP.NumPermission("Admin")
            for k,v in pairs(getPermission) do
                TriggerClientEvent("NotifyPush",v,{ 
                    code = 31, 
                    title = "Chamado Admin | Passaporte: "..Passport, 
                    x = Coords["x"], 
                    y = Coords["y"], 
                    z = Coords["z"], 
                    time = "Recebido às "..os.date("%H:%M"),
                    blipColor = 44 
                })
                vCLIENT._updateCalls(v)
            end
            
            TriggerClientEvent("Notify", source, "sucesso", "Chamado enviado com sucesso!", 5000)
        end
        
    -- elseif args[1] == "bombeiro" and PlayerAlive(source) then
    --     local currentTime = os.time()
        
    --     for i, v in ipairs(firefighterCalls) do
    --         if v.id == Passport then
    --             local remainingTime = config["Timeout"] - (currentTime - v.time)
    --             if remainingTime > 0 then
    --                 local time = secondsToTimeDesc(remainingTime)
    --                 TriggerClientEvent("Notify", source, "negado", "Você já possui um chamado aberto, aguarde"..(time[3] > 0 and " "..time[3].."h" or "")..(time[2] > 0 and " "..time[2].."m" or "").." "..time[1].."s",5000)
    --                 return
    --             else
    --                 table.remove(firefighterCalls, i)
    --             end
    --         end
    --     end
        
    --     local getPermission, amountBombeiro = vRP.NumPermission("Bombeiro", nil, true)
    --     local sent = false
        
    --     if amountBombeiro > 0 then
    --         for k, v in pairs(getPermission) do
    --             TriggerClientEvent("NotifyPush", v, {
    --                 code = 31, 
    --                 title = "Chamado Bombeiro | Passaporte: "..Passport, 
    --                 x = Coords["x"], 
    --                 y = Coords["y"], 
    --                 z = Coords["z"], 
    --                 time = "Recebido às "..os.date("%H:%M"),
    --                 blipColor = 1
    --             })
    --         end
    --         sent = true
    --     else
    --         local getHpi01, amountHpi01 = vRP.NumPermission("Hpi01", nil, true)
    --         local getHpi02, amountHpi02 = vRP.NumPermission("Hpi02", nil, true)
            
    --         if amountHpi01 > 0 or amountHpi02 > 0 then
    --             for k, v in pairs(getHpi01) do
    --                 TriggerClientEvent("NotifyPush", v, {
    --                     code = 31, 
    --                     title = "Chamado Bombeiro | Passaporte: "..Passport, 
    --                     x = Coords["x"], 
    --                     y = Coords["y"], 
    --                     z = Coords["z"], 
    --                     time = "Recebido às "..os.date("%H:%M"),
    --                     blipColor = 1
    --                 })
    --             end
                
    --             for k, v in pairs(getHpi02) do
    --                 TriggerClientEvent("NotifyPush", v, {
    --                     code = 31, 
    --                     title = "Chamado Bombeiro | Passaporte: "..Passport, 
    --                     x = Coords["x"], 
    --                     y = Coords["y"], 
    --                     z = Coords["z"], 
    --                     time = "Recebido às "..os.date("%H:%M"),
    --                     blipColor = 1
    --                 })
    --             end
    --             sent = true
    --         end
    --     end
        
    --     if sent then
    --         table.insert(firefighterCalls, {id = Passport, time = currentTime})
            
    --         SetTimeout(config["Timeout"] * 1000, function()
    --             for i, v in ipairs(firefighterCalls) do
    --                 if v.id == Passport then
    --                     table.remove(firefighterCalls, i)
    --                     break
    --                 end
    --             end
    --         end)
            
    --         TriggerClientEvent("Notify", source, "sucesso", "Chamado de bombeiro enviado com sucesso!", 5000)
    --     else
    --         TriggerClientEvent("Notify", source, "negado", "Não há bombeiros nem HPI em serviço no momento!", 5000)
    --     end
    -- else
    --     TriggerClientEvent("Notify", source, "negado", "Use: /call adm ou /call bombeiro", 5000)
    end
end)

function PlayerAlive(source)
    local ped = GetPlayerPed(source)
    if GetEntityHealth(ped) <= 101 then
        return false
    end
    return true
end

function vSERVER.accept(id)
    local source = source
    local Passport = vRP.Passport(source)
    local identity = vRP.Identity(Passport)
    local found = false
    
    if vRP.HasPermission(Passport, "Admin") then
        for i, v in ipairs(calls) do
            if v.id == id then
                found = true
                
                local adminCoords = vRP.GetEntityCoords(source)
                local acceptDateTime = os.date("%d/%m/%Y %H:%M:%S")
                local callerIdentity = vRP.Identity(v.id)
                
                -- Log usando a função padrão do VRP
                exports["vrp"]:Embed("CallAdmin",
                    "**Comando:** Chamado Aceito" ..
                    "\n**CDS de Quem Realizou:** " .. formatCoords(v.coords) ..
                    "\n**CDS de Quem Aceitou:** " .. formatCoords(adminCoords) ..
                    "\n**Passaporte de Quem Realizou:** " .. v.id ..
                    "\n**Nome de Quem Realizou:** " .. (callerIdentity and (callerIdentity.name .. " " .. callerIdentity.name2) or "N/A") ..
                    "\n**Passaporte de Quem Aceitou:** " .. Passport ..
                    "\n**Nome de Quem Aceitou:** " .. identity.name .. " " .. identity.name2 ..
                    "\n**Descrição:** " .. v.description[1] ..
                    "\n**Data e Hora de Abertura:** " .. (v.openDate or "N/A") ..
                    "\n**Data e Hora de Aceite:** " .. acceptDateTime
                )

                local discordId = getDiscordId(source)
                if discordId then
                    vRP.Query("calladmin/upsertStaffStats", { id_staff = discordId })
                end
                
                TriggerClientEvent("Notify", vRP.Source(v.id), "sucesso", identity.name.." "..identity.name2.." ("..Passport..") Aceitou seu chamado!",15000)
                table.remove(calls, i)
                
                for i, v in ipairs(vRP.NumPermission("Admin")) do
                    vCLIENT._updateCalls(v)
                end

                if vRP.Request(source,"Você deseja se teletransportar para o chamado aceitado?") then
                    SetEntityCoords(GetPlayerPed(source), v.position.x + 2, v.position.y + 2, v.position.z + 2)
                end
                break
            end
        end
    end

    if not found then
        TriggerClientEvent("Notify", source, "negado", "Chamado não encontrado ou já atendido!")
    end
end

function vSERVER.reject(id)
    local source = source
    local Passport = vRP.Passport(source)
    local identity = vRP.Identity(Passport)
    local found = false
    
    if vRP.HasPermission(Passport, "Admin") then
        for i, v in ipairs(calls) do
            if v.id == id then
                found = true
                
                local adminCoords = vRP.GetEntityCoords(source)
                local rejectDateTime = os.date("%d/%m/%Y %H:%M:%S")
                local callerIdentity = vRP.Identity(v.id)
                
                exports["vrp"]:Embed("CallAdmin",
                    "**Comando:** Chamado Recusado" ..
                    "\n**CDS de Quem Realizou:** " .. formatCoords(v.coords) ..
                    "\n**CDS de Quem Recusou:** " .. formatCoords(adminCoords) ..
                    "\n**Passaporte de Quem Realizou:** " .. v.id ..
                    "\n**Nome de Quem Realizou:** " .. (callerIdentity and (callerIdentity.name .. " " .. callerIdentity.name2) or "N/A") ..
                    "\n**Passaporte de Quem Recusou:** " .. Passport ..
                    "\n**Nome de Quem Recusou:** " .. identity.name .. " " .. identity.name2 ..
                    "\n**Descrição:** " .. v.description[1] ..
                    "\n**Data e Hora de Abertura:** " .. (v.openDate or "N/A") ..
                    "\n**Data e Hora de Recusa:** " .. rejectDateTime
                )
                
                TriggerClientEvent("Notify", source, "sucesso", "Chamado recusado com sucesso!", 5000)
                break
            end
        end
    end

    if not found then
        TriggerClientEvent("Notify", source, "negado", "Chamado não encontrado!")
    end
end

function vSERVER.getCalls()
    return calls
end

function vSERVER.checkPermission()
    local source = source
    local Passport = vRP.Passport(source)
    
    if vRP.HasPermission(Passport, "Admin") then
        return true
    end

    return false
end

function secondsToTimeDesc(seconds)
	if seconds then
		local results = {}
		local sec = (seconds % 60)
		local min = math.floor((seconds % 3600) / 60)
		local hou = math.floor((seconds % 86400) / 3600)
		
		return {sec, min, hou}
	end
	return ""
end

AddEventHandler("Disconnect", function(Passport, source)
    for i, v in ipairs(calls) do
        if v.id == Passport then
            table.remove(calls, i)
            break
        end
    end

    for i, v in ipairs(firefighterCalls) do
        if v.id == Passport then
            table.remove(firefighterCalls, i)
            break
        end
    end
end)
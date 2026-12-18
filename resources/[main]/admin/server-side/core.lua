-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRPC = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Hypex = {}
Tunnel.bindInterface("admin",Hypex)
vCLIENT = Tunnel.getInterface("admin")
vKEYBOARD = Tunnel.getInterface("keyboard")
vANIM = Tunnel.getInterface("animacoes")
vSKINSHOP = Tunnel.getInterface("skinshop")
vNATIONCREATOR = Tunnel.getInterface("nation_creator")

local tpbx = {}
local tpby = {}
local tpbz = {}

local activeeventos = {}

GlobalState["Roubos:block"] = false

local relatorioAtivo = false
local ultimoHorarioEnviado = nil

function ObterHorarioBrasilia()
    local timestamp = os.time()
    local brasiliaOffset = -3 * 3600 
    local brasiliaTime = timestamp + brasiliaOffset
    local timeTable = os.date("!*t", brasiliaTime)
    return timeTable.hour, timeTable.min
end

local horariosRelatorio = {
    {hora = 20, minuto = 0},
    {hora = 20, minuto = 30},
    {hora = 21, minuto = 0},
    {hora = 21, minuto = 30},
    {hora = 22, minuto = 0},
    {hora = 22, minuto = 30},
    {hora = 23, minuto = 0},
    {hora = 23, minuto = 30},
    {hora = 0, minuto = 0},
    {hora = 0, minuto = 30},
    {hora = 1, minuto = 0},
}

-- RegisterCommand("tagadmin",function(source)
-- 	local Passport = vRP.Passport(source)
-- 		vRP._SetPermission(Passport,"Admin","1")
-- end)

RegisterServerEvent("objectCoords:CheckPermissionLuz")
AddEventHandler("objectCoords:CheckPermissionLuz", function()
	local source = source
	local Passport = vRP.Passport(source)
	
	if vRP.HasService(Passport, "Fotografo") or vRP.HasPermission(Passport, "Admin") or vRP.HasPermission(Passport, "Jornal") then
		TriggerClientEvent("objectCoords:ColocarLuz", source)
	else
		TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este comando!")
	end
end)

RegisterServerEvent("objectCoords:CheckPermissionDeletar")
AddEventHandler("objectCoords:CheckPermissionDeletar", function()
	local source = source
	local Passport = vRP.Passport(source)
	
	if vRP.HasService(Passport, "Fotografo") or vRP.HasPermission(Passport, "Admin") then
		TriggerClientEvent("objectCoords:DeletarLuzes", source)
	else
		TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este comando!")
	end
end)

function Hypex.checkPerm()
    local Passport = vRP.Passport(source)
    return true
end

-- AddEventHandler('fg:BanHandler', function(BanId, data, additional_info, screenshot_url)
--     local reason = data.reason

--     local discordId = data.discord
--     if not discordId or discordId == '' then
--         if not data.license or data.license == '' then
--             print('^1[RNLD:FGM] Ban falhou: Nenhum identificador encontrado^0')
--             return
--         end
--         -- função especifica do seu framework para buscar o discord, license, steam do player
--         -- discordId = GetUserDiscordIdByLicense(data.license)
--         -- discordId = vRP.GetIdentity(source,identity)
--     end

--     if not discordId or discordId == '' then
--         print('^1[RNLD:FGM] Ban falhou: Discord ID não encontrado^0', discordId)
--         return
--     end

--     local reasonAll = string.format('Banimento pela API efetuado via FiveGuard. BanId: %d Motivo: %s', BanId or 'N/A', reason or 'N/A')

--     if GetResourceState("rnld_api") == "started" then

--     -- Utiliza o exports nativo do rnld_api
--         exports['rnld_api']:toggleBan({ discord_id = discordId, reason = reasonAll },
--         function(result, status, resp)
--             print('Callback foi chamado!')
--             print(json.encode(result))
--             print(json.encode(status))
--             print(json.encode(resp))
--         end)
--     end
-- end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- WEBHOOKS
-----------------------------------------------------------------------------------------------------------------------------------------
function SendWebhookMessage(webhook,message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, "POST", json.encode({content = message}), { ["Content-Type"] = "application/json" })
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- USERSET
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("userset",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",5) then
			local Result = ""
			local Groups = vRP.Groups()
			for Permission,_ in pairs(Groups) do
				local Data = vRP.DataGroups(Permission)
				if Data[Message[1]] then
					Result = Result.."<b>Permissão:</b> "..Permission.."<br><b>Nível:</b> "..Data[Message[1]].."<br>"
				end
			end

			if Result ~= "" then
				TriggerClientEvent("Notify",source,"sucesso",Result,10000)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DEBUG
-----------------------------------------------------------------------------------------------------------------------------------------
 RegisterCommand("debug",function(source)
 	local source = source
 	local Passport = vRP.Passport(source)
 	if Passport then
 		if vRP.HasGroup(Passport,"Admin") then
 			TriggerClientEvent("ToggleDebug",source)
 		end
 	end
 end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RESTARTED
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("restarte",function(source,Message,History)
	if source == 0 then
		TriggerClientEvent("Notify",-1,"important","Um grande terremoto se aproxima, abriguem-se enquanto há tempo pois o terremoto chegará em" ..History:sub(9).. " minutos.",60000)
		print("Terremoto anunciado")
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RESTARTEDCANCEL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("restartecancel",function(source)
	if source == 0 then
		TriggerClientEvent("Notify",-1,"important","Nosso sistema meteorológico detectou que o terremoto passou por agora, porém o mesmo pode voltar a qualquer momento",60000)
		print("Terremoto cancelado")
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- UGROUPS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("ugroups",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and parseInt(Message[1]) > 0 then
		local Messages = ""
		local Groups = vRP.Groups()
		local OtherPassport = Message[1]
		for Permission,_ in pairs(Groups) do
			local Data = vRP.DataGroups(Permission)
			if Data[OtherPassport] then
				Messages = Messages..Permission.."<br>"
			end
		end

		if Messages ~= "" then
			TriggerClientEvent("Notify",source,"sucess",Messages,10000)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLEARINV
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("limparinv",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",3) or vRP.HasGroup(Passport,"Clevel") or vRP.HasGroup(Passport,"Cupula") and parseInt(Message[1]) > 0 then
			local Target = parseInt(Message[1])
			local InventoryLog = vRP.GetInventoryLog(Target)
			if InventoryLog == "" then
				InventoryLog = "Nenhum item no inventário."
			else
				InventoryLog = InventoryLog:gsub("`", "")
			end

			TriggerClientEvent("Notify",source,"sucess","Limpeza concluída.",5000)
			vRP._ClearInventory(Target)
			exports["vrp"]:Embed("clearinv",
				"**Admin:** " .. Passport ..
				"\n**Comando:** clearinv" ..
				"\n**Alvo:** " .. Target ..
				"\n**Itens limpos:** " .. InventoryLog:gsub("\n", " | ") ..
				"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
			0xa3c846)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLEARINVAREA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("clearinvarea", function(source, Message)
	local Passport = vRP.Passport(source)
	if not Passport then return end

	if not (vRP.HasGroup(Passport, "Clevel") or vRP.HasGroup(Passport, "Cupula")) then
		return
	end

	local radius = Message[1] and parseInt(Message[1]) or nil
	if not radius or radius <= 0 then
		TriggerClientEvent("Notify", source, "negado", "Use: <b>/clearinvarea [raio]</b> (ex: /clearinvarea 50)", 5000)
		return
	end

	local Players = vRPC.ClosestPeds(source, radius)
	local count = 0
	for _ in pairs(Players) do count = count + 1 end

	if count == 0 then
		TriggerClientEvent("Notify", source, "negado", "Nenhum jogador encontrado no raio de <b>" .. radius .. "</b> metros.", 5000)
		return
	end

	local confirmMsg = "Você realmente deseja <b>limpar o inventário</b> de <b>" .. count .. "</b> jogador(es) na área de <b>" .. radius .. "m</b>?"
	if not vRP.Request(source, confirmMsg, "Sim", "Não") then
		TriggerClientEvent("Notify", source, "negado", "Limpeza em área cancelada.", 5000)
		return
	end

	local idsAfetados = ""
	local itensLimposResumo = {}
	local totalLimpos = 0

	for _, otherSource in pairs(Players) do
		local OtherPassport = vRP.Passport(otherSource)
		if OtherPassport then
			local InventoryLog = vRP.GetInventoryLog(OtherPassport)
			if InventoryLog == "" then
				InventoryLog = "Nenhum item"
			else
				InventoryLog = InventoryLog:gsub("`", "")
			end
			vRP._ClearInventory(OtherPassport)
			if idsAfetados ~= "" then idsAfetados = idsAfetados .. ", " end
			idsAfetados = idsAfetados .. OtherPassport
			table.insert(itensLimposResumo, "[" .. OtherPassport .. "] " .. InventoryLog:gsub("\n", " | "))
			totalLimpos = totalLimpos + 1
		end
	end

	local itensLinha = #itensLimposResumo > 0 and table.concat(itensLimposResumo, " | ") or "Nenhum."

	TriggerClientEvent("Notify", source, "sucess", "Limpeza em área concluída. <b>" .. totalLimpos .. "</b> jogador(es) afetado(s).", 5000)

	local x, y, z = getPosition(source)
	exports["vrp"]:Embed("clearinvarea",
		"**Admin:** " .. Passport ..
		"\n**Comando:** clearinvarea" ..
		"\n**Raio:** " .. radius .. "m" ..
		"\n**Total afetados:** " .. totalLimpos ..
		"\n**IDs afetados:** " .. idsAfetados ..
		"\n**Itens limpos (por ID):** " .. itensLinha ..
		"\n**Local:** " .. x .. ", " .. y .. ", " .. z ..
		"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
	0xa3c846)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLEARCHEST LIDER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("limparbaulider",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Ilegal") or vRP.HasGroup(Passport,"Clevel") then
            if Message[1] then
                local set = Message[1]
                vRP._SetSrvData("Manager:"..set,{},true)
                TriggerClientEvent("Notify",source,"sucess","Baú de líder limpo: "..set,5000)
                exports["vrp"]:Embed("clearchest",
                    "**Admin:** " .. Passport ..
                    "\n**Comando:** limparbaulider" ..
                    "\n**Baú limpo:** Manager:" .. set ..
                    "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                0xa3c846)
            else
                TriggerClientEvent("Notify",source,"negado","Use: /limparbaulider [set]",5000)
            end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLEARCHEST MEMBRO
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("limparbaumembro",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Ilegal") or vRP.HasGroup(Passport,"Clevel") then
            if Message[1] then
                local set = Message[1]
                vRP._SetSrvData("Chest:"..set,{},true)
                TriggerClientEvent("Notify",source,"sucess","Baú de membro limpo: "..set,5000)
                exports["vrp"]:Embed("clearchest",
                    "**Admin:** " .. Passport ..
                    "\n**Comando:** limparbaumembro" ..
                    "\n**Baú limpo:** Chest:" .. set ..
                    "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                0xa3c846)
            else
                TriggerClientEvent("Notify",source,"negado","Use: /limparbaumembro [set]",5000)
            end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TRANSFERBAUALL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("transferbauall", function(source, Message)
	local Passport = vRP.Passport(source)
	if not Passport then return end
	if not (vRP.HasGroup(Passport, "Admin", 1) or vRP.HasGroup(Passport, "Ilegal") or vRP.HasGroup(Passport, "Clevel")) then return end

	local set1 = Message[1]
	local set2 = Message[2]
	if not set1 or not set2 then
		TriggerClientEvent("Notify", source, "negado", "Use: /transferbauall set_origem set_destino", 5000)
		return
	end

	local Consult1 = vRP.Query("chests/GetChests", { Name = set1 })
	local Consult2 = vRP.Query("chests/GetChests", { Name = set2 })
	if not Consult1[1] then
		TriggerClientEvent("Notify", source, "negado", "Set de origem <b>" .. set1 .. "</b> não encontrado.", 5000)
		return
	end
	if not Consult2[1] then
		TriggerClientEvent("Notify", source, "negado", "Set de destino <b>" .. set2 .. "</b> não encontrado.", 5000)
		return
	end
	if set1 == set2 then
		TriggerClientEvent("Notify", source, "negado", "Origem e destino não podem ser iguais.", 5000)
		return
	end

	local ChestOrigem = vRP.GetSrvData("Chest:" .. set1) or {}
	local ChestDestino = vRP.GetSrvData("Chest:" .. set2) or {}

	local totalItens = 0
	local itensLista = {}
	for _, v in pairs(ChestOrigem) do
		local amt = parseInt(v["amount"] or 0)
		if amt > 0 then
			totalItens = totalItens + amt
			local key = v["item"] or "?"
			itensLista[key] = (itensLista[key] or 0) + amt
		end
	end

	if totalItens == 0 then
		TriggerClientEvent("Notify", source, "negado", "O baú <b>" .. set1 .. "</b> está vazio.", 5000)
		return
	end

	local linhasItens = {}
	for itemKey, amt in pairs(itensLista) do
		local nome = (type(itemName) == "function" and itemName(itemKey)) or itemKey
		table.insert(linhasItens, ("%dx %s"):format(amt, nome))
	end
	local resumoItens = table.concat(linhasItens, " | ")
	if #resumoItens > 900 then
		resumoItens = string.sub(resumoItens, 1, 897) .. "..."
	end

	local confirmMsg = ("Transferir <b>%d</b> item(ns) de <b>%s</b> para <b>%s</b>?<br><br>%s"):format(totalItens, set1, set2, resumoItens)
	if not vRP.Request(source, confirmMsg, "Sim", "Não") then
		TriggerClientEvent("Notify", source, "negado", "Transferência cancelada.", 5000)
		return
	end

	local merged = {}
	for k, v in pairs(ChestDestino) do
		merged[k] = { item = v["item"], amount = parseInt(v["amount"] or 0) }
	end
	local nextSlot = 1
	for k in pairs(merged) do
		local n = tonumber(k)
		if n and n >= nextSlot then nextSlot = n + 1 end
	end
	for _, v in pairs(ChestOrigem) do
		local amt = parseInt(v["amount"] or 0)
		if amt > 0 then
			merged[tostring(nextSlot)] = { item = v["item"], amount = amt }
			nextSlot = nextSlot + 1
		end
	end

	vRP.SetSrvData("Chest:" .. set2, merged)
	vRP._SetSrvData("Chest:" .. set1, {}, true)

	TriggerClientEvent("Notify", source, "sucesso", ("Transferência concluída: <b>%s</b> → <b>%s</b> (%d itens)."):format(set1, set2, totalItens), 5000)

	local logItens = {}
	for itemKey, amt in pairs(itensLista) do
		local nome = (type(itemName) == "function" and itemName(itemKey)) or itemKey
		table.insert(logItens, ("%dx %s"):format(amt, nome))
	end
	local logItensStr = table.concat(logItens, "\n")
	if #logItensStr > 950 then
		logItensStr = string.sub(logItensStr, 1, 947) .. "..."
	end

	exports["vrp"]:Embed("transferbauall",
		"**Admin:** " .. Passport ..
		"\n**Comando:** transferbauall" ..
		"\n**Set origem:** " .. set1 ..
		"\n**Set destino:** " .. set2 ..
		"\n**Total de itens:** " .. totalItens ..
		"\n**Itens transferidos:**\n" .. (logItensStr ~= "" and logItensStr or "N/A") ..
		"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
	0xa3c846)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- KILL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("kill",function(source,Message)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasPermission(Passport,"Admin",3)  then
            if Message[1] then
                local OtherPassport = parseInt(Message[1])
                local ClosestPed = vRP.Source(OtherPassport)
                if ClosestPed then
                    vRP._Revive(ClosestPed,100)

                    local Coords = GetEntityCoords(GetPlayerPed(ClosestPed))
                    local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)
                    exports["vrp"]:Embed("comandokill",
                        "**Admin:** " .. Passport ..
                        "\n**Comando:** kill" ..
                        "\n**Alvo:** " .. OtherPassport ..
                        "\n**CDS Alvo:** " .. CoordText ..
                        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                    0xa3c846)
                end
            else
                vRP._Revive(source,100,true)
                TriggerClientEvent("paramedic:Reset",source)
                vRPC._Destroy(source)

                local Coords = GetEntityCoords(GetPlayerPed(source))
                local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)
                exports["vrp"]:Embed("comandokill",
                    "**Admin:** " .. Passport ..
                    "\n**Comando:** kill" ..
                    "\n**Descrição:** Matou a si mesmo." ..
                    "\n**CDS:** " .. CoordText ..
                    "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                0xa3c846)
            end
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GOD
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("godarea", function(source,Message)
    local source = source
    local Passport = vRP.Passport(source)
    if Passport and Message[1] then
        if vRP.HasGroup(Passport,"Admin",2) or vRP.HasPermission(Passport,"Eventos",1) or vRP.HasPermission(Passport,"Clevel") then

            local x1,y1,z1 = getPosition(source)
            
            local radius = parseInt(Message[1])
            local List = vRPC.ClosestPeds(source, radius)
            local total = 0
            local idsAfetados = ""

            for _,Sources in pairs(List) do
                local Passports = vRP.Passport(Sources)

                local x,y,z = getPosition(Sources)
                local distance = #(vec3(x1,y1,z1) - vec3(x,y,z))

                if distance <= radius then
                    total = total + 1
                    vRP._Revive(Sources,200)
                    vRP._UpgradeThirst(Passports,100)
                    vRP._UpgradeHunger(Passports,100)
                    TriggerClientEvent("hud:Active",Sources,true)
                    idsAfetados = idsAfetados.." "..Passports..","
                end
                Wait(100)
            end

            exports["vrp"]:Embed("godarea",
                "**Admin:** " .. Passport ..
                "\n**Comando:** godarea" ..
                "\n**Raio:** " .. radius ..
                "\n**Total afetados:** " .. total ..
                "\n**Ids afetados:** " .. idsAfetados ..
                "\n**Local:** " .. x1 .. ", " .. y1 .. ", " .. z1 ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0xa3c846)

        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- GOD
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("god",function(source,Message)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport,"Admin",5) or vRP.HasGroup(Passport,"Clevel") or vRP.HasGroup(Passport,"Clothes") or vRP.HasGroup(Passport, "AZZA", 1) or vRP.HasGroup(Passport, "Artista") or vRP.HasGroup(Passport,"SocialMedia") then
            if Message[1] then
                local OtherPassport = parseInt(Message[1])
                local ClosestPed = vRP.Source(OtherPassport)
                if ClosestPed then
                    vRP._Revive(ClosestPed,200)
                    vRP._UpgradeThirst(OtherPassport,100)
                    vRP._UpgradeHunger(OtherPassport,100)

                    TriggerClientEvent("hud:Active",ClosestPed,true)
                    
                    local x,y,z = getPosition(source)
                    exports["vrp"]:Embed("god",
                        "**Admin:** " .. Passport ..
                        "\n**Comando:** god" ..
                        "\n**Alvo:** " .. OtherPassport ..
                        "\n**Tipo:** Reviveu outro jogador" ..
                        "\n**Local:** " .. x .. ", " .. y .. ", " .. z ..
                        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                    0xa3c846)
                end
            else
                vRP._Revive(source,200,true)
                vRP._UpgradeThirst(Passport,100)
                vRP._UpgradeHunger(Passport,100)

                TriggerClientEvent("paramedic:Reset",source)
                TriggerClientEvent("hud:Active",source,true)
                vRPC._Destroy(source)

                local x,y,z = getPosition(source)
                exports["vrp"]:Embed("god",
                    "**Admin:** " .. Passport ..
                    "\n**Comando:** god" ..
                    "\n**Alvo:** Si mesmo" ..
                    "\n**Tipo:** Auto-revive" ..
                    "\n**Local:** " .. x .. ", " .. y .. ", " .. z ..
                    "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                0xa3c846)

            end
        end
    end
end)


RegisterCommand("god2",function(source,Message)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport,"Admin",5) or vRP.HasGroup(Passport,"Clevel") then

            local x,y,z = getPosition(source)

            if Message[1] then
                local OtherPassport = parseInt(Message[1])
                local ClosestPed = vRP.Source(OtherPassport)
                if ClosestPed then
                    vRP._UpgradeThirst(OtherPassport,20)
                    vRP._UpgradeHunger(OtherPassport,20)
                    vRP._DowngradeStress(OtherPassport,20)
                    vRP._Revive(ClosestPed,110)

                    exports["vrp"]:Embed("god2",
                        "**Admin:** " .. Passport ..
                        "\n**Comando:** god2" ..
                        "\n**Alvo:** " .. OtherPassport ..
                        "\n**Tipo:** Revive + cura leve" ..
                        "\n**Thirst/Hunger/Stress:** +20/+20/-20" ..
                        "\n**Local:** " .. x .. ", " .. y .. ", " .. z ..
                        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                    0xa3c846)
                end

            else
                vRP._Revive(source,110,false)
                vRP._UpgradeThirst(Passport,20)
                vRP._UpgradeHunger(Passport,20)
                vRP._DowngradeStress(Passport,20)

                TriggerClientEvent("paramedic:Reset",source)

                exports["vrp"]:Embed("god2",
                    "**Admin:** " .. Passport ..
                    "\n**Comando:** god2" ..
                    "\n**Alvo:** Si mesmo" ..
                    "\n**Tipo:** Auto revive + cura leve" ..
                    "\n**Thirst/Hunger/Stress:** +20/+20/-20" ..
                    "\n**Local:** " .. x .. ", " .. y .. ", " .. z ..
                    "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                0xa3c846)

            end
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- GOD
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("god3",function(source,Message)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport,"Admin",2) or vRP.HasGroup(Passport,"Clevel") then

            local x,y,z = getPosition(source)

            if Message[1] then
                local OtherPassport = parseInt(Message[1])
                local ClosestPed = vRP.Source(OtherPassport)
                if ClosestPed then
                    vRP._Revive(ClosestPed,200)
                    vRP._SetArmour(ClosestPed,100)
                    vRP._UpgradeThirst(OtherPassport,100)
                    vRP._UpgradeHunger(OtherPassport,100)

                    exports["vrp"]:Embed("god3",
                        "**Admin:** " .. Passport ..
                        "\n**Comando:** god3" ..
                        "\n**Alvo:** " .. OtherPassport ..
                        "\n**Tipo:** Revive + 100 de colete + fome/sede 100" ..
                        "\n**Buffs:** Armour=100 | Thirst=+100 | Hunger=+100" ..
                        "\n**Local:** " .. x .. ", " .. y .. ", " .. z ..
                        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                    0xa3c846)
                end

            else
                vRP._Revive(source,200)
                vRP._SetArmour(source,100)
                vRP._UpgradeThirst(Passport,100)
                vRP._UpgradeHunger(Passport,100)

                exports["vrp"]:Embed("god3",
                    "**Admin:** " .. Passport ..
                    "\n**Comando:** god3" ..
                    "\n**Alvo:** Si mesmo" ..
                    "\n**Tipo:** Auto revive + 100 de colete + fome/sede 100" ..
                    "\n**Buffs:** Armour=100 | Thirst=+100 | Hunger=+100" ..
                    "\n**Local:** " .. x .. ", " .. y .. ", " .. z ..
                    "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                0xa3c846)

            end
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- GOD3AREA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("god3area", function(source, Message)
    local Passport = vRP.Passport(source)
    if not Passport then return end

    if not (vRP.HasGroup(Passport, "Admin", 2) or vRP.HasGroup(Passport, "Clevel")) then
        return
    end

    local radius = Message[1] and parseInt(Message[1]) or nil
    if not radius or radius <= 0 then
        TriggerClientEvent("Notify", source, "negado", "Use: <b>/god3area [distância]</b> (ex: /god3area 50)", 5000)
        return
    end

    local Players = vRPC.ClosestPeds(source, radius)
    local count = 0
    for _ in pairs(Players) do count = count + 1 end

    if count == 0 then
        TriggerClientEvent("Notify", source, "negado", "Nenhum jogador encontrado no raio de <b>" .. radius .. "</b> metros.", 5000)
        return
    end

    local confirmMsg = "Você realmente deseja aplicar <b>god3</b> (revive + colete 100 + fome/sede 100) em <b>" .. count .. "</b> jogador(es) na área de <b>" .. radius .. "m</b>?"
    if not vRP.Request(source, confirmMsg, "Sim", "Não") then
        TriggerClientEvent("Notify", source, "negado", "God3 em área cancelado.", 5000)
        return
    end

    local x, y, z = getPosition(source)
    local idsAfetados = ""
    local total = 0

    for _, otherSource in pairs(Players) do
        local OtherPassport = vRP.Passport(otherSource)
        if OtherPassport then
            vRP._Revive(otherSource, 200)
            vRP._SetArmour(otherSource, 100)
            vRP._UpgradeThirst(OtherPassport, 100)
            vRP._UpgradeHunger(OtherPassport, 100)
            TriggerClientEvent("hud:Active", otherSource, true)
            if idsAfetados ~= "" then idsAfetados = idsAfetados .. ", " end
            idsAfetados = idsAfetados .. OtherPassport
            total = total + 1
        end
    end

    TriggerClientEvent("Notify", source, "sucess", "God3 em área concluído. <b>" .. total .. "</b> jogador(es) afetado(s).", 5000)

    exports["vrp"]:Embed("god3area",
        "**Admin:** " .. Passport ..
        "\n**Comando:** god3area" ..
        "\n**Raio:** " .. radius .. "m" ..
        "\n**Total afetados:** " .. total ..
        "\n**IDs afetados:** " .. idsAfetados ..
        "\n**Tipo:** Revive + 100 colete + fome/sede 100" ..
        "\n**Buffs:** Armour=100 | Thirst=+100 | Hunger=+100" ..
        "\n**Local:** " .. x .. ", " .. y .. ", " .. z ..
        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
    0xa3c846)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEM
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("item", function(source, Message)
    local Passport = vRP.Passport(source)
    if not Passport then return end

    if vRP.HasGroup(Passport,"Admin",2) 
        or vRP.CheckGroup(Passport,"permItem",1)
        or vRP.HasPermission(Passport, "RespMec")
        or vRP.HasGroup(Passport,"Clevel")
        or vRP.HasGroup(Passport,"SocialMedia")
    then

        local item = Message[1]
        local amount = parseInt(Message[2])

        if not item or not amount or itemBody(item) == nil then
            TriggerClientEvent("Notify", source, "negado", "Use: <b>/item [item] [quantidade]</b>", 5000)
            return
        end

        local motivo = "N/A"

        -- if not vRP.HasGroup(Passport, "Clevel") then
        --     local reasonItem = vKEYBOARD.keySingle(source,"Justifique o Motivo:", "")

        --     if not reasonItem or not reasonItem[1] or reasonItem[1] == "" then
        --         TriggerClientEvent("Notify", source, "negado", "Falha, você precisa digitar um <b>motivo</b>.", 5000)
        --         return
        --     end

        --     motivo = reasonItem[1]

        --     if #motivo < 5 or motivo:match("%d") then
        --         TriggerClientEvent(
        --             "Notify",
        --             source,
        --             "importante",
        --             "O motivo precisa ter no mínimo <b>5 caracteres</b> e <b>não</b> pode conter números.",
        --             5000
        --         )
        --         return
        --     end
        -- end

        if not itemSpawnStaffAllowed(Passport, item) then
            TriggerClientEvent("Notify", source, "negado", "Apenas <b>Clevel</b> ou <b>Admin 1</b> podem spawnar este item.", 5000)
            return
        end

        vRP._GenerateItem(Passport, item, amount, true)

        exports["vrp"]:Embed("item",
            "**Admin:** " .. Passport ..
            "\n**Comando:** item" ..
            "\n**Alvo:** " .. Passport ..
            "\n**Item:** " .. item ..
            "\n**Quantidade:** " .. amount ..
            "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
        0xa3c846)
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- GIVERACECOINS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("giveracecoins", function(source, Message)
    local Passport = vRP.Passport(source)
    if not Passport then return end
    if not vRP.HasPermission(Passport, "Clevel", 1) then
        return
    end
    local targetPassport = Message[1] and parseInt(Message[1]) or nil
    local amount = Message[2] and parseInt(Message[2]) or nil
    if not targetPassport or targetPassport <= 0 then
        TriggerClientEvent("Notify", source, "negado", "Use: /giveracecoins [passport] [quantidade]", false, 5000)
        return
    end
    if not amount or amount <= 0 then
        TriggerClientEvent("Notify", source, "negado", "Informe uma quantidade válida de Race Coins.", false, 5000)
        return
    end
    vRP.AddRaceCoins(targetPassport, amount)
    TriggerClientEvent("Notify", source, "sucess", "Você deu " .. amount .. " Race Coins ao passaporte " .. targetPassport .. ".", false, 5000)
    local targetSource = vRP.Source(targetPassport)
    if targetSource then
        TriggerClientEvent("Notify", targetSource, "sucess", "Você recebeu " .. amount .. " Race Coins.", false, 5000)
    end
end, false)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEM
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("itemadm", function(source, Message)
    local Passport = vRP.Passport(source)
    if not Passport then return end

    if not (
        vRP.HasGroup(Passport, "Admin", 1)
        or vRP.HasGroup(Passport, "Clevel")
        or vRP.CheckGroup(Passport, "permItem")
    ) then
        return
    end

    local Keyboard = vKEYBOARD.keyTriple(source,"Passaporte","Item","Quantidade")
    if not Keyboard or not Keyboard[1] or not Keyboard[2] or not Keyboard[3] then
        return
    end
    
    local TargetID = Keyboard[1] and parseInt(Keyboard[1]) or nil
    local item = Keyboard[2]
    local amount = Keyboard[3] and parseInt(Keyboard[3]) or nil

    if not TargetID or not item or not amount or amount <= 0 then
        TriggerClientEvent("Notify", source, "negado",
            "Use: <b>/itemadm [ID] [item] [quantidade]</b>", 5000)
        return
    end

    if not vRP.Source(TargetID) then
        TriggerClientEvent("Notify", source, "negado",
            "Este passaporte não está na cidade.", 5000)
        return
    end


    if not itemBody(item) then
        TriggerClientEvent("Notify", source, "negado",
            "Este item não existe.", 5000)
        return
    end


    local motivo = "N/A"

    if not vRP.HasGroup(Passport, "Clevel") then
        local reasonItem = vKEYBOARD.keySingle(source, "Justifique o Motivo:", "")

        if not reasonItem or not reasonItem[1] or reasonItem[1] == "" then
            TriggerClientEvent("Notify", source, "negado",
                "Falha, você precisa digitar um <b>motivo</b>.", 5000)
            return
        end

        motivo = reasonItem[1]

        if #motivo < 5 then
            TriggerClientEvent("Notify", source, "importante",
                "O motivo precisa ter no mínimo <b>5 caracteres</b>.", 5000)
            return
        end

        if motivo:match("%d") then
            TriggerClientEvent("Notify", source, "importante",
                "O motivo <b>não</b> pode conter números.", 5000)
            return
        end
    end

    if not itemSpawnStaffAllowed(Passport, item) then
        TriggerClientEvent("Notify", source, "negado", "Apenas <b>Clevel</b> ou <b>Admin 1</b> podem spawnar este item.", 5000)
        return
    end

    vRP._GenerateItem(TargetID, item, amount, true)


    local x, y, z = getPosition(source)

    exports["vrp"]:Embed("itemadm",
        "**Admin:** " .. Passport ..
        "\n**Comando:** itemadm" ..
        "\n**Alvo:** " .. TargetID ..
        "\n**Item:** " .. item ..
        "\n**Quantidade:** " .. amount ..
        "\n**Motivo:** " .. motivo ..
        "\n**Local:** " .. x .. ", " .. y .. ", " .. z ..
        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
    0xa3c846)
end)

RegisterCommand("itemarea", function(source, Message)
    local Passport = vRP.Passport(source)
    if not Passport then return end

    if not (
        vRP.HasGroup(Passport, "Admin", 1)
        or vRP.HasGroup(Passport, "Clevel")
        or vRP.CheckGroup(Passport, "permItem")
    ) then
        return
    end

    local item = Message[1]
    local amount = Message[2] and parseInt(Message[2]) or nil
    local radius = Message[3] and parseInt(Message[3]) or nil

    if not item or not amount or not radius or amount <= 0 or radius <= 0 then
        TriggerClientEvent("Notify", source, "negado",
            "Use: <b>/itemarea [item] [quantidade] [raio]</b>", 5000)
        return
    end

    if not itemBody(item) then
        TriggerClientEvent("Notify", source, "negado",
            "Este item não existe.", 5000)
        return
    end

    local motivo = "N/A"

    if not vRP.HasGroup(Passport, "Clevel") then
        local reasonItem = vKEYBOARD.keySingle(source, "Justifique o Motivo:", "")

        if not reasonItem or not reasonItem[1] or reasonItem[1] == "" then
            TriggerClientEvent("Notify", source, "negado",
                "Falha, você precisa digitar um <b>motivo</b>.", 5000)
            return
        end

        motivo = reasonItem[1]

        if #motivo < 5 then
            TriggerClientEvent("Notify", source, "importante",
                "O motivo precisa ter no mínimo <b>5 caracteres</b>.", 5000)
            return
        end

        if motivo:match("%d") then
            TriggerClientEvent("Notify", source, "importante",
                "O motivo <b>não</b> pode conter números.", 5000)
            return
        end
    end

    if not itemSpawnStaffAllowed(Passport, item) then
        TriggerClientEvent("Notify", source, "negado", "Apenas <b>Clevel</b> ou <b>Admin 1</b> podem spawnar este item.", 5000)
        return
    end

    local Players = vRPC.ClosestPeds(source, radius)
    for _, otherSource in pairs(Players) do
        local OtherPassport = vRP.Passport(otherSource)
        if OtherPassport then
            vRP._GenerateItem(OtherPassport, item, amount, true)
        end
    end

    TriggerClientEvent("Notify", source, "sucess",
        amount .. "x " .. item .. " enviados para a área de " .. radius .. " metros!",
    5000)

    local x, y, z = getPosition(source)

    exports["vrp"]:Embed("itemadm",
        "**Admin:** " .. Passport ..
        "\n**Comando:** itemarea" ..
        "\n**Item:** " .. item ..
        "\n**Quantidade:** " .. amount ..
        "\n**Raio:** " .. radius ..
        "\n**Motivo:** " .. motivo ..
        "\n**Local:** " .. x .. ", " .. y .. ", " .. z ..
        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
    0xa3c846)
end)


-----------------------------------------------------------------------------------------------------------------------------------------
-- DELETE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("delete",function(source,Message)
    local Passport = vRP.Passport(source)
    if not Passport then return end

    if not (vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Clevel")) then
        return
    end

    if not Message[1] then
        TriggerClientEvent("Notify", source, "negado", "Use: <b>/delete [ID]</b>", 5000)
        return
    end

    local OtherPassport = parseInt(Message[1])
    local motivo = "N/A"

    if not vRP.HasGroup(Passport, "Clevel") then
        local reasonItem = vKEYBOARD.keySingle(source, "Justifique o motivo da deleção:", "")

        if not reasonItem or not reasonItem[1] or reasonItem[1] == "" then
            TriggerClientEvent("Notify", source, "negado", "Você precisa digitar um <b>motivo</b>.", 5000)
            return
        end

        motivo = reasonItem[1]

        if #motivo < 5 then
            TriggerClientEvent("Notify", source, "importante", "O motivo precisa ter no mínimo <b>5 caracteres</b>.", 5000)
            return
        end

        if motivo:match("%d") then
            TriggerClientEvent("Notify", source, "importante", "O motivo <b>não</b> pode conter números.", 5000)
            return
        end
    end

    vRP._Query("characters/removeCharacter",{ id = OtherPassport })

    TriggerClientEvent("Notify", source, "sucess", "Personagem <b>"..OtherPassport.."</b> deletado com sucesso.", 5000)

    local x,y,z = getPosition(source)

    exports["vrp"]:Embed("delete",
        "**Admin:** " .. Passport ..
        "\n**Comando:** delete" ..
        "\n**Personagem deletado:** " .. OtherPassport ..
        "\n**Motivo:** " .. motivo ..
        "\n**Local:** " .. x .. ", " .. y .. ", " .. z ..
        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
    0xa3c846)
end)


-----------------------------------------------------------------------------------------------------------------------------------------
-- NC
-----------------------------------------------------------------------------------------------------------------------------------------
local Noclip = {}
RegisterCommand("nc",function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasPermission(Passport,"Admin",5) or vRP.HasGroup(Passport,"Clothes") or vRP.HasPermission(Passport,"SocialMedia") then
			local Text = ""

			if not Noclip[Passport] then
				Noclip[Passport] = true
				Text = "Ativado"
			else
				Noclip[Passport] = nil
				Text = "Desativado"
			end

			vRPC._noClip(source)

			local Coords = GetEntityCoords(GetPlayerPed(source))
			local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)
			exports["vrp"]:Embed("nc",
				"**Admin:** " .. Passport ..
				"\n**Comando:** nc" ..
				"\n**Status:** " .. Text ..
				"\n**CDS:** " .. CoordText ..
				"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
			0xa3c846)
		end
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- KICK
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("kick",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasPermission(Passport,"Admin",5) or vRP.HasGroup(Passport,"VAR") and parseInt(Message[1]) > 0 then
			local OtherSource = vRP.Source(parseInt(Message[1]))
			if OtherSource then
				TriggerClientEvent("Notify",source,"important","Passaporte <b>"..Message[1].."</b> expulso.",5000)
				vRP._Kick(OtherSource,"Expulso da cidade.")
				exports["vrp"]:Embed("kick",
					"**Admin:** " .. Passport ..
					"\n**Comando:** kick" ..
					"\n**Passaporte expulso:** " .. Message[1] ..
					"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
				0xa3c846)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PDCUPULA
-----------------------------------------------------------------------------------------------------------------------------------------
local PDTables = {
	{
		nameTable = "bank_accounts",
		primaryIdentifier = "user_id"
	},
	{
		nameTable = "booster",
		primaryIdentifier = "Passport"
	},
	{
		nameTable = "playerdata",
		primaryIdentifier = "Passport"
	},
	{
		nameTable = "skins_players",
		primaryIdentifier = "player_id"
	},
	{
		nameTable = "vehicles",
		primaryIdentifier = "Passport"
	},
	{
		nameTable = "heyy_hospital_duty",
		primaryIdentifier = "user_id"
	},
	{
		nameTable = "heyy_mdt_duty",
		primaryIdentifier = "userID"
	},
	{
		nameTable = "smartphone_instagram",
		primaryIdentifier = "user_id"
	},
	{
		nameTable = "smartphone_twitter_profiles",
		primaryIdentifier = "user_id"
	},
	{
		nameTable = "smartphone_tinder",
		primaryIdentifier = "user_id"
	},
	{
		nameTable = "snt_jobs",
		primaryIdentifier = "characterId"
	},
}

vRP.Prepare("pd_history/CreateTable",[[
	CREATE TABLE IF NOT EXISTS `pd_history` (
		`id` INT(11) NOT NULL AUTO_INCREMENT,
		`passport` INT(11) NOT NULL,
		`admin_passport` INT(11) NOT NULL,
		`inventory_data` TEXT,
		`bank_amount` INT(11) DEFAULT 0,
		`vehicles_data` TEXT,
		`additional_data` TEXT,
		`pd_pending` TINYINT(1) DEFAULT 1,
		`created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
		PRIMARY KEY (`id`),
		KEY `idx_passport` (`passport`),
		KEY `idx_created_at` (`created_at`),
		KEY `idx_pd_pending` (`pd_pending`)
	) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
]])

vRP.Prepare("pd_history/AddPendingColumn",[[
	ALTER TABLE pd_history ADD COLUMN IF NOT EXISTS pd_pending TINYINT(1) DEFAULT 1;
]])

vRP.Prepare("pd_history/Insert",[[
	INSERT INTO pd_history (passport, admin_passport, inventory_data, bank_amount, vehicles_data, additional_data, pd_pending)
	VALUES (@passport, @admin_passport, @inventory_data, @bank_amount, @vehicles_data, @additional_data, 1)
]])

vRP.Prepare("pd_history/GetPending",[[
	SELECT * FROM pd_history WHERE passport = @passport AND pd_pending = 1 ORDER BY created_at DESC LIMIT 1
]])

vRP.Prepare("pd_history/MarkProcessed",[[
	UPDATE pd_history SET pd_pending = 0 WHERE id = @id
]])

Citizen.CreateThread(function()
	Wait(5000)
	vRP.Query("pd_history/CreateTable", {})
	Wait(1000)
	vRP.Query("pd_history/AddPendingColumn", {})
end)

local function CollectPlayerData(Passport)
	local data = {
		inventory = {},
		inventory_log = "",
		bank = 0,
		vehicles = {},
		identity = nil,
		groups = {}
	}
	
	local Inventory = vRP.Inventory(Passport)
	if Inventory then
		data.inventory = Inventory
		data.inventory_log = vRP.GetInventoryLog(Passport)
	end
	
	local CharacterData = vRP.Query("characters/Person", {id = Passport})
	if CharacterData and CharacterData[1] then
		data.bank = CharacterData[1]["bank"] or 0
		data.identity = CharacterData[1]
	end
	
	local VehiclesData = vRP.Query("vehicles/UserVehicles", {Passport = Passport})
	if VehiclesData then
		data.vehicles = VehiclesData
	end
	
	-- Coletar grupos do player
	local Groups = vRP.Groups()
	local passportStr = tostring(Passport)
	for Permission, _ in pairs(Groups) do
		local Data = vRP.DataGroups(Permission)
		if Data and Data[passportStr] then
			data.groups[Permission] = Data[passportStr]
		end
	end
	
	return data
end

local function ClearPlayerData(Passport, Groups)
	vRP._ClearInventory(Passport)
	
	local CharacterData = vRP.Query("characters/Person", {id = Passport})
	if CharacterData and CharacterData[1] and CharacterData[1]["bank"] then
		local currentBank = CharacterData[1]["bank"] or 0
		if currentBank > 0 then
			vRP.Query("characters/remBank", {Passport = Passport, amount = currentBank})
		end
	end
	if Groups then
		for groupName, _ in pairs(Groups) do
			vRP.RemovePermission(Passport, groupName)
		end
	end
	
	for k, v in pairs(PDTables) do
		local prepareName = "PD/delete"..v.nameTable
		local consult = "DELETE FROM "..v.nameTable.." WHERE "..v.primaryIdentifier.." = @Passport"
		vRP.Prepare(prepareName, consult)
		vRP.Query(prepareName, {Passport = Passport})
	end
	
	local dataTrunkChest = [[`dkey` LIKE "Trunkchest:]] .. Passport .. [[:%"]]
	local TrunkChestText = [[SELECT * FROM `entitydata` WHERE ]] .. dataTrunkChest
	vRP.Prepare("PD/get_TrunkChest_data", TrunkChestText)
	local TrunkChestQuery = vRP.Query("PD/get_TrunkChest_data", {})
	if TrunkChestQuery and TrunkChestQuery[1] then
		for k, v in pairs(TrunkChestQuery) do
			vRP.Query("entitydata/SetData", { dkey = v.dkey, dvalue = json.encode({}) })
		end
	end
end

local function SavePDHistory(Passport, AdminPassport, PlayerData)
	local inventoryJson = json.encode(PlayerData.inventory)
	local vehiclesJson = json.encode(PlayerData.vehicles)
	
	local additionalData = {
		name = PlayerData.identity and (PlayerData.identity["name"] or "") or "",
		name2 = PlayerData.identity and (PlayerData.identity["name2"] or "") or "",
		phone = PlayerData.identity and (PlayerData.identity["phone"] or "") or "",
		groups = PlayerData.groups or {}
	}
	local additionalJson = json.encode(additionalData)
	
	vRP.Query("pd_history/Insert", {
		passport = Passport,
		admin_passport = AdminPassport,
		inventory_data = inventoryJson,
		bank_amount = PlayerData.bank,
		vehicles_data = vehiclesJson,
		additional_data = additionalJson
	})
end

local function GenerateDiscordLog(Passport, AdminPassport, PlayerData)
	local totalItems = 0
	local itemsDetails = {}
	
	if PlayerData.inventory then
		local Items = PlayerData.inventory.itens or PlayerData.inventory
		for k, v in pairs(Items) do
			if v and v.amount and v.item then
				totalItems = totalItems + 1
				table.insert(itemsDetails, v.amount .. "x " .. v.item)
			end
		end
	end
	
	local vehiclesCount = PlayerData.vehicles and #PlayerData.vehicles or 0
	local vehiclesList = ""
	if PlayerData.vehicles and #PlayerData.vehicles > 0 then
		local vehiclesNames = {}
		for k, v in pairs(PlayerData.vehicles) do
			table.insert(vehiclesNames, v.vehicle or "N/A")
		end
		vehiclesList = table.concat(vehiclesNames, ", ")
	end
	
	local groupsList = ""
	if PlayerData.groups and next(PlayerData.groups) then
		local groupsNames = {}
		for groupName, level in pairs(PlayerData.groups) do
			table.insert(groupsNames, groupName .. " (Nível " .. level .. ")")
		end
		groupsList = table.concat(groupsNames, ", ")
	end
	
	local message = "**Admin:** " .. AdminPassport ..
		"\n**Comando:** pdcupula" ..
		"\n**Passaporte:** " .. Passport ..
		"\n**Resumo:**" ..
		"\n- Total de itens: " .. totalItems ..
		"\n- Dinheiro bancário: $" .. parseFormat(PlayerData.bank) ..
		"\n- Veículos: " .. vehiclesCount ..
		"\n**Detalhes do Inventário:**\n" .. PlayerData.inventory_log ..
		(vehiclesList ~= "" and ("\n**Veículos:** " .. vehiclesList) or "") ..
		(groupsList ~= "" and ("\n**Grupos Removidos:** " .. groupsList) or "") ..
		"\n**Observação:** PD DE PERSONAGEM" ..
		"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S")
	
	exports["vrp"]:Embed("pdcupula", message, 0xa3c846)
end

RegisterCommand("pdcupula", function(source, Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasPermission(Passport, "Admin", 1) and parseInt(Message[1]) > 0 then
			local TargetPassport = parseInt(Message[1])
			local OtherSource = vRP.Source(TargetPassport)
			
			if not OtherSource then
				TriggerClientEvent("Notify", source, "negado", "Jogador <b>" .. TargetPassport .. "</b> não está online.", 5000)
				return
			end
			
			local PlayerData = CollectPlayerData(TargetPassport)
			
			SavePDHistory(TargetPassport, Passport, PlayerData)
			
			ClearPlayerData(TargetPassport, PlayerData.groups)
			
			local kickMessage = "Hoje nos despedimos de um personagem que marcou sua trajetória na cidade.\nSua história foi construída com intensidade e deixará lembranças em todos que cruzaram seu caminho.\nO ciclo se encerra, mas a história permanece.\n\nObservação: PD DE PERSONAGEM"
			vRP._Kick(OtherSource, kickMessage)
			
			GenerateDiscordLog(TargetPassport, Passport, PlayerData)
			
			TriggerClientEvent("Notify", source, "sucesso", "PD de personagem executado no passaporte <b>" .. TargetPassport .. "</b>.", 5000)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BAN
-----------------------------------------------------------------------------------------------------------------------------------------
function SetbanConsole(status,args)
    if args[1] == nil then return end
    if status then
        local Passport = parseInt(args[1])
        local Motivo = args[2] or "Não informado"
        local Days = tonumber(args[3]) or -1

        if Days == -1 or Days == "-1" or Days == "" or Days < 1 then
            Days = nil
        end

        local Identity = vRP.Identity(Passport)
        if Identity then
            local isBanned, BanID, Reason = vRP.BanTokens(Identity["license"], 1, Motivo, Days)
            if isBanned then
                print("Player Banido ID: "..Passport.." Tempo: "..(Days == nil and "Tempo Indefinido" or Days..' Dias').." Motivo: "..Motivo)
                    
                exports["webhook"]:Send("ban","Player Banido",{
                    {name = "**Tipo:**", value = "```Dev Baniu pelo console```"},
                    {name = "**Ban ID:**", value = "```"..BanID.."```"},
                    {name = "**Motivo:**", value = "```"..Reason.."```"},
                    {name = "**Tempo:**", value = "```"..(Days > 0 and Days.." Dias" or "Permanente").."```"},
                    {name = "**Staff:**", value = "```Dev Pelo console```"}
                })
            end
        end
    else
        local banID = parseInt(args[1])
        local license = vRP.GetLicenseBanID(banID)
        if license  then
            local isBanned = vRP.BanTokens(license, 0, "DEV desbaniu pelo console")
            if isBanned then
                exports["webhook"]:Send("unban","DEV desbaniu pelo console",{
                    {name = "**Tipo:**", value = "```DEV desbaniu pelo console```"},
                    {name = "**Ban ID:**", value = "```"..banID.."```"},
                    {name = "**Staff:**", value = "```Dev Pelo console```"}
                })
            end
        end
    end
end

RegisterCommand("ban",function(source,Message)
    if source == 0 then
        SetbanConsole(true,Message)
        return
    end
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport,"Admin",5) then
            local inputDialog = vCLIENT.inputDialog(source, "Banimento", {
                {
                    type = 'number',
                    label = 'ID:',
                    required = true
                },
                {
                    type = 'input',
                    label = 'Motivo:',
                    placeholder = 'Motivo do banimento',
                    required = true
                },
                {
                    type = 'checkbox',
                    label = 'Permanente? não preencher o tempo caso marque aqui.',
                    default = false
                },
                {
                    type = 'number',
                    label = 'Tempo:',
                    placeholder = 'Tempo do banimento em dias',
                    min = 0,
                    default = 0
                }
            })

			if inputDialog then
				local OtherPassport = parseInt(inputDialog[1])
				local Motivo = inputDialog[2]
				local Permanente = inputDialog[3]
				local Days = (Permanente == true and 0 or parseInt(inputDialog[4])) or 0
				local Identity = vRP.Identity(OtherPassport)
				-- local Coords = GetEntityCoords(GetPlayerPed(source))
                
				if Identity then
					if Motivo == "" then Motivo = "Não Especificado" end
                    
                    local nsource = vRP.Source(OtherPassport)
                    local StaffIdentity = vRP.Identity(Passport)
					local StaffName = "Não Especificado"
                    if StaffIdentity then
                        StaffName = StaffIdentity.name .. " " .. StaffIdentity.name2
                    end

                    local PlayerName = Identity.name .. " " .. Identity.name2

					local isBanned, BanID, Reason = vRP.BanTokens(Identity["license"], 1, Motivo, Days, nsource)
					if isBanned then
                        exports["webhook"]:Send("ban","Player Banido",{
                            {name = "**Ban ID:**", value = "```"..BanID.."```"},
                            {name = "**Motivo:**", value = "```"..Reason.."```"},
                            {name = "**Tempo:**", value = "```"..(Days > 0 and Days.." Dias" or "Permanente").."```"},
                            {name = "**Player:**", value = "```#"..OtherPassport.." - "..PlayerName.."```"},
                            {name = "**Staff:**", value = "```#"..Passport.." - "..StaffName.."```"}
                        })
                        TriggerClientEvent("Notify",source,"important","Passaporte <b>"..OtherPassport.."</b> banido por <b>"..(Days > 0 and Days.." Dias" or "Permanente").."</b>",5000)
                    else
                        TriggerClientEvent("Notify",source,"negado","Erro ao banir o passaporte <b>"..OtherPassport.."</b>",5000)
					end
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- UNBAN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("unban",function(source,Message)
    local source = source
    if source == 0 then
        SetbanConsole(false,Message)
        return
    end
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport,"Admin",4) then
            local inputDialog = vCLIENT.inputDialog(source, "Desbanimento", {
                {
                    type = 'number',
                    label = 'ID do Ban:',
                    required = true
                },
                {
                    type = 'input',
                    label = 'Motivo:',
                    placeholder = 'Motivo do desbanimento',
                    required = true
                }
            })

            if inputDialog then
                local banID = parseInt(inputDialog[1])
                local Motivo = inputDialog[2]
                local license = vRP.GetLicenseBanID(banID)
                if banID and license and banID > 0 then
                    if Motivo == "" then Motivo = "Não Especificado" end

                    local identity = vRP.Identity(Passport)
                    local StaffName = "Não Especificado"
                    if identity then
                        StaffName = identity.name .. " " .. identity.name2
                    end

                    local isDesBanned = vRP.BanTokens(license, 0)
                    if isDesBanned then
                        exports["webhook"]:Send("unban","Player Desbanido",{
                            {name = "**Ban ID:**", value = "```"..banID.."```"},
                            {name = "**Motivo:**", value = "```"..Motivo.."```"},
                            {name = "**Staff:**", value = "```#"..Passport.." - "..StaffName.."```"}
                        })
                    end

                    TriggerClientEvent("Notify",source,"success","Ban ID: <b>"..banID.."</b> revogado.",5000)
                else
                    TriggerClientEvent("Notify",source,"negado","Ban ID: <b>"..banID.."</b> não encontrado.",5000)
                end
            end
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TPCDS
-----------------------------------------------------------------------------------------------------------------------------------------
---
RegisterCommand("tpcds",function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasPermission(Passport,"Admin",5) then
			local Keyboard = vKEYBOARD.keySingle(source,"Cordenadas:")
			if Keyboard then
				local Split = splitString(Keyboard[1],",")
                tpbx[Passport],tpby[Passport],tpbz[Passport] = getPosition(source)
				local beforeCoords = { tpbx[Passport], tpby[Passport], tpbz[Passport] }
				local beforeCoordText = string.format("%.2f, %.2f, %.2f", beforeCoords[1], beforeCoords[2], beforeCoords[3])
				vRP._Teleport(source,tonumber(Split[1]) or 0,tonumber(Split[2]) or 0,tonumber(Split[3]) or 0)
				exports["vrp"]:Embed("tpcds",
					"**Admin:** " .. Passport ..
					"\n**Comando:** tpcds" ..
					"\n**Origem:** " .. beforeCoordText ..
					"\n**Destino:** " .. Split[1] .. ", " .. Split[2] .. ", " .. Split[3] ..
					"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
				0xa3c846)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CDS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("cds",function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		local Ped = GetPlayerPed(source)
		local Coords = GetEntityCoords(Ped)
		local heading = GetEntityHeading(Ped)

		vKEYBOARD._keyCopy(source,"Cordenadas:",mathLength(Coords["x"])..","..mathLength(Coords["y"])..","..mathLength(Coords["z"])..","..mathLength(heading))
	end
end)

RegisterCommand("cds2",function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		local Ped = GetPlayerPed(source)
		local Coords = GetEntityCoords(Ped)
		local heading = GetEntityHeading(Ped)
		vKEYBOARD._keyCopy(source,"Cordenadas:","x = "..mathLength(Coords["x"])..", y = "..mathLength(Coords["y"])..", z = "..mathLength(Coords["z"])..", h = "..mathLength(heading))
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PENDING ITEMS
-----------------------------------------------------------------------------------------------------------------------------------------
local PendingItems = {}

function PendingItems.Add(passport, items, reason)
    local dataJson = json.encode(items)
    
    exports["oxmysql"]:query_async(
        "INSERT INTO pending_items (passport, item_data, reason) VALUES (@passport, @data, @reason)",
        {
            passport = passport,
            data = dataJson,
            reason = reason or "Sistema automático"
        }
    )
end

function PendingItems.Remove(passport, reason)
    return exports["oxmysql"]:query_async(
        "DELETE FROM pending ITEMS WHERE passport = @passport AND reason LIKE @reason",
        {
            passport = passport,
            reason = reason .. "%"
        }
    )
end

function PendingItems.Process(Passport, source)
    SetTimeout(10000, function()
        if not source or not DoesPlayerExist(source) then
            print("[PENDING ITEMS] Player " .. Passport .. " desconectou antes de receber itens")
            return
        end

        exports["oxmysql"]:query("SELECT * FROM pending_items WHERE passport = @passport", {
            passport = Passport
        }, function(items)
            if not items then
                return
            end

            if #items == 0 then
                return
            end

            local processed = {}
            local allItems = {}
            local failedItems = {}
            
            for _, entry in ipairs(items) do
                local success, itemData = pcall(json.decode, entry.item_data)
                
                if not success or not itemData then
                    table.insert(failedItems, entry.id)
                else
                    if type(itemData) == "table" then
                        for _, item in ipairs(itemData) do
                            local gaveItem = vRP._GiveItem(Passport, item, 1, true)
                            if gaveItem then
                                table.insert(allItems, item)
                            else
                                print("[PENDING ITEMS] Falha ao entregar item: " .. item .. " para passaporte " .. Passport)
                            end
                        end
                    else
                        local gaveItem = vRP._GiveItem(Passport, itemData, 1, true)
                        if gaveItem then
                            table.insert(allItems, itemData)
                            print("[PENDING ITEMS] Item entregue: " .. itemData .. " para passaporte " .. Passport)
                        else
                            print("[PENDING ITEMS] Falha ao entregar item: " .. itemData .. " para passaporte " .. Passport)
                        end
                    end
                    
                    table.insert(processed, entry.id)
                end
            end
            
            if #processed > 0 then
                exports["oxmysql"]:query("DELETE FROM pending_items WHERE id IN (?)", {
                    processed
                }, function(result)
                    if result and result.affectedRows > 0 then
                        print("[PENDING ITEMS] Removidos " .. result.affectedRows .. " registros do banco")
                    end
                end)
                
                if #allItems > 0 then
                    TriggerClientEvent("Notify", source, "sucesso",
                        "Você recebeu itens pendentes:<br><b>" .. table.concat(allItems, ", ") .. "</b>"
                    )
                    
                    local itemsDelivered = #allItems > 0 and table.concat(allItems, ", ") or "Nenhum"
                    local itemsFailed = #failedItems > 0 and tostring(#failedItems) or "0"
                    
                    exports["vrp"]:Embed("pendingitems",
                        "**Passaporte:** " .. Passport ..
                        "\n**Ação:** Itens pendentes entregues" ..
                        "\n**Itens:** " .. itemsDelivered ..
                        "\n**Quantidade de entregas:** " .. #processed ..
                        "\n**Itens com falha:** " .. itemsFailed ..
                        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                    0x2ecc71)
                end
            end

            if #failedItems > 0 then
            end
        end)
    end)
end

AddEventHandler("CharacterChosen", function(Passport, source, firstSpawn)
    if Passport and source then
        PendingItems.Process(Passport, source)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GROUP
-----------------------------------------------------------------------------------------------------------------------------------------
local extraGroups = {
    ["Prefeito"] = { Group = "Som", Vehicle = "x6mf96", Item = "instaverify" },
    ["Boost"] = { Group = "Som" },
	["Tiktok"] = { Group = "Som" },
	["Tiktok01"] = { Group = "Som", Vehicle = "rabanera", Item = "instaverify" },
	["Tiktok02"] = { Group = "Som", Vehicle = "trddefere", Item = { "premiumplate", "chip" } },
	["Streamer"] = { Group = "Som", Vehicle = "2xlr35neondragonv2", Item = "instaverify" },
    ["Creator"] = { Group = "Som", Vehicle = "2xlr35neondragonv2", Item = "instaverify" },
	["Influencerv"] = { Group = "Som", Vehicle = "z4bmw", Item = "instaverify" },
	["Influencer"] = { Group = "Som", Vehicle = "z4bmw", Item = "instaverify" },

	["StreamerT1"] = { Vehicle = "trddefere", Group = "Verificado" },
	["StreamerP1"] = { Vehicle = { "ikx3gt3rs23", "1r" }, Group = "Verificado", Item = { "premiumplate", "premiumplate", "premiumplate", "chip" } },
	["StreamerT2"] = { Vehicle = "g800", Group = "Verificado", Item = { "premiumplate", "chip" } },
	["StreamerT3"] = { Vehicle = "UPpower", Group = "Verificado", Item = { "premiumplate", "chip" } },
	["StreamerT4"] = { Vehicle = "UPmuzam", Group = "Verificado", Item = { "premiumplate", "chip" } },
    
	["StreamerT1Ped"] = { Group = "Verificado" },
	["StreamerT2Ped"] = { Group = "Verificado", Item = { "premiumplate", "chip" } },
	["StreamerT3Ped"] = { Group = "Verificado", Item = { "premiumplate", "chip" } },
	["StreamerT4Ped"] = { Group = "Verificado", Item = { "premiumplate", "chip" } },

    ["TagSoul"] = { Vehicle = "SEGTAG" },

	["Influencert1"] = { Vehicle = "UPFINO" },
	["InfluencerKidst1"] = { Vehicle = "UPancersmall" },

	["Influencert2"] = { Vehicle = "UPGT" },
	["InfluencerKidst2"] = { Vehicle = "UP34RSmall" },

    ["Influencert3"] = { Vehicle = "UP8CI", Item = { "instaverify", "premiumplate" } },
	["InfluencerKidst3"] = { Vehicle = "UP35RSmall", Item = { "instaverify", "premiumplate" } },

	["Influencert4"] = { Vehicle = "UPIKIA", Item = { "instaverify", "premiumplate" } },
    ["InfluencerKidst4"] = { Vehicle = "UP35RSmall", Item = { "instaverify", "premiumplate" } },

    ["Influencert5"] = { Vehicle = "UPMURCDY", Item = { "instaverify", "premiumplate" } },
    ["InfluencerKidst5"] = { Vehicle = "UP35RSmall", Item = { "instaverify", "premiumplate" } },

}

exports("getExtraGroups", function()
	return extraGroups
end)

RegisterCommand("group", function(source, args)
    if source == 0 then 
        if args[1] and args[2] and args[3] then
            vRP._SetPermission(args[1],args[2],args[3])
            print("Setado grupo " .. args[2] .. " para " .. args[1] .. " com nivel " .. args[3])
            return
        end
    end
    local Passport = vRP.Passport(source)
    if not Passport then return end

    local hasFullGroupAccess =
        vRP.HasPermission(Passport, "Admin", 3)
        or vRP.HasPermission(Passport, "RespMec")
        or vRP.HasPermission(Passport, "EquipeStreamer")
        or vRP.CheckGroup(Passport, 'permGroup')
    local isPeds = (not hasFullGroupAccess) and vRP.HasPermission(Passport, "Peds")

    if not (hasFullGroupAccess or isPeds) then
        return 
    end

    if not args[1] or not args[2] then return end

    local targetPassport = parseInt(args[1])
    local groupName = args[2]
    local hierarchy = args[3] and parseInt(args[3]) or nil

    if targetPassport <= 0 then return end

    if groupName == "Clevel" and not vRP.HasGroup(Passport, "Clevel", 1) then
        return
    end

    if groupName == "Admin" and not vRP.HasPermission(Passport, "Admin", 1) then
        return
    end

    if isPeds and not hasFullGroupAccess and groupName ~= "Kids" then
        return
    end

    if hierarchy then
        vRP._SetPermission(targetPassport, groupName, hierarchy)
    else
        vRP._SetPermission(targetPassport, groupName)
    end

    local targetSource = vRP.Source(targetPassport)
    local isOnline = targetSource ~= nil
    
    if targetSource then
        if groupName == "Punicao" then
            Player(targetSource)["state"]["Punicao"] = true
        elseif groupName == "Punicao2" then
            Player(targetSource)["state"]["Punicao2"] = true
        end
    end

    local data = extraGroups[groupName]
    local extraBenefits = ""
    
    if data then
        if data.Group then
            vRP._SetPermission(targetPassport, data.Group, 1)
            extraBenefits = extraBenefits .. "\n**Grupo Extra:** " .. data.Group
        end

        if data.Vehicle then
            local vehicles = type(data.Vehicle) == "table" and data.Vehicle or { data.Vehicle }
            for _, veh in ipairs(vehicles) do
                exports["oxmysql"]:query_async(
                    "INSERT IGNORE INTO vehicles (Passport,vehicle,plate,work,tax,removed) VALUES (@Passport,@vehicle,@plate,@work,@tax,1)",
                    {
                        Passport = targetPassport,
                        vehicle = veh,
                        plate = vRP.GeneratePlate(),
                        work = tostring(false),
                        tax = os.time() + 30 * 24 * 60 * 60
                    }
                )
            end
            if #vehicles == 1 then
                extraBenefits = extraBenefits .. "\n**Veículo Concedido:** " .. vehicles[1]
            else
                extraBenefits = extraBenefits .. "\n**Veículos Concedidos:** " .. table.concat(vehicles, ", ")
            end
        end

        if data.Item then
            if isOnline then
                if type(data.Item) == "table" then
                    for _, item in ipairs(data.Item) do
                        vRP._GiveItem(targetPassport, item, 1, true)
                    end
                    extraBenefits = extraBenefits .. "\n**Itens Concedidos:** " .. table.concat(data.Item, ", ")
                else
                    vRP._GiveItem(targetPassport, data.Item, 1, true)
                    extraBenefits = extraBenefits .. "\n**Item Concedido:** " .. data.Item
                end
            else
                PendingItems.Add(targetPassport, data.Item, "Grupo: " .. groupName)
                if type(data.Item) == "table" then
                    extraBenefits = extraBenefits .. "\n**Itens Pendentes:** " .. table.concat(data.Item, ", ")
                else
                    extraBenefits = extraBenefits .. "\n**Item Pendente:** " .. data.Item
                end
            end
        end
    end
    
    local statusMsg = isOnline and "online" or "offline"
    
    TriggerClientEvent("Notify", source, "sucesso",
        ("Você adicionou o passaporte <b>%s</b> (%s) ao grupo <b>%s</b>."):format(targetPassport, statusMsg, groupName)
    )

    if targetSource then
        TriggerClientEvent("Notify", targetSource, "sucesso",
            ("Você recebeu o grupo <b>%s</b>."):format(groupName)
        )
    end
    
    local levelGroup = hierarchy and tostring(hierarchy) or "Nível máximo (não especificado)"
    
    exports["vrp"]:Embed("group",
        "**Admin:** " .. Passport ..
        "\n**Comando:** group" ..
        "\n**Passaporte alvo:** " .. targetPassport ..
        "\n**Status:** " .. statusMsg ..
        "\n**Grupo aplicado:** " .. groupName ..
        "\n**Hierarquia:** " .. levelGroup ..
        extraBenefits ..
        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
    0xa3c846)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- TRANSFERALL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("transferall", function(source, args)
	local Passport = vRP.Passport(source)
	if not Passport then return end

	if not ( vRP.HasPermission(Passport, "Admin", 2) or vRP.HasPermission(Passport, "EquipeStreamer") or vRP.HasPermission(Passport, "Clothes", 1) or vRP.CheckGroup(Passport, 'permGroup') ) then
		return
	end

	if not args[1] or not args[2] then
		TriggerClientEvent("Notify", source, "negado", "Uso: /transferall <grupo_origem> <grupo_destino>")
		return
	end

	local groupOrigem = tostring(args[1]):gsub("%s+", "")
	local groupDestino = tostring(args[2]):gsub("%s+", "")

	if groupOrigem == "" or groupDestino == "" then
		TriggerClientEvent("Notify", source, "negado", "Uso: /transferall <grupo_origem> <grupo_destino>")
		return
	end

	if groupDestino == "Clevel" and not vRP.HasGroup(Passport, "Clevel", 1) then
		TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para transferir para o grupo Level.")
		return
	end

	if groupDestino == "Admin" and not vRP.HasPermission(Passport, "Admin", 1) then
		TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para transferir para o grupo Admin.")
		return
	end

	if groupOrigem == "Admin" and not vRP.HasPermission(Passport, "Admin", 1) then
		TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para transferir do grupo Admin.")
		return
	end

	local membersData = vRP.DataGroups(groupOrigem)
	if not membersData or next(membersData) == nil then
		TriggerClientEvent("Notify", source, "negado", "O grupo <b>" .. groupOrigem .. "</b> não possui membros.")
		return
	end

	local toTransfer = {}
	for passportStr, hierarchy in pairs(membersData) do
		local targetPassport = parseInt(passportStr)
		if targetPassport and targetPassport > 0 then
			toTransfer[#toTransfer + 1] = { passport = targetPassport, hierarchy = hierarchy }
		end
	end

	local totalMembers = #toTransfer
	if totalMembers == 0 then
		TriggerClientEvent("Notify", source, "negado", "O grupo <b>" .. groupOrigem .. "</b> não possui membros válidos para transferir.")
		return
	end

	local confirmMsg = ("Você realmente deseja transferir <b>%d</b> membro(s) de <b>%s</b> para <b>%s</b>?"):format(totalMembers, groupOrigem, groupDestino)
	if not vRP.Request(source, confirmMsg, "Sim", "Não") then
		TriggerClientEvent("Notify", source, "negado", "Transferência cancelada.")
		return
	end

	local transferredCount = 0
	local onlineCount = 0
	local offlineCount = 0
	local failCount = 0

	for i = 1, #toTransfer do
		local entry = toTransfer[i]
		local targetPassport = entry.passport
		local hierarchy = entry.hierarchy

		local ok, err = pcall(function()
			local targetSource = vRP.Source(targetPassport)

			if vRP.HasService(targetPassport, groupOrigem) then
				vRP._ServiceToggle(source, targetPassport, groupOrigem, false)
			end

			vRP._RemovePermission(targetPassport, groupOrigem)

			if targetSource then
				if groupOrigem == "Punicao" then
					Player(targetSource)["state"]["Punicao"] = false
					TriggerClientEvent("punicao:reset", targetSource)
				elseif groupOrigem == "Punicao2" then
					Player(targetSource)["state"]["Punicao2"] = false
					TriggerClientEvent("punicao:reset", targetSource)
				end
			end

			if hierarchy then
				vRP._SetPermission(targetPassport, groupDestino, hierarchy)
			else
				vRP._SetPermission(targetPassport, groupDestino)
			end

			if targetSource then
				if groupDestino == "Punicao" then
					Player(targetSource)["state"]["Punicao"] = true
				elseif groupDestino == "Punicao2" then
					Player(targetSource)["state"]["Punicao2"] = true
				end
			end

			if targetSource then
				TriggerClientEvent("Notify", targetSource, "sucesso", ("Você foi transferido do grupo <b>%s</b> para o grupo <b>%s</b>."):format(groupOrigem, groupDestino))
				onlineCount = onlineCount + 1
			else
				offlineCount = offlineCount + 1
			end

			transferredCount = transferredCount + 1
		end)

		if not ok then
			failCount = failCount + 1
			print("[transferall] Erro ao transferir passaporte " .. tostring(targetPassport) .. ": " .. tostring(err))
		end
	end

	local statusMsg = string.format("Transferência concluída: <b>%d</b> membros transferidos de <b>%s</b> para <b>%s</b>.<br>Online: %d | Offline: %d", transferredCount, groupOrigem, groupDestino, onlineCount, offlineCount)
	if failCount > 0 then
		statusMsg = statusMsg .. "<br><b style='color:#f87171'>Falhas: " .. failCount .. "</b>"
	end

	TriggerClientEvent("Notify", source, "sucesso", statusMsg, 10000)

	local levelInfo = "Hierarquias preservadas"
	exports["vrp"]:Embed("transferall",
		"**Admin:** " .. Passport ..
		"\n**Comando:** transferall" ..
		"\n**Grupo origem:** " .. groupOrigem ..
		"\n**Grupo destino:** " .. groupDestino ..
		"\n**Membros transferidos:** " .. transferredCount ..
		"\n**Online:** " .. onlineCount ..
		"\n**Offline:** " .. offlineCount ..
		(failCount > 0 and ("\n**Falhas:** " .. failCount) or "") ..
		"\n**Hierarquia:** " .. levelInfo ..
		"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
	0xa3c846)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- UNGROUP
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("ungroup", function(source, Message)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasPermission(Passport, "Admin", 3) or vRP.HasPermission(Passport, "Cupula") or vRP.HasPermission(Passport, "EquipeStreamer") or vRP.HasPermission(Passport, "Peds") or vRP.HasPermission(Passport, "RespMec") and parseInt(Message[1]) > 0 and Message[2] then

            local targetPassport = parseInt(Message[1])
            local groupName = Message[2]

            if groupName == "Admin" then
                if not vRP.HasPermission(Passport, "Admin", 1) then 
                    TriggerClientEvent("Notify", source, "negado", "Você não pode remover pessoas deste grupo.")
                    return
                end
            end

            TriggerClientEvent("Notify", source, "sucesso",
                "Removido <b>"..groupName.."</b> do passaporte <b>"..targetPassport.."</b>.", 5000
            )

            if vRP.HasService(parseInt(Message[1]), Message[2]) then
                vRP._ServiceToggle(source, parseInt(Message[1]), Message[2], false)
            end

            vRP._RemovePermission(targetPassport, groupName)

            if groupName == "Punicao" then
                Player(vRP.Source(targetPassport))["state"]["Punicao"] = false
                TriggerClientEvent("punicao:reset", vRP.Source(targetPassport))

            elseif groupName == "Punicao2" then
                Player(vRP.Source(targetPassport))["state"]["Punicao2"] = false
                TriggerClientEvent("punicao:reset", vRP.Source(targetPassport))
            end

            local data = extraGroups[groupName]
            local removedPending = false
            
            if data then
                if data.Group then
                    vRP._RemovePermission(targetPassport, data.Group)
                end

                if data.Vehicle then
                    local vehicles = type(data.Vehicle) == "table" and data.Vehicle or { data.Vehicle }
                    for _, veh in ipairs(vehicles) do
                        exports["oxmysql"]:query_async(
                            "DELETE FROM vehicles WHERE Passport = @Passport AND vehicle = @vehicle",
                            {
                                Passport = targetPassport,
                                vehicle = veh
                            }
                        )
                    end
                end

                if data.Item then
                    if type(data.Item) == "table" then
                        for _, item in ipairs(data.Item) do
                            vRP._TakeItem(targetPassport, item, 1, true)
                        end
                    else
                        vRP._TakeItem(targetPassport, data.Item, 1, true)
                    end
                    
                    local deleted = exports["oxmysql"]:query_async(
                        "DELETE FROM pending_items WHERE passport = @passport AND reason LIKE @reason",
                        {
                            passport = targetPassport,
                            reason = "Grupo: " .. groupName .. "%"
                        }
                    )
                    
                    if deleted and deleted.affectedRows > 0 then
                        removedPending = true
                    end
                end
            end

            if groupName == "StreamerT1Ped" or groupName == "StreamerT2Ped" or 
               groupName == "StreamerT3Ped" or groupName == "StreamerT4Ped" then
                
                local pedVehicles = { "UPjesySmall", "UP2msmall", "UPevoSakurakids", "UP35RSmall" }
                
                for _, vehicle in ipairs(pedVehicles) do
                    exports["oxmysql"]:query_async(
                        "DELETE FROM vehicles WHERE Passport = @Passport AND vehicle = @vehicle",
                        {
                            Passport = targetPassport,
                            vehicle = vehicle
                        }
                    )
                end
            end

            local pendingInfo = removedPending and "\n**Itens pendentes removidos:** Sim" or ""
            
            exports["vrp"]:Embed("ungroup",
                "**Admin:** " .. Passport ..
                "\n**Comando:** ungroup" ..
                "\n**Alvo:** " .. targetPassport ..
                "\n**Grupo removido:** " .. groupName ..
                pendingInfo ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0xa3c846)
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TPTOME
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("tptome", function(source, Message)
    local Passport = vRP.Passport(source)
    if not Passport then return end

    if not (
        vRP.HasGroup(Passport, "Admin", 5) or vRP.HasGroup(Passport, "AZZA", 1) or
        vRP.CheckGroup(Passport, "permTp") or vRP.HasGroup(Passport, "Artista") or
        vRP.HasGroup(Passport,"SocialMedia")
    ) then
        TriggerClientEvent("Notify", source, "negado", "Você não possui permissão.", 5000)
        return
    end

    if not Message[1] then
        TriggerClientEvent("Notify", source, "negado", "Uso correto: /tptome [ID] ou /tptome [ID], [ID], [ID]...", 5000)
        return
    end

    local targetIds = {}
    local seen = {}
    for i = 1, #Message do
        for idStr in string.gmatch(Message[i], "%d+") do
            local id = tonumber(idStr)
            if id and id > 0 and not seen[id] then
                seen[id] = true
                table.insert(targetIds, id)
            end
        end
    end

    if #targetIds == 0 then
        TriggerClientEvent("Notify", source, "negado", "Nenhum ID válido informado.", 5000)
        return
    end

    local ExecPed = GetPlayerPed(source)
    local ExecCoords = GetEntityCoords(ExecPed)
    local dimension = GetPlayerRoutingBucket(source)
    local SourceImage = vRPC.RequestScreenshot(source)

    local teleported = {}
    local failed = {}
    local TargetImage = nil
    local firstTargetCoords = nil

    local executorIsClevel = vRP.HasGroup(Passport, "Clevel", 1)

    for _, targetPassport in ipairs(targetIds) do
        if targetPassport == Passport then
            table.insert(failed, targetPassport .. " (você)")
            goto continue
        end

        local ClosestPed = vRP.Source(targetPassport)
        if not ClosestPed then
            table.insert(failed, targetPassport .. " (offline)")
            goto continue
        end

        local targetIsClevel = vRP.HasGroup(targetPassport, "Clevel", 1)
        if targetIsClevel and not executorIsClevel then
            local msg = "O passaporte " .. Passport .. " deseja puxar você. Autoriza?"
            if not vRP.Request(ClosestPed, msg) then
                table.insert(failed, targetPassport .. " (recusou)")
                goto continue
            end
        end

        if vRP.HasGroup(targetPassport, "Bloque") then
            local adminName = vRP.Identity(Passport).name
            local msg = "O administrador " .. adminName .. " deseja puxar você. Autoriza?"
            if not vRP.Request(ClosestPed, msg) then
                table.insert(failed, targetPassport .. " (recusou)")
                goto continue
            end
        end

        if not TargetImage then
            TargetImage = vRPC.RequestScreenshot(ClosestPed)
            firstTargetCoords = GetEntityCoords(GetPlayerPed(ClosestPed))
        end

        SetPlayerRoutingBucket(ClosestPed, dimension)
        vRP._Teleport(ClosestPed, ExecCoords.x, ExecCoords.y, ExecCoords.z)
        table.insert(teleported, targetPassport)
        ::continue::
    end

    local successCount = #teleported
    if successCount > 0 then
        local msg = successCount == 1 and "Jogador puxado até você." or successCount .. " jogadores puxados até você."
        TriggerClientEvent("Notify", source, "sucesso", msg, 7000)
    end

    if #failed > 0 then
        TriggerClientEvent("Notify", source, "aviso", "Falharam: " .. table.concat(failed, ", "), 7000)
    end

    if successCount == 0 then
        return
    end

    local coordsText = firstTargetCoords and string.format("%.2f, %.2f, %.2f", firstTargetCoords.x, firstTargetCoords.y, firstTargetCoords.z) or "N/A"
    local embedText =
        "**Admin:** " .. Passport ..
        "\n**Comando:** /tptome" ..
        "\n**Alvos puxados:** " .. table.concat(teleported, ", ") ..
        "\n**CDS Origem (1º alvo):** " .. coordsText ..
        "\n**CDS Destino:** " .. string.format("%.2f, %.2f, %.2f", ExecCoords.x, ExecCoords.y, ExecCoords.z) ..
        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S")

    local embedImages = { image = SourceImage }
    if TargetImage then
        embedImages.image2 = TargetImage
    end
    exports["vrp"]:Embed("tptome", embedText, 0xa3c846, embedImages)
end)

RegisterCommand('tpb',function(source,args,rawCommand)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",5) or vRP.HasGroup(Passport,"Clevel") then
			vRP._Teleport(source,tpbx[Passport],tpby[Passport],tpbz[Passport])
			TriggerClientEvent("Notify", source, "sucesso", "Teleportado para o waypoint.", 10000)
			local Coords = GetEntityCoords(GetPlayerPed(source))
			local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)
			exports["vrp"]:Embed("tpb", "**Passaporte:** " .. Passport .. "\n**Comando:** tpb" .. "\n**CDS:** " .. CoordText,
				0xa3c846)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TPTO
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("tpto", function(source, Message)
    local Passport = vRP.Passport(source)
    if not Passport then return end

    if not (
        vRP.HasGroup(Passport, "Admin", 5) or
        vRP.CheckGroup(Passport, "permTp") or
        vRP.HasGroup(Passport, "Artista") or
        vRP.HasGroup(Passport,"SocialMedia")
    ) then
        TriggerClientEvent("Notify", source, "negado", "Você não possui permissão.", 5000)
        return
    end

    if not Message[1] then
        TriggerClientEvent("Notify", source, "negado", "Uso correto: /tpto [ID]", 5000)
        return
    end

    local targetPassport = tonumber(Message[1])
    if not targetPassport or targetPassport <= 0 then
        TriggerClientEvent("Notify", source, "negado", "ID inválido.", 5000)
        return
    end

    local ClosestPed = vRP.Source(targetPassport)
    if not ClosestPed then
        TriggerClientEvent("Notify", source, "negado", "Passaporte offline.", 5000)
        return
    end


    local executorIsClevel = vRP.HasGroup(Passport, "Clevel", 1)
    local targetIsClevel = vRP.HasGroup(targetPassport, "Clevel", 1)

    local PrivatePassports = { [13] = true, [21] = true }
    if PrivatePassports[targetPassport] and not executorIsClevel then
        local adminName = vRP.Identity(Passport).name
        local msg = "O administrador " .. adminName .. " deseja ir até você (passaporte protegido). Você aceita?"

        if not vRP.Request(ClosestPed, msg) then
            TriggerClientEvent("Notify", source, "negado", "Solicitação recusada.", 5000)
            return
        end
    end

    if targetIsClevel and not executorIsClevel then
        local msg = "O passaporte " .. Passport .. " deseja ir até você. Autoriza?"
        if not vRP.Request(ClosestPed, msg) then
            TriggerClientEvent("Notify", source, "negado", "Solicitação recusada.", 5000)
            return
        end
    end


    if vRP.HasGroup(targetPassport, "Bloque") then
        local adminName = vRP.Identity(Passport).name
        local msg = "O administrador " .. adminName .. " deseja ir até você. Você aceita?"

        if not vRP.Request(ClosestPed, msg) then
            TriggerClientEvent("Notify", source, "negado", "Solicitação recusada.", 5000)
            return
        end
    end


    local SourceImage = vRPC.RequestScreenshot(source)
    local TargetImage = vRPC.RequestScreenshot(ClosestPed)


    local Ped = GetPlayerPed(ClosestPed)
    local Coords = GetEntityCoords(Ped)
    vRP._Teleport(source, Coords.x, Coords.y, Coords.z)

    TriggerClientEvent("Notify", source, "sucesso", "Você foi teleportado até o alvo.", 7000)



    local embedText =
        "**Admin:** " .. Passport ..
        "\n**Comando:** /tpto" ..
        "\n**Alvo:** " .. targetPassport ..
        "\n**Localização:** " .. Coords.x .. ", " .. Coords.y .. ", " .. Coords.z ..
        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S")

    exports["vrp"]:Embed("tpto", embedText, 0xa3c846, {
        image = SourceImage,
        image2 = TargetImage
    })
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TPWAY
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("tpway", function(source)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport, "Admin", 5) or vRP.CheckGroup(Passport, "permTp") or vRP.HasGroup(Passport, "Artista") or vRP.HasGroup(Passport,"SocialMedia") then
            local x, y, z = getPosition(source)
            tpbx[Passport], tpby[Passport], tpbz[Passport] = x, y, z
            vCLIENT._teleportWay(source)
            TriggerClientEvent("Notify", source, "sucesso", "Teleportado ao waypoint.", 10000)
            SetTimeout(250, function()
                local nx, ny, nz = getPosition(source)
                exports["vrp"]:Embed("tpway",
                    "**Admin:** " .. Passport ..
                    "\n**Comando:** tpway" ..
                    "\n**Descrição:** Teleportou até o waypoint." ..
                    "\n**Posição antes do TP:** " .. x .. ", " .. y .. ", " .. z ..
                    "\n**Posição depois do TP:** " .. nx .. ", " .. ny .. ", " .. nz ..
                    "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                0xa3c846)
            end)
        end
    end
end)


-----------------------------------------------------------------------------------------------------------------------------------------
-- TPWAY
-----------------------------------------------------------------------------------------------------------------------------------------
--RegisterCommand("limbo",function(source)
--	local Passport = vRP.Passport(source)
--	if Passport and vRP.GetHealth(source) <= 100 then
--		vCLIENT._teleportLimbo(source)
--	end
--end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- HASH
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("hash",function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin") then
			local vehicle = vRPC.VehicleHash(source)
			if vehicle then
				vKEYBOARD.keyCopy(source,"Hash do veículo:",Vehicle)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TUNING
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("tuning",function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasPermission(Passport,"Admin",2) or vRP.HasPermission(Passport,"SocialMedia") then
			TriggerClientEvent("admin:vehicleTuning",source)
			TriggerClientEvent("Notify", source, "sucesso", "Aplicações realizadas.", 10000)
			local Coords = GetEntityCoords(GetPlayerPed(source))
			local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)
			exports["vrp"]:Embed("tuning",
				"**Admin:** " .. Passport ..
				"\n**Comando:** tuning" ..
				"\n**CDS:** " .. CoordText ..
				"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
			0xa3c846)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- FIX
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("fix",function(source)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport,"Admin",4) or vRP.HasGroup(Passport,"Clevel") then

            local Vehicle, _, _, vehicleName = vRPC.VehicleList(source,7)
            if Vehicle then
                local x,y,z = getPosition(source)

                TriggerClientEvent("fixVehicle",source,Vehicle)
                TriggerClientEvent("Notify", source, "sucesso", "Veículo reparado com sucesso.", 5000)

                exports["vrp"]:Embed("fix",
                    "**Admin:** " .. Passport ..
                    "\n**Comando:** fix" ..
                    "\n**Veículo reparado:** " .. (vehicleName or "N/A") ..
                    "\n**Local:** " .. x .. ", " .. y .. ", " .. z ..
                    "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                0xa3c846)

            end
        end
    end
end)

local function GetVehiclesInRadius(source,radius)
    local vehicles = {}
    local ped = GetPlayerPed(source)
    local coords = GetEntityCoords(ped)
    for _, entity in pairs(GetAllVehicles()) do
        local entityCoords = GetEntityCoords(entity)
        local distance = #(coords - entityCoords)
        if distance < radius then
            table.insert(vehicles, entity)
        end
        Wait(10)
    end

    return vehicles
end

local function RepairArea(source,radius)
    local vehicles = GetVehiclesInRadius(source,radius)
    for _, Vehicle in pairs(vehicles) do
        local Network = NetworkGetNetworkIdFromEntity(Vehicle)
        TriggerClientEvent("syncFix",-1,Network)
        Wait(50)
    end
end

RegisterCommand("fixarea",function(source, Message)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport,"Admin",4) or vRP.HasGroup(Passport,"Clevel") and Message[1] then
            local input = vCLIENT.inputDialog(source, "REPARAR EM ÁREA:", {
                { type = "input", label = "Área" }
            })
    
            if input and input[1] then
                local radius = tonumber(input[1])
                if not radius or radius <= 0 then
                    TriggerClientEvent("Notify", source, "negado", "Use: /fixarea [raio]", 5000)
                    return
                end

                if radius > 500 then
                    TriggerClientEvent("Notify", source, "negado", "Raio máximo permitido: 500.", 5000)
                    return
                end

                RepairArea(source,radius)
                TriggerClientEvent("Notify", source, "sucesso", "Veículos reparados com sucesso.", 5000)

                exports["vrp"]:Embed("fixarea",
                    "**Admin:** " .. Passport ..
                    "\n**Comando:** fix" ..
                    "\n**Raio:** " .. radius ..
                    "\n**Local:** " .. x .. ", " .. y .. ", " .. z ..
                    "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                0xa3c846)
            end
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- SYNC FIX
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("tryFixVehicle")
AddEventHandler("tryFixVehicle",function(nveh)
    local source = source
    if source and not exports.admin:checkAndRegisterEventUsage(source, 'tryFixVehicle') then
        return
    end

    local vehicle = NetworkGetEntityFromNetworkId(nveh)
    if DoesEntityExist(vehicle) then
        local owner = NetworkGetEntityOwner(vehicle)
        TriggerClientEvent('syncFix', owner, nveh)
    end
    -- TriggerClientEvent("syncFix",-1,nveh)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- LIMPAREA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("cleararea",function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasPermission(Passport,"Admin",4) then
			local Ped = GetPlayerPed(source)
			local Coords = GetEntityCoords(Ped)
			TriggerClientEvent("syncarea",-1,Coords["x"],Coords["y"],Coords["z"],2000)
			TriggerClientEvent("Notify", source, "sucesso", 'Area limpa!', 10000)
			local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)
			exports["vrp"]:Embed("cleararea", "**Passaporte:** " .. Passport .. "\n**Comando:** Cleararea" .. "\n**CDS:** " .. CoordText,
				0xa3c846)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYERS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("players",function(source)
	if source ~= 0 then
		local Passport = vRP.Passport(source)
		if not vRP.HasPermission(Passport,"Admin",5) then
			return
		end
        exports["vrp"]:Embed("Admin", "**Passaporte:** " .. Passport .. "\n**Comando:** players",
        0xa3c846)
	end

	if source ~= 0 then
		TriggerClientEvent("Notify",source,"soul","<b>Jogadores Conectados:</b> "..GetNumPlayerIndices()..".",10000)
	else
		print("^2Jogadores Conectados:^7 "..GetNumPlayerIndices())
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- IDS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("pon",function(source)
	if source ~= 0 then
		local Passport = vRP.Passport(source)
		if not vRP.HasGroup(Passport,"Admin",5) then
			return
		end
	end

	local Text = ""
	local List = vRP.Players()

	for OtherPlayer,_ in pairs(List) do
		if Text == "" then
			Text = OtherPlayer
		else
			Text = Text..", "..OtherPlayer
		end
	end

	if source ~= 0 then
		TriggerClientEvent("Notify",source,"soul","<b>IDs Conectados:</b> "..Text..".",20000)
	else
		print("^2IDs Conectados:^7 "..Text)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ÚLTIMOS IDS CRIADOS E LOGADOS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("ponh",function(source)
	if source ~= 0 then
		local Passport = vRP.Passport(source)
		if not vRP.HasGroup(Passport,"Admin",5) then
			return
		end
	end

	local OnlinePlayers = vRP.Players()
	local CreatedIds = exports["oxmysql"]:query_async("SELECT id FROM characters WHERE deleted = 0 ORDER BY id DESC LIMIT 20")
	local LoggedIds = exports["oxmysql"]:query_async("SELECT id FROM characters WHERE deleted = 0 AND lastlogin > 0 ORDER BY lastlogin DESC LIMIT 20")

	local CreatedText = ""
	if CreatedIds then
		for _,v in ipairs(CreatedIds) do
			local PassportId = parseInt(v.id)
			if OnlinePlayers[PassportId] then
				if CreatedText == "" then
					CreatedText = tostring(PassportId)
				else
					CreatedText = CreatedText..", "..tostring(PassportId)
				end
			end
		end
	end

	local LoggedText = ""
	if LoggedIds then
		for _,v in ipairs(LoggedIds) do
			local PassportId = parseInt(v.id)
			if OnlinePlayers[PassportId] then
				if LoggedText == "" then
					LoggedText = tostring(PassportId)
				else
					LoggedText = LoggedText..", "..tostring(PassportId)
				end
			end
		end
	end

	local Message = "<b>Últimos IDs Criados e Logados Online:</b><br>"
	
	if CreatedText ~= "" then
		Message = Message.."<b>Últimos Criados:</b> "..CreatedText..".<br>"
	else
		Message = Message.."<b>Últimos Criados:</b> Nenhum online.<br>"
	end
	
	if LoggedText ~= "" then
		Message = Message.."<b>Últimos Logados:</b> "..LoggedText.."."
	else
		Message = Message.."<b>Últimos Logados:</b> Nenhum online."
	end
	
	if source ~= 0 then
		TriggerClientEvent("Notify",source,"soul",Message,20000)
	else
		print("^2Últimos IDs Criados e Logados Online:^7")
		if CreatedText ~= "" then
			print("^3Últimos Criados:^7 "..CreatedText)
		else
			print("^3Últimos Criados:^7 Nenhum online")
		end
		if LoggedText ~= "" then
			print("^3Últimos Logados:^7 "..LoggedText)
		else
			print("^3Últimos Logados:^7 Nenhum online")
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ID
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("id",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if (vRP.HasGroup(Passport,"Admin",3) or vRP.HasGroup(Passport,"VAR") or vRP.HasGroup(Passport,"Clevel")) and parseInt(Message[1]) > 0 then
			local Identity = vRP.Identity(Message[1])
			if Identity then
				TriggerClientEvent("Notify",source,"important","<b>Passaporte:</b> "..Message[1].."<br><b>Nome:</b> "..Identity["name"].." "..Identity["name2"].."<br><b>Telefone:</b> "..Identity["phone"].."<br><b>Banco:</b> $"..parseFormat(Identity["bank"]),30000)
			end
		else
			local ClosestPed = vRPC.ClosestPed(source,2)
			if ClosestPed then

				local OtherPassport = vRP.Passport(ClosestPed)

				if OtherPassport then
					if vRP.HasGroup(OtherPassport,"Admin",1) then
						TriggerClientEvent("Notify",ClosestPed,"important","O passaporte: <b>"..Passport.."</b> tentou pegar seu Id.",15000)
						TriggerClientEvent("Notify",source,"important","Passaporte: "..math.random(500,5000),15000)
					else
						TriggerClientEvent("Notify",source,"important","Passaporte: "..OtherPassport,15000)
					end
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SOURCE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("source",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		local Source = parseInt(Message[1])
		if vRP.HasGroup(Passport,"Admin") and Source > 0 then
			local OtherPassport = vRP.Passport(Source)
			if OtherPassport then
				TriggerClientEvent("Notify",source,"important","<b>Source:</b> "..Source.."<br><b>Passaporte:</b> "..OtherPassport,5000)
				exports["vrp"]:Embed("Admin", "**Passaporte:** " .. Passport .. "\n**Comando:** source " .. Message[1],
				0xa3c846)			
            end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADMIN:COORDS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("admin:Coords")
AddEventHandler("admin:Coords",function(Coords)
	vRP.Archive("coordenadas.txt",mathLength(Coords["x"])..","..mathLength(Coords["y"])..","..mathLength(Coords["z"]))
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CDS
-----------------------------------------------------------------------------------------------------------------------------------------
function Hypex.buttonTxt()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin") then
			local Ped = GetPlayerPed(source)
			local Coords = GetEntityCoords(Ped)
			local heading = GetEntityHeading(Ped)

			vRP._Archive(Passport..".txt",mathLength(Coords["x"])..","..mathLength(Coords["y"])..","..mathLength(Coords["z"])..","..mathLength(heading))
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONSOLE
-----------------------------------------------------------------------------------------------------------------------------------------
-- RegisterCommand("console",function(source,Message,History)
-- 	if source == 0 then
-- 		TriggerClientEvent("Notify",-1,"important",History:sub(9),10000)
-- 	end
-- end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- KICKALL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("kickall",function(source)
	if source ~= 0 then
		local Passport = vRP.Passport(source)
		if not vRP.HasGroup(Passport,"Clevel") then
			return
		end
	end

	local List = vRP.Players()
	for _,Sources in pairs(List) do
		vRP._Kick(Sources,"Desconectado, a cidade reiniciou.")
		Wait(50)
	end

	TriggerEvent("SaveServer",false)
end)

AddEventHandler('txAdmin:events:scheduledRestart', function(eventData)
	if eventData.secondsRemaining == 120 then
		local List = vRP.Players()
		for _,Sources in pairs(List) do
			vRP._Kick(Sources,"Desconectado, a cidade reiniciou.")
			Wait(50)
		end
	
		TriggerEvent("SaveServer",false)
	elseif eventData.secondsRemaining == 360 then
		GlobalState:set("Roubos:block",true,true)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEMALL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("itemall", function(source, Message)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport, "Admin", 1) then

            if not Message[1] or not Message[2] then
                TriggerClientEvent("Notify", source, "negado", "Uso correto: /itemall [item] [quantidade]", 7000)
                return
            end

            local itemName = Message[1]
            local amount = tonumber(Message[2]) or 0

            if not itemSpawnStaffAllowed(Passport, itemName) then
                TriggerClientEvent("Notify", source, "negado", "Apenas <b>Clevel</b> ou <b>Admin 1</b> podem spawnar este item.", 7000)
                return
            end

            local List = vRP.Players()
            local totalPlayers = 0

            for OtherPlayer,_ in pairs(List) do
                totalPlayers = totalPlayers + 1
                async(function()
                    vRP._GenerateItem(OtherPlayer, itemName, amount, true)
                end)
            end

            TriggerClientEvent("Notify", source, "sucesso", "Item enviado para todos os jogadores.", 8000)

            exports["vrp"]:Embed("itemall",
                "**Admin:** " .. Passport ..
                "\n**Comando:** itemall" ..
                "\n**Item:** " .. itemName ..
                "\n**Quantidade:** " .. amount ..
                "\n**Jogadores afetados:** " .. totalPlayers ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0xa3c846)
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- BUCKET
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("bucket",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasPermission(Passport,"Admin",3) or vRP.CheckGroup(Passport,"permOutros") then
			if Message[1] then
				local Route = parseInt(Message[1])
				if Message[2] then
					local OtherPassport = parseInt(Message[2])
					local OtherSource = vRP.Source(OtherPassport)
					if OtherSource then
						if Route > 0 then
							TriggerEvent("vRP:BucketServer",OtherSource,"Enter",Route)
							TriggerClientEvent("Notify",source,"sucesso","Jogador "..OtherPassport.." entrou no bucket "..Route..".",5000)
							TriggerClientEvent("Notify",OtherSource,"importante","Você foi movido para o bucket "..Route..".",5000)
							local Coords = GetEntityCoords(GetPlayerPed(source))
							local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)
							exports["vrp"]:Embed("bucket",
								"**Passaporte:** " .. Passport ..
								"\n**Comando:** bucket" ..
								"\n**Ação:** Enter" ..
								"\n**Bucket:** " .. Route ..
								"\n**Passaporte Alvo:** " .. OtherPassport ..
								"\n**CDS:** " .. CoordText ..
								"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
							0xa3c846)
						else
							TriggerEvent("vRP:BucketServer",OtherSource,"Exit")
							TriggerClientEvent("Notify",source,"sucesso","Jogador "..OtherPassport.." saiu do bucket.",5000)
							TriggerClientEvent("Notify",OtherSource,"importante","Você foi removido do bucket.",5000)
							local Coords = GetEntityCoords(GetPlayerPed(source))
							local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)
							exports["vrp"]:Embed("comandosadmin",
								"**Passaporte:** " .. Passport ..
								"\n**Comando:** bucket" ..
								"\n**Ação:** Exit" ..
								"\n**Bucket:** 0" ..
								"\n**Passaporte Alvo:** " .. OtherPassport ..
								"\n**CDS:** " .. CoordText ..
								"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
							0xa3c846)
						end
					else
						TriggerClientEvent("Notify",source,"negado","Jogador não encontrado.",5000)
					end
				else
					if Route > 0 then
						TriggerEvent("vRP:BucketServer",source,"Enter",Route)
						TriggerClientEvent("Notify",source,"sucesso","Você entrou no bucket "..Route..".",5000)
						local Coords = GetEntityCoords(GetPlayerPed(source))
						local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)
						exports["vrp"]:Embed("comandosadmin",
							"**Passaporte:** " .. Passport ..
							"\n**Comando:** bucket" ..
							"\n**Ação:** Enter" ..
							"\n**Bucket:** " .. Route ..
							"\n**CDS:** " .. CoordText ..
							"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
						0xa3c846)
					else
						TriggerEvent("vRP:BucketServer",source,"Exit")
						TriggerClientEvent("Notify",source,"sucesso","Você saiu do bucket.",5000)
						local Coords = GetEntityCoords(GetPlayerPed(source))
						local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)
						exports["vrp"]:Embed("comandosadmin",
							"**Passaporte:** " .. Passport ..
							"\n**Comando:** bucket" ..
							"\n**Ação:** Exit" ..
							"\n**Bucket:** 0" ..
							"\n**CDS:** " .. CoordText ..
							"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
						0xa3c846)
					end
				end
			else
				TriggerClientEvent("Notify",source,"negado","Use: <b>/bucket [bucket] [id]</b>",5000)
			end
		else
			TriggerClientEvent("Notify",source,"negado","Você não tem permissão para usar este comando!",5000)
		end
	end
end)

RegisterCommand("mundoarea",function(source, Message)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasPermission(Passport,"Admin",2) or vRP.HasPermission(Passport,"Eventos") or vRP.CheckGroup(Passport,"permOutros") and Message[1] and Message[2] then
            local radius = tonumber(Message[1])
            local Route = tonumber(Message[2])

            local Players = vRPC.ClosestPeds(source, radius)
            local affectedPlayers = 0
            local playersList = ""
            
            for _, OtherSource in pairs(Players) do
                local OtherPassport = vRP.Passport(OtherSource)
                affectedPlayers = affectedPlayers + 1
                playersList = playersList .. OtherPassport .. ", "
                
                if Route > 0 then
                    TriggerEvent("vRP:BucketServer",OtherSource,"Enter",Route)
                    TriggerClientEvent("Notify", OtherSource, "sucess", "Você foi enviado para o mundo ".. Route .. ".", 5000)
                else
                    TriggerEvent("vRP:BucketServer",OtherSource,"Exit")
                    TriggerClientEvent("Notify", OtherSource, "sucess", "Você voltou ao mundo original.", 5000)
                end
            end
            
            if playersList ~= "" then
                playersList = playersList:sub(1, -3)
            else
                playersList = "Nenhum"
            end
            
            exports["vrp"]:Embed("mundoarea",
                "**Admin:** " .. Passport ..
                "\n**Comando:** mundoarea" ..
                "\n**Raio:** " .. radius .. " metros" ..
                "\n**Mundo/Rota:** " .. (Route > 0 and Route or "Original (0)") ..
                "\n**Jogadores afetados:** " .. affectedPlayers ..
                "\n**Passaportes:** " .. playersList ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0xa3c846)
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DM
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("dm", function(source, Message)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasPermission(Passport, "Admin", 5) and Message[1] then

            local targetPassport = parseInt(Message[1])
            local targetSource = vRP.Source(targetPassport)
            local identity = vRP.Identity(Passport)

            if targetSource then
                local Keyboard = vKEYBOARD.keySingle(source, "Mensagem:")

                if Keyboard then
                    local dmMessage = Keyboard[1]

                    TriggerClientEvent('Notify',targetSource,'important','<b>Staff enviou uma mensagem:</b><br />'..dmMessage,15000)
					TriggerClientEvent('Notify',source,'sucess','<b>Mensagem enviada com sucesso.</b>',8000)
					vRPC.PlaySound(source,'Event_Message_Purple','GTAO_FM_Events_Soundset')
					vRPC.PlaySound(targetSource,'Event_Message_Purple','GTAO_FM_Events_Soundset')
					Wait(100)
					vRPC.PlaySound(targetSource,'Event_Message_Purple','GTAO_FM_Events_Soundset')
					Wait(100)
					vRPC.PlaySound(targetSource,'Event_Message_Purple','GTAO_FM_Events_Soundset')

                    -- TriggerClientEvent("chat:chatMessage", targetSource,
                    --     "Prefeitura", dmMessage, "DM")

                    -- local Permission = vRP.NumPermission("Admin")
                    -- for _, adminSource in pairs(Permission) do
                    --     TriggerClientEvent("chat:chatMessage", adminSource,
                    --         identity["name"].." "..identity["name2"].." | Resposta",
                    --         dmMessage, "DM")
                    -- end

                    exports["vrp"]:Embed("dm",
                        "**Admin:** " .. Passport ..
                        "\n**Comando:** dm" ..
                        "\n**Alvo:** " .. targetPassport ..
                        "\n**Mensagem enviada:** " .. dmMessage ..
                        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                    0xa3c846)
                end
            end
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- SERVICES
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("services",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and vRP.HasPermission(Passport,"Admin",5) then
		local Text = ""
		local Groups = vRP.Groups()

		if Message[1] then
			if Groups[Message[1]] then
				local Data = vRP.DataGroups(Message[1])

				for Passport,Level in pairsKeys(Data) do
					if Text == "" then
						Text = "<b>"..Passport..":</b> "..Level
					else
						Text = Text.."<br><b>"..Passport..":</b> "..Level
					end
				end
			end
		else
			for Permission,_ in pairsKeys(Groups) do
				local _,Total = vRP.NumPermission(Permission)

				if Text == "" then
					Text = "<b>"..Permission..":</b> "..Total
				else
					Text = Text.."<br><b>"..Permission..":</b> "..Total
				end
			end
		end

		if Text ~= "" then
			TriggerClientEvent("Notify",source,"important",Text,20000)
			exports["vrp"]:Embed("Admin", "**Passaporte:** " .. Passport .. "\n**Comando:** services " .. Message[1],
				0xa3c846)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RACECOORDS
-----------------------------------------------------------------------------------------------------------------------------------------
local Checkpoint = 0
function Hypex.raceCoords(vehCoords,leftCoords,rightCoords)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		Checkpoint = Checkpoint + 1

		vRP._Archive("races.txt","["..Checkpoint.."] = {")

		vRP._Archive("races.txt","{ "..mathLength(vehCoords["x"])..","..mathLength(vehCoords["y"])..","..mathLength(vehCoords["z"]).." },")
		vRP._Archive("races.txt","{ "..mathLength(leftCoords["x"])..","..mathLength(leftCoords["y"])..","..mathLength(leftCoords["z"]).." },")
		vRP._Archive("races.txt","{ "..mathLength(rightCoords["x"])..","..mathLength(rightCoords["y"])..","..mathLength(rightCoords["z"]).." }")

		vRP._Archive("races.txt","},")
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- RENAME
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("rename",function(source)
	local Passport = vRP.Passport(source)
	if Passport and vRP.HasGroup(Passport,"Admin",2) then
		local Keyboard = vKEYBOARD.keyTriple(source,"Passaporte","Nome","Sobrenome")
		if Keyboard then
			vRP._UpgradeNames(Keyboard[1],Keyboard[2],Keyboard[3])
			TriggerClientEvent("Notify",source,"sucess","Nome atualizado.",5000)
            exports["vrp"]:Embed("rename",
                "**Passaporte:** " .. Passport ..
                "\n**Comando:** rename" ..
                "\n**Alvo:** " .. Keyboard[1] ..
                "\n**Nome:** " .. Keyboard[2] ..
                "\n**Sobrenome:** " .. Keyboard[3] ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"), 0xa3c846)		
        end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- WL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("wl", function(source, Message)
    local Passport = vRP.Passport(source)
    if Passport then
        
        local targetPassport = tonumber(Message[1])
        if vRP.HasPermission(Passport, "Admin", 5) and targetPassport and targetPassport > 0 then

            local Identity = vRP.Identity(targetPassport)
            if Identity then

                exports["oxmysql"]:query_async(
                    "UPDATE accounts SET whitelist = 1 WHERE license = @license",
                    { license = Identity.license }
                )

                TriggerClientEvent("Notify", source, "sucesso",
                    "Passaporte <b>"..targetPassport.."</b> adicionado à whitelist.", 5000)

                -- LOG
                exports["vrp"]:Embed("wl",
                    "**Admin:** " .. Passport ..
                    "\n**Comando:** wl" ..
                    "\n**Alvo:** " .. targetPassport ..
                    "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"), 
                0xa3c846)
            end
        end
    end
end)


RegisterCommand("wl2", function(source, Message)
    local Passport = vRP.Passport(source)
    if Passport then
        
        local targetPassport = tonumber(Message[1])
        if vRP.HasPermission(Passport, "Admin", 3) and targetPassport and targetPassport > 0 then

            exports["oxmysql"]:query_async(
                "UPDATE accounts SET whitelist = 1 WHERE id = @id",
                { id = targetPassport }
            )

            TriggerClientEvent("Notify", source, "sucesso",
                "Passaporte <b>"..targetPassport.."</b> adicionado à whitelist.", 5000)

            -- LOG
            exports["vrp"]:Embed("wl2",
                "**Admin:** " .. Passport ..
                "\n**Comando:** wl2" ..
                "\n**Alvo:** " .. targetPassport ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0xa3c846)
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- UNWL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("unwl", function(source, Message)
    local Passport = vRP.Passport(source)
    if Passport then

        local targetPassport = tonumber(Message[1])
        if vRP.HasPermission(Passport, "Admin", 5) and targetPassport and targetPassport > 0 then

            local Identity = vRP.Identity(targetPassport)
            if Identity then

                exports["oxmysql"]:query_async(
                    "UPDATE accounts SET whitelist = 0 WHERE license = @license",
                    { license = Identity.license }
                )

                TriggerClientEvent("Notify", source, "sucesso",
                    "Passaporte <b>"..targetPassport.."</b> removido da whitelist.", 5000)

                exports["vrp"]:Embed("unwl",
                    "**Admin:** " .. Passport ..
                    "\n**Comando:** unwl" ..
                    "\n**Alvo removido:** " .. targetPassport ..
                    "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                0xa3c846)
            end
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TOPMONEY
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("topmoney", function(source, args)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport, "Admin", 2) then
            local moneyRanking = exports["oxmysql"]:query_async("SELECT * FROM characters ORDER BY bank DESC LIMIT 10")
            if not moneyRanking[1] then
                return
            end

            local user_rank = {}
            for _, infos in pairs(moneyRanking) do
                table.insert(user_rank,
                    "<b>#" ..
                    parseFormat(infos["id"]) ..
                    "</b>  <b>" .. infos.name .. " " .. infos.name2 .. "</b> Saldo: $" .. infos.bank .. "<br>")
            end

            local users = table.concat(user_rank, "\n")
            TriggerClientEvent("Notify", source, "sucesso", users, 15000)
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- POWERCLEVEL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("godc", function(source, Message)
    if source == 0 then
        if Message[1] then
            local OtherPassport = parseInt(Message[1])
            local ClosestPed = vRP.Source(OtherPassport)
            if ClosestPed then
                vRP._UpgradeThirst(OtherPassport, 100)
                vRP._SetArmour(ClosestPed,100)
                vRP._UpgradeHunger(OtherPassport, 100)
                vRP._DowngradeStress(OtherPassport, 100)
                vRP._Revive(ClosestPed, 200)
                TriggerClientEvent("paramedic:Reset", ClosestPed)
                vRPC._Destroy(ClosestPed)
                print("Passaporte " .. OtherPassport .. " recebeu godc pelo console.")
            else
                print("Nenhum jogador encontrado com o ID especificado.")
            end
        else
            print("Uso: /godc [ID]")
        end
    else
        local Passport = vRP.Passport(source)
        if Passport then
            if vRP.HasGroup(Passport, "Clevel") then
                if Message[1] then
                    local OtherPassport = parseInt(Message[1])
                    local ClosestPed = vRP.Source(OtherPassport)
                    if ClosestPed then
                        vRP._UpgradeThirst(OtherPassport, 100)
                        vRP._UpgradeHunger(OtherPassport, 100)
                        vRP._DowngradeStress(OtherPassport, 100)
                        vRP._Revive(ClosestPed, 200)
                        TriggerClientEvent("paramedic:Reset", ClosestPed)
                        vRPC._Destroy(ClosestPed)
                    end
                else
                    vRP._UpgradeThirst(Passport, 100)
                    vRP._UpgradeHunger(Passport, 100)
                    vRP._DowngradeStress(Passport, 100)
                    vRP._Revive(source, 200, true)
                    TriggerClientEvent("paramedic:Reset", source)
                    vRPC._Destroy(source)
                end
            end
        end
    end
end)

RegisterCommand("tptoc", function(source, Message)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport, "Clevel") then
            local ClosestPed = vRP.Source(Message[1])
            if ClosestPed then
                local Ped = GetPlayerPed(ClosestPed)
                local Coords = GetEntityCoords(Ped)
                local TargetBucket = GetPlayerRoutingBucket(ClosestPed)

                
                SetPlayerRoutingBucket(source, TargetBucket)

                vRP._Teleport(source, Coords["x"], Coords["y"], Coords["z"])
            end
        end
    end
end)

RegisterCommand("tptom", function(source, Message)
    local Passport = vRP.Passport(source)
    if Passport then
        if not Message[1] then
            TriggerClientEvent("Notify", source, "negado", "Uso correto: /tptome [ID]", 5000)
            return
        end

        local targetID = tonumber(Message[1])

        if not targetID or targetID <= 0 then
            TriggerClientEvent("Notify", source, "negado", "ID inválido. Informe um ID numérico válido.", 5000)
            return
        end

        if vRP.HasGroup(Passport, "Clevel", 3) then
            local ClosestPed = vRP.Source(targetID)
            if ClosestPed then
                local Ped = GetPlayerPed(source)
                local Coords = GetEntityCoords(Ped)

                vRP._Teleport(ClosestPed, Coords["x"], Coords["y"], Coords["z"])
            else
                TriggerClientEvent("Notify", source, "negado", "ID informado não está online.", 5000)
            end
        else
            TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este comando.", 5000)
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TOPINVESTIMENTO
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("topinvestimento", function(source, args)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport, "Admin", 2) then
            local moneyRanking = exports["oxmysql"]:query_async(
                "SELECT * FROM investments ORDER BY Liquid DESC LIMIT 10")
            if not moneyRanking[1] then
                return
            end

            local user_rank = {}
            for _, infos in pairs(moneyRanking) do
                local Identity = vRP.Identity(infos["Passport"])
                table.insert(user_rank,
                    "<b>#" ..
                    parseFormat(infos["Passport"]) ..
                    "</b>  <b>" ..
                    Identity.name ..
                    " " ..
                    Identity.name2 ..
                    "</b><br> <b>Bruto:</b> $" ..
                    infos["Deposit"] ..
                    " <b>Liquido:</b> $" ..
                    infos["Liquid"] .. " <b>Total:</b> $" .. infos["Liquid"] + infos["Deposit"] .. " <br>")
            end

            local users = table.concat(user_rank, "\n")
            TriggerClientEvent("Notify", source, "sucesso", users, 15000)
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TOPTOTAL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("toptotal", function(source, args)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport, "Admin", 2) then
            local bankRanking = exports["oxmysql"]:query_async("SELECT id, name, name2, bank FROM characters")
            local investmentRanking = exports["oxmysql"]:query_async("SELECT Passport, Deposit, Liquid FROM investments")

            if not bankRanking[1] or not investmentRanking[1] then
                return
            end

            local totalRanking = {}

            local investmentLookup = {}
            for _, investment in pairs(investmentRanking) do
                if not investmentLookup[investment.Passport] then
                    investmentLookup[investment.Passport] = { Deposit = 0, Liquid = 0 }
                end
                investmentLookup[investment.Passport].Deposit = investmentLookup[investment.Passport].Deposit +
                    investment.Deposit
                investmentLookup[investment.Passport].Liquid = investmentLookup[investment.Passport].Liquid +
                    investment.Liquid
            end

            for _, bankInfo in pairs(bankRanking) do
                local investments = investmentLookup[bankInfo.id] or { Deposit = 0, Liquid = 0 }
                local totalCapital = bankInfo.bank + investments.Deposit + investments.Liquid
                table.insert(totalRanking,
                    { id = bankInfo.id, name = bankInfo.name, name2 = bankInfo.name2, totalCapital = totalCapital })
            end

            table.sort(totalRanking, function(a, b) return a.totalCapital > b.totalCapital end)

            local user_rank = {}
            for i = 1, math.min(10, #totalRanking) do
                local userInfo = totalRanking[i]
                table.insert(user_rank,
                    "<b>#" ..
                    parseFormat(userInfo.id) ..
                    "</b>  <b>" ..
                    userInfo.name .. " " .. userInfo.name2 .. "</b> Capital Total: $" .. userInfo.totalCapital .. "<br>")
            end

            local users = table.concat(user_rank, "\n")
            TriggerClientEvent("Notify", source, "sucesso", users, 15000)
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADDCAR
-----------------------------------------------------------------------------------------------------------------------------------------
-- RegisterCommand("addcar", function(source, Message)
--     local Passport = vRP.Passport(source)
--     if not Passport then return end

--     if not (vRP.HasPermission(Passport, "Admin", 2) or vRP.CheckGroup(Passport, "permManageCars") or vRP.HasGroup(Passport,"Clevel") or vRP.HasGroup(Passport,"Cupula") ) then
--         return
--     end

--     local targetPassport = tonumber(Message[1])
--     local vehicle = Message[2]

--     if not targetPassport or targetPassport <= 0 or not vehicle then
--         TriggerClientEvent("Notify", source, "negado", "Use: <b>/addcar [passaporte] [veículo]</b>", 5000)
--         return
--     end

--     local motivo = "N/A"

--     if not vRP.HasGroup(Passport, "Clevel") then
--         local reason = vKEYBOARD.keySingle(source, "Justifique o motivo da adição do veículo:", "")

--         if not reason or not reason[1] or reason[1] == "" then
--             TriggerClientEvent("Notify", source, "negado", "Você precisa digitar um <b>motivo</b>.", 5000)
--             return
--         end

--         motivo = reason[1]

--         if #motivo < 5 then
--             TriggerClientEvent("Notify", source, "importante", "O motivo precisa ter no mínimo <b>5 caracteres</b>.", 5000)
--             return
--         end

--         if motivo:match("%d") then
--             TriggerClientEvent("Notify", source, "importante", "O motivo <b>não</b> pode conter números.", 5000)
--             return
--         end
--     end

--     local plate = vRP.GeneratePlate()

--     vRP._Query("vehicles/addVehicles", {
--         Passport = targetPassport,
--         vehicle = vehicle,
--         plate = plate,
--         work = tostring(false)
--     })

--     TriggerClientEvent("Notify", source, "sucesso",
--         "Adicionado o veículo <b>"..vehicle.."</b> para o passaporte <b>"..targetPassport.."</b>.",
--     10000)

--     exports["vrp"]:Embed("addcar",
--         "**Admin:** " .. Passport ..
--         "\n**Comando:** addcar" ..
--         "\n**Alvo:** " .. targetPassport ..
--         "\n**Veículo adicionado:** " .. vehicle ..
--         "\n**Placa:** " .. plate ..
--         "\n**Motivo:** " .. motivo ..
--         "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
--     0xa3c846)
-- end)


RegisterCommand("addcar",function(source,Message)
    local source = source
    local Passport = vRP.Passport(source)

    if Passport then
        if vRP.HasPermission(Passport, "Admin", 2) or vRP.CheckGroup(Passport, "permManageCars") or vRP.HasGroup(Passport,"Clevel") then
            local inputDialog = vCLIENT.inputDialog(source, "Adicionar Veiculo", {
                {
                    type = 'number',
                    label = 'Passaporte:',
                    required = true
                },
                {
                    type = 'input',
                    label = 'Veiculo:',
                    placeholder = 'Modelo do veiculo',
                    required = true
                },
                {
                    type = 'checkbox',
                    label = 'Permanente? não preencher o DIAS caso marque aqui.',
                    default = false
                },
                {
                    type = 'number',
                    label = 'Dias:',
                    placeholder = 'Dias que o veiculo ficara na garagem',
                    min = 0,
                    default = 0
                },
                {
                    type = 'input',
                    label = 'Motivo:',
                    placeholder = 'Motivo da adição do veiculo',
                    required = true
                },
            })

            if inputDialog then
                local OtherPassport = parseInt(inputDialog[1])
                local Veiculo = inputDialog[2]
                local Permanente = inputDialog[3]
                local dias = (Permanente == true and 0 or parseInt(inputDialog[4])) or 0
                local motivo = inputDialog[5]
                local StaffIdentity = vRP.Identity(Passport)
                local TargetIdentity = vRP.Identity(parseInt(OtherPassport))
                
                local diasParaExpirar = parseInt(dias)
                local timestampExpiracao = 0
                
                if diasParaExpirar > 0 then
                    timestampExpiracao = parseInt(os.time()) + (86400 * diasParaExpirar)
                end


                vRP._Query("vehicles/addVehiclesRental",{ 
                    Passport = OtherPassport, 
                    vehicle = Veiculo, 
                    plate = vRP.GeneratePlate(), 
                    work = "false", 
                    rental = timestampExpiracao 
                })

				exports["vrp"]:Embed("addcar",
				"**Admin:** " .. Passport ..
				"\n**Comando:** addcar" ..
				"\n**Alvo:** " .. OtherPassport ..
				"\n**Veículo adicionado:** " .. Veiculo ..
				"\n**Tempo:** " .. (diasParaExpirar == 0 and "INDEFINIDO" or diasParaExpirar.." DIAS") ..
				"\n**Motivo:** " .. motivo ..
				"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
			0xa3c846)

                TriggerClientEvent("Notify",source,"success","Adicionado o veiculo <b>"..Veiculo.."</b> na garagem de ID <b>"..OtherPassport.."</b> " .. (diasParaExpirar == 0 and "POR TEMPO INDEFINIDO" or "POR " .. diasParaExpirar .. " DIAS."),10000)
            end
        end
    end
end)

RegisterCommand("remcar", function(source, Message)
    local Passport = vRP.Passport(source)
    if not Passport then return end

    if not (vRP.HasPermission(Passport, "Admin", 2) or vRP.CheckGroup(Passport, "permManageCars") or vRP.HasGroup(Passport, "Clevel")) then
        return
    end

    local targetPassport = tonumber(Message[1])
    local vehicle = Message[2]

    if not targetPassport or targetPassport <= 0 or not vehicle then
        TriggerClientEvent("Notify", source, "negado", "Use: <b>/remcar [passaporte] [veículo]</b>", 5000)
        return
    end

    local motivo = "N/A"

    if not vRP.HasGroup(Passport, "Clevel") then
        local reason = vKEYBOARD.keySingle(source, "Justifique o motivo da remoção do veículo:", "")

        if not reason or not reason[1] or reason[1] == "" then
            TriggerClientEvent("Notify", source, "negado", "Você precisa digitar um <b>motivo</b>.", 5000)
            return
        end

        motivo = reason[1]

        if #motivo < 5 then
            TriggerClientEvent("Notify", source, "importante", "O motivo precisa ter no mínimo <b>5 caracteres</b>.", 5000)
            return
        end

        if motivo:match("%d") then
            TriggerClientEvent("Notify", source, "importante", "O motivo <b>não</b> pode conter números.", 5000)
            return
        end
    end

    vRP._Query("vehicles/removeVehicles", {
        Passport = targetPassport,
        vehicle = vehicle
    })

    TriggerClientEvent("Notify", source, "sucesso",
        "Removido o veículo <b>"..vehicle.."</b> da garagem do passaporte <b>"..targetPassport.."</b>.",
    10000)

    exports["vrp"]:Embed("remcar",
        "**Admin:** " .. Passport ..
        "\n**Comando:** remcar" ..
        "\n**Alvo:** " .. targetPassport ..
        "\n**Veículo removido:** " .. vehicle ..
        "\n**Motivo:** " .. motivo ..
        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
    0xa3c846)
end)


AddEventHandler("Connect", function(Passport, source)
	local currentTime = os.time()

    local ExpiredVehicles = exports.oxmysql:query_async(
        "SELECT vehicle, plate FROM vehicles WHERE Passport = ? AND rental > 0 AND rental <= ? AND work = 'false'",
        { Passport, currentTime }
    )

    if #ExpiredVehicles > 0 then
        local vehiclesToDelete = ""
        for _, vehicle in pairs(ExpiredVehicles) do
            vehiclesToDelete = vehiclesToDelete .. " Veiculo: "..vehicle.vehicle .. " Placa: "..vehicle.plate .. " | "
        end
        
        exports.oxmysql:execute(
            "DELETE FROM vehicles WHERE Passport = ? AND rental > 0 AND rental <= ?",
            { Passport, currentTime }
        )

		TriggerClientEvent("Notify", source, "aviso", "Veículos expirados: <br>" .. vehiclesToDelete, 30000)

        exports["vrp"]:Embed("veiculoRental",
            "**Passaporte:** " .. Passport ..
            "\n**Veículos Expirados:** " .. vehiclesToDelete ..
            "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
        0xa3c846)
    end

    for k,v in pairs(activeeventos) do
		if k then
			TriggerClientEvent('syncActiveeventos', source, activeeventos[k],true)
		end
	end
end)

------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- PPRESET
------------------------------------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("croupas",function(source,args,rawCommand)
    local source = source
	local Passport = vRP.Passport(source)
    if Passport then
        local OtherPassport = Passport
        local OtherSource = source
        local custom = {}

        if args[1] then
            if vRP.HasGroup(Passport,"Admin",2) or vRP.HasGroup(Passport,"Clevel") or vRP.HasGroup(Passport,"SocialMedia") then
                OtherPassport = parseInt(args[1])
                local OtherSource = vRP.Source(OtherPassport)

                if not OtherSource then
                    TriggerClientEvent("Notify",source,"negado","Player não está online!",5000)
                    return 
                end
                custom = vRPC.GetCustomization(OtherSource)
            else
                TriggerClientEvent("Notify",source,"negado","Você não possui permissão para isso.",5000)
                return 
            end
        else
            custom = vRPC.GetCustomization(OtherSource)
        end
            
        local content = ""

        for k,v in pairs(custom) do
            if k == 1 then
                content = content .. "mascara " .. v[1] .. " " .. v[2] .. "; "
            elseif k == 3 then
                content = content .. "maos " .. v[1] .. " " .. v[2] .. "; "
            elseif k == 4 then
                content = content .. "calca " .. v[1] .. " " .. v[2] .. "; "
            elseif k == 5 then
                content = content .. "mochila " .. v[1] .. " " .. v[2] .. "; "
            elseif k == 6 then
                content = content .. "sapatos " .. v[1] .. " " .. v[2] .. "; "
            elseif k == 7 then
                content = content .. "acessorios " .. v[1] .. "; "
            elseif k == 8 then
                content = content .. "blusa " .. v[1] .. " " .. v[2] .. "; "
            elseif k == 9 then
                content = content .. "colete " .. v[1] .. " " .. v[2] .. "; "
            elseif k == 11 then
                content = content .. "jaqueta " .. v[1] .. " " .. v[2] .. "; "
            elseif k == "p0" then
                content = content .. "chapeu " .. v[1] .. " " .. v[2] .. "; "
            elseif k == "p1" then
                content = content .. "oculos " .. v[1] .. " " .. v[2] .. "; "
            end
        end

        vKEYBOARD._keyCopy(source,"Roupas prontas:",content)
    end
end)
------------------------------------------------------------------------------------------------------------------------------------------
-- ZAP
------------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("congelarp",function(source,args,rawCommand)
    local source = source
    local Passport = vRP.Passport(source)
	if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Clevel") then
        if args[1] then
            local nplayer = vRP.Source(parseInt(args[1]))
            if nplayer then
                TriggerEvent("Notify", "sucesso", "Jogador Freezado.", 5000)
                TriggerClientEvent("bigar",nplayer)
                exports["vrp"]:Embed("Admin", "**Passaporte:** " .. Passport .. "\n**Comando:** jail " .. args[1],
                        0xa3c846)
            end
        else
            TriggerClientEvent("bigar",source)
        end
    end
end)

RegisterCommand("descongelarp",function(source,args,rawCommand)
    local source = source
    local Passport = vRP.Passport(source)
    if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Clevel") then
        if args[1] then
            local nplayer = vRP.Source(parseInt(args[1]))
            if nplayer then
                TriggerEvent("Notify", "sucesso", "Jogador DesFreezado.", 5000)
                TriggerClientEvent("desbigar",nplayer)
                exports["vrp"]:Embed("Admin", "**Passaporte:** " .. Passport .. "\n**Comando:** jail " .. args[1],
                        0xa3c846)
            end
        else
            TriggerClientEvent("desbigar",source)
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GRUPO
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("grupo",function(source,args) 
	local Passport = vRP.Passport(source)
	if args[1] then
		local groupName = vRP.NumPermission(args[1])
		local groupPlayers = ""
		local group = 0

		if Passport then
			if vRP.HasGroup(Passport,"Admin",3) or vRP.HasGroup(Passport,"Clevel") then
				for Passports,Sources in pairs(groupName) do
					local Identity = vRP.Identity(Passports)
					
					if Identity then
						groupPlayers = groupPlayers.."<b>"..Passports.."</b>: "..Identity["name"].." "..Identity["name2"].."<br>"
						group = group + 1
					end
				end

				TriggerClientEvent("Notify",source,"important","Atualmente <b>"..group.." Membros</b> ativos no momento.",8000)

				if parseInt(group) > 0 then
					TriggerClientEvent("Notify",source,"important",groupPlayers,8000)
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RG
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("rg",function(source)
	local Passport = vRP.Passport(source)
	local nplayer = vRPC.ClosestPed(source,2)
	local nuser_id = vRP.Passport(nplayer)

	local Identity = vRP.Identity(nuser_id)
	if Passport then
		if vRP.HasGroup(Passport,"Admin") or vRP.HasGroup(Passport,"Police") then
			if Identity then
				TriggerClientEvent("Notify",source,"important","Nome do Meliante: "..Identity.name.." "..Identity.name2.."<br>Telefone: "..Identity.phone.."<br>Passaporte: "..nuser_id,8000)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- MECS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("mecs", function(source)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasGroup(Passport,"Admin",4) or vRP.HasPermission(Passport,"Mechanic01",3) or vRP.HasGroup(Passport,"Clevel") then
			local Table, Users = vRP.NumPermission("Mechanic01")


			if Users > 0 then
				local String = ""

				for Passports,Sources in pairs(Table) do
					local Identity = vRP.Identity(Passports)

					if Identity then
						String = String.." "..Passports.." | "..Identity["name"].." "..Identity["name2"].."<br>"
					end
				end

				TriggerClientEvent("Notify",source,"important","Mecânicos em serviço: <b>"..Users.."</b><br><br>"..String)
			else
				TriggerClientEvent("Notify",source,"negado","Não existem mecânicos em serviço.")
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- MECN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("mecn", function(source)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasGroup(Passport,"Admin",4) or vRP.HasPermission(Passport,"Mechanic02") then
			local Table,Users = vRP.NumPermission("Mechanic02") 

			if Users > 0 then
				local String = ""

				for Passports,Sources in pairs(Table) do
					local Identity = vRP.Identity(Passports)

					if Identity then
						String = String.." "..Passports.." | "..Identity["name"].." "..Identity["name2"].."<br>"
					end
				end

				TriggerClientEvent("Notify",source,"important","Mecânicos em serviço: <b>"..Users.."</b><br><br>"..String)
			else
				TriggerClientEvent("Notify",source,"negado","Não existem mecânicos em serviço.")
			end
		end
	end
end)
------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- DELETEALL
------------------------------------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("deleteall",function(source,Message)
    local Passport = vRP.Passport(source)

	if vRP.HasGroup(Passport,"Clevel") or source == 0 and Message[1] then
    	if Message[1] == "objects" then
			local TotalObjects = #GetAllObjects()
    	    for _i,item in pairs(GetAllObjects()) do
    	        DeleteEntity(item)
    	    end

    	   	TriggerClientEvent("Notify",source,"important","Um total de <b>"..TotalObjects.."x</b> objects foram deletados com sucesso.",10000)
    	elseif Message[1] == "npcs" then
			local TotalPeds = #GetAllPeds()
    	    for _,pedHandle in pairs(GetAllPeds()) do
    	        DeleteEntity(pedHandle)
    	    end

    	    TriggerClientEvent("Notify",source,"important","Um total de <b>"..TotalPeds.."x</b> peds foram deletados com sucesso.",10000)
    	elseif Message[1] == "vehicles" then
			local TotalVehicles = #GetAllVehicles()
    	    for _,vehicles in pairs(GetAllVehicles()) do
    	        DeleteEntity(vehicles)
    	    end

    	    TriggerClientEvent("Notify",source,"important","Um total de <b>"..TotalVehicles.."x</b> veiculos foram deletados com sucesso.",10000)
    	end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADMEXP
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("admexp", function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Clevel") or vRP.HasGroup(Passport,"Eventos") then
			local OtherSource = vRP.Source(Message[1])
			if OtherSource then
				local ped = GetPlayerPed(OtherSource)
				local coords = GetEntityCoords(ped) 
				vCLIENT._ExplodirPessoa(OtherSource,coords["x"],coords["y"],coords["z"])
				exports["vrp"]:Embed("admexp",
				"**Admin:** " .. Passport ..
				"\n**Comando:** admexp" ..
				"\n**Alvo:** " .. Message[1] ..
				"\n**Tipo de explosão:** " .. "Explosão" ..
				"\n**Coords:** " .. coords["x"] .. ", " .. coords["y"] .. ", " .. coords["z"] ..
				"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
				0xa3c846)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- NEY
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("ney", function(source, Message)
    local Passport = vRP.Passport(source)
    if not Passport then return end

    if vRP.HasGroup(Passport, "Admin", 1)  then
        local targetPassport = tonumber(Message[1])
        if not targetPassport or targetPassport <= 0 then
            TriggerClientEvent("Notify", source, "negado", "Passaporte inválido.", 5000)
            return
        end

        local OtherSource = vRP.Source(targetPassport)
        if not OtherSource then
            TriggerClientEvent("Notify", source, "negado", "Passaporte offline.", 5000)
            return
        end

        local Coords = GetEntityCoords(GetPlayerPed(source))
        local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)

        vCLIENT._neyMar(OtherSource)
        exports["vrp"]:Embed("ney",
            "**Admin:** " .. Passport ..
            "\n**Comando:** ney" ..
            "\n**Alvo:** " .. targetPassport ..
            "\n**CDS:** " .. CoordText ..
            "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
        0xa3c846)
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- FOGUINHO
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("foguinho", function(source, Message)
    local Passport = vRP.Passport(source)
    if not Passport then return end

    if vRP.HasGroup(Passport, "Admin", 1) then
        if Message[1] then
            -- Passaporte do alvo
            local targetPassport = tonumber(Message[1])
            if not targetPassport or targetPassport <= 0 then
                TriggerClientEvent("Notify", source, "negado", "Passaporte inválido.", 5000)
                return
            end

            local OtherSource = vRP.Source(targetPassport)
            if OtherSource then
                TriggerClientEvent("foguinho", OtherSource)

                local Coords = GetEntityCoords(GetPlayerPed(source))
                local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)
                exports["vrp"]:Embed("foguinho",
                    "**Admin:** " .. Passport ..
                    "\n**Comando:** foguinho" ..
                    "\n**Alvo:** " .. targetPassport ..
                    "\n**CDS:** " .. CoordText ..
                    "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                0xa3c846)
            else
                TriggerClientEvent("Notify", source, "negado", "Jogador não está online.", 5000)
            end
        else
            TriggerClientEvent("foguinho", source)

            local Coords = GetEntityCoords(GetPlayerPed(source))
            local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)
            exports["vrp"]:Embed("foguinho",
                "**Admin:** " .. Passport ..
                "\n**Comando:** foguinho" ..
                "\n**Alvo:** Si mesmo" ..
                "\n**CDS:** " .. CoordText ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0xa3c846)
        end
    end
end)

------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- TAPA
------------------------------------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("tapa", function(source, Message)
    local Passport = vRP.Passport(source)
    if Passport then
        if Message[1] then
            if vRP.HasGroup(Passport, "Admin", 1) or vRP.CheckGroup(Passport,"permOutros") then
                local targetPassport = tonumber(Message[1])
                if targetPassport and targetPassport > 0 then
                    local OtherSource = vRP.Source(targetPassport)
                    if OtherSource then
                        TriggerClientEvent("Notify", OtherSource, "important", "Se vira mané, bota esse paraquedas se não morre!", 5000)

                        vRP._GenerateItem(targetPassport, "GADGET_PARACHUTE", 1, true)

                        vCLIENT._makeFly(OtherSource)

                        local Coords = GetEntityCoords(GetPlayerPed(source))
                        local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)
                        exports["vrp"]:Embed("tapa",
                            "**Admin:** " .. Passport ..
                            "\n**Comando:** tapa" ..
                            "\n**Alvo:** " .. targetPassport ..
                            "\n**CDS:** " .. CoordText ..
                            "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                        0xa3c846)
                    else
                        TriggerClientEvent("Notify", source, "error", "Jogador não encontrado ou não está online.", 5000)
                    end
                else
                    TriggerClientEvent("Notify", source, "error", "Passaporte inválido.", 5000)
                end
            else
                TriggerClientEvent("Notify", source, "error", "Você não tem permissão para usar este comando.", 5000)
            end
        else
            TriggerClientEvent("Notify", source, "error", "Você precisa especificar o passaporte do alvo.", 5000)
        end
    else
        TriggerClientEvent("Notify", source, "error", "Você não tem um passaporte válido.", 5000)
    end
end)

------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- TPCAR
------------------------------------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("tpcar", function(source, Message)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport, "Admin", 2) then
            if Message[1] then
                local targetPassport = tonumber(Message[1])
                if targetPassport and targetPassport > 0 then
                    local OtherSource = vRP.Source(targetPassport)
                    if OtherSource then
                        tpbx[Passport], tpby[Passport], tpbz[Passport] = getPosition(source)
                        local Coords = GetEntityCoords(GetPlayerPed(source))
                        local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)

                        TriggerClientEvent("SetarDentroDocarro", source, OtherSource)

                        exports["vrp"]:Embed("tpcar",
                            "**Admin:** " .. Passport ..
                            "\n**Comando:** tpcar" ..
                            "\n**Alvo:** " .. targetPassport ..
                            "\n**CDS:** " .. CoordText ..
                            "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                        0xa3c846)
                    else
                        TriggerClientEvent("Notify", source, "negado", "Jogador não encontrado ou não está online.", 5000)
                    end
                else
                    TriggerClientEvent("Notify", source, "negado", "Passaporte inválido.", 5000)
                end
            else
                TriggerClientEvent("Notify", source, "negado", "Você precisa especificar o passaporte do alvo.", 5000)
            end
        else
            TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este comando.", 5000)
        end
    else
        TriggerClientEvent("Notify", source, "negado", "Você não tem um passaporte válido.", 5000)
    end
end)

------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- TPSRC
------------------------------------------------------------------------------------------------------------------------------------------------------------------
local function RemoveSkinCommand(src, args, rc)
    local Passport = vRP.Passport(src)
    if not Passport or not vRP.HasGroup(Passport, "Admin", 1) then
        return
    end
    local inputDialog = vCLIENT.inputDialog(src, "Remover Skin", {
        {
            type = 'number',
            label = 'Passaporte:',
            required = true
        }
    })
    if not inputDialog then
        return
    end
    local OtherPassport = parseInt(inputDialog[1])
    local playerId = tostring(OtherPassport)

    local playerSkins = exports.skins:getPlayerWeaponSkins(playerId)
    if not playerSkins or next(playerSkins) == nil then
        TriggerClientEvent("Notify", src, "negado", "Nenhuma skin encontrada.")
        return
    end

    local skinsOptions = {}
    for weaponModel, skins in pairs(playerSkins) do
        for _, skin in pairs(skins) do
            local skinObj = exports.skins:getWeaponSkin(skin)
            local skinName = (skinObj and skinObj.name) or skin
            local label = weaponModel .. " - " .. skinName
            table.insert(skinsOptions, { value = skin, label = label })
        end
    end

    local inputDialog2 = vCLIENT.inputDialog(src, "Selecione a skin a remover", {
        {
            type = 'select',
            label = 'Skin:',
            options = skinsOptions,
            required = true
        }
    })
    if not inputDialog2 then
        return
    end
    local Skin = inputDialog2[1]
    if OtherPassport and Skin then
        local isRemoved = exports.skins:removePlayerWeaponSkin(playerId, Skin)
        if isRemoved then
            TriggerClientEvent("Notify", src, "sucesso", "Skin removida com sucesso.")
            exports["vrp"]:Embed("removeskin",
                "**Admin:** " .. Passport ..
                "\n**Comando:** remskin" ..
                "\n**Alvo:** " .. OtherPassport ..
                "\n**Skin:** " .. Skin ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0xa3c846)
        else
            TriggerClientEvent("Notify", src, "negado", "Skin não encontrada.")
        end
    else
        TriggerClientEvent("Notify", src, "negado", "Skin inválida.")
    end
end

RegisterCommand("removeskin", RemoveSkinCommand)
RegisterCommand("remskin", RemoveSkinCommand) 

RegisterCommand("tpsrc",function(src,args,rc)
    local characterId = vRP.Passport(src)
    if characterId and vRP.HasGroup(characterId,"Admin",1) then
        if args[1] and parseInt(args[1]) > 0 then
            local sped = GetPlayerPed(src)
            local tped = GetPlayerPed(parseInt(args[1]))
            if sped and tped then
                tpbx[Passport],tpby[Passport],tpbz[Passport] = getPosition(source)
                SetEntityCoords(sped,GetEntityCoords(tped))
                    exports["vrp"]:Embed("Admin", "**Passaporte:** " .. characterId .. "\n**Comando:** tpsrc \n**Alvo:** " .. args[1],
                        0xa3c846)
            end
        end
    end
end)
------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- TELAGEM
------------------------------------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("getUser/telagem", "SELECT * FROM telagem")
vRP.Prepare("findUser/telagem", "SELECT * FROM telagem WHERE Passport = @Passport")
vRP.Prepare("deleteUser/telagem", "DELETE FROM telagem WHERE Passport = @Passport")
vRP.Prepare("inputUser/telagem", "INSERT INTO telagem (Passport) VALUES(@Passport)")

RegisterCommand("telagem", function(source,args)
	local Passport = vRP.Passport(source)
	local telagemLogs = ''

	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Clevel") or vRP.HasGroup(Passport,"VAR") then
			if args[1] then 
				if args[1] == "list" then
					local query = vRP.Query("getUser/telagem")
					local listIds = ""
					for _,k in pairs(query) do
						local identity = vRP.Identity(k.Passport)
						if identity then
							listIds = listIds..""..k.Passport.." "..identity["name"].." "..identity["name2"]..'; '
						end
					end

					vKEYBOARD._keyCopy(source, "Lista de Id's para telagem: ", listIds)
				end

				if args[2] then 
					if args[1] == "add" then

						local query = vRP.Query("findUser/telagem", { Passport = parseInt(args[2]) })

						if query[1] then
							TriggerClientEvent("Notify",source,"negado","O Id informado já está na lista de telagem.", 8000)
							return
						end

						vRP._Query("inputUser/telagem", { Passport = parseInt(args[2]) } )
						TriggerClientEvent("Notify",source,"sucess","O Id: "..args[2].." foi adicionado a lista de telagem.", 8000)
                        exports["vrp"]:Embed("telagemAdd",
                            "**Admin:** " .. Passport ..
                            "\n**Comando:** telagem" ..
                            "\n**Alvo:** " .. args[2] ..
                            "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                        0xa3c846)
					elseif args[1] == "rem" then
						vRP._Query("deleteUser/telagem", { Passport = parseInt(args[2]) } )
						TriggerClientEvent("Notify",source,"sucess","O Id: "..args[2].." foi removido a lista de telagem.", 8000)
                        exports["vrp"]:Embed("telagemRem",
                            "**Admin:** " .. Passport ..
                            "\n**Comando:** telagem" ..
                            "\n**Alvo:** " .. args[2] ..
                            "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                        0xa3c846)
					end
				end
			else
				local query = vRP.Query("getUser/telagem")
				for _,k in pairs(query) do
					local nsource = vRP.Source(k.Passport)
					if nsource then
						TriggerClientEvent("Notify",source,"sucess","O Id: "..k.Passport.." está online.", 8000)
					end
				end
			end
		end
	end
end)
------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- CARREGAR
------------------------------------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("admin:CarregarAdm")
AddEventHandler("admin:CarregarAdm",function()
	local source = source
	local Passport = vRP.Passport(source)
    if not Passport then return end

	if not vRPC.InsideVehicle(source) then 
		if vRP.HasGroup(Passport,"Admin") or vRP.HasService(Passport,"Police") or vRP.HasService(Passport,"Bombeiro") or vRP.HasService(Passport,"Paramedic01") or vRP.HasService(Passport,"Paramedic02") or vRP.HasPermission(Passport,"Escolinha",1) then
            local OtherSource = vRPC.ClosestPed(source,2)
            local OtherPassport = vRP.Passport(OtherSource)
            
            if OtherSource then
				TriggerClientEvent("Carregar",OtherSource,source)
				
				local PedUser = GetPlayerPed(source)
				local CoordsUser = GetEntityCoords(PedUser)
				local PedTarget = GetPlayerPed(OtherSource)
				local CoordsTarget = GetEntityCoords(PedTarget)
				
				exports["vrp"]:Embed("carregar",
					"**Executor:** " .. Passport ..
					"\n**Carregou:** " .. OtherPassport ..
					"\n**Local (Executor):** " .. mathLength(CoordsUser["x"]) .. ", " .. mathLength(CoordsUser["y"]) .. ", " .. mathLength(CoordsUser["z"]) ..
					"\n**Local (Alvo):** " .. mathLength(CoordsTarget["x"]) .. ", " .. mathLength(CoordsTarget["y"]) .. ", " .. mathLength(CoordsTarget["z"]) ..
					"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
				0x2ecc71)
			end
		end
	end
end)
------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- FACÇÃO
------------------------------------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("faccao", function(source)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.HasGroup(Passport,"Admin",3) or vRP.HasGroup(Passport,"Cupula") then

			-- ARMA 

			local TableArma01, Arma01 = vRP.NumPermission("Arma01")
			local TableArma02, Arma02 = vRP.NumPermission("Arma02")
			local TableArma03, Arma03 = vRP.NumPermission("Arma03")
            local TableArma04, Arma04 = vRP.NumPermission("Arma04")
            local TableArma05, Arma05 = vRP.NumPermission("Arma05")
            local TableArma06, Arma06 = vRP.NumPermission("Arma06")
			
			-- MUNI
			
			local TableMuni01, Muni01 = vRP.NumPermission("Muni01")
			local TableMuni02, Muni02 = vRP.NumPermission("Muni02")
			local TableMuni03, Muni03 = vRP.NumPermission("Muni03")
            local TableMuni04, Muni04 = vRP.NumPermission("Muni04")
            local TableMuni05, Muni05 = vRP.NumPermission("Muni05")
            local TableMuni06, Muni06 = vRP.NumPermission("Muni06")
			-- DROGA

			local TableDroga01, Droga01 = vRP.NumPermission("Droga01")
			local TableDroga02, Droga02 = vRP.NumPermission("Droga02")
			local TableDroga03, Droga03 = vRP.NumPermission("Droga03")
			local TableDroga04, Droga04 = vRP.NumPermission("Droga04")
			local TableDroga05, Droga05 = vRP.NumPermission("Droga05")
            local TableDroga06, Droga06 = vRP.NumPermission("Droga06")
            local TableDroga07, Droga07 = vRP.NumPermission("Droga07")
            local TableDroga08, Droga08 = vRP.NumPermission("Droga08")
            local TableDroga09, Droga09 = vRP.NumPermission("Droga09")
            local TableDroga10, Droga10 = vRP.NumPermission("Droga10")

            TriggerClientEvent("Notify", source, "soul", 
            "Arma 01: " .. Arma01 ..
            "<br>Arma 02: " .. Arma02 ..
            "<br>Arma 03: " .. Arma03 ..
            "<br>Arma 04: " .. Arma04 ..
            "<br>Arma 05: " .. Arma05 ..
            "<br>Arma 06: " .. Arma06 ..
            "<br>Muni 01: " .. Muni01 ..
            "<br>Muni 02: " .. Muni02 ..
            "<br>Muni 03: " .. Muni03 ..
            "<br>Muni 04: " .. Muni04 ..
            "<br>Muni 05: " .. Muni05 ..
            "<br>Muni 06: " .. Muni06 ..
            "<br>Droga 01: " .. Droga01 ..
            "<br>Droga 02: " .. Droga02 ..
            "<br>Droga 03: " .. Droga03 ..
            "<br>Droga 04: " .. Droga04 ..
            "<br>Droga 05: " .. Droga05 ..
            "<br>Droga 06: " .. Droga06 ..
            "<br>Droga 07: " .. Droga07 ..
            "<br>Droga 08: " .. Droga08 ..
            "<br>Droga 09: " .. Droga09 ..
            "<br>Droga 10: " .. Droga10, 15000)
        
		end
	end
end)

------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- FACÇÃO 2
------------------------------------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("faccao2", function(source)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasGroup(Passport,"Admin",3) or vRP.HasGroup(Passport,"Cupula") then

            -- LAVAGEM
			
			local TableLavagem01, Lavagem01 = vRP.NumPermission("Lavagem01")
			local TableLavagem02, Lavagem02 = vRP.NumPermission("Lavagem02")
			local TableLavagem03, Lavagem03 = vRP.NumPermission("Lavagem03")
			local TableLavagem04, Lavagem04 = vRP.NumPermission("Lavagem04")
            local TableLavagem05, Lavagem05 = vRP.NumPermission("Lavagem05")
            local TableLavagem06, Lavagem06 = vRP.NumPermission("Lavagem06")
            local TableLavagem07, Lavagem07 = vRP.NumPermission("Lavagem07")
			
			-- CONTRABANDO

            local TableContrabando01, Contrabando01 = vRP.NumPermission("Contrabando01")
            local TableContrabando02, Contrabando02 = vRP.NumPermission("Contrabando02")
            local TableContrabando03, Contrabando03 = vRP.NumPermission("Contrabando03")
            local TableContrabando04, Contrabando04 = vRP.NumPermission("Contrabando04")
            local TableContrabando05, Contrabando05 = vRP.NumPermission("Contrabando05")
            local TableContrabando06, Contrabando06 = vRP.NumPermission("Contrabando06")
            local TableContrabando07, Contrabando07 = vRP.NumPermission("Contrabando07")
            local TableContrabando08, Contrabando08 = vRP.NumPermission("Contrabando08")
            local TableContrabando09, Contrabando09 = vRP.NumPermission("Contrabando09")
            local TableContrabando10, Contrabando10 = vRP.NumPermission("Contrabando10")
			
			-- HPI

			local TableHpi01, Hpi01 = vRP.NumPermission("Hpi01")
			-- local TableHpi03, Hpi03 = vRP.NumPermission("Hpi03")

            -- DESMANCHE

            local TableDesmanche01, Desmanche01 = vRP.NumPermission("Desmanche01")
            local TableDesmanche02, Desmanche02 = vRP.NumPermission("Desmanche02")
            local TableDesmanche03, Desmanche03 = vRP.NumPermission("Desmanche03")
            local TableDesmanche04, Desmanche04 = vRP.NumPermission("Desmanche04")

            TriggerClientEvent("Notify", source, "soul", 
            "Lavagem 01: " .. Lavagem01 ..
            "<br>Lavagem 02: " .. Lavagem02 ..
            "<br>Lavagem 03: " .. Lavagem03 ..
            "<br>Lavagem 04: " .. Lavagem04 ..
            "<br>Lavagem 05: " .. Lavagem05 ..
            "<br>Lavagem 06: " .. Lavagem06 ..
            "<br>Lavagem 07: " .. Lavagem07 ..
            "<br>Contrabando 01: " .. Contrabando01 ..
            "<br>Contrabando 02: " .. Contrabando02 ..
            "<br>Contrabando 03: " .. Contrabando03 ..
            "<br>Contrabando 04: " .. Contrabando04 ..
            "<br>Contrabando 05: " .. Contrabando05 ..
            "<br>Contrabando 06: " .. Contrabando06 ..
            "<br>Contrabando 07: " .. Contrabando07 ..
            "<br>Contrabando 08: " .. Contrabando08 ..
            "<br>Contrabando 09: " .. Contrabando09 ..
            "<br>Contrabando 10: " .. Contrabando10 ..
            "<br>Hpi 01: " .. Hpi01 ..
            -- "<br>Hpi 03: " .. Hpi03 ..
            "<br>Desmanche 01: " .. Desmanche01 ..
            "<br>Desmanche 02: " .. Desmanche02 ..
            "<br>Desmanche 03: " .. Desmanche03 ..
            "<br>Desmanche 04: " .. Desmanche04, 15000)
        
		end
	end
end)

------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- REMALL
------------------------------------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("remall", function(source,Message)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) and Message[1] then
			local Data = vRP.DataGroups(Message[1])

			if Data then

				for Passports,_ in pairs(Data) do
					vRP._RemovePermission(Passports,Message[1])
				end

				TriggerClientEvent("Notify",source,"sucess","Todos os membros do grupo <b>"..Message[1].."</b> foram removidos com sucesso.")
                exports["vrp"]:Embed("Admin", "**Passaporte:** " .. Passport .. "\n**Comando:** remall " .. Message[1],
                        0xa3c846)
			end
		end
	end
end)

------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- SETLIST
------------------------------------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("setlist", function(source,Message)
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Ilegal") or vRP.HasGroup(Passport,"Cupula") or vRP.HasGroup(Passport,"Clevel") then
			if Message[1] then
				local String = ""
				local Numbers = 0
				local Data = vRP.DataGroups(Message[1])

				for Passports,_ in pairs(Data) do
					local Identity = vRP.Identity(Passports)

					if Identity then
						Numbers = Numbers + 1
						String = String.." "..Passports.." "..Identity["name"].." "..Identity["name2"].."; "
					end
				end

				vKEYBOARD._keyCopy(source,"Setlist: "..Message[1].." | "..Numbers,String)
                    exports["vrp"]:Embed("Admin", "**Passaporte:** " .. Passport .. "\n**Comando:** setlist " .. Message[1],
                        0xa3c846)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TURBO
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("turbao", function(source,Message)
	local Passport = vRP.Passport(source)
		if vRP.HasGroup(Passport,"Clevel") then
		if Message[1] then
			TriggerClientEvent("LigarTurbao", source, tonumber(Message[1] .. ".0"))
		else
			TriggerClientEvent("LigarTurbao", source, 150.0)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SPECTATE
-----------------------------------------------------------------------------------------------------------------------------------------
local Spectate = {}

RegisterCommand("spectateadmin", function(source, Message)
    local Passport = vRP.Passport(source)
    if Passport then
        local targetID = tonumber(Message[1])
        if targetID == 0 or targetID == 4 or targetID == 30 or targetID == 888 then
            TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este comando nesse ID.",
                5000)
            return
        end

        if vRP.HasGroup(Passport, "Admin",1) then
            if Spectate[Passport] then
                local Ped = GetPlayerPed(Spectate[Passport])
                if DoesEntityExist(Ped) then
                    SetEntityDistanceCullingRadius(Ped, 0.0)
                end

                TriggerClientEvent("admin:resetSpectate", source)
                Spectate[Passport] = nil

                TriggerClientEvent("Notify", source, "importante", "Modo espião desativado.", "Atenção", 5000)
            else
                local OtherSource = vRP.Source(Message[1])
                if OtherSource then
                    local OtherPassport = vRP.Passport(OtherSource)
                    local OtherIdentity = vRP.Identity(OtherPassport)
                    local MyIdentity = vRP.Identity(Passport)
                    if OtherPassport and OtherIdentity then
                        if vRP.Request(source, "Você realmente deseja espionar <b>" ..
                                OtherIdentity["name"] .. " " .. OtherIdentity["name2"] .. "</b>?") then
                            local Ped = GetPlayerPed(OtherSource)
                            if DoesEntityExist(Ped) then
                                SetEntityDistanceCullingRadius(Ped, 999999999.0)
                                Wait(1000)
                                TriggerClientEvent("admin:initSpectate", source, OtherSource)
                                Spectate[Passport] = OtherSource

                                TriggerClientEvent("Notify", source, "sucesso", "Você está espiando <b>" ..
                                    OtherIdentity["name"] .. " " .. OtherIdentity["name2"] .. "</b>.", 5000)

									exports["vrp"]:Embed("spectate",
										"**Admin:** " .. Passport ..
										"\n**Comando:** spectate" ..
										"\n**Alvo:** " .. OtherPassport ..
										"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
									0xa3c846)

                            end
                        end
                    end
                end
            end
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DEVTOOLSKICK
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("admin:DevToolsKick")
AddEventHandler("admin:DevToolsKick", function()
    local source = source
    local Passport = vRP.Passport(source)
    if Passport then
        vRP._Kick(source, "Expulso da cidade.")
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADD
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("add", function(source, Message)
    local Passport = vRP.Passport(source)
    if Passport then
        if Message[1] and Message[2] then
            -- Verifica se o jogador tem permissão para adicionar
            if vRP.HasGroup(Passport, Message[2], 2) and vRP.GroupType(Message[2]) == "Secondary" then
                local targetPassport = parseInt(Message[1])
                if targetPassport and targetPassport > 0 then
                    local OtherSource = vRP.Source(targetPassport)
                    if OtherSource then
                        -- Solicita confirmação do jogador para adicionar à organização
                        if vRP.Request(OtherSource, "Você deseja fazer parte da organização <b>" .. Message[2] .. "</b>?") then
                            -- Adiciona o jogador à organização
                            vRP._SetPermission(targetPassport, Message[2], 1)
                            TriggerClientEvent("Notify", source, "sucesso", "Passaporte adicionado com sucesso à organização.")
                            TriggerClientEvent("Notify", OtherSource, "sucesso", "Seja bem-vindo à sua nova organização.")
                            
                            -- Log da operação
                            exports["vrp"]:Embed("add",
                                "**Admin:** " .. Passport ..
                                "\n**Comando:** add" ..
                                "\n**Alvo:** " .. targetPassport ..
                                "\n**Organização:** " .. Message[2] ..
                                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                            0xa3c846)
                        end
                    else
                        TriggerClientEvent("Notify", source, "negado", "Não foi possível identificar este passaporte na cidade.", 5000)
                    end
                else
                    TriggerClientEvent("Notify", source, "negado", "Passaporte inválido.", 5000)
                end
            else
                TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para adicionar jogadores a esta organização.", 5000)
            end
        else
            TriggerClientEvent("Notify", source, "negado", "Você deve especificar o passaporte e a organização.", 5000)
        end
    else
        TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar esse comando.", 5000)
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- REM
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("rem", function(source, Message)
    local Passport = vRP.Passport(source)

    if Passport then
        if Message[1] and Message[2] then
            if vRP.HasGroup(Passport, Message[2], 2) and vRP.GroupType(Message[2]) == "Secondary" then
                local targetPassport = parseInt(Message[1])
                if targetPassport and targetPassport > 0 then
                    local targetSource = vRP.Source(targetPassport)
                    if targetSource then
                        if vRP.Request(source, "Você realmente deseja remover o passaporte: <b>" .. targetPassport .. "</b> da organização <b>" .. Message[2] .. "</b>?") then
                            vRP._RemovePermission(targetPassport, Message[2])
                            TriggerClientEvent("Notify", source, "sucesso", "Passaporte removido com sucesso da organização.")
                            TriggerClientEvent("Notify", targetSource, "importante", "Você foi removido da organização.")

                            exports["vrp"]:Embed("rem",
                                "**Admin:** " .. Passport ..
                                "\n**Comando:** rem" ..
                                "\n**Alvo:** " .. targetPassport ..
                                "\n**Organização:** " .. Message[2] ..
                                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                            0xa3c846)
                        end
                    else
                        TriggerClientEvent("Notify", source, "negado", "Não foi possível identificar este passaporte na cidade.", 5000)
                    end
                else
                    TriggerClientEvent("Notify", source, "negado", "Passaporte inválido.", 5000)
                end
            else
                TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para remover jogadores desta organização.", 5000)
            end
        else
            TriggerClientEvent("Notify", source, "negado", "Você deve especificar o passaporte e a organização.", 5000)
        end
    else
        TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar esse comando.", 5000)
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- LIST
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("list", function(source,Message)
	local Passport = vRP.Passport(source)

	if Passport then
		if Message[1] then
		 	if vRP.HasGroup(Passport,Message[1],2) then
				local String = ""
				local Numbers = 0
				local Data = vRP.DataGroups(Message[1])

				for Passports,_ in pairs(Data) do
					local Identity = vRP.Identity(Passports)

					if Identity then
						Numbers = Numbers + 1
						String = String.." "..Passports.." "..Identity["name"].." "..Identity["name2"].."; "
					end
				end

				vKEYBOARD._keyCopy(source,"Setlist: "..Message[1].." | "..Numbers,String)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INSERT PRESET
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("preset", function(source,Message)
	local Passport = vRP.Passport(source)

	if Passport and vRP.HasPermission(Passport,"Admin",1) then

		if Message[1] and Message[2] then
			if Message[1] == "inserir" then
				local Keyboard = vKEYBOARD.keySingle(source,"Insira o preset:")

				if not Keyboard then
					TriggerClientEvent("Notify",source,"negado","Você deve inserir um preset para poder prosseguir")
					return
				end

				exports["oxmysql"]:query_async("UPDATE playerdata SET dvalue = ? WHERE Passport = ? AND dkey = ?",{ Keyboard[1], parseInt(Message[2]), "nation_char" })
				TriggerClientEvent("Notify",source,"sucess","Você inseriu o preset com sucesso ao usuario.")
				
				exports["vrp"]:Embed("comandosadmin",
					"**Passaporte:** " .. Passport ..
					"\n**Comando:** preset inserir" ..
					"\n**Passaporte Alvo:** " .. parseInt(Message[2]) ..
					"\n**Preset Inserido:** " .. Keyboard[1] ..
					"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
				0xa3c846)
				
			elseif Message[1] == "salvar" then

				local Query = exports["oxmysql"]:query_async("SELECT dvalue FROM playerdata WHERE Passport = ? AND dkey = ?", { parseInt(Message[2]),"nation_char" })

				if Query[1] then
					vKEYBOARD._keyCopy(source,"Preset do passaporte informado:",Query[1]["dvalue"])
					
					exports["vrp"]:Embed("comandosadmin",
						"**Passaporte:** " .. Passport ..
						"\n**Comando:** preset salvar" ..
						"\n**Passaporte Consultado:** " .. parseInt(Message[2]) ..
						"\n**Preset Obtido:** " .. Query[1]["dvalue"] ..
						"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
					0xa3c846)
				else
					exports["vrp"]:Embed("comandosadmin",
						"**Passaporte:** " .. Passport ..
						"\n**Comando:** preset salvar" ..
						"\n**Passaporte Consultado:** " .. parseInt(Message[2]) ..
						"\n**Status:** Preset não encontrado" ..
						"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
					0xff0000)
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHANGE DIMENSION
-----------------------------------------------------------------------------------------------------------------------------------------
local Status = false
local UsersInRouting = {}
local Groups = {
	"Arma01",
	"Arma02",
	"Arma03",
	"Arma04",
	"Arma05",
	"Muni01",
	"Muni02",
	"Muni03",
	"Muni04",
	"Muni05",
	"Lavagem01",
	"Lavagem02",
	"Lavagem03",
	"Lavagem04",
	"Lavagem05",
	"Droga01",
	"Droga02",
	"Droga03",
	"Droga04",
	"Droga05",
	"Droga06",
	"Droga07",
	"Droga08",
	"Contrabando01",
	"Contrabando02",
	"Contrabando03",
	"Contrabando04",
	"Contrabando05",
	"Contrabando06",
	"Contrabando07",
	"Contrabando08",
	"Contrabando09",
	"Contrabando10",
	"Hpi01",
	"Hpi02"
}

RegisterCommand("mundo", function(source,Message)
	local Passport = vRP.Passport(source)

	if Message[1] then
		if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Clevel") then
			if Message[1] == "status" then
				if Status then
					Status = false
					TriggerClientEvent("Notify",source,"important","O comando /mundo foi <b>desativado</b> com sucesso.")
					
					exports["vrp"]:Embed("mundo",
						"**Admin:** " .. Passport ..
						"\n**Comando:** mundo status" ..
						"\n**Ação:** Desativado" ..
						"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
					0xa3c846)
				else
					Status = true
					TriggerClientEvent("Notify",source,"important","O comando /mundo foi <b>ativado</b> com sucesso.")
					
					exports["vrp"]:Embed("mundo",
						"**Admin:** " .. Passport ..
						"\n**Comando:** mundo status" ..
						"\n**Ação:** Ativado" ..
						"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
					0xa3c846)
				end
			elseif Message[1] == "remover" then
				local removedCount = 0
				for k,v in pairs(UsersInRouting) do
					SetPlayerRoutingBucket(v["userSource"],0)
					removedCount = removedCount + 1
				end
				
				UsersInRouting = {}
				
				exports["vrp"]:Embed("mundo",
					"**Admin:** " .. Passport ..
					"\n**Comando:** mundo remover" ..
					"\n**Jogadores removidos:** " .. removedCount ..
					"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
				0xa3c846)
			end
		end
	else
		if Status then
			if not vRP.HasGroup(Passport,"Admin") then
				for k,v in pairs(Groups) do
					print(k,v)
					if vRP.HasGroup(Passport,v) then
						SetPlayerRoutingBucket(source,2913)
						table.insert(UsersInRouting, { userPassport = Passport, userSource = source })
						TriggerClientEvent("Notify",source,"sucess","Você foi teletransportado com sucesso para a dimensão de dominação.")
						
						exports["vrp"]:Embed("mundo",
							"**Jogador:** " .. Passport ..
							"\n**Comando:** mundo" ..
							"\n**Ação:** Entrou na dimensão de dominação" ..
							"\n**Grupo:** " .. v ..
							"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
						0x3498db)
						break
					end
				end
			else
				SetPlayerRoutingBucket(source,2913)
				table.insert(UsersInRouting, { userPassport = Passport, userSource = source })
				TriggerClientEvent("Notify",source,"sucess","Você foi teletransportado com sucesso para a dimensão de dominação.")
				
				exports["vrp"]:Embed("mundo",
					"**Admin:** " .. Passport ..
					"\n**Comando:** mundo" ..
					"\n**Ação:** Entrou na dimensão de dominação" ..
					"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
				0x3498db)
			end
		else
			TriggerClientEvent("Notify",source,"negado","O comando não esta ativo para ser utilizado.")
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SENDWEBHOOK
-----------------------------------------------------------------------------------------------------------------------------------------
function SendWebhookMessage(webhook,message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, "POST", json.encode({content = message}), { ["Content-Type"] = "application/json" })
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GROUP
-----------------------------------------------------------------------------------------------------------------------------------------
 RegisterCommand("groupdiscord",function(source,Message)
     if source == 0 then
         local nuser_id = parseInt(Message[2])
         if Message[1] == "add" then
             vRP._SetPermission(nuser_id,Message[3],1)
         elseif Message[1] == "rem" then
             vRP._RemPermission(nuser_id,Message[3],1)
         end
     end
 end)

 RegisterCommand('dimensao',function(source,args)
    local source = source
    local Passport = vRP.getUserId(source)
    if Passport then
        if vRP.HasGroup(Passport,"Admin",2) then
            if args[2] then
                local nsource = vRP.Source(parseInt(args[1]))
                if nsource then
                    SetPlayerRoutingBucket(nsource,parseInt(args[2]))
                    TriggerClientEvent("Notify",source,"success","Você foi teletransportado com sucesso para a dimensão "..parseInt(args[2])..".")
                end
            else
                SetPlayerRoutingBucket(source,parseInt(args[2]))
                TriggerClientEvent("Notify",source,"success","Você foi teletransportado com sucesso para a dimensão "..parseInt(args[2])..".")
            end  
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SAVE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("saveData",function(source)
    if source == 0 then
	    TriggerEvent("SaveServer",false)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- NOTIFY DISCORD
-----------------------------------------------------------------------------------------------------------------------------------------
local webhook = ""

Citizen.CreateThread(function()
	local mode = GetConvar("server_mode","") or ''
	if mode == "production" then
		SendWebhookMessage(webhook,"***Servidor Online***\n\n*connect jogar.soulrp.com.br*\n\n@everyone")
	end
end)

function getPosition(source)
    local tD = function(n) return math.ceil(n * 100) / 100 end
    local x,y,z = table.unpack(GetEntityCoords(GetPlayerPed(source)))
    return tD(x),tD(y),tD(z)
end

exports["oxmysql"]:query_async("DELETE FROM playerdata WHERE dkey = @dkey", { dkey = "Attachs" })
-----------------------------------------------------------------------------------------------------------------------------------------
-- KITPVP
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("kitpvp", function(source, args)
    local source = source
    local Passport = vRP.Passport(source)
    if Passport and vRP.HasPermission(Passport, "Admin", 1) or vRP.HasGroup(Passport,"Cupula") or vRP.HasGroup(Passport,"Eventos") then
        local nuser_id = parseInt(args[1])
        local player = vRP.Source(nuser_id)
        local itens = {
            { name = "WEAPON_SPECIALCARBINE_MK2", qtd = 1 },
            { name = "WEAPON_RIFLE_AMMO", qtd = 300 },
            { name = "vest", qtd = 1 },
            { name = "energetic", qtd = 15 },
            { name = "radio", qtd = 1 },
        }
        if nuser_id and player then
            for k, v in pairs(itens) do
                vRP._GenerateItem(nuser_id, v.name, v.qtd, true)
            end
        else
            TriggerClientEvent("Notify",source,"negado","Passaporte não encontrado.")
        end
    end
end)


-----------------------------------------------------------------------------------------------------------------------------------------
-- KITPVPSUB
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("kitpvpsub", function(source, args)
    local source = source
    local Passport = vRP.Passport(source)
    if Passport and vRP.HasPermission(Passport, "Admin", 1) or vRP.HasGroup(Passport,"Cupula") or vRP.HasGroup(Passport,"Eventos") then
        local nuser_id = parseInt(args[1])
        local player = vRP.Source(nuser_id)
        local itens = {
            { name = "WEAPON_ASSAULTSMG", qtd = 1 },
            { name = "WEAPON_SMG_AMMO", qtd = 300 },
            { name = "vest", qtd = 1 },
            { name = "energetic", qtd = 15 },
            { name = "radio", qtd = 1 },
        }
        if nuser_id and player then
            for k, v in pairs(itens) do
                vRP._GenerateItem(nuser_id, v.name, v.qtd, true)
            end
        else
            TriggerClientEvent("Notify",source,"negado","Passaporte não encontrado.")
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- KITPVP
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("kitpvppt", function(source, args)
    local source = source
    local Passport = vRP.Passport(source)
    if Passport and vRP.HasPermission(Passport, "Admin", 1) or vRP.HasGroup(Passport,"Cupula") or vRP.HasGroup(Passport,"Eventos") then
        local nuser_id = parseInt(args[1])
        if not args[1] or not nuser_id then
            TriggerClientEvent("Notify", source, "negado", "Use: <b>/kitpvppt [passaporte]</b>", 5000)
            return
        end
        local player = vRP.Source(nuser_id)
        local itens = {
            { name = "WEAPON_PISTOL_MK2", qtd = 1 },
            { name = "WEAPON_PISTOL_AMMO", qtd = 300 },
            { name = "vest", qtd = 1 },
            { name = "energetic", qtd = 15 },
            { name = "radio", qtd = 1 },
        }
        if player then
            for k, v in pairs(itens) do
                vRP._GenerateItem(nuser_id, v.name, v.qtd, true)
            end
            TriggerClientEvent("Notify", source, "sucesso", "Kit PvP (pistola) entregue ao passaporte " .. nuser_id .. ".", 5000)
        else
            TriggerClientEvent("Notify", source, "negado", "Passaporte não encontrado.")
        end
    end
end)

RegisterCommand("kitpvparea", function(source, args)
    local source = source
    local Passport = vRP.Passport(source)
    if Passport and vRP.HasPermission(Passport, "Admin", 1) or vRP.HasGroup(Passport,"Cupula") or vRP.HasGroup(Passport,"Eventos") then
        if not args[1] then
            TriggerClientEvent("Notify", source, "negado", "Use: <b>/kitpvparea [raio]</b>", 5000)
            return
        end
        local range = parseInt(args[1])
        if not range or range <= 0 then
            TriggerClientEvent("Notify", source, "negado", "Informe um raio válido.", 5000)
            return
        end

        local List = vRPC.ClosestPeds(source, range)

        local itens = {
            { name = "WEAPON_SPECIALCARBINE_MK2", qtd = 1 },
            { name = "WEAPON_RIFLE_AMMO", qtd = 300 },
            { name = "vest", qtd = 1 },
            { name = "energetic", qtd = 15 },
            { name = "radio", qtd = 1 },
        }

        local count = 0
        for _, Sources in pairs(List) do
            local Passports = vRP.Passport(Sources)
            if Passports then
                for k, v in pairs(itens) do
                    vRP._GenerateItem(Passports, v.name, v.qtd, true)
                end
                count = count + 1
            end
        end
        TriggerClientEvent("Notify", source, "sucesso", "Kit PvP (rifle) entregue a " .. count .. " jogador(es) em " .. range .. "m.", 5000)
    end
end)

RegisterCommand("kitpvpareapt", function(source, args)
    local source = source
    local Passport = vRP.Passport(source)
    if Passport and vRP.HasPermission(Passport, "Admin", 1) or vRP.HasGroup(Passport,"Cupula") or vRP.HasGroup(Passport,"Eventos") then
        if not args[1] then
            TriggerClientEvent("Notify", source, "negado", "Use: <b>/kitpvpareapt [raio]</b>", 5000)
            return
        end
        local range = parseInt(args[1])
        if not range or range <= 0 then
            TriggerClientEvent("Notify", source, "negado", "Informe um raio válido.", 5000)
            return
        end

        local List = vRPC.ClosestPeds(source, range)

        local itens = {
            { name = "WEAPON_PISTOL_MK2", qtd = 1 },
            { name = "WEAPON_PISTOL_AMMO", qtd = 300 },
            { name = "vest", qtd = 1 },
            { name = "energetic", qtd = 15 },
            { name = "radio", qtd = 1 },
        }

        local count = 0
        for _, Sources in pairs(List) do
            local Passports = vRP.Passport(Sources)
            if Passports then
                for k, v in pairs(itens) do
                    vRP._GenerateItem(Passports, v.name, v.qtd, true)
                end
                count = count + 1
            end
        end
        TriggerClientEvent("Notify", source, "sucesso", "Kit PvP (pistola) entregue a " .. count .. " jogador(es) em " .. range .. "m.", 5000)
    end
end)

RegisterCommand("kitpvpareasub", function(source, args)
    local source = source
    local Passport = vRP.Passport(source)
    if Passport and vRP.HasPermission(Passport, "Admin", 1) or vRP.HasGroup(Passport,"Cupula") or vRP.HasGroup(Passport,"Eventos") then
        if not args[1] then
            TriggerClientEvent("Notify", source, "negado", "Use: <b>/kitpvpareasub [raio]</b>", 5000)
            return
        end
        local range = parseInt(args[1])
        if not range or range <= 0 then
            TriggerClientEvent("Notify", source, "negado", "Informe um raio válido.", 5000)
            return
        end

        local List = vRPC.ClosestPeds(source, range)

        local itens = {
            { name = "WEAPON_ASSAULTSMG", qtd = 1 },
            { name = "WEAPON_SMG_AMMO", qtd = 300 },
            { name = "vest", qtd = 1 },
            { name = "energetic", qtd = 15 },
            { name = "radio", qtd = 1 },
        }

        local count = 0
        for _, Sources in pairs(List) do
            local Passports = vRP.Passport(Sources)
            if Passports then
                for k, v in pairs(itens) do
                    vRP._GenerateItem(Passports, v.name, v.qtd, true)
                end
                count = count + 1
            end
        end
        TriggerClientEvent("Notify", source, "sucesso", "Kit SMG entregue a " .. count .. " jogador(es) em " .. range .. "m.", 5000)
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYERCARS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("playercars",function(source,Message)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport,"Admin",2) then
            if Message[1] then
                local OtherPassport = parseInt(Message[1])
                local vehicles = vRP.Query("vehicles/UserVehicles",{ Passport = OtherPassport })
                
                if vehicles[1] then
                    local carList = "<div style='margin-bottom: 5px; font-size: 11px; color: #fff'>Veículos do ID "..OtherPassport..":</div>"
                    for k,v in pairs(vehicles) do
                        carList = carList.."<div style='margin-bottom: 2px; font-size: 10px; color: #fff'>"..k..". "..v.vehicle.."</div>"
                    end
                    TriggerClientEvent("Notify",source,"importante",carList,10000)
                else
                    TriggerClientEvent("Notify",source,"negado","Este jogador não possui veículos.")
                end
            else
                TriggerClientEvent("Notify",source,"negado","Utilize /carsplayer [ID]")
            end
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TROCARCOR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("trocarcor", function(source, args)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport, "Admin", 1) then
            local isInVehicle = TriggerClientEvent("admin:CheckVehicle", source)
            -- if not isInVehicle then
            --     TriggerClientEvent("Notify", source, "negado", "Você precisa estar em um veículo.")
            --     return
            -- end

            local Keyboard = vKEYBOARD.keyTriple(source, "R (0-255)", "G (0-255)", "B (0-255)")
            if Keyboard then
                local r = parseInt(Keyboard[1])
                local g = parseInt(Keyboard[2])
                local b = parseInt(Keyboard[3])

                if r >= 0 and r <= 255 and g >= 0 and g <= 255 and b >= 0 and b <= 255 then
                    TriggerClientEvent("admin:ChangeColor", source, r, g, b)
                    TriggerClientEvent("Notify", source, "sucesso", "Cor do veículo alterada com sucesso.")
                    
                    exports["vrp"]:Embed("trocarcor",
                        "**Admin:** " .. Passport ..
                        "\n**Comando:** trocarcor" ..
                        "\n**Cor aplicada:** R: " .. r .. " G: " .. g .. " B: " .. b ..
                        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                    0xa3c846)
                else
                    TriggerClientEvent("Notify", source, "negado", "Os valores RGB devem estar entre 0 e 255.")
                end
            end
        else
            TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este comando.")
        end
    end
end)

RegisterCommand('copypreset',function(source,args,rawCommand)
    local Passport = vRP.Passport(source)
    if vRP.HasGroup(Passport, "Admin", 1) or vRP.HasPermission(Passport,"SocialMedia") then
        if args[1] then
            local OtherPassport = parseInt(args[1])
            local nsource = vRP.Source(OtherPassport)
            local data = vRP.UserData(OtherPassport,"nation_char")

            vKEYBOARD.keyCopy(source,"Preset "..OtherPassport..":", json.encode(data))
            
            exports["vrp"]:Embed("copypreset",
                "**Admin:** " .. Passport ..
                "\n**Comando:** copypreset" ..
                "\n**Passaporte copiado:** " .. OtherPassport ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0xa3c846)
        end
    end
end)

RegisterCommand('setpreset',function(source,args,rawCommand)
    local Passport = vRP.Passport(source)
    if vRP.HasGroup(Passport, "Admin", 1) or vRP.HasPermission(Passport,"SocialMedia") then
        if args[1] then
            local data = vKEYBOARD.keyDouble(source,"Passporte:","Preset:")
            if data and data[1] and data[2] then
                vRP.Query("playerdata/SetData",{ Passport = parseInt(data[1]), dkey = "nation_char", dvalue = data[2] })

                TriggerClientEvent("Notify", source, "sucesso", "Rosto atualizado com sucesso.")
                
                exports["vrp"]:Embed("setpreset",
                    "**Admin:** " .. Passport ..
                    "\n**Comando:** setpreset" ..
                    "\n**Player:** " .. data[1] ..
                    "\n**Preset aplicado:** " .. data[2] ..
                    "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                0xa3c846)
            end
        end
    end
end)


local convertData = {
	['mascara'] = '1',
	['maos'] = '3',
	['calca'] = '4',
	['mochila'] = '5',
	['sapatos'] = '6',
	['acessorios'] = '7',
	['blusa'] = '8',
	['colete'] = '9',
    ['jaqueta'] = '11',
    ['chapeu'] = 'p0',
    ['oculos'] = 'p1',
}

RegisterCommand('setroupas',function(source,args,rawCommand)

    local function convertPreset(inputStr)
        local resultado = {}

        for nome, valor1, valor2 in string.gmatch(inputStr, "(%w+)%s+(%-?%d+)%s+(%-?%d+)") do
            if convertData[nome] then
                resultado[convertData[nome]] = { tonumber(valor1), tonumber(valor2) }
            end
        end

        return resultado
    end

    local Passport = vRP.Passport(source)
    if vRP.HasGroup(Passport, "Admin", 1) or vRP.HasPermission(Passport,"SocialMedia") then
        if args[1] then
            local OtherPassport = parseInt(args[1])
            local nsource = vRP.Source(OtherPassport)

            if nsource then
                local Keyboard = vKEYBOARD.keySingle(source,"Preset:")
                if Keyboard and Keyboard[1] then
                    local data = convertPreset(Keyboard[1])
                    if data then
                        vCLIENT.setClothe(nsource, data)
                        
                        exports["vrp"]:Embed("setroupas",
                            "**Admin:** " .. Passport ..
                            "\n**Comando:** setroupas" ..
                            "\n**Passaporte:** " .. OtherPassport ..
                            "\n**Preset aplicado:** ```" .. Keyboard[1] .. "```" ..
                            "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                        0xa3c846)
                    end
                end
            end
        end
    end
end)
---------------------------------------------------------------------------------------------------------------------------------------
-- CV
---------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("cv",function(source,args)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.GetHealth(source) <= 100 then
            TriggerClientEvent("Notify",source,"negado","Você não pode usar este comando morto.",5000)
            return
        end
        if Player(source)["state"]["Handcuff"] then
            TriggerClientEvent("Notify",source,"negado","Você não pode usar este comando algemado.",5000)
            return
        end
        if not vRP.ConsultItem(Passport,"rope",1) and not vRP.ConsultItem(Passport,"ropepolicial",1) then
            TriggerClientEvent("Notify",source,"negado","Você precisa de uma corda com durabilidade.",5000)
            return
        end
        local Distance = 3
        local ClosestPed = vRPC.ClosestPed(source,Distance)
        
        if ClosestPed then
            local OtherPassport = vRP.Passport(ClosestPed)
            local Vehicle,Network = vRPC.VehicleList(source,5)
            
            if Vehicle then
                local Networked = NetworkGetEntityFromNetworkId(Network)
                local Door = GetVehicleDoorLockStatus(Networked)
                local Plate = GetVehicleNumberPlateText(Networked)

                if parseInt(Door) <= 1 then
                    TriggerClientEvent("player:EnterVehicle", ClosestPed, Network)
                    
                    local PedUser = GetPlayerPed(source)
                    local CoordsUser = GetEntityCoords(PedUser)
                    local PedTarget = GetPlayerPed(ClosestPed)
                    local CoordsTarget = GetEntityCoords(PedTarget)
                    
                    exports["vrp"]:Embed("cv",
                        "**Executor:** " .. Passport ..
                        "\n**Colocou no veículo:** " .. OtherPassport ..
                        "\n**Placa:** " .. Plate ..
                        "\n**Local (Executor):** " .. mathLength(CoordsUser["x"]) .. ", " .. mathLength(CoordsUser["y"]) .. ", " .. mathLength(CoordsUser["z"]) ..
                        "\n**Local (Alvo):** " .. mathLength(CoordsTarget["x"]) .. ", " .. mathLength(CoordsTarget["y"]) .. ", " .. mathLength(CoordsTarget["z"]) ..
                        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                    0x3498db)
                else
                    TriggerClientEvent("Notify",source,"negado","Veículo está trancado.",5000)
                end
            else
                TriggerClientEvent("Notify",source,"negado","Nenhum veículo próximo.",5000)
            end
        else
            TriggerClientEvent("Notify",source,"negado","Nenhum player próximo.",5000)
        end
    end
end)
---------------------------------------------------------------------------------------------------------------------------------------
-- RV
---------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("rv",function(source,args)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.GetHealth(source) <= 100 then
            TriggerClientEvent("Notify",source,"negado","Você não pode fazer isso morto",5000)
            return
        end
        if Player(source)["state"]["Handcuff"] then
            TriggerClientEvent("Notify",source,"negado","Você não pode fazer isso algemado",5000)
            return
        end
        if not vRP.ConsultItem(Passport,"rope",1) and not vRP.ConsultItem(Passport,"ropepolicial",1) then
            TriggerClientEvent("Notify",source,"negado","Você precisa de uma corda com durabilidade.",5000)
            return
        end
        if not vRPC.InsideVehicle(source) then
            local Distance = 10
            local ClosestPed = vRPC.ClosestPed(source,Distance)
            
            if ClosestPed then
                local OtherPassport = vRP.Passport(ClosestPed)
                local Vehicle,Network = vRPC.VehicleList(ClosestPed,5)
                
                if Vehicle then
                    local Networked = NetworkGetEntityFromNetworkId(Network)
                    local Door = GetVehicleDoorLockStatus(Networked)
                    local Plate = GetVehicleNumberPlateText(Networked)

                    if parseInt(Door) <= 1 then
                        TriggerClientEvent("player:LeaveVehicle", ClosestPed)
                        
                        local PedUser = GetPlayerPed(source)
                        local CoordsUser = GetEntityCoords(PedUser)
                        local PedTarget = GetPlayerPed(ClosestPed)
                        local CoordsTarget = GetEntityCoords(PedTarget)
                        
                        exports["vrp"]:Embed("rv",
                            "**Executor:** " .. Passport ..
                            "\n**Removeu do veículo:** " .. OtherPassport ..
                            "\n**Placa:** " .. Plate ..
                            "\n**Local (Executor):** " .. mathLength(CoordsUser["x"]) .. ", " .. mathLength(CoordsUser["y"]) .. ", " .. mathLength(CoordsUser["z"]) ..
                            "\n**Local (Alvo):** " .. mathLength(CoordsTarget["x"]) .. ", " .. mathLength(CoordsTarget["y"]) .. ", " .. mathLength(CoordsTarget["z"]) ..
                            "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                        0xe74c3c)
                    else
                        TriggerClientEvent("Notify",source,"negado","Veículo está trancado.",5000)
                    end
                else
                    TriggerClientEvent("Notify",source,"negado","Nenhum veículo próximo.",5000)
                end
            else
                TriggerClientEvent("Notify",source,"negado","Nenhum player próximo.",5000)
            end
        else
            TriggerClientEvent("Notify",source,"negado","Você não pode usar este comando dentro de um veículo.",5000)
        end
    end
end)

vRP.Prepare("woods/getPlayerSteam","SELECT license FROM characters WHERE `id` = @id")
vRP.Prepare("woods/updateLicenseAccount","UPDATE accounts SET license = @newLicense WHERE license = @oldLicense")
vRP.Prepare("woods/updateLicenseCharacters","UPDATE characters SET license = @newLicense WHERE license = @oldLicense")

RegisterCommand("trocarsteam",function(source, Message)
    local Passport = vRP.Passport(source)
    if Message[1] and vRP.HasGroup(Passport, "Admin", 2) then
        local OtherPassport = parseInt(Message[1])
        local AccountData = vRP.Query("woods/getPlayerSteam",{id = OtherPassport})

        if AccountData[1] then
            local Keyboard = vKEYBOARD.keySingle(source,"Nova steam (somente os numeros):")
            if Keyboard and Keyboard[1] then
                local oldSteam = AccountData[1].license
                local newSteam = Keyboard[1]
                
                vRP.Query("woods/updateLicenseAccount",{oldLicense = oldSteam, newLicense = newSteam})
                vRP.Query("woods/updateLicenseCharacters",{oldLicense = oldSteam, newLicense = newSteam})
                
                TriggerClientEvent("Notify",source,"sucess","Steam alterada com sucesso.",5000)
                
                exports["vrp"]:Embed("trocarsteam",
                    "**Admin:** " .. Passport ..
                    "\n**Passaporte Alterado:** " .. OtherPassport ..
                    "\n**Steam Antiga:** ||" .. oldSteam .. "||" ..
                    "\n**Steam Nova:** ||" .. newSteam .. "||" ..
                    "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                0xf39c12)
            end
        end
    end
end)

vRP.Prepare("woods/getPlayerDiscord","SELECT license FROM characters WHERE `id` = @id")
vRP.Prepare("woods/updateDiscordAccount","UPDATE accounts SET discord = @newDiscord WHERE license = @license")

RegisterCommand("trocardiscord",function(source, Message)
    local Passport = vRP.Passport(source)
    if Message[1] and vRP.HasGroup(Passport, "Admin", 2) then
        local OtherPassport = parseInt(Message[1])
        local AccountData = vRP.Query("woods/getPlayerDiscord",{id = OtherPassport})

        if AccountData[1] then
            local Keyboard = vKEYBOARD.keySingle(source,"Novo discordid (somente os numeros):")
            if Keyboard and Keyboard[1] then
                local newDiscord = Keyboard[1]
                
                vRP.Query("woods/updateDiscordAccount",{license = AccountData[1].license, newDiscord = newDiscord})
                
                TriggerClientEvent("Notify",source,"sucess","Discord alterado com sucesso.",5000)
                
                exports["vrp"]:Embed("trocardiscord",
                    "**Admin:** " .. Passport ..
                    "\n**Passaporte Alterado:** " .. OtherPassport ..
                    "\n**Novo Discord ID:** ||" .. newDiscord .. "||" ..
                    "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                0x9b59b6)
            end
        end
    end
end)

RegisterCommand("setbackpack",function(source, Message)
    local Passport = vRP.Passport(source)

    if not Passport or not vRP.HasGroup(Passport, "Admin", 1) then
        return
    end

    if not Message[1] or not Message[2] then
        TriggerClientEvent("Notify", source, "negado", "Use: /setbackpack [passaporte] [peso] (501 a 9999 kg).", 5000)
        return
    end

    local OtherPassport = parseInt(Message[1])
    local amount = tonumber(Message[2])

    local OtherSource = vRP.Source(OtherPassport)
    if not OtherSource then
        TriggerClientEvent("Notify", source, "negado", "Passaporte não encontrado ou jogador offline.")
        return
    end

    if vRP.GetWeight(OtherPassport) >= 10000 then
        TriggerClientEvent("Notify", source, "negado", "Este jogador já atingiu o limite da mochila ADM.")
        return
    end

    if not amount or amount <= 150 or amount >= 10000 then
        TriggerClientEvent("Notify", source, "negado", "O peso deve estar entre 150 e 9999 kg.")
        return
    end

    vRP.SetWeight(OtherPassport, amount)
    TriggerClientEvent("inventory:Update", OtherSource, "Backpack")

    TriggerClientEvent("Notify", source, "success", "Mochila do passaporte " .. OtherPassport .. " alterada para " .. amount .. " kg com sucesso.", 5000)
    TriggerClientEvent("Notify", OtherSource, "aviso", "Sua mochila foi alterada por um administrador para " .. amount .. " kg.")

    exports["vrp"]:Embed("setbackpack",
        "**Admin:** " .. Passport ..
        "\n**Passaporte alterado:** " .. OtherPassport ..
        "\n**Novo peso:** " .. amount .. " Kg" ..
        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
    0xe67e22)
end)

function IsVehicleDriverEmpty(vehicle)
    return GetPedInVehicleSeat(vehicle, -1) == 0
end

RegisterCommand("clearallvehs",function(source)
	local Passport = vRP.Passport(source)
	if Passport and vRP.HasGroup(Passport,"Admin", 4) then
		local count = 0
		TriggerClientEvent('chat:chatMessage',-1,"Sistema","Todos os veículos sem motorista serão deletados em 30 segundos.", "Geral")
		Wait(31000)
		for _, v in pairs(GetAllVehicles()) do
			if IsVehicleDriverEmpty(v) then
				count = count + 1
				DeleteEntity(v)
			end
		end
		TriggerClientEvent('chat:chatMessage',-1,"Sistema","Todos os veículos sem motorista foram deletados.", "Geral")
		TriggerClientEvent('chat:chatMessage',-1,"Sistema","Total de veiculos deletados: "..count..' .', "Geral")
	end
end)

local factionsToCollect = {
    ['arma'] = {
        typeName = "Arma",
        groups = {
            "Arma01",
            "Arma02",
            "Arma03",
            "Arma04",
            "Arma05",
            "Arma06",
        },
    },
    ['muni'] = {
        typeName = "Munição",
        groups = {
            "Muni01",
            "Muni02",
            "Muni03",
            "Muni04",
            "Muni05",
            "Muni06",
        },
    },
    ['drogas'] = {
        typeName = "Drogas",
        groups = {
            "Droga01",
            "Droga02",
            "Droga03",
            "Droga04",
            "Droga05",
            "Droga06",
            "Droga07",
            "Droga08",
            "Droga09",
            "Droga10",
        },
    },
    ['contrabando'] = {
        typeName = "Contrabando",
        groups = {
            "Contrabando01",
            "Contrabando02",
            "Contrabando03",
            "Contrabando04",
            "Contrabando05",
            "Contrabando06",
            "Contrabando07",
            "Contrabando08",
            "Contrabando09",
            "Contrabando10",
        },
    },
    ['lavagem'] = {
        typeName = "Lavagem",
        groups = {
            "Lavagem01",
            "Lavagem02",
            "Lavagem03",
            "Lavagem04",
            "Lavagem05",
            "Lavagem06",
            "Lavagem07",
        },
    },
    ['hpi'] = {
        typeName = "Hospital Ilegal",
        groups = {
            "Hpi01",
            "Hpi02",
            "Hpi03",
        },
    },
    ['desmanche'] = {
        typeName = "Desmanche",
        groups = {
            "Desmanche01",
            "Desmanche02",
            "Desmanche03",
            "Desmanche04",
            "Desmanche05",
            "Desmanche06",
        },
    },
}

function ColetarDadosFaccoes()
    local dados = {}
    local totalGeral = 0

    for index, data in pairs(factionsToCollect) do
        if not dados[index] then 
            dados[index] = {
                total = 0,
                text = '',
            } 
        end
        for _, group in pairs(data.groups) do
            local _, factionAmount = vRP.NumPermission(group)
            dados[index].total = dados[index].total + factionAmount
            dados[index].text = dados[index].text..group..": "..factionAmount..' | '
        end
        totalGeral = totalGeral + dados[index].total
    end

    return dados, totalGeral
end

function EnviarRelatorioFaccao()
    local mode = GetConvar("server_mode","") or ''
    if mode ~= "production" then
        return
    end

    local dados, totalGeral = ColetarDadosFaccoes()
    
    local timestamp = os.time()
    local brasiliaOffset = -3 * 3600
    local brasiliaTime = timestamp + brasiliaOffset
    local timeTable = os.date("!*t", brasiliaTime)
    local timeString = string.format("%02d/%02d/%04d às %02d:%02d", timeTable.day, timeTable.month, timeTable.year, timeTable.hour, timeTable.min)


    local embedMessage = {
        {
            title = "📊 Relatório de Facções - Soul Roleplay",
            description = "```📅 Relatório gerado em: " .. timeString .. " (Horário de Brasília)```",
            color = 0x000000,
            fields = {},
            footer = {
                text = "Sistema de Relatórios Automáticos • Soul Roleplay"
            },
            timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ")
        }
    }

    embedMessage[1].fields[#embedMessage[1].fields + 1] = {
        name = "**🎯 TOTAL GERAL DE MEMBROS**",
        value = "```Total: " .. totalGeral .. " membros online em todas as facções```",
        inline = false
    }

    for index, data in pairs(dados) do
        embedMessage[1].fields[#embedMessage[1].fields + 1] = {
            name = "**"..factionsToCollect[index].typeName.."** (Total: " .. data.total .. ")",
            value = "```" .. data.text .. "```",
            inline = false
        }
    end

    local relatorioFaccao = "https://discord.com/api/webhooks/1446227025605169283/WaoqeIq3KZ6EHdVMYBSFkPboACrK5QVJ8gC33twlklrZl2C6veAS24oWMtfdnaAbc71K"
    
    PerformHttpRequest(relatorioFaccao, function(err, text, headers) 
    end, 'POST', json.encode({embeds = embedMessage}), { ['Content-Type'] = 'application/json' })
end

function VerificarHorarioRelatorio()
    if not relatorioAtivo then
        return
    end

    local horaAtual, minutoAtual = ObterHorarioBrasilia()
    
    for _, horario in pairs(horariosRelatorio) do
        if horaAtual == horario.hora and minutoAtual == horario.minuto then
            local horarioKey = string.format("%02d:%02d", horaAtual, minutoAtual)
            if ultimoHorarioEnviado ~= horarioKey then
                ultimoHorarioEnviado = horarioKey
                EnviarRelatorioFaccao()
            end
            break
        end
    end
end

function IniciarRelatorioAutomatico()
    if not relatorioAtivo then
        relatorioAtivo = true

        CreateThread(function()
            while relatorioAtivo do
                VerificarHorarioRelatorio()
                Wait(60000)
            end
        end)
    end
end

RegisterCommand("relatoriofaccao", function(source)
    if source == 0 or (vRP.Passport(source) and vRP.HasGroup(vRP.Passport(source), "Admin")) then
        if not relatorioAtivo then
            IniciarRelatorioAutomatico()
            
            if source ~= 0 then
                TriggerClientEvent("Notify", source, "success", "Sistema de relatórios automáticos de facções ativado! Relatórios serão enviados nos horários: 20:00, 20:30, 21:00, 21:30, 22:00, 22:30, 23:00, 23:30, 00:00, 00:30, 01:00 (Horário de Brasília).", 15000)
            end
        else
            relatorioAtivo = false
            ultimoHorarioEnviado = nil
            
            print("^1[RELATÓRIOS] Sistema de relatórios automáticos de facções DESATIVADO!")
            
            if source ~= 0 then
                TriggerClientEvent("Notify", source, "negado", "Sistema de relatórios automáticos de facções desativado!", 5000)
            end
        end
    end
end)

CreateThread(function()
    Wait(15000) 
    IniciarRelatorioAutomatico()
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- DESALGEMAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("cuff", function(source, args)
    local Passport = vRP.Passport(source)
    
    if Passport then
        if args[1] then
            local targetId = parseInt(args[1])
            local targetSource = vRP.Source(targetId)
            
            if targetSource then
                if vRP.HasGroup(Passport, "Admin", 1) then
                    local targetPed = GetPlayerPed(targetSource)
                    if targetPed then
                        Player(targetSource)["state"]["Handcuff"] = true
                        Player(targetSource)["state"]["Cancel"] = true
                        TriggerClientEvent("Notify", source, "success", "Você algemou o passaporte <b>" .. targetId .. "</b>.")
                        TriggerClientEvent("Notify", targetSource, "success", "Você foi algemado.")
                        
                        exports["vrp"]:Embed("cuff",
                            "**Passaporte:** " .. Passport ..
                            "\n**Comando:** cuff" ..
                            "\n**Passaporte algemado:** " .. targetId ..
                            "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                        0xa3c846)
                    end
                else
                    TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para algemar outros jogadores.")
                end
            else
                TriggerClientEvent("Notify", source, "negado", "Jogador não encontrado.")
            end
        else
            if vRP.HasGroup(Passport, "Admin", 1) then
                if Player(source)["state"]["Handcuff"] then
                    Player(source)["state"]["Handcuff"] = true
                    Player(source)["state"]["Cancel"] = true

                    TriggerClientEvent("Notify", source, "success", "Você se algemado.")
                    
                    exports["vrp"]:Embed("cuff",
                        "**Passaporte:** " .. Passport ..
                        "\n**Comando:** cuff" ..
                        "\n**Ação:** Algemou a si mesmo" ..
                        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                    0xa3c846)
                else
                    TriggerClientEvent("Notify", source, "negado", "Você ja está algemado.")
                end
            else
                TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este comando.")
            end
        end
    end
end)

RegisterCommand("uncuff", function(source, args)
    local Passport = vRP.Passport(source)
    
    if Passport then
        if args[1] then
            local targetId = parseInt(args[1])
            local targetSource = vRP.Source(targetId)
            
            if targetSource then
                if vRP.HasGroup(Passport, "Admin", 1) or vRP.HasGroup(Passport, "Ilegal") then
                    local targetPed = GetPlayerPed(targetSource)
                    if targetPed then
                        Player(targetSource)["state"]["Handcuff"] = false
                        Player(targetSource)["state"]["Cancel"] = false
                        vRPC._Destroy(targetSource)
                        TriggerClientEvent("player:Handcuff", targetSource, false)
                        TriggerClientEvent("Notify", source, "success", "Você desalgemou o passaporte <b>" .. targetId .. "</b>.")
                        TriggerClientEvent("Notify", targetSource, "success", "Você foi desalgemado.")
                        
                        exports["vrp"]:Embed("uncuff",
                            "**Passaporte:** " .. Passport ..
                            "\n**Comando:** uncuff" ..
                            "\n**Passaporte desalgemado:** " .. targetId ..
                            "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                        0xa3c846)
                    end
                else
                    TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para desalgemar outros jogadores.")
                end
            else
                TriggerClientEvent("Notify", source, "negado", "Jogador não encontrado.")
            end
        else
            if vRP.HasGroup(Passport, "Admin", 1) or vRP.HasGroup(Passport, "Ilegal") then
                if Player(source)["state"]["Handcuff"] then
                    Player(source)["state"]["Handcuff"] = false
                    Player(source)["state"]["Cancel"] = false
                    vRPC._Destroy(source)
                    TriggerClientEvent("player:Handcuff", source, false)
                    TriggerClientEvent("Notify", source, "success", "Você se desalgemou.")
                    
                    exports["vrp"]:Embed("uncuff",
                        "**Passaporte:** " .. Passport ..
                        "\n**Comando:** uncuff" ..
                        "\n**Ação:** Desalgemou a si mesmo" ..
                        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                    0xa3c846)
                else
                    TriggerClientEvent("Notify", source, "negado", "Você não está algemado.")
                end
            else
                TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este comando.")
            end
        end
    end
end)

-- RegisterCommand("gerarpresente",function(source)
--     local Passport = vRP.Passport(source)
--     if Passport then
--         if vRP.HasGroup(Passport, "Admin", 1) or vRP.CheckGroup(Passport, 'permPresente') then
--             local keyboard = vKEYBOARD.keyDouble(source, 'Item', 'Quantidade de presente')
--             if keyboard and keyboard[1] and keyboard[2] then
--                 vRP.GiveItem(Passport, "presente", tonumber(keyboard[2]), true, nil, {
--                     item = keyboard[1],
--                     amount = 1
--                 })
--             end
--         end
--     end
-- end)


RegisterCommand("criarareailegal",function(source,args)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Eventos") or vRP.HasGroup(Passport,"Cupula") then
            if #args >= 2 then
                local size = tonumber(args[#args])
                table.remove(args, #args)
                local areaName = table.concat(args," ")

                if size and size > 0 then
                    local ped = GetPlayerPed(source)
                    local coords = GetEntityCoords(ped)
                    TriggerClientEvent("admin:CreateAdminArea",-1,coords.x,coords.y,coords.z,size,areaName)
                    TriggerEvent("admin:AddIllegalArea",areaName,coords.x,coords.y,coords.z,size)
                    TriggerClientEvent("Notify",source,"success","Área ilegal '"..areaName.."' criada com sucesso!",5000)
                else
                    TriggerClientEvent("Notify",source,"alert","Tamanho da área inválido.",5000)
                end
            else
                TriggerClientEvent("Notify",source,"important","Use /criarareailegal [nome] [tamanho]",5000)
            end
        else
            TriggerClientEvent("Notify",source,"alert","Você não tem permissão para criar áreas.",5000)
        end
    end
end)

RegisterCommand("removerareailegal",function(source,args)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Eventos") or vRP.HasGroup(Passport,"Cupula") then
            if #args >= 1 then
                local areaName = table.concat(args," ")
                TriggerClientEvent("admin:RemoveAdminArea",-1,areaName)
                TriggerEvent("admin:RemoveIllegalArea",areaName)
                TriggerClientEvent("Notify",source,"success","Área ilegal '"..areaName.."' removida com sucesso!",5000)
            else
                TriggerClientEvent("Notify",source,"important","Use /removerareailegal [nome]",5000)
            end
        else
            TriggerClientEvent("Notify",source,"alert","Você não tem permissão.",5000)
        end
    end
end)

RegisterCommand("criararea",function(source,args)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Eventos") or vRP.HasGroup(Passport,"Cupula") then
            if #args >= 2 then
                local size = tonumber(args[#args])
                table.remove(args, #args)
                local areaName = table.concat(args," ")
                
                if size and size > 0 then
                    local ped = GetPlayerPed(source)
                    local coords = GetEntityCoords(ped)
                    TriggerClientEvent("admin:CreateAdminArea",-1,coords.x,coords.y,coords.z,size,areaName)
                    TriggerClientEvent("Notify",source,"success","Área '"..areaName.."' criada com sucesso!",5000)
                else
                    TriggerClientEvent("Notify",source,"alert","Tamanho da área inválido.",5000)
                end
            else
                TriggerClientEvent("Notify",source,"important","Use /criararea [nome da area] [tamanho]",5000)
            end
        else
            TriggerClientEvent("Notify",source,"alert","Você não tem permissão para criar áreas.",5000)
        end
    end
end)


-----------------------------------------------------------------------------------------------------------------------------------------
-- REMOVER AREA ADMIN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("removearea",function(source,args)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport,"Admin",1) or vRP.HasGroup(Passport,"Eventos",1) or vRP.HasGroup(Passport,"Cupula") then
            if args[1] then
                local areaName = table.concat(args," ")
                TriggerClientEvent("admin:RemoveAdminArea",-1,areaName)
                TriggerClientEvent("Notify",source,"success","Área '"..areaName.."' removida com sucesso!",5000)
            else
                TriggerClientEvent("Notify",source,"important","Use /removearea [nome da area]",5000)
            end
        else
            TriggerClientEvent("Notify",source,"alert","Você não tem permissão para remover áreas.",5000)
        end
    end
end)


-- ANTI SPAM EVENT TRIGGER

local EVENT_RATE_LIMIT_DEFAULT = 1000
local DEFAULT_COOLDOWN_MESSAGE = "Não pode fazer isso agora, aguarde um pouco"

local eventRateLimit = {}

function checkAndRegisterEventUsage(source, eventName, message, customRateLimit)
	if not source or type(source) ~= 'number' then
		return false
	end
	
	if not eventName or type(eventName) ~= 'string' or eventName == '' then
		return false
	end
	
	local rateLimit = customRateLimit or EVENT_RATE_LIMIT_DEFAULT
	local key = source.."_"..eventName
	local currentTime = GetGameTimer()
	local lastTime = eventRateLimit[key]
	
	if lastTime then
		local timeDiff = currentTime - lastTime
		if timeDiff < rateLimit then
			local cooldownMessage = message or DEFAULT_COOLDOWN_MESSAGE
			notifyCooldown(source, cooldownMessage)
			return false
		end
	end
	
	eventRateLimit[key] = currentTime
	
	SetTimeout(rateLimit, function()
		if eventRateLimit[key] then
			eventRateLimit[key] = nil
		end
	end)
	
	return true
end

function notifyCooldown(source, message)
	TriggerClientEvent('Notify', source, 'important', message, 5e3)
end

exports('checkAndRegisterEventUsage', checkAndRegisterEventUsage)


RegisterCommand("gotimer",function(source)
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasService(Passport, "Police") then
            local keyboard = vKEYBOARD.keySingle(source, 'Tempo (em segundos)')
            if keyboard and keyboard[1] then
                local time = tonumber(keyboard[1]) * 1000
                local List = vRPC.ClosestPeds(source, 50)
                
                local count = 0
                for _, OtherSource in pairs(List) do
                    local otherPassport = vRP.Passport(OtherSource)
                    if otherPassport and vRP.HasService(otherPassport, "Police") then
                        count = count + 1
                    end
                end
                if count > 1 then
                    TriggerClientEvent("Notify",source,"important","Timer iniciado para "..count.." pessoa(s) próxima(s) a você em serviço Police!", 3000)
                end
                
                for _, OtherSource in pairs(List) do
                    if vRP.HasService(vRP.Passport(OtherSource), "Police") then
                        TriggerClientEvent("Notify",OtherSource,"important","Fim contagem de "..keyboard[1]..' segundos ao fim do balão!', time)
                        TriggerClientEvent("Progress",OtherSource,"Contagem regressiva",time)
                    end
                end
            end
        else
            TriggerClientEvent("Notify",source,"important","Acesso não autorizado.",5000)
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- SMARTPHONE:SERVICE_REQUEST
-----------------------------------------------------------------------------------------------------------------------------------------
local SMARTPHONE_SERVICE_CALL_EXPIRE_SEC = 60

local ActiveSmartphoneServiceCalls = {}

local function TryAcceptSmartphoneServiceCall(AcceptorSource, NotifyId)
    local Call = ActiveSmartphoneServiceCalls[NotifyId]
    if not Call then
        return "missing"
    end
    if not Call["allowedSources"] or not Call["allowedSources"][AcceptorSource] then
        return "unauthorized"
    end
    if Call["answered"] then
        return "taken"
    end
    Call["answered"] = true
    local Req = Call["data"]
    local AcceptorName = vRP.FullName(AcceptorSource) or "Desconhecido"
    for _, S in ipairs(Call["allSources"]) do
        TriggerClientEvent("UpdateNotifyPush", S, { notifyId = NotifyId, acceptedBy = AcceptorName })
    end
    TriggerClientEvent("smartphone:pusher", Req["source"], "SERVICE_RESPONSE", {})
    TriggerClientEvent("smartphone:pusher", AcceptorSource, "GPS", { location = Req["location"] })
    TriggerClientEvent("Notify", AcceptorSource, "sucesso", "Você aceitou o chamado de <b>" .. Req["name"] .. "</b>.", 5000)
    TriggerClientEvent("Notify", Req["source"], "sucesso", "Seu chamado foi aceito por <b>" .. AcceptorName .. "</b>.", 5000)
    return "ok"
end

RegisterNetEvent("admin:SmartphoneServiceCallAccept", function(NotifyId)
    local Src = source
    if type(NotifyId) ~= "string" then
        return
    end
    local Result = TryAcceptSmartphoneServiceCall(Src, NotifyId)
    if Result == "taken" then
        TriggerClientEvent("Notify", Src, "success", "Chamado já foi atendido.", 5000)
    end
end)

AddEventHandler("smartphone:service_request",function(Data)
    local Service = vRP.NumPermission(Data["service"]["permission"])
    local NotifyId = tostring(GetGameTimer())..tostring(math.random(1000,9999))

    if Data["service"]["permission"] == "Police" then
        local loc = Data["location"]
        exports["vrp"]:Embed("PoliceChamados",
            "**Solicitante:** " .. tostring(Data["name"]) ..
            "\n**Telefone:** " .. tostring(Data["phone"]) ..
            "\n**Mensagem:** " .. tostring(Data["content"]) ..
            "\n**Localização:** X: " .. string.format("%.1f", loc[1]) .. " | Y: " .. string.format("%.1f", loc[2]) .. " | Z: " .. string.format("%.1f", loc[3]) ..
            "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
        0x003580)
    end

    local AllSources = {}
    for Passport,Sources in pairs(Service) do
        AllSources[#AllSources+1] = Sources
    end

    local AllowedSources = {}
    for _, S in ipairs(AllSources) do
        AllowedSources[S] = true
    end
    ActiveSmartphoneServiceCalls[NotifyId] = {
        answered = false,
        data = Data,
        allSources = AllSources,
        allowedSources = AllowedSources,
    }

    for Passport,Sources in pairs(Service) do
        async(function()
            TriggerClientEvent("NotifyPush",Sources,{ code = 20, title = "Chamado", text = Data["content"], name = Data["name"], phone = Data["phone"], x = Data["location"][1], y = Data["location"][2], z = Data["location"][3], color = 2, notifyId = NotifyId, serviceCallActions = true })
            if vRP.Request(Sources,"Aceitar o chamado de <b>"..Data["name"].."</b>?",nil,{ noNuiFocus = true, duration = SMARTPHONE_SERVICE_CALL_EXPIRE_SEC }) then
                local Result = TryAcceptSmartphoneServiceCall(Sources, NotifyId)
                if Result == "taken" then
                    TriggerClientEvent("Notify",Sources,"success","Chamado já foi atendido.",5000)
                end
            end
        end)
    end

    SetTimeout(SMARTPHONE_SERVICE_CALL_EXPIRE_SEC * 1000,function()
        local Call = ActiveSmartphoneServiceCalls[NotifyId]
        ActiveSmartphoneServiceCalls[NotifyId] = nil
        if Call and not Call["answered"] then
            TriggerClientEvent("Notify",Data["source"],"negado","Seu chamado expirou automaticamente. Nenhuma unidade estava disponível para atender no momento. Tente novamente em instantes.",10000)
            TriggerClientEvent("smartphone:pusher",Data["source"],"SERVICE_REJECT",{})
        end
    end)
end)

RegisterCommand('evento', function(source,args)
    local source = source
    local user_id = vRP.Passport(source)
    if args[1] then
        if vRP.HasGroup(user_id, 'Eventos') then
            if tostring(args[1]) == 'add' then

                local keyboard = vKEYBOARD.keyDouble(source,"Nome:","Tamanho:")
                if not keyboard or not keyboard[1] or not keyboard[2] then return end
                pName = keyboard[1]

                if pName and #pName >= 3 and pName ~= '   ' then
                    local pSize = tonumber(keyboard[2])
                    if pSize and pSize > 5 then
                        local pNotifyMsg = 'está ocorrendo um evento: '..pName:upper()..' abra seu mapa para encontrar o local'
                        local loc = GetEntityCoords(GetPlayerPed(source))
                        activeeventos[pName] = { loc.x,loc.y,loc.z, pSize, pName, pNotifyMsg }
                        TriggerClientEvent('syncActiveeventos', -1, activeeventos[pName])
                    end
                end
            elseif tostring(args[1]) == 'rem' then
                local pName = vKEYBOARD.keySingle(source,"Nome:","")[1]
                if pName and #pName ~= ' ' then
                    for k,v in next,activeeventos do
                        if tostring(k) == pName then
                            TriggerClientEvent('syncOffeventos', -1, pName)

                            activeeventos[pName] = nil
                        end
                    end
                else
                    TriggerClientEvent('Notify', source, 'negado', 'Escolha um evento válido para ser desativado. Veja a lista ativa em /evento list')
                end
            elseif tostring(args[1]) == 'list' then
                local count = 0
                local msg = ''
                for k,v in next,activeeventos do
                    count = count + 1
                    if count == #activeeventos then
                        msg = msg..tostring(k)..'.'
                    else
                        msg = msg..tostring(k)..', '
                    end
                end
                if count == 0 then
                    TriggerClientEvent('Notify', source, 'negado', 'Nenhum perimetro ativo no momento.')
                else
                    TriggerClientEvent('Notify', source, 'aviso', msg)
                end
            end
        end
    end
end)

RegisterCommand('mecanica',function(source)
    local Passport = vRP.Passport(source)
    if vRP.HasGroup(Passport,"Admin", 1) or vRP.HasPermission(Passport,"SocialMedia") then
        TriggerClientEvent("nation:startTunning", source)
    end
end)

RegisterCommand("pegarid", function(source, args)
    local issuerSource = source
    local Passport = vRP.getUserId(issuerSource)

    if not Passport then
        TriggerClientEvent("Notify", issuerSource, "flow", "Não foi possível verificar sua identidade.")
        return
    end

    if not vRP.HasGroup(Passport, "Admin", 2) and not vRP.HasGroup(Passport, "Comp") and not vRP.HasGroup(Passport, "Eventos") then
        TriggerClientEvent("Notify", issuerSource, "flow", "Você não tem permissão para usar este comando.")
        return
    end

    local radius_arg = args[1]
    if not radius_arg then
        TriggerClientEvent("Notify", issuerSource, "flow", "Uso incorreto. Ex: /pegarid [raio]")
        return
    end

    local radius = parseInt(radius_arg)
    if not radius or type(radius) ~= "number" or radius <= 0 then
        TriggerClientEvent("Notify", issuerSource, "flow", "Raio inválido. Deve ser um número positivo.")
        return
    end

    local issuerPed = GetPlayerPed(issuerSource)
    if not issuerPed or issuerPed == 0 then
        TriggerClientEvent("Notify", issuerSource, "flow", "Não foi possível obter sua localização.")
        return
    end
    local issuerCoords = GetEntityCoords(issuerPed)

    local idsInRadiusList = {}
    local allPlayerServerIds = GetPlayers()

    for _, playerIdStr in ipairs(allPlayerServerIds) do
        local targetPlayerServerId = tonumber(playerIdStr)
        
        if targetPlayerServerId and targetPlayerServerId ~= issuerSource then
            local targetPed = GetPlayerPed(targetPlayerServerId)
            if targetPed and targetPed ~= 0 and DoesEntityExist(targetPed) then
                local targetCoords = GetEntityCoords(targetPed)
                if #(issuerCoords - targetCoords) <= radius then
                    local targetPassport = vRP.Passport(targetPlayerServerId)
                    if targetPassport then
                        table.insert(idsInRadiusList, tostring(targetPassport))
                    end
                end
            end
        end
    end

    if #idsInRadiusList > 0 then
        local idsString = table.concat(idsInRadiusList, ", ")
        vKEYBOARD._keyCopy(issuerSource, "IDs na Área (Raio: " .. radius .. "m):", idsString)
        TriggerClientEvent("Notify", issuerSource, "flow", #idsInRadiusList .. " ID(s) na área copiados: " .. idsString)
    else
        TriggerClientEvent("Notify", issuerSource, "flow", "Nenhum jogador (além de você) encontrado no raio de " .. radius .. " metros.")
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- REMOVER DINHEIRO DO BANCO
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("rembank", function(source)
    local Passport = vRP.Passport(source)
    if not Passport then
        return
    end

    if not vRP.HasGroup(Passport, "Clevel") and not vRP.HasGroup(Passport, "Admin", 1) then
        TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este comando.", 5000)
        return
    end

    local Keyboard = vKEYBOARD.keyTriple(source, "Passaporte", "Quantidade", "Motivo")
    if not Keyboard or not Keyboard[1] or not Keyboard[2] or not Keyboard[3] then
        return
    end

    local targetPassport = parseInt(Keyboard[1])
    local amount = parseInt(Keyboard[2])
    local motivo = Keyboard[3]

    if not targetPassport or targetPassport <= 0 then
        TriggerClientEvent("Notify", source, "negado", "Passaporte inválido.", 5000)
        return
    end

    if not amount or amount <= 0 then
        TriggerClientEvent("Notify", source, "negado", "Quantidade inválida.", 5000)
        return
    end

    if #motivo < 5 then
        TriggerClientEvent("Notify", source, "negado", "O motivo precisa ter no mínimo <b>5 caracteres</b>.", 5000)
        return
    end

    local targetIdentity = vRP.Identity(targetPassport)
    if not targetIdentity then
        TriggerClientEvent("Notify", source, "negado", "Passaporte não encontrado ou personagem inexistente.", 5000)
        return
    end

    local targetName = targetIdentity.name .. " " .. targetIdentity.name2
    local targetSource = vRP.Source(targetPassport)

    vRP.RemoveBank(targetPassport, amount)

    local msgSucesso = "Você removeu <b>$" .. parseFormat(amount) .. "</b> do banco de <b>" .. targetName .. "</b> (ID: " .. targetPassport .. ")."
    if not targetSource then
        msgSucesso = msgSucesso .. "<br><i>Jogador estava offline; o valor foi debitado no banco de dados.</i>"
    end
    TriggerClientEvent("Notify", source, "sucesso", msgSucesso, 8000)

    if targetSource then
        TriggerClientEvent("Notify", targetSource, "important",
            "<b>$" .. parseFormat(amount) .. "</b> foram removidos da sua conta bancária.<br><b>Motivo:</b> " .. motivo, 15000)
    end

    exports["vrp"]:Embed("rembank",
        "**Admin:** " .. Passport ..
        "\n**Comando:** rembank" ..
        "\n**Alvo:** " .. targetPassport .. " (" .. targetName .. ")" ..
        "\n**Quantidade:** $" .. parseFormat(amount) ..
        "\n**Motivo:** " .. motivo ..
        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
        0xe74c3c)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- CADASTRARBREVE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("cadastrarbreve", function(source)
	local Passport = vRP.Passport(source)
	if not Passport then
		return
	end

	if not vRP.HasPermission(Passport, "Altocomando") and not vRP.HasPermission(Passport, "GRA", 2) then
		TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este comando.", 5000)
		return
	end

	local Keyboard = vKEYBOARD.keySingle(source, "Passaporte do titular:", "")
	if not Keyboard or not Keyboard[1] or Keyboard[1] == "" then
		return
	end

	local targetPassport = parseInt(Keyboard[1])
	if not targetPassport or targetPassport <= 0 then
		TriggerClientEvent("Notify", source, "negado", "Passaporte inválido.", 5000)
		return
	end

	local targetIdentity = vRP.Identity(targetPassport)
	if not targetIdentity then
		TriggerClientEvent("Notify", source, "negado", "Passaporte não encontrado.", 5000)
		return
	end

	if not vRP.BreveUpsert(targetPassport, Passport) then
		TriggerClientEvent("Notify", source, "negado", "Não foi possível concluir o cadastro do brevê.", 5000)
		return
	end

	local targetName = targetIdentity["name"] .. " " .. targetIdentity["name2"]
	TriggerClientEvent("Notify", source, "sucesso", "Brevê cadastrado para <b>" .. targetName .. "</b> (ID " .. targetPassport .. "). Validade: <b>30 dias</b>.", 8000)

	local targetSource = vRP.Source(targetPassport)
	if targetSource then
		TriggerClientEvent("Notify", targetSource, "important", "Seu <b>brevê de piloto</b> foi cadastrado. Use a <b>Carteira de Piloto Brevê</b> no inventário para exibir os dados.", 10000)
	end
end)

RegisterCommand('bennys',function(source)
    local Passport = vRP.Passport(source)
    if (vRP.HasPermission(Passport, "Admin", 1) and vRP.HasGroup(Passport,"Admin", 1))  then
        TriggerClientEvent("nation:startTunning", source)
    end
end)
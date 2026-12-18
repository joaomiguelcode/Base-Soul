-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")

src = {}
vRPclient = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")
Tunnel.bindInterface("booster", src)

vCLIENT = module("vrp", "lib/Tunnel").getInterface("booster_client")

local ALQukNCcWKW9dF9h0GkPbarTW7PlrVu33t1gHZp9 = true
sync = false

local FormattedToken = ""
local enableDebug = false
local canOpen = true

Citizen.CreateThread(function()

	executeSql("ALTER TABLE "..cfg.userTable.." ADD COLUMN IF NOT EXISTS boosterCar VARCHAR(255)")
	executeSql("ALTER TABLE "..cfg.userTable.." ADD COLUMN IF NOT EXISTS boosterSince VARCHAR(255)")

    FormattedToken = "Bot "..infos.discordToken
	local guild = DiscordRequest("GET", "guilds/"..infos.idGuild, {})
	if guild.code == 200 then
		local data = json.decode(guild.data)
		print("Sistema sincronizado com "..data.name.." ("..data.id..")")
		sync = true
		carcount = 0
		for k, v in pairs (cfg.carros) do carcount = carcount + 1 end
		if carcount > 20 then
			print("Limite de carros excedido! Você só pode deixar até 20 carros na lista.")
			print("A interface foi bloqueada até que a lista seja corrigida.")
			canOpen = false
		end
	else
		sync = false
		print("Ocorreu um erro ao se sincronizar com discord, verifique a cfg. Erro: "..(guild.data or guild.code)) 
	end
end)

function debug(message)
	if enableDebug then
		print(message)
	end
end

function DiscordRequest(method, endpoint, jsondata)
    local data = nil
    PerformHttpRequest("https://discordapp.com/api/"..endpoint, function(errorCode, resultData, resultHeaders)
		data = {data=resultData, code=errorCode, headers=resultHeaders}
    end, method, #jsondata > 0 and json.encode(jsondata) or "", {["Content-Type"] = "application/json", ["Authorization"] = FormattedToken})

    while data == nil do
        Citizen.Wait(0)
    end
	
    return data
end

function GetRoles(user)
	local discordId = nil
	for _, id in ipairs(GetPlayerIdentifiers(user)) do
		if string.match(id, "discord:") then
			discordId = string.gsub(id, "discord:", "")
			debug("Found discord id: "..discordId)
			break
		end
	end

	if discordId then
		local endpoint = ("guilds/%s/members/%s"):format(infos.idGuild, discordId)
		local member = DiscordRequest("GET", endpoint, {})
		if member.code == 200 then
			local data = json.decode(member.data)
			local roles = data.roles
			local found = true
			return roles
		else
			debug("Um erro foi encontrado, provavelmente o membro não está no discord? Erro: "..member.data)
			return false
		end
	else
		debug("Erro ao encontrar identifiers")
		return false
	end
end

function IsRolePresent(user, role)
	local discordId = nil
	for _, id in ipairs(GetPlayerIdentifiers(user)) do
		if string.match(id, "discord:") then
			discordId = string.gsub(id, "discord:", "")
			debug("Discord encontrado: "..discordId)
			break
		end
	end

	local theRole = nil
	if type(role) == "number" then
		theRole = tostring(role)
	else
		theRole = cfg.role[role]
	end

	if discordId then
		local endpoint = ("guilds/%s/members/%s"):format(infos.idGuild, discordId)
		local member = DiscordRequest("GET", endpoint, {})
		if member.code == 200 then
			local data = json.decode(member.data)
			local roles = data.roles
			local found = true
			for i=1, #roles do
				if roles[i] == theRole then
					debug("Cargo encontrado")
					return true
				end
			end
			debug("O cargo não foi encontrado")
			return false
		else
			debug("Um erro foi encontrado, provavelmente o membro não está no discord? Erro: ")
			return false
		end
	else
		debug("Erro ao encontrar identifiers")
		return false
	end
end

function executeSql(query)
    local IsBusy = true
    local result = nil
    if cfg.sqlType == 'oxmysql' then
        if MySQL == nil then
            exports.oxmysql:execute(query, function(data)
                result = data
                IsBusy = false
            end)
        else
            MySQL.query(query, {}, function(data)
                result = data
                IsBusy = false
            end)
        end
    elseif cfg.sqlType == 'ghmattimysql' then
        exports.ghmattimysql:execute(query, {}, function(data)
            result = data
            IsBusy = false
        end)
    elseif cfg.sqlType == 'mysql-async' then
        MySQL.Async.fetchAll(query, {}, function(data)
            result = data
            IsBusy = false
        end)
    end
    while IsBusy do
        Citizen.Wait(0)
    end
    return result
end

function SendWebhookMessage(url,message)
	if url ~= nil and url ~= "" then
		PerformHttpRequest(url, function(err, text, headers) end, 'POST', json.encode({content = message}), { ['Content-Type'] = 'application/json' })
	end
end

function src.giveBoosterRewards(car, isKid)
	if not ALQukNCcWKW9dF9h0GkPbarTW7PlrVu33t1gHZp9 then return false end

	local source = source
	local Passport = cfg.getUserId(source)
	if not Passport then return false end

	local verify = vRP.Query("vehicles/selectVehicles", { Passport = Passport, vehicle = car })
	if not verify[1] then
		local plate = vRP.GeneratePlate()

		vRP._Query("vehicles/addVehicles", {
			Passport = Passport,
			vehicle = car,
			plate = plate,
			work = "false"
		})
	end

	if cfg.giveRewards(Passport, car, isKid) then
		executeSql("UPDATE "..cfg.userTable.." SET boosterCar = '"..car.."' WHERE "..cfg.userColumn.." = "..Passport)
		executeSql("UPDATE "..cfg.userTable.." SET boosterSince = '"..os.date('%d/%m/%Y %H:%M:%S').."' WHERE "..cfg.userColumn.." = "..Passport)
	end
end




function src.removeBoosterRewards(user_id)
	if not sync then return false end

	local source = cfg.getUserSource(user_id)
	if not source then return false end

	if cfg.hasBoosterPermission(user_id) then
		local hasRole = IsRolePresent(source, getBoosterRole())
		
		if not hasRole then
			Wait(5000)
			
			source = cfg.getUserSource(user_id)
			if not source then 
				return false 
			end
			
			hasRole = IsRolePresent(source, getBoosterRole())
			
			if not hasRole then
				local car = getBoosterCar(user_id)

				if car and car ~= "" then
					vRP._Query("vehicles/removeVehicles", {
						Passport = user_id,
						vehicle = car
					})

				exports["vrp"]:Embed("removerewards",
					"**Comando:** Booster Removido Automaticamente" ..
					"\n**Passaporte:** " .. user_id ..
					"\n**Veículo Removido:** " .. car ..
					"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S")
				)
				end

				cfg.removeRewards(user_id)
				executeSql("UPDATE "..cfg.userTable.." SET boosterCar = '' WHERE "..cfg.userColumn.." = "..user_id)
				executeSql("UPDATE "..cfg.userTable.." SET boosterSince = '' WHERE "..cfg.userColumn.." = "..user_id)

				return true
			else
				return false
			end
		else
			return false
		end
	end

	return false
end


function getBoosterRole()
	for k, v in pairs(cfg.role) do
		return k
	end
end

function getBoosterCar(user_id)
	local result = executeSql("SELECT * FROM "..cfg.userTable.." WHERE "..cfg.userColumn.." = "..user_id)
	if result[1].boosterCar ~= nil then
		return result[1].boosterCar
	end
end

function getBoosterSince(user_id)
	local result = executeSql("SELECT * FROM "..cfg.userTable.." WHERE "..cfg.userColumn.." = "..user_id)
	if result[1].boosterSince ~= nil and result[1].boosterSince ~= "" then
		return "Booster desde: "..result[1].boosterSince
	else
		return "Você ainda não possui um booster ativo!"
	end
end

RegisterCommand('booster', function(source, args, rawCommand)
	if not canOpen then return end
	if not ALQukNCcWKW9dF9h0GkPbarTW7PlrVu33t1gHZp9 then return false end
	if not sync then return false end
	local source = source
	local user_id = cfg.getUserId(source)
	local x,y,z = vCLIENT.getPosition(source)
    if user_id then
		if IsRolePresent(source, getBoosterRole()) then
			local titulo = cfg.lang.titulo:gsub("@jogador", cfg.getAllName(user_id))
			cfg.lang.titulo = titulo
			TriggerClientEvent("OpenBoostNui", source, cfg.hasBoosterPermission(user_id), cfg.lang, getBoosterSince(user_id))
		else
			TriggerClientEvent("Notify",source,"vermelho","Você não possui booster em nosso discord!",5000)
		end
    end
end)

RegisterCommand('resetbooster', function(source, args, rawCommand)
    local source = source
    local adminPassport = cfg.getUserId(source)
    
    if not adminPassport then return end
    
    if not vRP.HasPermission(adminPassport, "Admin", 4) then
        TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este comando.", 5000)
        return
    end
    
    if not args[1] then
        TriggerClientEvent("Notify", source, "aviso", "Use: /resetbooster [id]", 5000)
        return
    end
    
    local targetId = parseInt(args[1])
    local targetSource = cfg.getUserSource(targetId)
    
    if not targetSource then
        TriggerClientEvent("Notify", source, "negado", "Jogador <b>" .. targetId .. "</b> não encontrado ou offline.", 5000)
        return
    end
    
    local boosterCar = getBoosterCar(targetId)
    local boosterSince = executeSql("SELECT boosterSince FROM " .. cfg.userTable .. " WHERE " .. cfg.userColumn .. " = " .. targetId)
    local sinceDateFormatted = (boosterSince[1] and boosterSince[1].boosterSince ~= "") and boosterSince[1].boosterSince or "Nunca resgatado"
    
    if boosterCar and boosterCar ~= "" then
        vRP._Query("vehicles/removeVehicles", {
            Passport = targetId,
            vehicle = boosterCar
        })
    end
    
    cfg.removeRewards(targetId)
    
    executeSql("UPDATE " .. cfg.userTable .. " SET boosterCar = '' WHERE " .. cfg.userColumn .. " = " .. targetId)
    executeSql("UPDATE " .. cfg.userTable .. " SET boosterSince = '' WHERE " .. cfg.userColumn .. " = " .. targetId)
    
    TriggerClientEvent("Notify", source, "sucesso", "Booster do jogador <b>" .. targetId .. "</b> foi resetado com sucesso!", 5000)
    TriggerClientEvent("Notify", targetSource, "aviso", "Seu booster foi resetado por um staff. Você pode resgatar novamente usando /booster", 7000)
    
    local x, y, z = vCLIENT.getPosition(source)
    exports["vrp"]:Embed("resetbooster",
        "**Admin:** " .. adminPassport ..
        "\n**Comando:** resetbooster" ..
        "\n**Alvo:** " .. targetId ..
        "\n**Nome Alvo:** " .. cfg.getAllName(targetId) ..
        "\n**Veículo Removido:** " .. (boosterCar or "Nenhum") ..
        "\n**Booster Desde:** " .. sinceDateFormatted ..
        "\n**Local:** " .. x .. ", " .. y .. ", " .. z ..
        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S")
    )
end)

local machineGlobal = {}
local robberyOngoing = false
local moneyHeist = {}
local contadorJoalheria = 0
local inRoubo = {}
local MachineID = {}
local TimeBonusEnabled = false

function applyTimeBonus(valor)
	if not TimeBonusEnabled then
		return valor
	end
	
	local timestamp = os.time()
	local brasiliaOffset = -3 * 3600 
	local brasiliaTime = timestamp + brasiliaOffset
	local hour = tonumber(os.date("!%H", brasiliaTime))
	
	if hour >= 6 and hour < 18 then
		return math.floor(valor * 1.5)
	end
	return valor
end

function lib.startMachine(id,roubo,x,y,z)
	local source = source
	local user_id = getUserId(source)
	if user_id then
		local playerBucket = GetPlayerRoutingBucket(source)
		if playerBucket ~= 0 then
			notify(source,"negado","Você não pode roubar enquanto estiver em uma dimensão diferente.",5000)
			return false
		end

		if config.roubos[roubo] then
			local _,copAmount = getNumPolice()
			if parseInt(copAmount) < parseInt(config.roubos[roubo].qtdPolice) then
				notify(source,"alert","Policia insuficiente no momento.",5000)
				return false
			elseif Player(source)["state"]["Punicao2"] then
				notify(source,"important","Você está impedido de fazer assalto.",5000)
				return false
			elseif GlobalState["Roubos:block"] then
				notify(source,"important","Não e possivel fazer ação agora, espere o RR.",5000)
				return false
			elseif parseInt(machineGlobal[roubo]) > 0 then
				notify(source,"important","Aguarde "..getTimers(parseInt(machineGlobal[roubo])),5000)
				return false
			elseif parseInt(machineGlobal[id]) > 0 then
				notify(source,"important","Aguarde "..getTimers(parseInt(machineGlobal[id])),5000)
				return false
			else
				if roubo == "registradora" or roubo == "atm" then
					machineGlobal[id] = parseInt(config.roubos[roubo].cooldown)
                    MachineID[user_id] = id
				else
					machineGlobal[roubo] = parseInt(config.roubos[roubo].cooldown)
				end

				searchTimer(user_id,parseInt(config.roubos[roubo].procurado))
				callPolice(source,roubo,x,y,z)

				if config.roubos[roubo]['item'] then
					tryGetInventoryItem(user_id,config.roubos[roubo]['item'],1,true)
				end
                
                if config.roubos[roubo]['extra'] ~= nil then
                    extraItem(user_id,roubo)
                end
                
				return true
			end
		end
	end
	return false
end

function lib.checkitens(roubo)
	local source = source
	local user_id = getUserId(source)
	local item = config.roubos[roubo]['item'] or nil
	if user_id then
		if item then
			if getInventoryItemAmount(user_id,item) >= 1 then
				return true
			else
				notify(source,"alert","Precisa do item <b>"..item.."</b>",5000)
				return false	
			end
		else
			return true		
		end
	end
	return false
end

function lib.startJoalheria(id,roubo,x,y,z)
	local source = source
	local user_id = getUserId(source)
	if user_id then
		local playerBucket = GetPlayerRoutingBucket(source)
		if playerBucket ~= 0 then
			notify(source,"negado","Você não pode roubar enquanto estiver em uma dimensão diferente.",5000)
			return false
		end

		if parseInt(machineGlobal[id]) > 0 then
			notify(source,"important","Aguarde "..getTimers(parseInt(machineGlobal[id])),5000)
			return false
		else
			machineGlobal[id] = parseInt(config.roubos[roubo].cooldown)
			return true
		end
	end
	return false
end

function lib.startJoalheriaC()
	local source = source
	local user_id = getUserId(source)
	if user_id then
		notify(source,"success","Sistema de Segurança Desligado.",5000)
		contadorJoalheria = 1800
		
		local players = vRP.Players()
		for Passport, Sources in pairs(players) do
			lib.joalheriaAtivador(Sources,true)
			Wait(50)
		end
	end
end

function callPolice(source,roubo,x,y,z)
	local source = source
	local user_id = getUserId(source)
    if user_id then
        -- local name = getName(user_id)
        local group = vRP.GetUserType(user_id,"Work") or "Sem Group"
		local coordText = string.format("%.2f, %.2f, %.2f", x, y, z)
		exports["vrp"]:Embed("atmRobbery",
			"**ID:** " .. user_id ..
			"\n**Group:** " .. group ..
			"\n**Roubo:** " .. roubo ..
			"\n**CDS:** " .. coordText ..
			os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S"),
		0xa3c846)
        if roubo == "registradora" then
            local random = math.random(1,100)
            if random <= 10 then
                return
            end
        end
        PlayAudio(source,'alarm',0.7)
        local Service, copAmount = getNumPolice()
        for Passports,Sources in pairs(Service) do
            async(function()
                TriggerClientEvent("NotifyPush",Sources,{ code = 31, title = "Roubo de Caixa", x = x, y = y, z = z,time = "Recebido às "..os.date("%H:%M"), blipColor = 44 })
            end)
        end
    end
end

function lib.stopMachine(roubo,x,y,z)
	local source = source
	if source then
        if config.roubos[roubo] then
            local max = config.roubos[roubo].max
            local min = config.roubos[roubo].min
            
            local totalAmount = parseInt(math.random(min,max))
            totalAmount = applyTimeBonus(totalAmount)
            TriggerEvent("inventory:CreateDrop", source, config.item_recompensa, totalAmount, x, y, z - 1)
        end
	end
end


function lib.payment(roubo,x,y,z)
	local source = source
	local user_id = getUserId(source)
	if user_id then
        local id = MachineID[user_id] or ""
        local machine = ""
        if roubo == "registradora" then
            machine = ":registradora-"..id
        elseif roubo == "atm" then
            machine = ":atm-"..id
        end
        if id == "" then machine = "" end
		
        if exports["cerberus"]:SafeEvent(source, "roubos:payment", { data = machine.."-"..roubo, time = 10 }) then
            return
        end
		
        if not PlayerValidade(source, roubo) then return end

        local Service, copAmount = getNumPolice()
        local random = math.random(config.roubos[roubo].min,config.roubos[roubo].max)
        local valor = parseInt((random/config.roubos[roubo].time) + parseInt(copAmount * 20))
        valor = applyTimeBonus(valor)

        local bonus = 1.0
        local hasMetafury = false
        local valorBase = valor
        if roubo == "atm" then
            hasMetafury = exports.robberys:HasMetafury(source)
            if hasMetafury then
                bonus = 1.05
            end
        end
        
        valor = math.floor(valor * bonus)
        
        if hasMetafury then
            local bonusAmount = valor - valorBase
            TriggerClientEvent("Notify", source, "sucesso", "Você recebeu <b>$"..bonusAmount.."</b> em bônus por estar sob efeito do <b>Metafury</b>.", 5000)
        end
        
        TriggerEvent("inventory:CreateDrop", source, config.item_recompensa, valor, x, y, z - 1)
        
        if id then
            MachineID[user_id] = nil
        end
	end
end

Citizen.CreateThread(function()
	while true do
		for k,v in pairs(machineGlobal) do
			if parseInt(machineGlobal[k]) > 0 then
				machineGlobal[k] = parseInt(machineGlobal[k]) - 1
			end
			if v == 0 then
				machineGlobal[k] = nil
			end
		end
		if contadorJoalheria > 0 then
			contadorJoalheria = contadorJoalheria - 1
			if contadorJoalheria == 0 then
				local players = vRP.Players()
				for Passport, Sources in pairs(players) do
					lib.joalheriaAtivador(Sources,false)
					Wait(50)
				end
			end
		end
		Citizen.Wait(1000)
	end
end)

function lib.StartBankRobbery(bankId)
	local source = source
	local user_id = getUserId(source)
	if user_id then
		local playerBucket = GetPlayerRoutingBucket(source)
		if playerBucket ~= 0 then
			notify(source,"negado","Você não pode roubar enquanto estiver em uma dimensão diferente.",5000)
			return false
		end

		local name = getName(user_id)
		local x,y,z = lib.getPosition(source)
		robberyOngoing = true
		local players = vRP.Players()
		for Passport, Sources in pairs(players) do
			TriggerClientEvent("q_roubos:openDoor",Sources,bankId)
			TriggerClientEvent("q_roubos:startRobbery",Sources,bankId,robberyOngoing)
			Wait(50)
		end
		callPolice(source,bankId,x,y,z)
		local coordText = string.format("%.2f, %.2f, %.2f", x, y, z)
		exports["vrp"]:Embed("atmRobbery",
			"**ID:** " .. user_id ..
			"\n**Nome:** " .. name ..
			"\n**Roubo:** " .. bankId ..
			"\n**CDS:** " .. coordText ..
			os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S"),
		0xa3c846)
	end
end

function lib.EndBankRobbery(bankId)
	local players = vRP.Players()
	for Passport, Sources in pairs(players) do
		TriggerClientEvent("q_roubos:endRobbery",Sources,bankId)
		Wait(50)
	end
end

function lib.ResetMoney(bankId)
	moneyHeist[bankId] = nil
end

function lib.CheckPayment(bankId)
	local source = source
    local user_id = getUserId(source)
    if user_id then
        if config.roubos[bankId] then
            if exports["cerberus"]:SafeEvent(source, "roubos:CheckPayment", { data = bankId, time = 10 }) then
                return
            end

            if not PlayerValidade(source,bankId) then return end

            if parseInt(moneyHeist[bankId]) <= parseInt(config.roubos[bankId].Money) then
                local cashRecieved = math.random(5500,8000)
                cashRecieved = applyTimeBonus(cashRecieved)
                moneyHeist[bankId] = parseInt(moneyHeist[bankId]) + cashRecieved
                giveInventoryItem(user_id,config.item_recompensa,cashRecieved,true)
            else
                TriggerClientEvent("q_roubos:deleteEntity",source)
                notify(source,"alert","O cofre está vazio.")
            end
        end
    end
end

function lib.CheckPolice(bankId)
    local source = source
    local user_id = getUserId(source)
    if user_id then
        local Service, copAmount = getNumPolice()
        if copAmount <= parseInt(config.roubos[bankId].qtdPolice) then
            notify(source,"alert","Número insuficiente de policiais no momento.",8000)
            return false
        elseif parseInt(machineGlobal[bankId]) > 0 then
            notify(source,"important","Os cofres estão vazios, aguarde <b>"..getTimers(parseInt(machineGlobal[bankId])).." segundos</b> até que os civis efetuem depositos.",8000)
            return false
        end
    end
    return true
end

function lib.stopJoalheria()
	local source = source
	local user_id = getUserId(source)
	if user_id then
        if config.roubos["joalheria"] then
            local table = config.roubos["joalheria"]
            local random = math.random(#table.itens)
            local random2 = math.random(table.min,table.max)
            random2 = applyTimeBonus(random2)
            giveInventoryItem(user_id,table.itens[random],random2,true)
        end
	end
end

function getTimers(seconds)
	local days = math.floor(seconds/86400)
	seconds = seconds - days * 86400
	local hours = math.floor(seconds/3600)
	seconds = seconds - hours * 3600
	local minutes = math.floor(seconds/60)
	seconds = seconds - minutes * 60

	if days > 0 then
		return string.format("%d Dias, %d Horas, %d Minutos é %d Segundos",days,hours,minutes,seconds)
	elseif hours > 0 then
		return string.format("%d Horas,%d Minutos é %d Segundos",hours,minutes,seconds)
	elseif minutes > 0 then
		return string.format("%d Minutos é %d Segundos",minutes,seconds)
	elseif seconds > 0 then
		return string.format("%d Segundos",seconds)
	end
end

function extraItem(user_id,bank)
    if user_id then
        local extra = config.roubos[bank].extra or nil
        if extra then
            for k,v in pairs(extra) do 
                giveInventoryItem(user_id,spawnName(v.item),v.qtd,true)
            end
        end
    end
end


function PlayerValidade(source,roubo)
    local x,y,z = lib.getPosition(source)
    for _,v in pairs(config.locs) do
        if v.roubo == roubo then
            if #(vector3(x,y,z) - vector3(v.x,v.y,v.z)) < 10.0 then
                return true
            end
        end
    end
    local user_id = getUserId(source)
    if user_id then
        print("[ROUBOS] Player não está no local do roubo ID: "..user_id.." Pos:"..x..","..y..","..z)
		local coordText = string.format("%.2f, %.2f, %.2f", x, y, z)
		exports["vrp"]:Embed("atmExploit",
			"**ID:** " .. user_id ..
			"\n**Mensagem:** Player não está no local do roubo." ..
			"\n**CDS:** " .. coordText ..
			os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S"),
		0xff0000)
    end
    return false
end




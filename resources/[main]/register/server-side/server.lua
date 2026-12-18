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
cRP = {}
Tunnel.bindInterface("register",cRP)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local boxTimers = {}
local playerRobberyCooldown = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- APPLYTIMERS
-----------------------------------------------------------------------------------------------------------------------------------------
function cRP.applyTimers(boxId)
	local source = source
	local user_id = vRP.getUserId(source)
	if user_id then
		local playerBucket = GetPlayerRoutingBucket(source)
		if playerBucket ~= 0 then
			TriggerClientEvent("Notify",source,"negado","Você não pode roubar enquanto estiver em uma dimensão diferente.",5000)
			return false
		end

		local cooldownEnd = playerRobberyCooldown[user_id]
		if cooldownEnd and os.time() < cooldownEnd then
			local remaining = cooldownEnd - os.time()
			TriggerClientEvent("Notify",source,"importante","Aguarde " .. remaining .. " segundos para roubar outra caixa.",5000)
			return false
		end

		if boxTimers[boxId] and os.time() < boxTimers[boxId] then
			TriggerClientEvent("Notify",source,"importante","Esta caixa registradora está indisponível no momento.",5000)
			return false
		end

		local grampoAmount = vRP.getInventoryItemAmount(user_id, "grampo")
		if type(grampoAmount) == "table" then
			grampoAmount = grampoAmount[1]
		end
		
		if grampoAmount <= 0 then
			TriggerClientEvent("Notify",source,"negado","Você precisa de um grampo para roubar esta caixa registradora.",5000)
			return false
		end

		if vRP.tryGetInventoryItem(user_id, "grampo", 1, true) then
			if GetResourceState('snt-policetests') == 'started' then
				pcall(function()
					exports['snt-policetests']:setCharacterResidueTime(user_id,'residue')
				end)
			end
			
			startBox(boxId,source)
			return true
		else
			TriggerClientEvent("Notify",source,"negado","Erro ao usar o grampo.",5000)
			return false
		end
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- STARTBOX
-----------------------------------------------------------------------------------------------------------------------------------------
function startBox(boxId, source)
	boxTimers[boxId] = os.time() + 1200

	local ped = GetPlayerPed(source)
	local coords = GetEntityCoords(ped)
	TriggerClientEvent("player:applyGsr", source)

	local policeResult = vRP.NumPermission("Police", nil, true)
	if policeResult and type(policeResult) == "table" then
		for k, v in pairs(policeResult) do
			async(function()
				vRPC._playSound(v, "ATM_WINDOW", "HUD_FRONTEND_DEFAULT_SOUNDSET")
				TriggerClientEvent("NotifyPush", v, { code = 20, title = "Caixa Registradora", x = coords["x"], y = coords["y"], z = coords["z"], criminal = "Alarme de segurança", time = "Recebido às " .. os.date("%H:%M"), blipColor = 16 })
			end)
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PAYMENTMETHOD
-----------------------------------------------------------------------------------------------------------------------------------------
function cRP.paymentMethod(shopId, locate)
    local source = source
    local user_id = vRP.getUserId(source)
    if user_id then
		if exports["cerberus"]:SafeEvent(source, "register:paymentMethod", { data = "Roubo: "..tostring(shopId)..":"..tostring(locate), time = 30, checkPosition = true }) then
            return
        end

        -- if boxTimers[shopId] and os.time() < boxTimers[shopId] then
		-- 	TriggerClientEvent("Notify",source,"importante","Esta caixa registradora está indisponível no momento.",5000)
		-- 	return false
		-- end

        local randPrice = math.random(12000,14000)

        local bonus = 1.0
        local hasMetafury = exports.robberys:HasMetafury(source)
        if hasMetafury then
            bonus = 1.05
        end

        local finalPayment = math.floor(randPrice * bonus)
        
        if hasMetafury then
            local bonusAmount = finalPayment - randPrice
            TriggerClientEvent("Notify", source, "sucesso", "Você recebeu <b>$"..bonusAmount.."</b> em bônus por estar sob efeito do <b>Metafury</b>.", 5000)
        end

        -- vRP._UpgradeStress(user_id,3)
        -- TriggerEvent("Wanted",source,user_id,30)
        vRP._GenerateItem(user_id,"dollars2",finalPayment,true)

        local identity = vRP.Identity(user_id)
        if identity and identity["locate"] and identity["locate"] ~= locate then
            vRP._GenerateItem(user_id,"dollars2",math.floor(finalPayment * 0.1),true)
        end

        playerRobberyCooldown[user_id] = os.time() + 45
    end
end

AddEventHandler("playerDropped", function()
    local source = source
    local user_id = vRP.getUserId(source)
    if user_id then
        playerRobberyCooldown[user_id] = nil
    end
end)
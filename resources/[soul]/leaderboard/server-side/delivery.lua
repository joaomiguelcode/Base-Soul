-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- GET REWARDS
-----------------------------------------------------------------------------------------------------------------------------------------
deliveryReward = function(source, reward_index)
	local source = source
	local Passport = vRP.Passport(source) 
	if Passport then
		-- [ GET USERS STATUS ] ----------------------------
		local response = vRP.Query('time_counter/get_time', { id = Passport })
		local reward_status = json.decode(response[1].rewards) or {}

		if reward_status[reward_index] then 
			TriggerClientEvent("Leaderboard:CloseInterface", source)
			return false 
		end

		-- [ DELIVERY ITEMS ] ----------------------------
		if (response[1].played_time) >= config.rewards[reward_index].played_hour then
			-- [ SET STATUS REWARDS ] ----------------------------
			reward_status[reward_index] = reward_index
			vRP._Query('time_counter/set_status_rewards', { index = json.encode(reward_status), id = Passport })

			-- [ SET MONEYBANK ] ----------------------------
			if config.rewards[reward_index].set_money then 
				vRP._GiveBank(Passport,config.rewards[reward_index].set_money,"Private")
			end

			-- [ GET INVENTORY ITEMS REWARDS ] ----------------------------
			for k,v in pairs(config.rewards[reward_index].Items) do
				vRP._GenerateItem(Passport,v.index,v.amount,true)
			end

			-- [ SET VEHICLES USER ] ----------------------------
			for k,v in pairs(config.rewards[reward_index].car_list) do
				vRP._Query("vehicles/addVehicles",{ Passport = Passport, vehicle = v.spawn_car, plate = vRP.GeneratePlate(), work = tostring(false) })
			end

			if config.webhook ~= "" then
				local identity = vRP.Identity(Passport)
				SendWebhookMessage(config.webhook,"```ini\n[ID]: "..Passport.." "..identity.name.." "..identity.name2.." \n[RESGATOU A RECOMPENSA]: "..reward_index.." "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
			end
			

			if _G.invalidateCache then
				_G.invalidateCache()
			end

			CreateThread(function()
				TriggerClientEvent("Leaderboard:RefreshInterface", source)
				TriggerClientEvent("Leaderboard:CloseInterface", source)
			end)
		else
			TriggerClientEvent("Leaderboard:CloseInterface", source)
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- WEBHOOK
-----------------------------------------------------------------------------------------------------------------------------------------
SendWebhookMessage = function(webhook,message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({content = message}), { ['Content-Type'] = 'application/json' })
	end
end
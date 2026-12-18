CreateThread(function()

	-----------------------------------------------------------------------------------------------------------------------------------------
	-- VRP
	-----------------------------------------------------------------------------------------------------------------------------------------
	local Proxy = module("vrp","lib/Proxy")
	local Tunnel = module("vrp","lib/Tunnel")
	vRP = Proxy.getInterface("vRP")
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- CONNECTION
	-----------------------------------------------------------------------------------------------------------------------------------------
	hvSERVER = {}
	Tunnel.bindInterface("leaderboard",hvSERVER)
	hvCLIENT = Tunnel.getInterface("leaderboard")
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- VARIABLES ARRAY
	-----------------------------------------------------------------------------------------------------------------------------------------
	local current_time = {}
	local time_played = {}
	local player_id = {}
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- CACHE SYSTEM
	-----------------------------------------------------------------------------------------------------------------------------------------
	local cache_players = nil
	local cache_players_time = 0
	local cache_user_stats = {}
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- WEBHOOK
	-----------------------------------------------------------------------------------------------------------------------------------------
	function SendWebhookMessage(webhook,message)
		if webhook ~= nil and webhook ~= "" then
			PerformHttpRequest(webhook, function(err, text, headers) end, "POST", json.encode({content = message}), { ["Content-Type"] = "application/json" })
		end
	end
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- START COUNTER
	-----------------------------------------------------------------------------------------------------------------------------------------
	CreateThread(function()
		local currentTime = os.time()
		for k,v in pairs(vRP.Players()) do
			player_id[parseInt(v)] = k 
			local response = vRP.Query("time_counter/get_time", { id = k })
			time_played[k] = response[1].played_time
			current_time[k] = currentTime
		end 
	end)
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- COUNTER INIT
	-----------------------------------------------------------------------------------------------------------------------------------------
	AddEventHandler("Connect",function(Passport,source)
		local source = source
		player_id[parseInt(source)] = Passport 
		local response = vRP.Query("time_counter/get_time", { id = Passport })
		time_played[Passport] = response[1].played_time
		current_time[Passport] = os.time()
	end)
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- COUNTER STOP
	-----------------------------------------------------------------------------------------------------------------------------------------
	AddEventHandler("playerDropped",function(reason)
		local Passport = player_id[parseInt(source)]
		if Passport and time_played[Passport] then 
			time_played[Passport] = time_played[Passport] + (os.time() - current_time[Passport])
			vRP._Query("time_counter/set_time", { time = time_played[Passport], id = Passport })
			time_played[Passport] = nil
			current_time[Passport] = nil
			invalidateCache()
		end
	end)
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- SAVE TIME
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- INVALIDATE CACHE
	-----------------------------------------------------------------------------------------------------------------------------------------
	function invalidateCache()
		cache_players = nil
		cache_players_time = 0
		cache_user_stats = {}
	end

	_G.invalidateCache = invalidateCache
	
	--[[ function save_timePlayed()
		local time_now = os.time()
		for k,v in pairs(time_played) do
			if time_played[k] then 
				time_played[k] = time_played[k] + (time_now - current_time[k])
				current_time[k] = time_now
				vRP._Query("time_counter/set_time", { time = time_played[k], id = k })
			end
		end
		invalidateCache()
		SetTimeout((config.timeSave*1000),save_timePlayed)
	end
	-- [ Recursiva ] --
	async(function()
		save_timePlayed()
	end) ]]
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- GET STATUS
	-----------------------------------------------------------------------------------------------------------------------------------------
	function hvSERVER.getPlayers()
		local currentTime = os.time()
		
		if cache_players and (currentTime - cache_players_time) < config.cacheTime then
			for k,v in pairs(cache_players) do
				if vRP.Source(parseInt(v.user_id)) then
					v.status = "online"
				else
					v.status = "offline"
				end
			end
			return cache_players
		end
		
		local response = vRP.Query("time_counter/get_all_time")
		for k,v in pairs(response) do
			if vRP.Source(parseInt(v.user_id)) then
				v.status = "online"
			else
				v.status = "offline"
			end
		end
		
		cache_players = response
		cache_players_time = currentTime
		
		return response
	end
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- GET USER ESTATICS
	-----------------------------------------------------------------------------------------------------------------------------------------
	function hvSERVER.getUserStats()
		local source = source
		local Passport = vRP.Passport(source)
		if not Passport then 
			return 
		end
		
		local currentTime = os.time()
		
		if cache_user_stats[Passport] and (currentTime - cache_user_stats[Passport].time) < config.cacheTime then
			local cached = cache_user_stats[Passport]
			return cached.data, cached.position, time_played[Passport] or cached.data.played_time
		end

		local response = vRP.Query("time_counter/get_user_time", { id = Passport })
		if not response or #response == 0 then
			return 
		end
		
		local userData = response[1]
		local positionResponse = vRP.Query("time_counter/get_user_position", { id = Passport })
		local position = positionResponse[1] and positionResponse[1].position or 1
		
		cache_user_stats[Passport] = {
			data = userData,
			position = position,
			time = currentTime
		}
		
		return userData, position, time_played[Passport] or userData.played_time
	end
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- GET PLAYER REWARDS
	-----------------------------------------------------------------------------------------------------------------------------------------
	function hvSERVER.getReward(timeReward)
		local source = source

		local reward_index = 0
		for k,v in pairs(config["rewards"]) do 
			local timeRewards = timeReward * 3600
			if v.played_hour == timeRewards then 
				reward_index = k 
			end
		end

		if reward_index == 0 then 
			return 
		end
		
		deliveryReward(source,reward_index)
	end
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- GROUP MANAGMENT COMMAND
	-----------------------------------------------------------------------------------------------------------------------------------------
	RegisterCommand('resetleader',function(source,args)
		local source = source
		local Passport = vRP.Passport(source)
		if vRP.HasGroup(Passport,"Admin", 1) and args[1] then 
			if args[1] == "all" then
				local resp = vRP.Request(source,"Você tem certeza que deseja resetar o tempo de todos os IDs?",30)
				if resp then
					vRP._Query("time_counter/reset_all")
					for k,v in pairs(time_played) do
						time_played[k] = 0
						current_time[k] = os.time()
					end

					invalidateCache()
					
					
					TriggerClientEvent("Leaderboard:UpdateData",-1)
					
					TriggerClientEvent("Notify",source,"sucesso","Você resetou o tempo de todos os IDs",8000)
				end
			else
				local resp = vRP.Request(source,"Você deseja resetar o tempo do ID ["..parseInt(args[1]).."]",30)
				if resp then
					local targetPassport = parseInt(args[1])
					
					vRP._Query("time_counter/reset_user", { id = targetPassport })
					
					if time_played[targetPassport] then
						time_played[targetPassport] = 0
						current_time[targetPassport] = os.time()
					end

					invalidateCache()
					
					
					TriggerClientEvent("Leaderboard:UpdateData",-1)
					
					TriggerClientEvent("Notify",source,"sucesso","Você resetou o tempo do ID ["..targetPassport.."]",8000)
				end
			end
		end
	end)
end)
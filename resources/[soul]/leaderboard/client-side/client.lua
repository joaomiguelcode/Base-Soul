
CreateThread(function()
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- VRP
	-----------------------------------------------------------------------------------------------------------------------------------------
	local Tunnel = module('vrp','lib/Tunnel')
	local Proxy = module("vrp","lib/Proxy")
	vRP = Proxy.getInterface("vRP")
	
	hvSERVER = Tunnel.getInterface("leaderboard")
	Wait(1000)
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- CONNECTION
	-----------------------------------------------------------------------------------------------------------------------------------------
	hvCLIENT = {}
	Tunnel.bindInterface('leaderboard', hvCLIENT)
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- STORAGE
	-----------------------------------------------------------------------------------------------------------------------------------------
	local user_current_time = 0
	local total_time = 0
	local open_nui = false
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- GROUP MANAGMENT COMMAND
	-----------------------------------------------------------------------------------------------------------------------------------------
	RegisterCommand('leaderboard',function(source,args)
		-- TransitionToBlurred(1000)
		SetNuiFocus(true,true)
		SetCursorLocation(0.5,0.5)
		SendNUIMessage({ action = "setVisible", data = true })
	end)
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- GROUP CLOSE
	-----------------------------------------------------------------------------------------------------------------------------------------
	RegisterNUICallback("timeClose",function()
		-- TransitionFromBlurred(1000)
		SetNuiFocus(false,false)
		SetCursorLocation(0.5,0.5)
		SendNUIMessage({ 
			action = "hideMenu"
		})
	end)
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- GET REWARDS
	-----------------------------------------------------------------------------------------------------------------------------------------
	RegisterNUICallback("getRewards",function(data,cb)
		cb({ config.rewards })
	end)
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- GET IMAGES URL
	-----------------------------------------------------------------------------------------------------------------------------------------
	RegisterNUICallback("getImagesURL",function(data,cb)
		cb({ url = "http://images.soulrpgg.com.br/soulimages/newImages" })
	end) 
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- GET REWARDS
	-----------------------------------------------------------------------------------------------------------------------------------------
	RegisterNUICallback("UserGetRewards",function(data,cb)
		hvSERVER._getReward(data.index)
		cb('ok')
	end) 
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- CHANGE STATS CURRENT
	-----------------------------------------------------------------------------------------------------------------------------------------
	RegisterNUICallback("changeStatsCurrent",function(data,cb)
		open_nui = not open_nui
	end) 
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- CURRENT TIME PLAYED
	-----------------------------------------------------------------------------------------------------------------------------------------
	CreateThread(function()
		while true do
			Citizen.Wait(60000)
			user_current_time = user_current_time + 60
		end
	end)
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- GET PLAYER LIST
	-----------------------------------------------------------------------------------------------------------------------------------------
	RegisterNUICallback("hideFrame", function(data,cb)
		-- TransitionFromBlurred(1000)
		SetNuiFocus(false,false)
	end)
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- GET PLAYER LIST
	-----------------------------------------------------------------------------------------------------------------------------------------
	RegisterNUICallback("getList", function(data,cb)
		local response = hvSERVER.getPlayers()
		if not response then 
			return 
		end
		
		
		local responseIndexes = {}
		for k,v in pairs(response) do 

			local time = v.played_time
			local hours = math.floor(time / 3600)
			local remainingSeconds = time % 3600 
			local minutes = math.floor(remainingSeconds / 60) 
			local timeString = string.format("%02d:%02d", hours, minutes)

			if timeString ~= "00:00" then
				table.insert(responseIndexes,{ 
					user_id = v.user_id, 
					time= timeString, 
					isOnline = v.status, 
					isTheBest= (k == 1 and true ) or false, 
					name = v.name.." "..v.firstname,
				})
			end
		end

		cb(responseIndexes)
	end)
	-----------------------------------------------------------------------------------------------------------------------------------------
	-- GET USER INFO
	-----------------------------------------------------------------------------------------------------------------------------------------
	RegisterNUICallback("getInfos", function(data, cb)
		local response, position, time = hvSERVER.getUserStats()
		if not response then 
			return 
		end
		
		if total_time == 0 then 
			total_time = time 
		end
		
		local timeToUi = total_time + user_current_time

		local hours = math.floor(timeToUi / 3600)
		local remainingSeconds = timeToUi % 3600 
		local minutes = math.floor(remainingSeconds / 60)
		local seconds = remainingSeconds % 60 

		cb({
			pos = position,
			hours = hours,
			minutes = minutes,
			seconds = seconds,
			name = response.name.." "..response.name2,
			user_id = response.id
		})
	end)

	
	RegisterNUICallback('setRewards', function(data,cb)
		local sendToInterface = {}
		local query = hvSERVER.getUserStats()
		local rewards = json.decode(query.rewards) or {}


		for k,v in pairs(config["rewards"]) do 
			sendToInterface[k] = { Items = v.Items, car_list = v.car_list, Progress = { hours = (v.played_hour / 3600), progress = parseInt(((total_time + user_current_time) / v.played_hour) * 100), isRewarded = (rewards[k]) or false  } }
		end
		
		cb(sendToInterface)
	end)

    RegisterNUICallback("reedemItems",function(data,cb)
		hvSERVER._getReward(data.hours)
		cb('ok')
	end)
	
	RegisterNetEvent("Leaderboard:CloseInterface",function()
		SendNUIMessage({ action = "setVisible", data = false })
		SetNuiFocus(false,false)
		-- TransitionFromBlurred(1000)
	end)
	
	RegisterNetEvent("Leaderboard:RefreshInterface",function()
		SendNUIMessage({ action = "updateData" })
	end)

	RegisterNetEvent("Leaderboard:UpdateData",function()
		total_time = 0
		user_current_time = 0
		SendNUIMessage({ action = "updateData" })
	end)
end)




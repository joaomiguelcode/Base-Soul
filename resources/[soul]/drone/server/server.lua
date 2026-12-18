-- VRP Framework Integration
if Config.UseVRP then
	local Tunnel = module("vrp", "lib/Tunnel")
	local Proxy = module("vrp", "lib/Proxy")
	vRP = Proxy.getInterface("vRP")
	vRPclient = Tunnel.getInterface("vRP","vRP")
end

if Config.Framework == "qbcore" then
	QBCore = exports[Config.QBCoreName]:GetCoreObject()
	
	QBCore.Functions.CreateUseableItem("drone", function(source, item)
		local src = source
		TriggerClientEvent('dz-drone:client:InitiateDrone', src)
	end)
	
	QBCore.Functions.CreateUseableItem("drone_lspd", function(source, item)
		local src = source
		local Player = QBCore.Functions.GetPlayer(src)
		if (Player.PlayerData.job.name == "police") or (Player.PlayerData.job.name == "sheriff") then
			TriggerClientEvent('dz-drone:client:InitiateDroneLSPD', src)
		else
			TriggerClientEvent('dz-drone:client:Notify', src, 'You\'re not authorised to use this drone', 2)
		end
	end)
elseif Config.Framework == "esx" then
	if Config.IsESXLegacy then
		ESX = exports[Config.ESXLegacyName]:getSharedObject()
	else
		ESX = nil
		TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
	end
	
	ESX.RegisterUsableItem("drone", function(source)
		local src = source
		TriggerClientEvent('dz-drone:client:InitiateDrone', src)
	end)
	
	ESX.RegisterUsableItem("drone_lspd", function(source)
		local src = source
		local Player = ESX.GetPlayerFromId(src)
		if (Player.job.name == "police") or (Player.job.name == "sheriff") then
			TriggerClientEvent('dz-drone:client:InitiateDroneLSPD', src)
		else
			TriggerClientEvent('dz-drone:client:Notify', src, 'You\'re not authorised to use this drone', 2)
		end
	end)
end

RegisterNetEvent('dz-drone:server:DoSyncDrone', function(drone)
	TriggerClientEvent('dz-drone:server:DoSyncDrone', -1, drone)
end)

RegisterNetEvent('dz-drone:server:PlayerSound', function(sound, coords)
	TriggerClientEvent('dz-drone:server:PlayerSound', -1, sound, coords)
end)

RegisterNetEvent('dz-drone:server:GetTargetPlayerInformations', function(target)
	local src = source
	local Target = tonumber(target)
	local TargetInfo = {
		Title = "Unknown",
		SubTitle = "Target is not found in database",
		Infos = {}
	}
	if Config.UseVRP and vRP then
		local TargetPassport = vRP.Passport(Target)
		if TargetPassport then
			local Identity = vRP.Identity(TargetPassport)
			if Identity then
				TargetInfo = {
					Title = Identity.name or "Desconhecido",
					SubTitle = "Passaporte: "..TargetPassport,
					Infos = {
						'Nome: '..(Identity.name or "Desconhecido"),
						'Sobrenome: '..(Identity.name2 or "Desconhecido"),
						'Passaporte: '..TargetPassport,
						'Gênero: '..(Identity.sex == 0 and "Masculino" or "Feminino"),
					}
				}
			end
		end
		TriggerClientEvent('dz-drone:client:TargetPlayerInformations', src, TargetInfo)
	elseif (Config.Framework == "qbcore") and (QBCore ~= nil) then
		local Player = QBCore.Functions.GetPlayer(Target)
		if Player then
			TargetInfo = {
				Title = Player.PlayerData.charinfo.firstname,
				SubTitle = "Target ID: "..Target,
				Infos = {
					'Firstname: '..Player.PlayerData.charinfo.firstname,
					'Lastname: '..Player.PlayerData.charinfo.lastname,
					'Birthdate: '..Player.PlayerData.charinfo.birthdate,
					'Gender: '..(Player.PlayerData.charinfo.gender == 0 and "Male" or "Female"),
					'Nationality: '..Player.PlayerData.charinfo.nationality,
				}
			}
			TriggerClientEvent('dz-drone:client:TargetPlayerInformations', src, TargetInfo)
		end
	elseif (Config.Framework == "esx") and (ESX ~= nil) then
		local Player = ESX.GetPlayerFromId(Target)
		if Player then
			if Config.SQL == "oxmysql" then
				MySQL.Async.fetchAll('SELECT * FROM users WHERE identifier = ?', {Player.identifier}, function(result)
					if result[1] and result[1].firstname then
						TargetInfo = {
							Title = result[1].firstname,
							SubTitle = "Target ID: "..Target,
							Infos = {
								'Firstname: '..result[1].firstname,
								'Lastname: '..result[1].lastname,
								'Birthdate: '..result[1].dateofbirth,
								'Gender: '..(result[1].sex == "m" and "Male" or "Female"),
								'Height: '..result[1].height,
							}
						}
					end
					TriggerClientEvent('dz-drone:client:TargetPlayerInformations', src, TargetInfo)
				end)
			elseif Config.SQL == "mysql-async" then
				MySQL.Async.fetchAll('SELECT * FROM `users` WHERE `identifier` = @identifier', {
					['@identifier'] = Player.identifier
				}, function(result)
					if result[1] and result[1].firstname then
						TargetInfo = {
							Title = result[1].firstname,
							SubTitle = "Target ID: "..Target,
							Infos = {
								'Firstname: '..result[1].firstname,
								'Lastname: '..result[1].lastname,
								'Birthdate: '..result[1].dateofbirth,
								'Gender: '..(result[1].sex == "m" and "Male" or "Female"),
								'Height: '..result[1].height,
							}
						}
					end
					TriggerClientEvent('dz-drone:client:TargetPlayerInformations', src, TargetInfo)
				end)
			else
				print('^2[dz-drone] ^1Wrong SQL, script allows only \'oxmysql\' or \'mysql-async\'')
				print('^2[dz-drone] ^1Wrong SQL, script allows only \'oxmysql\' or \'mysql-async\'')
				print('^2[dz-drone] ^1Wrong SQL, script allows only \'oxmysql\' or \'mysql-async\'')
				print('^2[dz-drone] ^1Wrong SQL, script allows only \'oxmysql\' or \'mysql-async\'')
				print('^2[dz-drone] ^1Wrong SQL, script allows only \'oxmysql\' or \'mysql-async\'')
			end
		end
	else
		TargetInfo = {
			Title = GetPlayerName(Target),
			SubTitle = "Target ID: "..Target,
			Infos = {}
		}
		TriggerClientEvent('dz-drone:client:TargetPlayerInformations', src, TargetInfo)
	end
end)

RegisterNetEvent('dz-drone:server:RemoveItem', function(item)
	local src = source
	local ItemName = item
	if ItemName == nil then return end
	
	if Config.UseVRP and vRP then
		local Passport = vRP.Passport(src)
		if Passport then
			vRP.TakeItem(Passport, ItemName, 1, true)
		end
	elseif (Config.Framework == "qbcore") and (QBCore ~= nil) then
		local Player = QBCore.Functions.GetPlayer(src)
		Player.Functions.RemoveItem(ItemName, 1)
		TriggerClientEvent('inventory:client:ItemBox', src, QBCore.Shared.Items[ItemName], "remove", 1)
	elseif (Config.Framework == "esx") and (ESX ~= nil) then
		local Player = ESX.GetPlayerFromId(src)
		Player.removeInventoryItem(ItemName, 1)
	end
end)



-- ESX.RegisterCommand('drone', 'admin', function(xPlayer, args, showError)
    -- if (tonumber(args.droneId) == 2) then
		-- xPlayer.triggerEvent('dz-drone:client:InitiateDroneLSPD')
	-- else
		-- xPlayer.triggerEvent('dz-drone:client:InitiateDrone')
	-- end
-- end, false, {help = 'Initiate Drone', arguments = {
    -- {name = 'droneId', help = 'Drone Type : 1 = Normal Drone / 2 = LSPD Drone', type = 'number'},
-- }})
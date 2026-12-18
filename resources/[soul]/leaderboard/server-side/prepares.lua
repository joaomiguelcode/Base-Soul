-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP TOOLS
-----------------------------------------------------------------------------------------------------------------------------------------
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

-----------------------------------------------------------------------------------------------------------------------------------------
-- PREPARE
-----------------------------------------------------------------------------------------------------------------------------------------
vRP.Prepare("time_counter/get_time","SELECT played_time, rewards FROM characters WHERE id = @id")
vRP.Prepare("time_counter/set_time","UPDATE characters SET played_time = @time WHERE id = @id")

-- vRP.Prepare("time_counter/get_all_time","SELECT id, name, name2, 'status', linked_image, played_time FROM characters ORDER BY played_time DESC LIMIT "..config.showUsers)
-- vRP.Prepare("time_counter/get_user_time","SELECT id, name, name2, played_time, linked_image, rewards FROM characters WHERE id = @id")

vRP.Prepare("time_counter/get_all_time","SELECT id AS user_id, name, name2 AS firstname, 'status', played_time FROM characters ORDER BY played_time DESC LIMIT "..config.showUsers)
vRP.Prepare("time_counter/get_user_time","SELECT id, name, name2, played_time, rewards FROM characters WHERE id = @id")
vRP.Prepare("time_counter/get_user_position","SELECT COUNT(*) + 1 AS position FROM characters WHERE played_time > (SELECT played_time FROM characters WHERE id = @id)")

vRP.Prepare("time_counter/get_user_rewards","SELECT characters SET linked_image = @index WHERE id = @id")
vRP.Prepare("time_counter/set_status_rewards","UPDATE characters SET rewards = @index WHERE id = @id")

vRP.Prepare("time_counter/reset_user","UPDATE characters SET played_time = 0, rewards = '{}' WHERE id = @id")
vRP.Prepare("time_counter/reset_all","UPDATE characters SET played_time = 0, rewards = '{}'")
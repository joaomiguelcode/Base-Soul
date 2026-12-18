-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Soul = {}
Tunnel.bindInterface("trunkchest",Soul)
vSERVER = Tunnel.getInterface("trunkchest")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLOSE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Close",function(Data,Callback)
	SendNUIMessage({ action = "Close" })
	SetNuiFocus(false,false)
	vSERVER._Close()
	vRP._Destroy()

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TRUNK
-----------------------------------------------------------------------------------------------------------------------------------------
local cooldowns = {}
function SetCooldown(name, time, hits)
    local currentTime = GetGameTimer()
    if cooldowns[name] then
        if hits then
            cooldowns[name].hit += 1
            if cooldowns[name].hit >= hits then
                if cooldowns[name].time > currentTime then
                    TriggerEvent("Notify", "amarelo", "Aguarde " .. cooldowns[name].time - currentTime .. " segundos para executar a ação novamente.", 5000)
                    return true
                else
                    cooldowns[name] = nil
                end
            end
        else
            if cooldowns[name].time > currentTime then
                TriggerEvent("Notify", "amarelo", "Aguarde " .. cooldowns[name].time - currentTime .. " segundos para executar a ação novamente.", 5000)
                return true
            else
                cooldowns[name] = nil
            end
        end
    else
        cooldowns[name] = { time = currentTime + time, hit = 1 }
    end

    return false
end

RegisterNetEvent("trunkchest:Open")
AddEventHandler("trunkchest:Open",function()
	if SetCooldown("trunkchest:Open", 3000) then
		return
	end

	SetNuiFocus(true,true)
	SendNUIMessage({ action = "Open" })
	vRP._playAnim(false,{"amb@prop_human_bum_bin@base","base"},true)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TAKE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Take",function(Data,Callback)
	if MumbleIsConnected() then
		vSERVER._Take(Data["slot"],Data["amount"],Data["target"])
	end

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- STORE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Store",function(Data,Callback)
	if MumbleIsConnected() then
		vSERVER._Store(Data["item"],Data["slot"],Data["amount"],Data["target"])
	end

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- UPDATE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Update",function(Data,Callback)
	if MumbleIsConnected() then
		vSERVER._Update(Data["item"],Data["slot"],Data["target"],Data["amount"])
	end

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- REQUEST
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Request",function(Data,Callback)
    -- feito assim para dividir o payload
    local myInventory,invPeso,invMaxpeso = vSERVER.InventoryTrunk()
	Wait(200)
	local myChest,chestPeso,chestMaxpeso = vSERVER.RequestTrunk()
	if myInventory then
		Callback({ myInventory = myInventory, myChest = myChest, invPeso = invPeso, invMaxpeso = invMaxpeso, chestPeso = chestPeso, chestMaxpeso = chestMaxpeso })
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TRUNKCHEST:UPDATE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("trunkchest:Update")
AddEventHandler("trunkchest:Update",function()
	SendNUIMessage({ action = "Request" })
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TRUNKCHEST:UPDATEWEIGHT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("trunkchest:UpdateWeight")
AddEventHandler("trunkchest:UpdateWeight",function(invPeso,invMaxpeso,chestPeso,chestMaxpeso)
	SendNUIMessage({ action = "updateWeight", invPeso = invPeso, invMaxpeso = invMaxpeso, chestPeso = chestPeso, chestMaxpeso = chestMaxpeso })
end)
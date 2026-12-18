-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
vSERVER = Tunnel.getInterface("inspect")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHESTCLOSE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Close",function(Data,Callback)
	SendNUIMessage({ action = "Close" })
	SetNuiFocus(false,false)
	vSERVER._Reset()

	Callback("Ok")
end)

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
-----------------------------------------------------------------------------------------------------------------------------------------
-- REQUEST
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Request",function(Data,Callback)
    -- feito assim para dividir o payload
    local myInventory,invPeso,invMaxpeso = vSERVER.InventoryInspect()
	Wait(200)
	local myChest,chestPeso,chestMaxpeso = vSERVER.RequestInspect()
	if myInventory then
		Callback({ myInventory = myInventory,invPeso = invPeso,invMaxpeso = invMaxpeso,myChest = myChest,chestPeso = chestPeso,chestMaxpeso = chestMaxpeso })
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TAKE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Take",function(Data,Callback)
	if MumbleIsConnected() then
		vSERVER._Take(Data["item"],Data["slot"],Data["target"],Data["amount"])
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
-- INSPECT:OPEN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("inspect:Open")
AddEventHandler("inspect:Open",function()
	if SetCooldown("inspect:Open", 3000) then
		return
	end
	SetNuiFocus(true,true)
	SendNUIMessage({ action = "Open" })
end)


--CreateThread(function()
--	while true do
--		local TimeDistance = 999
--        local Ped = PlayerPedId()
--        local Distance = #(GetEntityCoords(Ped) - vec3(-1208.82,7486.69,162.82))
--        if Distance <= 1900.0 then
--            TimeDistance = 4
--            DrawMarker(1,-1208.82,7486.69,162.82 - 200.0,0.0,0.0,0.0,0.0,0.0,0.0,2600.0,2600.0,200.0,255,0,0,180,0,0,0,0)
--        end
--        Citizen.Wait(TimeDistance)
--    end
--end)
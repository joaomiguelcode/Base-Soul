-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
vSERVER = Tunnel.getInterface("chest")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHEST:OPEN
-----------------------------------------------------------------------------------------------------------------------------------------
local chestBlurIntensity = 0.0
local isChestBlurring = false
local chestOpen = false

local function HandleChestBlurEffect()
    CreateThread(function()
        while chestOpen do
            if isChestBlurring and chestBlurIntensity < 8.0 then
                chestBlurIntensity = chestBlurIntensity + 0.4
                if chestBlurIntensity > 8.0 then
                    chestBlurIntensity = 8.0
                end
            elseif not isChestBlurring and chestBlurIntensity > 0.0 then
                chestBlurIntensity = chestBlurIntensity - 0.6
                if chestBlurIntensity < 0.0 then
                    chestBlurIntensity = 0.0
                end
            end
            
            if chestBlurIntensity > 0.0 then
                TriggerScreenblurFadeIn(chestBlurIntensity * 125)
            end
            
            Wait(16) 
        end

        TriggerScreenblurFadeOut(400)
        chestBlurIntensity = 0.0
    end)
end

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

local function DoOpenChestUI()
	chestOpen = true
	isChestBlurring = true
	SetNuiFocus(true, true)
	SendNUIMessage({ Action = "Open" })
	TriggerEvent("sounds:Private", "chest", 0.35)
	vRP._playAnim(false, {"amb@prop_human_bum_bin@base", "base"}, true)
	HandleChestBlurEffect()
end

RegisterNetEvent("chest:doOpenChestUI")
AddEventHandler("chest:doOpenChestUI", DoOpenChestUI)

RegisterNetEvent("chest:Open")
AddEventHandler("chest:Open",function(Name,Init,Item)
    -- print(Name)
	if SetCooldown("chest:Open", 3000) then
		return
	end
	if vSERVER.Permissions(Name,Init,Item) and GetEntityHealth(PlayerPedId()) > 101 then
		DoOpenChestUI()
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHESTCLOSE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Close",function(Data,Callback)
	chestOpen = false
	isChestBlurring = false
	
	SendNUIMessage({ Action = "Close" })
	SetNuiFocus(false,false)
	vRP._Destroy()
	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TAKE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Take",function(Data,Callback)
    vSERVER._Take(Data["item"],Data["slot"],Data["amount"],Data["target"])
	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- STORE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Store",function(Data,Callback)
    vSERVER._Store(Data["item"],Data["slot"],Data["amount"],Data["target"])
	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- UPDATE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Update",function(Data,Callback)
    vSERVER._Update(Data["slot"],Data["target"],Data["amount"])
	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHEST
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Chest",function(Data,Callback)
    local Inventory,InvPeso,InvMaxPeso = vSERVER.InventoryChest()
	Wait(200)
	local Chest,ChestPeso,ChestMaxPeso,Slots = vSERVER.Chest()
	if Inventory then
		Callback({ Inventory = Inventory, Chest = Chest, invPeso = InvPeso, invMaxpeso = InvMaxPeso, chestPeso = ChestPeso, chestMaxpeso = ChestMaxPeso, Slots = Slots })
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHEST:UPDATE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("chest:Update")
AddEventHandler("chest:Update",function(Action,invPeso,invMaxpeso,chestPeso,chestMaxpeso)
	SendNUIMessage({ Action = Action, invPeso = invPeso, invMaxpeso = invMaxpeso, chestPeso = chestPeso, chestMaxpeso = chestMaxpeso })
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHEST:CLOSE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("chest:Close")
AddEventHandler("chest:Close",function(Action)
	SendNUIMessage({ Action = "Close" })
	SetNuiFocus(false,false)
	vRP._Destroy()
end)



RegisterNetEvent("chest:forceOpen",function()
	if LocalPlayer["state"]["Route"] < 900000 then
		SetNuiFocus(true,true)
		SendNUIMessage({ Action = "Open" })
	end
end)
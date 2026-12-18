-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local dynamicShopZones = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
vSERVER = Tunnel.getInterface("shops")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLOSE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("close",function(Data,Callback)
	SendNUIMessage({ Action = "Close" })
	SetNuiFocus(false,false)

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- REQUEST
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Request",function(Data,Callback)
	if MumbleIsConnected() then
		local inventoryShop,inventoryUser,invPeso,invMaxpeso,shopSlots,policeCoins = vSERVER.Request(Data["shop"])
		if inventoryShop ~= nil then
			Callback({ inventoryShop = inventoryShop or {},inventoryUser = inventoryUser or {},invPeso = invPeso or 0,invMaxpeso = invMaxpeso or 0,shopSlots = shopSlots or 20,policeCoins = policeCoins or false })
		else
			print("^1[SHOPS CLIENT ERROR] Loja '"..tostring(Data["shop"]).."' retornou nil.^0")
			Callback({ inventoryShop = {},inventoryUser = {},invPeso = 0,invMaxpeso = 0,shopSlots = 20,policeCoins = false })
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- REQUESTBUY
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("functionShops",function(Data,Callback)
	if MumbleIsConnected() then
		TriggerServerEvent("shops:functionShops",Data["shop"],Data["item"],Data["amount"],Data["slot"])
	end

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- POPULATESLOT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("populateSlot",function(Data,Callback)
	TriggerServerEvent("shops:populateSlot",Data["item"],Data["slot"],Data["target"],Data["amount"])

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- UPDATESLOT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("updateSlot",function(Data,Callback)
	TriggerServerEvent("shops:updateSlot",Data["item"],Data["slot"],Data["target"],Data["amount"])

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- UPDATE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("shops:Update", function(Action)
	SendNUIMessage({ Action = Action })
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- LIST
-----------------------------------------------------------------------------------------------------------------------------------------
local List = {
	-- RESTAURANTES 
	{ 53.19,-1479.07,29.28,"Mercadao",false },
	{ -570.4,-1069.91,22.36,"Tokyocafe",false },
	{ -380.37,294.53,85.5,"HookiesLoja",false },
	{ 114.31,-1281.56,29.62,"Vanilla",false },
	{ 111.92,-1280.61,29.62,"Bebidasalcolicas",false },
	{ 1084.32,-686.95,58.54,"Minichefs",false },
	{ -1841.44,-1182.9,13.13,"Blesseds",false },
	{ -1388.71,-612.56,30.31,"Bahamas",false },
	{ -1238.69,-269.74,37.76,"CoffeeshopLojinha",false },
	{ -1163.82,-1531.91,4.53,"Yummy",false },

	-- BOX
	
	{ -1836.54,-1179.52,13.13,"BoxBlesseds",false },
	{-574.53,-1063.88,22.36,"BoxTokyocafe",false },
	{ -369.37,288.81,85.5,"BoxHookies",false },
	{ 1087.81,-696.43,58.54,"BoxMinichefs",false },
	{ 809.7,-879.94,26.66,"BoxMechanic01",false }, 
	{ 2744.31,3492.56,55.25,"BoxMechanic02",false },
	{ -1240.74,-274.87,37.76,"BoxCoffeeshop",false },
	{ -580.76,-935.2,23.81,"JornalBox",false },
	{ 133.63,-1285.16,29.22,"BoxVanilla",false },
	{ -1188.18,-1541.6,4.38,"BoxYummy",false },
	{ -1387.09,-606.71,30.31,"BoxBahamas",false },
	
	---- EMPREGOS
	{ 877.11,-133.05,78.74,"Leiteiro",false },
	-- AMMUNATIONS
	{ 1692.46,3760.77,35.08,"Ammunation",false },
	{ 253.56,-50.42,70.33,"Ammunation",false },
	{ 842.39,-1035.03,28.6,"Ammunation",false },
	{ -331.43,6084.77,31.83,"Ammunation",false },
	{ -662.23,-933.86,22.22,"Ammunation",false },
	{ -1304.41,-394.57,37.1,"Ammunation",false },
	{ -1118.76,2699.56,18.94,"Ammunation",false },
	{ 2567.97,292.9,109.12,"Ammunation",false },
	{ -3173.26,1088.29,21.2,"Ammunation",false },
	{ 22.51,-1105.77,30.18,"Ammunation",false },
	{ 810.22,-2158.72,30.01,"Ammunation",false },
	
	-- LOJAS DE DEPATAMENTO
	{ 24.9,-1346.8,29.49,"Department",true },
	{ 2556.74,381.24,108.61,"Department",true },
	{ 1164.82,-323.65,69.2,"Department",true },
	{ -706.15,-914.53,19.21,"Department",true },
	{ -47.38,-1758.68,29.42,"Department",true },
	{ 373.1,326.81,103.56,"Department",true },
	{ -3242.75,1000.46,12.82,"Department",true },
	{ -1487.7,-378.51,40.15,"Department",true },
	{ 1165.27,2709.45,38.15,"Department",true },
	{ 1728.47,6415.46,35.03,"Department",true },
	{ 1960.2,3740.68,32.33,"Department",true },
	{ 2677.8,3280.04,55.23,"Department",true },
	{ 1697.31,4923.49,42.06,"Department",true },
	{ -1819.52,793.48,138.08,"Department",true },
	{ 1391.69,3605.97,34.98,"Department",true },
	{ -2966.41,391.55,15.05,"Department",true },
	{ -3039.54,584.79,7.9,"Department",true },
	{ 1135.72,-982.85,46.4,"Department",true },
	{ -1221.45,-907.92,12.32,"Department",true },
	{ -1487.89,-378.43,40.15,"Department",true },
	{ -160.62,6320.93,31.58,"Department",true },
	{ 4467.63,-4464.8,4.3,"Department",true },
	{ 548.7,2670.73,42.16,"Department",true },
	{ 1108.71,-630.18,56.82,"iceskate",true },
	{ 171.99,1700.04,227.39,"Department",true }, -- Hpi01
	{ -263.94,1494.64,338.29,"Department",true }, -- Blip doação ID 351
	{ 2474.7,2502.76,52.22,"Department",true }, -- solicitado por voodo
	{ 1411.19,-768.77,67.23,"Department",true }, -- solicitado por sara
	{ -1878.48,2069.37,137.61,"Department",true }, -- lavagem03
	{ 349.93,838.03,197.06,"Department",true }, -- solicitado por sara
	{ 122.93,1376.63,273.96,"Department",true }, -- solicitado por layla

	--- bombeiro
	{  -1041.2,-1421.55,4.97,"Bombeiros",true },
	{  -1039.43,-1397.07,5.07,"BombeirosBox",true },
	
	{  -56.8,6521.54,31.49,"Empregoslegais",true },
	{  -59.36,6524.18,31.49,"Empregoslegais",true },
    -- TRABALHOS LEGAIS 
	{ -1508.94,1517.66,115.3,"Fishing",false },
	{ -1506.32,1519.35,115.3,"FishingSell",false },
	
	{ -767.65,5599.64,33.73,"Hunting",false },
	{ -604.73,-1594.16,26.89,"VendaLixeiro",false },
	{ -773.88,5603.94,33.73,"HuntingSell",false },

	{ 1070.91,-1969.91,31.02,"VendadeMinerios",false },
	{ -841.33,5401.13,34.61,"VendaMadeira",false },
	{ -2508.4,3619.47,13.68,"VendaFrutas",false },

	{ -2773.38,-82.85,18.6,"Paramedic01",false },
	{ -2795.52,-71.38,18.6,"Paramedic01Taser",false },
	{ -2814.94,-51.65,31.37,"ParamedicPediatra",false },
	{ -2808.72,-56.17,31.37,"ParamedicPediatra",false },
	-- { -2790.14,-66.44,18.6,"Paramedic01Public",false },
	{ -2791.16,-68.83,31.37,"Cirurgia",false },
	{ -2784.64,-73.23,31.37,"Cirurgia",false },
 	{ 564.04,2751.74,42.87,"PetShop",false },
	{ -2810.67,-55.54,31.37,"Obstetricia",false },
	{ -2804.05,-59.99,31.37,"Obstetricia",false },
	{ -2786.96,-71.43,18.6,"VacinasHP",false },

	{ 343.07,6653.0,28.75,"Juridico",false },
	{ 359.02,6629.49,28.75,"JuridicoComida",false },
	
	-- { 1823.87,3690.59,34.9,"Paramedic02",false },
	-- { 1832.8,3687.92,34.9,"Paramedic02Public",false },

	-- Clubinho (PRIV)
	{ 1036.87,4298.62,41.96,"Clubinho",false },
	{ -2510.2,3614.99,13.7,"Clubinho2",false },
	-- Police (PRIV)
	{ 104.46,-380.49,98.0,"Police",false },
	{ -539.76,-2389.59,18.16,"Police",false },
	{ -446.66,6008.55,31.71,"Police",false },
	{ 452.4,-980.12,30.68,"Police",false },
	{ 1689.35,2587.81,45.92,"Police",false },
	{ -1106.91,-825.91,14.27,"Police",false },
	{ -1106.26,-822.44,14.27,"Police",false },
	{ -571.1,-2373.6,14.76,"PoliceBox",false },
	{ -563.7,-2363.34,14.76,"PoliceBox2",false },
	{ 826.32,-2924.5,1.79,"Police",false },
	{ -557.7,-2371.93,14.76,"PolicePorte",false },
	{ -565.52,-2379.78,14.76,"PoliceBreve",false },
    -- { 955.31,-1893.56,31.17,"PoliceCoinsShop",false },

	-- Mechanic (Priv)
	{ 804.08,-930.32,26.66,"Mechanic01Lojinha",false },
	{ 841.68,-880.25,52.42,"Mechanic01Lojinha",false },
	{ 804.1,-987.29,26.66,"Mechanic01Lojinha",false },
	{ 804.1,-979.16,26.66,"Mechanic01Lojinha",false },
	{ 804.12,-971.14,26.66,"Mechanic01Lojinha",false },
	{ 804.08,-962.9,26.66,"Mechanic01Lojinha",false },
	{ 804.11,-954.44,26.66,"Mechanic01Lojinha",false },
	{ 804.16,-946.56,26.66,"Mechanic01Lojinha",false },
	{ 804.1,-938.0,26.66,"Mechanic01Lojinha",false },


	-- { -1107.87,-2045.52,13.29,"Mechanic01Public",false },
	
	{ 2716.71,3477.26,55.25,"Mechanic02Lojinha",false },
	{ 2735.27,3497.97,55.25,"Mechanic02Lojinha",false },
	{ 2722.2,3495.16,61.52,"Mechanic02Lojinha",false },
	-- { 2746.9,3464.01,55.71,"Mechanic02Public",false },
	{ 2741.97,3495.3,55.25,"Mechanic02Lojinha",false },
	{ 2726.08,3501.78,55.25,"Mechanic02Lojinha",false },
	{ 2718.51,3504.98,55.25,"Mechanic02Lojinha",false },
	{ 2710.24,3508.33,55.25,"Mechanic02Lojinha",false },
	{ 2700.04,3484.26,55.25,"Mechanic02Lojinha",false },
	{ 2708.76,3480.53,55.25,"Mechanic02Lojinha",false },
	{ 2724.32,3474.35,55.25,"Mechanic02Lojinha",false },
	
	-- { -566.7,241.57,74.88,"MercadoIlegal",false },
	{ 568.5,2673.91,38.47,"VendaIlegal",false },
	{ 575.45,2665.26,41.85,"VendaIlegal2",false },
	{ 573.91,2676.26,38.47,"VendasMercadoIlegal",false },

	{ 747.05,-573.38,29.37,"Bebidas04",false },
	{ 247.31,-3161.03,-0.19,"Bebidas05",false },
	{ 148.53,-3052.83,11.02,"Bebidas06",false },
	{ -1391.15,-607.85,30.31,"Bebidas07",false }, -- Bahamas
	-- { 189.04,-1622.54,29.81,"Desfibrilador",false },

	-- SHOPS RANDOM
	{ 586.01,2676.6,38.47, "MercadoDrogas2", false },
	{ 689.32, -1011.49, 22.78, "MercadoDrogas2", false },
	{ 95.44, -1810.54, 27.08, "MercadoDrogas2", false },

	{ 345.47,3560.72,35.2, "Brinquedos", false },

	{ 2518.24,-724.28,66.61,"Department",false }, -- Blip doação
	
	{ -1294.49,-1759.38,2.09,"BlipSummer",false },
	-- { 638.23,1.88,82.78, "CoinsTeste", false },

	{ -583.91,-930.73,23.81,"JornalRingLight",false },
	{ -580.68,-934.35,23.81,"JornalDrone",false },
	{ -253.85,6336.3,32.42,"AssistenteSocial",false },
    { 249.63, -3161.74, -0.19, "BebidasClub77", false },
    { 598.49,747.64,203.5, "Tarot", false },
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- SHOPS:OpenWithRangeCheck
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("shops:OpenWithRangeCheck")
AddEventHandler("shops:OpenWithRangeCheck",function()
	if MumbleIsConnected() then
		local Ped = PlayerPedId()
		local Coords = GetEntityCoords(Ped)
		local ShopName = nil
		local PlaySound = false
		
		for k,v in pairs(List) do
			local Distance = #(Coords - vector3(v[1],v[2],v[3]))
			if Distance <= 1.5 then
				ShopName = v[4]
				PlaySound = v[5]
				break
			end
		end
		
		if ShopName then
			local canOpen = vSERVER.CheckRangeService(ShopName)
			
			if canOpen then
				SetNuiFocus(true,true)
				SendNUIMessage({ Action = "Open", name = ShopName, type = vSERVER.ShopType(ShopName) })
				
				if PlaySound then
					TriggerEvent("sounds:Private","shop",0.5)
				end
			end
		end
	end
end)
------------------------------------------------------
-- NPC RANDOM
------------------------------------------------------
--[[ SISTEMA DE ALEATORIEDADE DESABILITADO
function deleteAllRandomNPCs()
    for name, ped in pairs(RandomNPCs) do
        if DoesEntityExist(ped) then
            DeleteEntity(ped)
        end
    end
    RandomNPCs = {}
end

function spawnNPC(name, data)
    if RandomNPCs[name] and DoesEntityExist(RandomNPCs[name]) then
        DeleteEntity(RandomNPCs[name])
        RandomNPCs[name] = nil
    end

    local model = `mp_m_shopkeep_01`

    RequestModel(model)
    local timeout = 0
    while not HasModelLoaded(model) and timeout < 100 do
        Wait(100)
        timeout = timeout + 1
    end
    
    if not HasModelLoaded(model) then
        return
    end

    local ped = CreatePed(
        4,
        model,
        data.x,
        data.y,
        data.z - 1.0,
        data.h or data.heading or 0.0,
        false,
        false
    )

    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetPedFleeAttributes(ped, 0, false)
    SetPedCombatAttributes(ped, 46, true)
    SetPedSeeingRange(ped, 0.0)
    SetPedHearingRange(ped, 0.0)
    SetPedAlertness(ped, 0)
    TaskStandStill(ped, -1)

    SetPedConfigFlag(ped, 32, true)  
    SetPedConfigFlag(ped, 281, true)
    SetPedConfigFlag(ped, 422, true)
    SetPedConfigFlag(ped, 429, true)
    SetPedConfigFlag(ped, 430, true)
    SetPedConfigFlag(ped, 294, true)
    
    RandomNPCs[name] = ped
    
    SetModelAsNoLongerNeeded(model)
end

RegisterNetEvent("shops:applyRandomShops")
AddEventHandler("shops:applyRandomShops", function(list)
    for shopName, coords in pairs(list) do
        if dynamicShopZones[shopName] then
            exports["target"]:RemoveZone(dynamicShopZones[shopName])
        end

        local zoneId = "RandomShop_"..shopName

        exports["target"]:AddCircleZone(zoneId, vector3(coords.x, coords.y, coords.z), 0.75, {
            name = zoneId,
            heading = 0.0
        }, {
            Distance = 1.5,
            options = {
                {
                    event = "shops:OpenRandomShop_"..shopName,
                    label = "Abrir Loja",
                    tunnel = "client"
                }
            }
        })

        dynamicShopZones[shopName] = zoneId
    end
end)

RegisterNetEvent("shops:SpawnRandomNPCs")
AddEventHandler("shops:SpawnRandomNPCs", function(list)
    deleteAllRandomNPCs()
    
    Wait(500)
    
    for name, data in pairs(list) do
        spawnNPC(name, data)
    end
end)

RegisterNetEvent("shops:OpenRandomShop_MercadoDrogas")
AddEventHandler("shops:OpenRandomShop_MercadoDrogas", function()
    TriggerEvent("shops:Open", { shopName = "MercadoDrogas" })
end)

AddEventHandler("onResourceStop", function(resourceName)
    if GetCurrentResourceName() == resourceName then
        deleteAllRandomNPCs()
    end
end)
--]]
----------------------------------------------------------------------------------------------------------------------------------------
-- SHOPS:OPEN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("shops:Open")
AddEventHandler("shops:Open", function(data)

    if not MumbleIsConnected() then return end

    local Ped = PlayerPedId()
    local Coords = GetEntityCoords(Ped)

    local ShopName = nil
    local PlaySound = false

    if type(data) == "table" and data.shopName then
        ShopName = data.shopName
    else
        for _, v in pairs(List) do
            local dist = #(Coords - vector3(v[1], v[2], v[3]))
            if dist <= 1.5 then
                ShopName = v[4]
                PlaySound = v[5]
                break
            end
        end
    end

    if not ShopName then
        print("Erro: Nenhuma loja encontrada.")
        return
    end

    if not vSERVER.Permission(ShopName) then
        print("Erro: Sem permissão para acessar esta loja.")
        return
    end

    SetNuiFocus(true, true)

    SendNUIMessage({
        Action = "Open",
        name = ShopName,
        type = vSERVER.ShopType(ShopName)
    })

    if PlaySound then
        TriggerEvent("sounds:Private", "shop", 0.5)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SHOPS:COFFEE
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("shops:Coffee",function()
	SendNUIMessage({ Action = "Open",name = "Coffee",type = "Buy" })
	SetNuiFocus(true,true)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SHOPS:SODA
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("shops:Soda",function()
	SendNUIMessage({ Action = "Open",name = "Soda",type = "Buy" })
	SetNuiFocus(true,true)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SHOPS:DONUT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("shops:Donut",function()
	SendNUIMessage({ Action = "Open",name = "Donut",type = "Buy" })
	SetNuiFocus(true,true)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SHOPS:HAMBURGER
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("shops:Hamburger",function()
	SendNUIMessage({ Action = "Open",name = "Hamburger",type = "Buy" })
	SetNuiFocus(true,true)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SHOPS:HOTDOG
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("shops:Hotdog",function()
	SendNUIMessage({ Action = "Open",name = "Hotdog",type = "Buy" })
	SetNuiFocus(true,true)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SHOPS:CHIHUAHUA
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("shops:Chihuahua",function()
	SendNUIMessage({ Action = "Open",name = "Chihuahua",type = "Buy" })
	SetNuiFocus(true,true)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SHOPS:WATER
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("shops:Water",function()
	SendNUIMessage({ Action = "Open",name = "Water",type = "Buy" })
	SetNuiFocus(true,true)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SHOPS:CIGARETTE
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("shops:Cigarette",function()
	SendNUIMessage({ Action = "Open",name = "Cigarette",type = "Buy" })
	SetNuiFocus(true,true)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SHOPS:MEDIC
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("shops:Medic",function()
	if MumbleIsConnected() and vSERVER.Permission("Paramedic01") then
		SetNuiFocus(true,true)
		SendNUIMessage({ Action = "Open", name = "Paramedic", type = "Buy" })
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- LOJAPOLICE COMMAND
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("lojapolice", function()
    if not LocalPlayer["state"]["Police"] then
        TriggerEvent("Notify", "negado", "Você não tem permissão para acessar esta loja.", 4000)
        return
    end
    TriggerEvent("shops:Open", { shopName = "PoliceCoinsShop" })
end, false)
-----------------------------------------------------------------------------------------------------------------------------------------
-- LOJAMEDIC COMMAND
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("lojamedic", function()
    if not LocalPlayer["state"]["Paramedic01"] then
        TriggerEvent("Notify", "negado", "Você não tem permissão para acessar esta loja.", 4000)
        return
    end
    TriggerEvent("shops:Open", { shopName = "MedicCoinsShop" })
end, false)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADSTART
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
	SetNuiFocus(false,false)
	Wait(1000)
	for k,v in pairs(List) do
		local eventName = "shops:Open"
		
		if string.find(v[4], "Public") then
			eventName = "shops:OpenWithRangeCheck"
		end
		
		exports["target"]:AddCircleZone("Shop_"..k,vector3(v[1],v[2],v[3]),0.75,{
			name = "Shop_"..k,
			heading = 0.0
		},{
			Distance = 1.5,
			options = {
				{
					event = eventName,
					label = "Abrir Loja",
					tunnel = "client"
				}
			}
		})
	end
end)

--[[ 
RegisterNetEvent("shops:OpenRandomShop_MercadoDrogas")
AddEventHandler("shops:OpenRandomShop_MercadoDrogas", function()
    TriggerEvent("shops:Open", { shopName = "MercadoDrogas" })
end)
--]]
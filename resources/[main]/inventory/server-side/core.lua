_RegisterCommand = RegisterCommand
function RegisterCommand(command, callback)
    _RegisterCommand(command, function(...)
		local args = {...}

        if not Player(args[1]).state.inLateGame then
            return callback(table.unpack(args))
        end
    end)
end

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
Soul = {}
Tunnel.bindInterface("inventory",Soul)
vPLAYER = Tunnel.getInterface("player")
vGARAGE = Tunnel.getInterface("garages")
vTASKBAR = Tunnel.getInterface("taskbar")
vCLIENT = Tunnel.getInterface("inventory")
vSURVIVAL = Tunnel.getInterface("survival")
vKEYBOARD = Tunnel.getInterface("keyboard")
vPARAMEDIC = Tunnel.getInterface("paramedic")
vLOCKPICK = Tunnel.getInterface("lockpicking")
cNATION = Tunnel.getInterface("nation_creator")
pNATION = Proxy.getInterface("nation_creator")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
Drops = {}
Drugs = {}
Carry = {}
Ammos = {}
Active = {}
WetSlots = {}
Cooldowns = {}
AlcolgelCooldown = {}
Trashs = {}
Armors = {}
Plates = {}
Trunks = {}
Healths = {}
Whistle = {}
Animals = {}
Attachs = {}
TowList = {}
Scanners = {}
Property = {}
Temporary = {}
AtmTimers = {}
Dismantle = {}
Registers = {}
TheftTimers = {}
RobberyType = {}
Electricity = {}
VerifyObjects = {}
VerifyAnimals = {}
PlayerWeapons = {}

exports("resetWet", function(Passport, slot)
	if not Passport or not WetSlots[Passport] or not next(WetSlots[Passport]) then return end

	if slot then
		slot = tostring(slot)
		WetSlots[Passport][slot] = nil
	else
		WetSlots[Passport] = {}
	end
end)

local function EnsureAttachs(passport, weapon)
    if not passport or not weapon then return end
    local w = tostring(weapon)
    if not Attachs[passport] then
        Attachs[passport] = {}
    end
    if not Attachs[passport][w] then
        Attachs[passport][w] = {}
    end
    return w
end

Citizen.CreateThread(function()
    if GetResourceState("cacheaside") == "started" then
        local Cache = exports["cacheaside"]
        Ammos = Cache:Get("inventory","Ammos") or {}
        Attachs = Cache:Get("inventory","Attachs") or {}
        Armors = Cache:Get("inventory","Armors") or {}
        Drops = Cache:Get("inventory","Drops") or {}
        PlayerWeapons = Cache:Get("inventory","PlayerWeapons") or {}
    end
end)

local currentResource = GetCurrentResourceName()
AddEventHandler('onResourceStop', function(resourceName)
    if currentResource ~= resourceName then return end
    local Cache = exports["cacheaside"]
    Cache:Set("inventory","Ammos", Ammos, 10)
    Cache:Set("inventory","Attachs", Attachs, 10)
    Cache:Set("inventory","Armors", Armors, 10)
    Cache:Set("inventory","Drops", Drops, 10)
    Cache:Set("inventory","PlayerWeapons", PlayerWeapons, 10)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BUFFS
-----------------------------------------------------------------------------------------------------------------------------------------
Buffs = {
	["Dexterity"] = {},
	["Luck"] = {}
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- DRUGSLIST
-----------------------------------------------------------------------------------------------------------------------------------------
DrugsList = {
	["skunk"] = {
		Price = { ["Min"] = 1365, ["Max"] = 1495 },
		Amount = { ["Min"] = 4, ["Max"] = 8 }
	},
	["cocaine"] = {
		Price = { ["Min"] = 2800, ["Max"] = 3100 },
		Amount = { ["Min"] = 4, ["Max"] = 8 }
	},
    ["meth"] = {
		Price = { ["Min"] = 1365, ["Max"] = 1495 },
		Amount = { ["Min"] = 4, ["Max"] = 8 }
	},
    ["lean"] = {
		Price = { ["Min"] = 1365, ["Max"] = 1495 },
		Amount = { ["Min"] = 4, ["Max"] = 8 }
    },
    ["mescla"] = {
		Price = { ["Min"] = 16250, ["Max"] = 17940 },
		Amount = { ["Min"] = 1, ["Max"] = 1 }
    },
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- OBJECTS
-----------------------------------------------------------------------------------------------------------------------------------------
Objects = {
	-- ROBBERY CLOTHESHOP
	["1"] = { x = 70.27,y = -1389.11,z = 29.13,h = 90.28,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["2"] = { x = -706.01,y = -150.49,z = 37.17,h = 28.61,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["3"] = { x = -167.66,y = -301.67,z = 39.49,h = 161.34,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["4"] = { x = -821.69,y = -1067.22,z = 11.08,h = 31.23,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["5"] = { x = -1186.62,y = -772.55,z = 17.09,h = 215.93,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["6"] = { x = -1446.85,y = -240.38,z = 49.57,h = 316.88,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["7"] = { x = 5.53,y = 6506.07,z = 31.63,h = 222.68,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["8"] = { x = 1699.51,y = 4819.72,z = 41.82,h = 277.02,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["9"] = { x = 117.83,y = -223.56,z = 54.31,h = 70.89,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["10"] = { x = 621.58,y = 2765.81,z = 41.84,h = 275.02,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["11"] = { x = 1200.46,y = 2715.37,z = 37.98,h = 0.24,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["12"] = { x = -3178.48,y = 1044.46,z = 20.62,h = 66.61,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["13"] = { x = -1102.05,y = 2716.93,z = 18.86,h = 40.85,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["14"] = { x = 430.72,y = -810.01,z = 29.25,h = 270.35,object = "p_v_43_safe_s",item = "",Distance = 50 },

	-- ROBBERY WEAPONSSHOP
	["15"] = { x = 1688.78,y = 3759.13,z = 34.46,h = 47.5,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["16"] = { x = 256.35,y = -47.51,z = 69.7,h = 249.76,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["17"] = { x = 846.13,y = -1036.62,z = 27.95,h = 178.74,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["18"] = { x = -335.18,y = 6083.29,z = 31.21,h = 45.57,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["19"] = { x = -665.98,y = -932.24,z = 21.58,h = 358.38,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["20"] = { x = -1301.93,y = -391.36,z = 36.45,h = 255.85,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["21"] = { x = -1122.59,y = 2698.25,z = 18.31,h = 42.82,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["22"] = { x = 2571.67,y = 291.28,z = 108.49,h = 180.02,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["23"] = { x = 2571.66,y = 291.29,z = 108.49,h = 181.06,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["24"] = { x = 19.57,y = -1103.0,z = 29.55,h = 339.07,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["25"] = { x = 813.92,y = -2160.34,z = 29.37,h = 179.33,object = "p_v_43_safe_s",item = "",Distance = 50 },

	-- ROBBERY BARBERSHOP
	["26"] = { x = -807.9,y = -180.83,z = 37.32,h = 299.3,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["27"] = { x = 139.56,y = -1704.12,z = 29.05,h = 320.25,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["28"] = { x = -1278.11,y = -1116.66,z = 6.75,h = 270.07,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["29"] = { x = 1928.89,y = 3734.04,z = 32.6,h = 29.2,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["30"] = { x = 1217.05,y = -473.45,z = 65.96,h = 255.89,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["31"] = { x = -34.08,y = -157.01,z = 56.83,h = 159.63,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["32"] = { x = -274.5,y = 6225.27,z = 31.45,h = 225.27,object = "p_v_43_safe_s",item = "",Distance = 50 },

	-- ROBBERY TATTOOSHOP
	["33"] = { x = 1327.98,y = -1654.78,z = 52.03,h = 218.71,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["34"] = { x = -1149.04,y = -1428.64,z = 4.71,h = 215.2,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["35"] = { x = 322.01,y = 186.24,z = 103.34,h = 339.28,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["36"] = { x = -3175.64,y = 1075.54,z = 20.58,h = 65.96,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["37"] = { x = 1866.01,y = 3748.07,z = 32.79,h = 299.38,object = "p_v_43_safe_s",item = "",Distance = 50 },
	["38"] = { x = -295.51,y = 6199.21,z = 31.24,h = 133.05,object = "p_v_43_safe_s",item = "",Distance = 50 }
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- PRODUCTS
-----------------------------------------------------------------------------------------------------------------------------------------
Products = {
	["paper"] = {
		{ ["timer"] = 20,["need"] = { { ["item"] = "woodlog",["amount"] = 3 } },["needAmount"] = 1,["item"] = "paper",["itemAmount"] = 1 }
	},
	["milkBottle"] = {
		{ ["timer"] = 30,["need"] = "emptybottle",["needAmount"] = 1,["item"] = "milkbottle",["itemAmount"] = 1 }
	},
	["scanner"] = {
		{ ["timer"] = 30,["item"] = "sheetmetal",["itemAmount"] = 1 },
		{ ["timer"] = 30,["item"] = "roadsigns",["itemAmount"] = 1 },
		{ ["timer"] = 30,["item"] = "syringe",["itemAmount"] = 3 },
		{ ["timer"] = 30,["item"] = "fishingrod",["itemAmount"] = 1 },
		{ ["timer"] = 30,["item"] = "plate",["itemAmount"] = 1 },
		{ ["timer"] = 30,["item"] = "aluminum",["itemAmount"] = 3 },
		{ ["timer"] = 30,["item"] = "copper",["itemAmount"] = 3 },
		{ ["timer"] = 30,["item"] = "lighter",["itemAmount"] = 1 },
		{ ["timer"] = 30,["item"] = "battery",["itemAmount"] = 1 },
		{ ["timer"] = 30,["item"] = "metalcan",["itemAmount"] = 1 }
	},
	["cemitery"] = {
		{ ["timer"] = 10,["item"] = "silk",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "cotton",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "plaster",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "pouch",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "WEAPON_SWITCHBLADE",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "acetone",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "slipper",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "water",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "copper",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "cigarette",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "lighter",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "elastic",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "rose",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "teddy",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "binoculars",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "camera",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "silvercoin",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "goldcoin",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "watch",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "bracelet",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "WEAPON_BRICK",["itemAmount"] = 3 },
		{ ["timer"] = 10,["item"] = "WEAPON_SHOES",["itemAmount"] = 2 },
		{ ["timer"] = 10,["item"] = "dices",["itemAmount"] = 1 },
		{ ["timer"] = 10,["item"] = "cup",["itemAmount"] = 1 }
	},
	["marshmallow"] = {
		{ ["timer"] = 10,["need"] = "sugar",["needAmount"] = 4,["item"] = "marshmallow",["itemAmount"] = 1 }
	},
	["animalmeat"] = {
		{ ["timer"] = 10,["need"] = "meat",["needAmount"] = 1,["item"] = "cookedmeat",["itemAmount"] = 1 }
	},
	["emptybottle"] = {
		{ ["timer"] = 2,["need"] = "emptybottle",["needAmount"] = 1,["item"] = "water",["itemAmount"] = 1 }
	},
	["packagebox"] = {
		{ ["timer"] = 5,["item"] = "packagebox",["itemAmount"] = 1 }
	},
	["foodjuice"] = {
		{ ["timer"] = 10,["item"] = "foodjuice",["itemAmount"] = 1 }
	},
	["foodburger"] = {
		{ ["timer"] = 10,["item"] = "foodburger",["itemAmount"] = 1 }
	},
	["foodbox"] = {
		{ ["timer"] = 10,["need"] = {
			{ ["item"] = "foodburger",["amount"] = 1 },
			{ ["item"] = "foodjuice",["amount"] = 1 }
		},["needAmount"] = 1,["item"] = "foodbox",["itemAmount"] = 1 }
	},
	["foodboxtoy"] = {
		{ ["timer"] = 10,["need"] = {
				{ ["item"] = "drugtoy",["amount"] = 1 }
			},["needAmount"] = 1,["item"] = "foodboxtoy",["itemAmount"] = 1
		}
	}
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- STEALPEDS
-----------------------------------------------------------------------------------------------------------------------------------------
StealPeds = {
	{ ["Item"] = "mouse", ["Min"] = 1, ["Max"] = 1 },
	{ ["Item"] = "pardeouro", ["Min"] = 1, ["Max"] = 2 },
	{ ["Item"] = "legos", ["Min"] = 1, ["Max"] = 2 },
	{ ["Item"] = "ominitrix", ["Min"] = 1, ["Max"] = 2 },
	{ ["Item"] = "bracelet", ["Min"] = 2, ["Max"] = 4 },
	{ ["Item"] = "domino", ["Min"] = 2, ["Max"] = 3 },
	{ ["Item"] = "floppy", ["Min"] = 2, ["Max"] = 3 },
	{ ["Item"] = "camisinha", ["Min"] = 1, ["Max"] = 2 },
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- STEALITENS
-----------------------------------------------------------------------------------------------------------------------------------------
StealItens = {
    { ["Item"] = "slipper",["Min"] = 1,["Max"] = 1 },
    { ["Item"] = "soap",["Min"] = 1,["Max"] = 1 },
    { ["Item"] = "pliers",["Min"] = 1,["Max"] = 1 },
    { ["Item"] = "deck",["Min"] = 1,["Max"] = 2 },
    { ["Item"] = "floppy",["Min"] = 1,["Max"] = 1 },
    { ["Item"] = "domino",["Min"] = 1,["Max"] = 2 },
    { ["Item"] = "brush",["Min"] = 1,["Max"] = 1 },
    { ["Item"] = "rimel",["Min"] = 1,["Max"] = 2 },
    { ["Item"] = "WEAPON_SHOES",["Min"] = 1,["Max"] = 3 },
    { ["Item"] = "xbox",["Min"] = 1,["Max"] = 3 },
    { ["Item"] = "playstation",["Min"] = 1,["Max"] = 1 },
    { ["Item"] = "watch",["Min"] = 1,["Max"] = 2 },
    { ["Item"] = "firecracker",["Min"] = 1,["Max"] = 1 },
    { ["Item"] = "WEAPON_WRENCH",["Min"] = 1,["Max"] = 1 },
    { ["Item"] = "camera",["Min"] = 1,["Max"] = 2 },
    { ["Item"] = "binoculars",["Min"] = 1,["Max"] = 1 },
    { ["Item"] = "hennessy",["Min"] = 1,["Max"] = 3 },
    { ["Item"] = "dewars",["Min"] = 1,["Max"] = 2 },
    { ["Item"] = "teddy",["Min"] = 1,["Max"] = 3 },
    { ["Item"] = "lighter",["Min"] = 1,["Max"] = 2 },
    { ["Item"] = "notepad",["Min"] = 1,["Max"] = 1 },
    { ["Item"] = "emptybottle",["Min"] = 1,["Max"] = 2 },
    { ["Item"] = "switchblade",["Min"] = 1,["Max"] = 1 },
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- HUNTERINFLUENCE
-----------------------------------------------------------------------------------------------------------------------------------------
HunterInfluence = {
	{ 2203.71,5595.54,53.73,400 },
	{ 2116.84,1943.06,93.63,400 },
	{ -2096.91,2341.5,33.28,400 }
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- WEBHOOK
-----------------------------------------------------------------------------------------------------------------------------------------
function SendWebhookMessage(webhook,message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({content = message}), { ['Content-Type'] = 'application/json' })
	end
end

local enviou = "https://discord.com/api/webhooks/1441401495961473105/4vbfESe3m-QvmfZRQd_R1okgBcSNqq7nEjQiCi33F6FsJ1ZK-GqF8eDQxC0rEI1mGjZE"
local pegou = "https://discord.com/api/webhooks/1441401565284925606/oCJcZPCW3eglt4W8pfLZis3RhVJxJ_MPctc6sPg3AqNfRwaBBnBiwdgqseGQDv81tZr4"
local stealpeds = "https://discord.com/api/webhooks/1441401773183996027/NvrYBPA7quf7BUhTHDz_WJLrNWSQ7KAC3a0SztXhHFM4aR5l_0bIxauEH0IgbqpXheeP"
local drugpeds = "https://discord.com/api/webhooks/1441401680607449088/3LZM3Qm-RAf2fg_Yc4z5mPgjMK_esU9CDoDXDR0vC1UOAS44y68HX87MI0NUTvhj_LXy"
-------------------------------------------------------------------------------------------------------------
-- TRASH
-------------------------------------------------------------------------------------------------------------
function Soul.Trash(Slot,Amount)
	local source = source
	local Slot = tostring(Slot)
	local Amount = parseInt(Amount)
	local Passport = vRP.Passport(source)
	
	if Passport then
		if vRPC.InsideVehicle(source) then
			return
		end
		if not Active[Passport] and not Player(source)["state"]["Handcuff"] and not exports["hud"]:Wanted(Passport) and GetPlayerRoutingBucket(source) < 900000 then
			if Amount <= 0 then Amount = 1 end

			local Inventory = vRP.Inventory(Passport)
			if not Inventory[Slot] or not Inventory[Slot]["item"] then
				return
			end

			local Split = splitString(Inventory[Slot]["item"],"-")
			local Full = Inventory[Slot]["item"]
			local Item = Split[1]

			if vRP.TakeItem(Passport,Full,Amount,true,Slot) then
				Player(source)["state"]["Buttons"] = false
				Player(source)["state"]["Cancel"] = false

				if not vRP.InsideVehicle(source) then
					vRPC._playAnim(source,false,{"pickup_object","pickup_low"},true)
					Active[Passport] = os.time() + 100

					SetTimeout(1000,function()
						vRPC._Destroy(source)
						vRPC._stopAnim(source,false)
						Active[Passport] = nil
					end)
				end

				TriggerClientEvent("inventory:Update",source,"Backpack")
				Player(source)["state"]["Buttons"] = false
				Player(source)["state"]["Cancel"] = false

				local PedUser = GetPlayerPed(source)
				local CoordsUser = GetEntityCoords(PedUser)
				
				exports["vrp"]:Embed("trash",
					"**Passaporte:** " .. Passport ..
					"\n**Item Descartado:** " .. itemName(Item) ..
					"\n**Quantidade:** " .. Amount .. "x" ..
					"\n**Slot:** " .. Slot ..
					"\n**Local:** " .. mathLength(CoordsUser["x"]) .. ", " .. mathLength(CoordsUser["y"]) .. ", " .. mathLength(CoordsUser["z"]) ..
					"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
				0x95a5a6)
			end
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Inventory()
    local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		local Inventory = {}
		local Inv = vRP.Inventory(Passport)

		for Index,v in pairs(Inv) do
			if (parseInt(v["amount"]) <= 0 or not itemBody(v["item"])) then
				vRP._RemoveItem(Passport,v["item"],parseInt(v["amount"]),false)
			else
				v["amount"] = parseInt(v["amount"])
				v["peso"] = itemWeight(v["item"])
				v["index"] = itemIndex(v["item"])
				v["name"] = itemName(v["item"])
				v["key"] = v["item"]
				v["slot"] = Index

				-- v["desc"] = "<item>"..v["name"].."</item>"

				-- local Split = splitString(v["item"])
				local Description = itemDescription(v["item"])

				if Description then
					v["desc"] = Description
				else
					v["desc"] = ""
				end
				-- if Description then
				-- 	v["desc"] = v["desc"].."<br><description>"..Description.."</description>"
				-- else
				-- 	if Split[1] == "vehkey" then
				-- 		v["desc"] = v["desc"].."<br><description>Placa do Veículo: <green>"..Split[2].."</green>.</description>"
				-- 	end

				-- 	if Split[1] == "suitcase" or Split[1] == "protectorcase" then
				-- 		v["desc"] = v["desc"].."<br><description>Contém <green>$"..parseFormat(Split[2]).."</green>.</description>"
				-- 	end
					
				-- 	if Split[1] == "WEAPON_SMG" or Split[1] == "WEAPON_PUMPSHOTGUN" or Split[1] == "WEAPON_CARBINERIFLE" or Split[1] == "WEAPON_STUNGUN" or Split[1] == "WEAPON_PISTOL" or Split[1] == "WEAPON_COMBATPISTOL" or Split[1] == "WEAPON_HEAVYPISTOL" or Split[1] == "WEAPON_NIGHTSTICK" or Split[1] == "WEAPON_MOLOTOV" or Split[1] == "WEAPON_SMOKEGRENADE" or Split[1] == "WEAPON_SMOK2GRENADE" and Split[3] then
				-- 		local Identity = vRP.Identity(Split[3])
				-- 		if Identity then
				-- 			v["desc"] = v["desc"].."<br><description>Registrada por: <green>"..Identity["name"].." "..Identity["name2"].."</green>.</description>"
				-- 		end
				-- 	end
				-- end

				-- local Max = itemMaxAmount(v["item"])
				-- if not Max then
				-- 	Max = "S/L"
				-- end
				
				-- v["desc"] = v["desc"].."<br><legenda>Economia: <r>"..parseFormat(itemEconomy(v["item"])).."</r> <s>|</s> Máximo: <r>"..Max.."</r></legenda>"

                v["durabilityPercent"] = getDurability(v["item"])

				Inventory[Index] = v
			end
		end

		return Inventory,vRP.InventoryWeight(Passport),vRP.GetWeight(Passport)
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SEND
-----------------------------------------------------------------------------------------------------------------------------------------
local itemMedic = {
	["medkit"] = true,
	["desfibrilador"] = true
}

local webhookMedic = ""

function Soul.Send(Slot,Amount)
	local source = source
	local Slot = tostring(Slot)
	local Amount = parseInt(Amount,true)
	if Amount < 1 then
		Amount = 1
	end
	local Passport = vRP.Passport(source)
	if Passport and not Active[Passport] and not exports["hud"]:Wanted(Passport) then
		local ClosestPed = vRPC.ClosestPed(source,2)
		if ClosestPed then
			local OtherPassport = vRP.Passport(ClosestPed)

			Active[Passport] = os.time() + 100

			local Inv = vRP.Inventory(Passport)
			if not Inv[Slot] or not Inv[Slot]["item"] then
				Active[Passport] = nil

				return
			end

			local Item = Inv[Slot]["item"]

			if vRP.CheckDamaged(Item) then
				TriggerClientEvent("Notify", source, "negado", "Itens danificados não podem ser enviados!", 8000)
				Active[Passport] = nil
				return
			end

			if itemBlock(Item) then
				TriggerClientEvent("Notify", source, "negado", "Você não pode enviar este item!", 8000)
				Active[Passport] = nil
				return
			end

			if not sendItem(Item) then
				if not string.find(Item, 'POLICE_W') or (string.find(Item, 'POLICE_W') and not vRP.HasService(OtherPassport, 'Police')) then
					TriggerClientEvent("Notify", source, "negado", "Este item não pode ser enviado!", 8000)
					Active[Passport] = nil
					return
				end
			end

			if sendItemPolice(Item) then
				if not vRP.HasService(OtherPassport, 'Police') then
					TriggerClientEvent("Notify", source, "negado", "Este item só pode ser enviado para policiais em serviço!", 8000)
					Active[Passport] = nil
					return
				end
			end

			if sendItemHP(Item) then
				if not vRP.HasService(OtherPassport, 'Paramedic01') and not vRP.HasService(OtherPassport, 'Paramedic02') then
					TriggerClientEvent("Notify", source, "negado", "Este item só pode ser enviado para medicos em serviço!", 8000)
					Active[Passport] = nil
					return
				end
			end

			if vRP.HasGroup(OtherPassport, "Kids") then
				local Split = splitString(Item, "-")
				local baseItem = Split[1] or Item
				local iType = itemType(Item)
				if iType == "Armamento" and baseItem ~= "WEAPON_WRENCH" and baseItem ~= "WEAPON_FLASHLIGHT" and baseItem ~= "WEAPON_PETROLCAN" and baseItem ~= "WEAPON_SNOWBALL" then
					TriggerClientEvent("Notify", source, "negado", "Não é possível enviar este item para esta pessoa.", 8000)
					Active[Passport] = nil
					return
				elseif iType == "Munição" and baseItem ~= "WEAPON_PETROLCAN_AMMO" then
					TriggerClientEvent("Notify", source, "negado", "Não é possível enviar este item para esta pessoa.", 8000)
					Active[Passport] = nil
					return
				elseif iType == "Throwing" then
					TriggerClientEvent("Notify", source, "negado", "Não é possível enviar este item para esta pessoa.", 8000)
					Active[Passport] = nil
					return
				end
			end

			
			if not vRP.MaxItens(OtherPassport,Item,Amount) then
				if (vRP.InventoryWeight(OtherPassport) + itemWeight(Item) * Amount) <= vRP.GetWeight(OtherPassport) then
					Active[Passport] = os.time() + 3
					Player(source)["state"]["Cancel"] = true
					Player(source)["state"]["Buttons"] = true
					Player(ClosestPed)["state"]["Cancel"] = true
					Player(ClosestPed)["state"]["Buttons"] = true
					vRPC._CreateObjects(source,"mp_safehouselost@","package_dropoff","prop_paper_bag_small",16,28422,0.0,-0.05,0.05,180.0,0.0,0.0)
					
					CreateScheduler(Passport, 3000, function()
                        vRPC._Destroy(source)
                        Active[Passport] = nil
                        Player(source)["state"]["Cancel"] = false
                        Player(source)["state"]["Buttons"] = false
                        Player(ClosestPed)["state"]["Cancel"] = false
                        Player(ClosestPed)["state"]["Buttons"] = false

						local metadatas = Inv[Slot]['metadatas']
                        if vRP.TakeItem(Passport,Item,Amount,true,Slot) then
                            vRP._GiveItem(OtherPassport,Item,Amount,true,nil,metadatas)
                            TriggerClientEvent("inventory:Update",source,"Backpack")
                            TriggerClientEvent("inventory:Update",ClosestPed,"Backpack")

							local Coords = GetEntityCoords(GetPlayerPed(source))
							local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)

							exports["vrp"]:Embed("SendItem",
								"**Passaporte:** "..Passport..
								"\n**ID 2:** "..OtherPassport..
								"\n**Item:** "..Item..
								"\n**Quantidade:** "..Amount..
								"\n**Coordenadas:** "..CoordText..
								os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S"),
							0xa3c846)
                            local Split = splitString(Item,"-")
                            Item = Split[1]
                            if vRP.HasPermission(Passport,"Paramedic01") and itemMedic[Item] then
                                SendWebhookMessage(webhookMedic,"```prolog\n[ID]: "..Passport.."\n[ID 2]: "..OtherPassport.."\n[ITEM]: "..Item.."\n[QUANTIDADE]: "..Amount.." "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")
                            end
                        end
                    end)
				else
					TriggerClientEvent("Notify",source,"negado","Mochila cheia.","important",5000)
				end
			else
				TriggerClientEvent("Notify",source,"negado","Limite atingido.","important",5000)
			end

			Active[Passport] = nil
		end
	end
end
--------------------------------------------------------------------------------------------------------------------------------
-- WATERS
-----------------------------------------------------------------------------------------------------------------------------------------
local Waters = {
	["scuba"] = true,
	["perola"] = true,
	["fishingrod"] = true,
	["bed1"] = true,
	["bed2"] = true,
	["bed3"] = true,
	["bed4"] = true,
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- WET ITEMS
-----------------------------------------------------------------------------------------------------------------------------------------
local WettableItems = {
	["dollars2"] = true,
	["k9"] = true,
	["ice"] = true,
	["metanol"] = true,
	["rebite"] = true,
	["ritalina"] = true,
	["ritakill"] = true,
	["metafury"] = true,
}

local WettableTypes = {
	-- ["Armamento"] = true,
	-- ["Munição"] = true,
}

RegisterServerEvent("inventory:PlayerInWater")
AddEventHandler("inventory:PlayerInWater", function()
	local source = source
	local Passport = vRP.Passport(source)
	if not Passport then return end

	local Inventory = vRP.Inventory(Passport)
	if not Inventory then return end

	if not WetSlots[Passport] then
		WetSlots[Passport] = {}
	end

	local wetCount = 0
	for slot, data in pairs(Inventory) do
		if data and data["item"] then
			local Split = splitString(data["item"], "-")
			local Item = Split[1]
			local Type = itemType(data["item"])

			if WettableItems[Item] or WettableTypes[Type] then
				WetSlots[Passport][tostring(slot)] = true
				wetCount = wetCount + 1
			end
		end
	end

	if wetCount > 0 then
		TriggerClientEvent("Notify", source, "important", "Seus itens ficaram <b>molhados</b>. Use um <b>secador</b> para secá-los.", 7000)
	end
end)

function Soul.InIlegal(Slot,Amount)
	local source = source
	local Passport = vRP.Passport(source)
	if not Passport then return end

	if not vRP.HasGroup(Passport, "Ilegal") then
		return false
	end

	return true
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- USE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Use(Slot,Amount)
	local source = source

	if Player(source).state.inLateGame then 
		return 
	end 
	
    local Slot = tostring(Slot)
	local Amount = parseInt(Amount)
	local Passport = vRP.Passport(source)

	if Passport and not Active[Passport] and not Player(source)["state"]["Arena"] then
		if Amount <= 0 then Amount = 1 end

		local Inventory = vRP.Inventory(Passport)
		if not Inventory[Slot] or not Inventory[Slot]["item"] then
			return
		end

		local Split = splitString(Inventory[Slot]["item"],"-")
		local Full = Inventory[Slot]["item"]
		local metadatas = Inventory[Slot]["metadatas"] or {}
		local Item = Split[1]

		if Player(source)["state"]["Handcuff"] and Item ~= "lockpick" then
			return
		end

		if Item == "handcuff" and Player(source)["state"]["Carry"] then
			return
		end

		if getDurability(Full) == 0 then
			vRP.TakeItem(Passport,Full,1,true,Slot)
			TriggerClientEvent("Notify",source,"important","<b>"..itemName(Item).."</b> danificado.",5000)
			TriggerClientEvent("inventory:Update",source,"Backpack")
			return
		end

		if WetSlots[Passport] and WetSlots[Passport][Slot] and Item ~= "secador" then
			TriggerClientEvent("Notify",source,"important","<b>"..itemName(Item).."</b> está molhado. Use um <b>secador</b>.",5000)
			return
		end

		if Item ~= "rope" and Item ~= "ropepolicial" and Item ~= "soap" then
			if (Waters[Item] and not vCLIENT.Water(source)) or (not Waters[Item] and vCLIENT.Water(source)) then
				return
			end
		end

		if vRP.HasGroup(Passport, "Kids") then
			if itemType(Full) == "Armamento" then
				if Item ~= "WEAPON_WRENCH" and Item ~= "WEAPON_FLASHLIGHT" and Item ~= "WEAPON_SNOWBALL" and Item ~= "WEAPON_PETROLCAN" then
					TriggerClientEvent("Notify", source, "negado", "Você não pode equipar este item.", 5000)
					return
				end
			elseif itemType(Full) == "Munição" then
				if Item ~= "WEAPON_PETROLCAN_AMMO" then
					TriggerClientEvent("Notify", source, "negado", "Você não pode usar este item.", 5000)
					return
				end
			elseif itemType(Full) == "Throwing" and Item ~= "WEAPON_SNOWBALL" and Item ~= "WEAPON_ACIDPACKAGE" then
				TriggerClientEvent("Notify", source, "negado", "Você não pode usar este item.", 5000)
				return
			end
		end

		local isWeaponWrench = (Item == "WEAPON_WRENCH" or Item == "WEAPON_STUNGUN")
		if itemType(Full) == "Armamento" and parseInt(Slot) <= 5 and (not Player(source)["state"]["Safezone"] or isWeaponWrench) then
			if vRPC.InsideVehicle(source) and not itemVehicle(Full) then
				return
			end
			if Player(source)["state"]["Punicao2"] and itemAmmo(Item) then
				TriggerClientEvent("Notify",source,"negado","Você não pode equipar armamento durante a amarração.",5000)
				return
			end
			local aphCooldown = Player(source)["state"]["APHReviveCooldown"]
			if aphCooldown and os.time() < aphCooldown and not isWeaponWrench then
				local remaining = aphCooldown - os.time()
				local mins = math.floor(remaining / 60)
				local secs = remaining % 60
				local timeStr = mins > 0 and (mins .. "m " .. secs .. "s") or (secs .. "s")
				TriggerClientEvent("Notify",source,"negado","Você não pode puxar armas por mais <b>" .. timeStr .. "</b> (reanimação APH).",5000)
				return
			end

			if vCLIENT.ReturnWeapon(source) then
				local Check,Ammo,Hash = vCLIENT.StoreWeapon(source)
				if Check then
					local wHash = itemAmmo(Hash)
					if wHash then
						if Ammo > 0 then
							if not Ammos[Passport] then
								Ammos[Passport] = {}
							end

							Ammos[Passport][wHash] = Ammo
						else
							if Ammos[Passport] and Ammos[Passport][wHash] then
								Ammos[Passport][wHash] = nil
							end
						end
					end

					PlayerWeapons[Passport] = nil

					TriggerClientEvent("NotifyItens",source,{ "-",itemIndex(Hash),1,itemName(Hash) })
					exports["inventory"]:CleanWeapons(Passport,false)
				end
			else
				local Ammo = 0
				local weaponName = Item
				local isPolice = false

				if string.find(Item,'POLICE_') then
					local name = Item:sub(8)
					weaponName = name
					isPolice = true
					if not vRP.HasService(Passport, 'Police') and not vRP.HasGroup(Passport, 'Altocomando') then
						TriggerClientEvent("Notify",source,"negado","Você não pode usar esse armamento.",5000)
						return false
					end
				end
				local wHash = itemAmmo(Item)
				if wHash then
					if not Ammos[Passport] then
						Ammos[Passport] = {}
					end
					
					if not Ammos[Passport][wHash] then
						Ammos[Passport][wHash] = 0
					else
						Ammo = Ammos[Passport][wHash]
					end
				end

				if not Attachs[Passport] then
					Attachs[Passport] = {}
				end

				if not Attachs[Passport][Item] then
					Attachs[Passport][Item] = {}
				end

				PlayerWeapons[Passport] = Item
				
				if vCLIENT.TakeWeapon(source,weaponName,Ammo,Attachs[Passport][Item],nil,isPolice) then
					TriggerClientEvent("NotifyItens",source,{ "+",itemIndex(Full),1,itemName(Full) })
				end
			end
		elseif itemType(Full) == "Munição" then
			local Ammo = vCLIENT.InfoWeaponAmmo(source)
			local Weapon = PlayerWeapons[Passport]
			local Hash = ""
			if Weapon and string.find(Weapon,"POLICE_") then
				Hash = Weapon:sub(8)
			else
				Hash = Weapon
			end

			if Weapon == "WEAPON_PETROLCAN" then
				if (Ammo + Amount) > 4500 then
					Amount = 4500 - Ammo
				end
			else
				if (Ammo + Amount) > 250 then
					Amount = 250 - Ammo
				end
			end

			if Item ~= itemAmmo(Weapon) or Amount <= 0 then
				return
			end

			if vRP.TakeItem(Passport,Full,Amount,false,Slot) then
				if not Ammos[Passport] then
					Ammos[Passport] = {}
				end

				Ammos[Passport][Item] = Ammo + Amount
				
				TriggerClientEvent("NotifyItens",source,{ "+",itemIndex(Full),Amount,itemName(Full) })
				TriggerClientEvent("inventory:Update",source,"Backpack")
				vCLIENT._Reloading(source,Hash,Amount)
			end
		elseif itemType(Full) == "Throwing" then
			if vCLIENT.ReturnWeapon(source) then
				local Check,Ammo,Hash = vCLIENT.StoreWeapon(source)

				if Check then
					local wHash = itemAmmo(Hash)
					if wHash then
						if Ammo > 0 then
							if not Ammos[Passport] then
								Ammos[Passport] = {}
							end

							Ammos[Passport][wHash] = Ammo
						else
							if Ammos[Passport] and Ammos[Passport][wHash] then
								Ammos[Passport][wHash] = nil
							end
						end
					end

					TriggerClientEvent("NotifyItens",source,{ "-",itemIndex(Hash),1,itemName(Hash) })
					exports["inventory"]:CleanWeapons(Passport,false)
				end
			else
				if vCLIENT.TakeWeapon(source,Item,1,nil,Full) then
					TriggerClientEvent("NotifyItens",source,{ "+",itemIndex(Full),1,itemName(Full) })
				end
			end
			elseif Item == "ATTACH_FLASHLIGHT" or Item == "ATTACH_CROSSHAIR" or Item == "ATTACH_MAGAZINE" or Item == "ATTACH_GRIP" or Item == "ATTACH_SILENCER" then
				local Weapon = vCLIENT.ReturnWeapon(source)
				if Weapon then
					local w = tostring(Weapon)
					if vCLIENT.CheckAttachs(source, Item, Weapon) then
						EnsureAttachs(Passport, w)

						if not Attachs[Passport][w][Item] then
							if vRP.TakeItem(Passport, Full, 1, false, Slot) then
								TriggerClientEvent("NotifyItens", source, { "+", itemIndex(Full), 1, itemName(Full) })
								TriggerClientEvent("inventory:Update", source, "Backpack")
								Attachs[Passport][w][Item] = true
								vCLIENT._putAttachs(source, Item, Weapon)
							end
						else
							TriggerClientEvent("Notify", source, "negado", "O armamento já possui o componente equipado.", "important", 5000)
						end
					else
						TriggerClientEvent("Notify", source, "important", "O armamento não possui suporte ao componente.", 5000)
					end
				end
		elseif Use[Item] then
			local Exec = Use[Item]
			if type(Exec) == "function" then
				local success, result = pcall(Exec,source,Passport,Amount,Slot,Full,Item,Split,metadatas)
				if not success then
				end
			end
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:SAVETEMPORARY
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("inventory:saveTemporary",function(Passport)
	exports["inventory"]:CleanWeapons(Passport,false)

	if not Temporary[Passport] and Ammos[Passport] and Attachs[Passport] then
		Temporary[Passport] = {
			["Ammos"] = Ammos[Passport],
			["Attachs"] = Attachs[Passport]
		}

		Attachs[Passport] = {
			["WEAPON_COMBATPISTOL"] = {
				["ATTACH_FLASHLIGHT"] = true
			},
			["WEAPON_PISTOL_MK2"] = {
				["ATTACH_FLASHLIGHT"] = true,
				["ATTACH_CROSSHAIR"] = true
			}
		}

		Ammos[Passport] = {
			["WEAPON_PISTOL_AMMO"] = 250
		}
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:APPLYTEMPORARY
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("inventory:applyTemporary",function(Passport)
	exports["inventory"]:CleanWeapons(Passport,true)

	if Temporary[Passport] and Ammos[Passport] and Attachs[Passport] then
		Attachs[Passport] = Temporary[Passport]["Attachs"]
		Ammos[Passport] = Temporary[Passport]["Ammos"]
		Temporary[Passport] = nil
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CANCEL
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Cancel()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if Active[Passport] ~= nil then
			Active[Passport] = nil

            --@Note mata qualquer função de tipo item do player que estiver na fila de execução
            SchedulerKillByType(Passport, "item")
            
			vGARAGE._UpdateHotwired(source,false)
			Player(source)["state"]["Buttons"] = false
			TriggerClientEvent("Progress",source,"Cancelando",1000)

			if VerifyObjects[Passport] then
				local Model = VerifyObjects[Passport][1]
				local Hash = VerifyObjects[Passport][2]

				if Trashs[Model] then
					if Trashs[Model][Hash] then
						Trashs[Model][Hash] = nil
					end
				end

				VerifyObjects[Passport] = nil
			end

			if VerifyAnimals[Passport] then
				local Model = VerifyAnimals[Passport][1]

				if Animals[Model] then
					local netObjects = VerifyAnimals[Passport][2]

					if Animals[Model][netObjects] then
						Animals[Model][netObjects] = Animals[Model][netObjects] - 1
						VerifyAnimals[Passport] = nil
					end
				end
			end
		end

		if Carry[Passport] then
			if vRP.Passport(Carry[Passport]) then
				TriggerClientEvent("inventory:Carry",Carry[Passport],nil,"Detach")
				Player(Carry[Passport])["state"]["Carry"] = false
				vRPC._Destroy(Carry[Passport])
			end
	
			Carry[Passport] = nil
		end

		if Scanners[Passport] then
			TriggerClientEvent("inventory:updateScanner",source,false)
			TriggerClientEvent("inventory:ScannerBlips",source)
			Player(source)["state"]["Buttons"] = false
			Player(source)["state"]["Scanner"] = false
			Scanners[Passport] = nil
		end

		if Player(source)["state"]["Camera"] then
			TriggerClientEvent("inventory:Camera",source)
		end

		vRPC._Destroy(source)
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- VERIFYWEAPON
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.VerifyWeapon(Item,Ammo, isPolice)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and not vRP.ConsultItem(Passport,Item,1) then
		local Ammunation = itemAmmo(Item)
		if Ammunation and Ammos[Passport] and Ammos[Passport][Ammunation] then
			if Ammo and Ammo > 0 then
				Ammos[Passport][Ammunation] = Ammo
			end

			if Ammos[Passport][Ammunation] > 0 then
				vRP._GenerateItem(Passport,Ammunation,Ammos[Passport][Ammunation])
				Ammos[Passport][Ammunation] = nil
			end
		end

		if Attachs[Passport] and Attachs[Passport][Item] then
			for Component,_ in pairs(Attachs[Passport][Item]) do
			--	vRP.GenerateItem(Passport,Component,1)
			end

			Attachs[Passport][Item] = nil
		end

		TriggerClientEvent("inventory:Update",source,"Backpack")
		exports["inventory"]:CleanWeapons(Passport,false)

		return false
	end

	return true
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKEXISTWEAPONS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.CheckExistWeapons(Item, isPolice)
	local source = source
	local Passport = vRP.Passport(source)
	
	if isPolice then
		Item = 'POLICE_'..Item
	end

	if Passport and Item ~= "" and Item and not vRP.ConsultItem(Passport,Item,1) then
		return true
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- REMOVETHROWING
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.RemoveThrowing(Item)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and Item ~= "" and Item ~= nil then
		vRP._TakeItem(Passport,Item,1)
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PREVENTWEAPONS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.PreventWeapons(Item,Ammo)
	local source = source
	local Passport = vRP.Passport(source)
	Item = PlayerWeapons[Passport]
	if Passport and Ammos[Passport] then
		local Ammunation = itemAmmo(Item)

		if Ammunation and Ammos[Passport][Ammunation] then
			if Ammo > 0 then
				Ammos[Passport][Ammunation] = Ammo
			else
				Ammos[Passport][Ammunation] = nil
				exports["inventory"]:CleanWeapons(Passport,false)
			end
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- VerifyObjects
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.VerifyObjects(Entity,Service)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and not Active[Passport] then
		if Service == "Parkimeter" then
			local ConsultNails = vRP.InventoryItemAmount(Passport,"WEAPON_NAIL_AMMO")
			if ConsultNails[1] <= 0 then
				TriggerClientEvent("Notify",source,"important","Você precisa de <b>1x "..itemName("WEAPON_NAIL_AMMO").."</b>.","Atenção",5000)
				return
			end
		elseif Service == "Gasoline" then
			if not vCLIENT.CheckWeapon(source,"WEAPON_PETROLCAN") then
				TriggerClientEvent("Notify",source,"important","Você precisa colocar o <b>"..itemName("WEAPON_PETROLCAN").."</b> em mãos.","Atenção",5000)
				return
			end
		end

		if Entity[1] ~= nil and Entity[2] ~= nil and Entity[4] ~= nil then
			local Hash = Entity[1]
			local Model = Entity[2]
			local Coords = Entity[4]

			if not VerifyObjects[Passport] then
				if not Trashs[Model] then
					Trashs[Model] = {}
				end

				for k,v in pairs(Trashs[Model]) do
					if #(v["Coords"] - Coords) <= 0.75 and os.time() <= v["timer"] then
						local Cooldown = MinimalTimers(v["timer"] - os.time())
						TriggerClientEvent("Notify",source,"important","Aguarde <b>" .. Cooldown .. "</b>.",false,5000)
						return
					end
				end

				if Service == "Parkimeter" then
					vRP._RemoveItem(Passport,"WEAPON_NAIL_AMMO",1,true)
				end

				if Service == "CarWreck" then
					Active[Passport] = os.time() + 30
					TriggerClientEvent("Progress",source,"Vasculhando",30000)
					vRPC._playAnim(source,false,{ "anim@amb@clubhouse@tutorial@bkr_tut_ig3@","machinic_loop_mechandplayer" },true)
				elseif Service == "Gasoline" then
					Active[Passport] = os.time() + 600
					TriggerClientEvent("Progress",source,"Roubando",60000)
					vRPC._playAnim(source,false,{ "anim@amb@clubhouse@tutorial@bkr_tut_ig3@","machinic_loop_mechandplayer" },true)

					SetTimeout(50000,function()
						vRPC._PlaySound(source,"Beep_Green","DLC_HEIST_HACKING_SNAKE_SOUNDS")

						local Service = vRP.NumPermission("Police", nil, true)
						for Passports,Sources in pairs(Service) do
							async(function()
								TriggerClientEvent("NotifyPush",Sources,{ code = 31,title = "Roubo de Gasolina",x = Coords["x"],y = Coords["y"],z = Coords["z"],criminal = "Alarme de segurança",blipColor = 44 })
							end)
						end
					end)
				else
					Active[Passport] = os.time() + 10
					TriggerClientEvent("Progress",source,"Vasculhando",10000)
					vRPC._playAnim(source,false,{ "amb@prop_human_bum_bin@base","base" },true)
				end

				VerifyObjects[Passport] = { Model,Hash }
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("inventory:Close",source)

				Trashs[Model][Hash] = { ["Coords"] = Coords,["timer"] = os.time() + 3600 }

				CreateScheduler(Passport, 10000, function()
                    Active[Passport] = nil
                    vRPC._stopAnim(source,false)
                    Player(source)["state"]["Buttons"] = false

                    local itemSelect = { "",1 }

                    if Service == "Lixeiro" then
                        itemSelect = { "materialreciclavel",math.random(20,35) }
                    elseif Service == "Jornaleiro" then
                        itemSelect = { "newspaper",math.random(3) }
                    elseif Service == "Parkimeter" then
                        local randPark = math.random(70)
                        if parseInt(randPark) >= 31 and parseInt(randPark) <= 60 then
                            itemSelect = { "goldcoin",math.random(2,4) }
                        elseif parseInt(randPark) <= 30 then
                            itemSelect = { "silvercoin",math.random(3,6) }
                        end
                    elseif Service == "CarWreck" then
                        itemSelect = { "scrap",math.random(6,12) }
                    elseif Service == "Gasoline" then
                        local randGasoline = math.random(15)
                        if parseInt(randGasoline) >= 0 and parseInt(randGasoline) <= 10 then
                            itemSelect = { "WEAPON_PETROLCAN_AMMO",math.random(500,1000) }
                        end
                    end

                    if itemSelect[1] == "" then
                        if Service == "Parkimeter" then
                            local Players = vRPC.ClosestPeds(source,10)
                            for _,v in pairs(Players) do
                                async(function()
                                    TriggerClientEvent("Notify",v,"important","Um <b>Parquímetro</b> próximo a você irá explodir em <b>10 Segundos</b>.",false,10000)
                                end)
                            end

                            SetTimeout(10000,function()
                                TriggerClientEvent("vRP:Explosion",source,Coords)
                            end)
                        elseif Service == "Gasoline" then
                            local Players = vRPC.ClosestPeds(source,10)
                            for _,v in pairs(Players) do
                                async(function()
                                    TriggerClientEvent("Notify",v,"important","Uma <b>Bomba de Gasolina</b> próxima a você irá explodir em <b>30 Segundos</b>.",false,30000)
                                end)
                            end

                            SetTimeout(30000,function()
                                TriggerClientEvent("vRP:Explosion",source,Coords)
                            end)
                        elseif Service == "Gasoline" then
                            TriggerClientEvent("Notify",source,"negado","<b>Bomba de Gasolina</b> vazia.","important",5000)
                        else
                            TriggerClientEvent("Notify",source,"negado","Nada encontrado.","important",5000)
                        end

                    else
                        if (vRP.InventoryWeight(Passport) + itemWeight(itemSelect[1]) * itemSelect[2]) <= vRP.GetWeight(Passport) then
                            vRP._GenerateItem(Passport,itemSelect[1],itemSelect[2],true)
                        else
                            TriggerClientEvent("Notify",source,"negado","Mochila cheia.","important",5000)
                            Trashs[Model][Hash] = nil
                        end
                    end

                    VerifyObjects[Passport] = nil
                end)
			end
		else
			TriggerClientEvent("Notify",source,"negado","Nada encontrado.","important",5000)
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:SPRAYVEHICLECONSUME
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("inventory:sprayVehicleConsume")
AddEventHandler("inventory:sprayVehicleConsume", function(Passport, Full, Slot)
	local source = source
	if vRP.Passport(source) == Passport then
		vRP._TakeItem(Passport, Full, 1, true, Slot)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:SPRAYVEHICLESYNC
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("inventory:sprayVehicleSync")
AddEventHandler("inventory:sprayVehicleSync", function(vehicleNetId, primaryColor, secondaryColor)
	local source = source
	if source and not exports.admin:checkAndRegisterEventUsage(source, 'inventory:sprayVehicleSync') then
		return
	end

	TriggerClientEvent("inventory:sprayVehicleSync", -1, vehicleNetId, primaryColor, secondaryColor)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:APPLYPLATE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("inventory:applyPlate")
AddEventHandler("inventory:applyPlate",function(Entity)
	local source = source
	local consultItem = {}
	local Plate = Entity[1]
	local Passport = vRP.Passport(source)
	if Passport and not Active[Passport] then
		if not Plates[Plate] then
			consultItem = vRP.InventoryItemAmount(Passport,"plate")
			if consultItem[1] <= 0 then
				TriggerClientEvent("Notify",source,"negado","Precisa de <b>1x " .. itemName("plate") .. "</b>.",
					"Atenção",5000)
				return
			end
		end

		-- local consultPliers = vRP.InventoryItemAmount(Passport,"pliers")
		-- if consultPliers[1] <= 0 then
		-- 	TriggerClientEvent("Notify",source,"negado","Precisa de <b>1x " .. itemName("pliers") .. "</b>.","Atenção",5000)
		-- 	return
		-- end

		if Plates[Plate] ~= nil then
			if os.time() < Plates[Plate][1] then
				local plateTimers = parseInt(Plates[Plate][1] - os.time())
				if plateTimers ~= nil then
					TriggerClientEvent("Notify",source,"important","Aguarde " .. CompleteTimers(plateTimers) .. ".",false,5000)
				end

				return
			end
		end

		Active[Passport] = os.time() + 10
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("Progress",source,"Trocando",10000)
		vRPC._playAnim(source,false,{ "anim@amb@clubhouse@tutorial@bkr_tut_ig3@","machinic_loop_mechandplayer" },true)

		CreateScheduler(Passport, 10000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if not Plates[Plate] then
                if vRP.TakeItem(Passport,consultItem[2],1,true) then
                    local newPlate = vRP.GeneratePlate()
                    TriggerEvent("plateEveryone",Entity[4])
                    Plates[newPlate] = { os.time() + 3600,Plate }

                    local Network = NetworkGetEntityFromNetworkId(Entity[4])
                    if DoesEntityExist(Network) and not IsPedAPlayer(Network) and GetEntityType(Network) == 2 then
                        SetVehicleNumberPlateText(Network,newPlate)
                    end

                    TriggerEvent("garages:updatePlateSpawn", Plate, newPlate)
                end
            else
                local Network = NetworkGetEntityFromNetworkId(Entity[4])
                if DoesEntityExist(Network) and not IsPedAPlayer(Network) and GetEntityType(Network) == 2 then
                    SetVehicleNumberPlateText(Network,Plates[Plate][2])
                end

                if math.random(100) >= 50 then
                    vRP._GenerateItem(Passport,"plate",1,true)
                else
                    TriggerClientEvent("Notify",source,"important","Após remove-la a mesma quebrou.",false,5000)
                end

                TriggerEvent("plateReveryone",Entity[4])
                Plates[Plate] = nil
            end
        end)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- STEALTRUNK
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.StealTrunk(Entity)
	local source = source
	local Plate = Entity[1]
	local Network = Entity[4]
	local vehModels = Entity[2]
	local Passport = vRP.Passport(source)
	if Passport and not Active[Passport] then
		if not vCLIENT.CheckWeapon(source,"WEAPON_CROWBAR") then
			TriggerClientEvent("Notify",source,"important","Você precisa colocar o <b>" .. itemName("WEAPON_CROWBAR") .. "</b> em mãos.","Atenção",5000)
			return
		end

		if not vRP.PassportPlate(Plate) then
			if not Trunks[Plate] then
				Trunks[Plate] = os.time()
			end

			if os.time() >= Trunks[Plate] then
				vRPC._playAnim(source,false,{ "anim@amb@clubhouse@tutorial@bkr_tut_ig3@","machinic_loop_mechandplayer" },true)
				Active[Passport] = os.time() + 100

				if exports['taskbar']:Taskbar(source, 2, 30) then
					Active[Passport] = os.time() + 20
					Player(source)["state"]["Buttons"] = true
					TriggerClientEvent("Progress",source,"Vasculhando",20000)
					TriggerClientEvent("player:VehicleDoors",source,Network,"open")

					CreateScheduler(Passport, 20000, function()
                        Active[Passport] = nil
                        vRPC._stopAnim(source,false)
                        Player(source)["state"]["Buttons"] = false
                        TriggerClientEvent("player:VehicleDoors",source,Network,"close")

                        if os.time() >= Trunks[Plate] then
                            local randItens = math.random(#StealItens)
                            if math.random(250) <= StealItens[randItens]["rand"] then
                                local randAmounts = math.random(StealItens[randItens]["min"],
                                    StealItens[randItens]["max"])

                                if (vRP.InventoryWeight(Passport) + itemWeight(StealItens[randItens]["item"]) * randAmounts) <= vRP.GetWeight(Passport) then
                                    vRP._GenerateItem(Passport,StealItens[randItens]["item"],randAmounts,true)
                                    Trunks[Plate] = os.time() + 3600
                                else
                                    TriggerClientEvent("Notify",source,"negado","Mochila cheia.","important",5000)
                                end
                            else
                                TriggerClientEvent("Notify",source,"negado","Nada encontrado.","important",5000)
                                Trunks[Plate] = os.time() + 3600
                            end
                        end
                    end)
				else
					TriggerClientEvent("inventory:vehicleAlarm",source,Network,Plate)
					vRPC._stopAnim(source,false)
					Active[Passport] = nil

					local Coords = vRP.GetEntityCoords(source)
					local Service = vRP.NumPermission("Police", nil, true)
					for Passports,Sources in pairs(Service) do
						async(function()
							TriggerClientEvent("NotifyPush",Sources,{ code = 31,title = "Roubo de Veículo",x = Coords["x"],y = Coords["y"],z = Coords["z"],vehicle = VehicleName(vehModels) .. " - " .. Plate,blipColor = 44 })
						end)
					end
				end
			else
				TriggerClientEvent("Notify",source,"negado","Nada encontrado.","important",5000)
			end
		else
			TriggerClientEvent("Notify",source,"important","Veículo protegido pela seguradora.","Atenção",1000)
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ANIMALS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Animals(Entity)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if Entity[2] ~= nil and Entity[3] ~= nil then
			local Item = "switchblade"
			local consultItem = vRP.InventoryItemAmount(Passport,Item)
			if consultItem[1] <= 0 then
				TriggerClientEvent("Notify",source,"important","Necessario possuir um <b>"..itemName(Item).."</b>.","important",5000)
				return
			end

			local Model = Entity[2]
			local netObjects = Entity[3]

			if not Animals[Model] then
				Animals[Model] = {}
			end

			if not Animals[Model][netObjects] then
				Animals[Model][netObjects] = 0
			end

			if not VerifyAnimals[Passport] and not Active[Passport] and Animals[Model][netObjects] < 5 then
				if (vRP.InventoryWeight(Passport) + itemWeight("carne1star")) <= vRP.GetWeight(Passport) then
					if exports['taskbar']:Taskbar(source, 2, 30) then
						Active[Passport] = os.time() + 5
						TriggerClientEvent("Progress",source,"Esfolando",5000)

						if not vCLIENT.animalAnim(source) then
							vRPC._Destroy(source)
							vRPC._playAnim(source,false,{"amb@medic@standing@kneel@base","base"},true)
							vRPC._playAnim(source,true,{"anim@gangops@facility@servers@bodysearch@","player_search"},true)
						end

						Player(source)["state"]["Buttons"] = true
						TriggerClientEvent("inventory:Close",source)
						VerifyAnimals[Passport] = { Model,netObjects }
						Animals[Model][netObjects] = Animals[Model][netObjects] + 1

						local BonusList = { "animalfat","animalpelt" }
						local HuntList1star = { "carne1star","carne2star","carne3star"}
						local HuntList2star = { "animalfat","animalpelt" }
						local HuntList3star = { "carne3star"}
			
						local HuntRandom1star = math.random(#HuntList1star)
						local HuntRandom2star = math.random(#HuntList2star)
						local HuntRandom3star = math.random(#HuntList3star)
				
						local HuntSelects1star = HuntList1star[HuntRandom1star]
						local HuntSelects2star = HuntList2star[HuntRandom2star]
						local HuntSelects3star = HuntList3star[HuntRandom3star]

                        CreateScheduler(Passport, 5000, function()
                            Active[Passport] = nil
                            VerifyAnimals[Passport] = nil
                            Player(source)["state"]["Buttons"] = false

                            if Animals[Model] then
                                if parseInt(Animals[Model][netObjects]) <= 1 then
                                    vRP._GenerateItem(Passport,HuntSelects1star,1,true)
                                elseif parseInt(Animals[Model][netObjects]) >= 2 then
                                    vRPC._Destroy(source)
                                    Animals[Model][netObjects] = nil
                                    TriggerEvent("DeletePed",netObjects)
                                    vRP._GenerateItem(Passport,HuntSelects2star,1,true)
                                end
                            end
                        end)
					end
				else
					TriggerClientEvent("Notify",source,"negado","Mochila cheia.",5000)
				end
			end
		else
			TriggerClientEvent("Notify",source,"important","Nada encontrado.",5000)
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:STOREOBJECTS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("inventory:StoreObjects")
AddEventHandler("inventory:StoreObjects",function(Number)
	local source = source
	if source and not exports.admin:checkAndRegisterEventUsage(source, 'inventory:StoreObjects') then
        return
    end

	local Passport = vRP.Passport(source)
	if Passport and Objects[Number] then
		if (vRP.InventoryWeight(Passport) + itemWeight(Objects[Number]["item"])) <= vRP.GetWeight(Passport) then
			vRP._GiveItem(Passport,Objects[Number]["item"],1,true)
			TriggerClientEvent("objects:Remover",-1,Number)
			Objects[Number] = nil
		else
			TriggerClientEvent("Notify",source,"negado","Mochila cheia.","important",5000)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CFX-ORCHID-SPIKES:
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("cfx-orchid-spikes:giveItemBack")
AddEventHandler("cfx-orchid-spikes:giveItemBack", function()
	local source = source
	if source and not exports.admin:checkAndRegisterEventUsage(source, "cfx-orchid-spikes:giveItemBack") then
		return
	end
	local Passport = vRP.Passport(source)
	TriggerClientEvent("__cfx_orchid_spikes:takeSpikesOut", source, false)
	TriggerClientEvent("orchid:syncItemCount", source, "stinger_strip", 0)
	if Passport and (vRP.InventoryWeight(Passport) + itemWeight("stinger_strip")) <= vRP.GetWeight(Passport) then
		vRP._GiveItem(Passport, "stinger_strip", 1, true)
	elseif Passport then
		TriggerClientEvent("Notify", source, "negado", "Mochila cheia.", "important", 5000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:MAKEPRODUCTS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("inventory:MakeProducts")
AddEventHandler("inventory:MakeProducts",function(Table)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and not Active[Passport] then
		local Split = splitString(Table,"-")
		local Selected = Split[1]

		if Products[Selected] then
			if Selected == "cemitery" then
				if exports['taskbar']:Taskbar(source, 1, 30) then
					local Coords = vRP.GetEntityCoords(source)
					local Service = vRP.NumPermission("Police", nil, true)
					for Passports,Sources in pairs(Service) do
						async(function()
							-- vRPC._PlaySound(Sources,"ATM_WINDOW","HUD_FRONTEND_DEFAULT_SOUNDSET")
							TriggerClientEvent("NotifyPush",Sources,{ code = 20,title = "Roubo de Pertences",x = Coords["x"],y = Coords["y"],z = Coords["z"],criminal = "Alarme de segurança",color = 16 })
						end)
					end
				end
			end

			local Need = {}
			local Consult = {}
			local Number = math.random(#Products[Selected])

			if Products[Selected][Number]["item"] then
				if vRP.MaxItens(Passport,Products[Selected][Number]["item"],Products[Selected][Number]["itemAmount"]) then
					TriggerClientEvent("Notify",source,"negado","Limite atingido.","important",3000)
					return
				end

				if (vRP.InventoryWeight(Passport) + itemWeight(Products[Selected][Number]["item"]) * Products[Selected][Number]["itemAmount"]) > vRP.GetWeight(Passport) then
					TriggerClientEvent("Notify",source,"negado","Mochila cheia.","important",5000)
					return
				end
			end

			if Products[Selected][Number]["need"] then
				local needItem = Products[Selected][Number]["need"]

				if type(needItem) == "table" then
					for k,v in pairs(needItem) do
						Consult = vRP.InventoryItemAmount(Passport,v["item"])
						if Consult[1] < v["amount"] then
							TriggerClientEvent("Notify",source,"important","Necessário possuir <b>" .. v["amount"] .. "x " .. itemName(v["item"]) .. "</b>.","Atenção",5000)
							return
						end

						Need[k] = { Consult[2],v["amount"] }
					end
				else
					needAmount = Products[Selected][Number]["needAmount"]
					Consult = vRP.InventoryItemAmount(Passport,needItem)
					if Consult[1] < needAmount then
						TriggerClientEvent("Notify",source,"important","Necessário possuir <b>" .. needAmount .. "x " .. itemName(needItem) .. "</b>.","Atenção",5000)
						return
					end
				end
			end

			Player(source)["state"]["Buttons"] = true
			Active[Passport] = os.time() + Products[Selected][Number]["timer"]
			TriggerClientEvent("Progress",source,"Produzindo",Products[Selected][Number]["timer"] * 1000)

			if Selected == "paper" then
				vRPC._playAnim(source,false,{ "anim@amb@business@coc@coc_unpack_cut@","fullcut_cycle_v6_cokecutter" },true)
			elseif Selected == "milkBottle" then
				vRPC._playAnim(source,false,{ "amb@prop_human_parking_meter@female@idle_a","idle_a_female" },true)
			elseif Selected == "cemitery" then
				vRPC._playAnim(source,false,{ "amb@medic@standing@tendtodead@idle_a","idle_a" },true)
			elseif Selected == "fishfillet" then
				vRPC._playAnim(source,false,{ "anim@amb@business@coc@coc_unpack_cut@","fullcut_cycle_v6_cokecutter" },true)
			elseif Selected == "marshmallow" then
				vRPC._playAnim(source,false,{ "anim@amb@business@coc@coc_unpack_cut@","fullcut_cycle_v6_cokecutter" },true)
			elseif Selected == "animalmeat" then
				vRPC._playAnim(source,false,{ "anim@amb@business@coc@coc_unpack_cut@","fullcut_cycle_v6_cokecutter" },true)
			elseif Selected == "emptybottle" then
				vRPC._playAnim(source,false,{ "amb@prop_human_parking_meter@female@idle_a","idle_a_female" },true)
			end

			CreateScheduler(Passport, Products[Selected][Number]["timer"] * 1000, function()
                Player(source)["state"]["Buttons"] = false
                Active[Passport] = nil
                local Points = 0

                if Selected ~= "scanner" then
                    vRPC._stopAnim(source,false)
                end

                if Products[Selected][Number]["need"] then
                    if type(Products[Selected][Number]["need"]) == "table" then
                        for k,v in pairs(Need) do
                            vRP._RemoveItem(Passport,v[1],v[2],false)
                        end
                    else
                        vRP._RemoveItem(Passport,Consult[2],needAmount,false)
                    end
                end

                if Products[Selected][Number]["item"] then
                    vRP._GenerateItem(Passport,Products[Selected][Number]["item"],
                        Products[Selected][Number]["itemAmount"],true)
                end
            end)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- REMOVETYRES
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.RemoveTyres(Entity)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and not Active[Passport] and Entity[2] ~= "veto" and Entity[2] ~= "veto2" then
		if not vCLIENT.CheckWeapon(source,"WEAPON_WRENCH") then
			TriggerClientEvent("Notify",source,"important","<b>Chave Inglesa</b> não encontrada.",5000)
			return
		end

		local Vehicle = NetworkGetEntityFromNetworkId(Entity[4])
		if DoesEntityExist(Vehicle) and not IsPedAPlayer(Vehicle) and GetEntityType(Vehicle) == 2 then
			if vCLIENT.tyreHealth(source,Entity[4],Entity[5]) == 1000.0 then
				if vRP.MaxItens(Passport,"tyres",1) then
					TriggerClientEvent("Notify",source,"important","Limite atingido.",3000)
					return
				end

				if vRP.PassportPlate(Entity[1]) then
					Player(source)["state"]["Buttons"] = true
					TriggerClientEvent("inventory:Close",source)
					vRPC._playAnim(source,false,{"anim@amb@clubhouse@tutorial@bkr_tut_ig3@","machinic_loop_mechandplayer"},true)

					if exports['taskbar']:Taskbar(source, 2, 30) then
						Active[Passport] = os.time() + 10
						TriggerClientEvent("Progress",source,"Removendo",10000)

						CreateScheduler(Passport, 10000, function()
                            Active[Passport] = nil

                            local Vehicle = NetworkGetEntityFromNetworkId(Entity[4])
                            if DoesEntityExist(Vehicle) and not IsPedAPlayer(Vehicle) and GetEntityType(Vehicle) == 2 then
                                if vCLIENT.tyreHealth(source,Entity[4],Entity[5]) == 1000.0 then
                                    TriggerClientEvent("inventory:explodeTyres",source,Entity[4],Entity[1],Entity[5])
                                    vRP._GenerateItem(Passport,"tyres",1,true)
                                end
                            end
                        end)
					end

					Player(source)["state"]["Buttons"] = false
					vRPC._Destroy(source)
				end
			end
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:DRINK
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("inventory:Drink")
AddEventHandler("inventory:Drink",function()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and not Active[Passport] then
		vRPC._AnimActive(source)

		if Buffs["Luck"][Passport] then
			if Buffs["Luck"][Passport] > os.time() then
				Active[Passport] = os.time() + 5
				TriggerClientEvent("Progress",source,"Bebendo",5000)
			end
		else
			Active[Passport] = os.time() + 10
			TriggerClientEvent("Progress",source,"Bebendo",10000)
		end

		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","prop_plastic_cup_02",49,28422)

		CreateScheduler(Passport, 10000, function()
            Active[Passport] = nil

            if Buffs["Luck"][Passport] then
                if Buffs["Luck"][Passport] > os.time() then
                    vRP._UpgradeThirst(Passport,30)
                end
            else
                vRP._UpgradeThirst(Passport,15)
            end

            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false
        end)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- STEALPEDS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.StealPeds()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		local Rand = math.random(#StealPeds)
		local Amount = math.random(StealPeds[Rand]["Min"],StealPeds[Rand]["Max"])

		if vRP.MaxItens(Passport,StealPeds[Rand]["Item"],Amount) then
			TriggerClientEvent("Notify",source,"negado","Limite atingido.","important",5000)
			return true
		end

		if (vRP.InventoryWeight(Passport) + itemWeight(StealPeds[Rand]["Item"]) * Amount) <= vRP.GetWeight(Passport) then
			vRP._GenerateItem(Passport,StealPeds[Rand]["Item"],Amount,true)

		SendWebhookMessage(stealpeds,"```prolog\n[ID]: "..Passport.."\n[ITEM]: "..StealPeds[Rand]["Item"].."\n[QUANTIDADE]: "..Amount.." "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")

		if math.random(100) <= 60 then
			local Coords = vRP.GetEntityCoords(source)
			local Service = vRP.NumPermission("Police", nil, true)
			for Passports,Sources in pairs(Service) do
				async(function()
					-- vRPC._PlaySound(Sources,"ATM_WINDOW","HUD_FRONTEND_DEFAULT_SOUNDSET")
					TriggerClientEvent("NotifyPush",Sources,{ code = 32,title = "Assalto a mão armada",x = Coords["x"],y = Coords["y"],z = Coords["z"],criminal = "Ligação Anônima",color = 16 })
				end)
			end
		end
		else
			TriggerClientEvent("Notify",source,"negado","Mochila cheia.","important",5000)
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:ROLLVEHICLE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("player:RollVehicle")
AddEventHandler("player:RollVehicle",function(Entity)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and not Active[Passport] then
		if vRP.ConsultItem(Passport,"carjack",1) then
			vRPC._AnimActive(source)
			Active[Passport] = os.time() + 40
			Player(source)["state"]["Buttons"] = true
			TriggerClientEvent("inventory:Close",source)
			TriggerClientEvent("Progress",source,"Desvirando",40000)
			vRPC._playAnim(source,false,{"mini@repair","fixing_a_player"},true)

			CreateScheduler(Passport, 40000, function()
                vRPC._Destroy(source)
                Active[Passport] = nil
                Player(source)["state"]["Buttons"] = false

                local Players = vRPC.Players(source)
                for _,v in pairs(Players) do
                    async(function()
                        TriggerClientEvent("target:RollVehicle",v,Entity[4])
                    end)
                end
            end)
		else
			TriggerClientEvent("Notify",source,"important","Você precisa de <b>1x "..itemName("carjack").."</b>.","Atenção",5000)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- REGISTERSTIMERS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.RegistersTimers(Number)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if Registers[Number] then
			if GetGameTimer() < Registers[Number] then
				TriggerClientEvent("Notify",source,"negado","Sistema indisponível no momento.","important",5000)
				return false
			else
				InitRegisters(Number,source)
				return true
			end
		else
			InitRegisters(Number,source)
			return true
		end
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- INITREGISTERS
-----------------------------------------------------------------------------------------------------------------------------------------
function InitRegisters(Number,source)
	Registers[Number] = GetGameTimer() + (20 * 60000)

	if math.random(100) >= 75 then
		local Ped = GetPlayerPed(source)
		local Coords = GetEntityCoords(Ped)

		local Service = vRP.NumPermission("Police", nil, true)
		for Passports,Sources in pairs(Service) do
			async(function()
				TriggerClientEvent("NotifyPush",Sources,{ code = 31,title = "Caixa Registradora",x = Coords["x"],y = Coords["y"],z = Coords["z"],criminal = "Alarme de segurança",blipColor = 16 })
			end)
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- REGISTERSPAY
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.RegistersPay()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
        if exports["cerberus"]:SafeEvent(source, "register:RegistersPay", { data = "Roubo de Caixa Registradora", time = 15 }) then
			return
		end
		local Rand = math.random(2000,4000)
		vRP._GenerateItem(Passport,"dollars2",parseInt(Rand),true)

		TriggerEvent("Wanted",source,Passport,60)
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- EXPERIENCE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Experience(Category)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		return vRP.GetExperience(Passport,Category)
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY:BUFFSERVER
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("inventory:BuffServer",function(source,Passport,Name,Amount)
	if not Buffs[Name][Passport] then
		Buffs[Name][Passport] = 0
	end

	if os.time() >= Buffs[Name][Passport] then
		Buffs[Name][Passport] = os.time() + Amount
	else
		Buffs[Name][Passport] = Buffs[Name][Passport] + Amount

		if (Buffs[Name][Passport] - os.time()) >= 3600 then
			Buffs[Name][Passport] = os.time() + 3600
		end
	end

	TriggerClientEvent("hud:"..Name,source,Buffs[Name][Passport] - os.time())
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BUFFS
-----------------------------------------------------------------------------------------------------------------------------------------
exports("Buffs",function(Mode,Passport)
	return Buffs[Mode][Passport]
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SAVESERVER
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("SaveServer",function(Silenced)
	local List = vRP.Players()
	for Passport,_ in pairs(List) do
		vRP._Query("playerdata/SetData",{ Passport = Passport,dkey = "Attachs",dvalue = json.encode(Attachs[Passport]) })
		vRP._Query("playerdata/SetData",{ Passport = Passport,dkey = "Ammos",dvalue = json.encode(Ammos[Passport]) })
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Disconnect",function(Passport)
	if Ammos[Passport] and Attachs[Passport] then
		if Temporary[Passport] then
			Ammos[Passport] = Temporary[Passport]["Ammos"]
			Attachs[Passport] = Temporary[Passport]["Attachs"]
			Temporary[Passport] = nil
		end

		vRP._Query("playerdata/SetData",{ Passport = Passport, dkey = "Attachs", dvalue = json.encode(Attachs[Passport]) })
		vRP._Query("playerdata/SetData",{ Passport = Passport, dkey = "Ammos", dvalue = json.encode(Ammos[Passport]) })

		Attachs[Passport] = nil
		Ammos[Passport] = nil
	end

	if Active[Passport] then
		Active[Passport] = nil
	end

	if TowList[Passport] then
		TowList[Passport] = nil
	end

	if VerifyObjects[Passport] then
		VerifyObjects[Passport] = nil
	end

	if VerifyAnimals[Passport] then
		VerifyAnimals[Passport] = nil
	end

	if Healths[Passport] then
		Healths[Passport] = nil
	end

	if Armors[Passport] then
		Armors[Passport] = nil
	end

	if Scanners[Passport] then
		Scanners[Passport] = nil
	end

	if Carry[Passport] then
		if vRP.Passport(Carry[Passport]) then
			TriggerClientEvent("inventory:Carry",Carry[Passport],nil,"Detach")
			Player(Carry[Passport])["state"]["Carry"] = false
			vRPC._Destroy(Carry[Passport])
		end

		Carry[Passport] = nil
	end

	if Drugs[Passport] then
		Drugs[Passport] = nil
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Connect",function(Passport,source)
	Ammos[Passport] = vRP.UserData(Passport,"Ammos")
	Attachs[Passport] = vRP.UserData(Passport,"Attachs")

	TriggerClientEvent("objects:Table",source,Objects)
	TriggerClientEvent("inventory:Drops",source,Drops)

	for Name,_ in pairs(Buffs) do
		if Buffs[Name] and Buffs[Name][Passport] and os.time() < Buffs[Name][Passport] then
			TriggerClientEvent("hud:"..Name,source,Buffs[Name][Passport] - os.time())
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLEANWEAPONS
-----------------------------------------------------------------------------------------------------------------------------------------
exports("CleanWeapons",function(Passport,Clean)
	local source = vRP.Source(Passport)
	if source then
		local Ped = GetPlayerPed(source)
		local Weapon = GetSelectedPedWeapon(Ped)

		RemoveWeaponFromPed(Ped,Weapon)
		RemoveAllPedWeapons(Ped,false)
		SetPedAmmo(Ped,Weapon,0)

		if Clean then
			Attachs[Passport] = {}
			Ammos[Passport] = {}
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ATTACHS
-----------------------------------------------------------------------------------------------------------------------------------------
local itens = {
	"ATTACH_FLASHLIGHT",
	"ATTACH_CROSSHAIR",
	"ATTACH_MAGAZINE",
	"ATTACH_GRIP"
}

RegisterCommand("attachs", function(source)
    local Passport = vRP.Passport(source)
    if not Passport then return end

    local Weapon = vCLIENT.ReturnWeapon(source)
    if not Weapon then
        TriggerClientEvent("Notify", source, "negado", "Você precisa estar com uma arma em mãos.", 5000)
        return
    end

    local WeaponKey = PlayerWeapons[Passport] or Weapon
    local w = tostring(WeaponKey)

    if Soul.CheckItem() then
        if vCLIENT.CheckAttachs(source, "ATTACH_FLASHLIGHT", Weapon) then
            if not Attachs[Passport] then 
                Attachs[Passport] = {} 
            end
            if not Attachs[Passport][w] then 
                Attachs[Passport][w] = {} 
            end

            local attachedCount = 0
            for _, v in pairs(itens) do
                if vCLIENT.CheckAttachs(source, v, Weapon) then
                    if not Attachs[Passport][w][v] then
                        Attachs[Passport][w][v] = true
                        vCLIENT._putAttachs(source, v, Weapon)
                        attachedCount = attachedCount + 1
                    end
                end
            end

            if attachedCount > 0 then
                TriggerClientEvent("Notify", source, "sucesso", "Componentes aplicados com sucesso! ("..attachedCount..")", 5000)
            else
                TriggerClientEvent("Notify", source, "importante", "Todos os componentes já estão equipados.", 5000)
            end
        else
            TriggerClientEvent("Notify", source, "importante", "O armamento não possui suporte ao componente.", 5000)
        end
    else
        TriggerClientEvent("Notify", source, "negado", "Você não possui um <b>Componente de armas</b> ou um <b>VIP</b>", 5000)
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKITEM
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.CheckItem()
	local source = source
	local Passport = vRP.Passport(source)

	if Passport then
		local Consult = vRP.InventoryItemAmount(Passport,"compattachs")

		if Consult[1] >= 1 
			or vRP.CheckGroup(Passport,"Booster") 
			or vRP.CheckGroup(Passport,"Boost") 
			or vRP.CheckGroup(Passport,"Attachs2") 
			or vRP.CheckGroup(Passport,"Attachs")
			or vRP.HasGroup(Passport,"Attachs") 
			or vRP.HasGroup(Passport,"Attachs2") 
			or vRP.HasGroup(Passport,"Xtranho") 
			or vRP.HasGroup(Passport,"Boost") 
			or vRP.HasGroup(Passport,"Clevel") 
			or vRP.HasGroup(Passport,"Admin") 
			or vRP.HasGroup(Passport,"StreamerT1") 
			or vRP.HasGroup(Passport,"StreamerT2") 
			or vRP.HasGroup(Passport,"StreamerT3") 
			or vRP.HasGroup(Passport,"StreamerT4") 
			or vRP.HasGroup(Passport,"Runners") 
			or vRP.HasGroup(Passport,"Brasil") 
			or vRP.HasGroup(Passport,"Valorant") 
			or vRP.HasGroup(Passport,"Bobesponja") 
			or vRP.HasGroup(Passport,"Chihiro") 
			or vRP.HasGroup(Passport,"Ohana") 
			or vRP.HasGroup(Passport,"Hellokitty") 
			or vRP.HasGroup(Passport,"Labubu") 
			or vRP.HasGroup(Passport,"TagSoul")
			or vRP.HasGroup(Passport,"Booster")
			or vRP.HasGroup(Passport,"Stranger")
			or vRP.HasGroup(Passport,"Friends")
		then
			return true
		end
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKDRUGS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.CheckDrugs()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		for k,v in pairs(DrugsList) do
			local Amount = math.random(v["Amount"]["Min"],v["Amount"]["Max"])
			local Price = math.random(v["Price"]["Min"],v["Price"]["Max"])

			local Consult = vRP.InventoryItemAmount(Passport,k)
			if Consult[1] >= Amount then
				Drugs[Passport] = { Consult[2],Amount,Price * Amount }
				return true
			end
		end
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PAYMENTDRUGS
-----------------------------------------------------------------------------------------------------------------------------------------
local lastNotifyDrugs = {}

-- CreateThread(function()
-- 	while true do
-- 		for Passport,Timer in pairs(lastNotifyDrugs) do
-- 			local newTimer = Timer -  5
-- 			lastNotifyDrugs[Passport] = (newTimer > 0) and newTimer or nil
-- 			Wait(10)
-- 		end
-- 		Wait(5000)
-- 	end
-- end)

function Soul.PaymentDrugs()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and Drugs[Passport] then
		if exports["cerberus"]:SafeEvent(source, "inventory:paymentDrugs", { data = json.encode(Drugs[Passport]), time = 5 }) then
			return
		end
		local Points = 0
		local Split = splitString(Drugs[Passport][1],"-")
		if Split[2] ~= nil then
			Points = parseInt(Split[2])
		end

		if vRP.TakeItem(Passport,Drugs[Passport][1],Drugs[Passport][2],true) then
			local valueDrugs = Drugs[Passport][3] + (Points * 2)
			vRP._GenerateItem(Passport,"dollars2",valueDrugs,true)

			SendWebhookMessage(drugpeds,"```prolog\n[ID]: "..Passport.."\n[ITEM]: "..Drugs[Passport][2].."x "..Drugs[Passport][1].."\n[VALOR]: "..valueDrugs.." "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```")

			if math.random(100) >= 65 then
				if not lastNotifyDrugs[Passport] or lastNotifyDrugs[Passport] <= os.time() then
					lastNotifyDrugs[Passport] = os.time() + 60
					local Ped = GetPlayerPed(source)
					local Coords = GetEntityCoords(Ped)
					local Service = vRP.NumPermission("Police", nil, true)
					for Passports,Sources in pairs(Service) do
						async(function()
							-- vRPC._PlaySound(Sources,"ATM_WINDOW","HUD_FRONTEND_DEFAULT_SOUNDSET")
							TriggerClientEvent("NotifyPush",Sources,{ code = 20, title = "Venda de Drogas", x = Coords["x"], y = Coords["y"], z = Coords["z"], criminal = "Ligação Anônima", time = "Recebido às "..os.date("%H:%M"), blipColor = 16 })
						end)
					end
				end
			end

			Drugs[Passport] = nil
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER INFORMATIONS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.playerInformations()
	local source = source 
	local Passport = vRP.Passport(source)
	if not Passport then 
		return 
	end

    local bank = vRP.GetBank(source)
    local name = "Individuo Indigente"

	local returnInfos = { "Individuo Indigente", bank, "000-000", 0.0, 60.0  }
	local Identity = vRP.Identity(Passport)
	if not Identity then 
		return returnInfos
	end
    if not Identity.name or not Identity.name2 then
        print("Nome ou sobrenome não encontrado para o ID: "..Passport)
        name = "Individuo Indigente"
    else
        name = Identity.name.." "..Identity.name2
    end
	returnInfos = { name, bank, Identity.phone, vRP.InventoryWeight(Passport), vRP.GetWeight(Passport) }

	return returnInfos
end
-------------------------------
-- cashmachine:invExplode
-------------------------------
RegisterServerEvent("cashmachine:invExplode")
AddEventHandler("cashmachine:invExplode",function(source,nameItem,amount,t,u,i)
	if source and not exports.admin:checkAndRegisterEventUsage(source, 'cashmachine:invExplode') then
        return
    end

    local x,y,z,gridZone = vCLIENT.dropFunctions(source)
    local days = 1
    local durability = 0
    local splitName = splitString(nameItem,"-")
    local Number = 0
    repeat
        Number = Number + 1
    until Drops[tostring(Number)] == nil


    if splitName[2] ~= nil then
        durability = parseInt(os.time() - splitName[2])
        days = itemDurability(nameItem)
    end

    Drops[tostring(Number)] = {
        ["key"] = nameItem,
        ["amount"] = amount,
        ["coords"] = { t,u,i },
        ["name"] = itemName(nameItem),
        ["peso"] = itemWeight(nameItem),
        ["index"] = itemIndex(nameItem),
        ["days"] = days,
        ["durability"] = durability
    }

    TriggerClientEvent("drops:Adicionar",-1,tostring(Number),Drops[tostring(Number)])        
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- EXPORT: GETORIGINALPLATE
-----------------------------------------------------------------------------------------------------------------------------------------
exports("getOriginalPlate", function(plate)
	if Plates[plate] and Plates[plate][2] then
		return Plates[plate][2]
	end
	return nil
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- EXPORT: GETALLAPPLIEDPLATES
-----------------------------------------------------------------------------------------------------------------------------------------
exports("getAllAppliedPlates", function()
	local appliedPlates = {}
	for appliedPlate, data in pairs(Plates) do
		if data and data[2] then
			appliedPlates[appliedPlate] = data[2]
		end
	end
	return appliedPlates
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GARAGES:CLEARAPPLIEDPLATE
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("garages:clearAppliedPlate", function(appliedPlate)
	if Plates[appliedPlate] then
		Plates[appliedPlate] = nil
	end
end)
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

vSERVER = Tunnel.getInterface("chest")

allChests = {}
createdZones = {}

-----------------------------------------------------------------------------------------------------------------------------------------
-- LABELS (MODOS DE BAÚ)
-----------------------------------------------------------------------------------------------------------------------------------------
local Labels = {
	["1"] = {
		{
			event = "chest:Open",
			label = "Abrir",
			tunnel = "shop",
            service = "Personal"
		}
	},
	
	["2"] = { 
        {
            event = "chest:Open",
            label = "Abrir",
            tunnel = "shop",
            service = "Nivel"
        }
    },
	
	["3"] = {
		{
			event = "chest:Open",
			label = "Abrir",
			tunnel = "shop",
            service = "Nivel"
		}
	},
	
	["4"] = {
		{
			event = "chest:Open",
			label = "Baú Membro",
			tunnel = "shop",
			service = "Nivel"
		},
		{
			event = "chest:OpenLider",
			label = "Baú Líder",
			tunnel = "shop",
			service = "Nivel"
		},
	},
	
	["5"] = {
		{
			event = "chest:Open",
			label = "Baú Membro",
			tunnel = "shop",
			service = "Nivel"
		},
		{
			event = "chest:OpenLider",
			label = "Baú Líder",
			tunnel = "shop",
			service = "Nivel"
		},
	},
	
    ["6"] = {
		{
			event = "chest:Open",
			label = "Abrir",
			tunnel = "shop",
            service = "Nivel"
		}
	},
	
    ["7"] = {
		{
			event = "chest:Open",
			label = "Abrir",
			tunnel = "shop",
            service = "Residence"
		}
	},
	
    ["8"] = {
		{
			event = "chest:Open",
			label = "Abrir Bandeja",
			tunnel = "shop",
			service = "Bandeja"
		}
	},
	
    ["9"] = {
		{
			event = "chest:Open",
			label = "Abrir Lixeira",
			tunnel = "shop",
            service = "Trash"
		}
	},
}

-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNÇÕES DE GERENCIAMENTO DE ZONAS TARGET
-----------------------------------------------------------------------------------------------------------------------------------------
function removeTargetZones()
    for zoneName, _ in pairs(createdZones) do
        exports["target"]:RemCircleZone(zoneName)
    end
    createdZones = {}
end

function createTargetZones()
    removeTargetZones()
    Wait(1000)
    
    for name, chest in pairs(allChests) do
        local zoneName = "Chest:" .. name
		
        local x = chest.coords.x
        local y = chest.coords.y
        local z = chest.coords.z

        exports["target"]:AddCircleZone(zoneName, vector3(x, y, z), 0.95, {
            name = zoneName,
            heading = 0.0,
            useZ = true
        }, {
            Distance = 1.55,
            shop = name,
            options = Labels[chest.mode] or Labels["2"]
        })
        
        createdZones[zoneName] = true
    end
end

function updateTargetZones(chestName)
    local zoneName = "Chest:" .. chestName
    
    if createdZones[zoneName] then
        exports["target"]:RemCircleZone(zoneName)
        createdZones[zoneName] = nil
    end
    
    Wait(1000)
    
    local chest = allChests[chestName]
    if not chest then return end
    
    local x = chest.coords.x
    local y = chest.coords.y
    local z = chest.coords.z

    exports["target"]:AddCircleZone(zoneName, vector3(x, y, z), 0.95, {
        name = zoneName,
        heading = 0.0,
        useZ = true
    }, {
        Distance = 1.55,
        shop = chestName,
        options = Labels[chest.mode] or Labels["2"]
    })
    
    createdZones[zoneName] = true
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- EVENTOS DE RECEBIMENTO DE CHUNKS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("chest:loadChestChunk")
AddEventHandler("chest:loadChestChunk", function(chunk, isLast)
    for name, data in pairs(chunk) do
        allChests[name] = data
    end
    
    if isLast then
        createTargetZones()
        -- print("^2[CHEST]^7 Carregados ^2"..#allChests.."^7 baús do servidor.")
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- EVENTOS DE ATUALIZAÇÃO
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("chest:updateChest")
AddEventHandler("chest:updateChest", function(chestData)
    allChests[chestData.name] = chestData
    updateTargetZones(chestData.name)
end)

RegisterNetEvent("chest:deleteChest")
AddEventHandler("chest:deleteChest", function(chestName)
    local zoneName = "Chest:" .. chestName
    
    if createdZones[zoneName] then
        exports["target"]:RemCircleZone(zoneName)
        createdZones[zoneName] = nil
    end
    
    allChests[chestName] = nil
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- EVENTO OPENLIDER (PARA MODE 4 E 5)
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("chest:OpenLider")
AddEventHandler("chest:OpenLider",function(Name,Init,Item,Weight)
	if MumbleIsConnected() then
		if vSERVER.Permissions(Name,Init,Item,Weight, true) and GetEntityHealth(PlayerPedId()) > 100 then
			TriggerEvent("chest:doOpenChestUI")
		end
	end
end)

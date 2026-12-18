----------------------------------------------------------------------------------------------------------------------------------------
-- VRP / CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
vSERVER = Tunnel.getInterface("crafting")

-----------------------------------------------------------------------------------------------------------------------------------------
-- CONFIG
-----------------------------------------------------------------------------------------------------------------------------------------
local function ProductionSlotsEnabled()
	if not CraftingConfig then return true end
	return CraftingConfig.ProductionSlotsEnabled ~= false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Select = ""
local NuiIsOpen = false
local CraftingInProgress = false
local CraftingLocation = nil

-----------------------------------------------------------------------------------------------------------------------------------------
-- CRAFTINGS DINÂMICOS
-----------------------------------------------------------------------------------------------------------------------------------------
local dynamicCraftings = {}
local dynamicZones = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- OPENNUI
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("crafting:tryToOpen")
AddEventHandler("crafting:tryToOpen", function(data)    
    local mode = nil
    
    if type(data) == "string" then
        mode = data
    elseif data and data.mode then
        mode = data.mode
    end
    
    if mode then
        Select = mode
        local hasPermission = vSERVER.Permission(Select)
        
        if hasPermission then
            local recipes = vSERVER.Request(Select)
            
            if recipes and #recipes > 0 then
                local activeCraftData = vSERVER.GetActiveCrafting(Select)
                local hasActive = activeCraftData and activeCraftData.slots and #activeCraftData.slots > 0
                if hasActive then
                    CraftingInProgress = true
                    local ped = PlayerPedId()
                    CraftingLocation = GetEntityCoords(ped)
                else
                    CraftingInProgress = false
                    CraftingLocation = nil
                end

                NuiIsOpen = true
                SetNuiFocus(true, true)

                SendNUIMessage({
					action = "OpenCraft",
					data = recipes,
					mode = Select,
					activeCraftData = activeCraftData,
					productionSlotsEnabled = ProductionSlotsEnabled()
				})
            else
                TriggerEvent("Notify", "importante", "Nenhuma receita disponível para " .. Select, 3000)
            end
        end
    else
        TriggerEvent("Notify", "negado", "Erro ao abrir crafting", 3000)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- NUI CALLBACKS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Close", function(Data, Callback)
    SetNuiFocus(false, false)
    NuiIsOpen = false
    Callback("Ok")
end)

RegisterNetEvent("crafting:CraftingFinished")
AddEventHandler("crafting:CraftingFinished", function()
    local activeCraftData = vSERVER.GetActiveCrafting(Select)
    if not activeCraftData or not activeCraftData.slots or #activeCraftData.slots == 0 then
        CraftingInProgress = false
        CraftingLocation = nil
    end
end)

RegisterNetEvent("crafting:SlotFinished")
AddEventHandler("crafting:SlotFinished", function(slotIndex)
    local activeCraftData = vSERVER.GetActiveCrafting(Select)
    if not activeCraftData or not activeCraftData.slots or #activeCraftData.slots == 0 then
        CraftingInProgress = false
        CraftingLocation = nil
    end
    if NuiIsOpen then
        SendNUIMessage({ action = "SlotFinished", slot = slotIndex })
    end
end)

RegisterNetEvent("crafting:CraftingCompleted")
AddEventHandler("crafting:CraftingCompleted", function(craftData)
    if NuiIsOpen then
        SendNUIMessage({ action = "UpdateTable" })
    end
end)

RegisterNUICallback("Owned", function(data, cb)
    local inventory = vSERVER.Owned()
    cb(inventory)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- DISTANCE CHECK 
-----------------------------------------------------------------------------------------------------------------------------------------
local function StartDistanceCheck(craftTime)
    if not CraftingInProgress or not CraftingLocation then return end
    
    local startTime = GetGameTimer()
    local checkInterval = 2000 
    local maxDistance = 50.0
    local warningGiven = false
    
    CreateThread(function()
        while CraftingInProgress and CraftingLocation do
            Wait(checkInterval)

            if GetGameTimer() - startTime >= craftTime then
                break
            end
            
            local ped = PlayerPedId()
            local coords = GetEntityCoords(ped)
            if not CraftingLocation then break end
            local distance = #(coords - CraftingLocation)

            if distance > maxDistance then
                if not warningGiven then
                    TriggerEvent("Notify", "aviso", "Retorne para área de craft, caso contrário você pode perder seu farm!", 5000)
                    warningGiven = true
                    Wait(5000)

                    coords = GetEntityCoords(ped)
                    if not CraftingLocation then break end
                    distance = #(coords - CraftingLocation)
                    
                    if distance > maxDistance then
                        TriggerServerEvent("crafting:CancelCrafting")
                        CraftingInProgress = false
                        CraftingLocation = nil
                        TriggerEvent("Notify", "negado", "Você se afastou demais e perdeu o craft!", 5000)
                        break
                    else
                        warningGiven = false
                    end
                end
            else
                warningGiven = false
            end
        end
    end)
end

RegisterNUICallback("Crafting", function(Data, Callback)
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    
    CraftingInProgress = true
    CraftingLocation = coords

    ThredCancelCrafting()
    
    TriggerServerEvent("crafting:Crafting", Data["id"], Data["key"], Data["amount"])
    
    local craftTime = (Data["time"] or 1) * (Data["amount"] or 1) * 1000
    StartDistanceCheck(craftTime)
    
    Callback(true)
end)

RegisterNUICallback("GetOrgSlots", function(data, cb)
    local slotInfo = vSERVER.GetOrgSlots(data.mode)
    cb(slotInfo)
end)

RegisterNUICallback("BuyProductionSlot", function(data, cb)
    local success = vSERVER.BuyProductionSlot(data.mode)
    cb(success)
end)

RegisterNUICallback("GetOrgTimeUpgrades", function(data, cb)
    local info = vSERVER.GetOrgTimeUpgrades(data.mode)
    cb(info)
end)

RegisterNUICallback("BuyTimeUpgrade", function(data, cb)
    local success = vSERVER.BuyTimeUpgrade(data.mode)
    cb(success)
end)

RegisterNUICallback("GetTableItems", function(data, cb)
    local items = vSERVER.GetTableItems(data.mode)
    cb(items)
end)

RegisterNUICallback("CollectItem", function(data, cb)
    local amount = data.amount or 1
    local success = vSERVER.CollectFromTable(data.mode, data.itemKey, amount)
    cb(success)
end)

RegisterNUICallback("ShowNotification", function(data, cb)
    TriggerEvent("Notify", data.type or "negado", data.message or "", data.time or 5000)
    cb("Ok")
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- UPDATE TABLE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("crafting:UpdateTable")
AddEventHandler("crafting:UpdateTable", function()
    SendNUIMessage({ action = "UpdateTable" })
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- ESC KEY LISTENER
-----------------------------------------------------------------------------------------------------------------------------------------

function ThredCancelCrafting()
    CreateThread(function()
        while CraftingInProgress do
            if IsControlJustPressed(0, 322) or IsControlJustPressed(1, 322) then
                SetNuiFocus(false, false)
                SendNUIMessage({ action = "ForceClosed" })
                NuiIsOpen = false
            end
            Wait(10)
        end
    end)
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- OpenSource
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("crafting:openSource")
AddEventHandler("crafting:openSource", function()
    Select = "Inventory"
    SetNuiFocus(true, true)
    SendNUIMessage({
		action = "OpenCraft",
		data = vSERVER.Request("Inventory"),
		mode = "Inventory",
		productionSlotsEnabled = ProductionSlotsEnabled()
	})
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- CRAFTINGS DINÂMICOS
-----------------------------------------------------------------------------------------------------------------------------------------
function createDynamicZone(name, data)
    local zoneName = "DynCrafting:" .. name
    
    if dynamicZones[zoneName] then
        exports["target"]:RemCircleZone(zoneName)
    end
    
    local x = data.coords.x
    local y = data.coords.y
    local z = data.coords.z

    exports["target"]:AddCircleZone(zoneName, vector3(x, y, z), 1.0, {
        name = zoneName,
        heading = 0.0,
        useZ = true
    }, {
        shop = name,
        Distance = 1.5,
        options = {
            {
                event = "crafting:tryToOpen",
                label = "Abrir",
                tunnel = "client",
                parameters = { mode = name }
            }
        }
    })
    
    dynamicZones[zoneName] = true
end

function removeDynamicZone(name)
    local zoneName = "DynCrafting:" .. name
    if dynamicZones[zoneName] then
        exports["target"]:RemCircleZone(zoneName)
        dynamicZones[zoneName] = nil
    end
end

function createAllDynamicZones()
    for zoneName, _ in pairs(dynamicZones) do
        exports["target"]:RemCircleZone(zoneName)
    end
    dynamicZones = {}
    
    Wait(500)
    
    for name, data in pairs(dynamicCraftings) do
        createDynamicZone(name, data)
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- EVENTOS DE RECEBIMENTO DE CHUNKS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("crafting:loadCraftingChunk")
AddEventHandler("crafting:loadCraftingChunk", function(chunk, isLast)
    for name, data in pairs(chunk) do
        dynamicCraftings[name] = data
    end
    
    if isLast then
        createAllDynamicZones()
        local count = 0
        for _ in pairs(dynamicCraftings) do count = count + 1 end
        -- print("^2[CRAFTING]^7 Carregados ^2" .. count .. "^7 craftings dinâmicos.")
    end
end)

RegisterNetEvent("crafting:updateCrafting")
AddEventHandler("crafting:updateCrafting", function(craftingData)
    dynamicCraftings[craftingData.name] = craftingData
    createDynamicZone(craftingData.name, craftingData)
end)

RegisterNetEvent("crafting:deleteCrafting")
AddEventHandler("crafting:deleteCrafting", function(craftingName)
    removeDynamicZone(craftingName)
    dynamicCraftings[craftingName] = nil
end)
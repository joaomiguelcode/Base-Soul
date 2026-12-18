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
Tunnel.bindInterface("trunkchest",Soul)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Vehicle = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNCTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
function mathLength(n)
    return math.ceil(n * 100) / 100
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SENDWEBHOOK
-----------------------------------------------------------------------------------------------------------------------------------------
function SendWebhookMessage(webhook,message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({content = message}), { ['Content-Type'] = 'application/json' })
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- REQUEST
-----------------------------------------------------------------------------------------------------------------------------------------

function Soul.InventoryTrunk()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and Vehicle[Passport] then
		local Inventory = {}
		local Inv = vRP.Inventory(Passport)

		for Index,v in pairs(Inv) do
			v["amount"] = parseInt(v["amount"])
			v["peso"] = itemWeight(v["item"])
			v["index"] = itemIndex(v["item"])
			v["name"] = itemName(v["item"])
			v["key"] = v["item"]
			v["slot"] = Index

			v["desc"] = itemDescription(v["item"]) or ""

			-- local Split = splitString(v["item"])
			-- local Description = itemDescription(v["item"])

			-- if Description then
			-- 	v["desc"] = v["desc"].."<br><description>"..Description.."</description>"
			-- else
			-- 	if Split[1] == "vehkey" then
			-- 		v["desc"] = v["desc"].."<br><description>Placa do Veículo: <green>"..Split[2].."</green></description>"
			-- 	end
			-- end

			-- local Max = itemMaxAmount(v["item"])
			-- if not Max then
			-- 	Max = "S/L"
			-- end

			-- v["desc"] = v["desc"].."<br><legenda>Economia: <r>"..itemEconomy(v["item"]).."</r>  | Máximo: <r>"..Max.."</r></legenda>"

            v["durabilityPercent"] = getDurability(v["item"])

			Inventory[Index] = v
		end

        return Inventory,vRP.InventoryWeight(Passport),vRP.GetWeight(Passport)
	end
end
function Soul.RequestTrunk()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and Vehicle[Passport] then

		local Vehicles = {}
		local Result = vRP.GetSrvData(Vehicle[Passport]["Data"],true)
		for Index,v in pairs(Result) do
			v["amount"] = parseInt(v["amount"])
			v["peso"] = itemWeight(v["item"])
			v["index"] = itemIndex(v["item"])
			v["name"] = itemName(v["item"])
			v["key"] = v["item"]
			v["slot"] = Index

			v["desc"] =  itemDescription(v["item"]) or ""

			-- local Split = splitString(v["item"])
			-- local Description = itemDescription(v["item"])

			-- if Description then
			-- 	v["desc"] = v["desc"].."<br><description>"..Description.."</description>"
			-- else
			-- 	if Split[1] == "vehkey" then
			-- 		v["desc"] = v["desc"].."<br><description>Placa do Veículo: <green>"..Split[2].."</green></description>"
			-- 	end
			-- end

			-- local Max = itemMaxAmount(v["item"])
			-- if not Max then
			-- 	Max = "S/L"
			-- end

			-- v["desc"] = v["desc"].."<br><legenda>Economia: <r>"..itemEconomy(v["item"]).."</r>  | Máximo: <r>"..Max.."</r></legenda>"

			v["durabilityPercent"] = getDurability(v["item"])

			Vehicles[Index] = v
		end

		return Vehicles,vRP.ChestWeight(Result),Vehicle[Passport]["Weight"]
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- STORE
-----------------------------------------------------------------------------------------------------------------------------------------
local Store = {
	["ratloader"] = {
		["woodlog"] = true
	},
	["stockade"] = {
		["pouch"] = true
	},
	["trash"] = {
		["materialreciclavel"] = true
	},
	["towtruck"] = {
		["tyres"] = true,
		["toolbox"] = true,
		["advancedtoolbox"] = true
	},
	["towtruck2"] = {
		["tyres"] = true,
		["toolbox"] = true,
		["advancedtoolbox"] = true
	},
	["flatbed"] = {
		["tyres"] = true,
		["toolbox"] = true,
		["advancedtoolbox"] = true
	}
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- BLOCKED
-----------------------------------------------------------------------------------------------------------------------------------------
local Blocked = {
	["dollars"] = true,
	["foodbox"] = true
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- UPDATE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Update(Slot,Target,Amount)
	local source = source
	local Amount = parseInt(Amount,true)
	local Passport = vRP.Passport(source)
	if Passport and Vehicle[Passport] then
		if vRP.UpdateChest(Passport,Vehicle[Passport]["Data"],Slot,Target,Amount,true) then
			TriggerClientEvent("trunkchest:Update",source)
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- STORE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Store(Item,Slot,Amount,Target)
    local source = source
    local Amount = parseInt(Amount)
    local Passport = vRP.Passport(source)
    if Passport and Vehicle[Passport] then
        local Name = Vehicle[Passport]["Model"]
        local Clean = SplitOne(Item)

        local forbidden =
            (Store[Name] and not Store[Name][Clean]) or
            itemBlock(Item) or
            BlockDrops(Item) or
            Blocked[Clean] or
            not sendItem(Item)

        if forbidden then
            TriggerClientEvent("trunkchest:Update", source)
            TriggerClientEvent("Notify", source, "negado",
                "Você não pode guardar este item no porta-malas!", 7000)
            return
        end

        if vRP.StoreChest(Passport,Vehicle[Passport]["Data"],Amount,Vehicle[Passport]["Weight"],Slot,Target,true) then
            local itemInfo = vRP.itemNameList(Item)
            local ItemName = itemInfo and itemInfo or Item
            
            local PedUser = GetPlayerPed(source)
            local CoordsUser = GetEntityCoords(PedUser)
            
            exports["vrp"]:Embed("portamalas-guardar",
                "**Passaporte:** " .. Passport ..
                "\n**Veículo:** " .. Name ..
                "\n**Placa:** " .. Vehicle[Passport]["Plate"] ..
                "\n**Item:** " .. ItemName ..
                "\n**Quantidade:** " .. Amount .. "x" ..
                "\n**Slot Destino:** " .. Target ..
                "\n**Local:** " .. mathLength(CoordsUser["x"]) .. ", " .. mathLength(CoordsUser["y"]) .. ", " .. mathLength(CoordsUser["z"]) ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0x3498db)
            
            TriggerClientEvent("trunkchest:Update",source)
        else
            if Vehicle[Passport] then
                local Result = vRP.GetSrvData(Vehicle[Passport]["Data"],true)
                TriggerClientEvent("trunkchest:UpdateWeight",source,
                    vRP.InventoryWeight(Passport),
                    vRP.GetWeight(Passport),
                    vRP.ChestWeight(Result),
                    Vehicle[Passport]["Weight"]
                )
            end
        end
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- TAKE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Take(Slot,Amount,Target)
	local source = source
	local Amount = parseInt(Amount,true)
	local Passport = vRP.Passport(source)
	if Passport and Vehicle[Passport] then
		local ChestData = vRP.GetSrvData(Vehicle[Passport]["Data"],true)
		local SlotKey = tostring(Slot)
		local Item = (ChestData[SlotKey] and ChestData[SlotKey]["item"]) or nil
		local itemInfo = Item and vRP.itemNameList(Item) or nil
		local ItemName = (itemInfo and itemInfo ~= "Deletado") and itemInfo or (Item or "?")
		
		if vRP.TakeChest(Passport,Vehicle[Passport]["Data"],Amount,Slot,Target,true) then
			local PedUser = GetPlayerPed(source)
			local CoordsUser = GetEntityCoords(PedUser)
			
			exports["vrp"]:Embed("portamalas-pegar",
				"**Passaporte:** " .. Passport ..
				"\n**Veículo:** " .. Vehicle[Passport]["Model"] ..
				"\n**Placa:** " .. Vehicle[Passport]["Plate"] ..
				"\n**Item:** " .. ItemName ..
				"\n**Quantidade:** " .. Amount .. "x" ..
				"\n**Slot Origem:** " .. Slot ..
				"\n**Local:** " .. mathLength(CoordsUser["x"]) .. ", " .. mathLength(CoordsUser["y"]) .. ", " .. mathLength(CoordsUser["z"]) ..
				"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
			0x2ecc71)
			
			TriggerClientEvent("trunkchest:Update",source)
		else
			if Vehicle[Passport] then
				local Result = vRP.GetSrvData(Vehicle[Passport]["Data"],true)
				TriggerClientEvent("trunkchest:UpdateWeight",source,vRP.InventoryWeight(Passport),vRP.GetWeight(Passport),vRP.ChestWeight(Result),Vehicle[Passport]["Weight"])
			end
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLOSE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Close()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and Vehicle[Passport] and Vehicle[Passport]["Net"] then
		--[[ local Players = vRPC.Players(source)
		for _,v in pairs(Players) do
			async(function()
				if Vehicle[Passport] and Vehicle[Passport]["Net"] then
					TriggerClientEvent("player:VehicleDoors",v,Vehicle[Passport]["Net"],"close")
				end
			end)
		end ]]

		local vehicle = NetworkGetEntityFromNetworkId(Vehicle[Passport]["Net"])
		local owner = (vehicle and vehicle ~= 0) and NetworkGetEntityOwner(vehicle) or nil
		TriggerClientEvent("player:VehicleDoors", owner or source, Vehicle[Passport]["Net"], "close")

		vRPC._stopAnim(source,false)

		Vehicle[Passport] = nil
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- TRUNKCHEST:OPENTRUNK
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("trunkchest:openTrunk")
AddEventHandler("trunkchest:openTrunk",function(Entity)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and VehicleChest(Entity[2]) > 0 then
		local PassportPlate = vRP.PassportPlate(Entity[1])

		if PassportPlate then
			Vehicle[Passport] = {
				["Net"] = Entity[4],
				["Plate"] = Entity[1],
				["Model"] = Entity[2],
				["User"] = PassportPlate["Passport"],
				["Weight"] = VehicleChest(Entity[2]),
				["Data"] = "Trunkchest:"..PassportPlate["Passport"]..":"..Entity[2]
			}

			local Network = NetworkGetEntityFromNetworkId(Vehicle[Passport]["Net"])

			if GetVehicleDoorLockStatus(Network) <= 1 then
				TriggerClientEvent("trunkchest:Open",source)

				--[[ local Players = vRPC.Players(source)
				for _,v in pairs(Players) do
					async(function()
						if Vehicle[Passport] and Vehicle[Passport]["Net"] then
							TriggerClientEvent("player:VehicleDoors",v,Vehicle[Passport]["Net"],"open")
						end
					end)
				end ]]

				local vehicle = NetworkGetEntityFromNetworkId(Entity[4])
				local owner = (vehicle and vehicle ~= 0) and NetworkGetEntityOwner(vehicle) or nil
				TriggerClientEvent("player:VehicleDoors", owner or source, Vehicle[Passport]["Net"], "open")
			else
				TriggerClientEvent("Notify",source,"Atenção","Veículo trancado.","important",5000)
				Vehicle[Passport] = nil
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Disconnect",function(Passport)
	if Vehicle[Passport] then
		Vehicle[Passport] = nil
	end
end)
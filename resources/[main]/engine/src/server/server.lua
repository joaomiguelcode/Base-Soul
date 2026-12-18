local VehFuels = {}

CreateThread(function()
	if GetResourceState("cacheaside") == "started" then
		local Cache = exports["cacheaside"]
		VehFuels = Cache:Get("engine", "VehFuels") or {}
	end
end)

AddEventHandler("onResourceStop", function(resourceName)
	if CurrentResource ~= resourceName then
		return
	end
	if GetResourceState("cacheaside") == "started" then
		exports["cacheaside"]:Set("engine", "VehFuels", VehFuels, 10)
	end
end)

---@param plate string
---@return string
local function normalizePlate(plate)
	if type(plate) ~= "string" then
		return ""
	end
	return (plate:gsub("^%s+", ""):gsub("%s+$", ""))
end

---@param fuelPrice number
---@param vehPlate string
---@param currentFuel number
---@return boolean
function APIC.PaymentFuel(fuelPrice, vehPlate, currentFuel)
	local source = source
	local Passport = vRP.Passport(source)
	if not Passport then
		return false
	end

	local gasPrice = parseInt(fuelPrice)
	local plate = normalizePlate(vehPlate)
	local fuel = math.max(0.0, math.min(100.0, tonumber(currentFuel) or 0.0))

	if gasPrice <= 0 then
		if plate ~= "" then
			SetVehicleFuel(vehPlate, fuel)
		end
		return true
	end

	if vRP.PaymentFull(Passport, gasPrice) then
		if plate ~= "" then
			SetVehicleFuel(vehPlate, fuel)
		end
		return true
	end

	TriggerClientEvent("Notify", source, "negado", "<b>Dólares</b> insuficientes.", 5000)
	return false
end

---@return boolean
function APIC.PurchasePetrolCan()
	local source = source
    if source and exports["cerberus"]:SafeEvent(source, "enginePurchasePetrolCan", { time = 5, noBan = true, notification = true }) then
        return false
    end
	local Passport = vRP.Passport(source)
	if not Passport then
		return false
	end
	local price = parseInt(Config.PrecoPetrolCan or 0)
	if price <= 0 then
		return false
	end
	if vRP.PaymentFull(Passport, price) then
        vRP._GenerateItem(Passport, "WEAPON_PETROLCAN", 1, true)
        TriggerClientEvent("Notify", source, "sucesso", "Galão adicionado ao inventário.", 5000)
        return true
    else
		TriggerClientEvent("Notify", source, "negado", "<b>Dólares</b> insuficientes.", 5000)
	end
	
	return false
end

---@return boolean
function APIC.PurchasePetrolCanAmmo()
	local source = source
    if source and exports["cerberus"]:SafeEvent(source, "enginePurchasePetrolCanAmmo", { time = 5, noBan = true, notification = true }) then
        return false
    end
	local Passport = vRP.Passport(source)
	if not Passport then
		return false
	end
    
	local price = parseInt(Config.PrecoPetrolCanAmmo or 0)
	local amount = parseInt(Config.QtdPetrolCanAmmo or 0)
	if price <= 0 or amount <= 0 then
		return false
	end
	if vRP.PaymentFull(Passport, price) then
        vRP._GenerateItem(Passport, "WEAPON_PETROLCAN_AMMO", amount, true)
        TriggerClientEvent("Notify", source, "sucesso", "Combustível do galão adicionado ao inventário.", 5000)
        return true
    else
        TriggerClientEvent("Notify", source, "negado", "<b>Dólares</b> insuficientes.", 5000)
	end
	return false
end

---@return boolean
function APIC.PurchasePetrolCanKit()
	local source = source
	if source and exports["cerberus"]:SafeEvent(source, "enginePurchasePetrolCanKit", {
        time = 5,
        noBan = true,
        notification = true,
    }) then
        return false
    end
	local Passport = vRP.Passport(source)
	if not Passport then
		return false
	end
	local priceCan = parseInt(Config.PrecoPetrolCan or 0)
	local priceAmmo = parseInt(Config.PrecoPetrolCanAmmo or 0)
	local amount = parseInt(Config.QtdPetrolCanAmmo or 0)
	local total = priceCan + priceAmmo
	if priceCan <= 0 or priceAmmo <= 0 or amount <= 0 or total <= 0 then
		return false
	end
	if vRP.PaymentFull(Passport, total) then
        vRP._GenerateItem(Passport, "WEAPON_PETROLCAN", 1, true)
        vRP._GenerateItem(Passport, "WEAPON_PETROLCAN_AMMO", amount, true)
        TriggerClientEvent("Notify", source, "sucesso", "Kit galão + combustível adicionado ao inventário.", 5000)
        return true
    else
		TriggerClientEvent("Notify", source, "negado", "<b>Dólares</b> insuficientes.", 5000)
	end
    return false
end

---@param vehPlate string
---@return number
function APIC.VehicleFuel(vehPlate)
	local plate = normalizePlate(vehPlate)
	if plate ~= "" and not VehFuels[plate] then
		VehFuels[plate] = 50.0
	end
    if VehFuels[plate] == 0.0 or VehFuels[plate] == 0 then
        VehFuels[plate] = 50.0
    end
	return VehFuels[plate] or 50.0
end

function APIC.GetMoney()
	local src = source
	local Passport = vRP.Passport(src)
	if not Passport then
		return 0
	end
	local wallet = vRP.ItemAmount(Passport, "dollars") or 0
	local bank = vRP.GetBank(src) or 0
	return wallet + bank
end

---@param vehPlate string
---@param vFuel number
function SetVehicleFuel(vehPlate, vFuel)
	local plate = normalizePlate(vehPlate)
	if plate == "" then
		return
	end
	local fuel = math.max(0.0, math.min(100.0, tonumber(vFuel) or 0.0))
	VehFuels[plate] = fuel
end

RegisterNetEvent("engine:tryFuel", SetVehicleFuel)

---@param vehPlate string
---@return number
exports("engineFuel", function(vehPlate)
	local plate = normalizePlate(vehPlate)
	if plate ~= "" and not VehFuels[plate] then
		VehFuels[plate] = 50.0
	end
	return VehFuels[plate] or 50.0
end)

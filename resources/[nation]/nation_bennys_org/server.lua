serverScript = true
local Tunnel = Tunnel or module("vrp","lib/Tunnel")
local Proxy = Proxy or module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")
func = {}
Tunnel.bindInterface("nation_bennys",func)
Proxy.addInterface("nation_bennys",func)
fclient = Tunnel.getInterface("nation_bennys")

local vehicleTyres = GlobalState.vehicleTyres or {}
GlobalState.vehicleTyres = vehicleTyres

CreateThread(function()
    for _,veh in pairs(GetAllVehicles()) do
        if (Entity(veh).state or {}).inBennys then
            Entity(veh).state.inBennys = nil
            FreezeEntityPosition(veh,false)
        end
    end
end)

function func.checkPermission(perm)
    local source = source
    local user_id = vRP.Passport(source)
    local perm = perm or config.permissao
    if not perm then return true end
    if type(perm) == "table" then
        for i, p in pairs(perm) do
            if vRP.hasPermission(user_id, p) then
                return true
            end
        end
    elseif vRP.hasPermission(user_id,perm) then
        return true
    end
    if config.servermsg then
        TriggerClientEvent("Notify",source,"negado",config.servermsg[1],5000)
    else
        TriggerClientEvent("Notify",source,"negado","Você não tem permissão",5000)
    end
    return false
end

function func.checkMotoPermission()
    local source = source
    local user_id = vRP.Passport(source)
    if config.moto_permission then
        if vRP.hasPermission(user_id,config.moto_permission) then
            return true
        end
    else
        return true
    end
    if config.servermsg then
        TriggerClientEvent("Notify",source,"negado",config.servermsg[1],5000)
    else
        TriggerClientEvent("Notify",source,"negado","Você não tem permissão",5000)
    end
    return false
end


function func.checkVehicle(vehicle)
    local source = source
    local user_id = vRP.Passport(source)
    local veh = NetworkGetEntityFromNetworkId(vehicle)
    if DoesEntityExist(veh) then 
        local state = Entity(veh).state
        if state.inBennys then
            if config.servermsg then
                TriggerClientEvent("Notify",source,"negado",config.servermsg[2],5000)
            else
                TriggerClientEvent("Notify",source,"negado","Veículo já está sendo modificado por outro mecânico.",5000)
            end
            return false
        else
            state.inBennys = source
            FreezeEntityPosition(veh,true)
            return true
        end
    end
    return true
end

function format(n)
	local left,num,right = string.match(n,[[^([^%d]*%d)(%d*)(.-)$]])
	return left..(num:reverse():gsub('(%d%d%d)','%1.'):reverse())..right
end

function func.removeVehicle(vehicle)
    local veh = NetworkGetEntityFromNetworkId(vehicle)
    if DoesEntityExist(veh) then 
        FreezeEntityPosition(veh,false)
    end
    Wait(2500)
    if DoesEntityExist(veh) then 
        Entity(veh).state.inBennys = nil
    end
end


function tryPay(user_id,price)
    if config.tryPay then
        return config.tryPay(user_id,price)
    else
        return vRP.PaymentFull(user_id,price)
    end
end

function func.repairVehicle(vehicle, damage)
    if vehicle and damage then
        local source = source
        local user_id = vRP.Passport(source)
        local price = math.floor(250+150* ((1000-damage)/100))
        if config.repair_price then
            price = parseInt(config.repair_price)
        end
        if tryPay(user_id,price) then
            return true
        else
            if config.servermsg then
                TriggerClientEvent("Notify",source,"negado",config.servermsg[3](format(price)),5000)
            else
                TriggerClientEvent("Notify",source,"negado","Você não possui <b>$"..format(price).."</b>.",5000)
            end
        end
    end
    return false
end


function func.checkPayment(cart, model, plate)
    local source = source
    local user_id = vRP.Passport(source)
    local money = parseInt(vRP.GetBank(user_id) or 0)
    local value = cart["total"]
    if value and user_id then
        if (config.tryPayMods and config.tryPayMods(source,user_id,cart, model, plate)) or (not config.tryPayMods and tryPay(user_id,value)) then
            return true
        else
            if money < value and config.servermsg then
                TriggerClientEvent("Notify",source,"negado",config.servermsg[3](format(value)),5000)
            elseif money < value then
                TriggerClientEvent("Notify",source,"negado","Você não possui <b>$"..format(value).."</b>.",5000)
            end
        end
    end
    return false
end


local MOD_NAMES = {
    [0]="Aerofólio",[1]="P. Dianteiro",[2]="P. Traseiro",[3]="Saias",
    [4]="Escapamento",[5]="Chassi",[6]="Grelha",[7]="Capô",
    [8]="Para-lama",[9]="Para-lama Tras.",[10]="Teto",
    [11]="Motor",[12]="Freios",[13]="Transmissão",[14]="Buzina",
    [15]="Suspensão",[16]="Blindagem",[18]="Turbo",
    [20]="Fumaça",[22]="Farol Xenon",[23]="Rodas Diant.",[24]="Rodas Tras."
}
local WHEEL_TYPES = {"Padrão","Sport","Muscle","Lowrider","SUV","Offroad","Tuner","Highend"}

local function formatMods(custom)
    if not custom then return "N/A" end
    local parts = {}

    if custom.mods then
        for slot, data in pairs(custom.mods) do
            local idx = tonumber(slot)
            local name = MOD_NAMES[idx]
            if name and data and data.mod then
                local mod = tonumber(data.mod) or -1
                if mod >= 0 then
                    if idx == 18 then
                        table.insert(parts, "Turbo: Sim")
                    else
                        table.insert(parts, name .. ": Nv." .. (mod + 1))
                    end
                end
            end
        end
    end

    if custom.color then
        local ptype = custom.pcolortype or "padrão"
        local stype = custom.scolortype or "padrão"
        if custom.customPcolor then
            local c = custom.customPcolor
            table.insert(parts, "Cor Primária: RGB("..c[1]..","..c[2]..","..c[3]..") ["..ptype.."]")
        elseif custom.color[1] then
            table.insert(parts, "Cor Primária: "..custom.color[1].." ["..ptype.."]")
        end
        if custom.customScolor then
            local c = custom.customScolor
            table.insert(parts, "Cor Secundária: RGB("..c[1]..","..c[2]..","..c[3]..") ["..stype.."]")
        elseif custom.color[2] then
            table.insert(parts, "Cor Secundária: "..custom.color[2].." ["..stype.."]")
        end
    end

    if custom.neon and custom.neoncolor then
        local c = custom.neoncolor
        table.insert(parts, "Neon: RGB("..c[1]..","..c[2]..","..c[3]..")")
    elseif custom.neon then
        table.insert(parts, "Neon: Ativo")
    end

    if custom.windowtint and custom.windowtint ~= false then
        table.insert(parts, "Vidro: Nv."..tostring(custom.windowtint))
    end

    if custom.bulletProofTyres then
        table.insert(parts, "Pneus Blindados: Sim")
    end

    if custom.wheeltype then
        local wt = tonumber(custom.wheeltype) or 0
        table.insert(parts, "Tipo de Roda: "..(WHEEL_TYPES[wt + 1] or "Tipo "..wt))
    end

    if custom.sticker and tonumber(custom.sticker) and tonumber(custom.sticker) >= 0 then
        table.insert(parts, "Adesivo: Nv."..custom.sticker)
    end

    if #parts == 0 then return "Nenhuma modificação detectada" end
    return table.concat(parts, " | ")
end

function func.saveVehicle(vehname,vehplate,custom,netid)
    -- print("[BENNYS-DEBUG] func.saveVehicle chamado | vehname: " .. tostring(vehname) .. " | plate: " .. tostring(vehplate))
    local source = source
    TriggerEvent("nation:updateVehicleMods", vehplate, netid)
    if config.saveVehicle then
        config.saveVehicle(vehplate,custom,vehname,netid)
    else
        local vehuser = vRP.PassportPlate(vehplate)
        if vehuser then
            exports["oxmysql"]:execute_async(
                "REPLACE INTO entitydata(dkey,dvalue) VALUES(?,?)",
                { "custom:" .. vehuser.Passport .. ":" .. vehname, json.encode(custom) }
            )
        end
    end
    local vehicle = NetworkGetEntityFromNetworkId(netid)
    if DoesEntityExist(vehicle) then
        checkVehicleTyres(netid, custom)
    end

    local mechanicPassport = vRP.Passport(source)
    local ownerData = vRP.PassportPlate(vehplate)
    local ownerPassport = ownerData and ownerData.Passport or "N/A"

    exports["vrp"]:Embed(
        "bennys",
        "**Mecânico:** " .. tostring(mechanicPassport) ..
        "\n**Dono do Veículo:** " .. tostring(ownerPassport) ..
        "\n**Veículo:** " .. tostring(vehname) ..
        "\n**Placa:** " .. tostring(vehplate) ..
        "\n**Modificações:** " .. formatMods(custom) ..
        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S")
    )
end



function func.getTunnerChip(name)
    local source = source
    local user_id = vRP.Passport(source)
    local rows = exports["oxmysql"]:query_async(
        "SELECT dvalue FROM entitydata WHERE dkey = ?",
        { "custom:" .. user_id .. ":t_veh_" .. name }
    )
    if rows and rows[1] and rows[1].dvalue then
        local custom = json.decode(rows[1].dvalue)
        if custom then
            return true, custom
        end
    end
    return false, nil
end

function func.getSavedMods(vehname,vehplate)
    if config.getSavedMods then
        return config.getSavedMods(vehplate, vehname)
    end
    local vehuser = vRP.PassportPlate(vehplate)
    if vehuser then
        local rows = exports["oxmysql"]:query_async(
            "SELECT dvalue FROM entitydata WHERE dkey = ?",
            { "custom:" .. vehuser.Passport .. ":" .. vehname }
        )
        if rows and rows[1] and rows[1].dvalue then
            local custom = json.decode(rows[1].dvalue)
            if custom then
                return custom
            end
        end
    end
    return false
end


function func.syncMods(vnet, custom, damage)
    local source = source
    if not serverScript then return end
    local vehicle = NetworkGetEntityFromNetworkId(vnet)
    if DoesEntityExist(vehicle) then
        checkVehicleTyres(vnet, custom)
        if custom and custom.customPcolor and custom.customScolor then
            local owner = NetworkGetEntityOwner(vehicle)
            local target = source
            if owner ~= nil and owner >= 0 then
                target = owner
            end
            fclient._applyMods(target, custom, vnet, damage)
        elseif damage then
            local owner = NetworkGetEntityOwner(vehicle) or source
            fclient._applyMods(owner, custom, vnet, damage)
        end
    end
end


function checkVehicleTyres(netid, tuning)
    if GetResourceState("nation-garages") == "started" or not tuning then return end
    local vehicle = NetworkGetEntityFromNetworkId(netid)
    if DoesEntityExist(vehicle) then
        local state = Entity(vehicle).state
        state.tuning = tuning
        if type(tuning.bulletProofTyres) == "boolean" and tuning.bulletProofTyres == false and not vehicleTyres[netid] then
            vehicleTyres[netid] = true
            GlobalState.vehicleTyres = vehicleTyres
        elseif vehicleTyres[netid] then
            vehicleTyres[netid] = false
            GlobalState.vehicleTyres = vehicleTyres
            CreateThread(function()
                Wait(3000)
                vehicleTyres[netid] = nil
                GlobalState.vehicleTyres = vehicleTyres
            end)
        end
        CreateThread(function()
            Wait(2000)
            local v = NetworkGetEntityFromNetworkId(netid)
            if DoesEntityExist(v) then
                Entity(v).state.tuning = nil
            end
        end)
    else
        vehicleTyres[netid] = nil
        GlobalState.vehicleTyres = vehicleTyres
    end
end

AddEventHandler('entityRemoved',function(entity)
    if DoesEntityExist(entity) then
        local netid = NetworkGetNetworkIdFromEntity(entity)
        if vehicleTyres[netid] then
            vehicleTyres[netid] = nil
            GlobalState.vehicleTyres = vehicleTyres
        end
    end
end)

--[[ CreateThread(function()
    while true do
        for netid, vehData in pairs(vehicleTyres) do
            checkVehicleTyres(netid)
        end
        Wait(2000)
    end
end) ]]


RegisterServerEvent('nation:syncApplyMods')
AddEventHandler('nation:syncApplyMods',func.syncMods)

RegisterServerEvent('nation:syncTunnerChip')
AddEventHandler('nation:syncTunnerChip',function(custom,vnet)
    if not serverScript then return end
    TriggerClientEvent('nation:applytunnerchip',-1,custom,vnet)
end)

RegisterServerEvent('nation_bennys:debug')
AddEventHandler('nation_bennys:debug',function(plate, custom)
    -- print("\nAPLICANDO MODS PLACA "..plate)
	-- print("MODS:\n")
	-- print(json.encode(custom))
end)




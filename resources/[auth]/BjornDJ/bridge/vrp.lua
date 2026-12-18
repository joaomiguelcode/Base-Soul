-----------------------------------------------------------------------------
--------------------[ DEVELOPED BY BJORN IRONSIDE ]--------------------------
-----------------------[  Discord: bjorn_01 ]--------------------------------
-----------------------------------------------------------------------------

local Tunnel = nil
local Proxy = nil
local vRP = nil
local vRPClient = nil
local tunnelList = {"lib/Tunnel", "lib/tunnel"}     ----- Altere se o tunnel da sua framework for diferente.
local proxyList =  {"lib/Proxy", "lib/proxy"}       ----- Altere se o proxy da sua framework for diferente.

FrameworkLoaded = false
Framework = nil

CreateThread(function()

    while not SystemConfig["Framework"] do Wait(500) end

    local supportedFrameworks = {
        vrp =               "vrp",
        vrpex =             "vrp",
        creativev5 =        "creativev5",
        creativev6 =        "creativev6",
        creativenetwork =   "creativenetwork"
    }

    Framework = supportedFrameworks[string.lower(SystemConfig["Framework"])]

    if not Framework then return end
    if not IsDuplicityVersion() then return end
    if not CheckDependency() then return end
    if not GetTunnelAndProxy() then return end

    if Framework == "vrp" then                      ------------------------- VRP / VRPex

        GetPlayer = function(source)
            return vRP.getUserId(source)
        end

        GetIdentity = function(user_id)
            local identity = vRP.getUserIdentity(user_id)
            return identity.name
        end

        CheckPermission = function(user_id, permission)
            return vRP.hasPermission(user_id, permission)
        end

        CheckItem = function(user_id, item)
            local itemAmount = vRP.getInventoryItemAmount(user_id, item)
            return type(itemAmount) == "table" and itemAmount[1] or itemAmount
        end

        RemoveItem = function(user_id, item, amount)
            return vRP.tryGetInventoryItem(user_id,item,amount)
        end

        GiveItem = function(user_id, item, amount)
            return vRP.giveInventoryItem(user_id, item, amount)
        end

        RemoveMoney = function(user_id, amount)
            return vRP.tryFullPayment(user_id, amount) or vRP.tryPayment(user_id, amount)
        end

        GiveMoney = function(user_id, amount)
            return vRP.giveMoney(user_id, amount)
        end

        GetUsers = function()
            return vRP.getUsers()
        end

        Revive = function(source, health)
            vRPClient.killGod(source)
            vRPClient.setHealth(source, health or 400)
        end

        SetHealth = function(source, health)
            vRPClient.setHealth(source, health or 400)
        end

        Prompt = function(source, message)
            return vRP.prompt(source, message, "")
        end

        Request = function(source, message)
            local response = vRP.request(source, message, 30)
            if response then
                return type(response) == "table" and response[1] or response
            end
        end

        Prepare = function(action,data)
            return vRP.prepare(action,data)
        end

        Query = function(action,data)
            if data ~= nil then
                return vRP.query(action,data)
            else
                return vRP.query(action)
            end
        end

        Execute = function(action,data)
            if data ~= nil then
                return vRP.execute(action,data)
            else
                return vRP.execute(action)
            end
        end

    elseif Framework == "creativev5" then           ------------------------- Creative V5

        vKEYBOARD = Tunnel.getInterface("keyboard")

        GetPlayer = function(source)
            return vRP.getUserId(source)
        end

        GetIdentity = function(user_id)
            local identity = vRP.userIdentity(user_id)
            return identity.name
        end

        CheckPermission = function(user_id, permission)
            return vRP.hasPermission(user_id, permission)
        end

        CheckItem = function(user_id, item)
            local itemAmount = vRP.itemAmount(user_id, item)
            return type(itemAmount) == "table" and itemAmount[1] or itemAmount
        end

        RemoveItem = function(user_id, item, amount)
            return vRP.tryGetInventoryItem(user_id, item, amount)
        end

        GiveItem = function(user_id, item, amount)
            return vRP.giveInventoryItem(user_id, item, amount, true)
        end

        RemoveMoney = function(user_id, amount)
            return vRP.paymentFull(user_id, amount)
        end

        GiveMoney = function(user_id, amount)
            return vRP.giveInventoryItem(user_id, "dollars", amount, true)
        end

        GetUsers = function()
            return vRP.userList()
        end

        Revive = function(source, health)
            vRPClient.revivePlayer(source, health or 400)
        end

        SetHealth = function(source, health)
            vRPClient.revivePlayer(source, health or 400)
        end

        Prompt = function(source, message)
            local keyboard = vKEYBOARD.keySingle(source, message)
		    if keyboard then
                return keyboard[1]
		    end
        end

        Request = function(source, message)
            local response = vRP.request(source, message, 30)
            return type(response) == "table" and response[1] or response
        end

        Prepare = function(action,data)
            return vRP.prepare(action,data)
        end

        Query = function(action,data)
            if data ~= nil then
                return vRP.query(action,data)
            else
                return vRP.query(action)
            end
        end

        Execute = function(action,data)
            if data ~= nil then
                return vRP.execute(action,data)
            else
                return vRP.execute(action)
            end
        end


    elseif Framework == "creativev6" then           ------------------------- Creative V6

        vKEYBOARD = Tunnel.getInterface("keyboard")

        GetPlayer = function(source)
            return vRP.Passport(source)
        end

        GetIdentity = function(user_id)
            local identity = vRP.Identity(user_id)
            return identity.Name
        end

        CheckPermission = function(user_id, permission)
            return vRP.HasPermission(user_id, permission)
        end

        CheckItem = function(user_id,item)
            local itemAmount = vRP.ItemAmount(user_id,item)
            return type(itemAmount) == "table" and itemAmount[1] or itemAmount
        end

        RemoveItem = function(user_id,item,amount)
            return vRP.TakeItem(user_id, item, amount)
        end

        GiveItem = function(user_id, item, amount)
            return vRP.GiveItem(user_id, item, amount, true)
        end

        RemoveMoney = function(user_id, amount)
            return vRP.PaymentFull(user_id, amount)
        end

        GiveMoney = function(user_id,amount)
            return vRP.GiveItem(user_id,"dollars",amount)
        end

        GetUsers = function()
            return vRP.Players()
        end

        Revive = function(source, health)
            vRP.Revive(source, health or 400)
        end

        SetHealth = function(source, health)
            vRP.Revive(source, health or 400)
        end

        Prompt = function(source, message)
            local keyboard = vKEYBOARD.keySingle(source, message)
		    if keyboard then
                return keyboard[1]
		    end
        end

        Request = function(source, message)
            local response = vRP.Request(source, message, 30)
            return type(response) == "table" and response[1] or response
        end

        Prepare = function(action,data)
            return vRP.Prepare(action,data)
        end

        Query = function(action,data)
            if data ~= nil then
                return vRP.Query(action,data)
            else
                return vRP.Query(action)
            end
        end

        Execute = function(action,data)
            if data ~= nil then
                return vRP.Query(action,data)
            else
                return vRP.Query(action)
            end
        end

    elseif Framework == "creativenetwork" then      ------------------------- Creative Network

        vKEYBOARD = Tunnel.getInterface("keyboard")

        GetPlayer = function(source)
            return vRP.Passport(source)
        end

        GetIdentity = function(user_id)
            local identity = vRP.Identity(user_id)
            return identity.Name
        end

        CheckPermission = function(user_id, permission)
            return vRP.HasGroup(user_id, permission)
        end

        CheckItem = function(user_id,item)
            local itemAmount = vRP.ItemAmount(user_id,item)
            return type(itemAmount) == "table" and itemAmount[1] or itemAmount
        end

        RemoveItem = function(user_id,item,amount)
            return vRP.TakeItem(user_id, item, amount)
        end

        GiveItem = function(user_id, item, amount)
            return vRP.GiveItem(user_id, item, amount, true)
        end

        RemoveMoney = function(user_id, amount)
            return vRP.PaymentFull(user_id, amount)
        end

        GiveMoney = function(user_id,amount)
            return vRP.GiveItem(user_id,"dollars",amount)
        end

        GetUsers = function()
            return vRP.Players()
        end

        Revive = function(source, health)
            vRP.Revive(source, health or 400)
        end

        SetHealth = function(source, health)
            vRP.Revive(source, health or 400)
        end

        Prompt = function(source, message)
            local keyboard = vKEYBOARD.Primary(source, message)
		    if keyboard then
                return keyboard[1]
		    end
        end

        Request = function(source, message)
            local response = vRP.Request(source, message, 30)
            return type(response) == "table" and response[1] or response
        end

        Prepare = function(action,data)
            return vRP.Prepare(action,data)
        end

        Query = function(action,data)
            if data ~= nil then
                return vRP.Query(action,data)
            else
                return vRP.Query(action)
            end
        end

        Execute = function(action,data)
            if data ~= nil then
                return vRP.Query(action,data)
            else
                return vRP.Query(action)
            end
        end
    end
    FrameworkLoaded = true
end)

-----------------------------------------------------------------------------
--------------------Notify (Altere se a sua for diferente--------------------
-----------------------------------------------------------------------------

local notifyColors = {
    vrp =               { sucesso = "sucesso",  aviso = "aviso",    negado = "negado"   },
    creativev5 =        { sucesso = "verde",    aviso = "amarelo",  negado = "vermelho" },
    creativev6 =        { sucesso = "verde",    aviso = "amarelo",  negado = "vermelho" },
    creativenetwork =   { sucesso = "verde",    aviso = "amarelo",  negado = "vermelho" }
}

function Notify(type, message, source)
    local color = notifyColors[Framework][type]
    local time = 5000
    if color then
        if source then
            TriggerClientEvent("Notify", source, color, message, time)
        else
            TriggerEvent("Notify", color, message, time)
        end
    end
end


-----------------------------------------------------------------------------
--------------------Funções (Mexa somente se necessário)---------------------
-----------------------------------------------------------------------------
function CheckDependency()
    local resourceName = GetCurrentResourceName()
    local resourcePath = GetResourcePath(resourceName) .. "/fxmanifest.lua"
    local file = io.open(resourcePath, "r+")

    if not file then
        print("^8["..resourceName.."] - Não foi possível abrir o fxmanifest.lua para leitura.^0")
        return false
    end

    local content = file:read("*a")
    if content:find('["@]vrp/lib/utils.lua"') then
        file:close()
        return true
    end

    print("^8["..resourceName.."]^0 -^1 Instalando dependências do script...^0")
    local updatedContent = content:gsub("shared_scripts%s*{", function(existing)
        return existing .. '\n    "@vrp/lib/Utils.lua",'
    end)

    file:seek("set", 0)
    file:write(updatedContent)
    file:close()

    print("^8["..resourceName.."]^0 -^2 Dependência '@vrp/lib/Utils.lua' adicionada com sucesso!^0")
    print("^8["..resourceName.."]^0 -^3 Necessário dar refresh e ensure no script para funcionar^0")
    return false
end

function GetTunnelAndProxy()

    if not GetResourceState("vrp"):find("start") then
        print("^1[ERRO] - A vrp não foi iniciada! Verifique se a sua framework está configurada corretamente no config.")
        return
    end

    for _,v in pairs(tunnelList) do
       local success, result = pcall(function() return module("vrp", v) end)
        if success then
            Tunnel = result
            break
        end
    end

    for _,v in pairs(proxyList) do
       local success, result = pcall(function() return module("vrp", v) end)
        if success then
            Proxy = result
            break
        end
    end

    if Tunnel and Proxy then
        vRP = Proxy.getInterface("vRP")
        vRPClient = Tunnel.getInterface("vRP")
        return true
    else
        print("^1[ERRO] - Não foi possível carregar o Tunnel/Proxy. Dê refresh e ensure no script!^0")
        return false
    end
end
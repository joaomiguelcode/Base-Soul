-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
src = {}
Tunnel.bindInterface("remap", src)
vCLIENT = Tunnel.getInterface("remap")
-----------------------------------------------------------------------------------------------------------------------------------------
-- PERMISSION FUNCTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
local function HasPermission(user_id)
    if not Config.UsePermissionSystem then
        return true
    end
    
    return vRP.hasPermission(user_id, Config.Permission)
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- TUNNEL FUNCTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
function src.RequestRemapAccess()
    local source = source
    local user_id = vRP.Passport(source)
    
    if user_id then
        if not HasPermission(user_id) then
            TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar o sistema de remap!", 5000)
            return
        end
        
        local Coords = GetEntityCoords(GetPlayerPed(source))
        local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)
        exports["vrp"]:Embed("remap",
            "**Passaporte:** " .. user_id ..
            "\n**Ação:** Abriu painel de remap" ..
            "\n**CDS:** " .. CoordText ..
            "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
        0xa3c846)

        TriggerClientEvent("remap:OpenPanel", source)
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- REMAP LOGS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("remap:LogApply")
AddEventHandler("remap:LogApply", function(vehicleInfo, data)
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return end

    local Coords = GetEntityCoords(GetPlayerPed(source))
    local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)
    local configText = string.format(
        "motorForce=%.2f, curveForce=%.2f, brakeForce=%.2f, lowTraction=%.2f, frontTraction=%.2f, upshiftSpeed=%.2f, downshiftSpeed=%.2f",
        tonumber(data.motorForce) or 0,
        tonumber(data.curveForce) or 0,
        tonumber(data.brakeForce) or 0,
        tonumber(data.lowTraction) or 0,
        tonumber(data.frontTraction) or 0,
        tonumber(data.upshiftSpeed) or 0,
        tonumber(data.downshiftSpeed) or 0
    )

    exports["vrp"]:Embed("comandosadmin",
        "**Passaporte:** " .. user_id ..
        "\n**Ação:** Aplicou remap" ..
        "\n**Veículo:** " .. (vehicleInfo.model or "N/A") ..
        "\n**Placa:** " .. (vehicleInfo.plate or "N/A") ..
        "\n**Config:** " .. configText ..
        "\n**CDS:** " .. CoordText ..
        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
    0xa3c846)
end)

RegisterNetEvent("remap:LogReset")
AddEventHandler("remap:LogReset", function(vehicleInfo)
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return end

    local Coords = GetEntityCoords(GetPlayerPed(source))
    local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)

    exports["vrp"]:Embed("comandosadmin",
        "**Passaporte:** " .. user_id ..
        "\n**Ação:** Resetou remap" ..
        "\n**Veículo:** " .. (vehicleInfo.model or "N/A") ..
        "\n**Placa:** " .. (vehicleInfo.plate or "N/A") ..
        "\n**CDS:** " .. CoordText ..
        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
    0xffcc00)
end)

RegisterNetEvent("remap:LogImport")
AddEventHandler("remap:LogImport", function(vehicleInfo, code)
    local source = source
    local user_id = vRP.Passport(source)
    if not user_id then return end

    local Coords = GetEntityCoords(GetPlayerPed(source))
    local CoordText = string.format("%.2f, %.2f, %.2f", Coords.x, Coords.y, Coords.z)

    exports["vrp"]:Embed("comandosadmin",
        "**Passaporte:** " .. user_id ..
        "\n**Ação:** Importou remap" ..
        "\n**Código:** " .. (code or "N/A") ..
        "\n**Veículo:** " .. (vehicleInfo.model or "N/A") ..
        "\n**Placa:** " .. (vehicleInfo.plate or "N/A") ..
        "\n**CDS:** " .. CoordText ..
        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
    0xa3c846)
end)
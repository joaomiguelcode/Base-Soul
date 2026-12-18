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
vCLIENT = Tunnel.getInterface("caquinho")

RegisterServerEvent("caquinho:CheckPermission")
AddEventHandler("caquinho:CheckPermission", function(variation)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        if vRP.HasGroup(Passport, "Admin", 1) or vRP.HasGroup(Passport, "Caquinho") then
            if variation == "remove" then
                vCLIENT.deleteCaquinho(source)
            elseif variation >= 1 and variation <= 6 then
                vCLIENT.createCaquinho(source, variation)
            end
        else
            TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este comando.", 5000)
        end
    end
end)

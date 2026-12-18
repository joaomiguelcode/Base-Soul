local Proxy = module("vrp","lib/Proxy")
local Tunnel = module("vrp","lib/Tunnel")
vRP = Proxy.getInterface("vRP")
vKEYBOARD = Tunnel.getInterface("keyboard")

RegisterCommand("sound",function(source,args,rawCommand)
    local source = source
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport, 'Clevel', 1) then
            local Players = vRP.Players()
            local url = vKEYBOARD.keySingle(source,"URL:")
            if url ~= nil then
                for _,Sources in pairs(Players) do
                    TriggerClientEvent("sounds:Url",Sources,url,1)
                    Citizen.Wait(50)
                end
            end
        end
    end
end)

RegisterCommand("video",function(source,args)
    local source = source
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport, 'Clevel', 1) then
            if args[1] == "stop" then
                local Players = vRP.Players()
                for _,Sources in pairs(Players) do
                    TriggerClientEvent("video:Stop",Sources)
                    Citizen.Wait(50)
                end
            else
                local url = vKEYBOARD.keySingle(source,"URL do vídeo:")
                if url ~= nil then
                    local Players = vRP.Players()
                    for _,Sources in pairs(Players) do
                        TriggerClientEvent("video:Url",Sources,url,1)
                        Citizen.Wait(50)
                    end
                end
            end
        end
    end
end)

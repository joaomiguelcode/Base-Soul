local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

RegisterNetEvent("next_powers:MetGalaSuzyMiss2")
AddEventHandler("next_powers:MetGalaSuzyMiss2", function(boneCoords,ped, partDict, particles, size, duration)
    TriggerClientEvent("next_particle:MetGalaSuzyMiss2", -1,boneCoords, ped, partDict, particles, size, duration)
end)
RegisterNetEvent("next_powers:MetGalaSuzyMiss")
AddEventHandler("next_powers:MetGalaSuzyMiss", function(boneCoords,ped, partDict, particles, size, duration)
    TriggerClientEvent("next_particle:MetGalaSuzyMiss", -1,boneCoords, ped, partDict, particles, size, duration)
end)
RegisterNetEvent("next_powers:particleS")
AddEventHandler("next_powers:particleS", function(boneCoords, partDict, particles, size, duration, sound, timeout)
    TriggerClientEvent("next_powers:particleC", -1, boneCoords, partDict, particles, size, duration, sound, timeout)
end)

RegisterCommand("suzy",function(source,args,rawCommand)
    local Passport = vRP.Passport(source)
    if not vRP.HasGroup(Passport, "Clevel") then return end
    TriggerClientEvent("next_powers:MetGalaSuzyMiss", source)
    TriggerClientEvent("next_powers:MetGalaSuzyMiss2", source)
    TriggerClientEvent("next_powers:Caminhar", source)
end)
RegisterCommand("suzyy",function(source,args,rawCommand)
    local Passport = vRP.Passport(source)
    if not vRP.HasGroup(Passport, "Clevel") then return end
    if args[1] then
        TriggerClientEvent("next_powers:Aguaa", source, args[1])
    else
        TriggerClientEvent("next_powers:Aguaa", source)
    end
end)

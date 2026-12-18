local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPC = Tunnel.getInterface("vRP")

Soul = {}
Tunnel.bindInterface(GetCurrentResourceName(), Soul)
vCLIENT = Tunnel.getInterface(GetCurrentResourceName())

local BioTrackerCalls = {}

local Vips = { 
    { name = "Clevel", time = 10, playerVip = false },
    { name = "Advanced", time = 40, playerVip = false },
    { name = "Esmeralda", time = 60, playerVip = false },
	{ name = "Rubi", time = 90, playerVip = false },
    { name = "Crianca", time = 100, playerVip = false },
    { name = "Police32", time = 30, playerVip = false },
    { name = "Police16", time = 60, playerVip = false },   
    { name = "Soul", time = 30, playerVip = false }, 
    { name = "Diamante", time = 60, playerVip = false }, 
    { name = "Praiano", time = 80, playerVip = false },
    { name = "Kwpass", time = 80, playerVip = false },
    { name = "Gvypass", time = 80, playerVip = false },
    { name = "Mario", time = 90, playerVip = false },   
    { name = "Lolabugs", time = 90, playerVip = false },
    { name = "Pascoa", time = 90, playerVip = false },
    { name = "Lola", time = 90, playerVip = false },
    { name = "Pernalonga", time = 90, playerVip = false },
    { name = "Fnaf", time = 90, playerVip = false },
    { name = "Folia", time = 80, playerVip = false },
    { name = "Panico", time = 90, playerVip = false },
    { name = "SagradoProfano", time = 80, playerVip = false },
    { name = "Esmeralda", time = 60, playerVip = false }, 
    { name = "Police", time = 180, playerVip = false },
    { name = "Xtranho", time = 90, playerVip = false },
    { name = "Runners", time = 90, playerVip = false },
    { name = "Brasil", time = 90, playerVip = false },
    { name = "Valorant", time = 90, playerVip = false },
    { name = "Bobesponja", time = 90, playerVip = false },
    { name = "Chihiro", time = 90, playerVip = false },
    { name = "Ohana", time = 90, playerVip = false },
    { name = "Hellokitty", time = 90, playerVip = false },
    { name = "Labubu", time = 90, playerVip = false },
    { name = "Natal", time = 90, playerVip = false },
    { name = "Stranger", time = 90, playerVip = false },
    { name = "Friends", time = 90, playerVip = false },
    { name = "Grinch", time = 100, playerVip = false },
    { name = "Survival", time = 100, playerVip = false },
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- GETINFOS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.GetInfos(source)
    local Passport = vRP.Passport(source)
    if Passport then 
        local Identity = vRP.Identity(Passport)
        if Identity then 
            return Passport.." | "..Identity["name"].." "..Identity["name2"]
        end
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DEATHTIMERS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.DeathTimers()
    local source = source 
    local Passport = vRP.Passport(source)
    if Passport then
        local DeathTimer = 300
        local VipsLocal = {}
        for k,v in pairs(Vips) do
            VipsLocal[k] = {name = v.name, time = v.time, playerVip = false}
        end

        for k,v in pairs(VipsLocal) do 
            if vRP.HasGroup(Passport, v.name) then
                DeathTimer = v.time 
                v.playerVip = true
                break
            end
        end

        return DeathTimer,VipsLocal
    end
end
-- -----------------------------------------------------------------------------------------------------------------------------------------
-- -- DEATH CLEAR POLICE ACTION
-- -----------------------------------------------------------------------------------------------------------------------------------------
-- RegisterServerEvent("survival:DeathClearAction")
-- AddEventHandler("survival:DeathClearAction", function()
--     local source = source
--     local Passport = vRP.Passport(source)
--     if Passport and vRP.HasAction(Passport) then
--         vRP.SetAction(Passport, false)
--     end
-- end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GETRESPAWN
-----------------------------------------------------------------------------------------------------------------------------------------
local OrgSpawns = {
    { Group = "GOT", Coord = vec3(-529.33,-2392.83,21.62) },
    { Group = "COE", Coord = vec3(-529.33,-2392.83,21.62) },
    { Group = "Police", Coord = vec3(-529.33,-2392.83,21.62) },
    { Group = "Paramedic01", Coord = vec3(-1685.7,-948.79,7.67) },
}

function Soul.GetRespawn()
    local source = source
    local Passport = vRP.Passport(source)
    if Passport then
        for _,Table in pairs(OrgSpawns) do
            if vRP.HasGroup(Passport,Table["Group"]) then
                if Table["Group"] == "Police" then
                    if vRP.HasPermission(Passport,"PoliceNorte") then
                        return vec3(1853.94,3691.24,29.52)
                    end
                end
                return Table["Coord"]
            end
        end

        return vec3(-1690.07,-213.91,57.53)
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GIVEARMOUR
-----------------------------------------------------------------------------------------------------------------------------------------
local PlayerArmour = {}

RegisterServerEvent("survival:GiveArmour", function()
    local Amount = 100
    local source = source
    local Passport = vRP.Passport(source)

    if PlayerArmour[Passport] == nil then
        PlayerArmour[Passport] = 0
    end

    if PlayerArmour[Passport] > 0 then
        TriggerClientEvent("Notify",source,"negado","Você está em cooldown para aplicar o colete.")
    else
        local GetPlayerPed = GetPlayerPed(source)
        if GetPedArmour(GetPlayerPed) + Amount > 100 then
            Amount = 100 - GetPedArmour(GetPlayerPed)
        end

        if vRP.HasGroup(Passport,"Vipolice") then
            PlayerArmour[Passport] = 150
        else
            PlayerArmour[Passport] = 300
        end
    
        if GetPedArmour(GetPlayerPed) + Amount <= 100 then
            vRP._SetArmour(source,GetPedArmour(GetPlayerPed) + Amount)
        end
        TriggerClientEvent("Notify",source,"sucess","Você aplicou o colete balistico com sucesso!")
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ARMOURCOOLDOWN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("survival:ArmourCooldown", function()
    local source = source
    local Passport = vRP.Passport(source)
    local GetPlayerPed = GetPlayerPed(source)

    if PlayerArmour[Passport] == nil then
        PlayerArmour[Passport] = 0
    end

    PlayerArmour[Passport] = 0
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREAD
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
    while true do
        for Passport,Time in pairs(PlayerArmour) do
            if PlayerArmour[Passport] > 0 then
                PlayerArmour[Passport] = PlayerArmour[Passport] - 60
            end
        end

        Citizen.Wait(60000)
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- RESPAWN GG
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("survival:NotRespawn", function(error)
    local source = source
    local Passport = vRP.Passport(source)
    if Passport then
        print("Falhou ao respawnar Passport: " .. Passport)
        print("Error: " .. error)
        local webhookMessage = 
            "Player Não Respawnou"..
            "\n**Passaporte:** " .. Passport
            "\n**Error:** " .. error

        exports["vrp"]:Embed("NotRespawn", webhookMessage, 3092790)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- NOT RESPAWN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("survival:RespawnGG", function(wasInAirDrop, deathCoords, deathCode)
    local source = source
    local Passport = vRP.Passport(source)
    if Passport then
        TriggerEvent("paramedic:ClearUnconsciousAlert", Passport)
        TriggerEvent("anticl:respawn", source, deathCoords)

        vRP._UpgradeThirst(Passport, 100)
        vRP._UpgradeHunger(Passport, 100)

        if wasInAirDrop then
            local coords = deathCoords or vec3(0,0,0)
            exports["vrp"]:Embed("gg_airdrop",
                "**Source:** " .. source ..
                "\n**Passaporte:** " .. Passport ..
                "\n**Coordenadas:** " .. math.floor(coords.x) .. ", " .. math.floor(coords.y) .. ", " .. math.floor(coords.z) ..
                "\n**Código da Morte:** " .. (deathCode or "N/A")
            )
            return
        end

        local InventoryLog = vRP.GetInventoryLog(Passport)

        if InventoryLog == "" then
            InventoryLog = "Nenhum item no inventário."
        end

        vRP._ClearInventory(Passport)

        if vRP.GetWeight(Passport) > 30 and not vRP.CheckGroup(Passport, "Mochila") then
            vRP._SetWeight(Passport,30)
        end

        vRP._Query("playerdata/SetData",{ Passport = tonumber(Passport), dkey = "zo:attachs", dvalue = json.encode({}), lastupdate = os.time() })

        exports["relationship"]:giveItem(Passport)

        InventoryLog = InventoryLog:gsub("`", "")
        local InventoryLogLine = InventoryLog:gsub("\n", " | ")

        local coords = deathCoords or vec3(0,0,0)
        local webhookMessage = "**Source:** " .. source ..
            "\n**Passaporte:** " .. Passport ..
            "\n**Coordenadas:** " .. math.floor(coords.x) .. ", " .. math.floor(coords.y) .. ", " .. math.floor(coords.z) ..
            "\n**Código da Morte:** " .. (deathCode or "N/A") ..
            "\n**Itens Removidos:** " .. InventoryLogLine

        exports["vrp"]:Embed("GG", webhookMessage, 3092790)
    end
end)

RegisterNetEvent("inventory:biotracker", function()
    local source = source
    local Passport = vRP.Passport(source)
    if not Passport then return end
    if vRP.HasGroup(Passport, "Police") then return end

    local Service, Amount = vRP.NumPermission("HPIALL")
    if Amount <= 0 then return end

    local consult = vRP.InventoryItemAmount(Passport, 'biotracker')
    if consult[1] <= 0 then return end

    if getDurability(consult[2]) == 0 then
        return TriggerClientEvent("Notify",source,"important","Não foi possível disparar um chamado, seu <b>"..itemName('biotracker').."</b> está danificado.",5000)
    end

    vRP.TakeItem(Passport, consult[2], 1, true)
    TriggerClientEvent("Notify", source, 'important', 'Seu '..itemName('biotracker')..' disparou um chamado de emergência.', 5000)

    BioTrackerCalls[Passport] = os.time() + 300

    local Identity = vRP.Identity(Passport)
    local Coords = GetEntityCoords(GetPlayerPed(source))
    for HpiPassport, Sources in pairs(Service) do
        async(function()
            TriggerClientEvent("NotifyPush", Sources, { code = 13, title = "BioTracker", x = Coords["x"], y = Coords["y"], z = Coords["z"], criminal = "Foi emitido um chamado de emegência.", blipColor = 34 })
        end)
    end
end)

exports("HasBioTrackerCall", function(Passport)
    if not Passport then return false end
    if not BioTrackerCalls[Passport] then return false end
    if os.time() > BioTrackerCalls[Passport] then
        BioTrackerCalls[Passport] = nil
        return false
    end
    
    return true
end)

exports("ClearBioTrackerCall", function(Passport)
    if Passport and BioTrackerCalls[Passport] then
        BioTrackerCalls[Passport] = nil
    end
end)

Citizen.CreateThread(function()
    while true do
        local currentTime = os.time()
        for Passport, expiryTime in pairs(BioTrackerCalls) do
            if currentTime > expiryTime then
                BioTrackerCalls[Passport] = nil
            end
        end
        Citizen.Wait(60000)
    end
end)
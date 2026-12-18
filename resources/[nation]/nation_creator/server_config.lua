local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
fclient = Tunnel.getInterface("nation_creator")
func = {}
Tunnel.bindInterface("nation_creator", func)
Proxy.addInterface("nation_creator", func)
vHUD = Tunnel.getInterface("hud")
REQUEST = Tunnel.getInterface("request")

lockNamePlayers = {}

multiCharacter = true

---------------------------------------------------------------------------
-----------------------VERIFICAÇÃO DE PERMISSÃO--------------------------
---------------------------------------------------------------------------

if multiCharacter then
    vRP._Prepare("nation_creator/createAgeColumn","ALTER TABLE characters ADD IF NOT EXISTS age INT(11) NOT NULL DEFAULT 20")
    vRP._Prepare("nation_creator/update_user_first_spawn","UPDATE characters SET name2 = @firstname, name = @name, age = @age, sex = @sex WHERE id = @user_id")
    vRP._Prepare("nation_creator/create_characters","INSERT INTO characters(license,name,name2,phone,blood) VALUES(@steam,@name,@name2,@phone,@blood)")
    vRP._Prepare("nation_creator/remove_characters","UPDATE characters SET deleted = 1 WHERE id = @id")
    vRP._Prepare("nation_creator/get_characters","SELECT * FROM characters WHERE license = @steam and deleted = 0")
    vRP._Prepare("nation_creator/get_character","SELECT * FROM characters WHERE license = @steam and deleted = 0 and id = @user_id")
    vRP._Prepare("nation_creator/get_bank","SELECT * FROM characters WHERE id = @user_id")
    CreateThread(function() vRP.Query("nation_creator/createAgeColumn") end) -- criar coluna idade na db
else
    vRP._Prepare("nation_creator/update_user_first_spawn","UPDATE vrp_user_identities SET firstname = @firstname, name = @name, age = @age WHERE user_id = @user_id")
end

local setups = {}

function func.checkPermission(permission, src)
    local source = src or source
    local user_id = vRP.Passport(source)
    if type(permission) == "table" then
        for i, perm in pairs(permission) do
            if vRP.HasGroup(user_id, perm, 3) then
                return true
            end
        end
        return false
    end

    return vRP.HasGroup(user_id, permission, 3)
end


function func.startCreatorLockName(source)
    local Passport = vRP.Passport(source)
    if not Passport then return end
    local identity = vRP.Identity(Passport)
    if identity then
        lockNamePlayers[Passport] = { name = identity["name"], name2 = identity["name2"] }
    end
    fclient._startCreator(source)
end

function func.saveChar(name, lastName, age, char, id)
    local source = source
    local user_id = id or vRP.getUserId(source)
    if char then
        vRP._setUData(user_id, "nation_char", json.encode(char,{indent=false}))
    end
    local sex = "M"
    if name and lastName and age then
        if GetEntityModel(GetPlayerPed(source)) == GetHashKey("mp_f_freemode_01") then
            sex = "F"
        end
        local Passport = vRP.Passport(source)
        if Passport and lockNamePlayers[Passport] then
            name = lockNamePlayers[Passport].name
            lastName = lockNamePlayers[Passport].name2
            lockNamePlayers[Passport] = nil
        end
        vRP._Query("nation_creator/update_user_first_spawn",{ user_id = user_id, firstname = lastName, name = name, age = age, sex = sex })
    end
    TriggerClientEvent("nation_barbershop:init", source, char)
    local skin = "mp_m_freemode_01"
    if sex == "F" then
        skin = "mp_f_freemode_01"
    end
    vRP._SkinCharacter(user_id, skin)
    vRP._playerDropped(source,"Atualizando Personagem.")
    vRP._CharacterChosen(source,user_id,nil)
    return true
end


function getUserChar(user_id, source, nation)
    local char
    local data = vRP.getUData(user_id, "nation_char")
    if data and data.hair then
        char = data
        char.gender = getGender(user_id) or char.gender
    end
    
    return char
end


local userlogin = {}
function playerSpawn(user_id, source, first_spawn)
    if first_spawn then
        Wait(1000)
		processSpawnController(source,getUserChar(user_id, source),user_id)
	end
end

AddEventHandler("vRP:playerSpawn",playerSpawn)


vRP._Prepare("pd_history/GetPending","SELECT * FROM pd_history WHERE passport = @passport AND pd_pending = 1 ORDER BY created_at DESC LIMIT 1")
vRP._Prepare("pd_history/MarkProcessed","UPDATE pd_history SET pd_pending = 0 WHERE id = @id")

RegisterServerEvent("nation_creator:removeSpawnBypass")
AddEventHandler("nation_creator:removeSpawnBypass", function()
    local source = source
    -- if GetResourceState("soul-main") == "started" then
    --     exports["soul-main"]:SetTempPermission(source, "Client", "BypassFreecam", false, true)
    --     exports["soul-main"]:SetTempPermission(source, "Client", "BypassTeleport", false, true)
    --     exports["soul-main"]:SetTempPermission(source, "Client", "BypassSpectate", false, true)
    --     exports["soul-main"]:SetTempPermission(source, "Client", "BypassAnimation", false, true)
    -- end

    local Passport = vRP.Passport(source)
    if Passport then
        Citizen.CreateThread(function()
            Wait(2000) 
            
            local PendingPD = vRP.Query("pd_history/GetPending", { passport = Passport })
            if PendingPD and PendingPD[1] then
                TriggerClientEvent("Notify", source, "importante", "Você recebeu um <b>PD de Personagem</b>.\nVocê será redirecionado para a criação de personagem em instantes.", 8000)
                
                Wait(3000) 

                fclient._startCreator(source)

                vRP.Query("pd_history/MarkProcessed", { id = PendingPD[1]["id"] })
            end
        end)
    end
end)

function processSpawnController(source,char,user_id)
    getUserLastPosition(source, user_id)
    local source = source

    -- if GetResourceState("soul-main") == "started" then
    --     exports["soul-main"]:SetTempPermission(source, "Client", "BypassFreecam", true, true)
    --     exports["soul-main"]:SetTempPermission(source, "Client", "BypassTeleport", true, true)
    --     exports["soul-main"]:SetTempPermission(source, "Client", "BypassSpectate", true, true)
    --     exports["soul-main"]:SetTempPermission(source, "Client", "BypassAnimation", true, true)
    --     exports["soul-main"]:SetTempPermission(source, "Client", "BypassPedChange", true, true)
    --     exports["soul-main"]:SetTempPermission(source, "Client", "BypassTaskControl", true, true)
    -- end
    
    if char then
        if not userlogin[user_id] then
            userlogin[user_id] = true
            fclient._spawnPlayer(source,false)
        else
            fclient._spawnPlayer(source,true)
        end
        fclient.setPlayerChar(source, char, true)
        TriggerClientEvent("nation_barbershop:init", source, char)
        setPlayerTattoos(source, user_id)
        fclient._setClothing(source, getUserClothes(user_id))
    else
        userlogin[user_id] = true
        local data = vRP.getUData(user_id, "Barbershop")
        if data then 
            local gender = getGender(user_id)
            fclient._spawnPlayer(source,false)
            fclient._setOldChar(source, data, getUserClothes(user_id), gender, user_id)
        else
            fclient._startCreator(source)
        end
    end
end

function setPlayerTattoos(source, user_id)
    TriggerClientEvent("forcereloadtattos", source)
end

function func.setPlayerTattoos(id)
    local source = source
    local user_id = id or vRP.Passport(source)
    if user_id then
        setPlayerTattoos(source, user_id)
    end
end

function getUserLastPosition(source, user_id)
    local coords = {402.76,-996.28,-99.00}
    local datatable = vRP.getUserDataTable(user_id)
    if datatable and datatable.Pos then
        local p = datatable.Pos
        coords = { p.x, p.y, p.z }
    else
        local data = vRP.getUData(user_id, "Datatable")
        if data and data.Pos then
            local p = data.Pos
            coords = { p.x, p.y, p.z }
        end
    end
    fclient._setPlayerLastCoords(source, coords)
    return coords
end


function func.getUserLastPosition()
    local source = source
    local user_id = vRP.getUserId(source)
    getUserLastPosition(source, user_id)
end


function format(n)
	local left,num,right = string.match(n,"^([^%d]*%d)(%d*)(.-)$")
	return left..(num:reverse():gsub("(%d%d%d)","%1."):reverse())..right
end


function func.changeSession(session)
    local source = source
    SetPlayerRoutingBucket(source, session)
end

function func.updateLogin()
    local source = source
    local user_id = vRP.getUserId(source)
    if user_id then
        userlogin[user_id] = true
        local char = getUserChar(user_id, source)
        if char then 
            TriggerClientEvent("nation_barbershop:init", source, char)
            setPlayerTattoos(source, user_id)
        end
    end
end



function func.getCharsInfo()
    local source = source
    local steam = getPlayerSteam(source)
    local data = vRP.Query("nation_creator/get_characters",{ steam = steam })
    local info = { chars = {} }
    for k,v in ipairs(data) do
        local char = getUserChar(v.id, source) or {}
        local clothes = getUserClothes(v.id)
        local gender = "masculino"
        if char.gender and char.gender == "female" then
            gender = "feminino"
        elseif char.gender ~= "male" then
            gender = "outros"
        end
        local data = vRP.Query("nation_creator/get_bank",{ user_id = v.id })
        local bank = 0
        if data and data[1] then
            bank = data[1].bank
        end
        info.chars[k] = {
            name = v.name.." "..v.name2, age = v.age.." anos", bank = "$ "..format(bank), clothes = clothes,
            registration = Sanguine(v.blood), phone = v.phone, user_id = v.id, id = "#"..v.id, gender = gender, char = char
        }
    end
    info.maxChars = getUserMaxChars(source) 
    return info
end

function getUserMaxChars(source)
    local steam = getPlayerSteam(source)
    local Account = vRP.Account(steam)
	local amountCharacters = parseInt(Account["chars"])
    if Account and Account["premium"] and tonumber(Account["premium"]) > os.time() then
        amountCharacters = amountCharacters + 2
    end
    return amountCharacters 
end

function getUserClothes(user_id)
    local data = vRP.getUData(user_id,"Clothings")
    if data and not isEmpty(data) then
        return data
    end
    return {}
end

function getUserTattoos(user_id)
    local data = vRP.getUData(user_id,"Tatuagens")
    if data and not isEmpty(data) then
       local custom = data
       return custom or {}
    end
    data = vRP.getUData(user_id,"Tattoos")
    if data and not isEmpty(data) then
       local custom = data  
       return custom or {}
    end
    return {}
end

function isEmpty(t)
    if type(t) == "string" and t ~= "" then
        return false
    end
    for k,v in pairs(t) do
        if v then
            return false
        end
    end
    return true
end

function getGender(user_id)
    local datatable = vRP.getUserDataTable(user_id) or vRP.getUData(user_id, "Datatable") or {}
    if type(datatable) == "table" then
        local model = datatable.Skin or datatable.customization
        if model then
            if type(model) == "table" then
                model = model.modelhash or model.model
            end
            if model == GetHashKey("mp_m_freemode_01") or model == "mp_m_freemode_01" then
                return "male"
            elseif model == GetHashKey("mp_f_freemode_01") or model == "mp_f_freemode_01" then
                return "female"
            else
                return model
            end
        end
    end
end

function func.getOverlay()
    local source = source
    local user_id = vRP.getUserId(source)
    if user_id then
        local char = getUserChar(user_id, source, true)
        if char and char.overlay then
            return char.overlay
        end
    end
    return 0
end

function SendWebhookMessage(webhook,message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, "POST", json.encode({content = message}), { ["Content-Type"] = "application/json" })
	end
end


function func.playChar(info)
    local source = source
    local steam = getPlayerSteam(source)
    local data = vRP.Query("nation_creator/get_character",{ steam = steam, user_id = info.user_id })
    if #data > 0 then
        -- TriggerEvent("baseModule:idLoaded",source,info.user_id,nil)
        vRP._CharacterChosen(source,info.user_id,nil)
        -- local user_id = vRP.Passport(source)
        -- local ip = GetPlayerEP(source) or "0.0.0.0"
        playerSpawn(info.user_id, source, true)
    end
end


function func.tryDeleteChar(info)
    local source = source
    local steam = getPlayerSteam(source)
    local data = vRP.Query("nation_creator/get_character",{ steam = steam, user_id = info.user_id })
    --[[if #data > 0 then
        vRP.Query("nation_creator/remove_characters",{ id = info.user_id })
        return true, ""
    end]]
    return false, "Não permitido"
end

function func.tryCreateChar()
    local source = source
    local steam = getPlayerSteam(source)
    local data = vRP.Query("nation_creator/get_characters",{ steam = steam })
    if #data < getUserMaxChars(source)  then -- limite de personagens
        vRP.Query("nation_creator/create_characters",{ steam = steam, name = "Individuo", name2 = "Indigente", phone = vRP.GeneratePhone(), blood = math.random(4)})
        local myChars = vRP.Query("nation_creator/get_characters",{ steam = steam })
        local user_id = myChars[#myChars].id

        vRP._CharacterChosen(source,user_id,"mp_m_freemode_01")
        return true
    end
end


function getPlayerSteam(source)
    return vRP.Identities(source)
end 

RegisterCommand("resetchar",function(source, args)
    local Passport = vRP.Passport(source)
    if vRP.HasPermission(Passport,"Admin",2) or vRP.HasPermission(Passport,"Clothes") then
        if args[1] then 
            local id = tonumber(args[1])
            if id then
                local src = vRP.Source(id)
                if src and vRP.Request(source, "Deseja resetar o id "..id.." ?","Sim","Não") then
                    local adminCoords = GetEntityCoords(GetPlayerPed(source))
                    local targetCoords = GetEntityCoords(GetPlayerPed(src))
                    local adminCoordText = string.format("%.2f, %.2f, %.2f", adminCoords.x, adminCoords.y, adminCoords.z)
                    local targetCoordText = string.format("%.2f, %.2f, %.2f", targetCoords.x, targetCoords.y, targetCoords.z)

                    exports["vrp"]:Embed("resetchar",
                        "**Admin:** " .. Passport ..
                        "\n**Comando:** resetchar" ..
                        "\n**Passaporte resetado:** " .. id ..
                        "\n**CDS Admin:** " .. adminCoordText ..
                        "\n**CDS Resetado:** " .. targetCoordText ..
                        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                    0xa3c846)
                    
                    fclient._startCreator(src)
                end
            end
        elseif vRP.Request(source, "Deseja resetar seu personagem ?","Sim","Não") then
            local adminCoords = GetEntityCoords(GetPlayerPed(source))
            local adminCoordText = string.format("%.2f, %.2f, %.2f", adminCoords.x, adminCoords.y, adminCoords.z)

            exports["vrp"]:Embed("resetchar",
                "**Admin:** " .. Passport ..
                "\n**Comando:** resetchar" ..
                "\n**Ação:** Resetou o próprio personagem" ..
                "\n**CDS Admin:** " .. adminCoordText ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0xa3c846)
            
            fclient._startCreator(source)
        end
    end
end)

RegisterCommand("spawn",function(source)
    local Passport = vRP.Passport(source)
    if Passport and vRP.HasPermission(Passport,"Admin",2) or vRP.HasPermission(Passport,"Eventos") then
        if multiCharacter then
            if vRP.Passport(source) then
                TriggerClientEvent("Notify",source,"importante","Você foi enviado para a troca de personagem.",5000)
                local Ped = GetPlayerPed(source)
                local Health = GetEntityHealth(Ped)
                local Armour = GetPedArmour(Ped)
                local Coords = GetEntityCoords(Ped)
                vRP.Disconnect(source,Health,Armour,Coords,"Trocando de personagem!")
            end
            Wait(1000)
            TriggerClientEvent("spawn:setupChars", source)
        else
            local userId = vRP.getUserId(source)
            if userId then
                playerSpawn(userId, source, true)
            end
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- REesetandoplayer
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("nation:resetplayer")
AddEventHandler("nation:resetplayer",function(source,user_id)
    if source ~= nil then
        fclient._startCreator(source)
    end
end)
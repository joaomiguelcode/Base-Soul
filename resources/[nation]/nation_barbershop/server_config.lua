local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
fclient = Tunnel.getInterface("nation_barbershop")
func = {}
Tunnel.bindInterface("nation_barbershop", func)


function func.checkPermission(permission, src)
    local source = src or source
    local user_id = vRP.getUserId(source)
    if type(permission) == "table" then
        for i, perm in pairs(permission) do
            if vRP.HasPermission(user_id, perm) or vRP.CheckGroup(Passport,permission) then
                return true
            end
        end
        return false
    end
    return vRP.HasPermission(user_id, permission)
end


function func.saveChar(char)
    local source = source
    local user_id = vRP.getUserId(source)
    if char.gender == "" then 
        char.gender = GetEntityModel(GetPlayerPed(source))
    end
    vRP._setUData(user_id, "nation_char", json.encode(char,{indent=false}))
    return true
end


function func.tryPay(value)
    local source = source
    local Passport = vRP.Passport(source)
    if value >= 0 then
        if vRP.PaymentFull(Passport, value) or vRP.PaymentBank(Passport, value) or value == 0 then
            return true
        end
    end
    return false
end



local chairsUsers = {}
function func.checkChair(barberId, chairIndex, perm)
    local source = source
    local model = GetEntityModel(GetPlayerPed(source))
    local canEnter = model == GetHashKey("mp_m_freemode_01") or model == GetHashKey("mp_f_freemode_01")
    if (perm and not func.hasPermission(perm, source)) or not canEnter then return end
    for src, v in pairs(chairsUsers) do
        if v.barberId == barberId and v.chairIndex == chairIndex then
            return false
        end
    end
    chairsUsers[source] = { barberId = barberId, chairIndex = chairIndex  }
    return true
end

function func.leaveChar(_source)
    local source = _source or source
    if chairsUsers[source] then
        chairsUsers[source] = nil
    end
end


AddEventHandler("playerDropped", function()
    func.leaveChar(source)
end)


function func.getOverlay()
    local source = source
    local user_id = vRP.getUserId(source)
    if user_id then
        local data = vRP.getUData(user_id, "nation_char")
        if data and data ~= "" then
            local char = data
            if char and char.overlay then
                return char.overlay
            end
        end
    end
    return 0
end

function getUserClothes(user_id)
    local data = vRP.getUData(user_id, "Clothings")
    if data and data ~= "" then
        local clothes = data
        if clothes then
            return clothes
        end
    end
    local datatable = vRP.getUserDataTable(user_id) or {}
    return datatable.customization or {}
end


function setPlayerTattoos(source, user_id)
    local data = vRP.getUData(user_id,"Tatuagens")
    if data and data ~= "" then 
        tattoos = data
        TriggerClientEvent("tattoos:setTattoos", source, tattoos)
        TriggerClientEvent("tattoos:Apply", source, tattoos)
    end
    TriggerClientEvent("reloadtattos", source)
end

function func.setPlayerTattoos()
    local source = source
    local user_id = vRP.getUserId(source)
    if user_id then
        setPlayerTattoos(source, user_id)
    end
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


-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNÇÃO DESBUGAR (MELHORADA)
-----------------------------------------------------------------------------------------------------------------------------------------
function desbugar(source, targetSource)
    -- Se targetSource não for especificado, usa o próprio source
    local target = targetSource or source
    
    local Ped = GetPlayerPed(target)
    local user_id = vRP.getUserId(target)
    
    if not user_id then
        if source ~= target then
            TriggerClientEvent("Notify", source, "error", "Jogador não encontrado.", 5000)
        end
        return false
    end
    
    local data = vRP.getUData(user_id, "nation_char")
    if data and data ~= "" then
        local char = data
        char.gender = getGender(user_id) or char.gender
        fclient._setPlayerChar(target, char, false, true)
        TriggerClientEvent("nation_barbershop:init", target, char)
        setPlayerTattoos(target, user_id)
        SetPedConfigFlag(Ped, 250, false) -- VEHICLE DAMAGE
        fclient._setClothing(target, getUserClothes(user_id))
        
        -- Notificações
        if source == target then
            TriggerClientEvent("Notify", source, "sucesso", "Personagem recarregado com sucesso!", 5000)
        else
            local targetIdentity = vRP.Identity(user_id)
            local sourcePassport = vRP.Passport(source)
            
            TriggerClientEvent("Notify", source, "sucesso", "Personagem de <b>"..targetIdentity.name.." "..targetIdentity.name2.."</b> recarregado!", 5000)
            TriggerClientEvent("Notify", target, "sucesso", "Seu personagem foi recarregado por um administrador.", 5000)
            
            -- Log (opcional)
            print("^3[ADMIN]^0 "..sourcePassport.." desbugou o personagem de "..user_id)
        end
        
        return true
    else
        if source ~= target then
            TriggerClientEvent("Notify", source, "error", "Dados do personagem não encontrados.", 5000)
        end
        return false
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- EVENTO (MANTIDO PARA COMPATIBILIDADE)
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("barbershop:Debug")
AddEventHandler("barbershop:Debug", function()
    local source = source
    desbugar(source)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- COMANDO BVIDA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("bvida", function(source, args, rawCommand)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        if not args[1] then
            local Ped = GetPlayerPed(source)
            local Coords = GetEntityCoords(Ped)
            
            desbugar(source)
            
            exports["vrp"]:Embed("bvida",
                "**Player:** " .. Passport ..
                "\n**Local:** " .. mathLength(Coords["x"]) .. ", " .. mathLength(Coords["y"]) .. ", " .. mathLength(Coords["z"]) ..
                "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
            0x2ecc71)
        else
            if vRP.HasPermission(Passport, "Admin") then
                local targetId = parseInt(args[1])
                local targetSource = vRP.Source(targetId)
                
                if targetSource then
                    local PedStaff = GetPlayerPed(source)
                    local CoordsStaff = GetEntityCoords(PedStaff)
                    
                    local PedTarget = GetPlayerPed(targetSource)
                    local CoordsTarget = GetEntityCoords(PedTarget)
                    
                    desbugar(source, targetSource)
                    
                    exports["vrp"]:Embed("bvidastaff",
                        "**Staff:** " .. Passport ..
                        "\n**Player:** " .. targetId ..
                        "\n**Local (Staff):** " .. mathLength(CoordsStaff["x"]) .. ", " .. mathLength(CoordsStaff["y"]) .. ", " .. mathLength(CoordsStaff["z"]) ..
                        "\n**Local (Player):** " .. mathLength(CoordsTarget["x"]) .. ", " .. mathLength(CoordsTarget["y"]) .. ", " .. mathLength(CoordsTarget["z"]) ..
                        "\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
                    0x2ecc71)
                else
                    TriggerClientEvent("Notify", source, "error", "Jogador <b>"..targetId.."</b> não encontrado ou offline.", 5000)
                end
            end
        end
    end
end)

function playerSpawn(user_id, source, first_spawn)
    Wait(1000)
    local data = vRP.getUData(user_id, "nation_char")
    if data and data ~= "" then
        local char = json.decode(data)
        TriggerClientEvent("nation_barbershop:init", source, char)
        setPlayerTattoos(source, user_id)
    end
end
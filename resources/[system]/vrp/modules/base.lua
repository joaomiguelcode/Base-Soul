-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Sources = {}
Characters = {}
local Players = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- QUERIES
-----------------------------------------------------------------------------------------------------------------------------------------
local Prepares = {}
local SavedDataJson = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- PREPARE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Prepare(Name,Query)
    Prepares[Name] = Query
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- QUERY
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Query(Name,Params)
    return exports["oxmysql"]:query_async(Prepares[Name],Params)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SENDWEBHOOK
-----------------------------------------------------------------------------------------------------------------------------------------
function SendWebhookMessage(webhook,message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({content = message}), { ['Content-Type'] = 'application/json' })
	end
end

local join = "https://discord.com/api/webhooks/1463993793584828623/1le6CZz0gNljteyldRKwGbNndS31Jrzdm0E9Yqli92mpWZb9DQ9v9Sb6rzVAEP5j8g1p"
local exit = "https://ptb.discord.com/api/webhooks/1441402621469655050/_qrzi-6bYXYaokNHflT7e30zzQPcRbspW-6sY7bHnU2XXyYMTXb_adhMiWz-ZY4RCkJL"
local exitKill = "https://ptb.discord.com/api/webhooks/1451332292734881973/WQlm5Gh5fsrF4amtEFKH8Llf8vpZ1bgCG36ADcFYbQjV84oVtUQp0ax4cWSFZEg5oM6Q"


-----------------------------------------------------------------------------------------------------------------------------------------
-- CERBERUS BAN SYSTEM
-----------------------------------------------------------------------------------------------------------------------------------------
local CacheBanned = {}
local IndexToken = {}
local IndexIdent = {}
local SourcesLicense = {}

---@class GetSourceData
---@field steam string?
---@field source number?

---@param args GetSourceData
---@return number|false
function vRP.GetSource(args)
    if args.source then
        return args.source
    end
    if args.steam and SourcesLicense[args.steam] then
        return SourcesLicense[args.steam]
    end
    return false
end

-- Logs do subsistema de ban: ^6 (roxo) para destacar do txAdmin e de outros resources
local BAN_LOG = "^6"
local BAN_LOG_RULE = "══════════════════════════════════════════════════════════════"

-- Buffer: um único print por bloco (o console só prefixa [script:vrp] uma vez por mensagem)
local banLogBuf = nil

local function banEmit(line)
    if banLogBuf then
        table.insert(banLogBuf, line)
    else
        print(line)
    end
end

local function banLogBegin()
    banLogBuf = {}
end

local function banLogCommit()
    if banLogBuf and #banLogBuf > 0 then
        print(table.concat(banLogBuf, "\n"))
    end
    banLogBuf = nil
end

local function BanLogHeader(title)
    banEmit(BAN_LOG .. BAN_LOG_RULE .. "^0")
    banEmit(BAN_LOG .. "  " .. tostring(title) .. "^0")
    banEmit(BAN_LOG .. BAN_LOG_RULE .. "^0")
end

local function BanLogFooter()
    banEmit(BAN_LOG .. BAN_LOG_RULE .. "^0")
    banLogCommit()
end

--- Passo concluído ([+] ASCII evita "V" no console; número + rótulo + detalhe)
local function banStep(n, label, detail)
    local body = BAN_LOG .. label
    if detail and detail ~= "" then
        body = body .. " — " .. detail
    end
    banEmit("^2  [+]^0 ^4" .. tostring(n) .. ".^0 " .. body .. "^0")
end

local function banStepWarn(n, label, detail)
    local body = BAN_LOG .. label
    if detail and detail ~= "" then
        body = body .. " — " .. detail
    end
    banEmit("^3  [!]^0 ^4" .. tostring(n) .. ".^0 " .. body .. "^0")
end

local function banNote(msg)
    banEmit("  " .. BAN_LOG .. msg .. "^0")
end

local function banWarnLine(msg)
    banEmit("^3  [!]  " .. msg .. "^0")
end

local function banErrLine(msg)
    banEmit("^1  [-]  " .. msg .. "^0")
end

local function banLogBanneds()
    banEmit("^2  [+]^0 " .. BAN_LOG .. "Cache de bans carregada^0")
end

function vRP.LoadCacheBanned()
    local tempCache = {}
    local tempIndexToken = {}
    local tempIndexIdent = {}

    local data = exports["oxmysql"]:query_async("SELECT * FROM cerberus_bans")
    Wait(2000)
    for _, v in pairs(data) do
        local decoded = json.decode(v.identys or "{}")
        tempCache[v.license] = {
            id = v.id,
            time = v.time,
            reason = v.reason,
            identys = decoded
        }

        for _, token in pairs(decoded.tokens or {}) do
            tempIndexToken[token] = v.license
        end

        for _, ident in pairs(decoded.identis or {}) do
            if not string.find(ident, "ip") then
                tempIndexIdent[ident] = v.license
            end
        end
    end
    
    CacheBanned = tempCache
    IndexToken = tempIndexToken
    IndexIdent = tempIndexIdent

    tempCache = nil
    tempIndexToken = nil
    tempIndexIdent = nil
    banLogBanneds()
end

---@param seconds number
---@return string
local function FormatBanTime(seconds)
    if not seconds or seconds <= 0 then
        return "Permanente"
    end
    
    local days = math.floor(seconds / 86400)
    seconds = seconds - (days * 86400)
    local hours = math.floor(seconds / 3600)
    seconds = seconds - (hours * 3600)
    local minutes = math.floor(seconds / 60)
    seconds = seconds - (minutes * 60)
    
    local timeStr = ""
    if days > 0 then
        timeStr = timeStr .. days .. (days == 1 and " Dia" or " Dias")
        if hours > 0 or minutes > 0 then
            timeStr = timeStr .. ", "
        end
    end
    if hours > 0 then
        timeStr = timeStr .. hours .. (hours == 1 and " Hora" or " Horas")
        if minutes > 0 then
            timeStr = timeStr .. " e "
        end
    end
    if minutes > 0 then
        timeStr = timeStr .. minutes .. (minutes == 1 and " Minuto" or " Minutos")
    end
    
    if timeStr == "" then
        timeStr = seconds .. (seconds == 1 and " Segundo" or " Segundos")
    end
    
    return timeStr
end

Citizen.CreateThread(vRP.LoadCacheBanned)

local function DeleteCacheBanned(license)
    local ban = CacheBanned[license]
    if not ban then return end

    exports.oxmysql:executeSync("DELETE FROM cerberus_bans WHERE license = ?", { license })

    for _, token in pairs(ban.identys.tokens or {}) do
        IndexToken[token] = nil
    end
    for _, ident in pairs(ban.identys.identis or {}) do
        IndexIdent[ident] = nil
    end

    CacheBanned[license] = nil
end

local function UpdateCacheBanned(license)
    Wait(2000)
    local data = exports["oxmysql"]:query_async("SELECT * FROM cerberus_bans WHERE license = ?", { license })
    if data[1] then
        banStep(5, "Cache em memória", "sincronizada")
        local decoded = json.decode(data[1].identys or "{}")

        CacheBanned[license] = { id = data[1].id, time = data[1].time, reason = data[1].reason, identys = decoded }

        for _,token in pairs(decoded.tokens or {}) do
            IndexToken[token] = license
        end
        for _,ident in pairs(decoded.identis or {}) do
            if not string.find(ident,"ip") then
                IndexIdent[ident] = license
            end
        end
    end
end

local function InsertCacheBanned(license,time,reason,identys)
    local ban = CacheBanned[license]
    if ban then
        banStepWarn(4, "Licença já constava banida", "atualizando registro")
        CacheBanned[license] = { id = ban.id, time = time, reason = reason, identys = identys }
        exports["oxmysql"]:executeSync("UPDATE cerberus_bans SET reason = ?, time = ?, identys = ? WHERE license = ?", { reason, time, json.encode(identys), license })
        
        for _,token in pairs(identys.tokens or {}) do
            IndexToken[token] = license
        end
        
        for _,ident in pairs(identys.identis or {}) do
            if not string.find(ident,"ip") then
                IndexIdent[ident] = license
            end
        end
        banStep(5, "Cache em memória", "índices atualizados")
    else
        banStep(4, "Banco de dados", tostring(license) .. " · " .. tostring(reason))
        exports["oxmysql"]:executeSync("INSERT INTO cerberus_bans(license,reason,time,identys) VALUES(?,?,?,?)", { license, reason, time, json.encode(identys) })
        UpdateCacheBanned(license)
    end
end

---@param license string
---@param temp string?
---@param reason string?
---@param source number|nil?
---@return boolean
local function PlayerDisconnect(license, temp, reason, source)
    local source = vRP.GetSource({ steam = license, source = source })
    if source then
        banNote("Kick → source "..tostring(source))
        CreateThread(function()
            local text = 'Você foi banido da cidade! MOTIVO: '..tostring(reason)..' TEMPO: '..tostring(temp)
            local tries = 10
            DropPlayer(tostring(source),text)
            Wait(5000)
            if GetPlayerPed(source) ~= 0 then
                banWarnLine("Cliente ainda online, reforçando kick...")
                while GetPlayerPed(source) ~= 0 do
                    tries = tries - 1
                    if tries <= 0 then
                        banErrLine("Kick falhou — cerberus:securityMode")
                        TriggerClientEvent("cerberus:securityMode",source)
                        break
                    end
                    DropPlayer(tostring(source),text)
                    banWarnLine("Nova tentativa de kick ("..tostring(10 - tries).."/10)")
                    Wait(500)
                end
            else
                print("^2  [+]^0 " .. BAN_LOG .. "Sessão encerrada (kick)^0")
            end
        end)
    else
        banNote("Nenhuma sessão ativa (kick ignorado)")
    end
end

---@param license string
---@param source number?
---@return boolean, number?, string?, string?
function vRP.Banned(license, source)
    local now = os.time()
    local ban = CacheBanned[license] or nil
    if ban then
        if ban.time ~= -1 and ban.time <= now then
            DeleteCacheBanned(license)

            -- Remover banimento na API
            SetBanApi(license, false, ban.reason)

            exports["webhook"]:Send("unban","Player Desbanido",{
                {name = "**Tipo:**", value = "```Banimento Expirado```"},
                {name = "**Identificador:**", value = "```"..license.."```"},
                {name = "**Motivo:**", value = "```"..ban.reason.."```"},
                {name = "**Ban ID:**", value = "```"..ban.id.."```"}
            })
            banLogBegin()
            BanLogHeader("Ban expirado · removido da cache")
            banNote(tostring(license))
            BanLogFooter()
            return false
        end
        return true, ban.id, ban.reason, FormatBanTime(ban.time - now)
    end

    local identys = vRP.GetIdentys(license, source)
    if not identys then return false end

    -- verifica tokens
    for _, token in pairs(identys.tokens or {}) do
        local lic = IndexToken[token]
        if lic and CacheBanned[lic] then
            exports["webhook"]:Send("banBarrado","Player Barrado",{
                {name = "**Ban ID:**", value = "```"..CacheBanned[lic].id.."```"},
                {name = "**Motivo:**", value = "```"..CacheBanned[lic].reason.."```"},
                {name = "**Identificador:**", value = "```"..lic.."```"}
            })
            return true, CacheBanned[lic].id, CacheBanned[lic].reason, FormatBanTime(CacheBanned[lic].time - now)
        end
    end

    -- verifica identidades (exceto IP)
    for _, ident in pairs(identys.identis or {}) do
        if not string.find(ident, "ip") then
            local lic = IndexIdent[ident]
            if lic and CacheBanned[lic] then
                exports["webhook"]:Send("banBarrado","Player Barrado",{
                    {name = "**Ban ID:**", value = "```"..CacheBanned[lic].id.."```"},
                    {name = "**Motivo:**", value = "```"..CacheBanned[lic].reason.."```"},
                    {name = "**Identificador:**", value = "```"..ident.."```"}
                })
                return true, CacheBanned[lic].id, CacheBanned[lic].reason, FormatBanTime(CacheBanned[lic].time - now)
            end
        end
    end

    return false, false
end

---@param license string
---@param banned boolean|number
---@param reason string|nil
---@param time number|nil
---@param source number?
---@return boolean, number?, string?, string?
function vRP.BanTokens(license, banned, reason, time, source)
    local isBanned, idBan, reasonBan, timeBan = vRP.Banned(license, source)

    if banned == 1 or banned == true then
       
        if isBanned then
            banLogBegin()
            BanLogHeader("Banimento")
            banWarnLine("Jogador já está banido")
            BanLogFooter()
            return isBanned, idBan, reasonBan, timeBan
        end

        banLogBegin()
        BanLogHeader("Banimento")
        banNote(tostring(license).." · "..tostring(reason).." · tempo "..tostring(time))
        
        local identys = vRP.GetIdentys(license,source)
        if identys then
            banStep(1, "Identidades coletadas", nil)
            local tempo = -1
            if time ~= nil and time > 0 then 
                tempo = os.time() + 86400 * parseInt(time)
                banStep(2, "Prazo do ban", os.date("%d/%m/%Y %H:%M", tempo) .. " (unix "..tostring(tempo)..")")
            else
                banStep(2, "Prazo do ban", "permanente")
            end

            if not reason then 
                reason = 'Não informado'
                banStepWarn(3, "Motivo", "padrão (não informado)")
            else
                banStep(3, "Motivo", reason)
            end

            InsertCacheBanned(license,tempo,reason,identys)

            -- Setar banimento na API
            SetBanApi(license, true, reason, time)
            
            local isBanned, id, reason, remainingTime = vRP.Banned(license, source)
            
            if isBanned then
                banStep(6, "Ban ativo", "BanID "..tostring(id).." · restante: "..tostring(remainingTime))
            else
                banWarnLine("Estado inconsistente após gravar (não banido na verificação)")
            end

            PlayerDisconnect(license, remainingTime, reason, source)

            BanLogFooter()
            
            return isBanned, id, reason, remainingTime
        else
            banErrLine("Falha ao obter identidades do jogador")
            BanLogFooter()
            return false
        end
    elseif banned == 0 or not banned then
        banLogBegin()
        BanLogHeader("Desbanimento")
        banNote(tostring(license))
        
        if isBanned then
            banStep(1, "Removendo registro", "BanID "..tostring(idBan).." · "..tostring(reasonBan))
            DeleteCacheBanned(license)

            -- Remover banimento na API
            SetBanApi(license, false, reasonBan)

            banStep(2, "Desbanido", "cache e banco limpos")
            BanLogFooter()
            return true
        else
            banNote("Nada a remover (não estava banido)")
            BanLogFooter()
            return false
        end
    end
    
    banLogBegin()
    banWarnLine("Nenhuma ação · "..tostring(license))
    BanLogFooter()
    return false
end

function SetBanApi(license, status, reason, time)
    if GetResourceState("rnld_api") == "started" then
        local data = {}
        data.steam = license
        if reason then
            data.reason = reason
        end
        if time and time > 0 then
            data.hours = time * 24
        end
        if not status then
            data.action = "unban"
        end
        exports['rnld_api']:toggleBan(data,
            function(result, status, resp)
                print('Callback foi chamado!')
                print(json.encode(result))
                print(json.encode(status))
                print(json.encode(resp))
            end)
    end
end

---@param id number
---@return string|nil
function vRP.GetLicenseBanID(id)
    local CowBanned = exports["oxmysql"]:query_async("SELECT license FROM cerberus_bans WHERE id = ?", { id })
    if CowBanned[1] then
        return CowBanned[1].license or nil
    end
    return nil
end

---@param license string
---@param source number?
---@return table|false
function vRP.GetIdentys(license, source)
    local identys = { ['tokens'] = {}, ['identis'] = {} }
    local Player = vRP.GetSource({ steam = license, source = source })
	if Player then
        for i = 0, GetNumPlayerTokens(Player) - 1 do
            identys['tokens'][i] = GetPlayerToken(Player, i)
        end

        for i = 0, GetNumPlayerIdentifiers(Player) - 1 do
            identys['identis'][i] = GetPlayerIdentifier(Player, i)
        end

        if identys['tokens'] or identys['identis'] then
            if type(identys) == "table" then
                if next(identys['tokens']) or next(identys['identis']) then
                    return identys
                else
                    local data = exports["oxmysql"]:query_async("SELECT identys FROM cerberus_identys WHERE license = ?", { license })
                    if data[1] and data[1].identys then
                        identys = json.decode(data[1].identys)
                        return identys
                    end 
                end
            end
        else
            local data = exports["oxmysql"]:query_async("SELECT identys FROM cerberus_identys WHERE license = ?", { license })
            if data[1] and data[1].identys then
                identys = json.decode(data[1].identys)
                return identys
            end
        end
    else
        local data = exports["oxmysql"]:query_async("SELECT identys FROM cerberus_identys WHERE license = ?", { license })
	    if data[1] and data[1].identys then
            identys = json.decode(data[1].identys)
			return identys
		end
	end
	return false
end

---@param license string
---@param source number
---@return boolean
function vRP.SetIdentys(license, source)
    local Player = vRP.GetSource({ steam = license, source = source })
    if Player then
        local identys = { ['tokens'] = {}, ['identis'] = {} }

        local data = exports["oxmysql"]:query_async("SELECT license FROM cerberus_identys WHERE license = ?", { license })
        if data[1] == nil then
            for i = 0, GetNumPlayerTokens(Player) - 1 do
                identys['tokens'][i] = GetPlayerToken(Player, i)
            end

            for i = 0, GetNumPlayerIdentifiers(Player) - 1 do
                identys['identis'][i] = GetPlayerIdentifier(Player, i)
            end

            exports["oxmysql"]:execute("INSERT INTO cerberus_identys(license,identys) VALUES(?,?)", { license, json.encode(identys) })
            return true
        end
    end
    return false
end

---@param source number
---@param identity string
---@return string|false
function vRP.GetIdentity(source,identity)
    local identifiers = GetPlayerIdentifiers(source)
    for k,v in ipairs(identifiers) do
        if string.find(v,identity) then
            if identity == "discord" then
                return v:sub(9)
            else
                return v
            end
        end
    end
    return false
end
----------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------------------------------------

-----------------------------------------------------------------------------------------------------------------------------------------
-- EXTRACTIDENTIFIERS
-----------------------------------------------------------------------------------------------------------------------------------------
function ExtractIdentifiers(src)
    local identifiers = {
        steam = "N/E",
        ip = "N/E",
        discord = "N/E",
        license = "N/E",
        xbl = "N/E",
        live = "N/E"
    }

    for i = 0, GetNumPlayerIdentifiers(src) - 1 do
        local id = GetPlayerIdentifier(src, i)

        if string.find(id, "steam") then
            identifiers.steam = id
        elseif string.find(id, "ip") then
            identifiers.ip = id
        elseif string.find(id, "discord") then
            identifiers.discord = id
        elseif string.find(id, "license") then
            identifiers.license = id
        elseif string.find(id, "xbl") then
            identifiers.xbl = id
        elseif string.find(id, "live") then
            identifiers.live = id
        end
    end

    return identifiers
end

local Vips = { 
    "Advanced",
    "Esmeralda",
	"Rubi",
    "Diamante",
    "Crianca",
    "Solzinho",
    "Police32",
    "Police16",
    "Soul" ,
    "Diamante",
    "Esmeralda",
    "Police"
}

function GetPlayerVip(Passport)
    for _, vipName in ipairs(Vips) do
        local srv = vRP.GetSrvData("Permissions:"..vipName)
        if srv and srv[tostring(Passport)] then
            return vipName
        end
    end

    return "None"
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- IDENTITIES
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Identities(source)
    local Result = false
    
    local Identifiers = GetPlayerIdentifiers(source)
    for _,v in pairs(Identifiers) do
        if string.find(v,BaseMode) then
            local SplitName = splitString(v,":")
            Result = SplitName[2]
            break
        end
    end

    return Result
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ARCHIVE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Archive(Archive,Text)
    Archive = io.open(Archive,"a")
    if Archive then
        Archive.write(Archive,Text.."\n")
    end
    
    Archive.close(Archive)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ACCOUNT
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Account(License)
    local Consult = vRP.Query("accounts/Account",{ license = License })
    return Consult[1] or false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- USERDATA
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.UserData(Passport,Key)
    local Consult = vRP.Query("playerdata/GetData",{ Passport = Passport, dkey = Key })
    if Consult[1] then
        return json.decode(Consult[1]["dvalue"])
    else
        return {}
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- INSIDEPROPERTYS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.InsidePropertys(Passport,Coords)
    local Datatable = vRP.Datatable(Passport)
    if Datatable then
        Datatable["Pos"] = { x = mathLength(Coords["x"]), y = mathLength(Coords["y"]), z = mathLength(Coords["z"]) }
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVENTORY
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Inventory(Passport)
    local Datatable = vRP.Datatable(Passport)
    if Datatable then
        if not Datatable["Inventory"] then
            Datatable["Inventory"] = {}
        end
        
        return Datatable["Inventory"]
    end
    
    return {}
end
vRP.getInventory = vRP.Inventory
-----------------------------------------------------------------------------------------------------------------------------------------
-- SAVETEMPORARY
-------------------------------------- ---------------------------------------------------------------------------------------------------
function vRP.SaveTemporary(Passport,source,Route)
    local source = source
    local Datatable = vRP.Datatable(Passport)
    local Ped = GetPlayerPed(source)

    if not Prepares[Passport] and Datatable then
        Prepares[Passport] = {}
        Prepares[Passport]["Inventory"] = Datatable["Inventory"]
        Prepares[Passport]["Health"] = GetEntityHealth(Ped)
        Prepares[Passport]["Armour"] = GetPedArmour(Ped)
        Prepares[Passport]["Hunger"] = Datatable["Hunger"]
        Prepares[Passport]["Thirst"] = Datatable["Thirst"]
        Prepares[Passport]["route"] = Route
    
        vRPC._setArmour(source,100)
        vRPC._SetHealth(source,200)
        vRP.UpgradeHunger(Passport,100)
        vRP.UpgradeThirst(Passport,100)
        
        TriggerEvent("inventory:saveTemporary", Passport)
        
        Datatable["Inventory"] = {}
        
        if Route then 
            TriggerEvent("vRP:BucketServer",source,"Enter",Route)

            for Number,v in pairs(ArenaItens) do
                vRP.GenerateItem(Passport,Number,v,false)
            end
        end 
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- APPLYTEMPORARY
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.ApplyTemporary(Passport,source)
    local source = source
    local Datatable = vRP.Datatable(Passport)
    local Ped = GetPlayerPed(source)

    if Prepares[Passport] and Datatable then
        Datatable["Inventory"] = {}
        Datatable["Inventory"] = Prepares[Passport]["Inventory"]
        Datatable["Hunger"] = Prepares[Passport]["Hunger"]
        Datatable["Thirst"] = Prepares[Passport]["Thirst"]
        
        TriggerClientEvent("hud:Thirst",source,Datatable["Thirst"])
        TriggerClientEvent("hud:Hunger",source,Datatable["Hunger"])

        vRPC._setArmour(source,Prepares[Passport]["Armour"])
        vRPC._SetHealth(source,Prepares[Passport]["Health"])

        TriggerEvent("inventory:applyTemporary",Passport)

        if Prepares[Passport]["route"] then 
            TriggerEvent("vRP:BucketServer",source,"Exit")
        end 

        Prepares[Passport] = nil
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SKINCHARACTER
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.SkinCharacter(Passport,Hash)
    local Datatable = vRP.Datatable(Passport)
    if Datatable then
        Datatable["Skin"] = Hash
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PASSPORT
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Passport(source)
    if Characters[source] then
        return Characters[source]["id"]
    end
    
    return false
end
vRP.getUserId = vRP.Passport
-----------------------------------------------------------------------------------------------------------------------------------------
-- FULLNAME
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.FullName(source)
    if Characters[source] then
        return Characters[source]["name"].." "..Characters[source]["name2"]
    end
    
    return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYERS
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Players()
    return Sources
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SOURCE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Source(Passport)
    return Sources[parseInt(Passport)]
end
vRP.getUserSource = vRP.Source
-----------------------------------------------------------------------------------------------------------------------------------------
-- DATATABLE
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Datatable(Passport)
    if Characters[Sources[parseInt(Passport)]] then
        return Characters[Sources[parseInt(Passport)]]["table"]
    end
    
    return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- KICK
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.Kick(source,Reason)
    DropPlayer(source,Reason)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYERDROPPED
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("playerDropped", function(Reason)
    local source = source
    
    local SoulIds = ExtractIdentifiers(source)
    
    local Ped = GetPlayerPed(source)
    local Health = GetEntityHealth(Ped)
    local Armour = GetPedArmour(Ped)
    local Coords = GetEntityCoords(Ped)

    local license = vRP.Identities(source)
    if license and SourcesLicense[license] then
        SourcesLicense[license] = nil
    end

    if Characters[source] then
        Disconnect(source, Health, Armour, Coords, Reason, SoulIds)
    end
end)

local function SendDisconnectLog(Passport, Coords, VidaQuitou, Reason, source, SoulIds)
    if not SoulIds then
        print("^1[ERROR] SendDisconnectLog: SoulIds é nil^7")
        return
    end

    local xblID = "\n**Xbox ID:  **" .. (SoulIds.xbl or "N/E")
    local _steamID = "\n**Steam ID:  **" .. (SoulIds.steam or "N/E")
    local _liveID = "\n**Live ID:  **" .. (SoulIds.live or "N/E")
    local _licenseID = "\n**License ID: ** " .. (SoulIds.license or "N/E")
    
    local _steamURL = ''
    local _discordID = '' 
    
    if SoulIds.discord and SoulIds.discord ~= 'N/E' then
        _discordID = "\n**Discord ID: ** <@" .. SoulIds.discord:gsub("discord:", "") .. ">"
    end

    if SoulIds.steam and SoulIds.steam ~= 'N/E' then
        local steamHex = SoulIds.steam:gsub("steam:", "")
        local steamId64 = tonumber(steamHex, 16)
        if steamId64 then
            _steamURL = "\n\n **Steam Url: **https://steamcommunity.com/profiles/" .. steamId64
        end
    end

    if VidaQuitou <= 100 then
        SendWebhookMessage(exitKill, "```prolog\n[ID]: " .. Passport .. " \n[IP]: " .. (SoulIds.ip or "N/E") .. " \n[IDENTIFICADOR UTILIZADO]: " .. (SoulIds.license or "N/E") .. "\n[POS]: " .. mathLength(Coords["x"]) .. ', ' .. mathLength(Coords["y"]) .. ', ' .. mathLength(Coords["z"]) .. "\n[VIDA]: " .. VidaQuitou .. '\n[MOTIVO DA SAÍDA]: ' .. (Reason or "N/A") .. "\n\n[=========SAIU DO SERVIDOR=========]" .. os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") .. " \r```" .. xblID .. _steamID .. _liveID .. _discordID .. _licenseID .. _steamURL)
    else
        SendWebhookMessage(exit, "```prolog\n[ID]: " .. Passport .. " \n[IP]: " .. (SoulIds.ip or "N/E") .. " \n[IDENTIFICADOR UTILIZADO]: " .. (SoulIds.license or "N/E") .. "\n[POS]: " .. mathLength(Coords["x"]) .. ', ' .. mathLength(Coords["y"]) .. ', ' .. mathLength(Coords["z"]) .. "\n[VIDA]: " .. VidaQuitou .. '\n[MOTIVO DA SAÍDA]: ' .. (Reason or "N/A") .. "\n\n[=========SAIU DO SERVIDOR=========]" .. os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") .. " \r```" .. xblID .. _steamID .. _liveID .. _discordID .. _licenseID .. _steamURL)
    end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- DISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
function Disconnect(source, Health, Armour, Coords, Reason, SoulIds)
    local source = source
    local Passport = vRP.Passport(source)
    
    if Passport then
        local VidaQuitou = Health or 0
        
        local Datatable = vRP.Datatable(Passport)
        
        if Datatable then
            if Prepares[Passport] then
                Datatable["Hunger"] = Prepares[Passport]["Hunger"]
                Datatable["Thirst"] = Prepares[Passport]["Thirst"]
                Datatable["Armour"] = Prepares[Passport]["Armour"]
                Datatable["Health"] = Prepares[Passport]["Health"]
                Datatable["Inventory"] = Prepares[Passport]["Inventory"]
                Datatable["Pos"] = { x = BackArenaPos["x"], y = BackArenaPos["y"], z = BackArenaPos["z"] }
                Prepares[Passport] = nil
            else
                Datatable["Health"] = Health
                Datatable["Armour"] = Armour
                Datatable["Pos"] = { x = mathLength(Coords["x"]), y = mathLength(Coords["y"]), z = mathLength(Coords["z"]) }
            end

            local temporaryInfos = Player(source).state.temporaryDataLateGame

            if temporaryInfos then 
                Datatable["Armour"] = temporaryInfos.armour
                Datatable["Health"] = temporaryInfos.health
                Datatable["Pos"] = { 
                    x = mathLength(temporaryInfos.coords["x"]), 
                    y = mathLength(temporaryInfos.coords["y"]), 
                    z = mathLength(temporaryInfos.coords["z"]) 
                }
            end 

            if vRP.HasAction(Passport) then
                vRP.SetAction(Passport, false)
            end

            TriggerEvent("Disconnect", Passport, source)
            exports["oxmysql"]:query_async("UPDATE characters SET lastlogin = ? WHERE id = ?", { os.time(), Passport })
            vRP.Query("playerdata/SetData", { Passport = Passport, dkey = "Datatable", dvalue = json.encode(Datatable) })
            
            SendDisconnectLog(Passport, Coords, VidaQuitou, Reason, source, SoulIds)
            
            Characters[source] = nil
            Sources[Passport] = nil
            if SoulIds.steam and SourcesLicense[SoulIds.steam] then
                SourcesLicense[SoulIds.steam] = nil
            end
        else
            print("^1[ERROR] Datatable não encontrada para Passport: " .. Passport .. "^7")
        end
    else
        print("^1[ERROR] Passport não encontrado para source: " .. source .. "^7")
    end
end

function vRP.Disconnect(source, Health, Armour, Coords, Reason)
    local SoulIds = ExtractIdentifiers(source)
    Disconnect(source, Health, Armour, Coords, Reason, SoulIds)
end

function vRP.savePlayerData(source)
    local Passport = vRP.Passport(source)
    if not Passport then return false end

    local Datatable = vRP.Datatable(Passport)
    if not Datatable then return false end

    if Prepares[Passport] then
        Datatable["Hunger"] = Prepares[Passport]["Hunger"]
        Datatable["Thirst"] = Prepares[Passport]["Thirst"]
        Datatable["Armour"] = Prepares[Passport]["Armour"]
        Datatable["Health"] = Prepares[Passport]["Health"]
        Datatable["Inventory"] = Prepares[Passport]["Inventory"]
        Datatable["Pos"] = { x = BackArenaPos["x"], y = BackArenaPos["y"], z = BackArenaPos["z"] }
    else
        local Ped = GetPlayerPed(source)
        if Ped and Ped ~= 0 then
            local Coords = GetEntityCoords(Ped)
            Datatable["Health"] = GetEntityHealth(Ped)
            Datatable["Armour"] = GetPedArmour(Ped)
            Datatable["Pos"] = {
                x = mathLength(Coords["x"]),
                y = mathLength(Coords["y"]),
                z = mathLength(Coords["z"])
            }
        end
    end

    local temporaryInfos = Player(source).state.temporaryDataLateGame
    if temporaryInfos then
        Datatable["Armour"] = temporaryInfos.armour
        Datatable["Health"] = temporaryInfos.health
        Datatable["Pos"] = {
            x = mathLength(temporaryInfos.coords["x"]),
            y = mathLength(temporaryInfos.coords["y"]),
            z = mathLength(temporaryInfos.coords["z"])
        }
    end

    local encoded = json.encode(Datatable)
    if SavedDataJson[Passport] == encoded then
        return false
    end

    vRP.Query("playerdata/SetData", { Passport = Passport, dkey = "Datatable", dvalue = encoded })
    SavedDataJson[Passport] = encoded
    return true
end

AddEventHandler("playerDropped", function()
    local droppedSource = source
    if not droppedSource then return end
    local Passport = vRP.Passport(droppedSource)
    if Passport then
        SavedDataJson[Passport] = nil
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- SAVESERVER
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("SaveServer",function()
    for Number,v in pairs(Sources) do
        local Datatable = vRP.Datatable(Number)
        if Datatable then
            vRP.Query("playerdata/SetData",{ Passport = Number, dkey = "Datatable", dvalue = json.encode(Datatable) })
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTING
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Queue:Connecting",function(source,identifiers,deferrals)
    deferrals.defer()
    local Identity = vRP.Identities(source)
    SourcesLicense[Identity] = source

    if Identity then
        local Account = vRP.Account(Identity)

        if not Account then
            vRP.Query("accounts/newAccount",{ license = Identity })
            vRP.SetIdentys(Identity,source)
        end

        local banned,bannedID,reason,timeRemaining = vRP.Banned(Identity, source)

        if not banned then
            local Account = vRP.Account(Identity)
            local extIds = ExtractIdentifiers(source)
            local xblID = "\nXbox ID: "..(extIds.xbl or "N/E")
            local _steamID = "\nSteam ID: "..(extIds.steam or "N/E")
            local _liveID = "\nLive ID: "..(extIds.live or "N/E")
            local _licenseID = "\nLicense: "..(extIds.license or "N/E")
            local _steamURL = ""
            local _discordID = ""

            if extIds.discord ~= nil and extIds.discord ~= "N/E" and Account and Account["discord"] then
                _discordID = "\nDiscord: <@"..tostring(Account["discord"])..">"
            end

            if extIds.steam and extIds.steam ~= "N/E" then
                _steamURL = "\nSteam URL: https://steamcommunity.com/profiles/"..tonumber(extIds.steam:gsub("steam:", ""),16)
            end

            Wait(1000)
            deferrals.done()

            SendWebhookMessage(join,
                "```prolog\n[IP]: "..(GetPlayerEndpoint(source) or "N/E")..
                " \n[IDENTIFICADOR UTILIZADO]: "..(GetPlayerIdentifier(source) or "N/E")..
                " \n[=========ENTROU NO SERVIDOR=========] "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").." \r```"..
                xblID.._steamID.._liveID.._discordID.._licenseID.._steamURL
            )
        else
            deferrals.presentCard([[
                {
                    "type": "AdaptiveCard",
                    "$schema": "http://adaptivecards.io/schemas/adaptive-card.json",
                    "version": "1.5",
                    "body": [
                        {
                            "type": "TextBlock",
                            "text": "Olá jogador, seu acesso foi revogado. Acha que seu banimento foi injusto? Abra um ticket em nosso servidor.",
                            "wrap": true,
                            "fontType": "Default",
                            "size": "ExtraLarge",
                            "weight": "Bolder",
                            "color": "Light",
                            "horizontalAlignment": "Center"
                        },
                        {
                            "type": "TextBlock",
                            "text": "Motivo: ]]..(reason and reason or "Não informado")..[[",
                            "wrap": true,
                            "fontType": "Monospace",
                            "size": "Large",
                            "weight": "Bolder",
                            "horizontalAlignment": "Center"
                        },
                        {
                            "type": "TextBlock",
                            "text": "Tempo Restante: ]]..timeRemaining..[[",
                            "wrap": true,
                            "fontType": "Monospace",
                            "size": "Large",
                            "weight": "Bolder",
                            "color": "accent",
                            "horizontalAlignment": "Center"
                        },
                        {
                            "type": "TextBlock",
                            "text": "ID DO BANIMENTO: ]]..bannedID..[[",
                            "wrap": true,
                            "fontType": "Monospace",
                            "size": "Large",
                            "weight": "Bolder",
                            "horizontalAlignment": "Center"
                        },
                        {
                            "type": "ActionSet",
                            "actions": [
                                {
                                    "type": "Action.OpenUrl",
                                    "title": "Discord",
                                    "iconUrl": "https://i.postimg.cc/bNznGnDd/discord-logo-white-1-removebg-preview.png",
                                    "url": "https://discord.gg/soulrpgg",
                                    "style": "default"
                                }
                            ],
                            "horizontalAlignment": "Center"
                        }
                    ],
                    "minHeight": "10px",
                    "rtl": false,
                    "verticalContentAlignment": "Center"
                }
            ]])
        end
    else
        deferrals.done("🌧️ Conexão perdida 🌧️")
    end

    TriggerEvent("Queue:Remove",identifiers)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHARACTERCHOSEN
-----------------------------------------------------------------------------------------------------------------------------------------
function vRP.CharacterChosen(source,Passport,Model)
    if source then
        local Consult = vRP.Query("characters/Person",{ id = Passport })
        local Identity = vRP.Identities(source)
        local Account = vRP.Account(Identity)
        Sources[Passport] = source
        if not Characters[source] then
            Characters[source] = {}
            Characters[source]["bank"] = Consult[1]["bank"]
            Characters[source]["id"] = Consult[1]["id"]
            Characters[source]["sex"] = Consult[1]["sex"]
            Characters[source]["blood"] = Consult[1]["blood"]
            Characters[source]["prison"] = Consult[1]["prison"]
            Characters[source]["fines"] = Consult[1]["fines"]
            Characters[source]["phone"] = Consult[1]["phone"]
            Characters[source]["garages"] = Consult[1]["garages"]
            Characters[source]["name"] = Consult[1]["name"]
            Characters[source]["name2"] = Consult[1]["name2"]
            Characters[source]["age"] = Consult[1]["age"]
            Characters[source]["lastlogin"] = Consult[1]["lastlogin"]
            Characters[source]["license"] = Consult[1]["license"]
            Characters[source]["discord"] = Account["discord"]
            Characters[source]["chars"] = Account["chars"]
            Characters[source]["table"] = vRP.UserData(Passport,"Datatable")
            
            Players[source] = Passport

            local Passport = vRP.Passport(source)
            local Identity = vRP.Identity(Passport)
            local Jobs = vRP.GetUserType(Passport,"Work")

            Player(source)["state"]:set("_wall",{ Passport,string.sub(Identity["name"],1,10).." "..string.sub(Identity["name2"],1,15),Jobs },true)
            
            if Model then
                Characters[source]["table"]["Skin"] = Model
                Characters[source]["table"]["Inventory"] = {}
                
                for Number,v in pairs(CharacterItens) do
                    vRP.GenerateItem(Passport,Number,v,false)
                end

                vRP.SetWeight(Passport,BackpackWeightDefault)
                if NewItemIdentity then
                    vRP.GenerateItem(Passport,"identity-"..Passport,1,false)
                end
                
                vRP.Query("playerdata/SetData",{ Passport = Passport, dkey = "Clothings", dvalue = json.encode(StartClothes[Model]) })
                vRP.Query("playerdata/SetData",{ Passport = Passport, dkey = "Datatable", dvalue = json.encode(Characters[source]["table"]) })
            end
            
            if 0 < Account["gems"] then
                TriggerClientEvent("hud:AddGems",source,Account["gems"])
            end
            
            PerformHttpRequest(Discords["Login"], function(source,Passport,Model) end, "POST", json.encode({ username = ServerName, content = Account["discord"].." "..Passport.." "..Consult[1]["name"].." "..Consult[1]["name2"] }), { ["Content-Type"] = "application/json" })
        end
        Player(source).state:set('characterId',Passport,true)
        TriggerEvent("CharacterChosen",Passport,source,true)
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREAD
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
    SetMapName(ServerName)
    SetGameType(ServerName)
end)
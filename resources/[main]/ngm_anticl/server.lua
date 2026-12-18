-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vRPClient = Tunnel.getInterface("vRP")
local webhook = "https://discord.com/api/webhooks/1445631106995982366/VJzRKBs8G65QBN46gBTVScTlONu3yHWdfuXr1PMAmvgFn_92dPi-OzfC91-BVyqFbaZS"


RegisterCommand("cl", function(source, args, rawcmd)
    TriggerClientEvent("vex_systemlog:show", source,args[1])
end)

--RegisterNetEvent("cl:teste",function(reason)
--    local reason = "teste" or reason
--    local source = source
--    local crds = GetEntityCoords(GetPlayerPed(source))
--    local user_id = vRP.Passport(source)
--    local id
--    if not user_id then
--        id = "SRC: "..source
--    else
--        id = "user_id: "..user_id
--    end
--    local identifier = ""
--    if Config.UseSteam then
--        identifier = GetPlayerIdentifier(source, 0)
--    else
--        identifier = GetPlayerIdentifier(source, 1)
--    end
--    TriggerClientEvent("vex_systemlog", -1, id, crds, identifier, reason)
--end)

function getPlayersNearToCoord(cds, radius)
	local playersNearToCoord = {}
	for _, playerSource in ipairs(GetPlayers()) do
		playerSource = tonumber(playerSource)
		local playerPed = GetPlayerPed(playerSource)
		local playerCds = GetEntityCoords(playerPed)
		local distance = #(cds - playerCds)
		if distance < radius then
			playersNearToCoord[playerSource] = distance
		end
	end
	return playersNearToCoord
end

RegisterServerEvent("anticl:respawn", function(source, deathCoords)
    local source = source
    local crds
    if deathCoords and type(deathCoords) == "table" then
        crds = vector3(deathCoords.x or deathCoords[1], deathCoords.y or deathCoords[2], deathCoords.z or deathCoords[3])
    else
        crds = deathCoords or GetEntityCoords(GetPlayerPed(source))
    end
    local user_id = vRP.Passport(source)
    local id
    if not user_id then
        id = "SRC: "..source
    else
        id = "user_id: "..user_id
    end
    local identifier = ""
    if Config.UseSteam then
        identifier = GetPlayerIdentifier(source, 0)
    else
        identifier = GetPlayerIdentifier(source, 1)
    end

    local playersNearToCoord = getPlayersNearToCoord(crds, 50)
    for playerSource in pairs(playersNearToCoord) do
        TriggerClientEvent("vex_systemlog", playerSource, id, crds, identifier, "Respawnou")
    end
end)

AddEventHandler("playerDropped", function(reason)
    local source = source
    local crds = GetEntityCoords(GetPlayerPed(source))
    local user_id = vRP.Passport(source)
    local id
    if not user_id then
        id = "SRC: "..source
    else
        id = "user_id: "..user_id
    end
    local identifier = ""
    if Config.UseSteam then
        identifier = GetPlayerIdentifier(source, 0)
    else
        identifier = GetPlayerIdentifier(source, 1)
    end

    local playersNearToCoord = getPlayersNearToCoord(crds, 50)
    for playerSource in pairs(playersNearToCoord) do
        TriggerClientEvent("vex_systemlog", playerSource, id, crds, identifier, reason)
    end

    -- TriggerClientEvent("vex_systemlog", -1, id, crds, identifier, reason)

    -- if Config.LogSystem then
    --     SendLog(id, crds, identifier, reason)
    -- end
end)

function SendLog(id, crds, identifier, reason)
    local name = GetPlayerName(id)
    local date = os.date('*t')
    print("id:"..id)
    print("X: "..crds.x..", Y: "..crds.y..", Z: "..crds.z)
    print("identifier:"..identifier)
    print("reason:"..reason)
    if date.month < 10 then date.month = '0' .. tostring(date.month) end
    if date.day < 10 then date.day = '0' .. tostring(date.day) end
    if date.hour < 10 then date.hour = '0' .. tostring(date.hour) end
    if date.min < 10 then date.min = '0' .. tostring(date.min) end
    if date.sec < 10 then date.sec = '0' .. tostring(date.sec) end
    local date = (''..date.day .. '.' .. date.month .. '.' .. date.year .. ' - ' .. date.hour .. ':' .. date.min .. ':' .. date.sec..'')
    local embeds = {
        {
            ["title"] = "SYSTEM : Player Disconnected",
            ["type"]="rich",
            ["color"] = 4777493,
            ["fields"] = {
                {
                    ["name"] = "Identifier",
                    ["value"] = identifier,
                    ["inline"] = true,
                },{
                    ["name"] = "Nickname",
                    ["value"] = name,
                    ["inline"] = true,
                },{
                    ["name"] = "Player's ID",
                    ["value"] = id,
                    ["inline"] = true,
                },{
                    ["name"] = "Cordinates",
                    ["value"] = "X: "..crds.x..", Y: "..crds.y..", Z: "..crds.z,
                    ["inline"] = true,
                },{
                    ["name"] = "Reason",
                    ["value"] = reason,
                    ["inline"] = true,
                },
            },
            ["footer"]=  {
                ["icon_url"] = "https://forum.fivem.net/uploads/default/original/4X/7/5/e/75ef9fcabc1abea8fce0ebd0236a4132710fcb2e.png",
                ["text"]= "Sent: " ..date.."",
            },
        }
    }
    PerformHttpRequest(webhook, function(err, text, headers) end, 'POST', json.encode({ username = Config.LogBotName,embeds = embeds}), { ['Content-Type'] = 'application/json' })
end
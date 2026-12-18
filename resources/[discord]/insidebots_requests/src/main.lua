---@diagnostic disable-next-line: deprecated
local Tunnel = module("vrp","lib/Tunnel")
---@diagnostic disable-next-line: deprecated
local Proxy = module("vrp","lib/Proxy")
---@diagnostic disable-next-line: undefined-field
vRP = Proxy.getInterface("vRP")
---@diagnostic disable-next-line: undefined-field
vRPclient = Tunnel.getInterface("vRP")

local availableCommands = {}

function registerCommand(invoke, handler)
    availableCommands[invoke] = {
        handle = handler
    }
end

local function handleCommand(invoke, args)
    if not availableCommands[invoke] then
        print("^3[AVISO]^0", "O comando ^2" .. invoke .. "^0 não existe")
        return
    end
    availableCommands[invoke].handle(args)
end

local function parseCommandLine(commandLine)
    if not commandLine or commandLine == "" then
        return nil, {}
    end
    local args = {}
    for arg in string.gmatch(commandLine, "%S+") do
        table.insert(args, arg)
    end
    if #args == 0 then
        return nil, {}
    end
    local invoke = args[1]
    table.remove(args, 1)
    return invoke, args
end

vRP.Prepare("insidebots_requests/getPendingRequests", "SELECT id, command FROM insidebots_requests")
vRP.Prepare("insidebots_requests/removeRequest", "DELETE FROM insidebots_requests WHERE id = @id")

Citizen.CreateThread(function()
    while true do
        local ok, err = pcall(function()
            local results = vRP.Query("insidebots_requests/getPendingRequests", {}) or {}
            if #results > 0 then
                print("^2[INFO]^0 Foram encontradas " .. #results .. " requests pendentes.")
            end
            for _, v in pairs(results) do
                if v and v.command then
                    local invoke, args = parseCommandLine(v.command)
                    local success, errorMessage = pcall(function()
                        if invoke then
                            handleCommand(invoke, args)
                        end
                    end)
                    if not success then
                        print("^1[ERRO]^0 Falha ao executar comando:", invoke, errorMessage)
                    else
                        print("^3[AVISO]^0 O comando ^2" .. invoke .. "^0 foi executado.")
                    end
                    local deleteSuccess, deleteError = pcall(function()
                        vRP.Query("insidebots_requests/removeRequest", { id = v.id })
                    end)
                    if not deleteSuccess then
                        print("^1[ERRO]^0 Falha ao deletar request ID " .. v.id .. ":", deleteError)
                    end
                end
            end
        end)
        if not ok then
            print("^1[ERRO CRITICO]^0 na thread de requests:", err)
        end
        Citizen.Wait(30000)
    end
end)


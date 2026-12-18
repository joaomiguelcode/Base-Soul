-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy  = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
vSERVER = {}
Tunnel.bindInterface("drawbook", vSERVER)
vCLIENT = Tunnel.getInterface("drawbook")
-----------------------------------------------------------------------------------------------------------------------------------------
-- SAVEDRAWING
-----------------------------------------------------------------------------------------------------------------------------------------
function vSERVER.saveDrawing(drawing)
    local source = source
    if not source then return end
    if exports["cerberus"]:SafeEvent(source, "drawbook:save", { time = 12, notification = false, noBan = true }) then
        return
    end
    local Passport = vRP.Passport(source)
    if not Passport then return end

    if type(drawing) ~= "string" or #drawing > 81920 then
        drawing = ""
    end

    vRP.setUData(Passport, "drawbook_drawing", json.encode(drawing))
    vRP.setUData(Passport, "drawbook_ts", json.encode(os.time()))
end

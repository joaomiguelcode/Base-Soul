-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
vSERVER = {}
Tunnel.bindInterface("kidsbook", vSERVER)
vCLIENT = Tunnel.getInterface("kidsbook")
-----------------------------------------------------------------------------------------------------------------------------------------
-- SAVENOTES
-----------------------------------------------------------------------------------------------------------------------------------------
function vSERVER.saveNotes(notes)
    local source = source
    if not source then
        return
    end
    if exports["cerberus"]:SafeEvent(source, "kidsbook:save", { time = 12, notification = false, noBan = true }) then
        return
    end
    local Passport = vRP.Passport(source)
    if not Passport then
        return
    end

    notes = limitText(notes, 800)
    vRP.setUData(Passport, "kidsbook_notes", json.encode(notes))
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- HELPERS
-----------------------------------------------------------------------------------------------------------------------------------------
function limitText(text, max)
    if type(text) ~= "string" then return "" end
    if #text <= max then return text end
    return string.sub(text, 1, max)
end

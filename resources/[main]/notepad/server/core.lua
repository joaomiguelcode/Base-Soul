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
Tunnel.bindInterface("notepad", vSERVER)
vCLIENT = Tunnel.getInterface("notepad")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Notes = 0
local notepads = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- CREATENOTEPAD
-----------------------------------------------------------------------------------------------------------------------------------------
function vSERVER.createNotepad(text)
	local source = source
    if source and exports["cerberus"]:SafeEvent(source, "notepad:createNotepad", { time = 10, notification = true, noBan = true }) then
        return
    end
	local Passport = vRP.Passport(source)
	if Passport then
        
		Notes = Notes + 1
		local Ped = GetPlayerPed(source)
		local Coords = GetEntityCoords(Ped)

		text = limitStringLength(text, 100)

		notepads[Notes] = { Passport = Passport, id = Notes, text = tostring(text), x = Coords["x"], y = Coords["y"], z = Coords["z"] }
		TriggerClientEvent("AddNote", -1, Notes, notepads[Notes])
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- EDITNOTEPAD
-----------------------------------------------------------------------------------------------------------------------------------------
function vSERVER.editNotepad(id, text)
    local source = source
    if source and exports["cerberus"]:SafeEvent(source, "notepad:editNotepad", { time = 5, notification = true, noBan = true }) then
        return
    end
	if notepads[id] then
		text = limitStringLength(text, 100)
		
		notepads[id]["text"] = tostring(text)
		TriggerClientEvent("EditNote", -1, id, notepads[id]["text"])
	end
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- DESTROYNOTEPAD
-----------------------------------------------------------------------------------------------------------------------------------------
function vSERVER.destroyNotepad(id)
    local source = source
    if source and exports["cerberus"]:SafeEvent(source, "notepad:destroyNotepad", { data = id, time = 5, notification = true, noBan = true }) then
        return
    end
	if notepads[id] then
		notepads[id] = nil
		TriggerClientEvent("RemNote", -1, id)
	end
end

function limitStringLength(text, maxLength)
    if type(text) ~= "string" then
        return text
    end

    if #text <= maxLength then
        return text
    end

    return string.sub(text, 1, maxLength)
end
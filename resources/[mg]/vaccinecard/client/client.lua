local Tunnel = module("vrp", "lib/Tunnel")
local Proxy  = module("vrp", "lib/Proxy")

vRPS = Tunnel.getInterface("vRP")
SRC  = Tunnel.getInterface("vaccinecard")

local cln = {}
Tunnel.bindInterface("vaccinecard", cln)

-------------------------------------------------------------------------
-- NUI
-------------------------------------------------------------------------
local isOpen = false

local function AbrirNUI(data)
    if isOpen then return end
    isOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = "open", data = data })
end

local function FecharNUI()
    if not isOpen then return end
    isOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
end

RegisterNUICallback("fechar", function(data, cb)
    FecharNUI()
    cb("ok")
end)

RegisterNUICallback("buscarPaciente", function(data, cb)
    -- if not setCooldown("buscar", 1500) then
    --     cb({ success = false, error = "Aguarde um momento" })
    --     return
    -- end
    local result = SRC.BuscarPaciente(data)
    cb(result or { success = false, error = "Erro de comunicação" })
end)

RegisterNUICallback("registrarVacina", function(data, cb)
    -- if not setCooldown("registrar", 4000) then
    --     cb({ success = false, error = "Aguarde antes de registrar novamente" })
    --     return
    -- end
    local result = SRC.RegistrarVacina(data)
    cb(result or { success = false, error = "Erro de comunicação" })
end)

-------------------------------------------------------------------------
-- EVENTOS
-------------------------------------------------------------------------
RegisterNetEvent("vaccinecard:openRegister")
AddEventHandler("vaccinecard:openRegister", function(data)
    AbrirNUI(data)
end)

RegisterNetEvent("vaccinecard:openCard")
AddEventHandler("vaccinecard:openCard", function(data)
    AbrirNUI(data)
end)

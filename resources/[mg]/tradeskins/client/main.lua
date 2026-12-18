local Tunnel = module("vrp", "lib/Tunnel")
local Proxy = module("vrp", "lib/Proxy")
vRP = Proxy.getInterface("vRP")

local RESOURCE_NAME = GetCurrentResourceName()

local TradeClient = {}
Tunnel.bindInterface(RESOURCE_NAME, TradeClient)
vSERVER = Tunnel.getInterface(RESOURCE_NAME)

local nuiOpen = false
local previewOpen = false
local previewObject = nil
local previewYaw = 0.0
local previewPitch = 0.0
local previewDistance = 1.1

local function pushMessage(action, payload)
    SendNUIMessage({
        action = action,
        payload = payload or {}
    })
end

local function notify(kind, message)
    TriggerEvent("Notify", kind, message, false, 5000)
end

local function setFocus(status)
    nuiOpen = status
    SetNuiFocus(status, status)
end

local function openUi(payload)
    setFocus(true)
    pushMessage("open", payload)
end

local function rotationToDirection(rotation)
    local rotX = math.rad(rotation.x)
    local rotZ = math.rad(rotation.z)
    local cosX = math.abs(math.cos(rotX))
    return vector3(-math.sin(rotZ) * cosX, math.cos(rotZ) * cosX, math.sin(rotX))
end

local function stopPreview()
    if previewObject and DoesEntityExist(previewObject) then
        DeleteEntity(previewObject)
    end
    previewObject = nil
    if previewOpen then
        pushMessage("preview:close")
    end
    previewOpen = false
end

local function resolveWeaponHashBySkin(skinId)
    local weaponHash = nil
    local infoOk, info = pcall(function()
        return exports.skins:getWeaponBySkinId(skinId)
    end)

    if infoOk and type(info) == "table" then
        if info.hash then
            weaponHash = tonumber(info.hash)
        end
        if (not weaponHash or weaponHash == 0) and info.model then
            weaponHash = GetHashKey(info.model)
        end
    end

    if not weaponHash or weaponHash == 0 then
        local skinOk, skinObj = pcall(function()
            return exports.skins:getWeaponSkin(skinId)
        end)
        if skinOk and type(skinObj) == "table" and skinObj.weaponModel then
            weaponHash = GetHashKey(skinObj.weaponModel)
        end
    end

    return weaponHash
end

local function startPreview(skinId)
    if type(skinId) ~= "string" or skinId == "" then
        return false, "Skin inválida."
    end

    local weaponHash = resolveWeaponHashBySkin(skinId)
    if not weaponHash or weaponHash == 0 then
        return false, "Não foi possível visualizar esta skin."
    end

    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)

    stopPreview()

    RequestWeaponAsset(weaponHash, 31, 0)
    local timeout = GetGameTimer() + 2000
    while not HasWeaponAssetLoaded(weaponHash) and GetGameTimer() < timeout do
        Wait(0)
    end

    local created = CreateWeaponObject(weaponHash, 0, coords.x, coords.y, coords.z, true, 1.0, 0)
    if (not created or created == 0) and HasWeaponAssetLoaded(weaponHash) then
        created = CreateWeaponObject(weaponHash, 0, coords.x, coords.y, coords.z, true, 1.0, 0, 0, 0)
    end
    if not created or created == 0 then
        return false, "Falha ao abrir visualização."
    end

    previewObject = created
    previewOpen = true
    previewYaw = 0.0
    previewPitch = 0.0

    SetEntityCollision(previewObject, false, false)
    SetEntityAsMissionEntity(previewObject, true, true)

    setFocus(false)
    pushMessage("close")
    pushMessage("preview:open")

    notify("important", "Visualização aberta. Segure clique do mouse para rotacionar e ESC para sair.")

    CreateThread(function()
        while previewOpen and previewObject and DoesEntityExist(previewObject) do
            SetMouseCursorActiveThisFrame()
            SetMouseCursorSprite(1)
            DisableFrontendThisFrame()
            SetPauseMenuActive(false)
            DisableControlAction(0, 1, true)
            DisableControlAction(0, 2, true)
            DisableControlAction(2, 200, true)
            DisableControlAction(2, 322, true)
            DisableControlAction(0, 200, true)
            DisableControlAction(0, 322, true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 140, true)
            DisableControlAction(0, 141, true)
            DisableControlAction(0, 142, true)

            local camCoord = GetGameplayCamCoord()
            local camRot = GetGameplayCamRot(2)
            local forward = rotationToDirection(camRot)
            local targetPos = camCoord + (forward * previewDistance)

            local isHoldingRotate = IsDisabledControlPressed(0, 24) or IsDisabledControlPressed(0, 25)
            if isHoldingRotate then
                local lookX = GetDisabledControlNormal(0, 1)
                local lookY = GetDisabledControlNormal(0, 2)
                previewYaw = previewYaw + (lookX * 220.0)
                previewPitch = previewPitch + (lookY * 180.0)
            end

            if previewPitch > 80.0 then previewPitch = 80.0 end
            if previewPitch < -80.0 then previewPitch = -80.0 end

            SetEntityCoordsNoOffset(previewObject, targetPos.x, targetPos.y, targetPos.z, false, false, false)
            SetEntityRotation(previewObject, previewPitch, 0.0, previewYaw, 2, true)

            if IsDisabledControlJustPressed(0, 322) or IsDisabledControlJustPressed(0, 177) then
                break
            end

            Wait(0)
        end

        stopPreview()
        RemoveWeaponAsset(weaponHash)

        local lockUntil = GetGameTimer() + 250
        while GetGameTimer() < lockUntil do
            DisableFrontendThisFrame()
            SetPauseMenuActive(false)
            DisableControlAction(0, 200, true)
            DisableControlAction(0, 322, true)
            DisableControlAction(2, 200, true)
            DisableControlAction(2, 322, true)
            Wait(0)
        end

        local state = vSERVER.GetState()
        if state and state.ok and state.payload then
            setFocus(true)
            pushMessage("open", state.payload)
        end
    end)

    return true
end

local function refreshState()
    local response = vSERVER.GetState()
    if response and response.ok then
        pushMessage("state", response.payload)
    end
end

local function notifyResponse(response, successText)
    if not response then
        notify("negado", "Falha na comunicação.")
        return
    end

    if response.ok then
        if successText and successText ~= "" then
            notify("success", successText)
        elseif response.message and response.message ~= "" then
            notify("success", response.message)
        end
        return
    end

    notify("negado", response.message or "Falha ao processar a ação.")
end

RegisterCommand(Config.Command, function()
    local allowed = true
    local ok, result = pcall(function()
        return exports["cerberus"]:SetCooldown("tradeskins:open", 200)
    end)

    if ok and result == false then
        allowed = false
    end

    -- if not allowed then
    --     notify("important", "Aguarde alguns segundos para abrir novamente.")
    --     return
    -- end

    local response = vSERVER.Open()
    if not response or not response.ok then
        notify("negado", (response and response.message) or "Falha ao abrir trade de skins.")
        return
    end

    openUi(response.payload)
end)

RegisterNUICallback("removeFocus", function(_, cb)
    vSERVER.Cancel()
    setFocus(false)
    pushMessage("close")
    cb({})
end)

RegisterNUICallback("trade:refresh", function(_, cb)
    local response = vSERVER.GetState()
    cb(response or { ok = false, message = "Falha ao atualizar." })
end)

RegisterNUICallback("trade:invite", function(data, cb)
    local targetPassport = data and data.targetPassport
    local response = vSERVER.RequestInvite(targetPassport)
    if response and not response.ok then
        notifyResponse(response)
    end
    cb(response or { ok = false, message = "Falha ao enviar convite." })
end)

RegisterNUICallback("trade:respondInvite", function(data, cb)
    local accept = data and data.accept == true
    local response = vSERVER.RespondInvite(accept)
    if response and not response.ok then
        notifyResponse(response)
    end
    cb(response or { ok = false, message = "Falha ao responder convite." })
end)

RegisterNUICallback("trade:addSkin", function(data, cb)
    local skinId = data and data.skinId
    local response = vSERVER.AddSkin(skinId)
    if response and not response.ok then
        notifyResponse(response)
    end
    cb(response or { ok = false, message = "Falha ao adicionar skin." })
end)

RegisterNUICallback("trade:removeSkin", function(data, cb)
    local skinId = data and data.skinId
    local response = vSERVER.RemoveSkin(skinId)
    if response and not response.ok then
        notifyResponse(response)
    end
    cb(response or { ok = false, message = "Falha ao remover skin." })
end)

RegisterNUICallback("trade:confirm", function(_, cb)
    local response = vSERVER.Confirm()
    if response and not response.ok then
        notifyResponse(response)
    end
    cb(response or { ok = false, message = "Falha ao confirmar trade." })
end)

RegisterNUICallback("trade:cancel", function(_, cb)
    local response = vSERVER.Cancel()
    if response and not response.ok then
        notifyResponse(response)
    end
    cb(response or { ok = false, message = "Falha ao cancelar trade." })
end)

RegisterNUICallback("trade:getHistory", function(_, cb)
    local response = vSERVER.GetHistory()
    cb(response or { ok = false, message = "Falha ao buscar histórico.", history = {} })
end)

RegisterNUICallback("trade:previewSkin", function(data, cb)
    local skinId = data and data.skinId
    local ok, message = startPreview(skinId)
    if not ok then
        notify("negado", message or "Falha ao abrir visualização.")
    end
    cb({ ok = ok == true, message = message or "" })
end)

RegisterNetEvent("tradeskins:state")
AddEventHandler("tradeskins:state", function(state)
    if not nuiOpen then
        local hasSession = state and state.session ~= nil
        local hasPendingInvite = state and state.pendingInvite ~= nil
        if hasSession or hasPendingInvite then
            setFocus(true)
            pushMessage("open", state)
        end
        return
    end

    pushMessage("state", state)
end)

RegisterNetEvent("tradeskins:closed")
AddEventHandler("tradeskins:closed", function()
    setFocus(false)
    pushMessage("close")
end)

RegisterNetEvent("tradeskins:success")
AddEventHandler("tradeskins:success", function()
    TriggerEvent("sounds:Private", "sucesstrade", 0.35)
    pushMessage("trade:success")
end)

RegisterNetEvent("tradeskins:notify")
AddEventHandler("tradeskins:notify", function(messageType, message)
    notify(messageType, message)
end)

CreateThread(function()
    while true do
        if nuiOpen then
            DisableControlAction(0, 1, true)
            DisableControlAction(0, 2, true)
            DisableControlAction(0, 142, true)
            DisableControlAction(0, 18, true)
            DisableControlAction(0, 322, true)
            Wait(0)
        else
            Wait(500)
        end
    end
end)

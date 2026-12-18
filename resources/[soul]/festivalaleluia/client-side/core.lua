-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
vSERVER = Tunnel.getInterface("festivalaleluia_gift")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONFIGS
-----------------------------------------------------------------------------------------------------------------------------------------
local FestivalAleluiaConfig = {
    coords = vec3(-279.08,-1924.56,29.94),
    drawDistance = 5.0,
    interactDistance = 1.0,
    
    markerType = 21,
    markerScale = { x = 0.5, y = 0.5, z = 0.5 },
    markerColor = { r = 255, g = 255, b = 255, a = 150 },
    markerRotate = true,
    
    text3D = "~o~[E]~w~ Resgatar presente — Festival Aleluia",
    textDistance = 3.0
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local alreadyClaimed = false
local inMarker = false
local showingText = false
-----------------------------------------------------------------------------------------------------------------------------------------
-- DRAW TEXT
-----------------------------------------------------------------------------------------------------------------------------------------
local function DrawText3D(x, y, z, text)
    local onScreen, _x, _y = World3dToScreen2d(x, y, z)
    
    if onScreen then
        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(_x, _y)
        
        local factor = (string.len(text)) / 370
        DrawRect(_x, _y + 0.0125, 0.015 + factor, 0.03, 0, 0, 0, 150)
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- BLIP
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
    local blip = AddBlipForCoord(FestivalAleluiaConfig.coords.x, FestivalAleluiaConfig.coords.y, FestivalAleluiaConfig.coords.z)
    SetBlipSprite(blip, 280)
    SetBlipColour(blip, 17)
    SetBlipScale(blip, 0.6)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Festival Aleluia — Presente")
    EndTextCommandSetBlipName(blip)
    
    while true do
        local timeDistance = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local distance = #(coords - FestivalAleluiaConfig.coords)
        
        if not alreadyClaimed then
            if distance <= FestivalAleluiaConfig.drawDistance then
                timeDistance = 1
                
                DrawMarker(
                    FestivalAleluiaConfig.markerType,
                    FestivalAleluiaConfig.coords.x,
                    FestivalAleluiaConfig.coords.y,
                    FestivalAleluiaConfig.coords.z - 0.7,
                    0.0, 0.0, 0.0,
                    0.0, 0.0, 0.0,
                    FestivalAleluiaConfig.markerScale.x,
                    FestivalAleluiaConfig.markerScale.y,
                    FestivalAleluiaConfig.markerScale.z,
                    FestivalAleluiaConfig.markerColor.r,
                    FestivalAleluiaConfig.markerColor.g,
                    FestivalAleluiaConfig.markerColor.b,
                    FestivalAleluiaConfig.markerColor.a,
                    false, false, 2, FestivalAleluiaConfig.markerRotate, nil, nil, false
                )

                if distance <= FestivalAleluiaConfig.textDistance then
                    showingText = true
                    DrawText3D(
                        FestivalAleluiaConfig.coords.x,
                        FestivalAleluiaConfig.coords.y,
                        FestivalAleluiaConfig.coords.z + 0.5,
                        FestivalAleluiaConfig.text3D
                    )
                else
                    showingText = false
                end
                
                if distance <= FestivalAleluiaConfig.interactDistance then
                    inMarker = true
                    
                    if IsControlJustPressed(0, 38) then
                        local success, message = vSERVER.ClaimGift()
                        
                        if success then
                            alreadyClaimed = true
                            
                            if DoesBlipExist(blip) then
                                RemoveBlip(blip)
                            end
                        else
                            TriggerEvent("Notify", "negado", message, 5000)
                        end
                    end
                else
                    inMarker = false
                end
            else
                showingText = false
                inMarker = false
            end
        else
            if DoesBlipExist(blip) then
                RemoveBlip(blip)
            end
            timeDistance = 5000
        end
        
        Wait(timeDistance)
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- UPDATE STATUS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("festivalaleluia_gift:UpdateStatus")
AddEventHandler("festivalaleluia_gift:UpdateStatus", function(claimed)
    alreadyClaimed = claimed
end)

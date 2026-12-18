RegisterNetEvent("snt/teleportPlayer")
AddEventHandler("snt/teleportPlayer",function(coords)
    _safeTeleport(coords)
end)
_safeTeleport = function(coords)
    if type(coords) == "table" then
        if #coords >= 3 then
            local x,y,z,h = table.unpack(coords)
            if not h then h = 0.0 end
            FreezeEntityPosition(PlayerPedId(),true)
            DoScreenFadeOut(600)
            Citizen.Wait(1000)
            SetEntityCoords(PlayerPedId(),x,y,z)
            SetEntityHeading(PlayerPedId(),h)
            while not HasCollisionLoadedAroundEntity(PlayerPedId()) do
                RequestCollisionAtCoord(x,y,z)
                Citizen.Wait(20)
            end
            FreezeEntityPosition(PlayerPedId(),false)
            DoScreenFadeIn(600)
            return true
        end
    end
    print("snt/teleportPlayer -> NOT_TELEPORTED -> INVALID_COORDS")
end
exports("_safeTeleport",_safeTeleport)

Citizen.CreateThread(function()
    LocalPlayer.state._isConnected = true
end)

local _isConnected = true 

function _connectionVerifier()
    FreezeEntityPosition(PlayerPedId(),not _isConnected)
    SetPlayerControl(PlayerId(),_isConnected)
    LocalPlayer.state.inventoryBlocked = not _isConnected
    LocalPlayer.state.animBlocked = not _isConnected
end

RegisterNUICallback("connectionChanged",function(data,cb) 
    _isConnected = data.hasConnection
    LocalPlayer.state._isConnected = data.hasConnection
    TriggerEvent("connectionChanged",_isConnected)
    _connectionVerifier()
    cb(true)
end)


-----------------------------------------------------------------------------------------------------------------------------------------
-- SOUNDS:URL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("sounds:Url")
AddEventHandler("sounds:Url",function(url,volume)
    if url ~= nil then
	    SendNUIMessage({ action = "playSoundUrl", url = url, volume = (volume and volume or 0.5) })
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- VIDEO:URL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("video:Url")
AddEventHandler("video:Url",function(url,volume)
    if url ~= nil then
	    SendNUIMessage({ action = "playVideoUrl", url = url, volume = (volume and volume or 1.0) })
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- VIDEO:STOP
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("video:Stop")
AddEventHandler("video:Stop",function()
    SendNUIMessage({ action = "stopVideo" })
end)

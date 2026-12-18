-- local convarInt = 200
-- local onlinePlayers = 0
-- local crowdDensity = 1.0
-- local trafficDensity = 0.0
-- local crowdScaling = true
-- local crowdDensitivity = true
-- local trafficDensitivity = true
-- local trafficScaling = true
-- local nCrowd = crowdDensity - (onlinePlayers / convarInt / (2 / crowdDensity))

-- if trafficDensitivity then
--     local nTraff = trafficDensity - ( onlinePlayers / convarInt / ( 0 / trafficDensity ) )
-- end


-- if trafficDensitivity or crowdDensitivity then
--     Citizen.CreateThread(function()
--         while true do
--             Citizen.Wait(20000)
--             local coords = GetEntityCoords(GetPlayerPed(-1),false)
--             if coords["z"] < -100.0 then
--                 if crowdDensitivity then 
--                     nCrowd = 0.5
--                 end

--                 if trafficDensitivity then
--                     nTraff = 0.0 
--                 end
--             else
--                 if trafficDensity or crowdDensitivity then
--                     if crowdScaling or trafficScaling then
--                         onlinePlayers = math.max(1, #GetActivePlayers())

--                         if crowdDensitivity then
--                             nCrowd = crowdDensity - (onlinePlayers / convarInt / (2 / crowdDensity))
--                         end

--                         if trafficDensitivity then
--                             nTraff = trafficDensity - (onlinePlayers / convarInt / (2 / trafficDensity))
--                         end
--                     end
--                 end
--             end
--         end
--     end)
-- end

-- Citizen.CreateThread(function()
--     while true do
--         Wait(1)

--         if crowdDensitivity then 
--             if crowdScaling then
--                 SetPedDensityMultiplierThisFrame(nCrowd)  
--                 SetScenarioPedDensityMultiplierThisFrame(nCrowd,nCrowd)
--             else 
--                 SetPedDensityMultiplierThisFrame(crowdDensity)
--                 SetScenarioPedDensityMultiplierThisFrame(crowdDensity,crowdDensity)
--             end
--         end

--         SetVehicleDensityMultiplierThisFrame(0.0)
--         SetRandomVehicleDensityMultiplierThisFrame(0.0)
--         SetParkedVehicleDensityMultiplierThisFrame(0.0)
--     end
-- end)
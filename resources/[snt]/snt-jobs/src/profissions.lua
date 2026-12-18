------------------------------------------------------------------------------------------------------------------------  
-- # KeyMapping: controle para encerrar os empregos.
------------------------------------------------------------------------------------------------------------------------  
RegisterKeyMapping("@snt/jobs-center/endJob","Encerrar um emprego","keyboard","F7")


------------------------------------------------------------------------------------------------------------------------  
-- # generalThread = thread para gerar blips : markers.
------------------------------------------------------------------------------------------------------------------------  

CreateThread(function()

    local blip = jobsAgencies.blip
    for k,v in pairs(jobsAgencies.coords) do
        local x,y,z,h = table.unpack(v)
        if blip.show then
            local _blip = AddBlipForCoord(x,y,z)
            SetBlipSprite(_blip,blip.id)
            SetBlipColour(_blip,blip.color)
            SetBlipScale(_blip,blip.size)
            SetBlipAsShortRange(_blip,true)
            BeginTextCommandSetBlipName("STRING")
            AddTextComponentString(blip.name)
            EndTextCommandSetBlipName(_blip)
        end

        -- # Target Example
        --[[
        exports["kush_target"]:AddCircleZone("jobsCenter-"..k,vector3(x,y,z),2.0,{ name = "jobsCenter-"..k, heading = 3374176 },{
            systemId = k,
            distance = 1.5,
            interactions = {
                {
                    event = "snt/jobsCenter/openAgency",
                    label = "Acessar Agência",
                    tunnel = "client"
                }
            }
        })
        --]]

    end


    while true do

        local sleep = 2000
        local pX,pY,pZ = table.unpack(GetEntityCoords(PlayerPedId()))

        for k,v in pairs(jobsAgencies.coords) do
            local sX,sY,sZ = table.unpack(v)
            local d = Vdist(pX,pY,pZ,sX,sY,sZ)
            if d <= 7 then
                sleep = 3
                if d <= 2 and not jobsCenterOpen then
                    draw3dtext(sX,sY,sZ-0.3,"💼")
                    if IsControlJustPressed(0,38) then
                        TriggerEvent("snt/jobsCenter/openAgency")
                    end
                end
            end
        end

        Wait(sleep)

    end

end)

------------------------------------------------------------------------------------------------------------------------  
-- # jobThread = lógica dos empregos.
------------------------------------------------------------------------------------------------------------------------  

--[[
    ## EMPREGOS EXCLUSIVOS ##
    Em jobThread, é possível criar qualquer emprego que você imaginar e adicioná-lô à agência de empregos através da config (cfg.lua)
    Não daremos suporte para bugs ou erros ocasionados por má programação/desenvolvimento neste arquivo.
    Portanto: certifique-se de que sabe o que está fazendo ou contrate quem saiba.
--]]

local fishingAreaTimer = false

local carryingMoneyBag = false

local drawedEntities = {}

jobThread = function(jobId)


    local ped = PlayerPedId()
    local playerId = PlayerId()

    local jobStep = 0
    local jobData = {}
    local jobActionCd = false

    _jobRouteName = nil

    if jobId == "minerador" then

        jobData.requiredVehicle = GetHashKey("tiptruck")

        jobData.minerPoints = {
            {2922.18,2801.39,41.7,295.03},
            {2968.34,2800.08,41.3,203.89},
            {2973.69,2780.88,38.8,150.76},
            {2959.5,2771.57,40.75,129.96},
            {2930.05,2763.53,44.27,288.3},
            {2934.77,2784.04,40.21,72.76},
            {2919.26,2785.31,44.03,71.85},
            {2922.18,2801.39,41.7,295.03},
            {2937.14,2813.04,43.08,322.39},
            {2948.57,2796.8,40.81,207.01},
            {2958.63,2782.58,40.7,215.38},
            {2957.76,2819.71,42.63,97.24}
        }

        jobData.currentMinerPointIndex = 1
        jobData.currentMinerPoint = jobData.minerPoints[jobData.currentMinerPointIndex]

        local nearpoint = false

        CreateThread(function()

            while LocalPlayer.state.currentJob and LocalPlayer.state.currentJob == jobId do

                local sleep = 500

                if jobStep == 0 then

                    sleep = 1500
                    createJobRoute("[EMPREGO] Central",351,43,{1065.33,-1978.31,31.02})
                    setJobTip("Vá até a <b>Central de Mineradores</b> para conseguir um caminhão.")
                    if IsPedInAnyVehicle(ped,true) then
                        local vehicle = GetVehiclePedIsIn(ped,true)
                        if GetEntityModel(vehicle) == jobData.requiredVehicle then
                            jobStep = 1
                        end
                    end

                elseif jobStep == 1 then

                    sleep = 500
                    createJobRoute("[EMPREGO] Mineradora",351,43,{2956.09,2746.1,43.53})
                    setJobTip("Vá até a <b>Mineradora</b> para iniciar a mineração.")
                    Wait(5000)
                    if IsPedInAnyVehicle(ped,true) then
                        local vehicle = GetVehiclePedIsIn(ped,true)
                        if GetEntityModel(vehicle) ~= jobData.requiredVehicle then
                            endCurrentJob()
                            TriggerEvent("Notify","negado","Você não pode utilizar um veículo próprio neste emprego.",5000)
                        end
                    end
                    if getDistanceFrom({2956.09,2746.1,43.53}) <= 25 then
                        jobStep = 2
                    end

                elseif jobStep == 2 then

                    sleep = 500
                    createJobRoute(nil)
                    setJobTip("Inicie a <b>mineração</b>, seguindo os locais designados.")
                    Wait(5000)
                    jobStep = 3

                elseif jobStep == 3 then

                    if not nearpoint then
                        setJobTip("Localize o <b>ponto de mineração</b>.")
                    end
                    sleep = 500
                    local minerPointDistance = getDistanceFrom(jobData.currentMinerPoint)
                    print('Ponto de mineração atual: '..jobData.currentMinerPointIndex..' / '..#jobData.minerPoints..' - Distância: '..minerPointDistance)
                    if minerPointDistance <= 200 then
                        sleep = 3
                        DrawMarker(21,jobData.currentMinerPoint[1],jobData.currentMinerPoint[2],jobData.currentMinerPoint[3],0,0,0,180.0,0,0,0.6,0.6,0.6,70,199,121,250,1,0,0,1)
                        if minerPointDistance <= 1.5 then
                            nearpoint = true
                            setJobTip("Pressione <b>[E]</b> para minerar.")
                            if IsControlJustReleased(0,38) then
                                if not jobActionCd then
                                    jobData.currentMinerPointIndex = jobData.currentMinerPointIndex % #jobData.minerPoints + 1
                                    jobData.currentMinerPoint = jobData.minerPoints[jobData.currentMinerPointIndex]
                                    jobActionCd = true
                                    local tool = loadModel("prop_tool_jackham")
                                    if loadAnimDictionary("amb@world_human_const_drill@male@drill@base") and tool then
                                        ClearPedTasks(ped)
                                        ClearPedSecondaryTask(ped)
                                        TriggerEvent("snt/animations/setBlocked",true)
                                        TriggerEvent("snt/inventory/setBlocked",true)
                                        SetCurrentPedWeapon(ped,GetHashKey("WEAPON_UNNARMED"),true)
                                        Wait(50)
                                        TaskPlayAnim(ped,"amb@world_human_const_drill@male@drill@base","base",2.0,2.0,1.0,15,1,0,0,0)
                                        local toolCoords = GetOffsetFromEntityInWorldCoords(ped,0.0,0.0,-5.0)
                                        tool = CreateObject(tool,toolCoords.x,toolCoords.y,toolCoords.z,true,true,true)
                                        SetEntityCollision(tool,false,false)
                                        AttachEntityToEntity(tool,ped,GetPedBoneIndex(ped,28422),0.0,0.0,0.0,0.0,0.0,0.0,false,false,false,false,2,true)
                                    end
                                    Wait(8000)
                                    ClearPedTasks(ped)
                                    if tool and DoesEntityExist(tool) then
                                        DetachEntity(tool)
                                        DeleteObject(tool)
                                    end
                                    jobCollectAction()
                                    SetTimeout(2000,function()
                                        TriggerEvent("snt/animations/setBlocked",false)
                                        TriggerEvent("snt/inventory/setBlocked",false)
                                        jobActionCd = false
                                    end)
                                end
                            end
                        else
                            nearpoint = false
                        end
                    end

                end

                Wait(sleep)

            end

        end)

    elseif jobId == "motorista" then

        jobData.requiredVehicle = GetHashKey("bus")

        jobData.routePoints = {
            {425.19,-562.94,28.66,325.99},
            {861.06,97.93,69.54,325.99},
            {1533.67,872.05,77.22,334.49},
            {1719.74,1513.56,84.77,351.5},
            {1987.11,2507.08,54.56,325.99},
            {2399.78,2925.05,49.27,36.86},
            {2299.98,3083.58,47.21,14.18},
            {2114.81,3273.84,46.05,73.71},
            {1922.02,3251.36,45.63,110.56},
            {1666.75,3570.47,35.5,25.52},
            {1768.24,3761.57,33.83,300.48},
            {1943.95,3734.22,32.35,209.77},
            {2369.2,3889.1,35.49,308.98},
            {2489.07,4475.81,35.06,2.84},
            {2201.33,4834.04,44.85,351.5},
            {2379.58,5117.81,47.42,323.15},
            {2594.6,5306.81,44.58,14.18},
            {2024.83,6180.19,47.97,31.19},
            {1084.71,6496.11,21.05,90.71},
            {217.31,6570.56,31.9,102.05},
            {-1382.26,5106.41,61.22,121.89},
            {-2026.6,4499.91,57.04,133.23},
            {-2464.76,3775.85,19.23,164.41},
            {-2672.51,2535.31,16.66,170.08},
            {-2730.84,2282.31,19.56,147.41},
            {-3023.07,1450.37,26.5,141.74},
            {-3136.8,838.44,16.26,209.77},
            {-2998.53,559.18,17.64,189.93},
            {-2888.94,61.5,14.0,252.29},
            {-2218.28,-354.94,13.26,263.63}
        }

        jobData.currentRoutePoint = 1

        local nearpoint = false

        CreateThread(function()

            while LocalPlayer.state.currentJob and LocalPlayer.state.currentJob == jobId do

                local sleep = 500

                if jobStep == 0 then

                    sleep = 1500
                    createJobRoute("[EMPREGO] Central",351,43,{457.52,-599.04,28.5,102.84})
                    setJobTip("Vá até a <b>Central de Motoristas</b> para conseguir um ônibus.")
                    if IsPedInAnyVehicle(ped,true) then
                        local vehicle = GetVehiclePedIsIn(ped,true)
                        if GetEntityModel(vehicle) == jobData.requiredVehicle then
                            jobStep = 1
                        end
                    end

                elseif jobStep == 1 then

                    sleep = 500
                    setJobTip("Agora, basta seguir a rota de <b>Pontos de Parada</b>.")
                    createJobRoute("[EMPREGO] Parada #"..jobData.currentRoutePoint,126,43,jobData.routePoints[jobData.currentRoutePoint])
                    Wait(10000)
                    jobStep = 2

                elseif jobStep == 2 then

                    sleep = 500
                    if not nearpoint then
                        setJobTip("Siga para o próximo <b>Ponto de Parada</b>.")
                    end
                    if IsPedInAnyVehicle(ped) then
                        local distanceFromPoint = getDistanceFrom(jobData.routePoints[jobData.currentRoutePoint])
                        local currentVehicle = GetVehiclePedIsIn(ped)
                        if GetEntityModel(currentVehicle) ~= jobData.requiredVehicle then
                            endCurrentJob()
                            TriggerEvent("Notify","negado","Você não pode utilizar um veículo próprio neste emprego.",5000)
                        end
                        nearpoint = false
                        if distanceFromPoint <= 50 then
                            sleep = 3
                            DrawMarker(20,jobData.routePoints[jobData.currentRoutePoint][1],jobData.routePoints[jobData.currentRoutePoint][2],jobData.routePoints[jobData.currentRoutePoint][3],0,0,0,180.0,0,0,2.6,2.6,2.6,70,199,121,100,1,0,0,1)
                            if distanceFromPoint <= 7 and not jobActionCd then
                                nearpoint = true
                                setJobTip("Pressione <b>[E]</b> parar concluir a parada.")
                                if IsControlJustPressed(0,38) then
                                    jobActionCd = true
                                    jobData.currentRoutePoint = jobData.currentRoutePoint + 1
                                    if jobData.currentRoutePoint > #jobData.routePoints then
                                        jobData.currentRoutePoint = 1
                                    end
                                    jobCollectAction()
                                    SetTimeout(2000,function()
                                        createJobRoute("[EMPREGO] Parada #"..jobData.currentRoutePoint,126,43,jobData.routePoints[jobData.currentRoutePoint])
                                        jobActionCd = false
                                    end)
                                end
                            else
                                nearpoint = false
                            end
                        end
                    end

                end

                Wait(sleep)

            end

        end)

elseif jobId == "pescador" then

    jobData.requiredVehicle = GetHashKey("dinghy3")

    jobData.fishingAreas = {
        {-1658.41,5184.73,-0.31,312.39},
        {-1605.26,5534.02,-0.65,289.6},
        {-1841.82,4635.83,-0.47,297.6},
        {-1894.44,5554.99,0.0,294.17},
        {-2065.25,5162.11,-0.35,218.9},
        {-1748.32,4501.72,-0.47,60.71},
        {-1658.92,4484.09,-0.95,37.87},
        {-1596.76,4382.01,-0.34,200.79}
    }

    jobData.currentFishingArea =  jobData.fishingAreas[math.random(#jobData.fishingAreas)]

    function hasFishingItems()
        local hasRod = false
        local hasWorm = false

        local items = vRP.getInventoryItemList()
        
        for _, item in pairs(items) do
            if item.name == "fishingrod" and item.amount > 0 then
                hasRod = true
            elseif item.name == "worm" and item.amount > 0 then
                hasWorm = true
            end
        end

        return hasRod, hasWorm
    end

    CreateThread(function()
        while LocalPlayer.state.currentJob and LocalPlayer.state.currentJob == jobId do

            local sleep = 500

            if jobStep == 0 then
                sleep = 1500
                createJobRoute("[EMPREGO] Porto",351,43,{-1605.19,5257.5,2.08,350.29})
                setJobTip("Vá até o <b>Porto da Pescaria</b> para conseguir um barco.")

                if IsPedInAnyVehicle(ped,true) then
                    local vehicle = GetVehiclePedIsIn(ped,true)
                    if GetEntityModel(vehicle) == jobData.requiredVehicle then
                        jobStep = 1
                    end
                end

            elseif jobStep == 1 then
                sleep = 500
                setJobTip("A <b>Zona de Pesca</b> foi marcada em seu GPS. Navegue até lá para iniciar a pescaria. <b>Lembre-se</b> de levar vara & isca.")
                createJobRoute("[EMPREGO] Zona #"..GetGameTimer(),161,43,jobData.currentFishingArea)
                Wait(10000)
                jobStep = 2

            elseif jobStep == 2 then
                sleep = 500

                if not fishingAreaTimer then
                    fishingAreaTimer = GetGameTimer() + 120000
                elseif fishingAreaTimer <= GetGameTimer() then
                    jobData.currentFishingArea =  jobData.fishingAreas[math.random(#jobData.fishingAreas)]
                    createJobRoute("[EMPREGO] Zona #"..GetGameTimer(),161,43,jobData.currentFishingArea)
                    fishingAreaTimer = false
                    TriggerEvent("Notify","aviso","A zona de pesca mudou.",5000)
                end

                local distanceFromPoint = getDistanceFrom(jobData.currentFishingArea)
                if IsPedInAnyVehicle(ped) then
                    local currentVehicle = GetVehiclePedIsIn(ped)
                    if GetEntityModel(currentVehicle) ~= jobData.requiredVehicle then
                        endCurrentJob()
                        TriggerEvent("Notify","negado","Você não pode utilizar um veículo próprio neste emprego.",5000)
                    end
                end
                if distanceFromPoint <= 100 then
                    setJobTip("Pressione <b>[E]</b> para pescar.")
                    sleep = 3
                    if IsControlJustPressed(0,38) and not IsPedSittingInAnyVehicle(ped) and not IsPedSwimming(ped) and not IsPedSwimmingUnderWater(ped) then
                        local hasRod, hasWorm = hasFishingItems()
                        if hasRod and hasWorm then
                            if not jobActionCd and not LocalPlayer.state.animBlocked then
                                jobActionCd = true
                                jobCollectAction()
                                SetTimeout(2000,function()
                                    jobActionCd = false
                                end)
                            end
                        else
                            TriggerEvent("Notify","negado","Você precisa de uma vara de pesca e uma minhoca para pescar.",5000)
                        end
                    end
                else
                    setJobTip("A <b>Zona de Pesca</b> foi marcada em seu GPS. Navegue até lá para iniciar a pescaria. <b>Lembre-se</b> de levar vara & isca.")
                    Wait(3000)
                end

            end

            Wait(sleep)
        end
    end)

    elseif jobId == "lixeiro" then

        jobData.requiredVehicle = GetHashKey("trash2")

        jobData.dumpstersModels = { [218085040] = 1, [666561306] = 1, [1511880420] = 1, [682791951] = 1, [-58485588] = 1, [-206690185] = 1 }
        jobData.nearDumpsters = {}
        jobData.dumpstersCollected = {}
        jobData.currentDumpster = nil

        SetEntityDrawOutlineColor(144,252,3,255)

        local neardump = false

        CreateThread(function()

            while LocalPlayer.state.currentJob and LocalPlayer.state.currentJob == jobId do

                
                if jobStep == 1 then
                    
                    local gameTimer = GetGameTimer()
                    
                    if IsPedInAnyVehicle(ped) then
                        local vehicle = GetVehiclePedIsIn(ped)
                        if vehicle and GetEntityModel(vehicle) ~= jobData.requiredVehicle then
                            endCurrentJob()
                            TriggerEvent("Notify","negado","Você não pode utilizar um veículo próprio neste emprego.",5000)
                            return
                        end
                    end

                    for _,object in pairs(GetGamePool("CObject")) do
                        if jobData.dumpstersModels[GetEntityModel(object)] ~= nil and jobData.nearDumpsters[object] == nil then
                            jobData.nearDumpsters[object] = true
                        end
                    end
    
                    for object,data in pairs(jobData.nearDumpsters) do
                        if object and DoesEntityExist(object) and jobData.dumpstersModels[GetEntityModel(object)] ~= nil then
                            local dist = #(GetEntityCoords(object) - GetEntityCoords(ped))
                            FreezeEntityPosition(object,true)
                            if dist <= 100 and not jobData.dumpstersCollected[GetEntityCoords(object)] then
                                SetEntityDrawOutline(object,true)
                                drawedEntities[object] = true
                            else
                                SetEntityDrawOutline(object,false)
                                drawedEntities[object] = nil
                            end
                        else
                            jobData.nearDumpsters[object] = nil
                        end
                    end

                    for coords,timer in pairs(jobData.dumpstersCollected) do
                        if timer <= GetGameTimer() then
                            jobData.dumpstersCollected[coords] = nil
                        end
                    end

                end

                Wait(3000)

            end

        end)

        CreateThread(function()

            while LocalPlayer.state.currentJob and LocalPlayer.state.currentJob == jobId do

                local sleep = 500
    
                if jobStep == 0 then
    
                    sleep = 1500
                    createJobRoute("[EMPREGO] Central",351,61,{-329.27,-1525.74,27.54,76.4})
                    setJobTip("Vá até a <b>Central de Reciclagem</b> para conseguir um caminhão.")
                    if IsPedInAnyVehicle(ped,true) then
                        local vehicle = GetVehiclePedIsIn(ped,true)
                        if GetEntityModel(vehicle) == jobData.requiredVehicle and getDistanceFrom({-329.27,-1525.74,27.54,76.4}) <= 40 then
                            jobStep = 1
                        end
                    end
    
                elseif jobStep == 1 then
    
                    createJobRoute()
                    sleep = 500
                    if not neardump then
                        setJobTip("Realize a limpeza da cidade, <b>procurando lixeiras</b> e coletando seu conteúdo.")
                    end
                    if not IsPedInAnyVehicle(ped) then

                        sleep = 3

                        neardump = false

                        for object,data in pairs(jobData.nearDumpsters) do
                            if object and DoesEntityExist(object) and jobData.dumpstersModels[GetEntityModel(object)] ~= nil then
                                neardump = true
                                setJobTip("Pressione <b>[E]</b> para coletar o lixo.")
                                local dist = #(GetEntityCoords(object) - GetEntityCoords(ped))
                                if jobData.dumpstersCollected[GetEntityCoords(object)] == nil and dist <= 1.8 then
                                    if IsControlJustPressed(0,38) and not trashBag and not jobActionCd then
                                        jobData.currentDumpster = object
                                        carryTrashBag(object)
                                    end
                                end
                            end
                        end

                        if IsControlJustPressed(0,38) and trashBag then
                            local lastVehicle = GetVehiclePedIsIn(ped,true)
                            if lastVehicle and GetEntityModel(lastVehicle) == jobData.requiredVehicle and DoesEntityExist(lastVehicle) then
                                local vehicleDeposit = GetWorldPositionOfEntityBone(lastVehicle,GetEntityBoneIndexByName(lastVehicle,"platelight"));
                                local dist = #(GetEntityCoords(ped)-vehicleDeposit)
                                if dist <= 2.5 and not jobActionCd then
                                    neardump = true
                                    setJobTip("Pressione <b>[E]</b> para depositar o lixo.")
                                    jobActionCd = true
                                    if jobData.currentDumpster ~= nil then
                                        jobData.dumpstersCollected[GetEntityCoords(jobData.currentDumpster)] = GetGameTimer() + 180000
                                        jobCollectAction()
                                    end
                                    carryTrashBag()
                                    SetTimeout(2000,function()
                                        jobActionCd = false
                                    end)
                                else
                                    TriggerEvent("Notify","negado","Longe demais do depósito do caminhão.",5000)
                                end

                            else
                                endCurrentJob()
                                TriggerEvent("Notify","negado","Caminhão não encontrado.",5000)
                            end
                        end

                    end
                    
                end
    
                Wait(sleep)
    
            end

        end)
        
        while LocalPlayer.state.currentJob and LocalPlayer.state.currentJob == jobId do

            local sleep = 500

            if jobStep == 0 then

                sleep = 1500
                
                if IsPedInAnyVehicle(ped,true) then
                    local vehicle = GetVehiclePedIsIn(ped,true)
                    if GetEntityModel(vehicle) == jobData.requiredVehicle then
                        jobStep = 1
                    end
                end

            elseif jobStep == 1 then

                createJobRoute()
                sleep = 500
                local model,dumpster = isPedNearToModel(jobData.dumpModels,2) 
                if not IsPedInAnyVehicle(ped) and (model or trashBag) then
                    sleep = 3
                    
                end
                
            end

            Wait(sleep)

        end

    elseif jobId == "agricultor-trigo" then

        jobData.requiredVehicle = GetHashKey("tractor2")

        jobData.crops = {
            { 742.66, 6455.79, 31.22 },
            { 721.29, 6458.21, 30.61 },
            { 697.23, 6459.12, 30.45 },
            { 663.92, 6458.82, 31.11 },
            { 638.47, 6460.14, 30.1 },
            { 616.33, 6460.66, 29.48 },
            { 618.08, 6466.09, 29.35 },
            { 641.36, 6465.44, 29.96 },
            { 668.1, 6464.63, 30.32 },
            { 697.21, 6463.57, 30.26 },
            { 717.04, 6464.02, 30.05 },
            { 742.65, 6462.81, 30.57 },
            { 745.55, 6467.84, 29.48 },
            { 737.28, 6468.04, 29.72 },
            { 722.61, 6468.52, 29.4 },
            { 701.68, 6469.3, 29.89 },
            { 682.47, 6469.42, 29.89 },
            { 658.48, 6470.54, 30.08 },
            { 640.01, 6471.62, 30.08 },
            { 618.7, 6472.49, 29.54 },
            { 619.75, 6479.12, 29.94 },
            { 637.81, 6478.88, 30.27 },
            { 667.19, 6478.44, 29.81 },
            { 689.23, 6478.0, 29.24 },
            { 723.73, 6477.63, 28.45 },
            { 710.99, 6483.82, 28.33 },
            { 686.89, 6483.79, 29.03 },
            { 667.23, 6484.33, 29.39 },
            { 651.63, 6484.91, 29.68 },
            { 618.79, 6486.08, 29.75 },
            { 616.39, 6498.6, 28.99 },
            { 632.78, 6499.69, 29.03 },
        }

        jobData.currentCrop = 1
       
        local nearcrop = false
        
        while LocalPlayer.state.currentJob and LocalPlayer.state.currentJob == jobId do

            local sleep = 500

            if jobStep == 0 then

                sleep = 1500
                createJobRoute("[EMPREGO] Fazenda",351,43,{749.12,6457.5,31.61,294.88})
                setJobTip("Vá até a <b>Fazenda</b> e consiga um <b>trator</b> para trabalhar.")
                if IsPedInAnyVehicle(ped,true) then
                    local vehicle = GetVehiclePedIsIn(ped,true)
                    if GetEntityModel(vehicle) == jobData.requiredVehicle and getDistanceFrom({749.12,6457.5,31.61,294.88}) <= 15 then
                        createJobRoute()
                        jobStep = 1
                        setJobTip("Agora, basta seguir a rota de <b>colheta</b> para coletar os <b>trigos</b>.")
                        Wait(10000)
                        createJobRoute("[EMPREGO] Área #"..jobData.currentCrop,68,43,jobData.crops[jobData.currentCrop])
                    end
                end

            elseif jobStep == 1 then

                sleep = 500
                if not nearcrop then
                    setJobTip("Siga a rota de coleta para obter os <b>trigos</b>. Você pode vende-lôs a qualquer momento na <b>Cabana do Agricultor</b>!")
                end
                if IsPedInAnyVehicle(ped) then
                    local distanceFromPoint = getDistanceFrom(jobData.crops[jobData.currentCrop])
                    local currentVehicle = GetVehiclePedIsIn(ped)
                    if GetEntityModel(currentVehicle) ~= jobData.requiredVehicle then
                        endCurrentJob()
                        TriggerEvent("Notify","negado","Você não pode utilizar um veículo próprio neste emprego.",5000)
                        return
                    end
                    if distanceFromPoint <= 50 then
                        sleep = 3
                        DrawMarker(20,jobData.crops[jobData.currentCrop][1],jobData.crops[jobData.currentCrop][2],jobData.crops[jobData.currentCrop][3],0,0,0,180.0,0,0,1.6,1.6,1.6,70,199,121,100,1,0,0,1)
                        if distanceFromPoint <= 4 and not jobActionCd then
                            nearcrop = true
                            setJobTip("Pressione <b>[E]</b> para lavrar a área.")
                            if IsControlJustPressed(0,38) then
                                SetPlayerControl(playerId,false)
                                jobActionCd = true
                                jobData.currentCrop = jobData.currentCrop + 1
                                if jobData.currentCrop > #jobData.crops then
                                    jobData.currentCrop = 1
                                end
                                createProgressBar(5000)
                                SetTimeout(5000,function()
                                    SetPlayerControl(playerId,true)
                                    TriggerEvent("Notify","sucesso","Área lavrada. Prossiga!",3000)
                                    jobCollectAction()
                                    SetTimeout(500,function()
                                        createJobRoute("[EMPREGO] Área #"..jobData.currentCrop,68,43,jobData.crops[jobData.currentCrop])
                                        jobActionCd = false
                                    end)
                                end)
                            end
                        else
                            nearcrop = false
                        end
                    end
                end

            end

            Wait(sleep)

        end

    elseif jobId == "lenhador" then

        jobData.hatchets = {
            [GetHashKey("WEAPON_HATCHET")] = 10000,
            [GetHashKey("WEAPON_BATTLEAXE")] = 15000,
            [GetHashKey("WEAPON_STONE_HATCHET")] = 20000
        }

        jobData.trees = {
            { point = {-1555.36,4471.77,19.3,188.81} },
            { point = {-1551.0,4472.43,19.47,255.43} },
            { point = {-1550.56,4468.44,19.15,218.59} },
            { point = {-1556.53,4466.95,18.75,86.88} },
            { point = {-1554.42,4462.65,17.75,127.83} },
            { point = {-1550.95,4462.16,17.93,153.24} },
            { point = {-1542.01,4469.78,19.05,315.51} },
            { point = {-1547.43,4450.27,13.79,208.3} },
            { point = {-1543.54,4452.16,14.47,208.56} },
            { point = {-1541.32,4452.19,14.41,213.89} },
            { point = {-1558.9,4446.11,11.38,125.3} },
            { point = {-1560.85,4448.17,11.94,106.7} },
            { point = {-1557.05,4441.37,10.08,198.97} },
            { point = {-1561.68,4435.07,8.82,156.66} },
            { point = {-1571.38,4434.54,8.22,100.69} },
            { point = {-1572.71,4426.74,6.88,169.19} },
            { point = {-1562.3,4429.75,8.02,267.61} },
            { point = {-1549.61,4436.02,10.26,256.5} },
            { point = {-1547.91,4429.62,8.43,208.58} },
            { point = {-1550.19,4428.71,8.03,185.16} },
            { point = {-1553.47,4416.15,2.98,191.02} },
            { point = {-1557.43,4412.3,2.37,228.76} },
            { point = {-1544.12,4440.03,11.23,209.01} },
            { point = {-1541.13,4439.43,10.65,223.36} },
            { point = {-1535.53,4454.72,14.53,293.58} },
            { point = {-1541.06,4469.37,18.91,18.2} },
            { point = {-1534.7,4469.71,18.21,269.7} },
            { point = {-1526.06,4462.12,15.04,217.8} },
            { point = {-1527.47,4454.62,12.62,196.56} },
            { point = {-1529.11,4452.28,12.22,175.14} },
            { point = {-1533.11,4450.84,12.65,124.54} },
            { point = {-1531.81,4447.54,11.2,198.37} },
            { point = {-1529.24,4447.65,10.6,259.69} },
            { point = {-1529.35,4444.03,9.23,172.69} },
            { point = {-1525.19,4444.83,8.74,281.73} },
            { point = {-1516.7,4445.7,10.39,278.22} },
            { point = {-1515.06,4453.46,10.67,300.58} },
            { point = {-1511.88,4447.48,11.52,206.43} },
            { point = {-1508.51,4447.63,12.81,220.42} },
            { point = {-1499.04,4454.3,13.04,307.9} },
            { point = {-1516.75,4457.83,11.39,169.09} },
            { point = {-1498.84,4455.64,12.5,215.05} },
            { point = {-1499.73,4452.21,14.04,151.46} },
            { point = {-1494.17,4448.02,17.03,228.9} },
            { point = {-1496.41,4444.27,17.03,154.16} },
            { point = {-1497.82,4438.06,17.39,159.75} },
            { point = {-1502.86,4432.15,16.26,158.15} },
            { point = {-1507.62,4425.56,14.27,137.86} },
            { point = {-1513.82,4426.12,12.98,92.77} },
            { point = {-1526.75,4416.89,11.75,120.43} },
            { point = {-1537.02,4415.29,9.26,65.79} },
            { point = {-1546.74,4408.78,7.12,114.28} },
            { point = {-1549.16,4395.55,6.94,174.57} },
            { point = {-1545.14,4392.31,7.26,218.99} },
            { point = {-1532.23,4407.68,12.67,130.72} },
            { point = {-1518.76,4405.52,17.21,244.74} },
            { point = {-1508.56,4393.65,19.19,240.08} },
            { point = {-1490.69,4412.85,21.46,334.68} },
            { point = {-1483.21,4421.11,22.2,278.11} },
            { point = {-1482.45,4429.75,21.9,224.4} },
            { point = {-1474.65,4438.0,20.31,340.11} },
            { point = {-1471.88,4437.16,20.41,249.49} },
            { point = {-1468.99,4438.77,20.42,264.89} },
            { point = {-1463.97,4443.22,19.99,82.69} },
            { point = {-1463.44,4452.69,17.12,3.67} },
        }

        local neartree = false

        while LocalPlayer.state.currentJob and LocalPlayer.state.currentJob == jobId do

            local sleep = 500

            if jobStep == 0 then

                sleep = 1500
                createJobRoute("[EMPREGO] Floresta",351,43,{-1557.13,4482.63,19.96,213.67})
                setJobTip("Pegue seu <b>machado</b> e vá até a <b>Floresta</b> para iniciar o trabalho.")
                if getDistanceFrom({-1557.13,4482.63,19.96,213.67}) <= 40 then
                    createJobRoute()
                    jobStep = 1
                    Wait(2000)
                end
                
            elseif jobStep == 1 then
                
                if getDistanceFrom({-1557.13,4482.63,19.96,213.67}) > 100 then
                    jobStep = 0
                    Wait(500)
                end

                if not neartree then
                    setJobTip("Realize a coleta de <b>madeira</b> cortando as <b>árvores indicadas</b>.")
                end
                
                local pX,pY,pZ = table.unpack(GetEntityCoords(ped))

                sleep = 3
                
                local gameTimer = GetGameTimer()

                neartree = false 

                for id,tree in pairs(jobData.trees) do
                    local dist = Vdist(tree.point[1],tree.point[2],tree.point[3],pX,pY,pZ)
                    if dist <= 50 and not tree.timer or (tree.timer and tree.timer <= gameTimer) then
                        DrawMarker(20,tree.point[1],tree.point[2],tree.point[3]-0.5,0,0,0,180.0,0,0,0.6,0.6,0.6,70,199,121,100,1,0,0,1) 
                        if dist <= 2 then
                            setJobTip("Pressione <b>[E]</b> para cortar a árvore.")
                            neartree = true 
                            if IsControlJustPressed(0,38) and not jobActionCd then
                                jobActionCd = true
                                local hatchetTimer = jobData.hatchets[GetSelectedPedWeapon(ped)] or false
                                if hatchetTimer then
                                    lockPlayerActions(true)
                                    SetEntityHeading(ped,tree.point[4])
                                    FreezeEntityPosition(PlayerPedId(),true)
                                    if loadAnimDictionary("melee@hatchet@streamed_core") then
                                        ClearPedTasks(ped)
                                        ClearPedSecondaryTask(ped)
                                        Wait(50)
                                        TaskPlayAnim(ped,"melee@hatchet@streamed_core","plyr_front_takedown_b",2.0,2.0,1.0,15,1,0,0,0)
                                    end
                                    createProgressBar(hatchetTimer)
                                    SetTimeout(hatchetTimer,function()
                                        jobData.trees[id].timer = GetGameTimer() + 60000
                                        ClearPedTasks(ped)
                                        lockPlayerActions(false)
                                        jobCollectAction()
                                        FreezeEntityPosition(PlayerPedId(),false)
                                        SetTimeout(2000,function()
                                            jobActionCd = false
                                        end)
                                    end)
                                else
                                    TriggerEvent("Notify","negado","Você deve possuir um <b>Machado</b> em mãos para cortar a árvore!",5000)
                                    SetTimeout(2000,function()
                                        jobActionCd = false
                                    end)
                                end
                            end
                        end
                    end
                end

            end

            Wait(sleep)

        end

    elseif jobId == "agricultor-laranjas" then

        jobData.trees = {
            { point = {377.1,6506.98,28.06,213.65 } },
            { point = {370.45,6507.55,28.43,166.02 } },
            { point = {363.06,6507.41,28.51,183.7 } },
            { point = {355.43,6506.39,28.49,177.83 } },
            { point = {347.92,6506.45,28.81,173.74 } },
            { point = {339.92,6507.17,28.71,170.47 } },
            { point = {330.79,6507.71,28.6,177.01 } },
            { point = {321.67,6507.07,29.21,187.01 } },
            { point = {321.95,6515.86,29.12,357.76 } },
            { point = {330.14,6516.2,28.96,351.89 } },
            { point = {338.78,6515.51,28.92,355.89 } },
            { point = {347.33,6516.57,28.81,345.41 } },
            { point = {355.53,6515.3,28.23,0.36 } },
            { point = {362.74,6515.57,28.3,0.82 } },
            { point = {370.01,6516.56,28.38,1.56 } },
            { point = {378.11,6516.19,28.36,359.22 } },
            { point = {369.58,6530.21,28.45,3.16 } },
            { point = {361.52,6530.12,28.41,8.16 } },
            { point = {353.98,6529.39,28.48,0.36} }, 
            { point = {346.24,6530.15,28.74,6.16 } },
            { point = {338.66,6529.95,28.57,2.16 } },
            { point = {329.65,6528.99,28.62,3.89 } },
            { point = {321.84,6529.67,29.21,1.69 } }
        }

        local neartree = false

        while LocalPlayer.state.currentJob and LocalPlayer.state.currentJob == jobId do

            local sleep = 500

            if jobStep == 0 then

                sleep = 1500
                createJobRoute("[EMPREGO] Fazenda",351,43,{350.31,6519.81,28.6,124.32})
                setJobTip("Vá até a <b>Fazenda</b> para iniciar o trabalho.")
                if getDistanceFrom({350.31,6519.81,28.6,124.32}) <= 40 then
                    createJobRoute()
                    jobStep = 1
                    Wait(2000)
                end
                
            elseif jobStep == 1 then
                
                if getDistanceFrom({350.31,6519.81,28.6,124.32}) > 100 then
                    jobStep = 0
                    Wait(500)
                end
                
                if not neartree then
                    setJobTip("Realize a coleta das laranjas nas árvores indicadas, você poderá vendê-las no Vendedor.")
                end
                
                local pX,pY,pZ = table.unpack(GetEntityCoords(ped))

                sleep = 3
                
                local gameTimer = GetGameTimer()

                neartree = false

                for id,tree in pairs(jobData.trees) do
                    local dist = Vdist(tree.point[1],tree.point[2],tree.point[3],pX,pY,pZ)
                    if dist <= 50 and not tree.timer or (tree.timer and tree.timer <= gameTimer) then
                        DrawMarker(20,tree.point[1],tree.point[2],tree.point[3]-0.5,0,0,0,180.0,0,0,0.6,0.6,0.6,70,199,121,100,1,0,0,1) 
                        if dist <= 2 then
                            neartree = true
                            setJobTip("Pressione <b>[E]</b> para colher as laranjas.")
                            if IsControlJustPressed(0,38) and not jobActionCd then
                                jobActionCd = true
                                lockPlayerActions(true)
                                if loadAnimDictionary("amb@prop_human_movie_bulb@base") then
                                    ClearPedTasks(ped)
                                    ClearPedSecondaryTask(ped)
                                    Wait(50)
                                    TaskPlayAnim(ped,"amb@prop_human_movie_bulb@base","base",2.0,2.0,1.0,15,1,0,0,0)
                                end
                                createProgressBar(10000)
                                SetTimeout(10000,function()
                                    jobData.trees[id].timer = GetGameTimer() + 60000
                                    ClearPedTasks(ped)
                                    lockPlayerActions(false)
                                    jobCollectAction()
                                    SetTimeout(2000,function()
                                        jobActionCd = false
                                    end)
                                end)
                            end
                        end
                    end
                end

            end

            Wait(sleep)

        end

    elseif jobId == "eletricista" then

        jobData.requiredVehicle = GetHashKey("bison3")

        jobData.eBoxesModels = { [1518466392] = 1, [1923262137] = 1, [-1620823304] = 1, [-2008643115] = 1, [-2007495856] = 1} 
        jobData.nearBoxes = {}
        jobData.eBoxesCollected = {}

        SetEntityDrawOutlineColor(144,252,3,255)

        CreateThread(function()

            while LocalPlayer.state.currentJob and LocalPlayer.state.currentJob == jobId do

                
                if jobStep == 1 then
                    
                    local gameTimer = GetGameTimer()

                    if IsPedInAnyVehicle(ped) then
                        local vehicle = GetVehiclePedIsIn(ped)
                        if vehicle and GetEntityModel(vehicle) ~= jobData.requiredVehicle then
                            endCurrentJob()
                            TriggerEvent("Notify","negado","Você não pode utilizar um veículo próprio neste emprego.",5000)
                            return
                        end
                    end
                    
                    for _,object in pairs(GetGamePool("CObject")) do
                        if jobData.eBoxesModels[GetEntityModel(object)] ~= nil and jobData.nearBoxes[object] == nil then
                            jobData.nearBoxes[object] = true
                        end
                    end
    
                    for object,data in pairs(jobData.nearBoxes) do
                        if object and DoesEntityExist(object) and jobData.eBoxesModels[GetEntityModel(object)] ~= nil then
                            local dist = #(GetEntityCoords(object) - GetEntityCoords(ped))
                            FreezeEntityPosition(object,true)
                            if dist <= 100 and not jobData.eBoxesCollected[GetEntityCoords(object)] then
                                SetEntityDrawOutline(object,true)
                                drawedEntities[object] = true
                            else
                                SetEntityDrawOutline(object,false)
                                drawedEntities[object] = nil
                            end
                        else
                            jobData.nearBoxes[object] = nil
                        end
                    end

                    for coords,timer in pairs(jobData.eBoxesCollected) do
                        if timer <= GetGameTimer() then
                            jobData.eBoxesCollected[coords] = nil
                        end
                    end

                end

                Wait(3000)

            end

        end)

        CreateThread(function()

            local nearbox = false

            while LocalPlayer.state.currentJob and LocalPlayer.state.currentJob == jobId do

                local sleep = 500
    
                if jobStep == 0 then
    
                    sleep = 1500
                    createJobRoute("[EMPREGO] Central",351,61,{676.95,56.93,83.15,294.21})
                    setJobTip("Vá até a <b>Central de Eleticistas</b> para conseguir um carro.")
                    if IsPedInAnyVehicle(ped,true) then
                        local vehicle = GetVehiclePedIsIn(ped,true)
                        if GetEntityModel(vehicle) == jobData.requiredVehicle and getDistanceFrom({676.95,56.93,83.15,294.21}) <= 40 then
                            jobStep = 1
                        end
                    end
    
                elseif jobStep == 1 then
    
                    createJobRoute()
                    sleep = 500
                    if not nearbox then
                        setJobTip("Realize a manutenção da <b>eletricidade</b> da cidade, <b>procurando caixas elétricas</b> e trocando seus fuzis.")
                    end
                    if not IsPedInAnyVehicle(ped) then

                        sleep = 3
                        nearbox = false

                        for object,data in pairs(jobData.nearBoxes) do
                            if object and DoesEntityExist(object) and jobData.eBoxesModels[GetEntityModel(object)] ~= nil then
                                local dist = #(GetEntityCoords(object) - GetEntityCoords(ped))
                                if jobData.eBoxesCollected[GetEntityCoords(object)] == nil and dist <= 1.8 and not jobActionCd then
                                    nearbox = true
                                    setJobTip("Pressione <b>[E]</b> para realizar a manutenção.")
                                    if IsControlJustPressed(0,38) then
                                        if dist <= 2.5 and not jobActionCd then
                                            jobActionCd = true
                                            lockPlayerActions(true)
                                            TaskTurnPedToFaceEntity(ped,object,1000)
                                            SetTimeout(1000,function()
                                                if loadAnimDictionary("amb@prop_human_parking_meter@female@idle_a") then
                                                    ClearPedTasks(ped)
                                                    ClearPedSecondaryTask(ped)
                                                    Wait(50)
                                                    TaskPlayAnim(ped,"amb@prop_human_parking_meter@female@idle_a","idle_a_female",2.0,2.0,1.0,15,1,0,0,0)
                                                end
                                                createProgressBar(10000)
                                                SetTimeout(10000,function()
                                                    jobData.eBoxesCollected[GetEntityCoords(object)] = GetGameTimer() + 180000
                                                    ClearPedTasks(ped)
                                                    lockPlayerActions(false)
                                                    jobCollectAction()
                                                    SetTimeout(2000,function()
                                                        jobActionCd = false
                                                    end)
                                                end)
                                            end)
    
                                        end
                                    end
                                end
                            end
                        end

                    end
                    
                end
    
                Wait(sleep)
    
            end

        end)

    elseif jobId == "entregador" then

            jobData.requiredVehicle = GetHashKey("boxville2")

            jobData.restaurants = {
                { name = "Pearls", point = { -1816.72,-1193.94,14.31,151.51 } }, 
                { name = "Burgershot", point = { -1198.15,-884.06,13.8,201.13 } },
                { name = "Horny's", point = { 1234.73,-354.92,69.09,256.31 } },
                { name = "Pink Sandwich", point = { 100.99,209.31,108.0,159.01 } }, 
                { name = "Crucial Fix", point = { 273.55,-832.82,29.42,17.25 } }, 
                { name = "The Lust", point = { -577.03,239.13,82.64,174.41 } }, 
                { name = "Tequi-La-La", point = { -556.27,275.7,83.09,356.72 } },
                { name = "Fish Net", point = { -1349.76,-635.97,27.8,118.38 } }, 
                { name = "Le Bianco", point = { -1392.48,-732.9,24.71,218.6 } },
                { name = "Hedera", point = { -1356.48,-791.27,20.25,305.12 } },
                { name = "Cool Beans", point = { -1278.77,-876.51,11.94,307.26 } },
                { name = "Slipt Kipper", point = { -1247.55,-1105.77,8.11,109.33 } },
                { name = "Noodle's", point = { -1199.55,-1162.58,7.7,283.9 } },
                { name = "Lettuce Be", point = { -1196.86,-1168.04,7.7,189.76 } },
                { name = "Liquor", point = { -1105.83,-1287.65,5.43,346.15 } }, 
                { name = "Liquor", point = { -697.58,-1182.26,10.72,309.66 } }, 
                { name = "S.Ho Korean", point = { -638.8,-1249.61,11.82,353.78 } }, 
                { name = "Mexican", point = { 175.0,-2025.52,18.33,311.69 } }, 
            }

            jobData.deliveryPoints = {
                {-518.5,430.32,96.72,303.31},
                {-344.9,372.45,110.03,300.48},
                {-170.03,432.19,111.16,209.77},
                {219.33,513.16,140.58,209.77},
                {-7.27,473.49,145.63,141.74},
                {8.44,539.95,176.03,153.08},
                {216.33,620.29,187.76,255.12},
                {-134.65,600.07,205.15,158.75},
                {-278.86,608.35,180.78,144.57},
                {-566.3,682.17,145.89,323.15},
                {-579.82,733.15,184.2,181.42},
                {-745.45,813.46,213.34,138.9},
                {-600.54,859.09,210.52,136.07},
                {-506.21,581.73,121.1,70.87},
                {-518.42,430.22,96.72,300.48},
            }

            jobData.totalFoods = 0
            jobData.currentFoods = 0

            jobData.currentRestaurant = jobData.restaurants[math.random(#jobData.restaurants)]
            jobData.currentDeliveryPoint = 1

            CreateThread(function()

                while LocalPlayer.state.currentJob and LocalPlayer.state.currentJob == jobId do

                    local sleep = 500

                    if jobStep == 0 then

                        sleep = 1500
                        createJobRoute("[EMPREGO] Central",351,43,{61.81,110.62,79.08})
                        setJobTip("Vá até a <b>Central de Entregadores</b> para conseguir um veículo.")
                        if IsPedInAnyVehicle(ped,true) then
                            local vehicle = GetVehiclePedIsIn(ped,true)
                            if GetEntityModel(vehicle) == jobData.requiredVehicle then
                                jobStep = 1
                            end
                        end

                    elseif jobStep == 1 then

                        -- Verificação do veículo apenas quando estiver dentro dele
                        sleep = 500
                        if IsPedInAnyVehicle(ped,false) then
                            local vehicle = GetVehiclePedIsIn(ped,false)
                            if GetEntityModel(vehicle) ~= jobData.requiredVehicle then
                                endCurrentJob()
                                TriggerEvent("Notify","negado","Você não pode utilizar um veículo próprio neste emprego.",5000)
                                return
                            end
                        end

                        local dist = getDistanceFrom({jobData.currentRestaurant.point[1],jobData.currentRestaurant.point[2],jobData.currentRestaurant.point[3]})

                        createJobRoute("[EMPREGO] (Restaurante) "..jobData.currentRestaurant.name,351,43,{jobData.currentRestaurant.point[1],jobData.currentRestaurant.point[2],jobData.currentRestaurant.point[3]})
                        if dist > 2 then
                            setJobTip("Existem pedidos pendentes no estabelecimento <b>"..jobData.currentRestaurant.name.."</b>, colete-os e faça a <b>entrega</b>.")
                        end
                        sleep = 500
                        
                        
                        if dist <= 30 then
                            sleep = 3 
                            DrawMarker(21,jobData.currentRestaurant.point[1],jobData.currentRestaurant.point[2],jobData.currentRestaurant.point[3],0,0,0,180.0,0,0,0.6,0.6,0.6,70,199,121,250,1,0,0,1)

                            if dist <= 2.0 then
                                if not IsPedInAnyVehicle(ped) then
                                    setJobTip("Pressione <b>[E]</b> para coletar o(s) pedido(s).")
                                    if IsControlJustPressed(0,38) and not carryingDelivery and not jobActionCd then
                                        jobActionCd = true
                                        local gFoods = math.random(1,5)
                                        jobData.totalFoods = gFoods
                                        jobData.currentFoods = gFoods
                                        deliveryCollect(true)
                                        setJobTip("Você coletou <b>"..jobData.currentFoods.." pedido(s)</b>, o <b>local da entrega</b> será marcado em breve em seu gps.")
                                        createJobRoute()
                                        jobData.currentDeliveryPoint = jobData.deliveryPoints[math.random(#jobData.deliveryPoints)]
                                        Wait(5000)
                                        jobStep = 2
                                        SetTimeout(2000,function()
                                            jobActionCd = false
                                        end)
                                    end
                                end
                            end
                        end

                    elseif jobStep == 2 then

                        -- Verificação do veículo apenas quando estiver dentro dele
                        sleep = 500
                        if IsPedInAnyVehicle(ped,false) then
                            local vehicle = GetVehiclePedIsIn(ped,false)
                            if GetEntityModel(vehicle) ~= jobData.requiredVehicle then
                                endCurrentJob()
                                TriggerEvent("Notify","negado","Você não pode utilizar um veículo próprio neste emprego.",5000)
                                return
                            end
                        end

                        local dist = getDistanceFrom({jobData.currentDeliveryPoint[1],jobData.currentDeliveryPoint[2],jobData.currentDeliveryPoint[3]})
                        
                        createJobRoute("[EMPREGO] (Entrega) "..jobData.currentRestaurant.name.." #"..jobData.currentFoods,351,43,{jobData.currentDeliveryPoint[1],jobData.currentDeliveryPoint[2],jobData.currentDeliveryPoint[3]})
                        if dist > 2 then
                            setJobTip("Prossiga com a entrega do(s) pedido(s). Entregas restantes <b>"..jobData.currentFoods.."/"..jobData.totalFoods.."</b>.")
                        end
                        sleep = 500
                        
                        
                        if dist <= 30 then
                            sleep = 3 
                            DrawMarker(21,jobData.currentDeliveryPoint[1],jobData.currentDeliveryPoint[2],jobData.currentDeliveryPoint[3],0,0,0,180.0,0,0,0.6,0.6,0.6,70,199,121,250,1,0,0,1)

                            if dist <= 2.0 then
                                if not IsPedInAnyVehicle(ped) then
                                    setJobTip("Pressione <b>[E]</b> para entregar o pedido.")
                                    if IsControlJustPressed(0,38) and carryingDelivery and not jobActionCd then
                                        jobCollectAction()
                                        jobActionCd = true
                                        deliveryCollect()
                                        setJobTip("Você entregou o <b>pedido.</b>")
                                        Wait(5000)
                                        jobData.currentFoods = jobData.currentFoods - 1
                                        if jobData.currentFoods > 0 then
                                            deliveryCollect(true)
                                            local point = cloneTable(jobData.currentDeliveryPoint)
                                            repeat 
                                                jobData.currentDeliveryPoint = jobData.deliveryPoints[math.random(#jobData.deliveryPoints)]
                                            until point ~= jobData.currentDeliveryPoint
                                            setJobTip("O endereço da <b>próxima entrega</b> será marcado em breve em seu <b>GPS</b>.")
                                        else
                                            jobStep = 1
                                            setJobTip("Acabaram as entregas dos <b>pedidos coletados</b>, buscando novas demandas..")
                                        end
                                        Wait(5000)
                                        SetTimeout(2000,function()
                                            jobActionCd = false
                                        end)
                                    end
                                end
                            end
                        end
                        
                    end

                    Wait(sleep)

                end

            end)

        end

    end -- FIM DA FUNÇÃO jobThread

carryingDelivery = nil
deliveryCollect = function(collecting)
    if collecting then
        carryingDelivery = true
    else
        carryingDelivery = nil
    end 

end

------------------------------------------------------------------------------------------------------------------------  
-- # UTILS
------------------------------------------------------------------------------------------------------------------------  

getDistanceFrom = function(coords)
    local pX,pY,pZ = table.unpack(GetEntityCoords(PlayerPedId()))
    local x,y,z = table.unpack(coords)
    return Vdist(pX,pY,pZ,x,y,z)
end

_jobRouteBlip = nil
_jobRouteName = nil
createJobRoute = function(name,blipId,blipColor,blipCoords)
    if not name then
        if DoesBlipExist(_jobRouteBlip) then 
            RemoveBlip(_jobRouteBlip) 
        end
        _jobRouteName = nil
        return
    end
    if _jobRouteName == name then 
        return 
    end 
    _jobRouteName = name
	if DoesBlipExist(_jobRouteBlip) then 
        RemoveBlip(_jobRouteBlip) 
    end
    local x,y,z = table.unpack(blipCoords)
	_jobRouteBlip = AddBlipForCoord(x,y,z)
	SetBlipSprite(_jobRouteBlip,blipId)
	SetBlipColour(_jobRouteBlip,blipColor)
	SetBlipScale(_jobRouteBlip,1.0)
	SetBlipRoute(_jobRouteBlip,true)
	SetBlipAsShortRange(_jobRouteBlip,true)
	BeginTextCommandSetBlipName("STRING")
	AddTextComponentString(_jobRouteName)
	EndTextCommandSetBlipName(_jobRouteBlip)
    TriggerEvent("Notify","aviso","Localização marcada em seu GPS!",3000)
end

trashBag = nil
carryTrashBag = function(dumpster)
    if trashBag and DoesEntityExist(trashBag) then
        DetachEntity(trashBag)
        DeleteEntity(trashBag)
        trashBag = nil
    else
        lockPlayerActions(true)
        local bagModel = loadModel("prop_cs_rub_binbag_01")
        if bagModel then
            TaskTurnPedToFaceEntity(PlayerPedId(),dumpster,1000)
            Wait(1000)
            if loadAnimDictionary("amb@prop_human_parking_meter@female@idle_a") then
                ClearPedTasks(PlayerPedId())
                ClearPedSecondaryTask(PlayerPedId())
                Wait(50)
                TaskPlayAnim(PlayerPedId(),"amb@prop_human_parking_meter@female@idle_a","idle_a_female",2.0,2.0,1.0,15,1,0,0,0)
            end
            Wait(2000)
            local coords = GetOffsetFromEntityInWorldCoords(PlayerPedId(),0.0,0.0,-5.0)
            trashBag = CreateObject(bagModel,coords.x,coords.y,coords.z,true,true,true)
            AttachEntityToEntity(trashBag,PlayerPedId(),GetPedBoneIndex(PlayerPedId(),60309),0.0,0.0,0.0,-60.0,-100.0,-60.0,false,false,false,false,2,true)
            SetEntityAsMissionEntity(trashBag,true,true)
            SetModelAsNoLongerNeeded(bagModel)
            TriggerEvent("Notify","aviso","Lixo coletado. Leve-o até o caminhão!",5000)
            ClearPedTasks(PlayerPedId())
            lockPlayerActions(false)
        end
    end
end

-- # API para quando encerrar um emprego.
onEndJob = function()
    createJobRoute()
    if trashBag then
        DetachEntity(trashBag)
        DeleteEntity(trashBag)
        trashBag = nil
    end
    if carryingDelivery then
        deliveryCollect()
    end
    for entity,_ in pairs(drawedEntities) do
        if entity and DoesEntityExist(entity) then
            SetEntityDrawOutline(entity,false)
        end
    end
end

AddEventHandler("onResourceStop", function(resource) 
    if tostring(resource) == tostring(GetCurrentResourceName()) then   
        if LocalPlayer.state.currentJob then
            FreezeEntityPosition(GetVehiclePedIsIn(PlayerPedId(),true),false)
            FreezeEntityPosition(PlayerPedId(),false)
            LocalPlayer.state.currentJob = nil
        end
        if trashBag and DoesEntityExist(trashBag) then
            DetachEntity(trashBag)
            DeleteEntity(trashBag)
            trashBag = nil
        end
        if carryingDelivery then
            deliveryCollect()
        end
        for entity,_ in pairs(drawedEntities) do
            if entity and DoesEntityExist(entity) then
                SetEntityDrawOutline(entity,false)
            end
        end
        if LocalPlayer.state.jobWardrobe then
            setClothes(LocalPlayer.state.jobWardrobe)
            LocalPlayer.state.jobWardrobe = nil
        end
    end
end) 
-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Hypex = {}
Tunnel.bindInterface("admin",Hypex)
vSERVER = Tunnel.getInterface("admin")
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVISIBLABLES
-----------------------------------------------------------------------------------------------------------------------------------------
LocalPlayer["state"]["Spectate"] = false
-----------------------------------------------------------------------------------------------------------------------------------------
-- TELEPORTWAY
-----------------------------------------------------------------------------------------------------------------------------------------
function Hypex.inputDialog(title, rows) 
	return lib.inputDialog(title, rows)
end

function Hypex.alertDialog(data) 
	return lib.alertDialog(data)
end

function Hypex.setClipboard(data) 
	return lib.setClipboard(data)
end


function Hypex.teleportWay()
	local Ped = PlayerPedId()
	if IsPedInAnyVehicle(Ped) then
		Ped = GetVehiclePedIsUsing(Ped)
    end

	local waypointBlip = GetFirstBlipInfoId(8)
	local x,y,z = table.unpack(GetBlipInfoIdCoord(waypointBlip,Citizen.ResultAsVector()))

	local ground
	local groundFound = false
	local groundCheckHeights = { 0.0,50.0,100.0,150.0,200.0,250.0,300.0,350.0,400.0,450.0,500.0,550.0,600.0,650.0,700.0,750.0,800.0,850.0,900.0,950.0,1000.0,1050.0,1100.0 }

	for i,height in ipairs(groundCheckHeights) do
		SetEntityCoordsNoOffset(Ped,x,y,height,false,false,false)

		RequestCollisionAtCoord(x,y,z)
		while not HasCollisionLoadedAroundEntity(Ped) do
			Wait(1)
		end

		Wait(20)

		ground,z = GetGroundZFor_3dCoord(x,y,height)
		if ground then
			z = z + 1.0
			groundFound = true
			break;
		end
	end

	if not groundFound then
		z = 1200
		GiveDelayedWeaponToPed(Ped,0xFBAB5776,1,0)
	end

	RequestCollisionAtCoord(x,y,z)
	while not HasCollisionLoadedAroundEntity(Ped) do
		Wait(1)
	end

	SetEntityCoordsNoOffset(Ped,x,y,z,false,false,false)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- TELEPORTWAY
-----------------------------------------------------------------------------------------------------------------------------------------
function Hypex.teleportLimbo()
	local Ped = PlayerPedId()
	local Coords = GetEntityCoords(Ped)
	local _,xCoords = GetNthClosestVehicleNode(Coords["x"],Coords["y"],Coords["z"],1,0,0,0)

	SetEntityCoordsNoOffset(Ped,xCoords["x"],xCoords["y"],xCoords["z"] + 1,false,false,false)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- VEHICLETUNING
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("admin:vehicleTuning")
AddEventHandler("admin:vehicleTuning",function()
	local Ped = PlayerPedId()
	if IsPedInAnyVehicle(Ped) then
		local vehicle = GetVehiclePedIsUsing(Ped)

		SetVehicleModKit(vehicle,0)
		SetVehicleMod(vehicle,11,GetNumVehicleMods(vehicle,11) - 1,false)
		SetVehicleMod(vehicle,12,GetNumVehicleMods(vehicle,12) - 1,false)
		SetVehicleMod(vehicle,13,GetNumVehicleMods(vehicle,13) - 1,false)
		SetVehicleMod(vehicle,15,GetNumVehicleMods(vehicle,15) - 1,false)
		ToggleVehicleMod(vehicle,18,true)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADMIN:INITSPECTATE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("admin:initSpectate")
AddEventHandler("admin:initSpectate",function(source)
	if not NetworkIsInSpectatorMode() then
		local Pid = GetPlayerFromServerId(source)
		local Ped = GetPlayerPed(Pid)

		LocalPlayer["state"]["Spectate"] = true
		NetworkSetInSpectatorMode(true,Ped)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADMIN:RESETSPECTATE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("admin:resetSpectate")
AddEventHandler("admin:resetSpectate",function()
	if NetworkIsInSpectatorMode() then
		NetworkSetInSpectatorMode(false)
		LocalPlayer["state"]["Spectate"] = false
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DRAWTXTS
-----------------------------------------------------------------------------------------------------------------------------------------
function drawTxtS(x,y,width,height,scale,text,r,g,b,a)
    SetTextFont(0)
    SetTextProportional(0)
    SetTextScale(0.25,0.25)
    SetTextColour(r,g,b,a)
    SetTextDropShadow(0,0,0,0,255)
    SetTextEdge(1,0,0,0,255)
    SetTextDropShadow()
    SetTextOutline()
    SetTextEntry("STRING")
    AddTextComponentString(text)
    DrawText(x - width / 2,y - height / 2 + 0.005)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DRAWTEXT3DS
-----------------------------------------------------------------------------------------------------------------------------------------
function DrawText3Ds(x,y,z,text)
    local onScreen,_x,_y = World3dToScreen2d(x,y,z)

	if onScreen then
		SetTextScale(0.35,0.35)
		SetTextFont(4)
		SetTextProportional(1)
		SetTextColour(204,204,204,175)
		BeginTextCommandDisplayText("STRING")
		SetTextCentre(1)
		AddTextComponentSubstringKeyboardDisplay(text)
		EndTextCommandDisplayText(_x,_y)
		DrawText(_x,_y)
		local width = string.len(text) / 300
		DrawRect(_x,_y + 0.0125,width,0.03,15,15,15,200)
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- BIGAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("bigar")
AddEventHandler("bigar",function()
    FreezeEntityPosition(PlayerPedId(),true)
    TriggerEvent("cancelando",true)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DESBIGAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("desbigar")
AddEventHandler("desbigar",function()
    FreezeEntityPosition(PlayerPedId(),false)
    TriggerEvent("cancelando",false)
end)
--------------------------------------------------------------------------------------------------------------------------------------------------
-- ADMEXP
--------------------------------------------------------------------------------------------------------------------------------------------------
function Hypex.ExplodirPessoa(x,y,z)
	AddExplosion(x,y,z, 6, 100.0, true, false, 5.0)
end
--------------------------------------------------------------------------------------------------------------------------------------------------
-- NEY
--------------------------------------------------------------------------------------------------------------------------------------------------
function Hypex.neyMar(ForwardVectorX,ForwardVectorY,ForwardVectorZ,Tackler)
	SetPedToRagdollWithFall(PlayerPedId(),1500,2000,0,ForwardVector,1.0,0.0,0.0,0.0,0.0,0.0,0.0)
end
--------------------------------------------------------------------------------------------------------------------------------------------------
-- FOGUINHO
--------------------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("foguinho")
AddEventHandler("foguinho", function()
    local ped = PlayerPedId(-1)
    if not taPegandoFogoCarai then
        taPegandoFogoCarai = true
        Citizen.Wait(100)
        StartEntityFire(ped);
    else
        taPegandoFogoCarai = false
        StopEntityFire(ped);
    end
end)
--------------------------------------------------------------------------------------------------------------------------------------------------
-- MAKEFLY
--------------------------------------------------------------------------------------------------------------------------------------------------
function Hypex.makeFly()
    local x,y,z = table.unpack(GetEntityCoords(PlayerPedId()))

    SetEntityCoords(PlayerPedId(),x,y,z + 500)
end
--------------------------------------------------------------------------------------------------------------------------------------------------
-- SENTARDENTRO
--------------------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("SetarDentroDocarro")
AddEventHandler("SetarDentroDocarro", function(nsource)
	local ncarro = GetVehiclePedIsUsing(GetPlayerPed(GetPlayerFromServerId(nsource)))
	if ncarro then
		SetPedIntoVehicle(PlayerPedId(),ncarro,-2)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SYNCAREA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("syncarea")
AddEventHandler("syncarea",function(x,y,z,range)
    ClearAreaOfVehicles(x,y,z,range+0.0,false,false,false,false,false)
    ClearAreaOfEverything(x,y,z,range+0.0,false,false,false,false)
	ClearAreaOfPeds(x,y,z,range+0.0,false)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DEBUG
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("ToggleDebug")
AddEventHandler("ToggleDebug",function()
	dickheaddebug = not dickheaddebug
    if dickheaddebug then
        TriggerEvent("chatMessage","DEBUG",{255,70,50},"ON")
        debugon()
    else
        TriggerEvent("chatMessage","DEBUG",{255,70,50},"OFF")
    end
end)

function debugon()
	Citizen.CreateThread( function()
		while true do
			Citizen.Wait(1)
			
			if dickheaddebug then
				local pos = GetEntityCoords(GetPlayerPed(-1))
	
				local forPos = GetOffsetFromEntityInWorldCoords(GetPlayerPed(-1), 0, 1.0, 0.0)
				local backPos = GetOffsetFromEntityInWorldCoords(GetPlayerPed(-1), 0, -1.0, 0.0)
				local LPos = GetOffsetFromEntityInWorldCoords(GetPlayerPed(-1), 1.0, 0.0, 0.0)
				local RPos = GetOffsetFromEntityInWorldCoords(GetPlayerPed(-1), -1.0, 0.0, 0.0) 
	
				local forPos2 = GetOffsetFromEntityInWorldCoords(GetPlayerPed(-1), 0, 2.0, 0.0)
				local backPos2 = GetOffsetFromEntityInWorldCoords(GetPlayerPed(-1), 0, -2.0, 0.0)
				local LPos2 = GetOffsetFromEntityInWorldCoords(GetPlayerPed(-1), 2.0, 0.0, 0.0)
				local RPos2 = GetOffsetFromEntityInWorldCoords(GetPlayerPed(-1), -2.0, 0.0, 0.0)    
	
				local x, y, z = table.unpack(GetEntityCoords(GetPlayerPed(-1), true))
				local currentStreetHash, intersectStreetHash = GetStreetNameAtCoord(x, y, z, currentStreetHash, intersectStreetHash)
				currentStreetName = GetStreetNameFromHashKey(currentStreetHash)
	
				drawTxtS(0.8, 0.50, 0.4,0.4,0.30, "Heading: " .. GetEntityHeading(GetPlayerPed(-1)), 55, 155, 55, 255)
				drawTxtS(0.8, 0.52, 0.4,0.4,0.30, "Coords: " .. pos, 55, 155, 55, 255)
				drawTxtS(0.8, 0.54, 0.4,0.4,0.30, "Attached Ent: " .. GetEntityAttachedTo(GetPlayerPed(-1)), 55, 155, 55, 255)
				drawTxtS(0.8, 0.56, 0.4,0.4,0.30, "Health: " .. GetEntityHealth(GetPlayerPed(-1)), 55, 155, 55, 255)
				drawTxtS(0.8, 0.58, 0.4,0.4,0.30, "H a G: " .. GetEntityHeightAboveGround(GetPlayerPed(-1)), 55, 155, 55, 255)
				drawTxtS(0.8, 0.60, 0.4,0.4,0.30, "Model: " .. GetEntityModel(GetPlayerPed(-1)), 55, 155, 55, 255)
				drawTxtS(0.8, 0.62, 0.4,0.4,0.30, "Speed: " .. GetEntitySpeed(GetPlayerPed(-1)), 55, 155, 55, 255)
				drawTxtS(0.8, 0.64, 0.4,0.4,0.30, "Frame Time: " .. GetFrameTime(), 55, 155, 55, 255)
				drawTxtS(0.8, 0.66, 0.4,0.4,0.30, "Street: " .. currentStreetName, 55, 155, 55, 255)
				
				
				DrawLine(pos,forPos, 255,0,0,115)
				DrawLine(pos,backPos, 255,0,0,115)
	
				DrawLine(pos,LPos, 255,255,0,115)
				DrawLine(pos,RPos, 255,255,0,115)
	
				DrawLine(forPos,forPos2, 255,0,255,115)
				DrawLine(backPos,backPos2, 255,0,255,115)
	
				DrawLine(LPos,LPos2, 255,255,255,115)
				DrawLine(RPos,RPos2, 255,255,255,115)
	
				local nearped = getNPC()
	
				local veh = GetVehicle()
	
				local nearobj = GetObject()
	
				if IsControlJustReleased(0, 38) then
					if inFreeze then
						inFreeze = false
						TriggerEvent("Notify","important","Freeze ON.",5000)
					else
						inFreeze = true
						TriggerEvent("Notify","important","Freeze OFF.",5000)
					end
				end
			else
				break
			end
		end
	end)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- TURBAO
-----------------------------------------------------------------------------------------------------------------------------------------
local turbao = false
local qtdturbao = 150.0
RegisterNetEvent("LigarTurbao")
AddEventHandler("LigarTurbao", function(qtd)
	if qtd then qtdturbao = qtd end
	local ped = PlayerPedId()
	turbao = not turbao
	print("TURBAO", turbao)
end)

Citizen.CreateThread(function() 
	while true do
		local timeDistance = 999
		if turbao then
			local ped = PlayerPedId()
			local veh = GetVehiclePedIsIn(ped, false)
			if veh then
				timeDistance = 10
				if IsControlJustPressed(0,10) then
					SetVehicleEnginePowerMultiplier(veh, qtdturbao)
					SetVehicleEngineTorqueMultiplier(veh, qtdturbao)
				end
				if IsControlJustPressed(0,11) then
					SetVehicleEnginePowerMultiplier(veh, 1.0)
					SetVehicleEngineTorqueMultiplier(veh, 1.0)
				end
			end
		end

		Citizen.Wait(timeDistance)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADDAREA
-----------------------------------------------------------------------------------------------------------------------------------------
local TableZone = {}
local ZonePolice = nil

RegisterNetEvent("Police:AddArea")
AddEventHandler("Police:AddArea", function(x,y,z)
	ZonePolice = AddBlipForRadius(x,y,z, 300.0)
	table.insert(TableZone, { ZonePolice, 300, vec3(x,y,z) })
    SetBlipColour(ZonePolice, 1)
    SetBlipAlpha(ZonePolice, 70)
end)

RegisterNetEvent("Police:RemoveArea")
AddEventHandler("Police:RemoveArea", function(x,y,z)
	for k,v in pairs(TableZone) do
        if #(v[3] - vec3(x,y,z)) <= 300.0 then
            if DoesBlipExist(v[1]) then
                RemoveBlip(v[1])
                TableZone[k] = nil
            end
        end
    end
end)

Citizen.CreateThread(function()
	while true do

		for k,v in pairs(TableZone) do
			TableZone[k] = { v[1], v[2] - 60 }

			if v[2] <= 0 then
				if DoesBlipExist(v[1]) then
            		RemoveBlip(v[1])
        		end

        		TableZone[k] = nil
			end
		end

		Citizen.Wait(60000)
	end
end)
--------------------------------------------------------------------------------------------------------------------------------------------------
-- CARREGAR
--------------------------------------------------------------------------------------------------------------------------------------------------
Drag = false
isCarry = false
OtherUser = nil

RegisterNetEvent("Carregar")
AddEventHandler("Carregar", function(PlayerSource)
    OtherUser = PlayerSource
    Drag = not Drag
end)

Citizen.CreateThread(function()
    while true do
    	local timeDistance = 500
		if Drag and OtherUser then
			timeDistance = 4
			local ped = GetPlayerPed(GetPlayerFromServerId(OtherUser))
			Citizen.InvokeNative(0x6B9BBD38AB0796DF,PlayerPedId(),ped,4103,11816,0.48,0.0,0.0,0.0,0.0,0.0,false,false,false,false,2,true)
			isCarry = true
        else
        	if isCarry then
				DetachEntity(PlayerPedId(),true,false)
				isCarry = false
			end
		end
		Citizen.Wait(timeDistance)
	end
end)

RegisterCommand("+carregar",function()
	TriggerServerEvent("admin:CarregarAdm")
end)

RegisterKeyMapping("+carregar", "Carregar o coleguinha", "keyboard", "H")


-- Citizen.CreateThread(function()
--     while true do
--         wait = 1000
--         if GlobalState['Weather'] == 'XMAS' then
--             wait = 10
--             if IsControlJustReleased(0, 44) then
--                 local playerPed = PlayerPedId()
--                 if not IsPedInAnyVehicle(playerPed, false) then
--                     if not HasPedGotWeapon(playerPed, GetHashKey("WEAPON_SNOWBALL"), false) then
--                         TaskStartScenarioInPlace(playerPed, "world_human_bum_wash", 0, true)
--                         Citizen.Wait(3000)
--                         ClearPedTasks(playerPed)
--                         GiveWeaponToPed(playerPed, "WEAPON_SNOWBALL",3, false, true)
--                     end
--                 end
--             end
--         end
--         Citizen.Wait(wait)
--     end
-- end)

RegisterNetEvent("admin:CheckVehicle")
AddEventHandler("admin:CheckVehicle",function()
    local ped = PlayerPedId()
    return IsPedInAnyVehicle(ped,false)
end)

RegisterNetEvent("admin:ChangeColor")
AddEventHandler("admin:ChangeColor",function(r,g,b)
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped,false) then
        local vehicle = GetVehiclePedIsIn(ped,false)
        if DoesEntityExist(vehicle) then
            SetVehicleCustomPrimaryColour(vehicle,r,g,b)
            SetVehicleCustomSecondaryColour(vehicle,r,g,b)
            TriggerEvent("Notify","sucesso","Cor do veículo alterada com sucesso!")
        end
    else
        TriggerEvent("Notify","negado","Você precisa estar em um veículo.")
    end
end)


function foundItemType(item)
    if type(item) == "string" and string.sub(item,1,1) == "p" then
		return true, tonumber(string.sub(item,2))
	else
		return false, tonumber(item)
	end
end

function Hypex.setClothe(clothe)
	local ped = PlayerPedId()

	for item, info in pairs(clothe) do
		local isProp, index = foundItemType(item)
		if isProp then
			if info[1] < 0 then
				ClearPedProp(ped,index)
			else
				SetPedPropIndex(ped,index,info[1],info[2],info[3] or 2)
			end
		else
			SetPedComponentVariation(ped,index,info[1],info[2],info[3] or 2)
		end
	end
end


RegisterNetEvent("player:EnterVehicle")
AddEventHandler("player:EnterVehicle", function(vehNet)
    local Ped = PlayerPedId()
    local Vehicle = NetToVeh(vehNet)
    
    if DoesEntityExist(Vehicle) then
        local EmptySeat = -1
        local maxSeats = GetVehicleMaxNumberOfPassengers(Vehicle)
        
        for i = 3, 2, -1 do
            if IsVehicleSeatFree(Vehicle, i) then
                EmptySeat = i
                break
            end
        end
        
        if EmptySeat == -1 then
            for i = 1, maxSeats do
                if IsVehicleSeatFree(Vehicle, i) then
                    EmptySeat = i
                    break
                end
            end
        end
        
        if EmptySeat ~= -1 then
            local isDead = GetEntityHealth(Ped) <= 100 or IsPedDeadOrDying(Ped, true)
            
            if isDead then
                ClearPedTasks(Ped)
                ClearPedSecondaryTask(Ped)
                SetPedIntoVehicle(Ped, Vehicle, EmptySeat)
            else
                ClearPedTasks(Ped)
                ClearPedSecondaryTask(Ped)
                TaskEnterVehicle(Ped, Vehicle, 10000, EmptySeat, 1.0, 1, 0)
            end
        end
    end
end)

RegisterNetEvent("player:LeaveVehicle")
AddEventHandler("player:LeaveVehicle", function()
    local Ped = PlayerPedId()
    if IsPedInAnyVehicle(Ped) then
        local Vehicle = GetVehiclePedIsIn(Ped, false)
        TaskLeaveVehicle(Ped, Vehicle, 256)
    end
end)


-----------------------------------------------------------------------------------------------------------------------------------------
-- GETCOORDSFROMCAM
-----------------------------------------------------------------------------------------------------------------------------------------
function GetCoordsFromCam(distance,coords)
	local rotation = GetGameplayCamRot()
	local adjustedRotation = vec3((math.pi / 180) * rotation["x"],(math.pi / 180) * rotation["y"],(math.pi / 180) * rotation["z"])
	local direction = vec3(-math.sin(adjustedRotation[3]) * math.abs(math.cos(adjustedRotation[1])),math.cos(adjustedRotation[3]) * math.abs(math.cos(adjustedRotation[1])),math.sin(adjustedRotation[1]))

	return vec3(coords[1] + direction[1] * distance, coords[2] + direction[2] * distance, coords[3] + direction[3] * distance)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- OBJECTCOORDS
-----------------------------------------------------------------------------------------------------------------------------------------
function dwText(text,font,x,y,scale,r,g,b,a)
	SetTextFont(font)
	SetTextScale(scale,scale)
	SetTextColour(r,g,b,a)
	SetTextOutline()
	SetTextEntry("STRING")
	AddTextComponentString(text)
	DrawText(x,y)
end

function objectCoords(model)
	local ped = PlayerPedId()
	local objectProgress = true
	local aplicationObject = false
	local mHash = GetHashKey(model)

	RequestModel(mHash)
	while not HasModelLoaded(mHash) do
		Wait(1)
	end

	local coords = GetEntityCoords(ped)
	local pedHeading = GetEntityHeading(ped)
	local newObject = CreateObject(mHash,coords["x"],coords["y"],coords["z"],false,false,false)
	SetEntityCollision(newObject,false,false)
	SetEntityHeading(newObject,pedHeading)
	SetEntityAlpha(newObject,100,false)

	while objectProgress do
		local ped = PlayerPedId()
		local cam = GetGameplayCamCoord()
		local handle = StartExpensiveSynchronousShapeTestLosProbe(cam,GetCoordsFromCam(10.0,cam),-1,ped,4)
		local _,_,coords = GetShapeTestResult(handle)

		SetEntityCoordsNoOffset(newObject,coords["x"],coords["y"],coords["z"],1,0,0)

		dwText("~g~F~w~  CANCELAR",4,0.015,0.86,0.38,255,255,255,255)
		dwText("~g~E~w~  COLOCAR OBJETO",4,0.015,0.89,0.38,255,255,255,255)
		dwText("~y~SCROLL UP~w~  GIRA ESQUERDA",4,0.015,0.92,0.38,255,255,255,255)
		dwText("~y~SCROLL DOWN~w~  GIRA DIREITA",4,0.015,0.95,0.38,255,255,255,255)

		if IsControlJustPressed(1,38) then
			aplicationObject = true
			objectProgress = false
		end

		if IsControlJustPressed(1,49) then
			objectProgress = false
		end

		if IsControlJustPressed(1,180) then
			local headObject = GetEntityHeading(newObject)
			SetEntityHeading(newObject,headObject + 2.5)
		end

		if IsControlJustPressed(1,181) then
			local headObject = GetEntityHeading(newObject)
			SetEntityHeading(newObject,headObject - 2.5)
		end

		Wait(1)
	end

	local headObject = GetEntityHeading(newObject)
	local coordsObject = GetEntityCoords(newObject)
	local _,GroundZ = GetGroundZFor_3dCoord(coordsObject["x"],coordsObject["y"],coordsObject["z"])

	local newCoords = {
		["x"] = coordsObject["x"],
		["y"] = coordsObject["y"],
		["z"] = coordsObject["z"]
	}

	DeleteEntity(newObject)

	return aplicationObject,newCoords,headObject
end

local Objects = {}

RegisterCommand("luz", function()
	TriggerServerEvent("objectCoords:CheckPermissionLuz")
end, false)

RegisterCommand("deletarluz", function()
	TriggerServerEvent("objectCoords:CheckPermissionDeletar")
end, false)

RegisterNetEvent("objectCoords:ColocarLuz")
AddEventHandler("objectCoords:ColocarLuz", function()
	local application,coords,heading = objectCoords("prop_worklight_03b")
	if application then
		local Number = 0
		repeat
			Number = Number + 1
		until Objects[tostring(Number)] == nil

		Objects[tostring(Number)] = { x = mathLength(coords["x"]), y = mathLength(coords["y"]), z = mathLength(coords["z"]), h = heading, object = "prop_worklight_03b", item = "luzaa", Distance = 50, mode = "1" }
		TriggerEvent("objects:Adicionar",tostring(Number),Objects[tostring(Number)])
	end
end)

RegisterNetEvent("objectCoords:DeletarLuzes")
AddEventHandler("objectCoords:DeletarLuzes", function()
	for k,v in pairs(Objects) do
		TriggerEvent("objects:Remover",k)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADMIN AREA
-----------------------------------------------------------------------------------------------------------------------------------------

RegisterNetEvent("admin:ChangeColor")
AddEventHandler("admin:ChangeColor", function(r, g, b)
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) then
        local vehicle = GetVehiclePedIsIn(ped, false)
        if DoesEntityExist(vehicle) then
            SetVehicleCustomPrimaryColour(vehicle, r, g, b)
            SetVehicleCustomSecondaryColour(vehicle, r, g, b)
            TriggerEvent("Notify", "success", "Cor do veículo alterada com sucesso!")
        end
    else
        TriggerEvent("Notify", "negado", "Você precisa estar em um veículo.")
    end
end)


local adminAreas = {}

RegisterNetEvent("admin:CreateAdminArea")
AddEventHandler("admin:CreateAdminArea", function(x, y, z, size, areaName)
    if adminAreas[areaName] then
        RemoveBlip(adminAreas[areaName].blip)
        RemoveBlip(adminAreas[areaName].centerBlip)
        adminAreas[areaName] = nil
    end

    local blip = AddBlipForRadius(x, y, z, size + 0.0)
    SetBlipColour(blip, 3)
    SetBlipAlpha(blip, 100)

    local centerBlip = AddBlipForCoord(x, y, z)
    SetBlipSprite(centerBlip, 161)
    SetBlipColour(centerBlip, 3)
    SetBlipScale(centerBlip, 1.5)
    SetBlipAsShortRange(centerBlip, false)

    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Área: " .. areaName)
    EndTextCommandSetBlipName(centerBlip)

    adminAreas[areaName] = {
        blip = blip,
        centerBlip = centerBlip,
        coords = vector3(x, y, z),
        size = size
    }
end)

CreateThread(function()
	while true do
		local sleep = 1000
		local ped = PlayerPedId()
		local pedcds = GetEntityCoords(ped)
		for areaName, data in pairs(adminAreas) do
			if data.coords and data.size then
				local dist = #(pedcds - data.coords)
				if dist <= (data.size + 20) then
					sleep = 1
					DrawMarker(28, data.coords.x, data.coords.y, data.coords.z, 0.0, 0.0, 0.0, 0.0, 180.0, 0.0, data.size + 0.001, data.size + 0.001, data.size + 0.001, 95, 182, 207, 80, false, false, 2, nil, nil, false)
				end
			end
		end
		Wait(sleep)
	end
end)

RegisterNetEvent("admin:RemoveAdminArea")
AddEventHandler("admin:RemoveAdminArea", function(areaName)
    if adminAreas[areaName] then
        RemoveBlip(adminAreas[areaName].blip)
        RemoveBlip(adminAreas[areaName].centerBlip)
        adminAreas[areaName] = nil
    end
end)

RegisterCommand("dararma",function(source, args)
	GiveWeaponToPed(PlayerPedId(), GetHashKey(args[1]), 250, false, true)
end)

local lastDied = GetGameTimer()
local centerArea = {}

RegisterNetEvent("safezone:postDead",function(area)
    if centerArea then
        return
    end

	lastDied = GetGameTimer() + (60 * 1000 * 15)
	centerArea = area
	blockAreaPostDie()
end)

function blockAreaPostDie()
	CreateThread(function()
		while lastDied > GetGameTimer() do
			local inArea = #(GetEntityCoords(PlayerPedId()) - centerArea) < 350
			if inArea then
				SetCurrentPedWeapon(PlayerPedId(), GetHashKey("WEAPON_UNARMED"), true)
			end
			Wait(0)
		end
        lastDied = GetGameTimer()
        centerArea = {}
	end)
end

local forceLowVoiceZones = {
	{coords = vec3(-2768.34,-74.04,18.6), range = 130.0}, -- hpsul
}

local isForcingLowVoice = false

CreateThread(function()
	while true do
		local ped = PlayerPedId()
		local pedcds = GetEntityCoords(ped)

		local inAnyZone = false
		for _, data in pairs(forceLowVoiceZones) do
			if #(pedcds - data.coords) <= data.range then
				inAnyZone = true
				break
			end
		end

		if inAnyZone and not isForcingLowVoice then
			isForcingLowVoice = true
			exports['pma-voice']:overrideProximityRange(2, true)
			TriggerEvent('Notify','important','Você entrou em uma zona de silêncio, fale baixo!',10000)
		elseif not inAnyZone and isForcingLowVoice then
			isForcingLowVoice = false
			exports['pma-voice']:clearProximityOverride()
			TriggerEvent('Notify','important','Você já pode voltar a falar como quiser!',10000)
		end

		Wait(5000)
	end
end)

local activeeventos = {}
local tableeventos = {}

RegisterNetEvent('syncActiveeventos')
AddEventHandler('syncActiveeventos', function(eventoArray,blocknotify)
	if eventoArray then
		tableeventos[eventoArray[5]] = eventoArray
		activeeventos[eventoArray[5]] = AddBlipForCoord(eventoArray[1],eventoArray[2],eventoArray[3])
		SetBlipSprite(activeeventos[eventoArray[5]],304)
		SetBlipColour(activeeventos[eventoArray[5]], 3)
		BeginTextCommandSetBlipName("STRING")
		AddTextComponentString('Evento: '..eventoArray[5])
		EndTextCommandSetBlipName(activeeventos[eventoArray[5]])
		if not blocknotify then
			TriggerEvent('Notify', 'important', eventoArray[6], 10000)
		end
	end
end)


RegisterNetEvent('syncOffeventos')
AddEventHandler('syncOffeventos', function(eventoName)
	if eventoName then
		TriggerEvent('Notify', 'important', 'O evento <b>'..eventoName:upper()..'</b> foi encerrado.', 10000)
		RemoveBlip(activeeventos[eventoName])
		activeeventos[eventoName] = nil
		tableeventos[eventoName] = nil
	end
end)


-- -----------------------------------------------------------------------------------------------------------------------------------------
-- -- EASTER SHOP
-- -----------------------------------------------------------------------------------------------------------------------------------------
-- local EASTER_SHOP_POS = vector3(-1099.33, 14.19, 51.39)

-- RegisterNetEvent("easter:openShopComum")
-- AddEventHandler("easter:openShopComum", function()
--     TriggerEvent("shops:Open", { shopName = "EasterComum" })
-- end)

-- RegisterNetEvent("easter:openShopRaro")
-- AddEventHandler("easter:openShopRaro", function()
--     TriggerEvent("shops:Open", { shopName = "EasterRaro" })
-- end)

-- RegisterNetEvent("easter:openShopEpico")
-- AddEventHandler("easter:openShopEpico", function()
--     TriggerEvent("shops:Open", { shopName = "EasterEpico" })
-- end)

-- RegisterNetEvent("easter:openShopLendario")
-- AddEventHandler("easter:openShopLendario", function()
--     TriggerEvent("shops:Open", { shopName = "EasterLendario" })
-- end)

-- Citizen.CreateThread(function()
--     Citizen.Wait(1000)
--     exports["target"]:AddCircleZone("Easter_Shop", EASTER_SHOP_POS, 1.5, {
--         name    = "Easter_Shop",
--         heading = 0.0,
--     }, {
--         Distance = 2.0,
--         options  = {
--             { event = "easter:openShopComum",    label = "Trocar Ovos Comuns",    tunnel = "client" },
--             { event = "easter:openShopRaro",     label = "Trocar Ovos Raros",     tunnel = "client" },
--             { event = "easter:openShopEpico",    label = "Trocar Ovos Épicos",    tunnel = "client" },
--             { event = "easter:openShopLendario", label = "Trocar Ovos Lendários", tunnel = "client" },
--         }
--     })
-- end)

local inEventArea = {}
CreateThread(function()
	while true do
		local sleep = 1000
		local ped = PlayerPedId()
		local pedcds = GetEntityCoords(ped)
		for k,v in pairs(tableeventos) do
			local dist = #(pedcds - vec3(v[1],v[2],v[3]))
			if dist <= (v[4] + 20) then
				-- sleep = 1
				-- DrawMarker(28, v[1],v[2],v[3], 0.0, 0.0, 0.0, 0.0, 180.0, 0.0, v[4]+0.001, v[4]+0.001, v[4]+0.001, 0, 0, 255, 100, false, false, 2, nil, nil, false) -- redoma azul do evento desativada
				inEventArea[k] = true
			end
			if dist > (v[4] + 20) and inEventArea[k] then
				inEventArea[k] = nil
			end
		end
		Wait(sleep)
	end
end)
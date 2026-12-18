------------------------------------------------------------------------------------------------------------------------  
-- # Utils: funções utils que podem ser modificadas de acordo com a necessidade.
------------------------------------------------------------------------------------------------------------------------ 

-- # Função para checar se está morto
isDead = function()
    return (GetEntityHealth(PlayerPedId()) <= 101)
end

-- # Desbugar/desgrudar props que estejam grudados no ped.
-- detachAllObjectsFromPed = function()
--     local objectList = GetGamePool("CObject")
--     for ind,obj in pairs(objectList) do
--         if GetEntityAttachedTo(obj) == PlayerPedId() then
--             DetachEntity(obj)
--             DeleteEntity(obj)
--         end
--     end
-- end

-- RegisterCommand("desbugar",detachAllObjectsFromPed)

-- # Esconder/mostrar a hud.
toggleHud = function(toggle)
    -- TriggerEvent('HUD:Active', toggle)
end

-- # Iniciar uma progress bar para o jogador.
createProgressBar = function(time,text)
    TriggerEvent("createProgressBar",time,text)
end

-- # Dar uma arma para uma ped.
giveWeaponToPed = function(ped,weapon_hash,ammo)
    if not ammo or ammo == 0  then
        ammo = 0
        if weapon_hash == PETROLCAN then
            ammo = 100
        end
    end
    GiveWeaponToPed(ped,weapon_hash,ammo,false)
end

-- # Remover todas as armas de um ped.
PETROLCAN = GetHashKey("WEAPON_PETROLCAN")
UNNARMED = GetHashKey("WEAPON_UNARMED")
removeAllWeaponsFromPed = function(ped)
    RemoveAllPedWeapons(ped)
    SetCurrentPedWeapon(ped,UNNARMED,true)
end

-- # Adicionar um componente à arma de um ped (attachs)
addComponentToPedWeapon = function(ped,weapon_hash,component_hash)
    GiveWeaponComponentToPed(ped,weapon_hash,component_hash)
end

-- # Dar munição de uma arma para um ped.
setPedWeaponAmmo = function(ped,weapon_hash,ammo)
    SetPedAmmo(ped,weapon_hash,ammo)
end

-- # Criar um texto 3D para o jogador.
draw3dtext = function(x,y,z,t)
	local _,_x,_y = World3dToScreen2d(x,y,z)
	SetTextFont(4)
	SetTextScale(0.35,0.35)
	SetTextEntry("STRING")
	SetTextCentre(1)
	AddTextComponentString(t)
	DrawText(_x,_y)
end

-- # drawMrkr: hologram, x, y, z, *colorTable, *size
-- # * optional
drawMrkr = function(m,x,y,z,c,s)
    local sz = 0.3
    local r,g,b,a = table.unpack({255,255,255,255})
    if c and type(c) == "table" then r,g,b,a = table.unpack(c) end
    if s then sz = s end
    DrawMarker(m,x,y,z,0,0,0,0,0.0,0.0,sz,sz,sz,r,g,b,a,0,0,0,1)
end

loadAnimDictionary = function(dict)
	if not HasAnimDictLoaded(dict) then
		RequestAnimDict(dict)
		local t = 5000
		while not HasAnimDictLoaded(dict) and t > 0 do
			Citizen.Wait(0)
		end
	end
	return true
end

loadModel = function(modelName)
	if not HasModelLoaded(GetHashKey(modelName)) then
		RequestModel(modelName)
		local t = 5000
		while not HasModelLoaded(modelName) and t > 0 do
			Citizen.Wait(0)
		end
	end
	return GetHashKey(modelName)
end

-- # Animação tablet

local tabletObjects = {}

playTabletAnim = function()
    RequestAnimDict("amb@world_human_clipboard@male@base")
    while not HasAnimDictLoaded("amb@world_human_clipboard@male@base") do
      Citizen.Wait(0)
    end
    local object = CreateObject(GetHashKey("prop_cs_tablet"), 0, 0, 0, true, true, true)
    AttachEntityToEntity(object, GetPlayerPed(-1), GetPedBoneIndex(GetPlayerPed(-1),60309), 0, 0, 0, 0, 0.0, 0.0, true, true, false, true, 1, true)
    TaskPlayAnim( PlayerPedId(),"amb@world_human_clipboard@male@base","base", 2.0, 2.0, 1.0, 1, 1, 0, 0, 0 )
    table.insert(tabletObjects,object)
end

stopTabletAnim = function()
    for k,v in pairs(tabletObjects) do
        DeleteObject(v)
        tabletObjects[k] = nil
    end
    ClearPedTasks(PlayerPedId())
end

AddEventHandler('onResourceStop', function(resourceName)
	if (GetCurrentResourceName() == resourceName) then
        stopTabletAnim()
	end
end)

lockPlayerActions = function(bool)
    SetPlayerControl(PlayerId(),not bool)
    LocalPlayer.state.animBlocked = bool
    LocalPlayer.state.inventoryBlocked = bool
end


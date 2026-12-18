-----------------------------------------------------------------------------------------------------------------------------------------
-- SCRIPT STANDALONE FEITO PARA ANIMAÇOES CUSTOMS REALIZADA NA BAGDAD STORE
-----------------------------------------------------------------------------------------------------------------------------------------

local object = nil
local PlayerProps = {}
local gndPlayerParticles = {}
local execanim = false
local couple = false

-----------------------------------------------------------------------------------------------------------------------------------------
-- EVENTO PRINCIPAL
-----------------------------------------------------------------------------------------------------------------------------------------

RegisterNetEvent('gndemotes')
AddEventHandler('gndemotes', function(nome)
    local ped = PlayerPedId()
    if GetEntityHealth(ped) > 101 then
        ApagarTodosOsProps()
        for _, emote in pairs(config.animacoes) do
            if not IsPedInAnyVehicle(ped) and not emote.carros then
                if nome == emote.nome then
                    if emote.couple then
						if not couple then 
							local PlayerProx = GetActivePlayers()
							local PlayerOfc = PlayerPedId()
							for _, v in ipairs(PlayerProx) do
								local PedPlayerProx = GetPlayerPed(v)
								if PlayerOfc ~= PedPlayerProx then
									local PlayerOfcCoords = GetEntityCoords(PlayerOfc)
									local PedPlayerProxCoords = GetEntityCoords(PedPlayerProx)
									if GetDistanceBetweenCoords(PlayerOfcCoords.x, PlayerOfcCoords.y, PlayerOfcCoords.z, PedPlayerProxCoords.x, PedPlayerProxCoords.y, PedPlayerProxCoords.z, true) <= 1 then
										local IdPlayerProx = GetPlayerServerId(PegarPedDoPlayer(PedPlayerProx))
										local IdPlayer = GetPlayerServerId(PegarPedDoPlayer(PlayerPedId()))
	
										if IdPlayerProx ~= IdPlayer and IdPlayerProx ~= 0 then
											local valor = nil

											local kid = emote.otoscopiokid
											if emote.maca then
												valor = "MACA"
											elseif emote.cadeiraderodas then
												valor = "CADEIRADERODAS"
											elseif emote.otoscopiokid then
												valor = "OTOSCOPIOKID"
											elseif emote.otoscopio then
												valor = "OTOSCOPIO"
											elseif emote.doublelovepack then
												valor = "DOUBLELOVEPACK"
											elseif emote.doublelovepack2 then
												valor = "DOUBLELOVEPACK2"
											end
											
											TriggerServerEvent("gnd:enviarparaoplayertwo", IdPlayerProx, IdPlayer, emote.nome, emote.request, emote.dict01, emote.anim01, emote.dict02, emote.anim02, emote.flag01, emote.flag02, emote.osso, emote.ajustex, emote.ajustey, emote.ajustez, emote.ajusterx, emote.ajustery, emote.ajusterz, valor)
											Notificar("Você solicitou permissão para a pessoa mais proxima")
										end
									end
								end
							end
						else
							Notificar("Cancele a animação anterior, antes de iniciar outra!")
						end
					else
                        if emote.extra then
                            emote.extra()
                        end
                        if emote.pos1 and emote.dict then
							print("ALO")
                            CriarObjeto(emote.dict, emote.anim, emote.prop, emote.flag01, emote.hand, emote.pos1, emote.pos2, emote.pos3, emote.pos4, emote.pos5, emote.pos6)
                        elseif emote.prop and emote.dict then
                            CriarObjeto(emote.dict, emote.anim, emote.prop, emote.flag01, emote.hand, 0, 0, 0, 0, 0, 0)
                        elseif emote.prop and not emote.dict then
                            local coords = GetOffsetFromEntityInWorldCoords(PlayerPedId(), 0.0, 0.0, -5.0)
                            local prop = emote.prop
                            local hand = emote.hand
                            if emote.pos1 then
                                CriarObjeto("", "", emote.prop, emote.flag01, emote.hand, emote.pos1, emote.pos2, emote.pos3, emote.pos4, emote.pos5, emote.pos6)
                            else
								CriarObjeto("", "", emote.prop, emote.flag01, emote.hand, 0, 0, 0, 0, 0, 0)
                            end
                        elseif emote.dict then
                            IniciarAnimacao(ped, emote.dict, emote.anim, emote.flag01)
                        end
                    end
				end
            end
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- EVENTOS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("gnd:enviarparaoplayertwoclient")
AddEventHandler("gnd:enviarparaoplayertwoclient", function(src, nome, request, dict01, anim01, dict02, anim02, flag01, flag02, osso, ajustex, ajustey, ajustez, ajusterx, ajustery, ajusterz, valor)
	execanim = true
	if execanim then
		if request then
			Notificar("Gostaria fazer o gesto "..nome:upper().. " comigo? Y Para Aceitar / U Para Recusar")
			CreateThread(function()
				while execanim do
					Wait(1)
					if IsControlJustPressed(0, 246) then
						local ped = PlayerPedId()
						local boneid = GetPedBoneIndex(ped, osso)

						AttachEntityToEntity(ped, GetPlayerPed(GetPlayerFromServerId(src)), boneid, ajustex, ajustey, ajustez, ajusterx, ajustery, ajusterz, true, true, false, true, 1, true)
						TriggerServerEvent("gnd:confirmadoattachbone", src, dict01, anim01, flag01, valor)
						IniciarAnimacao(ped, dict02, anim02, flag02)
						couple = true
						DisableIdleCamera(true)
						break
					elseif IsControlJustPressed(0, 303) then
						break
					end
				end
			end)
		else
			local ped = PlayerPedId()
			AttachEntityToEntity(ped, GetPlayerPed(GetPlayerFromServerId(src)), GetPedBoneIndex(PlayerPedId(), osso), ajustex, ajustey, ajustez, ajusterx, ajustery, ajusterz, false, false, false, false, 2, true)
			TriggerServerEvent("gnd:confirmadoattachbone", src, dict01, anim01, flag01)
			IniciarAnimacao(ped, dict02, anim02, flag02)
			couple = true
		end
		SetTimeout(12000, function()
			execanim = false
		end)
	end
end)

RegisterNetEvent("gnd:confirmadoattachbonecl")
AddEventHandler("gnd:confirmadoattachbonecl", function(src, dict01, anim01, flag01, valor)
	local ped = PlayerPedId()
	IniciarAnimacao(ped, dict01, anim01, flag01)
	DisableIdleCamera(true)
	couple = true
		if valor == "CADEIRADERODAS" then
			CriarObjeto("gndempurrandochairwhell@animations","gndempurrandochairwhell_clip","gnd_cadeira_de_rodas_prop",50,28422,0.81,0.09,-0.24,51.64,-91.5,160.97)
		elseif valor == "MACA" then
			CriarObjeto("gndempurrandomacasospackhospital@animations","gndempurrandomacasospackhospital_clip","gnd_maca_socorros",50,26614,1.17,-0.23,-0.05,-101.17,-258.46,5.43)
		elseif valor == "OTOSCOPIO" then
			CriarObjeto("gndostopiomedic@animations","gndostopiomedic_clip","gnd_ostopio_medic_prop",15,28422,0.06,0.07,0.01,-104.0,182.0,24.4)
		elseif valor == "OTOSCOPIOKID" then
			CriarObjeto("gndkidotoscopiomedic@animations","gndkidotoscopiomedic_clip","gnd_ostopio_medic_prop",15,28422,-0.06,0.06,-0.01,-93.73,-185.5,-24.72)
		elseif valor == "DOUBLELOVEPACK" then
			CriarObjeto("gndmalequeromantico@animations","gndmalequeromantico_clip","bagdad_alianca",15,60309,0.05,0.0,0.05,-160.06,-51.34,-90.6)
		elseif valor == "DOUBLELOVEPACK2" then
			CriarObjeto("gndmalequeromantico2@animations","gndmalequeromantico2_clip","bagdad_alianca",15,60309,0.05,0.0,0.05,-160.06,-51.34,-90.6)
		end
end)

RegisterNetEvent("gnd:syncdetach")
AddEventHandler("gnd:syncdetach", function(src)
	couple = false
    local TargetPED = GetPlayerPed(GetPlayerFromServerId(src))
	local jogador = GetPlayerPed(-1)
    ClearPedTasks(PlayerPedId())
    ClearPedSecondaryTask(PlayerPedId())
    ClearPedTasks(src)
    ClearPedSecondaryTask(src)
	DisableIdleCamera(false)
	ApagarTodosOsProps()
    if DoesEntityExist(PlayerPedId()) and DoesEntityExist(TargetPED) then
        DetachEntity(jogador, true, false)
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- F6 CANCELAR ANIMAÇOES
-----------------------------------------------------------------------------------------------------------------------------------------

RegisterKeyMapping('gndstopAnim', 'Cancelar animações', 'keyboard', 'F6')
RegisterCommand('gndstopAnim', function(args, rawCommand, source)
	local Ped = PlayerPedId()

	local protecteAnimation = LocalPlayer.state.protectedAnimation
	if protecteAnimation then
		return
	end

    if not IsPauseMenuActive() and not LocalPlayer["state"]["Handcuff"] and not LocalPlayer["state"]["disablePhone"] and GetEntityHealth(Ped) > 101 and not LocalPlayer["state"]["Cancel"] and LocalPlayer["state"]["Active"] and not IsPedReloading(Ped) then
		if couple then
			local PlayerProx = GetActivePlayers()
			local PlayerOfc = PlayerPedId()
			for _, v in ipairs(PlayerProx) do
				local PedPlayerProx = GetPlayerPed(v)
				if PlayerOfc ~= PedPlayerProx then
					local PlayerOfcCoords = GetEntityCoords(PlayerOfc)
					local PedPlayerProxCoords = GetEntityCoords(PedPlayerProx)
					if GetDistanceBetweenCoords(PlayerOfcCoords.x, PlayerOfcCoords.y, PlayerOfcCoords.z, PedPlayerProxCoords.x, PedPlayerProxCoords.y, PedPlayerProxCoords.z, true) <= 4 then
						local IdPlayerProx = GetPlayerServerId(PegarPedDoPlayer(PedPlayerProx))
						local IdPlayer = GetPlayerServerId(PegarPedDoPlayer(PlayerPedId()))
						if IdPlayerProx ~= IdPlayer and IdPlayerProx ~= 0 then
							TriggerServerEvent("gnd:syncstopshare", IdPlayer, IdPlayerProx)
							TriggerServerEvent("gnd:syncstopshare", IdPlayerProx, IdPlayer)
							couple = false
						end
					end
				end
			end
		else
			ApagarTodosOsProps()
			ApagarTodasAsParticulas()
			ClearPedTasks(PlayerPedId())
			ResetPedMovementClipset(PlayerPedId())
		end
	end
end)

AddEventHandler('onResourceStop', function(resource)
	if resource == GetCurrentResourceName() then
		DetachEntity(GetPlayerPed(-1), true, false)
		ApagarTodosOsProps()
		ClearPedTasksImmediately(GetPlayerPed(-1))
		ResetPedMovementClipset(PlayerPedId())
	end
end)

AddEventHandler('playerDropped', function (reason)
	ApagarTodosOsProps()
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNCS
-----------------------------------------------------------------------------------------------------------------------------------------

function CriarObjeto(dict, anim, prop, flag, hand, pos1, pos2, pos3, pos4, pos5, pos6)
    local ped = PlayerPedId()
    RequestModel(GetHashKey(prop))
    while not HasModelLoaded(GetHashKey(prop)) do
        Citizen.Wait(10)
    end
    if pos1 then
        local coords = GetOffsetFromEntityInWorldCoords(ped, 0.0, 0.0, -5.0)
        object = CreateObject(GetHashKey(prop), coords.x, coords.y, coords.z, true, true, true)
        SetEntityCollision(object, false, false)
        AttachEntityToEntity(object, ped, GetPedBoneIndex(ped, hand), pos1, pos2, pos3, pos4, pos5, pos6, true, true, false, true, 1, true)
        table.insert(PlayerProps, object)
        SetModelAsNoLongerNeeded(object)
		IniciarAnimacao(ped, dict, anim, flag)
    else
        local coords = GetOffsetFromEntityInWorldCoords(ped, 0.0, 0.0, -5.0)
        object = CreateObject(GetHashKey(prop), coords.x, coords.y, coords.z, true, true, true)
        SetEntityCollision(object, false, false)
        AttachEntityToEntity(object, ped, GetPedBoneIndex(ped, hand), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, false, false, false, false, 2, true)
        table.insert(PlayerProps, object)
        SetModelAsNoLongerNeeded(prop)
		IniciarAnimacao(ped, dict, anim, flag)
    end
    Citizen.InvokeNative(0xAD738C3085FE7E11, object, true, true)
end

function Notificar(message)
    SetNotificationTextEntry("STRING")
    AddTextComponentString(message)
    DrawNotification(0, 1)
end

function ApagarTodosOsProps()
    for _, v in pairs(PlayerProps) do
        DeleteEntity(v)
    end
end

function ApagarTodasAsParticulas()
    for _, v in pairs(gndPlayerParticles) do
        StopParticleFxLooped(v, true)
    end
end

function PegarPedDoPlayer(ped)
    for _, player in ipairs(GetActivePlayers()) do
        if GetPlayerPed(player) == ped then
            return player
        end
    end
    return -1
end

function IniciarAnimacao(user, dict, anim, flag)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(0)
    end
    TaskPlayAnim(user, dict, anim, 4.0, 4.0, -1, flag, 0.0)
end
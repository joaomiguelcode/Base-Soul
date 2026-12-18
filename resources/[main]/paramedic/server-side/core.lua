-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRPC = Tunnel.getInterface("vRP")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
vCLIENT = Tunnel.getInterface("paramedic")
vKEYBOARD = Tunnel.getInterface("keyboard")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Blood = {}
local BloodCollectionCooldown = {}
local PendingBloodCollect     = {}  
local UnconsciousAlertSent = {}
local UnconsciousAlertTargets = {}
local UnconsciousAlertCoords = {}

local function clearUnconsciousAlertForPassport(Passport)
	if not Passport then return end
	local coords = UnconsciousAlertCoords[Passport]
	local targets = UnconsciousAlertTargets[Passport]
	if coords and targets then
		for _, src in ipairs(targets) do
			if src then
				TriggerClientEvent("paramedic:RemoveUnconsciousBlip", src, coords.x, coords.y, coords.z)
			end
		end
	end
	UnconsciousAlertSent[Passport] = nil
	UnconsciousAlertTargets[Passport] = nil
	UnconsciousAlertCoords[Passport] = nil
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- CONFIGURAÇÃO - ÁREAS PERMITIDAS PARA MORPHINE
-----------------------------------------------------------------------------------------------------------------------------------------
local MorphineAreas = {
	["HPi01"] = {
		coords = vector3(175.73,1688.72,227.91),
		radius = 30.0,
		name = "Hospital HPI 01"
	},
	["HPi02"] = {
		coords = vector3(761.21,3401.46,62.5),
		radius = 35.0,
		name = "Hospital HPI 02"
	},
	["HPi002"] = {
		coords = vector3(-3105.27,1729.15,39.26),
		radius = 35.0,
		name = "Hospital HPI 002"
	},
    ["HPi03"] = {
		coords = vector3(-998.13,-2717.6,13.75),
		radius = 30.0,
		name = "Hospital HPI 03"
	},
	["HPi01-2"] = {
		coords = vector3(-341.09,-2782.24,4.99),
		radius = 30.0,
		name = "Hospital HPI 01"
	},
    ["HPi01-3"] = {
		coords = vector3(1736.08,6497.29,64.92),
		radius = 70.0,
		name = "Hospital HPI 01"
	},
    ["HPi01-4"] = {
		coords = vector3(-822.52,173.16,71.48),
		radius = 25.0,
		name = "Hospital HPI 01"
	},
}

local function IsInMorphineArea(source)
	local Ped = GetPlayerPed(source)
	if not Ped or Ped == 0 then return false end
	
	local Coords = GetEntityCoords(Ped)
	
	for areaName, areaData in pairs(MorphineAreas) do
		local distance = #(Coords - areaData.coords)
		if distance <= areaData.radius then
			return true, areaData.name
		end
	end
	
	return false, nil
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PARAMEDIC:REPOSED
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("blocklisthp",function(source,args)
    local source = source
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasGroup(Passport,"Paramedic01",1) then
            if args[1] and args[2] then
                if args[1] == "add" then
                    vRP._SetPermission(parseInt(args[2]),"BlackList")
                    Player(vRP.Source(parseInt(args[2])))["state"]["BlackList"] = true
                    TriggerClientEvent("Notify",source,"sucesso","Player adicionado na BlackList.",5000)
                elseif args[1] == "remove" then
                    vRP._RemovePermission(parseInt(args[2]),"BlackList")
                    Player(vRP.Source(parseInt(args[2])))["state"]["BlackList"] = false
                    TriggerClientEvent("Notify",source,"sucesso","Player removido da BlackList.",5000)
                end
            end
        end
    end
end)

RegisterServerEvent("paramedic:Reposed")
AddEventHandler("paramedic:Reposed", function(Entitys)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and vRP.GetHealth(source) > 100 and vRP.GetHealth(Entitys) > 100 then
		if vRP.HasService(Passport,"Paramedic01") or vRP.HasService(Passport,"Paramedic02") then
            if Player(Entitys)["state"]["BlackList"] then
                TriggerClientEvent("Notify",source,"negado","Player na BlackList.",5000)
                return
            end
			local Keyboard = vKEYBOARD.keySingle(source,"Segundos:")
			if Keyboard then
				if parseInt(Keyboard[1]) > 0 then
					local OtherPassport = vRP.Passport(Entitys)
					local Identity = vRP.Identity(OtherPassport)
					local PlayerTimer = parseInt(Keyboard[1] * 60)
					if Identity then
						if vRP.Request(source,"Adicionar <b>"..Keyboard[1].." Segundos</b> de repouso em <b>"..Identity["name"].."</b>?") then
							TriggerClientEvent("Notify",source,"important","Aplicou <b>"..Keyboard[1].." Segundos</b> de repouso.",false,10000)
							TriggerEvent("Reposed",Entitys,OtherPassport,PlayerTimer)
						end
					end
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PARAMEDIC:TREATMENT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("paramedic:Treatment")
AddEventHandler("paramedic:Treatment", function(Entitys)
	local source = source
	local Passport = vRP.Passport(source)
	
	if Passport and vRP.GetHealth(source) > 100 and vRP.GetHealth(Entitys) > 100 then
		local OtherPassport = vRP.Passport(Entitys)
		local Identity = vRP.Identity(OtherPassport)
		local MedicIdentity = vRP.Identity(Passport)

		if Player(Entitys)["state"]["BlackList"] then
			TriggerClientEvent("Notify", source, "negado", "Player na BlackList.", 5000)
			return
		end

		-- if not vRP.ConsultItem(Passport, "bolsadesangue", 1) then
		-- 	TriggerClientEvent("Notify", source, "negado", "Você precisa de uma bolsa de sangue para realizar o tratamento.", 5000)
		-- 	return
		-- end
		
		if Identity then
			local isInBed = Player(Entitys)["state"]["InBed"]
			
			if not isInBed then
				TriggerClientEvent("Notify", source, "negado", "O paciente precisa estar deitado na maca para receber tratamento!", 5000)
				TriggerClientEvent("Notify", Entitys, "important", "Você precisa estar deitado em uma maca para receber tratamento.", 5000)
				return
			end
			
			TriggerClientEvent("Notify", source, "important", "Aguardando resposta do paciente...", 5000)
			
			if vRP.Request(Entitys, "Aceitar tratamento médico de <b>"..MedicIdentity["name"].." "..MedicIdentity["name2"].."</b> por <b>$4.000</b>?") then
				-- local itemData = vRP.InventoryItemAmount(Passport, "bolsadesangue")
				-- if itemData[1] < 1 then
				-- 	TriggerClientEvent("Notify", source, "negado", "Você não possui uma bolsa de sangue para realizar o tratamento.", 5000)
				-- 	TriggerClientEvent("Notify", Entitys, "negado", "O médico não possui uma bolsa de sangue para realizar o tratamento.", 5000)
				-- 	return
				-- end
				-- vRP.TakeItem(Passport, itemData[2], 1)
				
				if vRP.PaymentFull(OtherPassport, 4000) then
					vRP._GiveBank(Passport, 4000)	
					
					Player(Entitys)["state"]["Commands"] = true
					Player(Entitys)["state"]["Buttons"] = true
					
					if not Blood[OtherPassport] then
						Blood[OtherPassport] = os.time() + 1800
					end

					local PedMedic = GetPlayerPed(source)
					local CoordsMedic = GetEntityCoords(PedMedic)
					local PedPatient = GetPlayerPed(Entitys)
					local CoordsPatient = GetEntityCoords(PedPatient)

					vRPC._playAnim(source, true, {"amb@prop_human_parking_meter@female@idle_a", "idle_a_female"}, true)

					TriggerEvent("Reposed", Entitys, OtherPassport, 380)
					TriggerClientEvent("target:StartTreatment", Entitys)
					TriggerClientEvent("Notify", source, "sucess", "O tratamento foi iniciado com sucesso! Você recebeu <b>$4.000</b>.", 5000)
					TriggerClientEvent("Notify", Entitys, "sucess", "O seu tratamento foi iniciado. Você pagou <b>$4.000</b>.", 5000)
					
					exports["vrp"]:Embed("tratamento",
						"**Médico:** " .. Passport .. " (" .. MedicIdentity["name"] .. " " .. MedicIdentity["name2"] .. ")" ..
						"\n**Paciente:** " .. OtherPassport .. " (" .. Identity["name"] .. " " .. Identity["name2"] .. ")" ..
						"\n**Valor:** $3.000" ..
						"\n**Local (Médico):** " .. mathLength(CoordsMedic["x"]) .. ", " .. mathLength(CoordsMedic["y"]) .. ", " .. mathLength(CoordsMedic["z"]) ..
						"\n**Local (Paciente):** " .. mathLength(CoordsPatient["x"]) .. ", " .. mathLength(CoordsPatient["y"]) .. ", " .. mathLength(CoordsPatient["z"]) ..
						"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
					0x2ecc71)
				else
					TriggerClientEvent("Notify", source, "negado", "O paciente não possui dinheiro suficiente para o tratamento!", 5000)
					TriggerClientEvent("Notify", Entitys, "negado", "Você não possui <b>$4.000</b> para pagar o tratamento.", 5000)
				end
			else
				TriggerClientEvent("Notify", source, "negado", "O paciente recusou o tratamento.", 5000)
				TriggerClientEvent("Notify", Entitys, "important", "Você recusou o tratamento médico.", 5000)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PARAMEDIC:REVIVE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("paramedic:Revive")
AddEventHandler("paramedic:Revive",function(Entitys)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and vRP.GetHealth(Entitys) <= 100 then
		local isCupula = vRP.HasGroup(Passport, "Cupula")
		if vRP.HasService(Passport,"Paramedic01") or vRP.HasService(Passport,"Bombeiro") or vRP.HasService(Passport,"Paramedic02") or (vRP.HasService(Passport,"APH") and vRP.HasService(Passport,"Police")) or isCupula then
			local OtherPassport = vRP.Passport(Entitys)
			local isAPH = vRP.HasService(Passport,"APH")
			local patientHasMoney = not isAPH and not isCupula and OtherPassport and (vRP.ConsultItem(OtherPassport, "dollars", 6000) or (vRP.GetBank(Entitys) or 0) >= 6000)

			if not isAPH and not isCupula and not patientHasMoney then
				if not vRP.Request(source, "O paciente não tem dinheiro para custear o tratamento, deseja continuar com a reanimação?", "Sim", "Não") then
					return
				end
			end

			Player(source)["state"]["Cancel"] = true
			local PedMedic = GetPlayerPed(source)
			local CoordsMedic = GetEntityCoords(PedMedic)
			local PedPatient = GetPlayerPed(Entitys)
			local CoordsPatient = GetEntityCoords(PedPatient)
			
			TriggerClientEvent("Progress",source,"Reanimando",10000)
			vRPC._playAnim(source,false,{"mini@cpr@char_a@cpr_str","cpr_pumpchest"},true)

			SetTimeout(10000,function()
				vRPC._Destroy(source)
				vRP._Revive(Entitys,120)
				clearUnconsciousAlertForPassport(OtherPassport)
				TriggerClientEvent("hud:Active",Entitys,true)
				vRP._UpgradeThirst(OtherPassport,10)
				vRP._UpgradeHunger(OtherPassport,10)

				TriggerEvent("Reposed", Entitys, OtherPassport, 60)

				Player(Entitys)["state"]["Cancel"] = false
				Player(Entitys)["state"]["Buttons"] = false
				Player(Entitys)["state"]["Commands"] = false

				if not isCupula and OtherPassport then
					Player(Entitys)["state"]["APHReviveCooldown"] = os.time() + 300
					TriggerClientEvent("Notify", Entitys, "important", "Você foi reanimado. Não poderá puxar armas por <b>5 minutos</b>.", 7000)
				end

				Player(source)["state"]["Cancel"] = false
				vRPC._stopAnim(source,false)

				if not isCupula and patientHasMoney and OtherPassport and vRP.PaymentFull(OtherPassport, 6000) then
					vRP.GiveBank(Passport, 6000)
					TriggerClientEvent("Notify", source, "sucess", "Você recebeu $6.000 pela reanimação!", 5000)
					TriggerClientEvent("Notify", Entitys, "importante", "Você pagou $6.000 pela reanimação.", 5000)
				end
				
				if vRP.HasService(Passport,"APH") then
					exports["vrp"]:Embed("reanimacaoAPH",
						"**APH:** " .. Passport ..
						"\n**Reanimou:** " .. OtherPassport ..
						"\n**Local (APH):** " .. mathLength(CoordsMedic["x"]) .. ", " .. mathLength(CoordsMedic["y"]) .. ", " .. mathLength(CoordsMedic["z"]) ..
						"\n**Local (Paciente):** " .. mathLength(CoordsPatient["x"]) .. ", " .. mathLength(CoordsPatient["y"]) .. ", " .. mathLength(CoordsPatient["z"]) ..
						"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
					0xce2029)
				else
					exports["vrp"]:Embed("reanimacao",
						"**Paramédico:** " .. Passport ..
						"\n**Reanimou:** " .. OtherPassport ..
						"\n**Local (Paramédico):** " .. mathLength(CoordsMedic["x"]) .. ", " .. mathLength(CoordsMedic["y"]) .. ", " .. mathLength(CoordsMedic["z"]) ..
						"\n**Local (Paciente):** " .. mathLength(CoordsPatient["x"]) .. ", " .. mathLength(CoordsPatient["y"]) .. ", " .. mathLength(CoordsPatient["z"]) ..
						"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
					0xce2029)
				end
			end)
		end
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- BIOTRACKER:REVIVE 
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("paramedic:BioTrackerRevive")
AddEventHandler("paramedic:BioTrackerRevive",function(Entitys)
	local source = source
	local Passport = vRP.Passport(source)
	
	if not Passport or vRP.GetHealth(Entitys) > 100 then return end
	
	if not (vRP.HasGroup(Passport,"Hpi01") or vRP.HasGroup(Passport,"Hpi02") or vRP.HasGroup(Passport,"Hpi03") or vRP.HasGroup(Passport,"HPIALL")) then
		TriggerClientEvent("Notify", source, "negado", "Apenas HPIs podem usar esta função.", 5000)
		return
	end
	
	local OtherPassport = vRP.Passport(Entitys)
	if not OtherPassport then return end
	
	local hasBioTrackerCall = exports["survival"]:HasBioTrackerCall(OtherPassport)
	if not hasBioTrackerCall then
		TriggerClientEvent("Notify", source, "negado", "Este paciente não acionou o BIOTRACKER recentemente.", 5000)
		return
	end
	
	Player(source)["state"]["Cancel"] = true
	local PedMedic = GetPlayerPed(source)
	local CoordsMedic = GetEntityCoords(PedMedic)
	local PedPatient = GetPlayerPed(Entitys)
	local CoordsPatient = GetEntityCoords(PedPatient)
	
	TriggerClientEvent("Progress",source,"Reanimando (BioTracker)",8000)
	vRPC._playAnim(source,false,{"mini@cpr@char_a@cpr_str","cpr_pumpchest"},true)

	SetTimeout(8000,function()
		vRPC._Destroy(source)
		vRP._Revive(Entitys,120)
		clearUnconsciousAlertForPassport(OtherPassport)
		TriggerClientEvent("hud:Active",Entitys,true)
		vRP._UpgradeThirst(OtherPassport,10)
		vRP._UpgradeHunger(OtherPassport,10)

		TriggerEvent("Reposed", Entitys, OtherPassport, 60)

		Player(Entitys)["state"]["Cancel"] = false
		Player(Entitys)["state"]["Buttons"] = false
		Player(Entitys)["state"]["Commands"] = false

		Player(Entitys)["state"]["APHReviveCooldown"] = os.time() + 300
		TriggerClientEvent("Notify", Entitys, "important", "Você foi reanimado. Não poderá puxar armas por <b>5 minutos</b>.", 7000)

		Player(source)["state"]["Cancel"] = false
		vRPC._stopAnim(source,false)

		exports["survival"]:ClearBioTrackerCall(OtherPassport)
		
		TriggerClientEvent("Notify", source, "sucess", "Você reanimou o paciente que acionou o BIOTRACKER!", 5000)
		TriggerClientEvent("Notify", Entitys, "sucess", "Você foi reanimado pelo HPI via BioTracker!", 5000)
		
		exports["vrp"]:Embed("reanimacaobiotracker",
			"**HPI:** " .. Passport ..
			"\n**Reanimou (BioTracker):** " .. OtherPassport ..
			"\n**Local (HPI):** " .. mathLength(CoordsMedic["x"]) .. ", " .. mathLength(CoordsMedic["y"]) .. ", " .. mathLength(CoordsMedic["z"]) ..
			"\n**Local (Paciente):** " .. mathLength(CoordsPatient["x"]) .. ", " .. mathLength(CoordsPatient["y"]) .. ", " .. mathLength(CoordsPatient["z"]) ..
			"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
		0x3498db)
	end)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MORPHINE HPI
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("Morphine:Revive")
AddEventHandler("Morphine:Revive",function(Entitys)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and vRP.GetHealth(Entitys) <= 100 then
		if vRP.HasGroup(Passport,"Hpi01") or vRP.HasGroup(Passport,"Hpi02") or vRP.HasGroup(Passport,"Hpi03") then

			local inArea, areaName = IsInMorphineArea(source)
			if not inArea then
				TriggerClientEvent("Notify",source,"error","Você precisa estar em uma área hospitalar para reanimar.",5000)
				return
			end

			local targetInArea, targetAreaName = IsInMorphineArea(Entitys)
			if not targetInArea then
				TriggerClientEvent("Notify",source,"error","O paciente precisa estar em uma área hospitalar para ser reanimado.",5000)
				return
			end
			
			Player(source)["state"]["Cancel"] = true
			local OtherPassport = vRP.Passport(Entitys)
			
			local PedMedic = GetPlayerPed(source)
			local CoordsMedic = GetEntityCoords(PedMedic)
			local PedPatient = GetPlayerPed(Entitys)
			local CoordsPatient = GetEntityCoords(PedPatient)
			
			TriggerClientEvent("Progress",source,"Reanimando",10000)
			vRPC._playAnim(source,false,{"mini@cpr@char_a@cpr_str","cpr_pumpchest"},true)

			SetTimeout(10000,function()
				vRPC._Destroy(source)
				vRP._Revive(Entitys,120)
				TriggerClientEvent("hud:Active",Entitys,true)
				vRP._UpgradeThirst(OtherPassport,10)
				vRP._UpgradeHunger(OtherPassport,10)

				TriggerEvent("Reposed", Entitys, OtherPassport, 60)

				Player(Entitys)["state"]["Cancel"] = false
				Player(Entitys)["state"]["Buttons"] = false
				Player(Entitys)["state"]["Commands"] = false

				Player(source)["state"]["Cancel"] = false
				vRPC._stopAnim(source,false)

				exports["vrp"]:Embed("reanimacaoitem",
					"**HPI:** " .. Passport ..
					"\n**Reanimou:** " .. OtherPassport ..
					"\n**Área:** " .. areaName ..
					"\n**Local (HPI):** " .. mathLength(CoordsMedic["x"]) .. ", " .. mathLength(CoordsMedic["y"]) .. ", " .. mathLength(CoordsMedic["z"]) ..
					"\n**Local (Paciente):** " .. mathLength(CoordsPatient["x"]) .. ", " .. mathLength(CoordsPatient["y"]) .. ", " .. mathLength(CoordsPatient["z"]) ..
					"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
				0xce2029)
			end)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- REVIVE BOMBEIRO
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("paramedicb:Revive")
AddEventHandler("paramedicb:Revive", function(Entitys)
    local source = source
    local Passport = vRP.Passport(source)
    local OtherPassport = vRP.Passport(Entitys)

    if Passport and OtherPassport and vRP.GetHealth(Entitys) <= 100 then
        
        if vRP.HasService(Passport,"Bombeiro") then
            local valueToPay = 4000
            if vRP.HasService(OtherPassport, 'Police') then
                valueToPay = 1500
            end
            
			local PedBombeiro = GetPlayerPed(source)
			local CoordsBombeiro = GetEntityCoords(PedBombeiro)
			local PedPatient = GetPlayerPed(Entitys)
			local CoordsPatient = GetEntityCoords(PedPatient)
			
            if vRP.PaymentFull(OtherPassport, valueToPay) then
                Player(source)["state"]["Cancel"] = true
                vRP._GiveBank(Passport, valueToPay, true)

                TriggerClientEvent("Progress", source, "Reanimando", 10000)
                vRPC._playAnim(source, false, { "mini@cpr@char_a@cpr_str","cpr_pumpchest" }, true)

                SetTimeout(10000, function()

                    vRPC._Destroy(source)
                    vRPC._stopAnim(source, false)

                    vRP._Revive(Entitys, 130)
                    clearUnconsciousAlertForPassport(OtherPassport)
                    TriggerClientEvent("hud:Active", Entitys, true)

                    vRP._UpgradeThirst(OtherPassport, 10)
                    vRP._UpgradeHunger(OtherPassport, 10)

                    TriggerEvent("Reposed", Entitys, OtherPassport, 60)

                    Player(source)["state"]["Cancel"] = false

					Player(Entitys)["state"]["APHReviveCooldown"] = os.time() + 300
					TriggerClientEvent("Notify", Entitys, "important", "Você foi reanimado. Não poderá puxar armas por <b>5 minutos</b>.", 7000)

					exports["vrp"]:Embed("reanimacaobomb",
						"**Bombeiro:** " .. Passport ..
						"\n**Reanimou:** " .. OtherPassport ..
						"\n**Valor cobrado:** $" .. valueToPay ..
						"\n**Local (Bombeiro):** " .. mathLength(CoordsBombeiro["x"]) .. ", " .. mathLength(CoordsBombeiro["y"]) .. ", " .. mathLength(CoordsBombeiro["z"]) ..
						"\n**Local (Paciente):** " .. mathLength(CoordsPatient["x"]) .. ", " .. mathLength(CoordsPatient["y"]) .. ", " .. mathLength(CoordsPatient["z"]) ..
						"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
					0xce2029)

                    TriggerClientEvent("Notify", source, "sucess",
                        "Você reanimou o paciente. Ele pagou automaticamente <b>$"..valueToPay.."</b>.")

                    TriggerClientEvent("Notify", Entitys, "sucess",
                        "Você foi reanimado e pagou automaticamente <b>$"..valueToPay.."</b>.")                

                end)

            else
                local request = vRP.Request(source, "Reanimar Gratuitamente", "O paciente não possui <b>$"..valueToPay.."</b>. Deseja reanimá-lo gratuitamente?")
                
                if request then
                    Player(source)["state"]["Cancel"] = true

                    TriggerClientEvent("Progress", source, "Reanimando", 10000)
                    vRPC._playAnim(source, false, { "mini@cpr@char_a@cpr_str","cpr_pumpchest" }, true)

                    SetTimeout(10000, function()

                        vRPC._Destroy(source)
                        vRPC._stopAnim(source, false)

                        vRP._Revive(Entitys, 120)
                        clearUnconsciousAlertForPassport(OtherPassport)
                        TriggerClientEvent("hud:Active", Entitys, true)

                        vRP._UpgradeThirst(OtherPassport, 10)
                        vRP._UpgradeHunger(OtherPassport, 10)

                        TriggerEvent("Reposed", Entitys, OtherPassport, 60)

                        Player(source)["state"]["Cancel"] = false

						Player(Entitys)["state"]["APHReviveCooldown"] = os.time() + 300
						TriggerClientEvent("Notify", Entitys, "important", "Você foi reanimado. Não poderá puxar armas por <b>5 minutos</b>.", 7000)

						exports["vrp"]:Embed("reanimacaobombeiro",
							"**Bombeiro:** " .. Passport ..
							"\n**Reanimou:** " .. OtherPassport ..
							"\n**Valor cobrado:** GRATUITO (Paciente sem dinheiro)" ..
							"\n**Local (Bombeiro):** " .. mathLength(CoordsBombeiro["x"]) .. ", " .. mathLength(CoordsBombeiro["y"]) .. ", " .. mathLength(CoordsBombeiro["z"]) ..
							"\n**Local (Paciente):** " .. mathLength(CoordsPatient["x"]) .. ", " .. mathLength(CoordsPatient["y"]) .. ", " .. mathLength(CoordsPatient["z"]) ..
							"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
						0xce2029)

                        TriggerClientEvent("Notify", source, "sucess",
                            "Você reanimou o paciente <b>gratuitamente</b>.")

                        TriggerClientEvent("Notify", Entitys, "sucess",
                            "Você foi reanimado <b>gratuitamente</b> pelo bombeiro.")                

                    end)
                else
                    TriggerClientEvent("Notify", source, "negado",
                        "Você recusou reanimar o paciente gratuitamente.")
                end
            end
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PRESET
-----------------------------------------------------------------------------------------------------------------------------------------
local preset = {
	["1"] = {
		["mp_m_freemode_01"] = {
			["hat"] = { item = -1, texture = 0 },
			["pants"] = { item = 56, texture = 0 },
			["vest"] = { item = 0, texture = 0 },
			["bracelet"] = { item = -1, texture = 0 },
			["backpack"] = { item = 0, texture = 0 },
			["decals"] = { item = 0, texture = 0 },
			["mask"] = { item = 0, texture = 0 },
			["shoes"] = { item = 16, texture = 0 },
			["tshirt"] = { item = 15, texture = 0 },
			["torso"] = { item = 15, texture = 0 },
			["accessory"] = { item = 0, texture = 0 },
			["watch"] = { item = -1, texture = 0 },
			["arms"] = { item = 15, texture = 0 },
			["glass"] = { item = 0, texture = 0 },
			["ear"] = { item = -1, texture = 0 }
		},
		["mp_f_freemode_01"] = {
			["hat"] = { item = -1, texture = 0 },
			["pants"] = { item = 57, texture = 0 },
			["vest"] = { item = 0, texture = 0 },
			["bracelet"] = { item = -1, texture = 0 },
			["backpack"] = { item = 0, texture = 0 },
			["decals"] = { item = 0, texture = 0 },
			["mask"] = { item = 0, texture = 0 },
			["shoes"] = { item = 16, texture = 0 },
			["tshirt"] = { item = 15, texture = 0 },
			["torso"] = { item = 15, texture = 0 },
			["accessory"] = { item = 0, texture = 0 },
			["watch"] = { item = -1, texture = 0 },
			["arms"] = { item = 15, texture = 0 },
			["glass"] = { item = 0, texture = 0 },
			["ear"] = { item = -1, texture = 0 }
		}
	},
	["2"] = {
		["mp_m_freemode_01"] = {
			["hat"] = { item = -1, texture = 0 },
			["pants"] = { item = 84, texture = 0 },
			["vest"] = { item = 0, texture = 0 },
			["bracelet"] = { item = -1, texture = 0 },
			["backpack"] = { item = 0, texture = 0 },
			["decals"] = { item = 0, texture = 0 },
			["mask"] = { item = 122, texture = 0 },
			["shoes"] = { item = 47, texture = 3 },
			["tshirt"] = { item = 15, texture = 0 },
			["torso"] = { item = 186, texture = 0 },
			["accessory"] = { item = 0, texture = 0 },
			["watch"] = { item = -1, texture = 0 },
			["arms"] = { item = 110, texture = 3 },
			["glass"] = { item = 0, texture = 0 },
			["ear"] = { item = -1, texture = 0 }
		},
		["mp_f_freemode_01"] = {
			["hat"] = { item = -1, texture = 0 },
			["pants"] = { item = 86, texture = 0 },
			["vest"] = { item = 0, texture = 0 },
			["bracelet"] = { item = -1, texture = 0 },
			["backpack"] = { item = 0, texture = 0 },
			["decals"] = { item = 90, texture = 0 },
			["mask"] = { item = 122, texture = 0 },
			["shoes"] = { item = 48, texture = 3 },
			["tshirt"] = { item = 15, texture = 0 },
			["torso"] = { item = 188, texture = 0 },
			["accessory"] = { item = 0, texture = 0 },
			["watch"] = { item = -1, texture = 0 },
			["arms"] = { item = 127, texture = 3 },
			["glass"] = { item = 0, texture = 0 },
			["ear"] = { item = -1, texture = 0 }
		}
	},
	["3"] = {
		["mp_m_freemode_01"] = {
            ["hat"] = { item = 0, texture = 0 },
            ["pants"] = { item = 5, texture = 7 },
            ["vest"] = { item = 0, texture = 0 },
            ["bracelet"] = { item = -1, texture = 0 },
            ["backpack"] = { item = 0, texture = 0 },
            ["decals"] = { item = 0, texture = 0 },
            ["mask"] = { item = 0, texture = 0 },
            ["shoes"] = { item = 1, texture = 1 },
            ["tshirt"] = { item = 15, texture = 0 },
            ["torso"] = { item = 1, texture = 0 },
            ["accessory"] = { item = 169, texture = 0 },
            ["watch"] = { item = -1, texture = 0 },
            ["arms"] = { item = 0, texture = 0 },
            ["glass"] = { item = 0, texture = 0 },
            ["ear"] = { item = 0, texture = 0 }
        },
		["mp_f_freemode_01"] = {
            ["hat"] = { item = 0, texture = 0 },
            ["pants"] = { item = 66, texture = 4 },
            ["vest"] = { item = 0, texture = 0 },
            ["bracelet"] = { item = 0, texture = 0 },
            ["backpack"] = { item = 0, texture = 0 },
            ["decals"] = { item = 0, texture = 0 },
            ["mask"] = { item = 0, texture = 0 },
            ["shoes"] = { item = 49, texture = 0 },
            ["tshirt"] = { item = 15, texture = 0 },
            ["torso"] = { item = 118, texture = 0 },
            ["accessory"] = { item = 0, texture = 0 },
            ["watch"] = { item = 0, texture = 0 },
            ["arms"] = { item = 2, texture = 3 },
            ["glass"] = { item = 0, texture = 0 },
            ["ear"] = { item = 0, texture = 0 }
        }
	}
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:PRESETBURN
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("paramedic:presetBurn")
AddEventHandler("paramedic:presetBurn",function(entity)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and vRP.HasService(Passport,"Emergency") then
		local Model = vRP.ModelPlayer(entity)
		if Model == "mp_m_freemode_01" or "mp_f_freemode_01" then
			TriggerClientEvent("skinshop:Apply",entity,preset["1"][Model])
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:PRISONUNIFORM
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("player:PrisonClothes")
AddEventHandler("player:PrisonClothes",function(entity)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and vRP.HasService(Passport,"Police") then
		local Model = vRP.ModelPlayer(entity)
		if Model == "mp_m_freemode_01" or "mp_f_freemode_01" then
			TriggerClientEvent("skinshop:Apply",entity,preset["3"][Model])
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:PRESETPLASTER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("paramedic:presetPlaster")
AddEventHandler("paramedic:presetPlaster",function(entity)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport and vRP.HasService(Passport,"Emergency") then
		local Model = vRP.ModelPlayer(entity)
		if Model == "mp_m_freemode_01" or "mp_f_freemode_01" then
			TriggerClientEvent("skinshop:Apply",entity,preset["2"][Model])
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:BLOODDEATH
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("paramedic:bloodDeath")
AddEventHandler("paramedic:bloodDeath", function(killedByWeapon)
	local source = source
	local Passport = vRP.Passport(source)
	if not Passport then return end

	Blood[Passport] = os.time() + 10800

	if killedByWeapon then return end

	if not vRP.ConsultItem(Passport, "smartwatchmedical", 1) then return end
	if UnconsciousAlertSent[Passport] then return end

	local Coords = vRP.GetEntityCoords(source)
	local TableBombeiro, AmountBombeiro = vRP.NumPermission("Bombeiro", nil, true)

	if AmountBombeiro > 0 and Coords then
		local notifyData = {
			code = 31,
			title = "ALERTA: Cidadão Desmaiado",
			x = Coords.x,
			y = Coords.y,
			z = Coords.z,
			time = "Recebido às " .. os.date("%H:%M"),
			blipColor = 1
		}
		UnconsciousAlertTargets[Passport] = {}
		UnconsciousAlertCoords[Passport] = { x = Coords.x, y = Coords.y, z = Coords.z }
		for _, SourceB in pairs(TableBombeiro) do
			if SourceB then
				table.insert(UnconsciousAlertTargets[Passport], SourceB)
				TriggerClientEvent("paramedic:UnconsciousAlert", SourceB, Coords.x, Coords.y, Coords.z)
				TriggerClientEvent("NotifyPushSilent", SourceB, notifyData)
			end
		end
		UnconsciousAlertSent[Passport] = true
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PARAMEDIC:CLEARUNCONSCIOUSALERT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("paramedic:ClearUnconsciousAlert", function(Passport)
	clearUnconsciousAlertForPassport(Passport)
end)
---------------------------------------------------------------------------
-- ZONAS PERMITIDAS (CIVIS)
---------------------------------------------------------------------------
local allowedZones = {
    { x = 1151.45, y = -1528.36, z = 35.0, dist = 35 },
    { x = -260.41, y = 6333.90, z = 32.42, dist = 35 },
    { x = -1529.36, y = 829.9, z = 181.59, dist = 45 },
    { x = 815.16, y = 3432.0, z = 57.86, dist = 35 },
		{ x = -754.98, y = 803.9, z = 220.13, dist = 35 },		

}

local function getDistance(a, b)
    return math.sqrt((a.x-b.x)^2 + (a.y-b.y)^2 + (a.z-b.z)^2)
end

local function isInAllowedZone(coords)
    for _, zone in ipairs(allowedZones) do
        if getDistance(coords, zone) <= zone.dist then
            return true
        end
    end
    return false
end

local reviveDistance = 3.5
---------------------------------------------------------------------------
-- EVENTO: USAR ADRENALINA
---------------------------------------------------------------------------
RegisterServerEvent("paramedic:UseAdrenaline")
AddEventHandler("paramedic:UseAdrenaline", function(Entitys)
    local source = source
    local Passport = vRP.Passport(source)
    local OtherPassport = vRP.Passport(Entitys)
    if not OtherPassport then return end
    if vRP.GetHealth(Entitys) > 100 then return end

    local coords = vRP.GetEntityCoords(source)
    local targetCoords = vRP.GetEntityCoords(Entitys)

    if getDistance(coords, targetCoords) > reviveDistance then
        TriggerClientEvent("Notify", source, "negado","Chegue mais perto.",5000)
        return
    end

    local isParamedic =
        vRP.HasGroup(Passport,"Paramedic01") or
        vRP.HasGroup(Passport,"Paramedic02") or
        vRP.HasGroup(Passport,"Bombeiro")

    if not isParamedic then
        if not isInAllowedZone(coords) then
            TriggerClientEvent("Notify", source, "negado",
                "Civis só podem usar Adrenalina em áreas permitidas!",5000)
            return
        end
    end

    if not vRP.TakeItem(Passport, "adrenaline", 1) then
        TriggerClientEvent("Notify", source, "negado","Você não possui Adrenalina!",5000)
        return
    end

	local PedUser = GetPlayerPed(source)
	local CoordsUser = GetEntityCoords(PedUser)
	local PedPatient = GetPlayerPed(Entitys)
	local CoordsPatient = GetEntityCoords(PedPatient)
	
    Player(source)["state"]["Cancel"] = true
    TriggerClientEvent("Progress", source, "Reanimando", 15000)
    vRPC._playAnim(source,false,{"mini@cpr@char_a@cpr_str","cpr_pumpchest"},true)

    SetTimeout(15000, function()
        vRPC._Destroy(source)
        vRP._Revive(Entitys, 120)
        clearUnconsciousAlertForPassport(OtherPassport)
        vRP._UpgradeThirst(OtherPassport, 10)
        vRP._UpgradeHunger(OtherPassport, 10)
        Player(source)["state"]["Cancel"] = false
		
		local userType = isParamedic and "Paramédico" or "Civil"
		
		exports["vrp"]:Embed("reanimacaoitem",
			"**Tipo:** " .. userType ..
			"\n**Usuário:** " .. Passport ..
			"\n**Reanimou:** " .. OtherPassport ..
			"\n**Local (Usuário):** " .. mathLength(CoordsUser["x"]) .. ", " .. mathLength(CoordsUser["y"]) .. ", " .. mathLength(CoordsUser["z"]) ..
			"\n**Local (Paciente):** " .. mathLength(CoordsPatient["x"]) .. ", " .. mathLength(CoordsPatient["y"]) .. ", " .. mathLength(CoordsPatient["z"]) ..
			"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
		0xe67e22)
    end)
end)
---------------------------------------------------------------------------
-- EVENTO: USAR DESFIBRILADOR
---------------------------------------------------------------------------
---------------------------------------------------------------------
-- DESFIBRILADOR (EVENTO SEPARADO) — CORRIGIDO
---------------------------------------------------------------------
RegisterServerEvent("paramedic:UseDefib")
AddEventHandler("paramedic:UseDefib", function(Entitys)
    local source       = source
    local Passport     = vRP.Passport(source)
    local OtherPassport = vRP.Passport(Entitys)
    if not OtherPassport then return end

    if vRP.GetHealth(Entitys) > 100 then return end

    local p1 = vRP.GetEntityCoords(source)
    local p2 = vRP.GetEntityCoords(Entitys)

    local coords       = vector3(p1.x, p1.y, p1.z)
    local targetCoords = vector3(p2.x, p2.y, p2.z)

    if #(coords - targetCoords) > 3.0 then
        TriggerClientEvent("Notify", source, "negado","Chegue mais perto.",5000)
        return
    end

    local isParamedic =
        vRP.HasGroup(Passport, "Paramedic01") or
        vRP.HasGroup(Passport, "Paramedic02") or
        vRP.HasGroup(Passport, "Bombeiro")

    if not isParamedic then
        local allow = false
        for _, zone in ipairs(allowedZones) do
            local z = vector3(zone.x, zone.y, zone.z)
            if #(coords - z) <= zone.dist then
                allow = true
                break
            end
        end

        if not allow then
            TriggerClientEvent("Notify", source, "negado",
                "Civis só podem usar o desfibrilador em zonas autorizadas!", 5000)
            return
        end
    end

    if not vRP.TakeItem(Passport, "desfibrilador", 1) then
        TriggerClientEvent("Notify", source, "negado","Você não possui um Desfibrilador!",5000)
        return
    end

	local PedUser = GetPlayerPed(source)
	local CoordsUser = GetEntityCoords(PedUser)
	local PedPatient = GetPlayerPed(Entitys)
	local CoordsPatient = GetEntityCoords(PedPatient)
	
    Player(source)["state"]["Cancel"] = true
    TriggerClientEvent("Progress", source, "Reanimando", 20000)
    vRPC._playAnim(source,false,{"mini@cpr@char_a@cpr_str","cpr_pumpchest"},true)

    SetTimeout(20000, function()
        vRPC._Destroy(source)
        vRP._Revive(Entitys, 120)
        clearUnconsciousAlertForPassport(OtherPassport)

        vRP._UpgradeThirst(OtherPassport, 35)
        vRP._UpgradeHunger(OtherPassport, 35)
        Player(source)["state"]["Cancel"] = false
		
		local userType = isParamedic and "Paramédico" or "Civil"
		
		exports["vrp"]:Embed("reanimacaoitem",
			"**Tipo:** " .. userType ..
			"\n**Usuário:** " .. Passport ..
			"\n**Reanimou:** " .. OtherPassport ..
			"\n**Local (Usuário):** " .. mathLength(CoordsUser["x"]) .. ", " .. mathLength(CoordsUser["y"]) .. ", " .. mathLength(CoordsUser["z"]) ..
			"\n**Local (Paciente):** " .. mathLength(CoordsPatient["x"]) .. ", " .. mathLength(CoordsPatient["y"]) .. ", " .. mathLength(CoordsPatient["z"]) ..
			"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
		0x9b59b6)
    end)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PLAYER:BED
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("paramedic:Bed")
AddEventHandler("paramedic:Bed", function(entity)
    local source = source
    local Passport = vRP.Passport(source)
    if Passport then
        if vRP.HasService(Passport, "Paramedic01") or vRP.HasService(Passport, "Paramedic02") then
            TriggerClientEvent("target:pacienteDeitar", entity)
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- PARAMEDIC:MEDICALDEVICE 
-----------------------------------------------------------------------------------------------------------------------------------------
local MedicalDeviceEmotes = {
	["cmedical1"] = true,
	["cmedical10"] = true,
	["cmedical11"] = true,
	-- ["cmedical13"] = true,
	-- ["cmedical14"] = true,
	-- ["cmedical15"] = true,
	-- ["cmedical16"] = true,
	-- ["cmedical17"] = true,
}

RegisterServerEvent("paramedic:MedicalDevice")
AddEventHandler("paramedic:MedicalDevice", function(OtherSource, EmoteName)
	local source = source
	local Passport = vRP.Passport(source)
	if not Passport then
		return
	end

	if not (vRP.HasService(Passport, "Paramedic01") or vRP.HasService(Passport, "Paramedic02")) then
		return
	end

	if type(OtherSource) ~= "number" or not vRP.Passport(OtherSource) then
		TriggerClientEvent("Notify", source, "negado", "Paciente inválido.", 5000)
		return
	end

	if type(EmoteName) ~= "string" or EmoteName == "" then
		return
	end

	local Key = string.lower(EmoteName)
	if not MedicalDeviceEmotes[Key] then
		return
	end

	TriggerClientEvent("paramedic:PlayMedicalEmote", OtherSource, Key)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- PARAMEDIC:COLLECTBLOOD
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("paramedic:CollectBlood")
AddEventHandler("paramedic:CollectBlood", function(entity)
    local source = source
    local targetPassport = vRP.Passport(entity)
    
    if not targetPassport then
        TriggerClientEvent("Notify", source, "negado", "Cidadão inválido.", 5000)
        return
    end
    
    local Passport = vRP.Passport(source)
    
    if not Passport then
        return
    end

    if not (vRP.HasService(Passport, "Paramedic01") or vRP.HasService(Passport, "Paramedic02")) then
        TriggerClientEvent("Notify", source, "negado", "Você precisa estar em serviço para coletar sangue.", 5000)
        return
    end

    if vRP.GetHealth(entity) <= 101 then
        TriggerClientEvent("Notify", source, "negado", "Não é possível coletar sangue de uma pessoa inconsciente.", 5000)
        return
    end

    if vRP.GetHealth(source) <= 101 then
        TriggerClientEvent("Notify", source, "negado", "Você não pode fazer isso inconsciente.", 5000)
        return
    end

    local cooldownKey = Passport .. "_" .. targetPassport
    local currentTime = os.time()
    
    if BloodCollectionCooldown[cooldownKey] then
        if currentTime < BloodCollectionCooldown[cooldownKey] then
            local remainingTime = BloodCollectionCooldown[cooldownKey] - currentTime
            local minutes = math.floor(remainingTime / 60)
            local seconds = remainingTime % 60
            TriggerClientEvent("Notify", source, "negado", "Você já coletou sangue deste paciente recentemente. Aguarde <b>" .. minutes .. "m " .. seconds .. "s</b>.", 5000)
            return
        end
    end
    

    
    if PendingBloodCollect[source] then
        TriggerClientEvent("collectblood:ForceStop", source)
        PendingBloodCollect[source] = nil
    end

    Player(source)["state"]["Cancel"] = true

    PendingBloodCollect[source] = {
        targetSource  = entity,
        Passport      = Passport,
        targetPassport = targetPassport,
        cooldownKey   = cooldownKey,
        time          = currentTime,
    }

    TriggerClientEvent("collectblood:StartDoctor", source, entity)
end)

RegisterServerEvent("collectblood:Complete")
AddEventHandler("collectblood:Complete", function(targetSource)
    local source  = source
    local pending = PendingBloodCollect[source]
    if not pending then return end
    if pending.targetSource ~= targetSource then return end
    PendingBloodCollect[source] = nil

    Player(source)["state"]["Cancel"] = false

    if vRP.GetHealth(targetSource) <= 101 then
        TriggerClientEvent("collectblood:StopTarget", targetSource)
        TriggerClientEvent("Notify", source, "negado", "O paciente ficou inconsciente durante a coleta.", 5000)
        return
    end

    local newHealth = math.max(vRP.GetHealth(targetSource) - 20, 101)
    vRPC._SetHealth(targetSource, newHealth)

    vRP.GenerateItem(pending.Passport, "bolsadesangue", 1)

    BloodCollectionCooldown[pending.cooldownKey] = pending.time + 600

    TriggerClientEvent("Notify", source, "success", "Você coletou sangue do paciente com sucesso.", 5000)
    TriggerClientEvent("NotifyItens", source, {"+", "bolsadesangue", 1, "Bolsa de Sangue"})
    TriggerClientEvent("Notify", targetSource, "importante", "Um paramédico coletou uma amostra do seu sangue. Você perdeu um pouco de vida.", 5000)
end)


RegisterServerEvent("collectblood:Cancel")
AddEventHandler("collectblood:Cancel", function(targetSource)
    local source  = source
    local pending = PendingBloodCollect[source]
    if not pending then return end
    PendingBloodCollect[source] = nil

    Player(source)["state"]["Cancel"] = false
end)
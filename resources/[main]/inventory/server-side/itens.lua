-----------------------------------------------------------------------------------------------------------------------------------------
-- USE
-----------------------------------------------------------------------------------------------------------------------------------------


local TactGlasses = module("vrp","lib/Proxy").getInterface("tacticalglasses")
local VaccineCard = module("vrp","lib/Proxy").getInterface("vaccinecard")

local function safeSetCharacterResidueTime(Passport, Item)
    if GetResourceState('snt-policetests') == 'started' then
        pcall(function()
            exports['snt-policetests']:setCharacterResidueTime(Passport, Item)
        end)
    end
end


local ICE_VIP_TIERS = {
    { id = "Grinch", maxKg = 150, groups = { "Grinch", "VipGrinch" } },
    { id = "Xtranho", maxKg = 160, groups = { "Xtranho", "VipXtranho" } },
    { id = "Brasil", maxKg = 160, groups = { "Brasil", "VipBrasil" } },
    { id = "Valorant", maxKg = 160, groups = { "Valorant", "VipValorant" } },
    { id = "Bobesponja", maxKg = 160, groups = { "Bobesponja", "VipBobesponja" } },
    { id = "Chihiro", maxKg = 160, groups = { "Chihiro", "VipChihiro" } },
    { id = "Ohana", maxKg = 160, groups = { "Ohana", "VipOhana" } },
    { id = "Hellokitty", maxKg = 160, groups = { "Hellokitty", "VipHellokitty" } },
    { id = "Labubu", maxKg = 160, groups = { "Labubu", "VipLabubu" } },
    { id = "Natal", maxKg = 160, groups = { "Natal", "VipNatal" } },
    { id = "Fnaf", maxKg = 160, groups = { "Fnaf", "VipFnaf" } },
    { id = "Stranger", maxKg = 170, groups = { "Stranger", "VipStranger" } },
    { id = "Rubi", maxKg = 175, groups = { "Rubi", "VipRubi" } },
    { id = "Esmeralda", maxKg = 180, groups = { "Esmeralda", "VipEsmeralda" } },
    { id = "Runners", maxKg = 180, groups = { "Runners", "VipRunners" } },
    { id = "Diamante", maxKg = 200, groups = { "Diamante", "VipDiamante" } },
    { id = "Soul", maxKg = 200, groups = { "Soul", "VipSoul" } },
    { id = "Folia", maxKg = 180, groups = { "Folia", "VipFolia" } },
    { id = "Panico", maxKg = 160, groups = { "Panico", "VipPanico" } },
    { id = "SagradoProfano", maxKg = 180, groups = { "SagradoProfano", "VipSagradoProfano" } },
    { id = "Kimetsu", maxKg = 180, groups = { "Kimetsu", "VipKimetsu" } },
    { id = "Mario", maxKg = 170, groups = { "Mario", "VipMario" } },
    { id = "Pascoa", maxKg = 170, groups = { "Pascoa", "VipPascoa" } },
    { id = "Pernalonga", maxKg = 170, groups = { "Pernalonga", "VipPernalonga" } },
    { id = "Lola", maxKg = 170, groups = { "Lola", "VipLola" } },
    { id = "Lolabugs", maxKg = 170, groups = { "Lolabugs", "VipLolabugs" } },
		{ id = "Kwpass", maxKg = 170, groups = { "Kwpass", "VipKwpass" } },
		{ id = "Gvypass", maxKg = 170, groups = { "Gvypass", "VipGvypass" } },
}

local function iceResolveVipTier(Passport)
    local tierId, maxKg = "None", 140
    for _, row in ipairs(ICE_VIP_TIERS) do
        for _, groupName in ipairs(row.groups) do
            if vRP.HasPermission(Passport, groupName) then
                tierId = row.id
                maxKg = row.maxKg
                break
            end
        end
    end
    return tierId, maxKg
end

Use = {

	["backpack"] = function(source, Passport, Amount, Slot, Full, Item, Split)
	    if vRP.GetWeight(Passport) >= 90 then
            return
        end

        Active[Passport] = os.time() + 7
        TriggerClientEvent("Progress",source,7000)
        TriggerClientEvent("inventory:Close",source)
        TriggerClientEvent("inventory:blockButtons",source,true)
        vRPC._playAnim(source,true,{"clothingtie","try_tie_negative_a"},true)

        CreateScheduler(Passport, 7000, function()
                Active[Passport] = nil
                vRPC._stopAnim(source,"one")
                TriggerClientEvent("inventory:Buttons",source,false)

            if vRP.TakeItem(Passport, Full, 1, true, Slot) then
                -- ADICIONAR +30KG
                local newWeight = vRP.GetWeight(Passport) + 30

                if newWeight > 90 then
                    newWeight = 90
                end

                vRP._SetWeight(Passport, newWeight)

                TriggerClientEvent("Notify", source, "sucess",
                    "Mochila equipada (+30Kg). Capacidade total: "..newWeight.."Kg.")
                TriggerClientEvent("inventory:Update", source, "Backpack")
            end
        end, "item")
	end,

    ["mochila180"] = function(source, Passport, Amount, Slot, Full, Item, Split)
	    -- if vRP.GetWeight(Passport) >= 90 then
        --     return
        -- end

        Active[Passport] = os.time() + 7
        TriggerClientEvent("Progress",source,7000)
        TriggerClientEvent("inventory:Close",source)
        TriggerClientEvent("inventory:blockButtons",source,true)
        vRPC._playAnim(source,true,{"clothingtie","try_tie_negative_a"},true)

        CreateScheduler(Passport, 7000, function()
                Active[Passport] = nil
                vRPC._stopAnim(source,"one")
                TriggerClientEvent("inventory:Buttons",source,false)

            if vRP.TakeItem(Passport, Full, 1, true, Slot) then
                local newWeight = vRP.GetWeight(Passport) + 180

                -- if newWeight > 90 then
                --     newWeight = 90
                -- end

                vRP._SetWeight(Passport, newWeight)

                TriggerClientEvent("Notify", source, "sucess", "Mochila equipada (+180Kg). Capacidade total: "..newWeight.."Kg.")
                TriggerClientEvent("inventory:Update", source, "Backpack")
            end
        end, "item")
	end,

	["garageslot10"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			vRP.UpgradeGarages(Passport, 10)
			TriggerClientEvent("Notify", source, "sucesso", "Você recebeu <b>10 vagas</b> na garagem.", 5000)
			TriggerClientEvent("inventory:Close",source)
			TriggerClientEvent("inventory:Update", source, "Backpack")
		end
	end,

    ["ice"] = function(source, Passport, Amount, Slot, Full)
        local pesoMaxAtual = vRP.GetWeight(Passport)
        local vipTier, maxPermitido = iceResolveVipTier(Passport)

        if pesoMaxAtual >= maxPermitido then
            TriggerClientEvent("Notify", source, "important", "Sua capacidade já está no máximo permitido pelo seu VIP: "..maxPermitido.."Kg.")
            TriggerClientEvent("inventory:Close", source)
            return
        end

        Player(source)["state"]["Buttons"] = true
        TriggerClientEvent("inventory:Close", source)

        TriggerClientEvent("Progress", source, "Consumindo ICE", 8000)
        vRPC._playAnim(source, true, { "mp_suicide", "pill" }, true)

        SetTimeout(8000, function()
            vRPC._stopAnim(source)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport, Full, 1, true, Slot) then
                local novoMax = math.min(pesoMaxAtual + 5, maxPermitido)

                vRP._SetWeight(Passport, novoMax)
                vRP._ChemicalTimer(Passport, 10)
                safeSetCharacterResidueTime(Passport, "ice")

                TriggerClientEvent("Notify", source, "success", "ICE consumida! Capacidade agora: "..novoMax.."Kg. (Tier: "..vipTier..")")
            end
        end)
    end,

    ["lancheira"] = function(source, Passport, Amount, Slot, Full)
		local ped = GetPlayerPed(source)
		local model = GetEntityModel(ped)

		-- if model == GetHashKey("mp_m_freemode_01") or model == GetHashKey("mp_f_freemode_01") then
		-- 	TriggerClientEvent("Notify",source,"negado","Você é muito velho para usar isso!",5000)
		-- 	return
		-- end

        local pesoMaxAtual = vRP.GetWeight(Passport)

		local prioridade = { "None", "Grinch", "Xtranho", "Brasil", "Valorant", "Bobesponja", "Chihiro", "Ohana", "Hellokitty", "Labubu", "Natal", "Fnaf", "Stranger", "Rubi", "Esmeralda", "Runners", "Diamante", "Soul", "Folia", "SagradoProfano", "Kwpass", "Gvypass", "Kimetsu", "Mario", "Pascoa", "Lolabugs", "Lola", "Pernalonga" }

        local vipGrupos = {
            ["Grinch"]    = { "Grinch", "VipGrinch" }, -- 150
            ["Xtranho"]   = { "Xtranho", "VipXtranho" }, -- 160
            ["Brasil"]    = { "Brasil", "VipBrasil" }, -- 160
            ["Valorant"]   = { "Valorant", "VipValorant" }, -- 160
            ["Bobesponja"] = { "Bobesponja", "VipBobesponja" }, -- 160
            ["Chihiro"]    = { "Chihiro", "VipChihiro" }, -- 160
            ["Ohana"]      = { "Ohana", "VipOhana" }, -- 160
            ["Hellokitty"] = { "Hellokitty", "VipHellokitty" }, -- 160
            ["Labubu"]    = { "Labubu", "VipLabubu" }, -- 160
            ["Natal"]    = { "Natal", "VipNatal" }, -- 160
            ["Stranger"]      = { "Stranger", "VipStranger" }, -- 170
            ["Rubi"]      = { "Rubi", "VipRubi" }, -- 175
            ["Esmeralda"] = { "Esmeralda", "VipEsmeralda" }, -- 180
            ["Runners"]   = { "Runners", "VipRunners" }, -- 180
            ["Diamante"]  = { "Diamante", "VipDiamante" }, -- 200
            ["Soul"]      = { "Soul", "VipSoul" }, -- 200
						["Fnaf"]      = { "Fnaf", "VipFnaf" }, -- 200
						["Folia"]      = { "Folia", "VipFolia" }, -- 200
						["SagradoProfano"]      = { "SagradoProfano", "VipSagradoProfano" }, -- 200
						["Kwpass"]      = { "Kwpass", "VipKwpass" }, -- 200
						["Gvypass"]      = { "Gvypass", "VipGvypass" }, -- 200
						["Kimetsu"]      = { "Kimetsu", "Kimetsu" }, -- 160
						["Mario"]      = { "Mario", "VipMario" }, -- 200
						["Pascoa"]      = { "Pascoa", "VipPascoa" }, -- 200
						["Lolabugs"]      = { "Lolabugs", "VipLolabugs" }, -- 200
						["Lola"]      = { "Lola", "VipLola" }, -- 200
						["Pernalonga"]      = { "Pernalonga", "VipPernalonga" }, -- 200
        }

        local limites = {
						["None"]      = 140,
						["Grinch"]    = 150,
						["Xtranho"]   = 160,
						["Brasil"]    = 160,
						["Valorant"]  = 160,
						["Bobesponja"] = 160,
						["Chihiro"]   = 160,
						["Ohana"]     = 160,
						["Hellokitty"] = 160,
						["Labubu"]    = 160,
						["Natal"]     = 160,
						["Stranger"]  = 170,
						["Rubi"]      = 175,
						["Esmeralda"] = 180,
						["Runners"]   = 180,
						["Diamante"]  = 200,
						["Praiano"]   = 180,
						["Fnaf"]      = 160,
						["Kwpass"]      = 170,
						["Gvypass"]      = 170,
						["Folia"]      = 160,
						["Panico"]      = 160,
						["SagradoProfano"]      = 160,
						["Soul"]      = 200,
						["Kimetsu"]      = 160,
						["Mario"]      = 170,
						["Pascoa"]      = 170,
						["Lolabugs"]      = 170,
						["Lola"]      = 170,
						["Pernalonga"]      = 170,
        }

        local vipTier = "None"

        for _, tier in ipairs(prioridade) do
            local lista = vipGrupos[tier]

            if lista then
                for _, grupo in ipairs(lista) do
                    if vRP.HasPermission(Passport, grupo) then
                        vipTier = tier
                    end
                end
            end
        end

        local maxPermitido = limites[vipTier] or 140

        if pesoMaxAtual >= maxPermitido then
            TriggerClientEvent("Notify", source, "important",
                "Sua capacidade já está na máxima permitida: "..maxPermitido.."Kg.")
            return
        end

        Player(source)["state"]["Buttons"] = true
        TriggerClientEvent("inventory:Close", source)

        TriggerClientEvent("Progress", source, "Equipando lancheira", 8000)
		vRPC._playAnim(source,true,{"clothingtie","try_tie_negative_a"},true)

        SetTimeout(8000, function()
            vRPC._stopAnim(source)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport, Full, 1, true, Slot) then
                local novoMax = math.min(pesoMaxAtual + 10, maxPermitido)

                vRP._SetWeight(Passport, novoMax)
                vRP._ChemicalTimer(Passport, 10)

                TriggerClientEvent("Notify", source, "success", "lancheira consumida! Capacidade agora: "..novoMax.."Kg. (Tier: "..vipTier..")")
            end
        end)
    end,





	['pneu2'] = function(source,Passport,Amount,Slot,Full,Item)
		if vRP.TakeItem(Passport,Full,1,true,Slot) then
			TriggerEvent("db_pneus:colocar",source,source)
		end
	end,

	["scuba"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Scuba",source)
        TriggerClientEvent("hud:Scuba",source)
	end,

	["perola"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("hud:Perola",source)
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Notify", source, "success", "Pérola consumida! Você agora pode respirar subaquático sem a necessidade de roupa de mergulho.")
	end,

	["adesive01"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not vRPC.InsideVehicle(source) then
			local Vehicle,Network,Plate = vRPC.VehicleList(source,4)
			if Vehicle then
				vRPC._AnimActive(source)
				Active[Passport] = os.time() + 100
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("inventory:Close",source)
				vRPC._playAnim(source,false,{ "mini@repair","fixing_a_player" },true)

				if exports['taskbar']:Taskbar(source, 2, 30) then
					if vRP.TakeItem(Passport,Full,1,true,Slot) then
						local Players = vRPC.Players(source)
						for _,v in pairs(Players) do
							async(function()
								TriggerClientEvent("inventory:paintVehicle",v,Network,Plate,150)
							end)
						end
					end
				end

				Player(source)["state"]["Buttons"] = false
				vRPC._stopAnim(source,false)
				Active[Passport] = nil
			end
		end
	end,

	["adesive02"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not vRPC.InsideVehicle(source) then
			local Vehicle,Network,Plate = vRPC.VehicleList(source,4)
			if Vehicle then
				vRPC._AnimActive(source)
				Active[Passport] = os.time() + 100
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("inventory:Close",source)
				vRPC._playAnim(source,false,{ "mini@repair","fixing_a_player" },true)

				if exports['taskbar']:Taskbar(source, 2, 20) then
					if vRP.TakeItem(Passport,Full,1,true,Slot) then
						local Players = vRPC.Players(source)
						for _,v in pairs(Players) do
							async(function()
								TriggerClientEvent("inventory:paintVehicle",v,Network,Plate,55)
							end)
						end
					end
				end

				Player(source)["state"]["Buttons"] = false
				vRPC._stopAnim(source,false)
				Active[Passport] = nil
			end
		end
	end,

	["adesive03"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not vRPC.InsideVehicle(source) then
			local Vehicle,Network,Plate = vRPC.VehicleList(source,4)
			if Vehicle then
				vRPC._AnimActive(source)
				Active[Passport] = os.time() + 100
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("inventory:Close",source)
				vRPC._playAnim(source,false,{ "mini@repair","fixing_a_player" },true)

				if exports['taskbar']:Taskbar(source, 2, 30) then
					if vRP.TakeItem(Passport,Full,1,true,Slot) then
						local Players = vRPC.Players(source)
						for _,v in pairs(Players) do
							async(function()
								TriggerClientEvent("inventory:paintVehicle",v,Network,Plate,63)
							end)
						end
					end
				end

				Player(source)["state"]["Buttons"] = false
				vRPC._stopAnim(source,false)
				Active[Passport] = nil
			end
		end
	end,

	["adesive04"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not vRPC.InsideVehicle(source) then
			local Vehicle,Network,Plate = vRPC.VehicleList(source,4)
			if Vehicle then
				vRPC._AnimActive(source)
				Active[Passport] = os.time() + 100
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("inventory:Close",source)
				vRPC._playAnim(source,false,{ "mini@repair","fixing_a_player" },true)

				if exports['taskbar']:Taskbar(source, 2, 30) then
					if vRP.TakeItem(Passport,Full,1,true,Slot) then
						local Players = vRPC.Players(source)
						for _,v in pairs(Players) do
							async(function()
								TriggerClientEvent("inventory:paintVehicle",v,Network,Plate,88)
							end)
						end
					end
				end

				Player(source)["state"]["Buttons"] = false
				vRPC._stopAnim(source,false)
				Active[Passport] = nil
			end
		end
	end,

	["adesive05"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not vRPC.InsideVehicle(source) then
			local Vehicle,Network,Plate = vRPC.VehicleList(source,4)
			if Vehicle then
				vRPC._AnimActive(source)
				Active[Passport] = os.time() + 100
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("inventory:Close",source)
				vRPC._playAnim(source,false,{ "mini@repair","fixing_a_player" },true)

				if exports['taskbar']:Taskbar(source, 2, 30) then
					if vRP.TakeItem(Passport,Full,1,true,Slot) then
						local Players = vRPC.Players(source)
						for _,v in pairs(Players) do
							async(function()
								TriggerClientEvent("inventory:paintVehicle",v,Network,Plate,109)
							end)
						end
					end
				end

				Player(source)["state"]["Buttons"] = false
				vRPC._stopAnim(source,false)
				Active[Passport] = nil
			end
		end
	end,

    -- Pets

	["cat"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("dynamic:animalSpawn",source,"a_c_cat_01")
		vRPC._playAnim(source,true,{ "rcmnigel1c","hailing_whistle_waive_a" },false)
	end,

	["hen"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("dynamic:animalSpawn",source,"a_c_hen")
		vRPC._playAnim(source,true,{ "rcmnigel1c","hailing_whistle_waive_a" },false)
	end,

	["husky"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("dynamic:animalSpawn",source,"a_c_husky")
		vRPC._playAnim(source,true,{ "rcmnigel1c","hailing_whistle_waive_a" },false)
	end,

	["pig"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("dynamic:animalSpawn",source,"a_c_pig")
		vRPC._playAnim(source,true,{ "rcmnigel1c","hailing_whistle_waive_a" },false)
	end,

	["poodle"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("dynamic:animalSpawn",source,"a_c_poodle")
		vRPC._playAnim(source,true,{ "rcmnigel1c","hailing_whistle_waive_a" },false)
	end,

	["pug"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("dynamic:animalSpawn",source,"a_c_pug")
		vRPC._playAnim(source,true,{ "rcmnigel1c","hailing_whistle_waive_a" },false)
	end,

	["retriever"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("dynamic:animalSpawn",source,"a_c_retriever")
		vRPC._playAnim(source,true,{ "rcmnigel1c","hailing_whistle_waive_a" },false)
	end,

	["rottweiler"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("dynamic:animalSpawn",source,"a_c_rottweiler")
		vRPC._playAnim(source,true,{ "rcmnigel1c","hailing_whistle_waive_a" },false)
	end,

	["shepherd"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("dynamic:animalSpawn",source,"a_c_shepherd")
		vRPC._playAnim(source,true,{ "rcmnigel1c","hailing_whistle_waive_a" },false)
	end,

	["westy"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("dynamic:animalSpawn",source,"a_c_westy")
		vRPC._playAnim(source,true,{ "rcmnigel1c","hailing_whistle_waive_a" },false)
	end,

	["cow"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("dynamic:animalSpawn",source,"a_c_cow")
		vRPC._playAnim(source,true,{ "rcmnigel1c","hailing_whistle_waive_a" },false)
	end,

	["chimp"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("dynamic:animalSpawn",source,"a_c_chimp")
		vRPC._playAnim(source,true,{ "rcmnigel1c","hailing_whistle_waive_a" },false)
	end,

	["graphite01"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not Player(source)["state"]["Handcuff"] then
			local Vehicle,Network,PlayerAround = vRPC.VehicleAround(source)
			if Vehicle and not vRPC.InsideVehicle(source) then
				vRPC._AnimActive(source)
				Active[Passport] = os.time() + 7
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("inventory:Close",source)
				TriggerClientEvent("Progress",source,"Instalando",10000)
				vRPC._playAnim(source,false,{ "mini@repair","fixing_a_player" },true)

				CreateScheduler(Passport, 10000, function()
                    vRPC._stopAnim(source)
                    Active[Passport] = nil
                    Player(source)["state"]["Buttons"] = false

                    if vRP.TakeItem(Passport,Full,1,true,Slot) then
                        TriggerEvent("engine:applyBrakes",Item,Network,Amount,PlayerAround)
                    end
                end, "item")
			end
		end
	end,

	["graphite02"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not Player(source)["state"]["Handcuff"] then
			local Vehicle,Network,PlayerAround = vRPC.VehicleAround(source)
			if Vehicle and not vRPC.InsideVehicle(source) then
				vRPC._AnimActive(source)
				Active[Passport] = os.time() + 5
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("inventory:Close",source)
				TriggerClientEvent("Progress",source,"Instalando",5000)
				vRPC._playAnim(source,false,{ "mini@repair","fixing_a_player" },true)

				CreateScheduler(Passport, 5000, function()
                    vRPC._stopAnim(source)
                    Active[Passport] = nil
                    Player(source)["state"]["Buttons"] = false

                    if vRP.TakeItem(Passport,Full,1,true,Slot) then
                        TriggerEvent("engine:applyBrakes",Item,Network,Amount,PlayerAround)
                    end
                end, "item")
			end
		end
	end,

	["graphite03"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not Player(source)["state"]["Handcuff"] then
			local Vehicle,Network,PlayerAround = vRPC.VehicleAround(source)
			if Vehicle and not vRPC.InsideVehicle(source) then
				vRPC._AnimActive(source)
				Active[Passport] = os.time() + 5
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("inventory:Close",source)
				TriggerClientEvent("Progress",source,"Instalando",5000)
				vRPC._playAnim(source,false,{ "mini@repair","fixing_a_player" },true)

				CreateScheduler(Passport, 5000, function()
                    vRPC._stopAnim(source)
                    Active[Passport] = nil
                    Player(source)["state"]["Buttons"] = false

                    if vRP.TakeItem(Passport,Full,1,true,Slot) then
                        TriggerEvent("engine:applyBrakes",Item,Network,Amount,PlayerAround)
                    end
                end, "item")
			end
		end
	end,

	["energetic"] = function(source,Passport,Amount,Slot,Full,Item,Split)

		local TimeUseOne, TimeUseTwo = 10, 10000

		-- for _,Table in pairs(GetGroup) do
		-- 	if vRP.HasGroup(Passport,Table["Group"]) then
		-- 		TimeUseOne = TimeUseOne / 2
		-- 		TimeUseTwo = TimeUseTwo / 2
		-- 	end
		-- end

		vRPC._AnimActive(source)
		Active[Passport] = os.time() + parseInt(TimeUseOne)
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",parseInt(TimeUseTwo))
		vRPC._CreateObjects(source,"mp_player_intdrink","loop_bottle","prop_energy_drink",49,60309,0.0,0.0,-0.06,0.0,0.0,130.0)

		CreateScheduler(Passport, TimeUseTwo, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                TriggerClientEvent("Energetic",source,50,1.25)
                TriggerClientEvent("hud:Energetic",source,50)
                vRP._UpgradeThirst(Passport,5)
            end
        end, "item")
	end,

    -- Ilegal

	["vpn"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not vRPC.InsideVehicle(source) then
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				Active[Passport] = os.time() + 5
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("inventory:Close",source)
				TriggerClientEvent("Progress",source,"Ativando",5000)
				vRPC._CreateObjects(source,"amb@code_human_in_bus_passenger_idles@female@tablet@base","base","prop_cs_tablet",49,28422)

				CreateScheduler(Passport, 5000, function()
                    Active[Passport] = nil
                    vRPC._Destroy(source)
                    Player(source)["state"]["Buttons"] = false

                    local Coords = GetEntityCoords(GetPlayerPed(source))
                    for _,Players in pairs(GetPlayers()) do
                        if Players ~= source then
                            local Distance = #(Coords - GetEntityCoords(GetPlayerPed(Players)))
                            if Distance <= 50 then
                                local radioChannel = Player(Players)["state"]["radioChannel"]
                                if radioChannel ~= 0 then
                                    TriggerClientEvent("inventory:Listen",source,radioChannel)
                                    return true
                                end
                            end
                        end
                    end
                end, "item")
			else
				TriggerClientEvent("Notify",source,"important","Precisa de <b>1x " .. itemName("radio") .. "</b>.","Atenção",5000)
			end
		else
			TriggerClientEvent("Notify",source,"important","Você precisa sair do veículo.","Atenção",5000)
		end
	end,

	["metafury"] = function(source,Passport,Amount,Slot,Full,Item,Split)

		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 4
		Player(source)["state"]["Buttons"] = true

		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Tomando Metafury",4000)
		vRPC._playAnim(source,true,{ "mp_suicide","pill" },true)

		CreateScheduler(Passport, 4000, function()
			Active[Passport] = nil
			vRPC._Destroy(source)
			Player(source)["state"]["Buttons"] = false

			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._ChemicalTimer(Passport,10)
				vRPC._UpgradeHealth(source,5)
				-- TriggerClientEvent("Cocaine",source)
				-- TriggerEvent("Metafury:use", source)
				safeSetCharacterResidueTime(Passport, Item)
			end
		end, "item")
	end,

	["ritalina"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 4
		Player(source)["state"]["Buttons"] = true

		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Tomando Ritalina",4000)
		vRPC._playAnim(source,true,{ "mp_suicide","pill" },true)

		CreateScheduler(Passport, 4000, function()
			Active[Passport] = nil
			vRPC._Destroy(source)
			Player(source)["state"]["Buttons"] = false

			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._ChemicalTimer(Passport,10)
				safeSetCharacterResidueTime(Passport, Item)
			end
		end, "item")
	end,
	["ritakill"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 4
		Player(source)["state"]["Buttons"] = true

		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Tomando Ritakill",4000)
		vRPC._playAnim(source,true,{"mp_suicide","pill"},true)

		CreateScheduler(Passport, 4000, function()
            Active[Passport] = nil
            vRPC._Destroy(source)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._ChemicalTimer(Passport,10)
                TriggerClientEvent("Cocaine",source)
                TriggerEvent("Ritakill:use")
                safeSetCharacterResidueTime(Passport, Item)
            end
        end, "item")
	end,
	["bong"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 4
		Player(source)["state"]["Buttons"] = true

		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Fumando Bong",4000)
		vRPC._playAnim(source,true,{"anim@safehouse@bong","bong_stage3"},true)

		CreateScheduler(Passport, 4000, function()
            Active[Passport] = nil
            vRPC._Destroy(source)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
				exports["routes"]:AddBuff(Passport, 10)
                vRP._ChemicalTimer(Passport,10)
                TriggerClientEvent("Cocaine",source)
                safeSetCharacterResidueTime(Passport, Item)
            end
        end, "item")
	end,
	["k9"] = function(source,Passport,Amount,Slot,Full,Item,Split)

		if Armors[Passport] then
			if os.time() < Armors[Passport] then
				local armorTimers = parseInt(Armors[Passport] - os.time())
				TriggerClientEvent("Notify",source,"important","Aguarde <b>" .. armorTimers .. "</b> segundos.",false,5000)
				return
			end
		end

		Active[Passport] = os.time() + 8
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Fumando",8000)
		vRPC._CreateObjects(source,"amb@world_human_aa_smoke@male@idle_a","idle_c","prop_cs_ciggy_01",49,28422)

		CreateScheduler(Passport, 8000, function()
            Active[Passport] = nil
            vRPC._Destroy(source)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then

                vRP._WeedTimer(Passport,2)

                TriggerClientEvent("Joint",source)
                vPLAYER._movementClip(source,"move_m@shadyped@a")
                Armors[Passport] = os.time() + 60
                vRP._ChemicalTimer(Passport,10)
                vRP._SetArmour(source,20)
                safeSetCharacterResidueTime(Passport, Item)
            end
		end, "item")
	end,

    ["meth"] = function(source,Passport,Amount,Slot,Full,Item,Split)

		if Armors[Passport] then
			if os.time() < Armors[Passport] then
				local armorTimers = parseInt(Armors[Passport] - os.time())
				TriggerClientEvent("Notify",source,"important","Aguarde <b>" .. armorTimers .. "</b> segundos.",false,5000)
				return
			end
		end

		Active[Passport] = os.time() + 4
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",4000)
		vRPC._playAnim(source,true,{ "mp_suicide","pill" },true)

		CreateScheduler(Passport, 4000, function()
            Active[Passport] = nil
            vRPC._Destroy(source)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then

                vRP._WeedTimer(Passport,2)

                TriggerClientEvent("Joint",source)
                vPLAYER._movementClip(source,"move_m@shadyped@a")
                Armors[Passport] = os.time() + 60
                vRP._ChemicalTimer(Passport,10)
                vRP._SetArmour(source,10)
                safeSetCharacterResidueTime(Passport, Item)
            end
        end, "item")
	end,

	["rebite"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		Active[Passport] = os.time() + 8
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Tomando Rebite",8000)
		vRPC._playAnim(source,true,{ "mp_suicide","pill" },true)

		CreateScheduler(Passport, 8000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._ChemicalTimer(Passport,10)
                TriggerClientEvent("Energetic",source,60,1.25)
								TriggerClientEvent("hud:Energetic",source,60)
                safeSetCharacterResidueTime(Passport, Item)
            end
		end, "item")
	end,

	["heroin"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if Armors[Passport] then
			if os.time() < Armors[Passport] then
				local armorTimers = parseInt(Armors[Passport] - os.time())
				TriggerClientEvent("Notify",source,"important","Aguarde <b>" .. armorTimers .. "</b> segundos.",false,5000)
				return
			end
		end
		
		Active[Passport] = os.time() + 8
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Cheirando",8000)
		vRPC._playAnim(source,true,{ "anim@amb@nightclub@peds@","missfbi3_party_snort_coke_b_male3" },true)

		CreateScheduler(Passport, 8000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._ChemicalTimer(Passport,10)
                TriggerClientEvent("Cocaine",source)
                TriggerClientEvent("Energetic",source,15,1.25)
                Armors[Passport] = os.time() + 60
                safeSetCharacterResidueTime(Passport, Item)
            end
        end, "item")
	end,

	["baseadohax"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if Armors[Passport] then
			if os.time() < Armors[Passport] then
				local armorTimers = parseInt(Armors[Passport] - os.time())
				TriggerClientEvent("Notify",source,"important","Aguarde <b>" .. armorTimers .. "</b> segundos.",false,5000)
				return
			end
		end

		Active[Passport] = os.time() + 8
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Fumando",8000)
		vRPC._CreateObjects(source,"amb@world_human_aa_smoke@male@idle_a","idle_c","prop_cs_ciggy_01",49,28422)

		CreateScheduler(Passport, 8000, function()
            Active[Passport] = nil
            vRPC._Destroy(source)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                TriggerClientEvent("Joint",source)
                vPLAYER._movementClip(source,"move_m@shadyped@a")
                Armors[Passport] = os.time() + 60
                vRP._ChemicalTimer(Passport,10)
                vRP._SetArmour(source,10)
                safeSetCharacterResidueTime(Passport, Item)
            end
        end, "item")
	end,

	["lsd"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if Armors[Passport] then
			if os.time() < Armors[Passport] then
				local armorTimers = parseInt(Armors[Passport] - os.time())
				TriggerClientEvent("Notify",source,"important","Aguarde <b>" .. armorTimers .. "</b> segundos.",false,5000)
				return
			end
		end

		Active[Passport] = os.time() + 8
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Fumando",8000)
		vRPC._CreateObjects(source,"amb@world_human_aa_smoke@male@idle_a","idle_c","prop_cs_ciggy_01",49,28422)

        CreateScheduler(Passport, 8000, function()
            Active[Passport] = nil
            vRPC._Destroy(source)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                TriggerClientEvent("Joint",source)
                vPLAYER._movementClip(source,"move_m@shadyped@a")
                Armors[Passport] = os.time() + 60
                vRP._ChemicalTimer(Passport,10)
                vRP._SetArmour(source,10)
                safeSetCharacterResidueTime(Passport, Item)
            end
        end, "item")
	end,

	["cocaine"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if Armors[Passport] then
			if os.time() < Armors[Passport] then
				local armorTimers = parseInt(Armors[Passport] - os.time())
				TriggerClientEvent("Notify",source,"important","Aguarde <b>" .. armorTimers .. "</b> segundos.",false,5000)
				return
			end
		end

		Active[Passport] = os.time() + 8
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Cheirando",8000)
		vRPC._playAnim(source,true,{ "anim@amb@nightclub@peds@","missfbi3_party_snort_coke_b_male3" },true)

		CreateScheduler(Passport, 8000, function()
			Active[Passport] = nil
			vRPC._stopAnim(source)
			Player(source)["state"]["Buttons"] = false

			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._ChemicalTimer(Passport,10)
				TriggerClientEvent("CocaineHigh",source)
				Armors[Passport] = os.time() + 90
				safeSetCharacterResidueTime(Passport, Item)
			end
		end, "item")
	end,

	["bandage"] = function(source,Passport,Amount,Slot,Full,Item,Split)
    local health = vRP.GetHealth(source)

    -- vida mínima 101 / máxima útil 160
    if (not Healths[Passport] or os.time() > Healths[Passport]) then
        if health >= 101 and health <= 140 then

            Active[Passport] = os.time() + 5
            Player(source)["state"]["Buttons"] = true
            TriggerClientEvent("inventory:Close",source)
            TriggerClientEvent("Progress",source,"Passando",5000)
            vRPC._playAnim(source,true,{ "amb@world_human_clipboard@male@idle_a","idle_c" },true)

            CreateScheduler(Passport, 5000, function()
                Active[Passport] = nil
                vRPC._stopAnim(source,false)
                Player(source)["state"]["Buttons"] = false

                if vRP.TakeItem(Passport,Full,1,true,Slot) then
                    TriggerClientEvent("sounds:Private",source,"bandage",0.5)
                    Healths[Passport] = os.time() + 30
                    vRPC._UpgradeHealth(source,35)
                end
            end, "item")

        else
            TriggerClientEvent("Notify",source,"important",
                "Não pode utilizar <b>com vida cheia</b> ou <b>nocauteado</b>.",
                "Atenção",5000)
        end
    else
        local Timer = Healths[Passport] - os.time()
        TriggerClientEvent("Notify",source,"important",
            "Aguarde <b>"..Timer.."</b> segundos.",false,5000)
    end
end,

["atadura"] = function(source,Passport,Amount,Slot,Full,Item,Split)
    local health = vRP.GetHealth(source)

    if (not Healths[Passport] or os.time() > Healths[Passport]) then
        if health >= 101 then

            Active[Passport] = os.time() + 5
            Player(source)["state"]["Buttons"] = true
            TriggerClientEvent("inventory:Close",source)
            TriggerClientEvent("Progress",source,"Passando",5000)
            vRPC._playAnim(source,true,{ "amb@world_human_clipboard@male@idle_a","idle_c" },true)

            CreateScheduler(Passport, 5000, function()
                Active[Passport] = nil
                vRPC._stopAnim(source,false)
                Player(source)["state"]["Buttons"] = false

                if vRP.TakeItem(Passport,Full,1,true,Slot) then
                    TriggerClientEvent("sounds:Private",source,"bandage",0.5)
                    Healths[Passport] = os.time() + 30
                    vRPC._UpgradeHealth(source,25)
                end
            end, "item")

        else
            TriggerClientEvent("Notify",source,"important", "Não pode utilizar <b>com vida cheia</b> ou <b>nocauteado</b>.", "Atenção",5000)
        end
    else
        local Timer = Healths[Passport] - os.time()
        TriggerClientEvent("Notify",source,"important", "Aguarde <b>"..Timer.."</b> segundos ou use uma morfina.",false,5000)
    end
end,

["morfine"] = function(source,Passport,Amount,Slot,Full,Item,Split)
    local inBandageCooldown = Healths[Passport] and os.time() < Healths[Passport]
    local inDrugCooldown = Armors[Passport] and os.time() < Armors[Passport]

    if inBandageCooldown or inDrugCooldown then
        Active[Passport] = os.time() + 4
        Player(source)["state"]["Buttons"] = true
        TriggerClientEvent("inventory:Close",source)
        TriggerClientEvent("Progress",source,"Aplicando Morfina",4000)
        vRPC._playAnim(source,true,{"mp_suicide","pill"},true)

        CreateScheduler(Passport, 4000, function()
            Active[Passport] = nil
            vRPC._Destroy(source)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                Healths[Passport] = nil
                Armors[Passport] = nil
                TriggerClientEvent("Notify",source,"sucesso", "Você aplicou Morfina e removeu o cooldown da atadura e das drogas.",5000)
            end
        end, "item")
        return
    end

    TriggerClientEvent("Notify",source,"negado", "Você não está em cooldown de atadura ou drogas. Use a morfina apenas quando necessário.",5000)
end,

	["analgesic"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if (not Healths[Passport] or os.time() > Healths[Passport]) then
			if vRP.GetHealth(source) > 100 and vRP.GetHealth(source) < 200 then
				Active[Passport] = os.time() + 3
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("inventory:Close",source)
				TriggerClientEvent("Progress",source,"Tomando",3000)
				vRPC._playAnim(source,true,{ "mp_suicide","pill" },true)

				CreateScheduler(Passport, 3000, function()
                    Active[Passport] = nil
                    vRPC._stopAnim(source,false)
                    Player(source)["state"]["Buttons"] = false

                    if vRP.TakeItem(Passport,Full,1,true,Slot) then
                        Healths[Passport] = os.time() + 15
                        vRPC._UpgradeHealth(source,8)
                    end
                end, "item")
			else
				TriggerClientEvent("Notify",source,"important","Não pode utilizar de vida cheia ou nocauteado.","Atenção",5000)
			end
		else
			local Timer = parseInt(Healths[Passport] - os.time())
			TriggerClientEvent("Notify",source,"important","Aguarde <b>"..Timer.."</b> segundos.",false,5000)
		end
	end,

	["oxy"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if (not Healths[Passport] or os.time() > Healths[Passport]) then
			 --if vRP.GetHealth(source) > 100 and vRP.GetHealth(source) < 200 then
				Active[Passport] = os.time() + 4
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("inventory:Close",source)
				TriggerClientEvent("Progress",source,"Tomando",3000)
				vRPC._playAnim(source,true,{ "mp_suicide","pill" },true)
				
				CreateScheduler(Passport, 3000, function()
                    Active[Passport] = nil
                    vRPC._stopAnim(source,false)
                    Player(source)["state"]["Buttons"] = false

                    if vRP.TakeItem(Passport,Full,1,true,Slot) then
                        TriggerClientEvent("CleanEffectDrugs",source)
                        Healths[Passport] = os.time() + 15
                        vRPC._UpgradeHealth(source,20)
                    end
                end, "item")
			 --else
				--TriggerClientEvent("Notify",source,"important","Não pode utilizar de vida cheia ou nocauteado.","Atenção",5000)
			 --end
		else
			local Timer = parseInt(Healths[Passport] - os.time())
			TriggerClientEvent("Notify",source,"important","Aguarde <b>"..Timer.."</b> segundos.",false,5000)
		end
	end,
	--

	["vehkey"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		local Vehicle,Network,Plate = vRPC.VehicleList(source,5)
		if Vehicle then
			if Plate == Split[2] then
				TriggerEvent("garages:LockVehicle",source,Network)
			end
		end
	end,

	["suitcase"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if Split and Split[3] then
			TriggerClientEvent("chest:Open",source,"suitcase:"..Split[3],"Item")
			TriggerClientEvent("inventory:Close",source)
		end
	end,

	["protectorcase"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if Split and Split[3] then
			TriggerClientEvent("chest:Open",source,"protectorcase:"..Split[3],"Item")
			TriggerClientEvent("inventory:Close",source)
		end
	end,

	["treasurebox"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if Split and Split[3] then
			TriggerClientEvent("chest:Open",source,"treasurebox:"..Split[3],"Item",Full)
			TriggerClientEvent("inventory:Close",source)
		end
	end,

	["woodenbox"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if Split and Split[3] then
			TriggerClientEvent("chest:Open",source,"woodenbox:"..Split[3],"Item")
			TriggerClientEvent("inventory:Close",source)
		end
	end,

	["presente"] = function(source,Passport,Amount,Slot,Full,Item,Split,metadatas)
		TriggerClientEvent('bodhix-Roller:client:start', source, {name = "rollers"})
	end,

	["newchars"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRP.TakeItem(Passport,Full,1,true,Slot) then
			vRP._UpgradeChars(source)
			TriggerClientEvent("inventory:Update",source,"Backpack")
			TriggerClientEvent("Notify",source,"sucess","Personagem liberado.",5000)
		end
	end,

	["newchar"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRP.TakeItem(Passport,Full,1,true,Slot) then
			vRP._UpgradeChars(source)
			TriggerClientEvent("inventory:Update",source,"Backpack")
			TriggerClientEvent("Notify",source,"sucess","Personagem liberado.",5000)
		end
	end,

	["hoverboard"] = function(source,Passport,Amount,Slot,Full,Item,Split,metadatas)
		TriggerClientEvent('bodhix-Retro:client:start', source, {name = "hoverboard"})
	end,

	["skate"] = function(source,Passport,Amount,Slot,Full,Item,Split,metadatas)
		TriggerClientEvent('bodhix-skating:client:start', source, {name = "skateboard"})
	end,

	["gemstone"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRP.TakeItem(Passport,Full,Amount,false,Slot) then
			TriggerClientEvent("inventory:Update",source,"Backpack")
			vRP._UpgradeGemstone(Passport,Amount)
			
			local Identity = vRP.Identity(Passport)
			local x, y, z = vRP.GetEntityCoords(source)
			
			exports["vrp"]:Embed("invcoins",
				"**Passaporte:** " .. Passport ..
				"\n**Nome:** " .. Identity.name .. " " .. Identity.name2 ..
				"\n**Ação:** Usou item coins" ..
				"\n**Quantidade:** " .. Amount .. " coin(s)" ..
				"\n**Slot:** " .. Slot ..
				"\n**Local:** " .. math.floor(x) .. ", " .. math.floor(y) .. ", " .. math.floor(z) ..
				"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
			0x9b59b6)
		end
	end,

	["namechange"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)

		local Keyboard = vKEYBOARD.keyDouble(source,"Nome:","Sobrenome:")
		if Keyboard then
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				TriggerClientEvent("Notify",source,"sucess","Passaporte atualizado.",5000)
				TriggerClientEvent("inventory:Update",source,"Backpack")
				vRP._UpgradeNames(Passport,Keyboard[1],Keyboard[2])
			end
		end
	end,

	["chip"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)

		local Keyboard = vKEYBOARD.keyDouble(source,"Três primeiros digitos:","Três ultimos digitos:")
		if Keyboard then
			local Fir = sanitizeString(Keyboard[1],"0123456789",true)
			local Sec = sanitizeString(Keyboard[2],"0123456789",true)
			if string.len(Fir) == 3 and string.len(Sec) == 3 then
				if not vRP.UserPhone(Keyboard[1] .. "-" .. Keyboard[2]) then
					if vRP.TakeItem(Passport,Full,1,true,Slot) then
						TriggerClientEvent("Notify",source,"sucess","Telefone atualizado.","Sucesso",5000)
						TriggerClientEvent("inventory:Update",source,"Backpack")
						vRP._UpgradePhone(Passport,Keyboard[1] .. "-" .. Keyboard[2])
					end
				else
					TriggerClientEvent("Notify",source,"important","O número escolhido já possui um proprietário.","Atenção",5000)
				end
			else
				TriggerClientEvent("Notify",source,"negado","O número telefônico deve conter 6 dígitos e somente números.","important",5000)
			end
		end
	end,

	["dices"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Jogando",1750)
		vRPC._playAnim(source,true,{ "anim@mp_player_intcelebrationmale@wank","wank" },true)

		Wait(1750)

		Active[Passport] = nil
		vRPC._stopAnim(source,false)
		Player(source)["state"]["Buttons"] = false

		local Dice = math.random(6)
		local Players = vRPC.Players(source)
		for _,v in pairs(Players) do
			async(function()
				TriggerClientEvent("showme:pressMe",v,source,"<img src='images/" .. Dice .. ".png'>",10,true)
			end)
		end
	end,
	

	["silvercoin"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Jogando",1750)
		vRPC._playAnim(source,true,{ "anim@mp_player_intcelebrationmale@wank","wank" },true)

		Wait(1750)

		Active[Passport] = nil
		vRPC._stopAnim(source,false)
		Player(source)["state"]["Buttons"] = false

		local Coins = math.random(2)
		local Sides = { "Cara","Coroa" }
		local Identity = vRP.Identity(Passport)
		local Players = vRPC.ClosestPeds(source,5)
		for _,v in pairs(Players) do
			async(function()
				TriggerClientEvent("chat:chatMessage",v,Identity["name"] .. " " .. Identity["name2"],Sides[Coins])
			end)
		end
	end,

	["goldcoin"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Jogando",1750)
		vRPC._playAnim(source,true,{ "anim@mp_player_intcelebrationmale@wank","wank" },true)

		Wait(1750)

		Active[Passport] = nil
		vRPC._stopAnim(source,false)
		Player(source)["state"]["Buttons"] = false

		local Coins = math.random(2)
		local Sides = { "Cara","Coroa" }
		local Identity = vRP.Identity(Passport)
		local Players = vRPC.ClosestPeds(source,5)
		for _,v in pairs(Players) do
			async(function()
				TriggerClientEvent("chat:chatMessage",v,Identity["name"] .. " " .. Identity["name2"],Sides[Coins])
			end)
		end
	end,

	["cigarette"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRP.ConsultItem(Passport,"lighter",1) then
			Active[Passport] = os.time() + 7
			Player(source)["state"]["Buttons"] = true
			TriggerClientEvent("inventory:Close",source)
			TriggerClientEvent("Progress",source,"Fumando",10000)
			vRPC._CreateObjects(source,"amb@world_human_aa_smoke@male@idle_a","idle_c","prop_cs_ciggy_01",49,28422)

			CreateScheduler(Passport, 10000, function()
				Active[Passport] = nil
				vRPC._Destroy(source)
				Player(source)["state"]["Buttons"] = false
			end, "item")
		else
			TriggerClientEvent("Notify",source,"important","Precisa de <b>1x " .. itemName("lighter") .. "</b>.","Atenção",5000)
		end
	end,

	["medkit"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if exports["hud"]:Reposed(Passport) then
			TriggerClientEvent("Notify",source,"important","Não é seguro usar um medkit agora, procure um médico para receber tratamento adequado...",5000)
			return
		end

		if (not Healths[Passport] or os.time() > Healths[Passport]) then
			if vRP.GetHealth(source) > 100 and vRP.GetHealth(source) < 200 then
				local TimeUseOne, TimeUseTwo = 10, 10000

				Active[Passport] = os.time() + parseInt(TimeUseOne)
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("inventory:Close",source)
				TriggerClientEvent("Progress",source,"Passando",parseInt(TimeUseTwo))
				vRPC._playAnim(source,true,{ "amb@world_human_clipboard@male@idle_a","idle_c" },true)

				CreateScheduler(Passport, TimeUseTwo, function()
					Active[Passport] = nil
					vRPC._stopAnim(source,false)
					Player(source)["state"]["Buttons"] = false

					if vRP.TakeItem(Passport,Full,1,true,Slot) then
						Healths[Passport] = os.time() + 60
						vRPC._UpgradeHealth(source,50)
					end
				end, "item")
			else
				TriggerClientEvent("Notify",source,"important","Não pode utilizar de vida cheia ou nocauteado.","Atenção",5000)
			end
		else
			local Timer = parseInt(Healths[Passport] - os.time())
			TriggerClientEvent("Notify",source,"important","Aguarde <b>"..Timer.."</b> segundos.",false,5000)
		end
	end,

	["binoculars"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		local Ped = GetPlayerPed(source)
		if GetSelectedPedWeapon(Ped) ~= GetHashKey("WEAPON_UNARMED") then
			return
		end

		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("inventory:Camera",source,true)
	end,

	["camera"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		local Ped = GetPlayerPed(source)
		if GetSelectedPedWeapon(Ped) ~= GetHashKey("WEAPON_UNARMED") then
			return
		end

		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("freecam:Active",source)
	end,

	["teddy"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"impexp_int-0","mp_m_waremech_01_dual-0","v_ilev_mr_rasberryclean",49,24817,-0.20,0.46,-0.016,-180.0,-90.0,0.0)
	end,

	["ultrassom"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"amb@code_human_in_bus_passenger_idles@female@tablet@idle_a","idle_a","LV_ultrassom",49,28422,-0.05,0.0,0.0,0.0,-90.0,0.0)
	end,

	["urna"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.GetHealth(source) > 100 then
			TriggerClientEvent("inventory:Close", source)
			TriggerClientEvent("emotes", source, "urna")
		end
	end,

	["recemnascido"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"impexp_int-0","mp_m_waremech_01_dual-0","myc_baby",50,60309,0.010,0.205,0.0,240.0,0.0,0.0)
	end,

	["merida"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"impexp_int-0","mp_m_waremech_01_dual-0","Merida",50,60309,0.030,0.05,0.0,240.0,0.0,0.0)
	end,

	["sailor"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"impexp_int-0","mp_m_waremech_01_dual-0","Sailor",50,60309,0.030,0.05,0.0,240.0,0.0,0.0)
	end,

	["barbie"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"impexp_int-0","mp_m_waremech_01_dual-0","barbie",50,60309,0.030,0.05,0.0,240.0,0.0,0.0)
	end,

	["mirabel"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"impexp_int-0","mp_m_waremech_01_dual-0","Mirabel",50,60309,0.030,0.05,0.0,240.0,0.0,0.0)
	end,

	["olaf"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"impexp_int-0","mp_m_waremech_01_dual-0","Olaf",50,60309,0.030,0.05,0.0,240.0,0.0,0.0)
	end,

	["woody"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"impexp_int-0","mp_m_waremech_01_dual-0","Woody",50,60309,0.030,0.05,0.0,240.0,0.0,0.0)
	end,

	["homemaranha"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"impexp_int-0","mp_m_waremech_01_dual-0","SpiderMan",50,60309,0.030,0.05,0.0,240.0,0.0,0.0)
	end,

	
	
	["balaoboy"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"anim@heists@humane_labs@finale@keycards","ped_a_enter_loop","balaox5",49,18905,0.12, -0.11, -0.03, -100.0, 100.0, -15.0)
	end,
	
	["balaogirl"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"anim@heists@humane_labs@finale@keycards","ped_a_enter_loop","balaox6",49,18905,0.12, -0.11, -0.03, -100.0, 100.0, -15.0)
	end,
	

	["carrinhobebe"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if exports["cerberus"]:SafeEvent(source, "babystroller:spawn", { time = 5, noBan = true, notification = false }) then return end
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			TriggerClientEvent("inventory:Close", source)
			TriggerClientEvent("inventory:Update", source, "Backpack")
			TriggerEvent("babystroller:spawnForPlayer", source, Passport)
		end
	end,

	["carteiraporte"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)

		local data = vRP.CarteiraPorteGet(Passport)
		if not data then
			TriggerClientEvent("Notify", source, "important", "Esta carteirinha do porte não possui registro ou os dados não estão disponíveis.", 7000)
			return
		end

		local msg = "<b>CARTEIRINHA DO PORTE</b><br>" ..
			"NOME: <b>" .. (data["nome"] or "Não informado") .. "</b><br>" ..
			"SEXO: <b>" .. (data["sexo"] or "Não informado") .. "</b><br>" ..
			"DATA DE NASCIMENTO: <b>" .. (data["dataNasc"] or "Não informado") .. "</b><br>" ..
			"Nº DE REGISTRO: <b>" .. (data["registrationNumber"] or "Não informado") .. "</b><br>" ..
			"EXPEDIDO EM: <b>" .. os.date("%d/%m/%Y", parseInt(data["expedidoEm"])) .. "</b>"

		TriggerClientEvent("Notify", source, "important", msg, 12000)

		local Players = vRPC.ClosestPeds(source, 2)
		for _, v in pairs(Players) do
			if v ~= source then
				async(function()
					TriggerClientEvent("Notify", v, "important", msg, 12000)
				end)
			end
		end
	end,

	["carteiraadvogado"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)

		local data = vRP.CarteiraAdvogadoGet(Passport)
		if not data then
			TriggerClientEvent("Notify", source, "important", "Esta carteirinha da OAB não possui registro ou os dados não estão disponíveis.", 7000)
			return
		end

		local msg = "<b>CARTEIRINHA DA OAB</b><br>" ..
			"NOME: <b>" .. (data["nome"] or "Não informado") .. "</b><br>" ..
			"SEXO: <b>" .. (data["sexo"] or "Não informado") .. "</b><br>" ..
			"DATA DE NASCIMENTO: <b>" .. (data["dataNasc"] or "Não informado") .. "</b><br>" ..
			"Nº DE REGISTRO: <b>" .. (data["registrationNumber"] or "Não informado") .. "</b><br>" ..
			"EXPEDIDO EM: <b>" .. os.date("%d/%m/%Y", parseInt(data["expedidoEm"])) .. "</b>"

		TriggerClientEvent("Notify", source, "important", msg, 12000)

		local Players = vRPC.ClosestPeds(source, 2)
		for _, v in pairs(Players) do
			if v ~= source then
				async(function()
					TriggerClientEvent("Notify", v, "important", msg, 12000)
				end)
			end
		end
	end,

	["carteirabreve"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)

		local data = vRP.BreveGet(Passport)
		if not data then
			TriggerClientEvent("Notify", source, "important", "Esta carteira não possui cadastro de brevê ou os dados ainda não estão disponíveis.", 7000)
			return
		end

		local now = os.time()
		if now > parseInt(data["expiresAt"]) then
			TriggerClientEvent("Notify", source, "negado", "Brevê <b>vencido</b>.<br>Validade: <b>" .. os.date("%d/%m/%Y", parseInt(data["expiresAt"])) .. "</b><br>Procure a GRA/Alto Comando para renovar.", 10000)
			return
		end

		local msg = "<b>CARTEIRA DE PILOTO BREVÊ</b><br>" ..
			"NOME: <b>" .. data["holderName"] .. "</b><br>" ..
			"PASSAPORTE: <b>" .. data["holderPassport"] .. "</b><br>" ..
			"DATA DE EMISSÃO: <b>" .. os.date("%d/%m/%Y", parseInt(data["issuedAt"])) .. "</b><br>" ..
			"DATA DE VALIDADE: <b>" .. os.date("%d/%m/%Y", parseInt(data["expiresAt"])) .. "</b>"

		TriggerClientEvent("Notify", source, "important", msg, 12000)

		local Players = vRPC.ClosestPeds(source, 2)
		for _, v in pairs(Players) do
			if v ~= source then
				async(function()
					TriggerClientEvent("Notify", v, "important", msg, 12000)
				end)
			end
		end
	end,

	["titulo_eleitor"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)

		local data = vRP.TituloEleitorGet(Passport)
		if not data then
			TriggerClientEvent("Notify", source, "important", "Este título de eleitor não possui registro ou os dados não estão disponíveis.", 7000)
			return
		end

		local msg = "<b>TÍTULO DE ELEITOR</b><br>" ..
			"NOME: <b>" .. data["nome"] .. "</b><br>" ..
			"SEXO: <b>" .. data["sexo"] .. "</b><br>" ..
			"DATA DE NASCIMENTO: <b>" .. data["dataNasc"] .. "</b><br>" ..
			"Nº DE REGISTRO: <b>" .. data["registrationNumber"] .. "</b><br>" ..
			"EXPEDIDO EM: <b>" .. os.date("%d/%m/%Y", parseInt(data["expedidoEm"])) .. "</b>"

		TriggerClientEvent("Notify", source, "important", msg, 12000)

		local Players = vRPC.ClosestPeds(source, 2)
		for _, v in pairs(Players) do
			if v ~= source then
				async(function()
					TriggerClientEvent("Notify", v, "important", msg, 12000)
				end)
			end
		end
	end,

	["StrollerToyPINK"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"anim@mp_rollarcoaster","safety_bar_grip_move_a_player_two","StrollerToyPINK",49,-1,0.02, 0.42, -1.02, 0.0, 0.0, 90.0)
	end,

	["stollerwithcow"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"anim@mp_rollarcoaster","safety_bar_grip_move_a_player_two","stollerwithcow",49,-1,0.02, 0.42, -1.02, 0.0, 0.0, 90.0)
	end,

	["strollerdollblood"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"anim@mp_rollarcoaster","safety_bar_grip_move_a_player_two","strollerdollblood",49,-1,0.02, 0.42, -1.02, 0.0, 0.0, 90.0)
	end,

	["strollerdollblue"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"anim@mp_rollarcoaster","safety_bar_grip_move_a_player_two","strollerdollblue",49,-1,0.02, 0.42, -1.02, 0.0, 0.0, 90.0)
	end,

	["strollerdollbombom"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"anim@mp_rollarcoaster","safety_bar_grip_move_a_player_two","strollerdollbombom",49,-1,0.02, 0.42, -1.02, 0.0, 0.0, 90.0)
	end,

	["pushertoy"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"anim@mp_rollarcoaster","safety_bar_grip_move_a_player_two","pushertoy",49,-1,0.02, 0.42, -1.02, 0.0, 0.0, 90.0)
	end,

	["pushertoy2"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"anim@mp_rollarcoaster","safety_bar_grip_move_a_player_two","pushertoy2",49,-1,0.02, 0.42, -1.02, 0.0, 0.0, 90.0)
	end,

	["rose"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		vRPC._CreateObjects(source,"anim@heists@humane_labs@finale@keycards","ped_a_enter_loop","prop_single_rose",49,18905,0.13,0.15,0.0,-100.0,0.0,-20.0)
	end,

	["dildobahamas"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Vibrando",5000)
		vRPC._CreateObjects(source,"switch@trevor@jerking_off","trev_jerking_off_loop","prop_cs_dildo_01",49,28422,0.09,0.05,-0.03,90.0,80.0,30.0)

		CreateScheduler(Passport, 5000, function()
			Active[Passport] = nil
			vRPC._Destroy(source)
			Player(source)["state"]["Buttons"] = false

			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._ChemicalTimer(Passport,5)
				vRP._UpgradeHunger(Passport,50)
				vRP._UpgradeThirst(Passport,50)
				TriggerClientEvent("Energetic",source,50,1.30)
				TriggerClientEvent("hud:Energetic",source,50)
			end
		end, "item")
	end,

	["flanela"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:useFlanela", source)
	end,
	["firecracker"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not vRPC.InsideVehicle(source) and not vCLIENT.checkCracker(source) then
			Active[Passport] = os.time() + 3
			Player(source)["state"]["Buttons"] = true
			TriggerClientEvent("inventory:Close",source)
			TriggerClientEvent("Progress",source,"Acendendo",3000)
			vRPC._playAnim(source,false,{ "anim@mp_fireworks","place_firework_3_box" },true)

			CreateScheduler(Passport, 3000, function()
                Active[Passport] = nil
                vRPC._stopAnim(source,false)
                Player(source)["state"]["Buttons"] = false

                if vRP.TakeItem(Passport,Full,1,true,Slot) then
                    TriggerClientEvent("inventory:Firecracker",source)
                end
            end, "item")
		end
	end,

	["nitro"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not vRPC.InsideVehicle(source) then
			local Vehicle,Network,Plate = vRPC.VehicleList(source,4)
			if Vehicle then
				vRPC._AnimActive(source)
				Active[Passport] = os.time() + 7
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("inventory:Close",source)
				TriggerClientEvent("Progress",source,"Trocando",10000)
				TriggerClientEvent("player:VehicleHood",source,Network,"open")
				vRPC._playAnim(source,false,{ "mini@repair","fixing_a_player" },true)

				CreateScheduler(Passport, 10000, function()
                    Active[Passport] = nil
                    vRPC._stopAnim(source,false)
                    Player(source)["state"]["Buttons"] = false

                    if vRP.TakeItem(Passport,Full,1,true,Slot) then
                        Entity(NetworkGetEntityFromNetworkId(Network)).state:set("Nitro",1000,true)
                    end
                end, "item")

				TriggerClientEvent("player:VehicleHood",source,Network,"close")
			end
		end
	end,

	["repelente"] = function(source,Passport,Amount,Slot,Full,Item,Split)

		if not vRP.HasGroup(Passport, "Kids") then
			TriggerClientEvent("Notify",source,"negado","Apenas crianças podem ",false,5000)
			return
		end

		if Armors[Passport] then
			if os.time() < Armors[Passport] then
				local armorTimers = parseInt(Armors[Passport] - os.time())
				TriggerClientEvent("Notify",source,"important","Aguarde <b>" .. armorTimers .. "</b> segundos.",false,5000)
		return
		end
	end

	local TimeUseOne, TimeUseTwo = 15, 15000

	Active[Passport] = os.time() + parseInt(TimeUseOne)
	Player(source)["state"]["Buttons"] = true
	TriggerClientEvent("inventory:Close",source)
	TriggerClientEvent("Progress",source,"Aplicando Repelente",parseInt(TimeUseTwo))
		vRPC._playAnim(source,true,{ "clothingtie","try_tie_negative_a" },true)

        CreateScheduler(Passport, TimeUseTwo, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				Armors[Passport] = os.time() + 45
				vRP._SetArmour(source,20)
			end
        end, "item")
	end,

	["vest"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if Armors[Passport] then
			if os.time() < Armors[Passport] then
				local armorTimers = parseInt(Armors[Passport] - os.time())
				TriggerClientEvent("Notify",source,"important","Aguarde <b>" .. armorTimers .. "</b> segundos.",false,5000)
				return
			end
		end

		local TimeUseOne, TimeUseTwo = 10, 10000

		-- for _,Table in pairs(GetGroup) do
		-- 	if vRP.HasGroup(Passport,Table["Group"]) then
		-- 		TimeUseOne = TimeUseOne / 2
		-- 		TimeUseTwo = TimeUseTwo / 2
		-- 	end
		-- end

		Active[Passport] = os.time() + parseInt(TimeUseOne)
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Vestindo",parseInt(TimeUseTwo))
		vRPC._playAnim(source,true,{ "clothingtie","try_tie_negative_a" },true)

        CreateScheduler(Passport, TimeUseTwo, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                Armors[Passport] = os.time() + 300
                vRP._SetArmour(source,100)
            end
        end, "item")
	end,


    ["vestbombeiro"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if Armors[Passport] then
			if os.time() < Armors[Passport] then
				local armorTimers = parseInt(Armors[Passport] - os.time())
				TriggerClientEvent("Notify",source,"important","Aguarde <b>" .. armorTimers .. "</b> segundos.",false,5000)
				return
			end
		end

		local TimeUseOne, TimeUseTwo = 10, 10000


		Active[Passport] = os.time() + parseInt(TimeUseOne)
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Vestindo",parseInt(TimeUseTwo))
		vRPC._playAnim(source,true,{ "clothingtie","try_tie_negative_a" },true)

        CreateScheduler(Passport, TimeUseTwo, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                Armors[Passport] = os.time() + 300
                vRP._SetArmour(source,100)
            end
        end, "item")
	end,

	["GADGET_PARACHUTE"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		Active[Passport] = os.time() + 1
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Usando",1000)

        CreateScheduler(Passport, 1000, function()
            Active[Passport] = nil
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vCLIENT._Parachute(source)
            end
        end, "item")
	end,	

	["toolbox"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if source and not exports.admin:checkAndRegisterEventUsage(source, 'toolbox') then
			return
		end

		if not vRPC.InsideVehicle(source) then
			local Vehicle,Network,Plate = vRPC.VehicleList(source,4)
			if Vehicle then
				vRPC._AnimActive(source)
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("inventory:Close",source)
				vRPC._playAnim(source,false,{ "mini@repair","fixing_a_player" },true)

				local Players = vRPC.Players(source)
				for _,v in pairs(Players) do
					async(function()
						TriggerClientEvent("player:VehicleHood",v,Network,"open")
					end)
				end

				Active[Passport] = os.time() + 7
				TriggerClientEvent("Progress",source,"Reparando",15000)

				CreateScheduler(Passport, 15000, function()
					Active[Passport] = nil

					if vRP.TakeItem(Passport,Full,1,true,Slot) then
						local vehicle = NetworkGetEntityFromNetworkId(Network)
						if DoesEntityExist(vehicle) then
							local owner = NetworkGetEntityOwner(vehicle)
							TriggerClientEvent("inventory:repairVehicle",owner,Network,Plate)
						end
						local Players = vRPC.Players(source)
						for _,v in pairs(Players) do
							async(function()
								TriggerClientEvent("inventory:repairVehicle",-1,Network,Plate)
							end)
						end
					end

					local Players = vRPC.Players(source)
					for _,v in pairs(Players) do
						async(function()
							TriggerClientEvent("player:VehicleHood",v,Network,"close")
						end)
					end

					Player(source)["state"]["Buttons"] = false
					vRPC._Destroy(source)
				end, "item")
			end
		end
	end,

	["advancedtoolbox"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if source and not exports.admin:checkAndRegisterEventUsage(source, 'advancedtoolbox') then
			return
		end

		if not vRPC.InsideVehicle(source) then
			local Vehicle,Network,Plate = vRPC.VehicleList(source,4)
			if Vehicle then
				vRPC._AnimActive(source)
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("inventory:Close",source)
				vRPC._playAnim(source,false,{ "mini@repair","fixing_a_player" },true)

				-- local Players = vRPC.Players(source)
				-- for _,v in pairs(Players) do
				-- 	async(function()
						-- TriggerClientEvent("player:VehicleHood",-1,Network,"open")
				-- 	end)
				-- end

				if exports['taskbar']:Taskbar(source, 2, 30) then
					Active[Passport] = os.time() + 7
					TriggerClientEvent("Progress",source,"Reparando",7000)

					CreateScheduler(Passport, 7000, function()
                        Active[Passport] = nil

                        if vRP.TakeItem(Passport,Full,1,true,Slot) then
							local vehicle = NetworkGetEntityFromNetworkId(Network)
							if DoesEntityExist(vehicle) then
								local owner = NetworkGetEntityOwner(vehicle)
								TriggerClientEvent("inventory:repairVehicle",owner,Network,Plate)
							end
                            -- local Players = vRPC.Players(source)
                            -- for _,v in pairs(Players) do
                            --     async(function()
                                    -- TriggerClientEvent("inventory:repairVehicle",-1,Network,Plate)
                            --     end)
                            -- end

                            local Number = parseInt(Split[2]) - 1

                            if Number >= 1 then
                                vRP._GiveItem(Passport,"advancedtoolbox-" .. Number,1,false)
                            end
                        end

						Player(source)["state"]["Buttons"] = false
						Active[Passport] = nil
						vRPC._Destroy(source)
                    end, "item")
				end

				-- local Players = vRPC.Players(source)
				-- for _,v in pairs(Players) do
				-- 	async(function()
						-- TriggerClientEvent("player:VehicleHood",-1,Network,"close")
				-- 	end)
				-- end

				
			end
		end
	end,

	["chavemestra"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not Player(source)["state"]["Handcuff"] then
			local nearProperty = exports["heyy_houses"]:getNearestProperty(GetEntityCoords(GetPlayerPed(source)))
			if nearProperty and nearProperty.distance < 2.0 then
				if not exports["heyy_houses"]:isPropertyStealable(nearProperty.label) then
					TriggerClientEvent("Notify", source, "negado", "Essa casa não pode ser roubada.")
					return true
				end

				TriggerClientEvent("inventory:Close", source)
				Player(source)["state"]["Buttons"] = true
				vRPC._playAnim(source, false, { "missheistfbi3b_ig7", "lift_fibagent_loop" }, false)
				
				local Brokenkey = 950

				if exports['taskbar']:Taskbar(source, 1, 30) then
					if exports["heyy_houses"]:isPropertyStealable(nearProperty.label) then
						if vRP.TakeItem(Passport, Full, 1, false) then
							Brokenkey = 900
							exports["heyy_houses"]:tryStealProperty(source)
							TriggerEvent("Wanted", source, Passport, 60)
						end
					else
						TriggerClientEvent("Notify", source, "negado", "Essa casa não pode ser roubada (cooldown ativo).")
					end
				end

				if math.random(1000) >= Brokenkey then
					if vRP.TakeItem(Passport, Full, 1, false) then
						vRP._GiveItem(Passport, "chavemestra-0", 1, false)
						TriggerClientEvent("NotifyItens", source, { "-", "chavemestra", 1, "Chave Mestra" })
					end
				end

				Player(source)["state"]["Buttons"] = false
				vRPC._stopAnim(source, false)
				return true
			end
		end
		return true
	end,
	
	["lockpick"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if Player(source)["state"]["HospitalSafezone"] then
			TriggerClientEvent("Notify",source,"negado","Não é possível usar lockpick aqui.",5000)
			return
		end
		if not Player(source)["state"]["Handcuff"] then

			local function reduceLockpickDurability(currentFull, currentSlot)
				currentFull = currentFull or Full
				currentSlot = currentSlot or Slot
				local durability = itemDurability(Item)
				if durability then
					local Inventory = vRP.Inventory(Passport)
					local currentItem = currentFull
					
					if currentSlot and Inventory[tostring(currentSlot)] then
						currentItem = Inventory[tostring(currentSlot)]["item"]
					end
					
					local SplitItem = splitString(currentItem,"-")
					local currentTimestamp = SplitItem[2] and parseInt(SplitItem[2]) or os.time()
					local wearTime = 43200 
					local newTimestamp = currentTimestamp - wearTime
					
					local newItemName = Item .. "-" .. newTimestamp
					
					if vRP.TakeItem(Passport, currentItem, 1, false, currentSlot) then
						vRP._GiveItem(Passport, newItemName, 1, false)
					end
				end
			end

			local Vehicle,Network,Plate,Model,Class = vRPC.VehicleList(source,4)
			if Vehicle then
				local Brokenpick = 950

				if Model == "stockade" or Class == 15 or Class == 16 or Class == 19 then
					return
				end

				if vRPC.InsideVehicle(source) then
					vRPC._AnimActive(source)
					vGARAGE._startAnimHotwired(source)
					Active[Passport] = os.time() + 100
					Player(source)["state"]["Buttons"] = true
					TriggerClientEvent("inventory:Close",source)
					local Networked = NetworkGetEntityFromNetworkId(Network)

					if exports['taskbar']:Taskbar(source, 2, 30) then
						local lockpickSuccess = false
						local policeCalled = false
						
						if math.random(100) <= 90 then
							Brokenpick = 900
							lockpickSuccess = true
							TriggerEvent("plateEveryone",Network)
							TriggerEvent("platePlayers",Plate,Passport)
							TriggerClientEvent("inventory:vehicleAlarm",source,Network,Plate)

							local Network = NetworkGetEntityFromNetworkId(Network)
							if GetVehicleDoorLockStatus(Network) == 2 then
								SetVehicleDoorsLocked(Network,1)
							end
							
							TriggerClientEvent("Notify",source,"sucesso","Veículo aberto com sucesso!",5000)
							safeSetCharacterResidueTime(Passport, "Ferrugem")
						else
							TriggerClientEvent("Notify",source,"negado","Falha ao abrir o veículo. Tente novamente.",5000)
						end

						if math.random(100) >= 75 then
							policeCalled = true
							local Coords = vRP.GetEntityCoords(source)
							local Service = vRP.NumPermission("Police", nil, true)
							for Passports,Sources in pairs(Service) do
								async(function()
									TriggerClientEvent("NotifyPush",Sources,{ code = 31,title = "Roubo de Veículo",x = Coords["x"],y = Coords["y"],z = Coords["z"],vehicle = VehicleName(Model) .. " - " .. Plate,time = "Recebido às " .. os.date("%H:%M"),blipColor = 44 })
								end)
							end
						end
						
					local Coords = vRP.GetEntityCoords(source)
					if Coords and Model and Plate and Passport then
						local VehicleNameStr
						local success, result = pcall(function() return VehicleName(Model) end)
						if success then
							VehicleNameStr = result or tostring(Model)
						else
							VehicleNameStr = tostring(Model)
						end
						
						local CoordsStr
						success, result = pcall(function() 
							return mathLegth(Coords["x"]) .. ", " .. mathLegth(Coords["y"]) .. ", " .. mathLegth(Coords["z"])
						end)
						if success then
							CoordsStr = result
						else
							CoordsStr = tostring(Coords["x"]) .. ", " .. tostring(Coords["y"]) .. ", " .. tostring(Coords["z"])
						end
						
						exports["vrp"]:Embed("lockpick",
							"**Passaporte:** " .. Passport ..
							"\n**Item:** Lockpick" ..
							"\n**Veículo:** " .. VehicleNameStr ..
							"\n**Placa:** " .. Plate ..
							"\n**Localização:** Dentro do veículo" ..
							"\n**Sucesso:** " .. (lockpickSuccess and "Sim" or "Não") ..
							"\n**Polícia alertada:** " .. (policeCalled and "Sim" or "Não") ..
							"\n**Coordenadas:** " .. CoordsStr ..
							"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
						0xe67e22)
					end
						
						reduceLockpickDurability()

						if math.random(1000) >= Brokenpick then
							if vRP.TakeItem(Passport,Full,1,false) then
								vRP._GiveItem(Passport,"lockpick-0",1,false)
								TriggerClientEvent("NotifyItens",source,{ "-","lockpick",1,"Lockpick de Alumínio" })
								TriggerClientEvent("Notify",source,"importante","Seu lockpick quebrou!",5000)
							end
						end
					else
						TriggerClientEvent("Notify",source,"negado","Ação cancelada.",3000)
					end

					Player(source)["state"]["Buttons"] = false
					vGARAGE._stopAnimHotwired(source,Networked)
					vRPC._AnimActive(source)
					Active[Passport] = nil
				else
					vRPC._AnimActive(source)
					Active[Passport] = os.time() + 100
					Player(source)["state"]["Buttons"] = true
					TriggerClientEvent("inventory:Close",source)
					vRPC._playAnim(source,false,{ "missfbi_s4mop","clean_mop_back_player" },true)

					if string.sub(Plate,1,4) == "DISM" then
						if exports['taskbar']:Taskbar(source, 2, 30) then
							Brokenpick = 900
							Active[Passport] = os.time() + 7
							TriggerClientEvent("inventory:Dismapatch",source)
							TriggerClientEvent("Progress",source,"Abrindo",10000)

							local policeCalled = false
							if math.random(100) <= 55 then
								policeCalled = true
								local Coords = vRP.GetEntityCoords(source)
								local Service = vRP.NumPermission("Police", nil, true)
								for Passports,Sources in pairs(Service) do
									async(function()
										TriggerClientEvent("NotifyPush",Sources,{ code = 31,title = "Roubo de Veículo",x = Coords["x"],y = Coords["y"],z = Coords["z"],vehicle = VehicleName(Model) .. " - " .. Plate,time = "Recebido às " .. os.date("%H:%M"),blipColor = 44 })
									end)
								end
							end

							CreateScheduler(Passport, 10000, function()
								Active[Passport] = nil

								TriggerEvent("plateEveryone",Network)
								TriggerClientEvent("inventory:vehicleAlarm",source,Network,Plate)

								local Network = NetworkGetEntityFromNetworkId(Network)
								if GetVehicleDoorLockStatus(Network) == 2 then
									SetVehicleDoorsLocked(Network,1)
								end
								
								TriggerClientEvent("Notify",source,"sucesso","Veículo aberto com sucesso!",5000)
								safeSetCharacterResidueTime(Passport, "Ferrugem")
								reduceLockpickDurability(Full, Slot)
								
								Player(source)["state"]["Buttons"] = false
								vRPC._Destroy(source)
							end, "item")
							
						local Coords = vRP.GetEntityCoords(source)
						if Coords and Model and Plate and Passport then
							local VehicleNameStr
							local success, result = pcall(function() return VehicleName(Model) end)
							if success then
								VehicleNameStr = result or tostring(Model)
							else
								VehicleNameStr = tostring(Model)
							end
							
							local CoordsStr
							success, result = pcall(function() 
								return mathLegth(Coords["x"]) .. ", " .. mathLegth(Coords["y"]) .. ", " .. mathLegth(Coords["z"])
							end)
							if success then
								CoordsStr = result
							else
								CoordsStr = tostring(Coords["x"]) .. ", " .. tostring(Coords["y"]) .. ", " .. tostring(Coords["z"])
							end
							
							exports["vrp"]:Embed("lockpick",
								"**Passaporte:** " .. Passport ..
								"\n**Item:** Lockpick" ..
								"\n**Veículo:** " .. VehicleNameStr .. " (Desmanche)" ..
								"\n**Placa:** " .. Plate ..
								"\n**Localização:** Fora do veículo" ..
								"\n**Polícia alertada:** " .. (policeCalled and "Sim" or "Não") ..
								"\n**Coordenadas:** " .. CoordsStr ..
								"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
							0xe67e22)
						end

							if math.random(1000) >= Brokenpick then
								if vRP.TakeItem(Passport,Full,1,false) then
									vRP._GiveItem(Passport,"lockpick-0",1,false)
									TriggerClientEvent("NotifyItens",source,{ "-","lockpick",1,"Lockpick de Alumínio" })
									TriggerClientEvent("Notify",source,"importante","Seu lockpick quebrou!",5000)
								end
							end
						else
							TriggerClientEvent("Notify",source,"negado","Ação cancelada.",3000)
							Player(source)["state"]["Buttons"] = false
							vRPC._Destroy(source)
							Active[Passport] = nil
						end
					else
						if exports['taskbar']:Taskbar(source, 2, 30) then
							local lockpickSuccess = false
							local policeCalled = false

							local itemWasWorn = false
							local durability = itemDurability(Item)
							if durability then
								local Inventory = vRP.Inventory(Passport)
								local currentItem = Full
								if Slot and Inventory[tostring(Slot)] then
									currentItem = Inventory[tostring(Slot)]["item"]
								end
								
								local SplitItem = splitString(currentItem,"-")
								local currentTimestamp = SplitItem[2] and parseInt(SplitItem[2]) or os.time()
								local wearTime = 43200 
								local newTimestamp = currentTimestamp - wearTime
								local newItemName = Item .. "-" .. newTimestamp
								
								if vRP.TakeItem(Passport, currentItem, 1, false, Slot) then
									vRP._GiveItem(Passport, newItemName, 1, false)
									itemWasWorn = true
								end
							end
							
							if not itemWasWorn then
								if vRP.TakeItem(Passport,Full,1,false) then
									Brokenpick = 900
								end
							else
								Brokenpick = 900
							end

							if math.random(100) <= 70 then
								lockpickSuccess = true
								TriggerEvent("plateEveryone",Network)
								TriggerClientEvent("inventory:vehicleAlarm",source,Network,Plate)

								local Network = NetworkGetEntityFromNetworkId(Network)
								if GetVehicleDoorLockStatus(Network) == 2 then
									SetVehicleDoorsLocked(Network,1)
								end
								
								TriggerClientEvent("Notify",source,"sucesso","Veículo aberto com sucesso!",5000)
								safeSetCharacterResidueTime(Passport, "Ferrugem")
							else
								TriggerClientEvent("Notify",source,"negado","Falha ao abrir o veículo. Tente novamente.",5000)
							end

							if math.random(100) >= 35 then
								policeCalled = true
								local Ped = GetPlayerPed(source)
								local Coords = GetEntityCoords(Ped)
								local Service = vRP.NumPermission("Police", nil, true)
								for Passports,Sources in pairs(Service) do
									async(function()
										TriggerClientEvent("NotifyPush",Sources,{ code = 31, title = "Roubo de Veículo", x = Coords["x"], y = Coords["y"], z = Coords["z"], vehicle = VehicleName(Model) .. " - " .. Plate,time = "Recebido às " .. os.date("%H:%M"),blipColor = 44 })
									end)
								end
							end
							
						local Coords = vRP.GetEntityCoords(source)
						if Coords and Model and Plate and Passport then
							local VehicleNameStr
							local success, result = pcall(function() return VehicleName(Model) end)
							if success then
								VehicleNameStr = result or tostring(Model)
							else
								VehicleNameStr = tostring(Model)
							end
							
							local CoordsStr
							success, result = pcall(function() 
								return mathLegth(Coords["x"]) .. ", " .. mathLegth(Coords["y"]) .. ", " .. mathLegth(Coords["z"])
							end)
							if success then
								CoordsStr = result
							else
								CoordsStr = tostring(Coords["x"]) .. ", " .. tostring(Coords["y"]) .. ", " .. tostring(Coords["z"])
							end
							
							exports["vrp"]:Embed("lockpick",
								"**Passaporte:** " .. Passport ..
								"\n**Item:** Lockpick" ..
								"\n**Veículo:** " .. VehicleNameStr ..
								"\n**Placa:** " .. Plate ..
								"\n**Localização:** Fora do veículo" ..
								"\n**Sucesso:** " .. (lockpickSuccess and "Sim" or "Não") ..
								"\n**Polícia alertada:** " .. (policeCalled and "Sim" or "Não") ..
								"\n**Coordenadas:** " .. CoordsStr ..
								"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
							0xe67e22)
						end

							if math.random(1000) >= Brokenpick then
								if vRP.TakeItem(Passport,Full,1,false) then
									vRP._GiveItem(Passport,"lockpick-0",1,false)
									TriggerClientEvent("NotifyItens",source,{ "-","lockpick",1,"Lockpick de Alumínio" })
									TriggerClientEvent("Notify",source,"importante","Seu lockpick quebrou!",5000)
								end
							end
						else
							TriggerClientEvent("Notify",source,"negado","Ação cancelada.",3000)
						end
						
						Player(source)["state"]["Buttons"] = false
						vRPC._Destroy(source)
						Active[Passport] = nil
					end

					Player(source)["state"]["Buttons"] = false
					vRPC._Destroy(source)
					Active[Passport] = nil
				end
			end
		end
	end,
	
	["chavemilitar"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not Player(source)["state"]["Handcuff"] then
			local Vehicle,Network,Plate,Model,Class = vRPC.VehicleList(source,4)
			if Vehicle then
				if Model == "stockade" or Class == 15 or Class == 16 or Class == 19 then
					return
				end

				if vRPC.InsideVehicle(source) then
					vRPC._AnimActive(source)
					vGARAGE._startAnimHotwired(source)
					Active[Passport] = os.time() + 100
					Player(source)["state"]["Buttons"] = true
					TriggerClientEvent("inventory:Close",source)

					local Networked = NetworkGetEntityFromNetworkId(Network)
					if GetVehicleDoorLockStatus(Networked) == 2 then
						SetVehicleDoorsLocked(Networked,1)
					end

					Player(source)["state"]["Buttons"] = false
					vGARAGE._stopAnimHotwired(source,Networked)
					vRPC._stopAnim(source,false)
					Active[Passport] = nil
				else
					vRPC._AnimActive(source)
					Active[Passport] = os.time() + 100
					Player(source)["state"]["Buttons"] = true
					TriggerClientEvent("inventory:Close",source)
					vRPC._playAnim(source,false,{ "missfbi_s4mop","clean_mop_back_player" },true)

					local Networked = NetworkGetEntityFromNetworkId(Network)
					if GetVehicleDoorLockStatus(Networked) == 2 then
						SetVehicleDoorsLocked(Networked,1)
					end

					Player(source)["state"]["Buttons"] = false
					vRPC._Destroy(source)
					Active[Passport] = nil
				end
			end
		end
	end,

	["masterpick"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not Player(source)["state"]["Handcuff"] then
			local Vehicle,Network,Plate,Model,Class = vRPC.VehicleList(source,4)
			if Vehicle then
				if Model == "stockade" or Class == 15 or Class == 16 or Class == 19 then
					return
				end

				vRPC._AnimActive(source)
				vGARAGE._startAnimHotwired(source)

				Active[Passport] = os.time() + 100
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("inventory:Close",source)

				TriggerEvent("plateEveryone",Network)
				TriggerClientEvent("inventory:vehicleAlarm",source,Network,Plate)

			local masterpickSuccess = false
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				local Network = NetworkGetEntityFromNetworkId(Network)
				if GetVehicleDoorLockStatus(Network) == 2 then
					SetVehicleDoorsLocked(Network,1)
					masterpickSuccess = true
				end
			end

			local Coords = vRP.GetEntityCoords(source)
			local allValid = Coords and Model and Plate and Passport
			if allValid then
				local VehicleNameStr
				local success, result = pcall(function() return VehicleName(Model) end)
				if success then
					VehicleNameStr = result or tostring(Model)
				else
					VehicleNameStr = tostring(Model)
				end

				local CoordsStr
				success, result = pcall(function()
					return mathLegth(Coords["x"]) .. ", " .. mathLegth(Coords["y"]) .. ", " .. mathLegth(Coords["z"])
				end)
				if success then
					CoordsStr = result
				else
					CoordsStr = tostring(Coords["x"]) .. ", " .. tostring(Coords["y"]) .. ", " .. tostring(Coords["z"])
				end

				exports["vrp"]:Embed("masterpick",
					"**Passaporte:** " .. Passport ..
					"\n**Item:** Masterpick" ..
					"\n**Veículo:** " .. VehicleNameStr ..
					"\n**Placa:** " .. Plate ..
					"\n**Sucesso:** " .. (masterpickSuccess and "Sim" or "Não") ..
					"\n**Coordenadas:** " .. CoordsStr ..
					"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
				0xe67e22)
			end

				CreateScheduler(Passport, 3000, function()
					Player(source)["state"]["Buttons"] = false
					vRPC._Destroy(source)
					Active[Passport] = nil
				end, "item")
			end
		end
	end,

	["blocksignal"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not Player(source)["state"]["Handcuff"] then
			local Vehicle,Network,Plate = vRPC.VehicleList(source,4)
			if Vehicle and vRPC.InsideVehicle(source) then
				if not exports["garages"]:vehSignal(Plate) then
					vRPC._AnimActive(source)
					vGARAGE._startAnimHotwired(source)
					Active[Passport] = os.time() + 100
					Player(source)["state"]["Buttons"] = true
					TriggerClientEvent("inventory:Close",source)

					if exports['taskbar']:Taskbar(source, 2, 30) then
						if vRP.TakeItem(Passport,Full,1,true,Slot) then
							TriggerClientEvent("Notify",source,"sucess","<b>Bloqueador de Sinal</b> instalado.","Sucesso",5000)
							TriggerEvent("signalRemove",Plate)
						end
					end

					Player(source)["state"]["Buttons"] = false
					vGARAGE._stopAnimHotwired(source)
					Active[Passport] = nil
				else
					TriggerClientEvent("Notify",source,"important","<b>Bloqueador de Sinal</b> já instalado.","Atenção",5000)
				end
			end
		end
	end,

	["scanner"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Scanners[Passport] = true
		Player(source)["state"]["Buttons"] = true
		Player(source)["state"]["Scanner"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("inventory:ScannerBlips",source)
		TriggerClientEvent("inventory:updateScanner",source,true)
		vRPC._CreateObjects(source,"mini@golfai","wood_idle_a","w_am_digiscanner",49,18905,0.15,0.1,0.0,-270.0,-180.0,-170.0)
	end,

	["vinho"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC.AnimActive(source)
		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",5000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@beer@male@idle_a","idle_a","prop_wine_rose",49,28422,0.0,0.0,-0.10,0.0,0.0,0.0)
		
		CreateScheduler(Passport, 5000, function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false

			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._AlcoholTimer(Passport,10)
				vRP._UpgradeThirst(Passport,10)
				TriggerClientEvent("inventory:AlcoholEffect",source,30000)
			end
		end, "item")
	end,

	["cerveja"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC.AnimActive(source)
		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",5000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@beer@male@idle_a","idle_a","prop_beer_blr",49,28422,0.0,0.0,-0.10,0.0,0.0,0.0)
		
		CreateScheduler(Passport, 5000, function()
			Active[Passport] = nil
			vRPC.Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false

			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._AlcoholTimer(Passport,10)
				vRP._UpgradeThirst(Passport,10)
				TriggerClientEvent("inventory:AlcoholEffect",source,25000)
			end
		end, "item")
	end,

	["vodka"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC.AnimActive(source)
		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",5000)
		vRPC.CreateObjects(source,"amb@world_human_drinking@beer@male@idle_a","idle_a","p_whiskey_notop",49,28422,0.0,0.0,0.05,0.0,0.0,0.0)

		CreateScheduler(Passport, 5000, function()
			Active[Passport] = nil
			vRPC.Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false

			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._AlcoholTimer(Passport,10)
				vRP.UpgradeThirst(Passport,10)
				TriggerClientEvent("inventory:AlcoholEffect",source,40000)
			end
		end, "item")
	end,

	["champagne"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC.AnimActive(source)
		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",5000)
		vRPC.CreateObjects(source,"amb@world_human_drinking@beer@male@idle_a","idle_a","prop_beer_blr",49,28422,0.0,0.0,-0.10,0.0,0.0,0.0)

		CreateScheduler(Passport, 5000, function()
			Active[Passport] = nil
			vRPC.Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false

			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._AlcoholTimer(Passport,10)
				vRP.UpgradeThirst(Passport,10)
				TriggerClientEvent("inventory:AlcoholEffect",source,30000)
			end
		end, "item")
	end,

	["whisky"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC.AnimActive(source)
		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",5000)
		vRPC.CreateObjects(source,"amb@world_human_drinking@beer@male@idle_a","idle_a","p_whiskey_notop",49,28422,0.0,0.0,0.05,0.0,0.0,0.0)

		CreateScheduler(Passport, 5000, function()
			Active[Passport] = nil
			vRPC.Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false

			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._AlcoholTimer(Passport,10)
				vRP.UpgradeThirst(Passport,10)
				TriggerClientEvent("inventory:AlcoholEffect",source,40000)
			end
		end, "item")
	end,

	["water"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC.AnimActive(source)
		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",5000)
		vRPC.CreateObjects(source,"mp_player_intdrink","loop_bottle","vw_prop_casino_water_bottle_01a",49,60309,0.0,0.0,-0.06,0.0,0.0,130.0)

        CreateScheduler(Passport, 5000, function()
            Active[Passport] = nil
            vRPC.Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP.UpgradeThirst(Passport,10)
            end
        end, "item")
	end,

	["fishingrod"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vCLIENT.Fishing(source) then
			vRPC._AnimActive(source)
			Active[Passport] = os.time() + 100
			Player(source)["state"]["Buttons"] = true
			TriggerClientEvent("inventory:Close",source)

			vRPC._CreateObjects(source,"amb@world_human_stand_fishing@idle_a","idle_c","prop_fishing_rod_01",49,60309)
			
			if exports['taskbar']:Taskbar(source, 1, 30) then
				local List = { "anchovy","catfish","herring","orangeroughy","salmon","sardine","smalltrout","yellowperch" }
				local Random = math.random(#List)
				local Rand = math.random(1000)
				local Selected = List[Random]

				if Rand >= 985 then
					Selected = "treasurebox"
				elseif Rand >= 925 and Rand <= 984 then
					Selected = "smallshark"
				end

				if (vRP.InventoryWeight(Passport) + itemWeight(Selected)) <= vRP.GetWeight(Passport) then
					if vRP.TakeItem(Passport,"worm",1) then
						vRP._GenerateItem(Passport,Selected,1,true)
					else
						TriggerClientEvent("Notify",source,"important","Precisa de <b>1x " .. itemName("worm") .. "</b>.","Atenção",5000)
					end
				else
					TriggerClientEvent("Notify",source,"negado","Mochila cheia.","important",5000)
				end
			end

			Player(source)["state"]["Buttons"] = false
			vRPC._Destroy(source,"one")
			Active[Passport] = nil
		end
	end,

	["campfire"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if source and not exports.admin:checkAndRegisterEventUsage(source, 'campfire') then
			return
		end

		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)

		local Hash = "prop_beach_fire"
		local application,Coords,heading = vRPC.ObjectControlling(source,Hash)
		if application then
			if not vCLIENT.objectExist(source,Coords,Hash) then
				if vRP.TakeItem(Passport,Full,1,true,Slot) then
					local Number = 0

					repeat
						Number = Number + 1
					until not Objects[tostring(Number)]

					Objects[tostring(Number)] = { x = mathLength(Coords["x"]),y = mathLength(Coords["y"]),z = mathLength(Coords["z"]) + 0.10,h = mathLength(heading),object = Hash,item = Full,Distance = 50,mode = "4" }

					TriggerClientEvent("objects:Adicionar",-1,tostring(Number),Objects[tostring(Number)])
				end
			end
		end

		Player(source)["state"]["Buttons"] = false
	end,

	["barrier"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if source and not exports.admin:checkAndRegisterEventUsage(source, 'barrier') then
			return
		end

		if not vCLIENT.CheckInterior(source) then
			Player(source)["state"]["Buttons"] = true
			TriggerClientEvent("inventory:Close",source)

			local Hash = "prop_mp_barrier_02b"
			local Application,Coords,Heading = vRPC.ObjectControlling(source,Hash)
			if Application and not vCLIENT.ObjectExists(source,Coords,Hash) and vRP.TakeItem(Passport,Full,1,true,Slot) then
				local Number = 0

				repeat
					Number = Number + 1
				until not Objects[tostring(Number)]

				Objects[tostring(Number)] = { x = mathLength(Coords["x"]), y = mathLength(Coords["y"]), z = mathLength(Coords["z"]), h = mathLength(Heading), object = Hash, item = Full, Distance = 100, mode = "1" }
				TriggerClientEvent("objects:Adicionar",-1,tostring(Number),Objects[tostring(Number)])
			end

			Player(source)["state"]["Buttons"] = false
		end
	end,

	["spraycar"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		local primaryColor = math.random(0, 160)
		local secondaryColor = math.random(0, 160)

		vRPC._playAnim(source, false, { "mini@repair", "fixing_a_player" }, true)
		TriggerClientEvent("inventory:sprayVehicle", source, Passport, Full, Slot, primaryColor, secondaryColor)
		TriggerClientEvent("inventory:Close", source)
		return true
	end,

	["chair"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if source and not exports.admin:checkAndRegisterEventUsage(source, 'chair') then
			return
		end

		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)

		local Hash = "prop_off_chair_01"
		local application,Coords,heading = vRPC.ObjectControlling(source,Hash)
		if application then
			if not vCLIENT.objectExist(source,Coords,Hash) then
				if vRP.TakeItem(Passport,Full,1,true,Slot) then
					local Number = 0

					repeat
						Number = Number + 1
					until not Objects[tostring(Number)]

					Objects[tostring(Number)] = { x = mathLength(Coords["x"]),y = mathLength(Coords["y"]),z = mathLength(Coords["z"]),h = mathLength(heading),object = Hash,item = Full,Distance = 100,mode = "3" }

					TriggerClientEvent("objects:Adicionar",-1,tostring(Number),Objects[tostring(Number)])
				end
			end
		end

		Player(source)["state"]["Buttons"] = false
	end,

	
	["spike"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRPC.InsideVehicle(source) then
			TriggerClientEvent("Notify", source, "negado", "Saia do veículo para colocar a faixa.", 3000)
			return
		end

		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Colocando faixa", 1500)
		vRPC._playAnim(source, true, { "weapons@projectile@", "throw_l_fb_stand" }, false)

		CreateScheduler(Passport, 1500, function()
			Active[Passport] = nil
			vRPC._stopAnim(source, false)
			Player(source)["state"]["Buttons"] = false
			TriggerClientEvent("spike:deploy", source)
		end, "item")
	end,

    -- ["presente"] = function(source,Passport,Amount,Slot,Full,Item,Split)
	-- 	Player(source)["state"]["Buttons"] = true
	-- 	TriggerClientEvent("inventory:Close",source)

	-- 	local Hash = "prop_worklight_03b"
	-- 	local application,Coords,heading = vRPC.ObjectControlling(source,Hash)
	-- 	if application then
	-- 		if not vCLIENT.objectExist(source,Coords,Hash) then
	-- 			if vRP.TakeItem(Passport,Full,1,true,Slot) then
	-- 				local Number = 0

	-- 				repeat
	-- 					Number = Number + 1
	-- 				until not Objects[tostring(Number)]

	-- 				Objects[tostring(Number)] = { x = mathLength(Coords["x"]),y = mathLength(Coords["y"]),z = mathLength(Coords["z"]),h = mathLength(heading),object = Hash,item = Full,Distance = 100,mode = "5" }

	-- 				TriggerClientEvent("objects:Adicionar",-1,tostring(Number),Objects[tostring(Number)])
	-- 			end
	-- 		end
	-- 	end

	-- 	Player(source)["state"]["Buttons"] = false
	-- end,

	["c4"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
        TriggerClientEvent("q_roubos:start", source)
        safeSetCharacterResidueTime(Passport, "Explosivos")
    end,

	["analyzer"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		Citizen.Wait(100)
		TriggerClientEvent("snt/policeTests/openPoliceAnalyzer",source)
	end,

    
	["correspondencia"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRP.TakeItem(Passport,Full,1,false,Slot) then
			TriggerClientEvent("inventory:Close",source)
			TriggerClientEvent("notepad:createNotepad",source)
		end
	end,

	["caderninho"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		local Identity = vRP.Identity(Passport)
		local name = Identity and ((Identity["name"] or "") .. " " .. (Identity["name2"] or "")) or "Aluno"
		local raw = vRP.UserData(Passport, "kidsbook_notes")
		local notes = (type(raw) == "string" and raw) or ""
		TriggerClientEvent("kidsbook:open", source, { name = name, passport = Passport, notes = notes })
	end,

	["caderno_desenho"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		local Identity = vRP.Identity(Passport)
		local name = Identity and ((Identity["name"] or "") .. " " .. (Identity["name2"] or "")) or "Aluno"

		local rawDrawing = vRP.UserData(Passport, "drawbook_drawing")
		local rawTs      = vRP.UserData(Passport, "drawbook_ts")
		local drawing    = ""

		if type(rawDrawing) == "string" and #rawDrawing > 0 then
			local ts      = type(rawTs) == "number" and rawTs or 0
			local elapsed = os.time() - ts
			if elapsed >= 86400 then
				vRP.setUData(Passport, "drawbook_drawing", json.encode(""))
				vRP.setUData(Passport, "drawbook_ts",      json.encode(0))
			else
				drawing = rawDrawing
			end
		end

		TriggerClientEvent("drawbook:open", source, { name = name, passport = Passport, drawing = drawing })
	end,

	["polaroid"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("book:open",source, "polaroid")
	end,

    ["certificadogrr"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("book:open",source, "certificadogrr")
	end,

	["notepad"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRP.TakeItem(Passport,Full,1,false,Slot) then
			TriggerClientEvent("inventory:Close",source)
			TriggerClientEvent("notepad:createNotepad",source)
		end
	end,


	["remap"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		if vRP.Request(source, "Deseja usar o Remap?") then
			TriggerClientEvent("remap:openSystem",source)
		end
	end,

	["iceskate"] = function(source,Passport,Amount,Slot,Full,Item,Split,metadatas)
		TriggerClientEvent('bodhix-IceSkating:client:start', source, {name = "iceskates"})
	end,

	["boxgrinch"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local success = exports['dn_collections']:GiveCollectionItem(Passport, "grinchsoul", 1)

				if success then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Grinch</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["freddy"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "freddy", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Freddy</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["roxy"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "roxy", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Roxy</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["monty"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "monty", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Monty</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["chica"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "chica", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Chica</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["spitz"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "spitz", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Spitz</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["baby"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "baby", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Baby Dragão Roxo</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["baby2"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "baby2", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Baby Dragão Azul</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["baby3"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "baby3", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Baby Dragão Rosa</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["baby4"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "baby4", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Baby Dragão Verde</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["baby5"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "baby5", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Baby Dragão Laranja</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["baby6"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "baby6", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Baby Dragão Preto</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,	


	["pixie"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "pixie", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pixie Fairy Rosa</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["pixie2"] = function(source, Passport, Amount, Slot, Full, Item, Split)

		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "pixie2", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pixie Fairy Roxo</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["pixie3"] = function(source, Passport, Amount, Slot, Full, Item, Split)

		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "pixie3", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pixie Fairy Roxo Claro</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["pixie4"] = function(source, Passport, Amount, Slot, Full, Item, Split)

		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "pixie4", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pixie Fairy Laranja</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["pixie5"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "pixie5", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pixie Fairy Verde</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["pixie6"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "pixie6", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pixie Fairy Amarelo</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,


	["gatosiames"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "gatosiames", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Gato Siames</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["gatobranco"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "gatobranco", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Gato Branco</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["gatopreto"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "gatopreto", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Gato Preto</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["gatolaranja"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "gatolaranja", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Gato Laranja</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,		

	["gatorajado"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "gatorajado", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Gato Rajado</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["chowchow"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "chowchow", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Chow Chow</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["pugg"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "pug", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pug</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["huskyy"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "husky", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Husky</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

	["sharpei"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "sharpei", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Sharpei</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

    ["labubu_alorny"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "hiotostore_labubu_alorny", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Labubu Alorny</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

    ["labubu_juliana"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "hiotostore_labubu_juliana", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Labubu Juliana</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

    ["urso_espinhoso"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "urso_espinhoso", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Urso Espinhoso</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

    ["coelho_ombro"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "coelho_ombro", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Coelho Ombro</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,

    ["torat_labubu"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		if vRP.TakeItem(Passport, Full, 1, true, Slot) then
			local success = exports['dn_collections']:GiveCollectionItem(Passport, "i_torat_labubu", 1)

			if success then
				TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Torat Labubu</b>, confira seu painel de coleções.', 5000)
			else
				TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
				vRP._GenerateItem(Passport, Full, 1, false)
			end
		end
	end,
	
	["globoazza"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local success = exports['dn_collections']:GiveCollectionItem(Passport, "globoazza", 1)

				if success then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Globo AZZA</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxnatal"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local allItems = {
					{item = "lightsoul", name = "Pisca Pisca"},
					{item = "trenosoul", name = "Trenó"},
					{item = "noelsoul", name = "Noel Dançarino"}
				}
				local failedItems = {}
				local successCount = 0

				for _, itemData in ipairs(allItems) do
					local success = exports['dn_collections']:GiveCollectionItem(Passport, itemData.item, 1)
					if success then
						successCount = successCount + 1
					else
						table.insert(failedItems, itemData.name)
					end
				end

				if successCount == 3 then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 3x itens: <b>Pisca Pisca, Trenó e Noel Dançarino</b>,  confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar alguns itens da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["piscapisca"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		local success = exports['dn_collections']:GiveCollectionItem(Passport, "lightsoul", 1)

		if success then
			vRP.TakeItem(Passport, Full, 1, true, Slot)
			TriggerClientEvent('Notify', source, 'sucesso', 'Você adicionou 1x <b>Pisca Pisca</b> na sua coleção', 5000)
		else
			TriggerClientEvent('Notify', source, 'negado', 'Erro ao adicionar o item na sua coleção.', 5000)
		end
	end,
	["treno"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		local success = exports['dn_collections']:GiveCollectionItem(Passport, "trenosoul", 1)

		if success then
			vRP.TakeItem(Passport, Full, 1, true, Slot)
			TriggerClientEvent('Notify', source, 'sucesso', 'Você adicionou 1x <b>Trenó</b> na sua coleção', 5000)
		else
			TriggerClientEvent('Notify', source, 'negado', 'Erro ao adicionar o item na sua coleção.', 5000)
		end
	end,

	["noel"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		local success = exports['dn_collections']:GiveCollectionItem(Passport, "noelsoul", 1)

		if success then
			vRP.TakeItem(Passport, Full, 1, true, Slot)
			TriggerClientEvent('Notify', source, 'sucesso', 'Você adicionou 1x <b>Noel Dançarino</b> na sua coleção', 5000)
		else
			TriggerClientEvent('Notify', source, 'negado', 'Erro ao adicionar o item na sua coleção.', 5000)
		end
	end,
	
	["tyres"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not vRPC.InsideVehicle(source) then
			if not vCLIENT.CheckWeapon(source,"WEAPON_WRENCH") then
				TriggerClientEvent("Notify",source,"important","Coloque a <b>" .. itemName("WEAPON_WRENCH") .. "</b> em mãos.","Atenção",5000)
				return
			end

			local tyreStatus,Tyre,Network,Plate = vCLIENT.tyreStatus(source)
			if tyreStatus then
				TriggerClientEvent("inventory:Close",source)
				vRPC._playAnim(source,false,{ "amb@medic@standing@kneel@idle_a","idle_a" },true)
				vRPC._CreateObjects(source,"anim@heists@box_carry@","idle","imp_prop_impexp_tyre_01a",49,28422,-0.02,-0.1,0.2,10.0,0.0,0.0)

				Active[Passport] = os.time() + 7
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("Progress",source,"Colocando",7000)

				CreateScheduler(Passport, 7000, function()
                    Active[Passport] = nil
                    Player(source)["state"]["Buttons"] = false

                    if vRP.TakeItem(Passport,Full,1,true,Slot) then
                        local Players = vRPC.Players(source)
                        for _,v in pairs(Players) do
                            async(function()
                                TriggerClientEvent("inventory:repairTyre",v,Network,Tyre,Plate)
                            end)
                        end
						vRPC._stopAnim(source)
						
						vRPC._Destroy(source)
                    end
                end, "item")

			end
		end
	end,

	["premiumplate"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)

		local vehModel = vRPC.VehicleName(source)
		local vehicle = vRP.Query("vehicles/selectVehicles",{ Passport = Passport,vehicle = vehModel })
		if vehicle[1] then
			local Keyboard = vKEYBOARD.keySingle(source,"Placa: (8 Caracteres)")
			if Keyboard then
				local namePlate = string.sub(Keyboard[1],1,8)
				local plateCheck = sanitizeString(namePlate,"abcdefghijklmnopqrstuvwxyz0123456789",true)

				if string.len(plateCheck) ~= 8 then
					TriggerClientEvent("Notify",source,"negado","O nome de definição para a placa inválida.",5000)
					return
				else
					if vRP.PassportPlate(namePlate) then
						TriggerClientEvent("Notify",source,"important","A placa escolhida já possui em outro veículo.",5000)
						return
					else
						if vRP.TakeItem(Passport,Full,1,true,Slot) then
							TriggerClientEvent("Notify",source,"sucess","Placa atualizada.",5000)
							exports["oxmysql"]:query("UPDATE entitydata SET dkey = ? WHERE dkey = ?", { Passport..":"..vehModel..":"..vehicle[1]["plate"], Passport..":"..vehModel..":"..string.upper(namePlate) })
							vRP._Query("vehicles/plateVehiclesUpdate",{ Passport = Passport, vehicle = vehModel, plate = string.upper(namePlate) })
						end
					end
				end
			end
		else
			TriggerClientEvent("Notify",source,"negado","Modelo de veículo não encontrado.",5000)
		end
	end,
	
	["radio"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)
		TriggerEvent('openRadio',source)
		vRPC._AnimActive(source)
	end,

	["divingsuit"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("hud:Scuba",source)
	end,

	["handcuff"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not vRPC.InsideVehicle(source) then
			local ClosestPed = vRPC.ClosestPed(source,2)
			if ClosestPed then
				if Player(source)["state"]["Carry"] then
					TriggerClientEvent("Notify",source,"negado","Você não pode usar a algema agora.",5000)
					return
				end
				local OtherPassport = vRP.Passport(ClosestPed)
				Player(source)["state"]["Cancel"] = true
				Player(source)["state"]["Buttons"] = true

				if Player(ClosestPed)["state"]["Handcuff"] then
					Player(ClosestPed)["state"]["Handcuff"] = false
					Player(ClosestPed)["state"]["Commands"] = false

					vRPC._playAnim(source,true,{ "mp_arresting","a_uncuff" },true)

					SetTimeout(3500,function()
						TriggerClientEvent("sounds:Private",source,"uncuff",0.5)
						TriggerClientEvent("sounds:Private",ClosestPed,"uncuff",0.5)

						vRPC._Destroy(ClosestPed)
						vRPC._Destroy(source)

						if OtherPassport then
							vRP.Query("playerdata/SetData", { Passport = OtherPassport, dkey = "HandcuffState", dvalue = json.encode(false) })
							if vRP.HasService(Passport,"Police") then
								SendPoliceHandcuffWebhook(Passport, OtherPassport, "uncuff")
							end
						end

						Player(source)["state"]["Cancel"] = false
						Player(source)["state"]["Buttons"] = false
					end)
				else
					if vRP.GetHealth(ClosestPed) <= 100 then
						Player(source)["state"]["Cancel"] = false
						Player(source)["state"]["Buttons"] = false
						return
					end

					Player(ClosestPed)["state"]["Cancel"] = true
					Player(ClosestPed)["state"]["Buttons"] = true

					TriggerEvent("inventory:ServerCarry",source,Passport,ClosestPed,true)
					vRPC._playAnim(source,false,{ "mp_arrest_paired","cop_p2_back_left" },false)
					vRPC._playAnim(ClosestPed,false,{ "mp_arrest_paired","crook_p2_back_left" },false)

					SetTimeout(3500,function()
						TriggerEvent("inventory:ServerCarry",source,Passport)
						TriggerClientEvent("sounds:Private",source,"cuff",0.5)
						TriggerClientEvent("sounds:Private",ClosestPed,"cuff",0.5)

						vRPC._Destroy(ClosestPed)
						vRPC._Destroy(source)

						Player(ClosestPed)["state"]["Handcuff"] = true
						Player(ClosestPed)["state"]["Commands"] = true
						TriggerClientEvent("inventory:Close",ClosestPed)
						TriggerClientEvent("radio:outServers",ClosestPed)

						if OtherPassport then
							vRP.Query("playerdata/SetData", { Passport = OtherPassport, dkey = "HandcuffState", dvalue = json.encode(true) })
							if vRP.HasService(Passport,"Police") then
								SendPoliceHandcuffWebhook(Passport, OtherPassport, "cuff")
							end
						end

						Player(ClosestPed)["state"]["Cancel"] = false
						Player(ClosestPed)["state"]["Buttons"] = false
						Player(source)["state"]["Cancel"] = false
						Player(source)["state"]["Buttons"] = false
					end)
				end
			end
		end
	end,

	["hood"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		local OtherSource = vRPC.ClosestPed(source,2)
		if OtherSource and Player(OtherSource)["state"]["Handcuff"] then
			TriggerClientEvent("hud:toggleHod",OtherSource)
			TriggerClientEvent("inventory:Close",OtherSource)
		end
	end,

	["tapaolhos"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		local OtherSource = vRPC.ClosestPed(source,2)
		if not OtherSource then
			return
		end
		local OtherPassport = vRP.Passport(OtherSource)
		if not OtherPassport or not vRP.HasGroup(OtherPassport, "Kids") then
			TriggerClientEvent("Notify", source, "negado", "Só pode ser usado em crianças", 5000)
			return
		end
		TriggerClientEvent("hud:toggleHod",OtherSource)
		TriggerClientEvent("inventory:Close",OtherSource)
	end,

	["adrenaline"] = function(source,Passport,Amount,Slot)
		TriggerClientEvent("paramedic:UseAdrenaline", source)
	end,

	["desfibrilador"] = function(source,Passport,Amount,Slot)
		TriggerClientEvent("paramedic:UseDefib", source)
	end,



	["rope"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not vRPC.InsideVehicle(source) then
			local OtherSource = vRPC.ClosestPed(source,2)
			local OtherPassport = vRP.Passport(OtherSource)

			if not Carry[Passport] then
				if OtherSource and not Carry[OtherPassport] and (vRP.GetHealth(OtherSource) <= 101 or Player(OtherSource)["state"]["Sedated"]) or Player(OtherSource)["state"]["Handcuff"] then
					Carry[Passport] = OtherSource

					Player(source)["state"]["Carry"] = true
					Player(OtherSource)["state"]["Rope"] = true
					TriggerClientEvent("inventory:Carry",OtherSource,source,"Attach")

					vRPC._playAnim(source,true,{"missfinale_c2mcs_1","fin_c2_mcs_1_camman"},true)
					vRPC._playAnim(OtherSource,false,{"nm","firemans_carry"},true)
				end
			else
				TriggerClientEvent("inventory:Carry",Carry[Passport],source,"Detach")
				Player(Carry[Passport])["state"]["Rope"] = false

				vRPC._Destroy(source)
				vRPC._Destroy(Carry[Passport])
				Player(source)["state"]["Carry"] = false
				Carry[Passport] = nil
			end
		end
	end,

	["ropepolicial"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not vRPC.InsideVehicle(source) then
			local OtherSource = vRPC.ClosestPed(source,2)
			local OtherPassport = vRP.Passport(OtherSource)

			if not Carry[Passport] then
				if OtherSource and not Carry[OtherPassport] and (vRP.GetHealth(OtherSource) <= 101 or Player(OtherSource)["state"]["Sedated"]) or Player(OtherSource)["state"]["Handcuff"] then
					Carry[Passport] = OtherSource

					Player(source)["state"]["Carry"] = true
					Player(OtherSource)["state"]["Rope"] = true
					TriggerClientEvent("inventory:Carry",OtherSource,source,"Attach")

					vRPC._playAnim(source,true,{"missfinale_c2mcs_1","fin_c2_mcs_1_camman"},true)
					vRPC._playAnim(OtherSource,false,{"nm","firemans_carry"},true)
				end
			else
				TriggerClientEvent("inventory:Carry",Carry[Passport],source,"Detach")
				Player(Carry[Passport])["state"]["Rope"] = false

				vRPC._Destroy(source)
				vRPC._Destroy(Carry[Passport])
				Player(source)["state"]["Carry"] = false
				Carry[Passport] = nil
			end
		end
	end,

	["instaverify"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not vRP.HasGroup(Passport,"Verificado") then
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._SetPermission(Passport,"Verificado",1)
				TriggerClientEvent("inventory:Update",source,"Backpack")
				TriggerClientEvent("Notify",source,"sucess","<b>Verificado</b> ativado.",5000)
			end
		else
			TriggerClientEvent("Notify",source,"negado","Você já é verificado.",5000)
		end
	end,

	["jammer"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		local ClosestPed = vRPC.ClosestPed(source,2)
		if ClosestPed and Player(ClosestPed)["state"]["Handcuff"] then
			local OtherPassport = vRP.Passport(ClosestPed)
			if OtherPassport then
				if vRP.HasService(OtherPassport,"Police") then
					TriggerEvent("Wanted",source,Passport,600)

					if vRP.TakeItem(Passport,Full,1,true,Slot) then
						Active[Passport] = os.time() + 5
						Player(source)["state"]["Buttons"] = true
						TriggerClientEvent("inventory:Close",source)
						TriggerClientEvent("Progress",source,"Ativando",5000)
						vRPC._CreateObjects(source,"amb@code_human_in_bus_passenger_idles@female@tablet@base","base","prop_cs_tablet",49,28422)
						CreateScheduler(Passport, 5000, function()
                            Active[Passport] = nil
                            vRPC._Destroy(source)
                            Player(source)["state"]["Buttons"] = false
                            vRP.ServiceLeave(ClosestPed,OtherPassport,"Police",true)
                            TriggerClientEvent("Notify",source,"sucess","Todas as comunicações foram retiradas.",5000)
                        end, "item")
					end
				end

				if vRP.HasService(OtherPassport,"Paramedic01") or vRP.HasService(OtherPassport,"Paramedic02") then
					TriggerEvent("Wanted",source,Passport,600)

					if vRP.TakeItem(Passport,Full,1,true,Slot) then
						Active[Passport] = os.time() + 5
						Player(source)["state"]["Buttons"] = true
						TriggerClientEvent("inventory:Close",source)
						TriggerClientEvent("Progress",source,"Ativando",5000)
						vRPC._CreateObjects(source,"amb@code_human_in_bus_passenger_idles@female@tablet@base","base","prop_cs_tablet",49,28422)
						CreateScheduler(Passport, 5000, function()
                            Active[Passport] = nil
                            vRPC._Destroy(source)
                            Player(source)["state"]["Buttons"] = false
                            vRP.ServiceLeave(ClosestPed,OtherPassport,"Paramedic01",true)
                            vRP.ServiceLeave(ClosestPed,OtherPassport,"Paramedic02",true)
                            TriggerClientEvent("Notify",source,"sucess","Todas as comunicações foram retiradas.","Sucesso",5000)
                        end, "item")
					end
				end
			end
		end
	end,

	["tabletcorrida"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerEvent("races:invalidateTabletCache")
		TriggerClientEvent("races:openTablet",source)
		TriggerClientEvent("inventory:Close",source)
	end,

	["pagerpolice"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		local ClosestPed = vRPC.ClosestPed(source,2)
		if ClosestPed and (vRP.HasGroup(Passport,"Police", 9) or vRP.HasGroup(Passport,"Altocomando")) then
			local OtherPassport = vRP.Passport(ClosestPed)
			if OtherPassport then
				if vRP.HasGroup(OtherPassport,"Police") then
					-- if vRP.TakeItem(Passport,Full,1,true,Slot) then
						Active[Passport] = os.time() + 5
						Player(source)["state"]["Buttons"] = true
						TriggerClientEvent("inventory:Close",source)
						TriggerClientEvent("Progress",source,"Ativando",5000)
						vRPC._CreateObjects(source,"amb@code_human_in_bus_passenger_idles@female@tablet@base","base","prop_cs_tablet",49,28422)
						repeat
							if Active[Passport] and os.time() >= parseInt(Active[Passport]) then
								Active[Passport] = nil
								vRPC._Destroy(source)
								Player(source)["state"]["Buttons"] = false

								local PoliceSecondaryGroups = { "Altocomando", "UICR", "GOT", "COE", "GRR", "ROCAM", "GRA", "APH", "DIP" }

								if vRP.HasService(OtherPassport,"Police") then
									vRP.ServiceLeave(ClosestPed,OtherPassport,"Police",true)
									TriggerEvent("servicex:service:toggle", OtherPassport, "Police", false)
									TriggerClientEvent("chat:setServiceState", ClosestPed, "Police", false)
									for _, group in ipairs(PoliceSecondaryGroups) do
										if vRP.HasGroup(OtherPassport, group) and vRP.HasService(OtherPassport, group) then
											vRP._ServiceToggle(ClosestPed, OtherPassport, group, true)
											TriggerClientEvent("chat:setServiceState", ClosestPed, group, false)
										end
									end
									TriggerClientEvent("Notify",source,"success","Você retirou esse oficial de serviço.",5000)
									TriggerClientEvent("Notify",ClosestPed,"success","Você foi retirado do serviço.",5000)
								else
									vRP.ServiceEnter(ClosestPed,OtherPassport,"Police",true)
									TriggerEvent("servicex:service:toggle", OtherPassport, "Police", true)
									TriggerClientEvent("chat:setServiceState", ClosestPed, "Police", true)
									for _, group in ipairs(PoliceSecondaryGroups) do
										if vRP.HasGroup(OtherPassport, group) and not vRP.HasService(OtherPassport, group) then
											vRP._ServiceToggle(ClosestPed, OtherPassport, group, true)
											TriggerClientEvent("chat:setServiceState", ClosestPed, group, true)
										end
									end
									TriggerClientEvent("Notify",source,"success","Você colocou esse oficial em serviço.",5000)
									TriggerClientEvent("Notify",ClosestPed,"success","Você foi colocado em serviço.",5000)
								end
							end
							Wait(100)
						until not Active[Passport]
					-- end
				end
			end
		else
			TriggerClientEvent("Notify",source,"negado","Você não pode utilizar ou está fora de serviço do alto escalão.",5000)
		end
	end,

	["leitorbiometrico"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		local nplayer = vRPC.ClosestPed(source,2)
		if nplayer then
			local nuser_id = vRP.Passport(nplayer)
			if nuser_id then
				TriggerClientEvent("inventory:Close",source)
				vRPC._AnimActive(source)
				Active[Passport] = os.time() + 5
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("Progress",source,"Lendo biometria",5000)
				vRPC._playAnim(source,false,{ "amb@world_human_stand_mobile@male@text@base","base" },true)
				
				Wait(5000)
				
			Active[Passport] = nil
			vRPC._stopAnim(source,false)
			Player(source)["state"]["Buttons"] = false
			
			local Identity = vRP.Identity(nuser_id)
			if Identity then
				local UserIdentity = vRP.Identity(Passport)
				TriggerClientEvent("Notify",source,"important","<b>Leitor Biométrico</b><br>Nome: "..Identity.name.." "..Identity.name2.."<br>Telefone: "..Identity.phone.."<br>Passaporte: "..nuser_id,10000)
				-- TriggerClientEvent("Notify",nplayer,"importante","<b>Leitor Biométrico</b><br>Suas informações biométricas foram coletadas por <b>"..UserIdentity.name.." "..UserIdentity.name2.."</b>.",8000)
			else
				TriggerClientEvent("Notify",source,"negado","Não foi possível ler a biometria do cidadão.",5000)
			end
			else
				TriggerClientEvent("Notify",source,"negado","Nenhum cidadão próximo encontrado.",5000)
			end
		else
			TriggerClientEvent("Notify",source,"negado","Nenhum cidadão próximo encontrado.",5000)
		end
	end,

	["resetchar"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRP.Request(source, "Deseja resetar seu personagem?") then
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				cNATION._startCreator(source)
			end
		end
	end,

	-- ["resetcharhp"] = function(source, Passport, Amount, Slot, Full, Item, Split)
	-- 	TriggerClientEvent("inventory:Close",source)
	-- 	if vRP.Request(source, "Deseja resetar seu personagem?") then
	-- 		if vRP.TakeItem(Passport,Full,1,true,Slot) then
	-- 			pNATION.startCreatorLockName(source)
	-- 		end
	-- 	end
	-- 	-- if not vRP.HasGroup(Passport, "Cirurgia") and not vRP.HasGroup(Passport, "Paramedic01", 1) and not vRP.HasGroup(Passport, "Paramedic02", 1) then
	-- 	-- 	TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para usar este item.", 5000)
	-- 	-- 	return
	-- 	-- end
		
	-- 	-- local Ped = GetPlayerPed(source)
	-- 	-- local Coords = GetEntityCoords(Ped)
	-- 	-- local nearbyPlayer = vRPC.ClosestPed(source, 2.0)
		
	-- 	-- if nearbyPlayer then
	-- 	-- 	local targetPassport = vRP.Passport(nearbyPlayer)
			
	-- 	-- 	if targetPassport then
	-- 	-- 		local targetIdentity = vRP.Identity(targetPassport)
	-- 	-- 		local userIdentity = vRP.Identity(Passport)
				
	-- 	-- 		if vRP.Request(source, "Deseja resetar o personagem de <b>" .. targetIdentity["name"] .. " " .. targetIdentity["name2"] .. "</b>?") then

	-- 	-- 			if vRP.Request(nearbyPlayer, "<b>" .. userIdentity["name"] .. " " .. userIdentity["name2"] .. "</b> deseja resetar seu personagem. Aceitar?") then

	-- 	-- 				if vRP.TakeItem(Passport, Full, 1, true, Slot) then
	-- 	-- 					TriggerClientEvent("Notify", source, "sucesso", "Personagem de <b>" .. targetIdentity["name"] .. " " .. targetIdentity["name2"] .. "</b> foi resetado.", 5000)
	-- 	-- 					TriggerClientEvent("Notify", nearbyPlayer, "importante", "Seu personagem foi resetado por <b>" .. userIdentity["name"] .. " " .. userIdentity["name2"] .. "</b>.", 5000)

	-- 	-- 					local coords = GetEntityCoords(GetPlayerPed(source))
	-- 	-- 					local webhook = ""
							
	-- 	-- 					if coords and webhook ~= "" then
	-- 	-- 						local coordsString = string.format("%.2f,%.2f,%.2f", coords.x, coords.y, coords.z)
	-- 	-- 						SendWebhookMessage(webhook, "```prolog\n[QUEM USOU]: " .. Passport .. " (" .. userIdentity["name"] .. " " .. userIdentity["name2"] .. ")\n[EM QUEM USOU]: " .. targetPassport .. " (" .. targetIdentity["name"] .. " " .. targetIdentity["name2"] .. ")\n[ITEM]: " .. Full .. "\n[COORDENADAS]: " .. coordsString .. " " .. os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S") .. " \r```")
	-- 	-- 					end

	-- 	-- 					cNATION._startCreator(nearbyPlayer)
	-- 	-- 				end
	-- 	-- 			else
	-- 	-- 				TriggerClientEvent("Notify", source, "negado", "A pessoa recusou o reset do personagem.", 5000)
	-- 	-- 			end
	-- 	-- 		end
	-- 	-- 	end
	-- 	-- else
	-- 	-- 	TriggerClientEvent("Notify", source, "aviso", "Nenhuma pessoa próxima encontrada.", 5000)
	-- 	-- end
	-- end,
	["resetcharhp1"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close",source)

		if not vRP.HasPermission(Passport,"Paramedic01") then
			TriggerClientEvent("Notify",source,"negado","Você não tem permissão para usar este item.",5000)
			return
		end

		local Keyboard = vKEYBOARD.keySingle(source,"Passaporte:")
		if not Keyboard or not Keyboard[1] or Keyboard[1] == "" then
			return
		end

		local TargetPassport = parseInt(Keyboard[1])
		if TargetPassport <= 0 then
			TriggerClientEvent("Notify",source,"negado","Passaporte inválido.",5000)
			return
		end

		if TargetPassport == Passport then
			TriggerClientEvent("Notify",source,"negado","Você não pode solicitar cirurgia para si mesmo.",5000)
			return
		end

		local TargetSource = vRP.Source(TargetPassport)
		if not TargetSource then
			TriggerClientEvent("Notify",source,"negado","A pessoa informada não está online.",5000)
			return
		end

		local TargetIdentity = vRP.Identity(TargetPassport)
		if not TargetIdentity then
			TriggerClientEvent("Notify",source,"negado","Passaporte não encontrado.",5000)
			return
		end

		local Identity = vRP.Identity(Passport)
		local TargetName = (TargetIdentity["name"] or "").." "..(TargetIdentity["name2"] or "")
		local DoctorName = Identity and ((Identity["name"] or "").." "..(Identity["name2"] or "")) or "Médico"

		if not vRP.Request(source,"Deseja enviar para cirurgia a pessoa <b>"..TargetName.." ("..TargetPassport..")</b>?") then
			return
		end

		TriggerClientEvent("Notify",source,"sucess","Solicitação de Cirurgia enviada.",5000)

		if not vRP.Request(TargetSource,"O médico <b>"..DoctorName.." ("..Passport..")</b> fez uma solicitação de cirurgia em você, deseja aceitar?") then
			TriggerClientEvent("Notify",source,"negado","A pessoa recusou a solicitação de cirurgia.",5000)
			return
		end

		if vRP.TakeItem(Passport,Full,1,true,Slot) then
			local Coords = GetEntityCoords(GetPlayerPed(source))
			local CoordText = string.format("%.2f, %.2f, %.2f",Coords.x,Coords.y,Coords.z)

			TriggerClientEvent("Notify",source,"sucess","Solicitação de cirurgia aceita por <b>"..TargetName.."</b>.",5000)
			TriggerClientEvent("Notify",TargetSource,"important","Solicitação de cirurgia aceita. Você será encaminhado para a cirurgia.",5000)
			TriggerClientEvent("inventory:Update",source,"Backpack")

			exports["vrp"]:Embed("Cirurgia",
				"**Médico:** "..Passport.." - "..DoctorName..
				"\n**Paciente:** "..TargetPassport.." - "..TargetName..
				"\n**Item:** "..Full..
				"\n**Coordenadas:** "..CoordText..
				os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S"),
			0xa3c846)

			pNATION.startCreatorLockName(TargetSource)
		end
	end,

	["sacopreto"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		local nearbyPlayer = vRPC.ClosestPed(source, 2.0)
		
		if nearbyPlayer then
			local targetPassport = vRP.Passport(nearbyPlayer)
			
			if targetPassport then
				local targetHealth = vRP.GetHealth(nearbyPlayer)
				
				if targetHealth <= 101 then
					local targetIdentity = vRP.Identity(targetPassport)
					local userIdentity = vRP.Identity(Passport)
					
					if vRP.TakeItem(Passport, Full, 1, true, Slot) then
						TriggerClientEvent("Notify", source, "sucesso", "Você usou o <b>Saco Preto</b> em <b>" .. targetIdentity["name"] .. " " .. targetIdentity["name2"] .. "</b>.", 5000)
						TriggerClientEvent("Notify", nearbyPlayer, "importante", "<b>" .. userIdentity["name"] .. " " .. userIdentity["name2"] .. "</b> usou um <b>Saco Preto</b> em você.", 5000)


						TriggerClientEvent("RespawnItem", nearbyPlayer)
					end
				else
					TriggerClientEvent("Notify", source, "negado", "A pessoa precisa estar morta para usar o Saco Preto.", 5000)
				end
			end
		else
			TriggerClientEvent("Notify", source, "aviso", "Nenhuma pessoa próxima encontrada.", 5000)
		end
	end,

	["rblocklist"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		local Consult = exports["oxmysql"]:query_async("SELECT * FROM blocklist WHERE passport = ?", { Passport })
		
		if Consult[1] and parseInt(Consult[1]["Time"]) > os.time() then
			if vRP.Request(source, "Você tem certeza que deseja remover sua blocklist?") then
				if vRP.TakeItem(Passport,Full,1,true,Slot) then
					exports["oxmysql"]:query_async("DELETE FROM blocklist WHERE passport = ?", { Passport })
					TriggerClientEvent("inventory:Update",source,"Backpack")
					TriggerClientEvent("Notify",source,"verde","Blocklist removida com sucesso do passaporte: "..Passport,5000)
				end
			end
		else
			TriggerClientEvent("Notify",source,"amarelo","Você não está em blocklist.",5000)
		end
	end,
	
	["testedegravidez"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		local ped = GetPlayerPed(source)
		local model = GetEntityModel(ped)

		if model == GetHashKey("mp_m_freemode_01") then
			TriggerClientEvent("Notify", source, "negado", "Apenas mulheres podem usar o teste de gravidez.", 5000)
			return
		end

		Active[Passport] = os.time() + 10
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Realizando teste de gravidez", 3000)
		
		vRPC._CreateObjects(source, "anim@heists@humane_labs@finale@keycards", "ped_a_enter_loop", "LV_testedegravidez", 49, 60309, -0.0020, -0.0030, 0.0320, 82.2434, -106.9746, 1.3733)
		Wait(3000)
		Active[Passport] = nil
		vRPC._Destroy(source,"one")
		vRPC._stopAnim(source, false)
		Player(source)["state"]["Buttons"] = false

		if vRP.TakeItem(Passport,Full,1,true,Slot) then
		local isPregnant = math.random(100) <= 20

			if isPregnant then
				TriggerClientEvent("Notify", source, "verde", "O teste deu <b>POSITIVO</b>.", 5000)
			else
				TriggerClientEvent("Notify", source, "vermelho", "O teste deu <b>NEGATIVO</b>.", 5000)
			end
		end
	end,

	["betahcg"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		local Identity = vRP.Identity(Passport)
		if not Identity then
			return
		end
		local name = (Identity.name or "") .. " " .. (Identity.name2 or "")
		if name == " " then name = "—" end
		local ageVal = Identity.age or Identity["age"]
		local age = (ageVal ~= nil and tostring(ageVal) ~= "") and (tostring(ageVal) .. " Anos") or "—"
			TriggerClientEvent("betahcg:open", source, { name = name, age = age, document = Passport, result = "Positivo" })
			TriggerClientEvent("inventory:Update", source, "Backpack")
	end,

	["pardeprata"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRP.TakeItem(Passport,Full,1,true,Slot) then
			TriggerEvent("relationship:Affair",source)
			TriggerClientEvent("inventory:Update",source,"Backpack")
		end
	end,

	["aneldenoivado"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRP.TakeItem(Passport,Full,1,true,Slot) then
			TriggerEvent("relationship:Engagement",source)
			TriggerClientEvent("inventory:Update",source,"Backpack")
		end
	end,
	
	["pardeouro"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRP.TakeItem(Passport,Full,1,true,Slot) then
			TriggerEvent("relationship:Married",source)
			TriggerClientEvent("inventory:Update",source,"Backpack")
		end
	end,

	["boxuwu"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				local notifyMessage = "" 

				if lucky > 98 then
					wonItem = "LV_kuromi"
					notifyMessage = 'Você ganhou 1x <b>Kuromi</b>'
				elseif lucky > 90 and lucky <= 98 then
					wonItem = "LV_mymelody"
					notifyMessage = 'Você ganhou 1x <b>My Melody</b>'
				elseif lucky > 70 and lucky <= 90 then
					wonItem = "LV_cinnaxmelody"
					notifyMessage = 'Você ganhou 1x <b>Cinna Melody</b>'
				elseif lucky > 40 and lucky <= 70 then
					wonItem = "LV_pompompurin"
					notifyMessage = 'Você ganhou 1x <b>Pompompurin</b>'
				else
					wonItem = "LV_pochaacco"
					notifyMessage = 'Você ganhou 1x <b>Pochacco</b>'
				end

				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)

					if success then
						TriggerClientEvent('Notify', source, 'sucesso', notifyMessage, 5000)
					else
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxrepo"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				local notifyMessage = "" 

				if lucky > 98 then
					wonItem = "repopreto"
					notifyMessage = 'Você ganhou 1x <b>Repo Preto</b>'
				elseif lucky > 90 and lucky <= 98 then
					wonItem = "repobranco"
					notifyMessage = 'Você ganhou 1x <b>Repo Branco</b>'
				elseif lucky > 70 and lucky <= 90 then
					wonItem = "reporosa"
					notifyMessage = 'Você ganhou 1x <b>Repo Rosa</b>'
				elseif lucky > 40 and lucky <= 70 then
					wonItem = "reporoxo"
					notifyMessage = 'Você ganhou 1x <b>Repo Roxo</b>'
				else
					wonItem = "repoverde"
					notifyMessage = 'Você ganhou 1x <b>Repo Verde</b>'
				end

				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)

					if success then
						TriggerClientEvent('Notify', source, 'sucesso', notifyMessage, 5000)
					else
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	
	["boxcapivara"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1

				if lucky > 98 then
					wonItem = "Soul_capivara_verde"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Capivara Verde</b>')
				elseif lucky > 85 and lucky <= 98 then
					wonItem = "Soul_capivara_natal"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Capivara Natal</b>')
				elseif lucky > 60 and lucky <= 85 then
					wonItem = "Soul_capivara_coelho"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Capivara Coelho</b>')
				elseif lucky > 30 and lucky <= 60 then
					wonItem = "Soul_capivara_marrom"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Capivara Marrom</b>')
				else
					wonItem = "Soul_capivara_r6"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Capivara R6</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,
	
	["boxlabubu"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1

				if lucky > 98 then
					wonItem = "labubu_marrom_joao"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Labubu Marrom</b>')
				elseif lucky > 60 then
					wonItem = "labubu_laranja_joao"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Labubu Laranja</b>')
				elseif lucky > 40 then
					wonItem = "labubu_azul_joao"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Labubu Azul</b>')
				elseif lucky > 20 then
					wonItem = "labubu_preto_joao"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Labubu Preto</b>')
				else
					wonItem = "labubu_rosa_joao"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Labubu Rosa</b>')
				end

				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

    ["boxcdz"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1

				if lucky > 98 then
					wonItem = "seiya"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pegasus Seiya</b>')
				elseif lucky > 80 then
					wonItem = "shiryu"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Shiryu</b>')
				elseif lucky > 60 then
					wonItem = "hyoga"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Hyoga</b>')
				elseif lucky > 40 then
					wonItem = "shun"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Shun</b>')
				elseif lucky > 20 then
					wonItem = "ikki"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Ikki</b>')
				else
					wonItem = "atena"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Atena</b>')
				end

				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,
    
    ["boxchaves"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1

				if lucky > 98 then
					wonItem = "chaves"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Chaves</b>')
				elseif lucky > 80 then
					wonItem = "girafales"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Girafales</b>')
				elseif lucky > 60 then
					wonItem = "chiquinha"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Chiquinha</b>')
				elseif lucky > 40 then
					wonItem = "donaflorinda"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Dona Florinda</b>')
				elseif lucky > 20 then
					wonItem = "seumadruga"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Seu Madruga</b>')
				else
					wonItem = "kiko"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Kiko</b>')
				end

				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,
	
	["boxstitch"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1

				if lucky > 98 then
					wonItem = "stitch1"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Stitch Noel</b>')
				elseif lucky > 85 and lucky <= 98 then
					wonItem = "stitch2"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Stitch Pisca Pisca</b>')
				elseif lucky > 60 and lucky <= 85 then
					wonItem = "stitch3"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Stitch Hiena</b>')
				elseif lucky > 30 and lucky <= 60 then
					wonItem = "olaf"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Olaf</b>')
				else
					wonItem = "grinch"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Grinch</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxshrek"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1

				if lucky > 98 then
					wonItem = "biscoito"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Biscoito</b>')
				elseif lucky > 95 and lucky <= 98 then
					wonItem = "shrek"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Shrek</b>')
				elseif lucky > 90 and lucky <= 95 then
					wonItem = "fiona"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Fiona</b>')
				elseif lucky > 45 and lucky <= 90 then
					wonItem = "gatodebotas"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Gato de Botas</b>')
				else
					wonItem = "burro"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Burro</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,
	
	["boxbrainrots"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

        CreateScheduler(Passport, 3000, function()
            Active[Passport] = nil
            Player(source)["state"]["Buttons"] = false
            vRPC._stopAnim(source, false)

            if vRP.TakeItem(Passport, Full, 1, true, Slot) then
                local lucky = math.random(100)
                local wonItem = nil
                local wonQty = 1
                
                if lucky > 98 then
                    wonItem = "tungtungsahur"
                    TriggerClientEvent('Notify', source, 'sucesso',	'Você ganhou 1x <b>Tung tung Sahur<br>')
                elseif lucky > 75 and lucky <= 95 then
                    wonItem = "ballerinacappuccina"
                    TriggerClientEvent('Notify', source, 'sucesso',	'Você ganhou 1x <b>Ballerina Cappuccina<br>')
                elseif lucky > 50 and lucky <= 75 then
                    wonItem = "bombardirocrocodilo"
                    TriggerClientEvent('Notify', source, 'sucesso',	'Você ganhou 1x <b>Bombardiro Crocodilo<br>')
                elseif lucky > 25 and lucky <= 50 then
                    wonItem = "tralalerotralala"
                    TriggerClientEvent('Notify', source, 'sucesso',	'Você ganhou 1x <b>Tralalero Tralala<br>')
                elseif lucky > 0 and lucky <= 25 then
                    wonItem = "cappuccinoassassino"
                    TriggerClientEvent('Notify', source, 'sucesso',	'Você ganhou 1x <b>Cappuccino Assassino<br>')
                end
                if wonItem then
                    local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

                    if not success then
                        TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
                        vRP._GenerateItem(Passport, Full, 1, false)
                    end
                else
                    TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
                    vRP._GenerateItem(Passport, Full, 1, false)
                end
            end
        end, "item")
	end,

	["boxpatos"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(1,100)
				local wonItem
				local wonQty = 1

				if lucky > 98 then
					wonItem = "Soul_pato_rena"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pato Rena</b>')
				elseif lucky > 85 then
					wonItem = "Soul_patinho"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pato</b>')
				elseif lucky > 60 then
					wonItem = "Soul_patinho_sino"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pato Sino</b>')
				elseif lucky > 30 then
					wonItem = "Soul_pato_gelo"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pato Gelo</b>')
				else
					wonItem = "Soul_pato_pisca"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pato Pisca</b>')
				end

				local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)
				if not success then
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,
	
	["boxmonstrossa"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(1,100)
				local wonItem
				local wonQty = 1

				if lucky > 98 then
					wonItem = "boo"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Boo</b>')
				elseif lucky > 95 then
					wonItem = "sulley"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Sulley</b>')
				elseif lucky > 90 then
					wonItem = "mike"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Mike Wazowski</b>')
				elseif lucky > 60 then
					wonItem = "randall"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Randall Boggs</b>')
				elseif lucky > 30 then
					wonItem = "celiamae"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Celia Mae</b>')
				else
					wonItem = "roz"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Roz</b>')
				end

				local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)
				if not success then
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxlooneytunes"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky > 98 then
					wonItem = "tazmania"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Taz-Mania</b>')
				elseif lucky > 95 and lucky <= 98 then
					wonItem = "piupiu"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Piu-Piu</b>')
				elseif lucky > 90 and lucky <= 95 then
					wonItem = "pernalonga"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pernalonga</b>')
				elseif lucky > 45 and lucky <= 90 then
					wonItem = "patolino"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Patolino</b>')
				else
					wonItem = "frajola"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Frajola</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxwinxclub"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky > 98 then
					wonItem = "bloom"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Bloom</b>')
				elseif lucky > 95 and lucky <= 98 then
					wonItem = "stella"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Stella</b>')
				elseif lucky > 90 and lucky <= 95 then
					wonItem = "flora"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Flora</b>')
				elseif lucky > 45 and lucky <= 90 then
					wonItem = "musa"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Musa</b>')
				elseif lucky > 20 and lucky <= 45 then
					wonItem = "tecna"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Tecna</b>')
				else
					wonItem = "aisha"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Aisha</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxmonsterhigh"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky > 98 then
					wonItem = "drac"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Draculaura</b>')
				elseif lucky > 95 and lucky <= 98 then
					wonItem = "frankie"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Frankie Stein</b>')
				elseif lucky > 90 and lucky <= 95 then
					wonItem = "cleo"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Cleo</b>')
				elseif lucky > 45 and lucky <= 90 then
					wonItem = "cwolf"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Clawdeen Wolf</b>')
				else
					wonItem = "lagoona"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Lagoona Blue</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxsuperheroes"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky > 98 then
					wonItem = "super"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Superman</b>')
				elseif lucky > 95 and lucky <= 98 then
					wonItem = "bat"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Batman</b>')
				elseif lucky > 90 and lucky <= 95 then
					wonItem = "spider"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Homem-Aranha</b>')
				elseif lucky > 65 and lucky <= 90 then
					wonItem = "cap"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Capitão América</b>')
				elseif lucky > 40 and lucky <= 65 then
					wonItem = "ironman"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Homem de Ferro</b>')
				else
					wonItem = "hulk"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Hulk</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["bundlestranger"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local allItems = {
					{item = "demogorgon", name = "Demogorgon"},
					{item = "eleven", name = "Eleven"},
					{item = "lucas", name = "Lucas"},
					{item = "max", name = "Max"},
					{item = "mikes", name = "Mike"},
					{item = "vecna", name = "Vecna"},
					{item = "will", name = "Will"}
				}
				local failedItems = {}
				local successCount = 0

				for _, itemData in ipairs(allItems) do
					local success = exports['dn_collections']:GiveCollectionItem(Passport, itemData.item, 1)
					if success then
						successCount = successCount + 1
					else
						table.insert(failedItems, itemData.name)
					end
				end

				if successCount == 7 then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 7x itens: <b>Demogorgon, Eleven, Lucas, Max, Mike, Vecna e Will</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar alguns itens da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["bundleval"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo Bundle", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local allItems = {
					{item = "loveablecat4", name = "Black Cupid"},
					{item = "loveablecat3", name = "White Cupid"},
					{item = "loveablecat", name = "Black Lovable"},
					{item = "loveablecat2", name = "White Lovable"}
				}
				local failedItems = {}
				local successCount = 0

				for _, itemData in ipairs(allItems) do
					local success = exports['dn_collections']:GiveCollectionItem(Passport, itemData.item, 1)
					if success then
						successCount = successCount + 1
					else
						table.insert(failedItems, itemData.name)
					end
				end

				if successCount == 4 then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 4x itens: <b>Black Cupid, White Cupid, Black Lovable e White Lovable</b> (ANIMADAS), confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar alguns itens da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["bundlesp"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo Bundle", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local allItems = {
					{item = "angelwings", name = "Asas Angelicais"},
					{item = "demonwings", name = "Asas Profanas"},
					{item = "angelaura", name = "Aura Angelical"},
					{item = "demonaura", name = "Aura Demoníaca"},
					{item = "angel", name = "Anjinho"},
					{item = "devil", name = "Diabinho"},
				}
				local failedItems = {}
				local successCount = 0

				for _, itemData in ipairs(allItems) do
					local success = exports['dn_collections']:GiveCollectionItem(Passport, itemData.item, 1)
					if success then
						successCount = successCount + 1
					else
						table.insert(failedItems, itemData.name)
					end
				end

				if successCount == 6 then
					local names = {}
					for _, itemData in ipairs(allItems) do
						table.insert(names, itemData.name)
					end
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 6x itens: '..table.concat(names, ", ")..', confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar alguns itens da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["bundleangels"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo Bundle", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local allItems = {
					{item = "angelwings", name = "Asas Angelicais"},
					{item = "angelaura", name = "Aura Angelical"},
					{item = "angel", name = "Anjinho"},
				}
				local failedItems = {}
				local successCount = 0

				for _, itemData in ipairs(allItems) do
					local success = exports['dn_collections']:GiveCollectionItem(Passport, itemData.item, 1)
					if success then
						successCount = successCount + 1
					else
						table.insert(failedItems, itemData.name)
					end
				end

				if successCount == 3 then
					local names = {}
					for _, itemData in ipairs(allItems) do
						table.insert(names, itemData.name)
					end
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 3x itens: '..table.concat(names, ", ")..', confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar alguns itens da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["bundledevil"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo Bundle", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local allItems = {
					{item = "demonwings", name = "Asas Profanas"},
					{item = "demonaura", name = "Aura Demoníaca"},
					{item = "devil", name = "Diabinho"},
				}
				local failedItems = {}
				local successCount = 0

				for _, itemData in ipairs(allItems) do
					local success = exports['dn_collections']:GiveCollectionItem(Passport, itemData.item, 1)
					if success then
						successCount = successCount + 1
					else
						table.insert(failedItems, itemData.name)
					end
				end

				if successCount == 3 then
					local names = {}
					for _, itemData in ipairs(allItems) do
						table.insert(names, itemData.name)
					end
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 3x itens: '..table.concat(names, ", ")..', confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar alguns itens da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["bundlerio"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo Bundle", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local allItems = {
					{item = "blue", name = "Blu"},
					{item = "jade", name = "Jade"},
					{item = "nico", name = "Nico"},
					{item = "pedro", name = "Pedro"},
				}
				local failedItems = {}
				local successCount = 0

				for _, itemData in ipairs(allItems) do
					local success = exports['dn_collections']:GiveCollectionItem(Passport, itemData.item, 1)
					if success then
						successCount = successCount + 1
					else
						table.insert(failedItems, itemData.name)
					end
				end

				if successCount == 4 then
					local names = {}
					for _, itemData in ipairs(allItems) do
						table.insert(names, itemData.name)
					end
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 4x itens: '..table.concat(names, ", ")..', confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar alguns itens da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxrio"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				if lucky <= 10 then
					wonItem = "blue"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Blu</b>')
				elseif lucky <= 40 then
					wonItem = "jade"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Jade</b>')
				elseif lucky <= 70 then
					wonItem = "nico"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Nico</b>')
				else
					wonItem = "pedro"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pedro</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxsp"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				if lucky <= 5 then
					wonItem = "angel"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Anjinho</b>')
				elseif lucky <= 10 then
					wonItem = "devil"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Diabinho</b>')
				elseif lucky <= 32 then
					wonItem = "angelaura"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Aura Angelical</b>')
				elseif lucky <= 54 then
					wonItem = "demonaura"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Aura Demoníaca</b>')
				elseif lucky <= 76 then
					wonItem = "angelwings"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Asas Angelicais</b>')
				else
					wonItem = "demonwings"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Asas Profanas</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["bundlefadas"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local allItems = {
					{item = "pixie", name = "Pixie Fairy Rosa"},
					{item = "pixie2", name = "Pixie Fairy Roxo"},
					{item = "pixie3", name = "Pixie Fairy Roxo Claro"},
					{item = "pixie4", name = "Pixie Fairy Laranja"},
					{item = "pixie5", name = "Pixie Fairy Verde"},
					{item = "pixie6", name = "Pixie Fairy Amarelo"},
				}
				local failedItems = {}
				local successCount = 0

				for _, itemData in ipairs(allItems) do
					local success = exports['dn_collections']:GiveCollectionItem(Passport, itemData.item, 1)
					if success then
						successCount = successCount + 1
					else
						table.insert(failedItems, itemData.name)
					end
				end

				if successCount == 6 then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 6x itens: <b>Pixie Fairy Rosa, Pixie Fairy Roxo, Pixie Fairy Roxo Claro, Pixie Fairy Laranja, Pixie Fairy Verde e Pixie Fairy Amarelo</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar alguns itens da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["bundledragoes"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local allItems = {
					{item = "baby", name = "Baby Dragão Roxo"},
					{item = "baby2", name = "Baby Dragon Azul"},
					{item = "baby3", name = "Baby Dragon Rosa"},
					{item = "baby4", name = "Baby Dragon Verde"},
					{item = "baby5", name = "Baby Dragon Laranja"},
					{item = "baby6", name = "Baby Dragon Preto"},
				}
				local failedItems = {}
				local successCount = 0

				for _, itemData in ipairs(allItems) do
					local success = exports['dn_collections']:GiveCollectionItem(Passport, itemData.item, 1)
					if success then
						successCount = successCount + 1
					else
						table.insert(failedItems, itemData.name)
					end
				end

				if successCount == 6 then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 6x itens: <b>Baby Dragão Roxo, Baby Dragon Azul, Baby Dragon Rosa, Baby Dragon Verde, Baby Dragon Laranja e Baby Dragon Preto</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar alguns itens da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,


	["bundlefnaf"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local allItems = {
					{item = "freddy", name = "Freddy"},
					{item = "roxy", name = "Roxy"},
					{item = "monty", name = "Monty"},
					{item = "chica", name = "Chica"},
				}
				local failedItems = {}
				local successCount = 0

				for _, itemData in ipairs(allItems) do
					local success = exports['dn_collections']:GiveCollectionItem(Passport, itemData.item, 1)
					if success then
						successCount = successCount + 1
					else
						table.insert(failedItems, itemData.name)
					end
				end

				if successCount == 4 then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 4x itens: <b>Freddy, Roxy, Monty e Chica</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar alguns itens da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,
	
	["bundlebobesponja"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local allItems = {
					{item = "gary", name = "Gary"},
					{item = "patrick", name = "Patrick"},
					{item = "bobesponja", name = "Bob Esponja"},
					{item = "lula", name = "Lula Molusco"},
					{item = "sirigueijo", name = "Sirigueijo"},
					{item = "sandy", name = "Sandy"},
					{item = "plankton", name = "Plankton"}
				}
				local failedItems = {}
				local successCount = 0

				for _, itemData in ipairs(allItems) do
					local success = exports['dn_collections']:GiveCollectionItem(Passport, itemData.item, 1)
					if success then
						successCount = successCount + 1
					else
						table.insert(failedItems, itemData.name)
					end
				end

				if successCount == 7 then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 7x itens: <b>Gary, Patrick, Bob Esponja, Lula Molusco, Sirigueijo, Sandy e Plankton</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar alguns itens da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxstranger"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky > 98 then
					wonItem = "eleven"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Eleven</b>')
				elseif lucky > 95 and lucky <= 98 then
					wonItem = "vecna"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Vecna</b>')
				elseif lucky > 90 and lucky <= 95 then
					wonItem = "demogorgon"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Demogorgon</b>')
				elseif lucky > 60 and lucky <= 90 then
					wonItem = "mikes"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Mike</b>')
				elseif lucky > 35 and lucky <= 60 then
					wonItem = "lucas"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Lucas</b>')
				elseif lucky > 15 and lucky <= 35 then
					wonItem = "max"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Max</b>')
				else
					wonItem = "will"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Will</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxpatrulhacaninina"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky > 98 then
					wonItem = "chase"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Chase</b>')
				elseif lucky > 74 and lucky <= 98 then
					wonItem = "marshall"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Marshall</b>')
				elseif lucky > 49 and lucky <= 74 then
					wonItem = "rocky"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Rocky</b>')
				elseif lucky > 24 and lucky <= 49 then
					wonItem = "rubble"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Rubble</b>')
				else
					wonItem = "skyepc"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Skye</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxdemonslayer"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky > 98 then
					wonItem = "tanjiro"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Tanjiro</b>')
				elseif lucky > 79 and lucky <= 98 then
					wonItem = "inosukee"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Inosuke Pelúcia</b>')
				elseif lucky > 60 and lucky <= 79 then
					wonItem = "muzan"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Muzan</b>')
				elseif lucky > 39 and lucky <= 60 then
					wonItem = "nezukoo"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Nezuko Pelúcia</b>')
				elseif lucky > 19 and lucky <= 39 then
					wonItem = "shinobu"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Shinobu</b>')
				else
					wonItem = "zenitsu"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Zenitsu</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxvingadores"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky >= 98 then
					wonItem = "marvel_loki"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Loki</b>')
				elseif lucky >= 80 then
					wonItem = "marvel_ironman"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Homem de Ferro</b>')
				elseif lucky >= 60 then
					wonItem = "marvel_capitao"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Capitão América</b>')
				elseif lucky >= 40 then
					wonItem = "marvel_hulk"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Hulk</b>')
				elseif lucky >= 20 then
					wonItem = "marvel_thor"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Thor</b>')
				else
					wonItem = "marvel_groot"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Groot</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,


	["boxvalorant"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky > 98 then
					wonItem = "jett"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Jett</b>')
				elseif lucky > 71 and lucky <= 95 then
					wonItem = "kj"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Kj</b>')
				elseif lucky > 47 and lucky <= 71 then
					wonItem = "omen"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Omen</b>')
				elseif lucky > 23 and lucky <= 47 then
					wonItem = "sage"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Sage</b>')
				else
					wonItem = "skye"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>SKye</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxmeninassuperpoderosas"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky > 98 then
					wonItem = "docinho"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Docinho</b>')
				elseif lucky > 72 and lucky <= 96 then
					wonItem = "lindinha"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Lindinha</b>')
				elseif lucky > 48 and lucky <= 72 then
					wonItem = "florzinha"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Florzinha</b>')
				elseif lucky > 24 and lucky <= 48 then
					wonItem = "him"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Ele (Him)</b>')
				else
					wonItem = "macacolouco"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Macaco Louco</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxlol"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky > 98 then
					wonItem = "jinx"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Jinx</b>')
				elseif lucky > 72 and lucky <= 96 then
					wonItem = "ezreal"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Ezreal</b>')
				elseif lucky > 48 and lucky <= 72 then
					wonItem = "gnar"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Gnar</b>')
				elseif lucky > 24 and lucky <= 48 then
					wonItem = "katarina"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Katarina</b>')
				else
					wonItem = "lux"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Lux</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,


	["boxpacman"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky > 98 then
					wonItem = "pacman"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pacman</b>')
				elseif lucky > 95 and lucky <= 98 then
					wonItem = "pacmanzul"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pacman Azul</b>')
				elseif lucky > 90 and lucky <= 95 then
					wonItem = "pacmanverde"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pacman Verde</b>')
				elseif lucky > 60 and lucky <= 90 then
					wonItem = "pacmanrosa"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pacman Rosa</b>')
				else
					wonItem = "pacmanpreto"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pacman Preto</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxhellokitty"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				if lucky > 98 then
					wonItem = "hellokittyaranha"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Hello Kitty Aranha</b> (Épica)')
				elseif lucky <= 14 then
					wonItem = "hellokittyabobora"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Hello Kitty Abóbora</b>')
				elseif lucky <= 28 then
					wonItem = "hellokittycoracao"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Hello Kitty Coração</b>')
				elseif lucky <= 42 then
					wonItem = "hellokittydino"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Hello Kitty Dino</b>')
				elseif lucky <= 56 then
					wonItem = "hellokittysapo"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Hello Kitty Sapo</b>')
				elseif lucky <= 70 then
					wonItem = "hellokittystitch"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Hello Kitty Stitch</b>')
				elseif lucky <= 84 then
					wonItem = "hellokittyurso"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Hello Kitty Urso</b>')
				else
					wonItem = "hellokittyvampiro"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Hello Kitty Vampiro</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxnaruto"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				if lucky > 98 then
					wonItem = "naruto"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Naruto</b> (Épica)')
				elseif lucky <= 25 then
					wonItem = "raposa"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Raposa</b>')
				elseif lucky <= 50 then
					wonItem = "sasuke"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Sasuke</b>')
				elseif lucky <= 74 then
					wonItem = "kakashi"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Kakashi</b>')
				else
					wonItem = "sakura"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Sakura</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,


	["boxbobesponja"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky > 98 then
					wonItem = "bobesponja"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Bob Esponja</b>')
				elseif lucky > 96 and lucky <= 98 then
					wonItem = "patrick"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Patrick</b>')
				elseif lucky > 94 and lucky <= 96 then
					wonItem = "gary"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Gary</b>')
				elseif lucky > 70 and lucky <= 94 then
					wonItem = "lula"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Lula Molusco</b>')
				elseif lucky > 47 and lucky <= 70 then
					wonItem = "sirigueijo"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Sirigueijo</b>')
				elseif lucky > 24 and lucky <= 47 then
					wonItem = "sandy"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Sandy</b>')
				else
					wonItem = "plankton"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Plankton</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxfadas"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				local wonName = nil
				
				if lucky > 95 then
					wonItem = "pixie"
					wonName = "Pixie Fairy Rosa"
				elseif lucky > 76 and lucky <= 95 then
					wonItem = "pixie2"
					wonName = "Pixie Fairy Roxo"
				elseif lucky > 57 and lucky <= 76 then
					wonItem = "pixie3"
					wonName = "Pixie Fairy Roxo Claro"
				elseif lucky > 38 and lucky <= 57 then
					wonItem = "pixie4"
					wonName = "Pixie Fairy Laranja"
				elseif lucky > 19 and lucky <= 38 then
					wonItem = "pixie5"
					wonName = "Pixie Fairy Verde"
				else
					wonItem = "pixie6"
					wonName = "Pixie Fairy Amarelo"
				end
				
				if wonItem then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>')
					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxdragoes"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				local wonName = nil
				
				if lucky > 95 then
					wonItem = "baby"
					wonName = "Baby Dragão Roxo"
				elseif lucky > 76 and lucky <= 95 then
					wonItem = "baby2"
					wonName = "Baby Dragon Azul"
				elseif lucky > 57 and lucky <= 76 then
					wonItem = "baby3"
					wonName = "Baby Dragon Rosa"
				elseif lucky > 38 and lucky <= 57 then
					wonItem = "baby4"
					wonName = "Baby Dragon Verde"
				elseif lucky > 19 and lucky <= 38 then
					wonItem = "baby5"
					wonName = "Baby Dragon Laranja"
				else
					wonItem = "baby6"
					wonName = "Baby Dragon Preto"
				end
				
				if wonItem then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>')
					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,


	["boxcarros"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky > 98 then
					wonItem = "Mcqueen"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Relâmpago McQueen</b>')
				elseif lucky > 95 and lucky <= 98 then
					wonItem = "Doc"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Doc Hudson</b>')
				elseif lucky > 90 and lucky <= 95 then
					wonItem = "Sally"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Sally</b>')
				elseif lucky > 60 and lucky <= 90 then
					wonItem = "Mater"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Mater</b>')
				elseif lucky > 35 and lucky <= 60 then
					wonItem = "Luigi"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Luigi</b>')
				elseif lucky > 15 and lucky <= 35 then
					wonItem = "Guido"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Guido</b>')
				else
					wonItem = "Cruz"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Cruz Ramirez</b>')
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxcartoon"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky > 98 then
					wonItem = "jake"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Jake</b>')
				else
					local r = math.random(4)
					if r == 1 then
						wonItem = "ben10"
						TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Ben 10</b>')
					elseif r == 2 then
						wonItem = "coragem"
						TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Coragem</b>')
					elseif r == 3 then
						wonItem = "puroosso"
						TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Puro Osso</b>')
					else
						wonItem = "johnny"
						TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Johnny</b>')
					end
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxhoradeaventura"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky > 98 then
					wonItem = "finn"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Finn</b>')
				else
					local r = math.random(4)
					if r == 1 then
						wonItem = "caroco"
						TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Caroço</b>')
					elseif r == 2 then
						wonItem = "jujuba"
						TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Jujuba</b>')
					elseif r == 3 then
						wonItem = "bmo"
						TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>BMO</b>')
					else
						wonItem = "marceline"
						TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Marceline</b>')
					end
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,


	["boxhorror"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				local wonName = ""

				if lucky <= 2 then
					wonItem = "dreamsstore_chucky"
					wonName = "Chucky"
				elseif lucky <= 19 then
					wonItem = "dreamsstore_pikachu2"
					wonName = "Pikachu"
				elseif lucky <= 33 then
					wonItem = "dreamsstore_pinhead"
					wonName = "Pinhead"
				elseif lucky <= 47 then
					wonItem = "dreamsstore_jason"
					wonName = "Jason"
				elseif lucky <= 61 then
					wonItem = "dreamsstore_it"
					wonName = "IT"
				elseif lucky <= 74 then
					wonItem = "dreamsstore_stitchvampire"
					wonName = "Stitch Vampiro"
				else
					wonItem = "dreamsstore_stitchzombie"
					wonName = "Stitch Zombie"
				end

				if wonItem and wonName ~= "" then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>')
				end

				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxmecsul"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky <= 2 then
					wonItem = "ratatouille"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Ratatouille</b>')
				elseif lucky > 90 then
					local r = math.random(3)
					if r == 1 then
						wonItem = "ratocego"
						TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Rato Cego</b>')
					elseif r == 2 then
						wonItem = "cerebro"
						TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Cérebro</b>')
					else
						wonItem = "pink"
						TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pink</b>')
					end
				elseif lucky > 50 and lucky <= 90 then
					local r = math.random(3)
					if r == 1 then
						wonItem = "jerry"
						TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Jerry</b>')
					elseif r == 2 then
						wonItem = "ratocego"
						TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Rato Cego</b>')
					else
						wonItem = "pink"
						TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pink</b>')
					end
				else
					local r = math.random(2)
					if r == 1 then
						wonItem = "jerry"
						TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Jerry</b>')
					else
						wonItem = "cerebro"
						TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Cérebro</b>')
					end
				end
				
				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxmecsul2"] = function(source, Passport, Amount, Slot, Full, Item, Split)
			Active[Passport] = os.time() + 3
			Player(source)["state"]["Buttons"] = true
			TriggerClientEvent("inventory:Close", source)
			TriggerClientEvent("Progress", source, "Abrindo box", 3000)
			vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

			CreateScheduler(Passport, 3000, function()
				Active[Passport] = nil
				Player(source)["state"]["Buttons"] = false
				vRPC._stopAnim(source, false)

				if vRP.TakeItem(Passport, Full, 1, true, Slot) then
					local lucky = math.random(100)
					local wonItem = nil
					local wonQty = 1
					
					if lucky <= 5 then
						wonItem = "scooby"
						TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Scooby</b>')
					elseif lucky > 90 then
						local r = math.random(2)
						if r == 1 then
							wonItem = "velma"
							TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Velma</b>')
						else
							wonItem = "daphne"
							TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Daphne</b>')
						end
					elseif lucky > 50 and lucky <= 90 then
						local r = math.random(4)
						if r == 1 then
							wonItem = "fred"
							TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Fred</b>')
						elseif r == 2 then
							wonItem = "salsicha"
							TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Salsicha</b>')
						elseif r == 3 then
							wonItem = "velma"
							TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Velma</b>')
						else
							wonItem = "daphne"
							TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Daphne</b>')
						end
					else
						local r = math.random(2)
						if r == 1 then
							wonItem = "salsicha"
							TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Salsicha</b>')
						else
							wonItem = "fred"
							TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Fred</b>')
						end
					end
					
					if wonItem then
						local success = exports['dn_collections']:GiveCollectionItem(Passport,wonItem,wonQty)

						if not success then
							TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
							vRP._GenerateItem(Passport, Full, 1, false)
						end
					else
						TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				end
			end, "item")
	end,

	["boxursinhos"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1

				if lucky > 98 then
					wonItem = "ursinhorosa"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Ursinho Rosa</b>')
				elseif lucky > 72 and lucky <= 96 then
					wonItem = "ursinhoamarelo"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Ursinho Amarelo</b>')
				elseif lucky > 48 and lucky <= 72 then
					wonItem = "ursinhoazul"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Ursinho Azul</b>')
				elseif lucky > 24 and lucky <= 48 then
					wonItem = "ursinhoroxo"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Ursinho Roxo</b>')
				else
					wonItem = "ursinhoverde"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Ursinho Verde</b>')
				end

				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxsonic"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1

				if lucky > 96 then
					wonItem = "sonic"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Sonic</b>')
				elseif lucky > 72 and lucky <= 96 then
					wonItem = "tails"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Tails</b>')
				elseif lucky > 48 and lucky <= 72 then
					wonItem = "shadow"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Shadow</b>')
				elseif lucky > 24 and lucky <= 48 then
					wonItem = "knuckles"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Knuckles</b>')
				else
					wonItem = "amyrose"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Amy Rose</b>')
				end

				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxdragonball"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1

				if lucky > 98 then
					wonItem = "goku"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Goku</b> (raro!)')
				elseif lucky > 85 and lucky <= 97 then
					wonItem = "vegeta"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Vegeta</b>')
				elseif lucky > 65 and lucky <= 85 then
					wonItem = "piccolo"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Piccolo</b>')
				elseif lucky > 35 and lucky <= 65 then
					wonItem = "bulma"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Bulma</b>')
				else
					wonItem = "bills"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Bills</b>')
				end

				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxminecraft"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1

				if lucky > 98 then
					wonItem = "steve"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Steve</b> (raro!)')
				elseif lucky > 85 and lucky <= 97 then
					wonItem = "enderman"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Enderman</b>')
				elseif lucky > 65 and lucky <= 85 then
					wonItem = "creeper"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Creeper</b>')
				elseif lucky > 35 and lucky <= 65 then
					wonItem = "skeleto"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Skeleto</b>')
				else
					wonItem = "alex"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Alex</b>')
				end

				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxjujutsukaisen"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1

				if lucky > 98 then
					wonItem = "sartoru"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Satoru Gojo</b> (raro!)')
				elseif lucky > 85 and lucky <= 97 then
					wonItem = "yuta"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Yuta</b>')
				elseif lucky > 65 and lucky <= 85 then
					wonItem = "megumi"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Megumi</b>')
				elseif lucky > 35 and lucky <= 65 then
					wonItem = "nobara"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Nobara</b>')
				else
					wonItem = "yuji"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Yuji</b>')
				end

				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxonepiece"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1

				if lucky > 98 then
					wonItem = "luffy"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Luffy</b> (raro!)')
				elseif lucky > 85 and lucky <= 97 then
					wonItem = "shanks"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Shanks</b>')
				elseif lucky > 65 and lucky <= 85 then
					wonItem = "zoro"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Zoro</b>')
				elseif lucky > 35 and lucky <= 65 then
					wonItem = "sanji"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Sanji</b>')
				else
					wonItem = "nami"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Nami</b>')
				end

				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxmario"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1

				if lucky > 98 then
					wonItem = "mario"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Mario</b> (raro!)')
				elseif lucky > 85 and lucky <= 97 then
					wonItem = "luigi2"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Luigi</b>')
				elseif lucky > 65 and lucky <= 85 then
					wonItem = "princess"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Princess</b>')
				elseif lucky > 35 and lucky <= 65 then
					wonItem = "yoshi"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Yoshi</b>')
				else
					wonItem = "kirby"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Kirby</b>')
				end

				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxphineasferb"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1

				if lucky > 98 then
					wonItem = "perry"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Perry</b> (raro!)')
				elseif lucky > 85 and lucky <= 97 then
					wonItem = "phineas"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Phineas</b>')
				elseif lucky > 65 and lucky <= 85 then
					wonItem = "ferb"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Ferb</b>')
				elseif lucky > 35 and lucky <= 65 then
					wonItem = "doofenshmirtz"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Doofenshmirtz</b>')
				else
					wonItem = "candace"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Candace</b>')
				end

				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,
	
	["boxharrypotter"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky > 98 then
					wonItem = "Harry_potter"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Harry Potter</b>')
				elseif lucky > 95 and lucky <= 98 then
					wonItem = "Hermione"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Hermione</b>')
				elseif lucky > 75 and lucky <= 95 then
					wonItem = "Voldemorte"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Voldemorte</b>')
				elseif lucky > 50 and lucky <= 75 then
					wonItem = "Draco"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Draco</b>')
				elseif lucky > 25 and lucky <= 50 then
					wonItem = "Luna"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Luna</b>')
				else
					wonItem = "Dobby"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Dobby</b>')
				end

				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

    ["boxjoventitas"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky > 98 then
					wonItem = "gotica_robin"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Robin</b>')
				elseif lucky > 90 then
					wonItem = "gotica_ravena"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Ravena</b>')
				elseif lucky > 70 then
					wonItem = "gotica_estelar"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Estelar</b>')
				elseif lucky > 40 then
					wonItem = "gotica_ciborgue"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Ciborgue</b>')
				else
					wonItem = "gotica_mutano"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Mutano</b>')
				end

				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,
    
	["boxsupernatural"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky > 98 then
					wonItem = "dean"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Dean</b>')
				elseif lucky > 95 and lucky <= 98 then
					wonItem = "castiel"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Castiel</b>')
				elseif lucky > 75 and lucky <= 95 then
					wonItem = "sam"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Sam</b>')
				elseif lucky > 50 and lucky <= 75 then
					wonItem = "crowley"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Crowley</b>')
				else 
					wonItem = "bobs"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Bobs</b>')
				end

				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxpokemon"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonQty = 1
				
				if lucky > 98 then
					wonItem = "pikachu"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Pikachu</b>')
				elseif lucky > 74 and lucky <= 98 then
					wonItem = "bulbasaur"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Bulbasaur</b>')
				elseif lucky > 50 and lucky <= 74 then
					wonItem = "eve"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Eevee</b>')
				elseif lucky > 26 and lucky <= 50 then
					wonItem = "charmander"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Charmander</b>')
				else
					wonItem = "gengar"
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>Gengar</b>')
				end

				if wonItem then
					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)

					if not success then
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.')
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro no sorteio.')
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["preacesso"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"gemstone",100,false)
                vRP._SetPermission(Passport,"preacesso", 1)
                vRP._GenerateItem(Passport,"dollars",50000,false)
            end
		end, "item")
	end,

	["soulboxini"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"water",4,false)
                vRP._GenerateItem(Passport,"chocolatecine",4,false)
                vRP._GenerateItem(Passport,"cellphone",1,false)
                vRP._GenerateItem(Passport,"radio",1,false)
                vRP._GenerateItem(Passport,"dollars",10000,false)
            end
        end, "item")
	end,
	
    -- Combos uwu
	["combopuwu"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"milkshake",1,false)
                vRP._GenerateItem(Passport,"achocolatado",1,false)
                vRP._GenerateItem(Passport,"cafe",1,false)
                vRP._GenerateItem(Passport,"miauzinhoquente",1,false)
                vRP._GenerateItem(Passport,"coximiau",1,false)
                vRP._GenerateItem(Passport,"patitacake",1,false)
            end
        end, "item")
	end,

	["combomuwu"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"milkshake",2,false)
                vRP._GenerateItem(Passport,"achocolatado",2,false)
                vRP._GenerateItem(Passport,"cafe",2,false)
                vRP._GenerateItem(Passport,"miauzinhoquente",2,false)
                vRP._GenerateItem(Passport,"coximiau",2,false)
                vRP._GenerateItem(Passport,"patitacake",2,false)
            end
        end, "item")
	end,

	["comboguwu"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"milkshake",3,false)
                vRP._GenerateItem(Passport,"achocolatado",3,false)
                vRP._GenerateItem(Passport,"cafe",3,false)
                vRP._GenerateItem(Passport,"miauzinhoquente",3,false)
                vRP._GenerateItem(Passport,"coximiau",3,false)
                vRP._GenerateItem(Passport,"patitacake",3,false)
            end
        end, "item")
	end,

	-- Combos Blesseds

	["combopblesseds"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
							vRP._GenerateItem(Passport,"saladadefrutas",1,false)
							vRP._GenerateItem(Passport,"pasteldecarne",1,false)
							vRP._GenerateItem(Passport,"feijoadadajoana",1,false)
							vRP._GenerateItem(Passport,"aguadecoco",1,false)
							vRP._GenerateItem(Passport,"caldodecana",1,false)
							vRP._GenerateItem(Passport,"icekoch",1,false)
            end
        end, "item")
	end,

	["combomblesseds"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
							vRP._GenerateItem(Passport,"saladadefrutas",2,false)
							vRP._GenerateItem(Passport,"pasteldecarne",2,false)
							vRP._GenerateItem(Passport,"feijoadadajoana",2,false)
							vRP._GenerateItem(Passport,"aguadecoco",2,false)
							vRP._GenerateItem(Passport,"caldodecana",2,false)
							vRP._GenerateItem(Passport,"icekoch",2,false)
            end
        end, "item")
	end,

	["combogblesseds"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
							vRP._GenerateItem(Passport,"saladadefrutas",3,false)
							vRP._GenerateItem(Passport,"pasteldecarne",3,false)
							vRP._GenerateItem(Passport,"feijoadadajoana",3,false)
							vRP._GenerateItem(Passport,"aguadecoco",3,false)
							vRP._GenerateItem(Passport,"caldodecana",3,false)
							vRP._GenerateItem(Passport,"icekoch",3,false)
            end
        end, "item")
	end,

	-- COMBOS BAHAMAS

	["combopbahamas"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

		CreateScheduler(Passport, 7000, function()
			Active[Passport] = nil
			vRPC._stopAnim(source,false)
			Player(source)["state"]["Buttons"] = false

			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._GenerateItem(Passport,"cuscuscarne",1,false)
				vRP._GenerateItem(Passport,"pirulitoaguaviva",1,false)
				vRP._GenerateItem(Passport,"saladasalmao",1,false)
				vRP._GenerateItem(Passport,"gelatinamorango",1,false)
				vRP._GenerateItem(Passport,"vitaminafrutas",1,false)
				vRP._GenerateItem(Passport,"ronin",1,false)
			end
		end, "item")
	end,

	["combombahamas"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

		CreateScheduler(Passport, 7000, function()
			Active[Passport] = nil
			vRPC._stopAnim(source,false)
			Player(source)["state"]["Buttons"] = false

			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._GenerateItem(Passport,"cuscuscarne",2,false)
				vRP._GenerateItem(Passport,"pirulitoaguaviva",2,false)
				vRP._GenerateItem(Passport,"saladasalmao",2,false)
				vRP._GenerateItem(Passport,"gelatinamorango",2,false)
				vRP._GenerateItem(Passport,"vitaminafrutas",2,false)
				vRP._GenerateItem(Passport,"ronin",2,false)
			end
		end, "item")
	end,

	["combogbahamas"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

		CreateScheduler(Passport, 7000, function()
			Active[Passport] = nil
			vRPC._stopAnim(source,false)
			Player(source)["state"]["Buttons"] = false

			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._GenerateItem(Passport,"cuscuscarne",3,false)
				vRP._GenerateItem(Passport,"pirulitoaguaviva",3,false)
				vRP._GenerateItem(Passport,"saladasalmao",3,false)
				vRP._GenerateItem(Passport,"gelatinamorango",3,false)
				vRP._GenerateItem(Passport,"vitaminafrutas",3,false)
				vRP._GenerateItem(Passport,"ronin",3,false)
			end
		end, "item")
	end,

	["cestabasica"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

				CreateScheduler(Passport, 7000, function()
						Active[Passport] = nil
						vRPC._stopAnim(source,false)
						Player(source)["state"]["Buttons"] = false

						if vRP.TakeItem(Passport,Full,1,true,Slot) then
							vRP._GenerateItem(Passport,"arroz",1,false)
							vRP._GenerateItem(Passport,"feijao",1,false)
							vRP._GenerateItem(Passport,"oleodesoja",1,false)
							vRP._GenerateItem(Passport,"acucar",1,false)
							vRP._GenerateItem(Passport,"sal",1,false)
							vRP._GenerateItem(Passport,"sacodecafe",1,false)
							vRP._GenerateItem(Passport,"macarrao",1,false)
							vRP._GenerateItem(Passport,"farinhadetrigo",1,false)
							vRP._GenerateItem(Passport,"leitepo",1,false)
						end
				end, "item")
	end,


	-- Combos Tokyo

	["comboptokyo"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

				CreateScheduler(Passport, 7000, function()
						Active[Passport] = nil
						vRPC._stopAnim(source,false)
						Player(source)["state"]["Buttons"] = false

						if vRP.TakeItem(Passport,Full,1,true,Slot) then
							vRP._GenerateItem(Passport,"patitacake",1,false)
							vRP._GenerateItem(Passport,"miauzinhoquente",1,false)
							vRP._GenerateItem(Passport,"coximiau",1,false)
							vRP._GenerateItem(Passport,"milkshake",1,false)
							vRP._GenerateItem(Passport,"achocolatado",1,false)
							vRP._GenerateItem(Passport,"cafe",1,false)
						end
				end, "item")
	end,
	
	["combomtokyo"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

				CreateScheduler(Passport, 7000, function()
						Active[Passport] = nil
						vRPC._stopAnim(source,false)
						Player(source)["state"]["Buttons"] = false

						if vRP.TakeItem(Passport,Full,1,true,Slot) then
							vRP._GenerateItem(Passport,"patitacake",2,false)
							vRP._GenerateItem(Passport,"miauzinhoquente",2,false)
							vRP._GenerateItem(Passport,"coximiau",2,false)
							vRP._GenerateItem(Passport,"milkshake",2,false)
							vRP._GenerateItem(Passport,"achocolatado",2,false)
							vRP._GenerateItem(Passport,"cafe",2,false)
						end
				end, "item")
	end,
	
	["combogtokyo"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

				CreateScheduler(Passport, 7000, function()
						Active[Passport] = nil
						vRPC._stopAnim(source,false)
						Player(source)["state"]["Buttons"] = false

						if vRP.TakeItem(Passport,Full,1,true,Slot) then
							vRP._GenerateItem(Passport,"patitacake",3,false)
							vRP._GenerateItem(Passport,"miauzinhoquente",3,false)
							vRP._GenerateItem(Passport,"coximiau",3,false)
							vRP._GenerateItem(Passport,"milkshake",3,false)
							vRP._GenerateItem(Passport,"achocolatado",3,false)
							vRP._GenerateItem(Passport,"cafe",3,false)
						end
				end, "item")
	end,

	-- Combos Hookies

	["combophookies"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"milkshakeccine",1,false)
                vRP._GenerateItem(Passport,"refrigerantecine",1,false)
                vRP._GenerateItem(Passport,"sodacine",1,false)
                vRP._GenerateItem(Passport,"chocolatecine",1,false)
                vRP._GenerateItem(Passport,"pizzacine",1,false)
                vRP._GenerateItem(Passport,"hotdogcine",1,false)
            end
        end, "item")
	end,

	["combomhookies"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"milkshakeccine",2,false)
                vRP._GenerateItem(Passport,"refrigerantecine",2,false)
                vRP._GenerateItem(Passport,"sodacine",2,false)
                vRP._GenerateItem(Passport,"chocolatecine",2,false)
                vRP._GenerateItem(Passport,"pizzacine",2,false)
                vRP._GenerateItem(Passport,"hotdogcine",2,false)
            end
        end, "item")
	end,

	["comboghookies"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"milkshakeccine",3,false)
                vRP._GenerateItem(Passport,"refrigerantecine",3,false)
                vRP._GenerateItem(Passport,"sodacine",3,false)
                vRP._GenerateItem(Passport,"chocolatecine",3,false)
                vRP._GenerateItem(Passport,"pizzacine",3,false)
                vRP._GenerateItem(Passport,"hotdogcine",3,false)
            end
        end, "item")
	end,

	-------------------------------------------------------------------------------------------------------
	--- Coffee Shop
	-------------------------------------------------------------------------------------------------------
	["bubbletea"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@beer@female@idle_a","idle_a","dreamsstore_bubble",49,28422,-0.00977,0.0,0.0439,0.0,0.0,-134.83)
		CreateScheduler(Passport, 7000, function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._UpgradeThirst(Passport,50)
			end
		end, "item")
	end,
	["capuccino"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@beer@female@idle_a","idle_a","dreamsstore_capuccino",49,28422,-0.01346,0.00102,0.08552,-8.25,1.897,-133.62)
		CreateScheduler(Passport, 7000, function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._UpgradeThirst(Passport,50)
			end
		end, "item")
	end,
	["chocolatequente"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@beer@female@idle_a","idle_a","dreamsstore_chocolate",49,28422,-0.01271,-0.00304,0.08196,0.0,19.867,-141.79)
		CreateScheduler(Passport, 7000, function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._UpgradeThirst(Passport,50)
			end
		end, "item")
	end,
	["sorvetedepretzel"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@beer@female@idle_a","idle_a","dreamsstore_bsorvete",49,28422,-0.01271,-0.00304,0.08196,0.0,19.867,-141.79)
		CreateScheduler(Passport, 7000, function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._UpgradeThirst(Passport,50)
			end
		end, "item")
	end,
	["paodequeijo"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"anim@scripted@island@special_peds@pavel@hs4_pavel_ig5_caviar_p1","base_idle","dreamsstore_queijo",49,60309,0.0,0.0,0.0,116.19,-28.52,84.50)
		vRPC._CreateObjects(source,"","","dreamsstore_garfo",49,28422,-0.00313,0.00261,0.01055,0.0,0.0,-94.06)
		CreateScheduler(Passport, 7000, function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._UpgradeHunger(Passport,50)
			end
		end, "item")
	end,
	["croissant"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"amb@code_human_wander_eating_donut@female@idle_a","idle_c","dreamsstore_croissant",49,28422,-0.05075,0.01011,0.01824,20.07,-10.31,128.32)
		CreateScheduler(Passport, 7000, function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._UpgradeHunger(Passport,50)
			end
		end, "item")
	end,
	["tortadelimao"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"anim@scripted@island@special_peds@pavel@hs4_pavel_ig5_caviar_p1","base_idle","dreamsstore_torta",49,60309,-0.00714,0.0,0.02173,0.0,0.0,84.38)
		vRPC._CreateObjects(source,"","","dreamsstore_garfo",49,28422,-0.00313,0.00261,0.01055,0.0,0.0,-94.06)
		CreateScheduler(Passport, 7000, function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._UpgradeHunger(Passport,50)
			end
		end, "item")
	end,
	["pretzels"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"amb@code_human_wander_eating_donut@male@idle_a","idle_c","dreamsstore_pretzels",49,28422,0.01175,-0.03687,-0.02025,-3.14,62.45,170.66)
		CreateScheduler(Passport, 7000, function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._UpgradeHunger(Passport,50)
			end
		end, "item")
	end,

	  -- Combos Coffeeshop
		["combopcoffeeshop"] = function(source,Passport,Amount,Slot,Full,Item,Split)
			vRPC._AnimActive(source)
			Active[Passport] = os.time() + 7
			Player(source)["state"]["Buttons"] = true
			TriggerClientEvent("inventory:Close",source)
			TriggerClientEvent("Progress",source,"Abrindo",7000)
			vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)
	
					CreateScheduler(Passport, 7000, function()
							Active[Passport] = nil
							vRPC._stopAnim(source,false)
							Player(source)["state"]["Buttons"] = false
	
							if vRP.TakeItem(Passport,Full,1,true,Slot) then
									vRP._GenerateItem(Passport,"bubbletea",1,false)
									vRP._GenerateItem(Passport,"chocolatequente",1,false)
									vRP._GenerateItem(Passport,"capuccino",1,false)
									vRP._GenerateItem(Passport,"paodequeijo",1,false)
									vRP._GenerateItem(Passport,"tortadelimao",1,false)
									vRP._GenerateItem(Passport,"pretzels",1,false)
							end
					end, "item")
		end,
		
		["combomcoffeeshop"] = function(source,Passport,Amount,Slot,Full,Item,Split)
			vRPC._AnimActive(source)
			Active[Passport] = os.time() + 7
			Player(source)["state"]["Buttons"] = true
			TriggerClientEvent("inventory:Close",source)
			TriggerClientEvent("Progress",source,"Abrindo",7000)
			vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)
	
					CreateScheduler(Passport, 7000, function()
							Active[Passport] = nil
							vRPC._stopAnim(source,false)
							Player(source)["state"]["Buttons"] = false
	
							if vRP.TakeItem(Passport,Full,1,true,Slot) then
								vRP._GenerateItem(Passport,"bubbletea",2,false)
								vRP._GenerateItem(Passport,"chocolatequente",2,false)
								vRP._GenerateItem(Passport,"capuccino",2,false)
								vRP._GenerateItem(Passport,"paodequeijo",2,false)
								vRP._GenerateItem(Passport,"tortadelimao",2,false)
								vRP._GenerateItem(Passport,"pretzels",2,false)
							end
					end, "item")
		end,
		
		["combogcoffeeshop"] = function(source,Passport,Amount,Slot,Full,Item,Split)
				vRPC._AnimActive(source)
				Active[Passport] = os.time() + 7
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("inventory:Close",source)
				TriggerClientEvent("Progress",source,"Abrindo",7000)
				vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)
		
						CreateScheduler(Passport, 7000, function()
								Active[Passport] = nil
								vRPC._stopAnim(source,false)
								Player(source)["state"]["Buttons"] = false
		
								if vRP.TakeItem(Passport,Full,1,true,Slot) then
									vRP._GenerateItem(Passport,"bubbletea",3,false)
									vRP._GenerateItem(Passport,"chocolatequente",3,false)
									vRP._GenerateItem(Passport,"capuccino",3,false)
									vRP._GenerateItem(Passport,"paodequeijo",3,false)
									vRP._GenerateItem(Passport,"tortadelimao",3,false)
									vRP._GenerateItem(Passport,"pretzels",3,false)
								end
						end, "item")
		end,
	
    -- Combos Vanilla
	["combopvanilla"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"camaraoempanado",1,false)
                vRP._GenerateItem(Passport,"tabuadefrios",1,false)
                vRP._GenerateItem(Passport,"pudim",1,false)
                vRP._GenerateItem(Passport,"frozenb",1,false)
                vRP._GenerateItem(Passport,"refrigerantevanilla",1,false)
                vRP._GenerateItem(Passport,"sucodeabacaxi",1,false)
            end
        end, "item")
	end,
	["combomvanilla"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"camaraoempanado",2,false)
                vRP._GenerateItem(Passport,"tabuadefrios",2,false)
                vRP._GenerateItem(Passport,"pudim",2,false)
                vRP._GenerateItem(Passport,"frozenb",2,false)
                vRP._GenerateItem(Passport,"refrigerantevanilla",2,false)
                vRP._GenerateItem(Passport,"sucodeabacaxi",2,false)
            end
        end, "item")
	end,
	["combogvanilla"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"camaraoempanado",3,false)
                vRP._GenerateItem(Passport,"tabuadefrios",3,false)
                vRP._GenerateItem(Passport,"pudim",3,false)
                vRP._GenerateItem(Passport,"frozenb",3,false)
                vRP._GenerateItem(Passport,"refrigerantevanilla",3,false)
                vRP._GenerateItem(Passport,"sucodeabacaxi",3,false)
            end
        end, "item")
	end,	
    -- Combos Paradise
	["combopparadise"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"milhocozido",1,false)
                vRP._GenerateItem(Passport,"saladadefrutas",1,false)
                vRP._GenerateItem(Passport,"pasteldecarne",1,false)
                vRP._GenerateItem(Passport,"cocalitrao",1,false)
                vRP._GenerateItem(Passport,"aguadecoco",1,false)
                vRP._GenerateItem(Passport,"caldodecana",1,false)
            end
        end, "item")
	end,
	["combomparadise"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"milhocozido",2,false)
                vRP._GenerateItem(Passport,"saladadefrutas",2,false)
                vRP._GenerateItem(Passport,"pasteldecarne",2,false)
                vRP._GenerateItem(Passport,"cocalitrao",2,false)
                vRP._GenerateItem(Passport,"aguadecoco",2,false)
                vRP._GenerateItem(Passport,"caldodecana",2,false)
            end
        end, "item")
	end,
	["combogparadise"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"milhocozido",3,false)
                vRP._GenerateItem(Passport,"saladadefrutas",3,false)
                vRP._GenerateItem(Passport,"pasteldecarne",3,false)
                vRP._GenerateItem(Passport,"cocalitrao",3,false)
                vRP._GenerateItem(Passport,"aguadecoco",3,false)
                vRP._GenerateItem(Passport,"caldodecana",3,false)
            end
        end, "item")
	end,

	

	["boxpuccaegaru"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonName = ""
				local wonQty = 1

				if lucky > 98 then
					wonItem = "pucca"
					wonName = "Pucca"
				elseif lucky > 73 then
					wonItem = "garu"
					wonName = "Garu"
				elseif lucky > 49 then
					wonItem = "blackcat"
					wonName = "Black Cat"
				elseif lucky > 25 then
					wonItem = "chinesedragon"
					wonName = "Dragão Chinês"
				else
					wonItem = "luckycat"
					wonName = "Lucky Cat"
				end

				local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)
				if success then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxcomotreinarseudragao"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonName = ""
				local wonQty = 1

				if lucky <= 2 then
					wonItem = "banguela"
					wonName = "Banguela"
				elseif lucky <= 15 then
					wonItem = "tempestade"
					wonName = "Tempestade"
				elseif lucky <= 35 then
					wonItem = "astrid"
					wonName = "Astrid"
				elseif lucky <= 60 then
					wonItem = "soluco"
					wonName = "Soluço"
				else
					wonItem = "furiadaluz"
					wonName = "Fúria da Luz"
				end

				local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)
				if success then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxdiabinhos"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonName = ""
				local wonQty = 1

				if lucky > 97 then
					wonItem = "devil1"
					wonName = "Diabinho 1"
				elseif lucky > 73 then
					wonItem = "devil2"
					wonName = "Diabinho 2"
				elseif lucky > 49 then
					wonItem = "devil3"
					wonName = "Diabinho 3"
				elseif lucky > 25 then
					wonItem = "devil4"
					wonName = "Diabinho 4"
				else
					wonItem = "devil5"
					wonName = "Diabinho 5"
				end

				local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)
				if success then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxscoobydoo"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonName = ""
				local wonQty = 1

				if lucky > 98 then
					wonItem = "scoobyloo"
					wonName = "Scooby"
				elseif lucky > 73 then
					wonItem = "salsicha"
					wonName = "Salsicha"
				elseif lucky > 49 then
					wonItem = "velma"
					wonName = "Velma"
				elseif lucky > 25 then
					wonItem = "daphne"
					wonName = "Daphne"
				else
					wonItem = "fred"
					wonName = "Fred"
				end

				local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)
				if success then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxcoelhinhos"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonName = ""
				local wonQty = 1

				if lucky > 96 then
					wonItem = "coelho1"
					wonName = "Coelho 1"
				elseif lucky > 73 then
					wonItem = "coelho2"
					wonName = "Coelho 2"
				elseif lucky > 49 then
					wonItem = "coelho3"
					wonName = "Coelho 3"
				elseif lucky > 25 then
					wonItem = "coelho4"
					wonName = "Coelho 4"
				else
					wonItem = "coelho5"
					wonName = "Coelho 5"
				end

				local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)
				if success then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxmylittlepony"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonName = ""
				local wonQty = 1

				if lucky > 96 then
					wonItem = "twilight"
					wonName = "Twilight Sparkle"
				elseif lucky > 73 then
					wonItem = "rainbowdash"
					wonName = "Rainbow Dash"
				elseif lucky > 49 then
					wonItem = "fluttershy"
					wonName = "Fluttershy"
				elseif lucky > 25 then
					wonItem = "pinkie"
					wonName = "Pinkie Pie"
				else
					wonItem = "applejack"
					wonName = "Applejack"
				end

				local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)
				if success then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxscoobyloo"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonName = ""
				local wonQty = 1

				if lucky > 98 then
					wonItem = "2scoobyloo"
					wonName = "Scooby"
				elseif lucky > 73 then
					wonItem = "2salsisha"
					wonName = "Salsicha"
				elseif lucky > 49 then
					wonItem = "2velma"
					wonName = "Velma"
				elseif lucky > 25 then
					wonItem = "2daphne"
					wonName = "Daphne"
				else
					wonItem = "2fred"
					wonName = "Fred"
				end

				local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)
				if success then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxhazbinhotel"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonName = ""
				local wonQty = 1

				if lucky > 98 then
					wonItem = "vks_nifty"
					wonName = "Nifty"
				elseif lucky > 77 then
					wonItem = "vks_charlie"
					wonName = "Charlie"
				elseif lucky > 57 then
					wonItem = "vks_angel"
					wonName = "Angel"
				elseif lucky > 37 then
					wonItem = "vks_husk"
					wonName = "Husk"
				else
					wonItem = "vks_lulu"
					wonName = "Lulu"
				end

				local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)
				if success then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxquartetofantastico"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonName = ""
				local wonQty = 1

				if lucky > 98 then
					wonItem = "surfistaprateado"
					wonName = "Surfista Prateado"
				elseif lucky > 78 then
					wonItem = "otocha"
					wonName = "O Tocha"
				elseif lucky > 58 then
					wonItem = "homemelastico"
					wonName = "Homem Elástico"
				elseif lucky > 38 then
					wonItem = "mulherinvisivel"
					wonName = "Mulher Invisível"
				else
					wonItem = "ocoisa"
					wonName = "O Coisa"
				end

				local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)
				if success then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxsimpsions"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonName = ""
				local wonQty = 1

				if lucky > 98 then
					wonItem = "homer"
					wonName = "Homer"
				elseif lucky > 73 then
					wonItem = "marge"
					wonName = "Marge"
				elseif lucky > 49 then
					wonItem = "bart"
					wonName = "Bart"
				elseif lucky > 25 then
					wonItem = "lisa"
					wonName = "Lisa"
				else
					wonItem = "maggie"
					wonName = "Maggie"
				end

				local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)
				if success then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxsnoopy"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonName = ""
				local wonQty = 1

				if lucky > 98 then
					wonItem = "snoopy"
					wonName = "Snoopy"
				elseif lucky > 73 then
					wonItem = "charliebrow"
					wonName = "Charlie Brow"
				elseif lucky > 49 then
					wonItem = "linus"
					wonName = "Linus"
				elseif lucky > 25 then
					wonItem = "lucy"
					wonName = "Lucy"
				else
					wonItem = "woodstock"
					wonName = "Woodstock"
				end

				local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)
				if success then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxdivertidamente"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonName = ""
				local wonQty = 1

				if lucky > 98 then
					wonItem = "joy"
					wonName = "Joy"
				elseif lucky > 73 then
					wonItem = "anger"
					wonName = "Anger"
				elseif lucky > 49 then
					wonItem = "disgust"
					wonName = "Disgust"
				elseif lucky > 25 then
					wonItem = "fear"
					wonName = "Fear"
				else
					wonItem = "sadness"
					wonName = "Sadness"
				end

				local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)
				if success then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxnemo"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonName = ""
				local wonQty = 1

				if lucky > 98 then
					wonItem = "nemo"
					wonName = "Nemo"
				elseif lucky > 73 then
					wonItem = "dory"
					wonName = "Dory"
				elseif lucky > 49 then
					wonItem = "marlin"
					wonName = "Marlin"
				elseif lucky > 25 then
					wonItem = "squirt"
					wonName = "Squirt"
				else
					wonItem = "bruce"
					wonName = "Bruce"
				end

				local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)
				if success then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxvogais"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonName = ""
				local wonQty = 1

				if lucky > 98 then
					wonItem = "alphabeta"
					wonName = "Alphabet School A"
				elseif lucky > 73 then
					wonItem = "alphabete"
					wonName = "Alphabet School E"
				elseif lucky > 49 then
					wonItem = "alphabeti"
					wonName = "Alphabet School I"
				elseif lucky > 25 then
					wonItem = "alphabeto"
					wonName = "Alphabet School O"
				else
					wonItem = "alphabetu"
					wonName = "Alphabet School U"
				end

				local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)
				if success then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxby"] = function(source, Passport, Amount, Slot, Full, Item, Split)
			Active[Passport] = os.time() + 3
			Player(source)["state"]["Buttons"] = true
			TriggerClientEvent("inventory:Close", source)
			TriggerClientEvent("Progress", source, "Abrindo box", 3000)
			vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

			CreateScheduler(Passport, 3000, function()
				Active[Passport] = nil
				Player(source)["state"]["Buttons"] = false
				vRPC._stopAnim(source, false)

				if vRP.TakeItem(Passport, Full, 1, true, Slot) then
					local lucky = math.random(100)
					local wonItem = nil
					local wonName = ""
					local wonQty = 1

					if lucky > 98 then
						wonItem = "tyrone"
						wonName = "Tyrone"
					elseif lucky > 73 then
						wonItem = "austin"
						wonName = "Austin"
					elseif lucky > 49 then
						wonItem = "pablo"
						wonName = "Pablo"
					elseif lucky > 25 then
						wonItem = "tasha"
						wonName = "Tasha"
					else
						wonItem = "uniqua"
						wonName = "Uniqua"
					end

					local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)
					if success then
						TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>, confira seu painel de coleções.', 5000)
					else
						TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
						vRP._GenerateItem(Passport, Full, 1, false)
					end
				end
			end, "item")
	end,

	["boxbahamas"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonName = ""
				local wonQty = 1

				if lucky > 94 then 
					wonItem = "bahamas_coragem"
					wonName = "Coragem, o Cão Covarde"
				elseif lucky > 47 then 
					wonItem = "bahamas_stitch"
					wonName = "Stitch"
				else 
					wonItem = "bahamas_angel"
					wonName = "Angel"
				end

				local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)
				if success then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
end,

	["boxhpsul"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonName = ""
				local wonQty = 1

			if lucky > 98 then
				wonItem = "doutorpinguim"
				wonName = "Doutor Pinguim"
			elseif lucky > 85 then
				wonItem = "hospital3"
				wonName = "Hospital 3"
			elseif lucky > 70 then
				wonItem = "doutorcapivara"
				wonName = "Doutor Capivara"
			elseif lucky > 55 then
				wonItem = "hospital"
				wonName = "Hospital"
			elseif lucky > 40 then
				wonItem = "doutorgirafa"
				wonName = "Doutora Girafa"
			else
				wonItem = "hospital2"
				wonName = "Hospital 2"
			end

				local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)
				if success then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,

	["boxjornal"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo box", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lucky = math.random(100)
				local wonItem = nil
				local wonName = ""
				local wonQty = 1

				if lucky > 98 then
					wonItem = "tvsoul"
					wonName = "TV Soul"
				elseif lucky > 49 then
					wonItem = "louislane"
					wonName = "Louis Lane"
				else
					wonItem = "clarkkent"
					wonName = "Clark Kent"
				end

				local success = exports['dn_collections']:GiveCollectionItem(Passport, wonItem, wonQty)
				if success then
					TriggerClientEvent('Notify', source, 'sucesso', 'Você ganhou 1x <b>' .. wonName .. '</b>, confira seu painel de coleções.', 5000)
				else
					TriggerClientEvent('Notify', source, 'negado', 'Erro ao entregar o item da box.', 5000)
					vRP._GenerateItem(Passport, Full, 1, false)
				end
			end
		end, "item")
	end,
	
	["combopminichefs"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"nesquik",1,false)
                vRP._GenerateItem(Passport,"sucodeuva",1,false)
                vRP._GenerateItem(Passport,"sucodemaca",1,false)
                vRP._GenerateItem(Passport,"biscoitodemorango",1,false)
                vRP._GenerateItem(Passport,"algodaodoce",1,false)
                vRP._GenerateItem(Passport,"bolodechocolate",1,false)
            end
        end, "item")
	end,
	["combomminichefs"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"nesquik",2,false)
                vRP._GenerateItem(Passport,"sucodeuva",2,false)
                vRP._GenerateItem(Passport,"sucodemaca",2,false)
                vRP._GenerateItem(Passport,"biscoitodemorango",2,false)
                vRP._GenerateItem(Passport,"algodaodoce",2,false)
                vRP._GenerateItem(Passport,"bolodechocolate",2,false)
            end
        end, "item")
	end,
	["combogminichefs"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"nesquik",3,false)
                vRP._GenerateItem(Passport,"sucodeuva",3,false)
                vRP._GenerateItem(Passport,"sucodemaca",3,false)
                vRP._GenerateItem(Passport,"biscoitodemorango",3,false)
                vRP._GenerateItem(Passport,"algodaodoce",3,false)
                vRP._GenerateItem(Passport,"bolodechocolate",3,false)
            end
        end, "item")
	end,
	
    -- Combos Cinesoul
	["combopcine"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"refrigerantecine",1,false)
                vRP._GenerateItem(Passport,"milkshakeccine",1,false)
                vRP._GenerateItem(Passport,"milkshakemcine",1,false)
                vRP._GenerateItem(Passport,"pipocacine",1,false)
                vRP._GenerateItem(Passport,"churroscine",1,false)
                vRP._GenerateItem(Passport,"chocolatecine",1,false)
            end
        end, "item")
	end,

	["combomcine"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"refrigerantecine",2,false)
                vRP._GenerateItem(Passport,"milkshakeccine",2,false)
                vRP._GenerateItem(Passport,"milkshakemcine",2,false)
                vRP._GenerateItem(Passport,"pipocacine",2,false)
                vRP._GenerateItem(Passport,"churroscine",2,false)
                vRP._GenerateItem(Passport,"chocolatecine",2,false)
            end
        end, "item")
	end,

	["combogcine"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"refrigerantecine",3,false)
                vRP._GenerateItem(Passport,"milkshakeccine",3,false)
                vRP._GenerateItem(Passport,"milkshakemcine",3,false)
                vRP._GenerateItem(Passport,"pipocacine",3,false)
                vRP._GenerateItem(Passport,"churroscine",3,false)
                vRP._GenerateItem(Passport,"chocolatecine",3,false)
            end
        end, "item")
	end,
	-------------------------------------------------------------------------------------------------------
	--- COMIDAS UWUCAFE 
	-------------------------------------------------------------------------------------------------------
	["miauzinhoquente"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)

		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_mistoquenteUwU",49,18905,0.13,0.05,0.00,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["coximiau"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)

		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_coxinhaUwU",49,18905,0.13,0.05,0.02,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["miaunuts"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_donutsUwU",49,18905,0.13,0.05,0.02,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["gelatomiau"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)

		vRPC._CreateObjects(source,"","","LV_colherUwU",49,28422,0.0,0.0,0.0,0.0,0.0,0.0)
		
		vRPC._CreateObjects(source,"anim@scripted@island@special_peds@pavel@hs4_pavel_ig5_caviar_p1","base_idle","LV_sorveteUwU",49,60309,-0.05,0.0,0.01,0.0,0.0,-153.79)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["patitacake"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)

		vRPC._CreateObjects(source,"anim@scripted@island@special_peds@pavel@hs4_pavel_ig5_caviar_p1","base_idle","LV_boloUwU",49,60309,0.01,0.0,-0.03,0.0,0.0,-108.4)

		vRPC._CreateObjects(source,"anim@scripted@island@special_peds@pavel@hs4_pavel_ig5_caviar_p1","base_idle","LV_colherUwU",49,28422,0.0,0.0,0.0,0.0,0.0,0.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil

            vRPC._Destroy(source,"one")
            
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	-------------------------------------------------------------------------------------------------------
	--- BEBIDAS UWUCAFE 
	-------------------------------------------------------------------------------------------------------
	["milkshake"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_milkshakeUwU",49,28422,0.0,0.0,-0.03,0.0,0.0,-66.43)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["achocolatado"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_achocolatadoUwU",49,28422,0.01,0.0,-0.05,0.0,0.0,0.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["refrigeranteuwu"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_refrigerante_SoulUwU",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["cafe"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_cafe_SoulUwU",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["cafetarot"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@beer@male@idle_a","idle_a","coffe_toret",49,28422,0.0,0.0,0.0,4.3,1.1,0.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,25)
            end
        end, "item")
	end,

	["sucodelaranja"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_sucodelaranjaUwU",49,28422,0.01,0.0,-0.05,0.0,0.0,-59.15)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	-------------------------------------------------------------------------------------------------------
	--- COMIDAS VANILLA
	-------------------------------------------------------------------------------------------------------
	["camaraoempanado"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_camaraoVanilla",49,18905,0.13,0.05,0.00,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["tabuadefrios"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"anim@scripted@island@special_peds@pavel@hs4_pavel_ig5_caviar_p1","base_idle","LV_tabuadefrios",49,60309,0.01,0.0,-0.03,0.0,0.0,-108.4)
		vRPC._CreateObjects(source,"","","LV_garfoVanilla",49,28422,0.0,0.0,0.0,0.0,0.0,0.0)		

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["bruschetta"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"anim@scripted@island@special_peds@pavel@hs4_pavel_ig5_caviar_p1","base_idle","LV_bruschettaVanilla",49,60309,0.01,0.0,-0.03,0.0,0.0,-108.4)
		vRPC._CreateObjects(source,"","","LV_garfobranco",49,28422,0.0,0.0,0.0,0.0,0.0,0.0)
		

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false
            
            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["salame"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"anim@scripted@island@special_peds@pavel@hs4_pavel_ig5_caviar_p1","base_idle","LV_salameVanilla",49,60309,0.01,0.0,-0.03,0.0,0.0,-108.4)
		vRPC._CreateObjects(source,"","","LV_garfobranco",49,28422,0.0,0.0,0.0,0.0,0.0,0.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["pudim"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"anim@scripted@island@special_peds@pavel@hs4_pavel_ig5_caviar_p1","base_idle","LV_pudimVanilla",49,60309,0.01,0.0,-0.03,0.0,0.0,-108.4)
		vRPC._CreateObjects(source,"","","LV_colherUwU",49,28422,0.0,0.0,0.0,0.0,0.0,0.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["crepiroca"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","prop_penischocolate_ajna",49,18905,0.13,0.05,0.02,120.59,-30.03,158.88)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["crepepeca"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","prop_vaginachocolate_ajna",49,18905,0.13,0.05,0.02,120.59,-30.03,158.88)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	-------------------------------------------------------------------------------------------------------
	--- BEBIDAS VANILLA
	-------------------------------------------------------------------------------------------------------
	["aguasaborizada"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_aguasaborizada_SoulVanilla",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["refrigerantevanilla"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_refrigerante_SoulVanilla",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["sucodeabacaxi"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_sucodeabacaxi",49,28422,0.01,0.0,-0.05,0.0,0.0,36.4)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["sucodemelancia"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_sucodemelancia",49,28422,0.01,0.0,-0.05,0.0,0.0,0.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["frozenb"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_frozenVanilla",49,28422,0.01,0.0,-0.05,0.0,0.0,0.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	-------------------------------------------------------------------------------------------------------
	--- BEBIDAS CAPIVARA
	-------------------------------------------------------------------------------------------------------
	["refrigeranteborbu"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_refrigerante_SoulCapirava",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["capifruta"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_smoothiecapybara",49,28422,0.01,0.0,-0.05,0.0,0.0,-81.08)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["tocageladinha"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_sucodegraviola",49,28422,0.01,0.0,-0.05,0.0,0.0,0.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["capishake"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_Milkshake_SoulCapybara",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["capink"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_pinklemonade",49,28422,0.01,0.0,-0.05,0.0,0.0,0.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,
	-------------------------------------------------------------------------------------------------------
	--- COMIDAS CAPIVARA
	-------------------------------------------------------------------------------------------------------
	["capiburguer"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_hamburguer",49,18905,0.13,0.05,0.00,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["capihotdog"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_hotdog",49,18905,0.13,0.05,0.00,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["aneizinhosdacapi"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_orion",49,18905,0.13,0.05,0.00,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["macarrons"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_macarrons",49,18905,0.13,0.05,0.00,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["capicroc"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_frango",49,18905,0.13,0.05,0.00,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,
	-------------------------------------------------------------------------------------------------------
	--- COMIDAS PARADISE
	-------------------------------------------------------------------------------------------------------
	["milhocozido"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","milho_paradise_by_joao",49,18905,0.13,0.05,0.02,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["sanduichevegano"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"amb@code_human_wander_eating_donut@male@idle_a","idle_c","sanduichenatural_paradise_by_joao",49,28422,0.0,0.0,0.0,0.0,0.0,0.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["pasteldecarne"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","pastel_paradise_by_joao",49,18905,0.13,0.05,0.02,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["saladadefrutas"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"propsanimations@joao","comendo_clip","saladadefrutas_paradise_by_joao",49,60309,0.05,0.00,0.05,0.00,0.00,0.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["feijoadadajoana"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"propsanimations@joao","comendo_clip","feijoada_paradise_by_joao",49,60309,0.05,0.00,0.05,0.00,0.00,0.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,
	-------------------------------------------------------------------------------------------------------
	--- BEBIDAS PARADISE
	-------------------------------------------------------------------------------------------------------
	["cocalitrao"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@beer@female@idle_a","idle_a","cocacola_paradise_by_joao",49,28422,0.0,0.0,0.0,0.0,0.0,0.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["aguadecoco"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@beer@female@idle_a","idle_b","aguadecoco_paradise_by_joao",49,28422,0.0,0.0,0.0,0.0,0.0,0.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["caldodecana"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"propsanimations@joao","tomando_clip","caldodecana_paradise_by_joao",49,28422,0.07,0.03,-0.05,-100.0,-180.0,30.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["icekoch"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@code_human_wander_drinking@female@base","static","icecream_paradise_by_joao",49,28422,0.0,0.0,0.1,-180.0,-180.0,30.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["suzukidrink"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"propsanimations@joao","tomando_clip","pinacolada_paradise_by_joao",49,28422,0.1,0.1,-0.02,-100.0,180.0,30.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,
	-------------------------------------------------------------------------------------------------------
	--- COMIDAS BAKESHOP
	-------------------------------------------------------------------------------------------------------
	["picoledechocolate"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","BGDchanel_magnum",49,60309,0.01,-0.02,-0.02,0.0,-97.5,50.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["brownierosa"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_brownie_SoulBakeShop",49,18905,0.13,0.05,0.00,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["cupcakedemorango"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_cupcake_SoulBakeShop",49,18905,0.13,0.05,0.00,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["sorvetedebaunilha"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","bag_sorvete",49,60309,0.08,0.0,0.0,0.0,-100.0,50.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["dango"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_dango_SoulBakeShop",49,18905,0.13,0.05,0.00,-22.74,0.0,-21.82)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,
	-------------------------------------------------------------------------------------------------------
	--- YUMMY
	-------------------------------------------------------------------------------------------------------
	["combopyummy"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

				CreateScheduler(Passport, 7000, function()
						Active[Passport] = nil
						vRPC._stopAnim(source,false)
						Player(source)["state"]["Buttons"] = false

						if vRP.TakeItem(Passport,Full,1,true,Slot) then
								vRP._GenerateItem(Passport,"sorvetedechocolate",1,false)
								vRP._GenerateItem(Passport,"sorvetedemorango",1,false)
								vRP._GenerateItem(Passport,"sorvetedemaracuja",1,false)
								vRP._GenerateItem(Passport,"picoledetuttifrutti",1,false)
								vRP._GenerateItem(Passport,"picoledelimao",1,false)
								vRP._GenerateItem(Passport,"picoledeuva",1,false)
						end
				end, "item")
	end,

	["combomyummy"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

				CreateScheduler(Passport, 7000, function()
						Active[Passport] = nil
						vRPC._stopAnim(source,false)
						Player(source)["state"]["Buttons"] = false

						if vRP.TakeItem(Passport,Full,1,true,Slot) then
								vRP._GenerateItem(Passport,"sorvetedechocolate",2,false)
								vRP._GenerateItem(Passport,"sorvetedemorango",2,false)
								vRP._GenerateItem(Passport,"sorvetedemaracuja",2,false)
								vRP._GenerateItem(Passport,"picoledetuttifrutti",2,false)
								vRP._GenerateItem(Passport,"picoledelimao",2,false)
								vRP._GenerateItem(Passport,"picoledeuva",2,false)
						end
				end, "item")
	end,

	["combogyummy"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

				CreateScheduler(Passport, 7000, function()
						Active[Passport] = nil
						vRPC._stopAnim(source,false)
						Player(source)["state"]["Buttons"] = false

						if vRP.TakeItem(Passport,Full,1,true,Slot) then
								vRP._GenerateItem(Passport,"sorvetedechocolate",3,false)
								vRP._GenerateItem(Passport,"sorvetedemorango",3,false)
								vRP._GenerateItem(Passport,"sorvetedemaracuja",3,false)
								vRP._GenerateItem(Passport,"picoledetuttifrutti",3,false)
								vRP._GenerateItem(Passport,"picoledelimao",3,false)
								vRP._GenerateItem(Passport,"picoledeuva",3,false)
						end
				end, "item")
	end,

	["sorvetedechocolate"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_icecreamchocolate",49,18905,0.12,0.0,0.02,-12.74,16.0,-22.0)
        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false
            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,
	["sorvetedemorango"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_icecreammorango",49,18905,0.12,0.0,0.02,-12.74,16.0,-22.0)
        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false
            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,
	["sorvetedebaunilhayummy"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_icecreambaunilha",49,18905,0.12,0.0,0.02,-12.74,16.0,-22.0)
        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false
            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,
	["sorvetedementa"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_icecreammenta",49,18905,0.12,0.0,0.02,-12.74,16.0,-22.0)
        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false
            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,
	["sorvetedemaracuja"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_icecreammaracuja",49,18905,0.12,0.0,0.02,-12.74,16.0,-22.0)
        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false
            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,
	["picoledeblueberry"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_picoleblueberry",49,18905,0.12,0.0,0.02,-12.74,16.0,-22.0)
        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false
            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,
	["picoledeuva"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_picoleuva",49,18905,0.12,0.0,0.02,-12.74,16.0,-22.0)
        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false
            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,
	["picoledelimao"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_picolelimao",49,18905,0.12,0.0,0.02,-12.74,16.0,-22.0)
        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false
            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,
	["picoledetuttifrutti"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_picoletuttifrutti",49,18905,0.12,0.0,0.02,-12.74,16.0,-22.0)
        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false
            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,
	["picoledelaranja"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_picolelaranja",49,18905,0.12,0.0,0.02,-12.74,16.0,-22.0)
        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false
            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,
	-------------------------------------------------------------------------------------------------------
	--- BEBIDAS BAKESHOP
	-------------------------------------------------------------------------------------------------------
	["refrigerantedeuva"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_refrigeranteuva_SoulBakeShop",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["refrigerantebake"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_refrigerante_SoulBakeShop",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["iogurtedemorango"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_iogurte_SoulBakeShop",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["frapedemorango"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@beer@male@idle_a","idle_a","gnd_milkshake_morango",49,28422,0.0,0.0,0.0,0.0,0.0,0.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["sodademorango"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_sodamorango_SoulBakeShop",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,
	-------------------------------------------------------------------------------------------------------
	--- COMIDAS CINESOUL
	-------------------------------------------------------------------------------------------------------
	["refrigerantecine"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_refrigerante_SoulCineSoul",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["sodacine"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_soda_SoulCineSoul",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["milkshakeccine"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_milkshakechocolate_SoulCineSoul",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["milkshakemcine"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_milkshakemorango_SoulCineSoul",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["milkshakebcine"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_milkshakebaunilha_SoulCineSoul",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,
	-------------------------------------------------------------------------------------------------------
	--- COMIDAS CINESOUL
	-------------------------------------------------------------------------------------------------------
	["pipocacine"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_pipoca_SoulCineSoul",49,18905,0.13,0.05,0.00,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["churroscine"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_churros_SoulCinesoul",49,18905,0.13,0.05,0.00,-22.74,0.0,-21.82)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["hotdog"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_hotdog",49,18905,0.13,0.05,0.00,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,20)
            end
        end, "item")
	end,

	["hotdogcine"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_hotdog",49,18905,0.13,0.05,0.00,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["pizzacine"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_pizza_SoulCineSoul",49,18905,0.13,0.05,0.00,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["pizzacalabresa"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_pizza_SoulCineSoul",49,18905,0.13,0.05,0.00,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["chocolatecine"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_chocolate_SoulCineSoul",49,18905,0.13,0.05,0.00,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["chocolate"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_chocolate_SoulCineSoul",49,18905,0.13,0.05,0.00,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,
	-------------------------------------------------------------------------------------------------------
	--- COMIDAS MINICHEFS
	-------------------------------------------------------------------------------------------------------
	["biscoitodemorango"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_biscoitodemorango_SoulMiniChefs",49,18905,0.13,0.05,0.00,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["algodaodoce"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_algodaodoce_SoulMiniChefs",49,18905,0.13,0.05,0.00,-22.74,0.0,-21.82)
		
        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,
	
	["cupcake"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_cupcake_SoulMiniChefs",49,18905,0.13,0.05,0.00,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["cookie"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_cookie_SoulMiniChefs",49,18905,0.13,0.05,0.00,-50.0,16.0,60.0)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,

	["bolodechocolate"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"anim@scripted@island@special_peds@pavel@hs4_pavel_ig5_caviar_p1","base_idle","LV_bolodechocolate_SoulMiniChefs",49,60309,0.01,0.0,-0.03,0.0,0.0,-108.4)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
            end
        end, "item")
	end,
	-------------------------------------------------------------------------------------------------------
	--- BEBIDAS MINICHEFS
	-------------------------------------------------------------------------------------------------------
	["sucodeuva"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_sucouva_SoulMiniChefs",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["nesquik"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_nesquik_SoulMiniChefs",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["sucodemaca"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_sucomaca_SoulMiniChefs",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["sucodemirtilo"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_sucomirtilo_SoulMiniChefs",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,

	["sucodefrutas"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@coffee@male@idle_a","idle_c","LV_sucodefrutas_SoulMiniChefs",49,28422,0.0,0.0,0.0,0.0,0.0,-160.16)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,
	-------------------------------------------------------------------------------------------------------
	--- ITENS CLUBINHO
	-------------------------------------------------------------------------------------------------------
	["mamadeira"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		local ped = GetPlayerPed(source)
		local model = GetEntityModel(ped)

		if model == GetHashKey("mp_m_freemode_01") or model == GetHashKey("mp_f_freemode_01") then
			TriggerClientEvent("Notify",source,"negado","Você é muito velho para usar mamadeira!",5000)
			return
		end

		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",7000)
		vRPC._CreateObjects(source,"mp_player_intdrink","loop_bottle","LV_mamadeira",49,60309,0.11,0.00,-0.02,3.5690,4.6611,115.57)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,50)
                vRP._UpgradeThirst(Passport,50)
            end
        end, "item")
	end,
	
	["pirulito"] = function(source,Passport,Amount,Slot,Full,Item,Split)

		local TimeUseOne, TimeUseTwo = 10, 10000

		-- for _,Table in pairs(GetGroup) do
		-- 	if vRP.HasGroup(Passport,Table["Group"]) then
		-- 		TimeUseOne = TimeUseOne / 2
		-- 		TimeUseTwo = TimeUseTwo / 2
		-- 	end
		-- end

		vRPC._AnimActive(source)
		Active[Passport] = os.time() + parseInt(TimeUseOne)
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",parseInt(TimeUseTwo))
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","LV_pirulito_SoulClubinho",49,18905,0.13,0.05,0.00,-22.74,0.0,-21.82)

        CreateScheduler(Passport, TimeUseTwo, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
							vRP._ChemicalTimer(Passport,10)
							TriggerClientEvent("Energetic",source,60,1.25)
							TriggerClientEvent("hud:Energetic",source,60)
                vRP._UpgradeHunger(Passport,5)
            end
        end, "item")
	end,

	["radar"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		RadarCooldown = RadarCooldown or {}
		
		if RadarCooldown[Passport] and os.time() < RadarCooldown[Passport] then
			local rest = RadarCooldown[Passport] - os.time()
			local minutes = math.floor(rest / 60)
			local seconds = rest % 60
			TriggerClientEvent("Notify",source,"negado","Aguarde <b>"..minutes.."m "..seconds.."s</b> para usar o Radar novamente.",5000)
			return
		end
		
		if vRP.TakeItem(Passport,Full,1,true,Slot) then
			local Table, Many = vRP.NumPermission("Police")
			local policeCount = Many or 0
			
			RadarCooldown[Passport] = os.time() + 600 
			TriggerClientEvent("Notify",source,"importante","Policiais em serviço: "..policeCount,10000)
		end
	end,

	["smartwatch"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("smartwatch:ToggleRadar",source)
		TriggerClientEvent("inventory:Close",source)
	end,

	["smokegrenade"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)

		if Cooldowns[Passport] and os.time() < Cooldowns[Passport] then
			
			local rest = Cooldowns[Passport] - os.time()
			local minutes = math.floor(rest / 60)
			local seconds = rest % 60
			TriggerClientEvent("Notify", source, "negado", "Aguarde <b>" .. minutes .. "m " .. seconds .. "s</b> para usar outra smoke grenade.", 5000)
			return
		end

		if vRP.TakeItem(Passport, Full, 1, false, Slot) then
			TriggerClientEvent("NotifyItens", source, { "-", itemIndex(Full), 1, itemName(Full) })
			TriggerClientEvent("inventory:Update", source, "Backpack")

			TriggerClientEvent("smokegrenade:activate", source)

			Cooldowns[Passport] = os.time() + 30
			
			TriggerClientEvent("Notify", source, "sucesso", "Smoke equipada! Use o botão de atirar para lançar.", 5000)
		end
	end,

	["kitpolicial"] = function(source,Passport,Amount,Slot,Full,Item,Split)
				vRPC._AnimActive(source)
				Active[Passport] = os.time() + 7
				Player(source)["state"]["Buttons"] = true
				TriggerClientEvent("inventory:Close",source)
				TriggerClientEvent("Progress",source,"Abrindo",7000)
				vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

						CreateScheduler(Passport, 7000, function()
								Active[Passport] = nil
								vRPC._stopAnim(source,false)
								Player(source)["state"]["Buttons"] = false

								if vRP.TakeItem(Passport,Full,1,true,Slot) then
										vRP._GenerateItem(Passport,"POLICE_WEAPON_COMBATPISTOL",1,false)
										vRP._GenerateItem(Passport,"WEAPON_POLICE_AMMO",200,false)
										vRP._GenerateItem(Passport,"WEAPON_STUNGUN",1,false)
										vRP._GenerateItem(Passport,"WEAPON_NIGHTSTICK",1,false)
										vRP._GenerateItem(Passport,"radio",1,false)
										vRP._GenerateItem(Passport,"cellphone",1,false)
										vRP._GenerateItem(Passport,"vest",2,false)
										vRP._GenerateItem(Passport,"analyzer",1,false)
										vRP._GenerateItem(Passport,"leitorbiometrico",1,false)
										vRP._GenerateItem(Passport,"handcuff",1,false)
										vRP._GenerateItem(Passport,"scuba",1,false)
										vRP._GenerateItem(Passport,"energetic",5,false)
										vRP._GenerateItem(Passport,"smartwatch",1,false)
										vRP._GenerateItem(Passport,"secador",1,false)
										vRP._GenerateItem(Passport,"ropepolicial",1,false)
								end
						end, "item")
			end,

		["kittatico"] = function(source,Passport,Amount,Slot,Full,Item,Split)
			vRPC._AnimActive(source)
			Active[Passport] = os.time() + 7
			Player(source)["state"]["Buttons"] = true
			TriggerClientEvent("inventory:Close",source)
			TriggerClientEvent("Progress",source,"Abrindo",7000)
			vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

					CreateScheduler(Passport, 7000, function()
							Active[Passport] = nil
							vRPC._stopAnim(source,false)
							Player(source)["state"]["Buttons"] = false

							if vRP.TakeItem(Passport,Full,1,true,Slot) then
									vRP._GenerateItem(Passport,"WEAPON_POLICE_AMMO",250,false)
									vRP._GenerateItem(Passport,"smokegrenade",3,false)
									vRP._GenerateItem(Passport,"vest",5,false)
									vRP._GenerateItem(Passport,"radio",1,false)
									vRP._GenerateItem(Passport,"cellphone",1,false)
									vRP._GenerateItem(Passport,"energetic",15,false)
									vRP._GenerateItem(Passport,"handcuff",1,false)
									vRP._GenerateItem(Passport,"chavemilitar",1,false)
									vRP._GenerateItem(Passport,"smartwatch",1,false)
									vRP._GenerateItem(Passport,"secador",1,false)
									vRP._GenerateItem(Passport,"ropepolicial",2,false)
									vRP._GenerateItem(Passport,"analyzer",1,false)
									vRP._GenerateItem(Passport,"dronepolicial",1,false)
							end
					end, "item")
		end,


	["camisinha"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		local ped = GetPlayerPed(source)
		local model = GetEntityModel(ped)

		if model ~= GetHashKey("mp_m_freemode_01") and model ~= GetHashKey("mp_f_freemode_01") then
			TriggerClientEvent("Notify",source,"negado","Apenas personagens adultos podem usar este item.",5000)
			return
		end

		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Usando",5000)
		
		vRPC._playAnim(source,true,{"mp_player_int_uppergrab_crotch","mp_player_int_grab_crotch"},true)

		CreateScheduler(Passport, 5000, function()
			Active[Passport] = nil
			vRPC._stopAnim(source,false)
			Player(source)["state"]["Buttons"] = false

			if vRP.TakeItem(Passport,Full,1,true,Slot) then
			end
		end, "item")
	end,

	["bananaboat"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRP.TakeItem(Passport,Full,1,true,Slot) then
			TriggerClientEvent("rtx_wateractivities:Banana:SpawnBanana", source)
		end
	end,

	["inflatable"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRP.TakeItem(Passport,Full,1,true,Slot) then
			TriggerClientEvent("rtx_wateractivities:Inflatable:SpawnInflatable", source)
		end
	end,

	["parasailing"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRP.TakeItem(Passport,Full,1,true,Slot) then
			TriggerClientEvent("rtx_wateractivities:Parachute:SpawnParachute", source)
		end
	end,

	["ski"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRP.TakeItem(Passport,Full,1,true,Slot) then
			TriggerClientEvent("rtx_wateractivities:Ski:SpawnSki", source)
		end
	end,

	["circle"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRP.TakeItem(Passport,Full,1,true,Slot) then
			TriggerClientEvent("rtx_wateractivities:Circle:SpawnCircle", source)
		end
	end,

	["bed1"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRP.TakeItem(Passport,Full,1,true,Slot) then
			TriggerClientEvent("rtx_wateractivities:ExecuteCommand", source, "lounger1")
			TriggerClientEvent("inventory:Close", source)
		end
	end,

	["bed2"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRP.TakeItem(Passport,Full,1,true,Slot) then
			TriggerClientEvent("rtx_wateractivities:ExecuteCommand", source, "lounger2")
			TriggerClientEvent("inventory:Close", source)
		end
	end,

	["bed3"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRP.TakeItem(Passport,Full,1,true,Slot) then
			TriggerClientEvent("rtx_wateractivities:ExecuteCommand", source, "lounger3")
			TriggerClientEvent("inventory:Close", source)
		end
	end,

	["bed4"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRP.TakeItem(Passport,Full,1,true,Slot) then
			TriggerClientEvent("rtx_wateractivities:ExecuteCommand", source, "lounger4")
			TriggerClientEvent("inventory:Close", source)
		end
	end,

	["spotlight1"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("lights:OpenMenuForItem", source, "spotlight1")
	end,

	["spotlight2"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("lights:OpenMenuForItem", source, "spotlight2")
	end,

	["spotlightbranco"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("lights:OpenMenuForItem", source, "spotlightbranco")
	end,

	["spotlightamarelo"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("lights:OpenMenuForItem", source, "spotlightamarelo")
	end,

	["spotlightlaranja"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("lights:OpenMenuForItem", source, "spotlightlaranja")
	end,

	["spotlightrosa"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("lights:OpenMenuForItem", source, "spotlightrosa")
	end,

	["spotlightroxo"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("lights:OpenMenuForItem", source, "spotlightroxo")
	end,

	["spotlightvermelho"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("lights:OpenMenuForItem", source, "spotlightvermelho")
	end,

	["spotlightazul"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("lights:OpenMenuForItem", source, "spotlightazul")
	end,

	["spotlightverde"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("lights:OpenMenuForItem", source, "spotlightverde")
	end,

	["tubelightbranco"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("lights:OpenMenuForItem", source, "tubelightbranco")
	end,

	["tubelightamarelo"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("lights:OpenMenuForItem", source, "tubelightamarelo")
	end,

	["tubelightlaranja"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("lights:OpenMenuForItem", source, "tubelightlaranja")
	end,

	["tubelightrosa"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("lights:OpenMenuForItem", source, "tubelightrosa")
	end,

	["tubelightroxo"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("lights:OpenMenuForItem", source, "tubelightroxo")
	end,

	["tubelightvermelho"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("lights:OpenMenuForItem", source, "tubelightvermelho")
	end,

	["tubelightazul"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("lights:OpenMenuForItem", source, "tubelightazul")
	end,

	["tubelightverde"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("lights:OpenMenuForItem", source, "tubelightverde")
	end,

	["bundlelights"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		Active[Passport] = os.time() + 3
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Abrindo bundle", 3000)
		vRPC._playAnim(source, true, {"mp_arresting", "a_uncuff"}, true)

		CreateScheduler(Passport, 3000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source, false)

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				local lightItems = {
					"spotlight1",
					"spotlight2",
					"spotlightbranco",
					"spotlightamarelo",
					"spotlightlaranja",
					"spotlightrosa",
					"spotlightroxo",
					"spotlightvermelho",
					"spotlightazul",
					"spotlightverde",
					"tubelightbranco",
					"tubelightamarelo",
					"tubelightlaranja",
					"tubelightrosa",
					"tubelightroxo",
					"tubelightvermelho",
					"tubelightazul",
					"tubelightverde",
				}
				for _, itemName in ipairs(lightItems) do
					vRP._GenerateItem(Passport, itemName, 1, false)
				end
				TriggerClientEvent("Notify", source, "sucesso", "Você recebeu o kit completo de luzes (18 itens).", 5000)
			end
		end, "item")
	end,

	["ghostscan"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		local IllegalGroups = {
			["Arma01"] = true, ["Arma02"] = true, ["Arma03"] = true, ["Arma04"] = true, ["Arma05"] = true, ["Arma06"] = true,
			["Droga01"] = true, ["Droga02"] = true, ["Droga03"] = true, ["Droga04"] = true, ["Droga05"] = true, ["Droga06"] = true, ["Droga07"] = true, ["Droga08"] = true, ["Droga09"] = true, ["Droga10"] = true,
			["Hpi01"] = true, ["Hpi02"] = true, ["Hpi03"] = true, ["Hpi04"] = true, ["Hpi05"] = true,
			["Contrabando01"] = true, ["Contrabando02"] = true, ["Contrabando03"] = true, ["Contrabando04"] = true, ["Contrabando05"] = true, ["Contrabando06"] = true, ["Contrabando07"] = true, ["Contrabando08"] = true, ["Contrabando09"] = true, ["Contrabando10"] = true,
			["Desmanche01"] = true, ["Desmanche02"] = true, ["Desmanche03"] = true, ["Desmanche04"] = true, ["Desmanche05"] = true, ["Desmanche06"] = true,
			["Muni01"] = true, ["Muni02"] = true, ["Muni03"] = true, ["Muni04"] = true, ["Muni05"] = true, ["Muni06"] = true,
			["Cupula"] = true,
			["Lavagem01"] = true, ["Lavagem02"] = true, ["Lavagem03"] = true, ["Lavagem04"] = true, ["Lavagem05"] = true, ["Lavagem06"] = true, ["Lavagem07"] = true
		}

		local function IsIllegalFaction(Passport)
			for GroupName, _ in pairs(IllegalGroups) do
				if vRP.HasGroup(Passport, GroupName) then
					return GroupName
				end
			end
			return false
		end

		local function reduceGhostScanDurability(currentFull, currentSlot)
			currentFull = currentFull or Full
			currentSlot = currentSlot or Slot
			local durability = itemDurability(Item)
			if durability then
				local Inventory = vRP.Inventory(Passport)
				local currentItem = currentFull
				
				if currentSlot and Inventory[tostring(currentSlot)] then
					currentItem = Inventory[tostring(currentSlot)]["item"]
				end
				
				local SplitItem = splitString(currentItem,"-")
				local currentTimestamp = SplitItem[2] and parseInt(SplitItem[2]) or os.time()
				local wearTime = 86400
				local newTimestamp = currentTimestamp - wearTime
				
				local newItemName = Item .. "-" .. newTimestamp
				
				if vRP.TakeItem(Passport, currentItem, 1, false, currentSlot) then
					vRP._GiveItem(Passport, newItemName, 1, false)
				end
			end
		end

		local UserFaction = IsIllegalFaction(Passport)
		if not UserFaction then
			TriggerClientEvent("Notify", source, "negado", "Identidade não encontrada.", 5000)
			return
		end

		local ClosestPed = vRPC.ClosestPed(source, 2)
		if not ClosestPed then
			TriggerClientEvent("Notify", source, "aviso", "Nenhuma pessoa próxima encontrada.", 5000)
			return
		end

		local OtherPassport = vRP.Passport(ClosestPed)
		if not OtherPassport then
			return
		end

		TriggerClientEvent("Notify", ClosestPed, "important", "Alguém está tentando te escanear.", 15000)

		local Identity = vRP.Identity(OtherPassport)
		if not Identity then
			return
		end

		local OtherFaction = vRP.GetUserType(OtherPassport, "Work")
		local FactionName = "Nenhuma"
		local FactionHierarchy = ""

		if OtherFaction then
			FactionName = OtherFaction
			local HierarchyLevel = vRP.GetHierarchy(OtherPassport, OtherFaction)
			if HierarchyLevel then
				local HierarchyTable = vRP.Hierarchy(OtherFaction)
				if HierarchyTable and HierarchyTable[HierarchyLevel] then
					FactionHierarchy = HierarchyTable[HierarchyLevel]
				end
			end
		end

		local Message = "<b>Passaporte:</b> "..OtherPassport.."<br><b>Nome:</b> "..Identity["name"].." "..Identity["name2"].."<br><b>Facção:</b> "..FactionName
		
		if FactionHierarchy ~= "" then
			Message = Message.." ("..FactionHierarchy..")"
		end

		reduceGhostScanDurability(Full, Slot)
		TriggerClientEvent("Notify", source, "important", Message, 30000)
	end,

	["alcolgel"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if AlcolgelCooldown[Passport] and os.time() < AlcolgelCooldown[Passport] then
			local rest = AlcolgelCooldown[Passport] - os.time()
			
			local minutes = math.floor(rest / 60)
			local seconds = rest % 60
			TriggerClientEvent("Notify", source, "negado", "Aguarde <b>" .. minutes .. "m " .. seconds .. "s</b> para usar álcool em gel novamente.", 5000)
			return
		end

		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close", source)
		TriggerClientEvent("Progress", source, "Usando álcool em gel", 5000)
		vRPC._playAnim(source, true, { "missheist_agency3aig_23", "urinal_sink_loop" }, true)

		CreateScheduler(Passport, 5000, function()
			Active[Passport] = nil
			vRPC._stopAnim(source, false)
			Player(source)["state"]["Buttons"] = false

			if vRP.TakeItem(Passport, Full, 1, true, Slot) then
				AlcolgelCooldown[Passport] = os.time() + 60
				if GetResourceState('snt-policetests') == 'started' then
					pcall(function()
						exports['snt-policetests']:clearAllCharacterResidues(Passport)
					end)
				end
				TriggerClientEvent("Notify", source, "sucesso", "Todos os resíduos foram removidos.", 5000)
			end
		end, "item")
	end,

	["uno"] = function(source,Passport,Amount,Slot,Full,Item,Split)

		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("cdev_cOne:client:createTable", source)

		if vRP.TakeItem(Passport,Full,1,true,Slot) then
		    TriggerClientEvent("Notify",source,"success","<b>"..itemName("uno").."</b> usado para criar mesa de UNO!",5000)
		end
	end,


	["caixademunicao"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._stopAnim(source,false)
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._GenerateItem(Passport,"WEAPON_POLICE_AMMO",250,false)
            end
        end, "item")
	end,

	["dronepolicial"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		TriggerClientEvent("inventory:Close",source)

		if vRP.HasPermission(Passport, "GOT") or vRP.HasPermission(Passport, "Jornal") or vRP.HasGroup(Passport, "DIP") or vRP.HasPermission(Passport, "COE") or vRP.HasPermission(Passport, "Altocomando")  then
			TriggerClientEvent('dz-drone:client:InitiateDroneLSPD', source)
		else
			TriggerClientEvent("Notify", source, "negado", "Você não está autorizado a usar este drone.", 5000)
		end
	end,

	["kiwi"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","",49,18905,0.13,0.05,0.02,120.59,-30.03,158.88)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,5)
            end
        end, "item")
	end,

	["morango"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","",49,18905,0.13,0.05,0.02,120.59,-30.03,158.88)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,5)
            end
        end, "item")
	end,

	["apple"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","",49,18905,0.13,0.05,0.02,120.59,-30.03,158.88)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,5)
            end
        end, "item")
	end,

	["orange"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","",49,18905,0.13,0.05,0.02,120.59,-30.03,158.88)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,5)
            end
        end, "item")
	end,


	["strawberry"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","",49,18905,0.13,0.05,0.02,120.59,-30.03,158.88)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,5)
            end
        end, "item")
	end,


	["grape"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","",49,18905,0.13,0.05,0.02,120.59,-30.03,158.88)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,5)
            end
        end, "item")
	end,

	["tange"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","",49,18905,0.13,0.05,0.02,120.59,-30.03,158.88)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,5)
            end
        end, "item")
	end,

	["acerola"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","",49,18905,0.13,0.05,0.02,120.59,-30.03,158.88)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,5)
            end
        end, "item")
	end,

	["passion"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","",49,18905,0.13,0.05,0.02,120.59,-30.03,158.88)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,5)
            end
        end, "item")
	end,

	["tomato"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",7000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","",49,18905,0.13,0.05,0.02,120.59,-30.03,158.88)

        CreateScheduler(Passport, 7000, function()
            Active[Passport] = nil
            vRPC._Destroy(source,"one")
            Player(source)["state"]["Buttons"] = false

            if vRP.TakeItem(Passport,Full,1,true,Slot) then
                vRP._UpgradeHunger(Passport,5)
            end
        end, "item")
	end,

	["secador"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if not WetSlots[Passport] or not next(WetSlots[Passport]) then
			TriggerClientEvent("Notify",source,"important","Você não possui itens molhados.",5000)
			return
		end

		vRPC._playAnim(source,true,{"nmt_3_rcm-10","cs_nigel_dual-10"},false)

		Active[Passport] = os.time() + 8
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Secando itens",8000)

		CreateScheduler(Passport, 8000, function()
			Active[Passport] = nil
			Player(source)["state"]["Buttons"] = false
			vRPC._stopAnim(source,false)

			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				WetSlots[Passport] = {}
				TriggerClientEvent("Notify",source,"sucess","Todos os itens foram <b>secos</b>.",5000)
				TriggerClientEvent("inventory:Update",source,"Backpack")
			end
		end, "item")
	end,

	["sedativo"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRPC.InsideVehicle(source) then return end

		local ClosestPed = vRPC.ClosestPed(source,2)
		if not ClosestPed then
			TriggerClientEvent("Notify",source,"negado","Nenhum jogador próximo.",5000)
			return
		end

		local OtherPassport = vRP.Passport(ClosestPed)
		if not OtherPassport then return end

		if Player(ClosestPed)["state"]["Sedated"] then
			TriggerClientEvent("Notify",source,"negado","Este jogador já está sedado.",5000)
			return
		end

		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Aplicando sedativo",5000)
		vRPC._playAnim(source,false,{"mini@repair","fixing_a_ped"},false)

		CreateScheduler(Passport, 5000, function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false

			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				Player(ClosestPed)["state"]["Sedated"] = true
				TriggerClientEvent("inventory:Sedativo",ClosestPed)
				TriggerClientEvent("inventory:Close",ClosestPed)

				SetTimeout(300000, function()
					if Player(ClosestPed) then
						Player(ClosestPed)["state"]["Sedated"] = false
						TriggerClientEvent("inventory:SedativoEnd",ClosestPed)
					end
				end)
			end
		end, "item")
	end,

	["balamenta"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		if vRPC.InsideVehicle(source) then return end

		if Player(source)["state"]["Sedated"] then
			TriggerClientEvent("Notify",source,"negado","Você já está sob efeito da bala menta.",5000)
			return
		end

		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Tomando bala menta",5000)
		vRPC._playAnim(source,true,{"mp_suicide","pill"},true)

		CreateScheduler(Passport, 5000, function()
			Active[Passport] = nil
			vRPC._Destroy(source)
			Player(source)["state"]["Buttons"] = false

			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				Player(source)["state"]["Sedated"] = true
				TriggerClientEvent("inventory:Sedativo",source)

				SetTimeout(120000, function()
					if Player(source) then
						Player(source)["state"]["Sedated"] = false
						TriggerClientEvent("inventory:SedativoEnd",source)
					end
				end)
			end
		end, "item")
	end,

	["pirulitopiroka"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",5000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","bag_pirulito",49,60309,-0.05,-0.01,0.01,0.0,-80.0,50.0)

		CreateScheduler(Passport, 5000, function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._UpgradeHunger(Passport,40)
			end
		end, "item")
	end,

	["pererecachocolate"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",5000)
		vRPC._CreateObjects(source,"mp_player_inteat@burger","mp_player_int_eat_burger","bag_frog",49,60309,0.03,0.0,0.0,0.0,-100.0,50.0)

		CreateScheduler(Passport, 5000, function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._UpgradeHunger(Passport,40)
			end
		end, "item")
	end,

	["corotemorango"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",5000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@beer@male@idle_a","idle_a","bag_corote",49,28422,0.01,-0.0,0.08,0.0,0.0,0.0)

		CreateScheduler(Passport, 5000, function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._AlcoholTimer(Passport,10)
				vRP._UpgradeThirst(Passport,35)
				TriggerClientEvent("inventory:AlcoholEffect",source,25000)
			end
		end, "item")
	end,

	["corotemaracuja"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",5000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@beer@male@idle_a","idle_a","bag_corote2",49,28422,0.01,-0.0,0.08,0.0,0.0,0.0)

		CreateScheduler(Passport, 5000, function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._AlcoholTimer(Passport,10)
				vRP._UpgradeThirst(Passport,35)
				TriggerClientEvent("inventory:AlcoholEffect",source,25000)
			end
		end, "item")
	end,

	["ronin"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",5000)
		vRPC._CreateObjects(source,"amb@world_human_drinking@beer@male@idle_a","idle_a","bag_ronin",49,28422,0.01,-0.0,0.08,0.0,0.0,0.0)

		CreateScheduler(Passport, 5000, function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._UpgradeThirst(Passport,35)
			end
		end, "item")
	end,


	["cuscuscarne"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",5000)

		vRPC._CreateObjects(source, "anim@scripted@island@special_peds@pavel@hs4_pavel_ig5_caviar_p1","base_idle","gnd_cus_cus",49,60309,0.0,0.0,0.0,0.0,0.0,0.0)
		vRPC._CreateObjects(source, "","", "prop_cs_fork", 49,28422, 0.01,0.01,0.0, -10.89,0.0,194.15)

		CreateScheduler(Passport,5000,function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._UpgradeHunger(Passport,50)
			end
		end,"item")
	end,

	["pirulitoaguaviva"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",5000)

		vRPC._CreateObjects(source, "mp_player_inteat@burger","mp_player_int_eat_burger","gnd_pirulito_agua_viva",49,60309,0.0,0.0,0.0,4.84,-87.12,-19.36)
		vRPC._CreateObjects(source, "","","prop_cs_fork",49,28422,0.01,0.01,0.0,-10.89,0.0,194.15)

		CreateScheduler(Passport,5000,function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._UpgradeHunger(Passport,40)
			end
		end,"item")
	end,

	["saladasalmao"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",5000)

		vRPC._CreateObjects(source, "anim@scripted@island@special_peds@pavel@hs4_pavel_ig5_caviar_p1","base_idle","gnd_salmao_salada",49,60309,0.0,0.0,0.0,0.0,0.0,0.0)
		vRPC._CreateObjects(source, "","","prop_cs_fork",49,28422,0.01,0.01,0.0,-10.89,0.0,194.15)

		CreateScheduler(Passport,5000,function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._UpgradeHunger(Passport,50)
			end
		end,"item")
	end,

	["gelatinamorango"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Comendo",5000)

		vRPC._CreateObjects(source, "anim@scripted@island@special_peds@pavel@hs4_pavel_ig5_caviar_p1","base_idle","gnd_gelatina_morango",49,60309,0.0,0.0,0.0,0.0,0.0,0.0)
		vRPC._CreateObjects(source, "","","prop_cs_fork",49,28422,0.01,0.01,0.0,-10.89,0.0,194.15)

		CreateScheduler(Passport,5000,function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._UpgradeThirst(Passport,40)
			end
		end,"item")
	end,

	["vitaminafrutas"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 5
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Bebendo",5000)

		vRPC._CreateObjects(source, "amb@world_human_drinking@beer@male@idle_a","idle_a","gnd_vitamina_roxa",49,28422,0.02,-0.03,0.04,0.0,0.0,-66.43)
		vRPC._CreateObjects(source, "","","prop_cs_fork",49,28422,0.01,0.01,0.0,-10.89,0.0,194.15)

		CreateScheduler(Passport,5000,function()
			Active[Passport] = nil
			vRPC._Destroy(source,"one")
			Player(source)["state"]["Buttons"] = false
			if vRP.TakeItem(Passport,Full,1,true,Slot) then
				vRP._UpgradeThirst(Passport,45)
			end
		end,"item")
	end,

	["caixadepirulito"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

				CreateScheduler(Passport, 7000, function()
						Active[Passport] = nil
						vRPC._stopAnim(source,false)
						Player(source)["state"]["Buttons"] = false

						if vRP.TakeItem(Passport,Full,1,true,Slot) then
								vRP._GenerateItem(Passport,"pirulito",10,false)
						end
				end, "item")
	end,

	["caixademamadeira"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

				CreateScheduler(Passport, 7000, function()
						Active[Passport] = nil
						vRPC._stopAnim(source,false)
						Player(source)["state"]["Buttons"] = false

						if vRP.TakeItem(Passport,Full,1,true,Slot) then
								vRP._GenerateItem(Passport,"mamadeira",10,false)
						end
				end, "item")
	end,

	["caixaderepelente"] = function(source,Passport,Amount,Slot,Full,Item,Split)
		vRPC._AnimActive(source)
		Active[Passport] = os.time() + 7
		Player(source)["state"]["Buttons"] = true
		TriggerClientEvent("inventory:Close",source)
		TriggerClientEvent("Progress",source,"Abrindo",7000)
		vRPC._playAnim(source,true,{"mp_arresting","a_uncuff"},true)

				CreateScheduler(Passport, 7000, function()
						Active[Passport] = nil
						vRPC._stopAnim(source,false)
						Player(source)["state"]["Buttons"] = false

						if vRP.TakeItem(Passport,Full,1,true,Slot) then
								vRP._GenerateItem(Passport,"repelente",5,false)
						end
				end, "item")
	end,


	["tacticalglasses"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		local active = TactGlasses.IsActive(source)
		if active then
			TactGlasses.Deactivate(source)
			return
		end
		local Keyboard = vKEYBOARD.keySingle(source, "Frequência dos óculos (1-100):")
		if not Keyboard or not Keyboard[1] or Keyboard[1] == "" then return end
		local freq = tonumber(Keyboard[1]:match("^%s*(.-)%s*$"))
		TactGlasses.Activate(source, freq)
	end,

	["zegotinha"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		local success = exports['dn_collections']:GiveCollectionItem(Passport, "zegotinha", 1)

		if success then
			vRP.TakeItem(Passport, Full, 1, true, Slot)
			TriggerClientEvent('Notify', source, 'sucesso', 'Você adicionou 1x <b>Zé Gotinha</b> na sua coleção', 5000)
		else
			TriggerClientEvent('Notify', source, 'negado', 'Erro ao adicionar o item na sua coleção.', 5000)
		end
	end,

	["registro_vacina"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		local identity    = vRP.Identity(Passport)
		local aplicadoPor = identity and (identity.name .. " " .. identity.name2) or "Desconhecido"
		TriggerClientEvent("vaccinecard:openRegister", source, { mode = "register", aplicadoPor = aplicadoPor })
	end,

	["cartao_vacina"] = function(source, Passport, Amount, Slot, Full, Item, Split)
		TriggerClientEvent("inventory:Close", source)
		local vaccines   = VaccineCard.GetVaccines(Passport) or {}
		local identity   = vRP.Identity(Passport)
		local playerName = identity and (identity.name .. " " .. identity.name2) or "Desconhecido"
		TriggerClientEvent("vaccinecard:openCard", source, { mode = "view", vaccines = vaccines, playerName = playerName })
	end,

}
-----------------------------------------------------------------------------------------------------------------------------------------
-- DRUGSINFLUENCES
-----------------------------------------------------------------------------------------------------------------------------------------
DrugsInfluences = {
	{ -224.18,123.53,69.67,250 },
	{ 994.01,-1771.79,31.78,250 },
	{ 388.3,2650.57,44.48,250 },
	{ -216.42,6317.71,31.49,250 }
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- LIST
-----------------------------------------------------------------------------------------------------------------------------------------
local List = {
	 ["ice"] = {
	 	["Price"] = { ["Min"] = 1300, ["Max"] = 1650 },
	 	["Amount"] = { ["Min"] = 1, ["Max"] = 1 }
	 }, 
	 ["metanol"] = {
	 	["Price"] = { ["Min"] = 1300, ["Max"] = 1650 },
	 	["Amount"] = { ["Min"] = 1, ["Max"] = 1 }
	 },
	["rebite"] = {
	 	["Price"] = { ["Min"] = 1300, ["Max"] = 1650 },
	 	["Amount"] = { ["Min"] = 1, ["Max"] = 1 }
	 },	 	
	 ["k9"] = {
	 	["Price"] = { ["Min"] = 1300, ["Max"] = 1650 },
	 	["Amount"] = { ["Min"] = 1, ["Max"] = 1 }
	 },	 
	 ["ritalina"] = {
	 	["Price"] = { ["Min"] = 1300, ["Max"] = 1650 },
	 	["Amount"] = { ["Min"] = 1, ["Max"] = 1 }
	 },
	--------------- superdroga
	--  ["k9"] = {
	--  	["Price"] = { ["Min"] = 500, ["Max"] = 550 },
	--  	["Amount"] = { ["Min"] = 1, ["Max"] = 1 }
	--  },


}

-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKDRUGS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.CheckDrugs()
	local Return = false
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		local availableDrugs = {}
		local totalTypes = 0

		local specialDrug = nil
		local specialList = { "shock", "rush", "dark" }
		for _, s in ipairs(specialList) do
			if vRP.ConsultItem(Passport, s, 1) then
				specialDrug = s
				break
			end
		end

		if specialDrug then

			-- local policeService = vRP.NumPermission("Police")
			-- local policeCount = 0
			
			-- for _, _ in pairs(policeService) do
			-- 	policeCount = policeCount + 1
			-- end
			
			-- if policeCount < 5 then
			-- 	TriggerClientEvent("Notify", source, "negado", "Necessário no mínimo 5 policiais em serviço para vender drogas.", 5000)
			-- 	return false
			-- end
			
			availableDrugs = { specialDrug }
			local pricePerUnit = math.random(5000, 5500)
			totalTypes = 1

			Drugs[Passport] = { availableDrugs, pricePerUnit, totalTypes }
			Return = true
		else
			for Item, v in pairs(List) do
				if Item ~= "shock" and Item ~= "rush" and Item ~= "dark" then
					if vRP.ConsultItem(Passport, Item, 1) then
						table.insert(availableDrugs, Item)
						totalTypes = totalTypes + 1
					end
				end
			end

			if #availableDrugs > 0 then
				-- local policeService = vRP.NumPermission("Police")
				-- local policeCount = 0
				
				-- for _, _ in pairs(policeService) do
				-- 	policeCount = policeCount + 1
				-- end
				
				-- if policeCount < 5 then
				-- 	TriggerClientEvent("Notify", source, "negado", "Necessário no mínimo 5 policiais em serviço para vender drogas.", 5000)
				-- 	return false
				-- end
				local pricePerUnit = 0

				if totalTypes == 1 then
					pricePerUnit = math.random(1100, 1300)
				elseif totalTypes == 2 then
					pricePerUnit = math.random(800, 900)
				elseif totalTypes == 3 then
					pricePerUnit = math.random(700, 800)
				elseif totalTypes == 4 then
					pricePerUnit = math.random(600, 700)
				elseif totalTypes >= 5 then
					pricePerUnit = math.random(450, 550)
				end

				Drugs[Passport] = { availableDrugs, pricePerUnit, totalTypes }
				Return = true
			end
		end
	end

	return Return
end


-----------------------------------------------------------------------------------------------------------------------------------------
-- PAYMENTDRUGS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.PaymentDrugs()
    local source = source
    local Passport = vRP.Passport(source)

    if Active[Passport] and os.time() < Active[Passport] then
        TriggerClientEvent("Notify", source, "negado", "Você está louco de drogas e não pode vender drogas agora.", 5000)
        return
    end

    if Passport and not Active[Passport] and Drugs[Passport] then
        Active[Passport] = true

        local availableDrugs = Drugs[Passport][1]
        local pricePerUnit = Drugs[Passport][2]
        local totalTypes = Drugs[Passport][3]

---------------------------------------------------------
-- LIMITADOR DINÂMICO: 
---------------------------------------------------------
	local totalDrugTypes = 0
	for _, _ in pairs(List) do
		totalDrugTypes = totalDrugTypes + 1
	end

	local DRUG_TYPE_LIMIT = 3
	if #availableDrugs == totalDrugTypes then
		DRUG_TYPE_LIMIT = totalDrugTypes
	end

	if #availableDrugs > DRUG_TYPE_LIMIT then
		while #availableDrugs > DRUG_TYPE_LIMIT do
			table.remove(availableDrugs)
		end
	end
	totalTypes = #availableDrugs
---------------------------------------------------------
-- CONFIG DE VENDA
---------------------------------------------------------
		local totalValuation = 0
		local drugsSold = {}

---------------------------------------------------------
-- BUFFS
---------------------------------------------------------
        local buffMultiplier = 1.0
        if Buffs["Dexterity"][Passport] and Buffs["Dexterity"][Passport] > os.time() then
            buffMultiplier = buffMultiplier + 0.05
        end

        local Ped = GetPlayerPed(source)
        local Coords = GetEntityCoords(Ped)
        for k, v in pairs(DrugsInfluences) do
            local Distance = #(Coords - vec3(v[1], v[2], v[3]))
            if Distance <= v[4] then
                buffMultiplier = buffMultiplier + 0.05
            end
        end


---------------------------------------------------------
-- VENDA DE 1 UNIDADE POR TIPO USANDO PREÇO DO LIST
---------------------------------------------------------
        for _, drugType in ipairs(availableDrugs) do
            if List[drugType] then
                local minPrice = List[drugType]["Price"]["Min"]
                local maxPrice = List[drugType]["Price"]["Max"]
                local finalPrice = math.random(minPrice, maxPrice)

                if vRP.TakeItem(Passport, drugType, 1) then
                    totalValuation = totalValuation + finalPrice
                    table.insert(drugsSold, drugType)
                    exports['snt-policetests']:setCharacterResidueTime(Passport, drugType)
                end
            end
        end

---------------------------------------------------------
-- APLICA BUFFS NO TOTAL
---------------------------------------------------------
        totalValuation = math.floor(totalValuation * buffMultiplier)

---------------------------------------------------------
-- PAGA E LOGA
---------------------------------------------------------
			if totalValuation > 0 then
				vRP._GenerateItem(Passport, "dollars2", totalValuation, true)

				local drugsDescription = table.concat(drugsSold, ", ")
					-- TriggerClientEvent("Notify", source, "sucess",
					-- 	string.format("Você vendeu <b>%s</b> e recebeu <b>$%s</b>.", drugsDescription, totalValuation),
					-- 8000)
				PerformHttpRequest("https://discord.com/api/webhooks/1441401680607449088/3LZM3Qm-RAf2fg_Yc4z5mPgjMK_esU9CDoDXDR0vC1UOAS44y68HX87MI0NUTvhj_LXy", function(err, text, headers) end, "POST", json.encode({
					embeds = { {
						title = "Venda de Drogas - By KB",
						description = string.format(
							"Passaporte: #%s\nDrogas Vendidas: %s (1 de cada)\nTipos Diferentes: %d\nValor Total: $%s",
							Passport, drugsDescription, totalTypes, totalValuation
						),
						color = 15158332,
						footer = { text = os.date("%d/%m/%Y %H:%M:%S") }
					}}
				}), { ["Content-Type"] = "application/json" })
			end
---------------------------------------------------------
-- QRU DE DROGAS
---------------------------------------------------------
				-- TriggerEvent("Wanted", source, Passport, 60)

				local notifyChance = math.random(100)
				if notifyChance <= 40 then
					local Coords = vRP.GetEntityCoords(source)
					local requiredPermissions = {"Police"}

					for _, permission in ipairs(requiredPermissions) do
						local Service = vRP.NumPermission(permission, nil, true)
						for Passports, Sources in pairs(Service) do
							async(function()
								TriggerClientEvent("sounds:Private", Sources, "crime", 0.25)
								TriggerClientEvent("NotifyPush", Sources, { code = 20, title = "Venda de Drogas", x = Coords["x"], y = Coords["y"], z = Coords["z"], criminal = "Denuncia Anônima", color = 69 })
							end)
						end
					end
				end
---------------------------------------------------------
-- LIMPA STUFF
---------------------------------------------------------
        TriggerEvent("vRP:BucketServer", source, "Exit")
        Active[Passport] = nil
        Drugs[Passport] = nil


    end
end



-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
local currentNPCs = {}
local SelectedShops = {}
local LastRandomIndex = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Soul = {}
Tunnel.bindInterface("shops",Soul)
vCLIENT = Tunnel.getInterface("shops")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIÁVEIS GLOBAIS COLEÇÕES
-----------------------------------------------------------------------------------------------------------------------------------------
CollectionsCatalog = nil
Collections = nil
-----------------------------------------------------------------------------------------------------------------------------------------
-- CARREGAMENTO DE COLEÇÕES
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
    Wait(3000)

    if GetResourceState('dn_collections') ~= 'started' then
        return
    end
    
    print("^3[SHOPS] Iniciando carregamento do sistema de coleções...^0")
    local success, catalog = pcall(function()
        return exports['dn_collections']:GetCatalog()
    end)
    
    if success and catalog and next(catalog) ~= nil then
        CollectionsCatalog = catalog
        local count = 0
        for _ in pairs(catalog) do count = count + 1 end
        print("^2[SHOPS] ✓ Catálogo carregado! ("..count.." itens)^0")
    else
        print("^1[SHOPS] ✗ Falha ao carregar catálogo^0")
    end
    
    success, Collections = pcall(function()
        return exports['dn_collections']:GetCollectionsModule()
    end)
    
    if success and Collections and Collections.GiveItem then
        print("^2[SHOPS] ✓ Módulo Collections carregado!^0")
    else
        print("^1[SHOPS] ✗ Falha ao carregar módulo Collections^0")
        success = pcall(function()
            Collections = {
                GiveItem = function(passport, item_key, qty)
                    return exports['dn_collections']:GiveItem(passport, item_key, qty)
                end
            }
        end)
        if success then
            print("^3[SHOPS] ⚠ Usando fallback para Collections.GiveItem^0")
        end
    end
    if CollectionsCatalog then
        print("^3[SHOPS] === PRIMEIROS ITENS ===^0")
        local count = 0
        for key, data in pairs(CollectionsCatalog) do
            count = count + 1
            if count <= 3 then
                print(string.format("^3[SHOPS]   %s: %s^0", key, data.name or "N/A"))
            end
        end
    end

    if CollectionsCatalog and Collections then
        print("^2[SHOPS] ✓ Sistema de coleções integrado com sucesso!^0")
    else
        print("^1[SHOPS] ✗ Sistema de coleções NÃO disponível!^0")
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- MALENAME
-----------------------------------------------------------------------------------------------------------------------------------------
local MaleName = { "James","John","Robert","Michael","William","David","Richard","Charles","Joseph","Thomas","Christopher","Daniel","Paul","Mark","Donald","George","Kenneth","Steven","Edward","Brian","Ronald","Anthony","Kevin","Jason","Matthew","Gary","Timothy","Jose","Larry","Jeffrey","Frank","Scott","Eric","Stephen","Andrew","Raymond","Gregory","Joshua","Jerry","Dennis","Walter","Patrick","Peter","Harold","Douglas","Henry","Carl","Arthur","Ryan","Roger","Joe","Juan","Jack","Albert","Jonathan","Justin","Terry","Gerald","Keith","Samuel","Willie","Ralph","Lawrence","Nicholas","Roy","Benjamin","Bruce","Brandon","Adam","Harry","Fred","Wayne","Billy","Steve","Louis","Jeremy","Aaron","Randy","Howard","Eugene","Carlos","Russell","Bobby","Victor","Martin","Ernest","Phillip","Todd","Jesse","Craig","Alan","Shawn","Clarence","Sean","Philip","Chris","Johnny","Earl","Jimmy","Antonio" }
-----------------------------------------------------------------------------------------------------------------------------------------
-- FEMALENAME
-----------------------------------------------------------------------------------------------------------------------------------------
local FemaleName = { "Mary","Patricia","Linda","Barbara","Elizabeth","Jennifer","Maria","Susan","Margaret","Dorothy","Lisa","Nancy","Karen","Betty","Helen","Sandra","Donna","Carol","Ruth","Sharon","Michelle","Laura","Sarah","Kimberly","Deborah","Jessica","Shirley","Cynthia","Angela","Melissa","Brenda","Amy","Anna","Rebecca","Virginia","Kathleen","Pamela","Martha","Debra","Amanda","Stephanie","Carolyn","Christine","Marie","Janet","Catherine","Frances","Ann","Joyce","Diane","Alice","Julie","Heather","Teresa","Doris","Gloria","Evelyn","Jean","Cheryl","Mildred","Katherine","Joan","Ashley","Judith","Rose","Janice","Kelly","Nicole","Judy","Christina","Kathy","Theresa","Beverly","Denise","Tammy","Irene","Jane","Lori","Rachel","Marilyn","Andrea","Kathryn","Louise","Sara","Anne","Jacqueline","Wanda","Bonnie","Julia","Ruby","Lois","Tina","Phyllis","Norma","Paula","Diana","Annie","Lillian","Emily","Robin" }
-----------------------------------------------------------------------------------------------------------------------------------------
-- RANDOMNAME
-----------------------------------------------------------------------------------------------------------------------------------------
local RandomName = { "Smith","Johnson","Williams","Jones","Brown","Davis","Miller","Wilson","Moore","Taylor","Anderson","Thomas","Jackson","White","Harris","Martin","Thompson","Garcia","Martinez","Robinson","Clark","Rodriguez","Lewis","Lee","Walker","Hall","Allen","Young","Hernandez","King","Wright","Lopez","Hill","Scott","Green","Adams","Baker","Gonzalez","Nelson","Carter","Mitchell","Perez","Roberts","Turner","Phillips","Campbell","Parker","Evans","Edwards","Collins","Stewart","Sanchez","Morris","Rogers","Reed","Cook","Morgan","Bell","Murphy","Bailey","Rivera","Cooper","Richardson","Cox","Howard","Ward","Torres","Peterson","Gray","Ramirez","James","Watson","Brooks","Kelly","Sanders","Price","Bennett","Wood","Barnes","Ross","Henderson","Coleman","Jenkins","Perry","Powell","Long","Patterson","Hughes","Flores","Washington","Butler","Simmons","Foster","Gonzales","Bryant","Alexander","Russell","Griffin","Diaz","Hayes" }
-----------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------
local function formatCoords(coords)
	if not coords then return "N/A" end
	return string.format("%.2f, %.2f, %.2f", coords.x, coords.y, coords.z)
end

local helicrash = ""
-----------------------------------------------------------------------------------------------------------------------------------------
-- PERMISSION
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Permission(Type)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if List[Type] and List[Type]["Permission"] then
			local Permissions = List[Type]["Permission"]
			local HasLevel = List[Type]['Level']
			
			if type(Permissions) == "table" then
				local hasPermission = false
				for _, Permission in ipairs(Permissions) do
					if not HasLevel then
						if vRP.HasService(Passport, Permission) or vRP.CheckGroup(Passport, Permission) then
							hasPermission = true
							break
						end
					else
						if vRP.HasGroup(Passport, Permission, HasLevel) then
							hasPermission = true
							break
						end
					end
				end
				if not hasPermission then
					return false
				end
			else
				if not HasLevel then
					if not vRP.HasService(Passport, Permissions) and not vRP.CheckGroup(Passport, Permissions) then
						return false
					end
				else
					if not vRP.HasGroup(Passport, Permissions, HasLevel) or not vRP.HasService(Passport, Permissions) then
						return false
					end
				end
			end
		end

		if Type == "BoxMechanic01" then
			if not vRP.HasService(Passport, "Mechanic01") and not vRP.HasService(Passport, "RespMec") then
				return false
			end
		elseif Type == "BoxMechanic02" then
			if not vRP.HasService(Passport, "Mechanic02") and not vRP.HasService(Passport, "RespMec") then
				return false
			end
		end

		return true
	end
	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTEDS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Connecteds(Permission)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		local Service,Total = vRP.NumPermission(Permission)
		if Total == 0 then
			return true
		else
			TriggerClientEvent("Notify",source,"important","Existem <b>"..Permission.."s</b> em serviço,você precisa procurar alguém para receber atendimento.","Atenção",5000)
		end

		return
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- REQUESTSHOP
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Request(Name)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if List[Name] and List[Name]["List"] then
			local Shop = {}
			local Slots = 20
			local PoliceCoins = false
			if List[Name]["Type"] == "PoliceCoins" then
				PoliceCoins = vRP.GetPoliceCoins(Passport)
			elseif List[Name]["Type"] == "ParamedicCoins" then
				PoliceCoins = vRP.GetParamedicCoins(Passport)
			end
			if List[Name]["Type"] == "Collections" then	
				if not CollectionsCatalog then
					print("^1[SHOPS] ERRO: CollectionsCatalog não disponível!^0")
					TriggerClientEvent("Notify", source, "negado", "Sistema de coleções temporariamente indisponível.", 5000)
					return {}, {}, 0, 0, 20, false
				end
				
				for itemKey, coinPrice in pairs(List[Name]["List"]) do
					local itemData = {
						key = itemKey,
						price = parseInt(coinPrice),
						peso = 0.0,
						index = "collector",
						isCollection = true
					}
					
					if CollectionsCatalog[itemKey] then
						itemData.name = CollectionsCatalog[itemKey].name or itemKey
						itemData.index = CollectionsCatalog[itemKey].icon or "collector"
						if CollectionsCatalog[itemKey].icon then
							itemData.collectionIcon = CollectionsCatalog[itemKey].icon
						end
					else
						itemData.name = itemKey
					end
					
					Shop[#Shop + 1] = itemData
				end
			else
				for Index,v in pairs(List[Name]["List"]) do
					Shop[#Shop + 1] = {
						key = Index,
						price = parseInt(v),
						name = (List[Name]["Labels"] and List[Name]["Labels"][Index]) or itemName(Index),
						index = (List[Name]["Icons"] and List[Name]["Icons"][Index]) or itemIndex(Index),
						peso = itemWeight(Index)
					}
				end
			end

			local Inventory = {}
			local Inv = vRP.Inventory(Passport)
			if Inv then
				for Index,v in pairs(Inv) do
					v["amount"] = parseInt(v["amount"])
					v["peso"] = itemWeight(v["item"])
					v["index"] = itemIndex(v["item"])
					v["name"] = itemName(v["item"])
					v["key"] = v["item"]
					v["slot"] = Index

					local Split = splitString(v["item"])
					v["desc"] = itemDescription(v["item"])

					if Split[2] then
						if itemCharges(v["item"]) then
							v["charges"] = parseInt(Split[2] * 33)
						end

						if itemDurability(v["item"]) then
							v["durability"] = parseInt(os.time() - Split[2])
							v["days"] = itemDurability(v["item"])
						end
					end

					Inventory[Index] = v
				end
			end

			if parseInt(#Shop) > 20 then
				Slots = parseInt(#Shop)
			end

			return Shop,Inventory,vRP.InventoryWeight(Passport),vRP.GetWeight(Passport),Slots,PoliceCoins
		else
			return {},{},0,0,20,false
		end
	else
		return {},{},0,0,20,false
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GETSHOPTYPE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.ShopType(Type)
	if List[Type] and List[Type]["Mode"] then
		return List[Type]["Mode"]
	end

	return "Buy"
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNCTIONSHOP
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("shops:functionShops")
AddEventHandler("shops:functionShops", function(Type,Item,Amount,Slot)
	local source = source
	local Slot = tostring(Slot)
	local Amount = parseInt(Amount,true)
	local Passport = vRP.Passport(source)
		
		if not Passport or not List[Type] then return end

		if Amount > 1 and itemUnique(Item) then
			Amount = 1
		elseif Amount <= 0 then 
			Amount = 1 
		end

		local Inv = vRP.Inventory(Passport)
		
		if List[Type]["Type"] == "Collections" and List[Type]["List"][Item] then
			print("^3[SHOPS] === INICIANDO COMPRA DE COLEÇÃO ===^0")
			print("^3[SHOPS] Passport: "..Passport..", Item: "..Item.."^0")
			
			if not CollectionsCatalog then
				print("^1[SHOPS] CollectionsCatalog não disponível^0")
				TriggerClientEvent("Notify", source, "negado", "Sistema de coleções temporariamente indisponível.", 5000)
				TriggerClientEvent("shops:Update", source, "Request")
				return
			end
			
			if not Collections or not Collections.GiveItem then
				print("^1[SHOPS] Collections.GiveItem não disponível^0")
				TriggerClientEvent("Notify", source, "negado", "Sistema de coleções temporariamente indisponível.", 5000)
				TriggerClientEvent("shops:Update", source, "Request")
				return
			end
			
			if not CollectionsCatalog[Item] then
				print("^1[SHOPS] Item '"..Item.."' não existe no catálogo!^0")
				TriggerClientEvent("Notify", source, "negado", "Este item não existe no catálogo de coleções.", 5000)
				TriggerClientEvent("shops:Update", source, "Request")
				return
			end
			
			local Identity = vRP.Identity(Passport)
			local CoinsPrice = List[Type]["List"][Item]
			local UserCoins = vRP.UserGemstone(Identity.license)
			
			if UserCoins < CoinsPrice then
				print("^1[SHOPS] Coins insuficientes: tem "..UserCoins..", precisa "..CoinsPrice.."^0")
				TriggerClientEvent("Notify", source, "negado", "Você precisa de <b>"..CoinsPrice.." coins</b> mas possui apenas <b>"..UserCoins.." coins</b>.", 5000)
				TriggerClientEvent("shops:Update", source, "Request")
				return
			end
			
			if not vRP.PaymentGems(Passport, CoinsPrice) then
				print("^1[SHOPS] Falha ao processar pagamento^0")
				TriggerClientEvent("Notify", source, "negado", "Erro ao processar pagamento.", 5000)
				TriggerClientEvent("shops:Update", source, "Request")
				return
			end
			
			local itemName = CollectionsCatalog[Item].name or Item
			
			local success = Collections.GiveItem(Passport, Item, 1)
			
			if success then
				print("^2[SHOPS] ✓ Item entregue com sucesso!^0")
				TriggerClientEvent("Notify", source, "sucesso", "Você comprou <b>"..itemName.."</b> por <b>"..CoinsPrice.." coins</b>!", 5000)
				TriggerClientEvent("sounds:Private", source, "cash", 0.1)
				
				if List[Type]['webhook'] == true then
					local playerCoords = vRP.GetEntityCoords(source)
					exports["vrp"]:Embed(Type,
						"**Comando:** Compra de Coleção" ..
						"\n**Passaporte:** " .. Passport ..
						"\n**Nome:** " .. (Identity and (Identity.name .. " " .. Identity.name2) or "N/A") ..
						"\n**Item:** " .. itemName .. " (" .. Item .. ")" ..
						"\n**Preço:** " .. CoinsPrice .. " coins" ..
						"\n**CDS de Compra:** " .. formatCoords(playerCoords) ..
						"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S")
					)
				end
			else
				TriggerClientEvent("Notify", source, "negado", "Erro ao adicionar item à coleção.", 5000)
				vRP.UpgradeGemstone(Passport, CoinsPrice)
			end
			
			TriggerClientEvent("shops:Update", source, "Request")
			return
		end

		if List[Type]["Type"] == "ParamedicCoins" and List[Type]["List"][Item] then
			local price = List[Type]["List"][Item] * Amount
			local Identity = vRP.Identity(Passport)

			if vRP.MaxItens(Passport, Item, Amount) then
				TriggerClientEvent("Notify", source, "important", "Limite atingido.", false, 5000)
				TriggerClientEvent("shops:Update", source, "Request")
				return false
			end

			if Inv[Slot] and Inv[Slot]["item"] ~= Item then
				TriggerClientEvent("Notify", source, "negado", "O slot selecionado está ocupado por outro item.", false, 5000)
				TriggerClientEvent("shops:Update", source, "Request")
				return false
			end

			if (vRP.InventoryWeight(Passport) + itemWeight(Item) * Amount) > vRP.GetWeight(Passport) then
				TriggerClientEvent("Notify", source, "negado", "Mochila cheia.", false, 5000)
				TriggerClientEvent("shops:Update", source, "Request")
				return false
			end

			local userMedicCoins = vRP.GetParamedicCoins(Passport)
			if userMedicCoins < price then
				TriggerClientEvent("Notify", source, "negado", "Você precisa de <b>" .. price .. " Medic Coins</b> mas possui apenas <b>" .. userMedicCoins .. " Medic Coins</b>.", false, 5000)
				TriggerClientEvent("shops:Update", source, "Request")
				return false
			end

			if not vRP.PaymentParamedicCoins(Passport, price) then
				TriggerClientEvent("Notify", source, "negado", "Medic Coins insuficientes.", false, 5000)
				TriggerClientEvent("shops:Update", source, "Request")
				return false
			end

			vRP._GenerateItem(Passport, Item, Amount, false, tonumber(Slot))
			TriggerClientEvent("Notify", source, "success", "Voucher resgatado! Abra um ticket em financeiro para finalizar o seu resgate.", false, 10000)
			TriggerClientEvent("sounds:Private", source, "cash", 0.1)

			if List[Type]["webhook"] == true then
				local playerCoords = vRP.GetEntityCoords(source)
				local itemLabel = (List[Type]["Labels"] and List[Type]["Labels"][Item]) or itemName(Item)
				exports["vrp"]:Embed(Type,
					"**Comando:** Loja Medic Coins" ..
					"\n**Passaporte:** " .. Passport ..
					"\n**Nome:** " .. (Identity and (Identity.name .. " " .. Identity.name2) or "N/A") ..
					"\n**Item:** " .. Amount .. "x " .. itemLabel ..
					"\n**Custo:** " .. price .. " Medic Coins" ..
					"\n**CDS:** " .. formatCoords(playerCoords) ..
					"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S")
				)
			end

			TriggerClientEvent("shops:Update", source, "Request")
			return
		end

		if List[Type]["Type"] == "PoliceCoins" and List[Type]["List"][Item] then
			local price = List[Type]["List"][Item] * Amount
			local Identity = vRP.Identity(Passport)
			local deliveryItem = Item
			local deliveryAmount = Amount
			local isWeightReward = false

			if List[Type]["CoinsReward"] and List[Type]["CoinsReward"][Item] then
				deliveryItem = "gemstone"
				deliveryAmount = List[Type]["CoinsReward"][Item] * Amount
			elseif List[Type]["WeightReward"] and List[Type]["WeightReward"][Item] then
				deliveryItem = nil
				deliveryAmount = List[Type]["WeightReward"][Item] * Amount
				isWeightReward = true
			end

			if deliveryItem then
				if vRP.MaxItens(Passport,deliveryItem,deliveryAmount) then
					TriggerClientEvent("Notify",source,"important","Limite atingido.","important",5000)
					TriggerClientEvent("shops:Update", source, "Request")
					return false
				end

				if Inv[Slot] and Inv[Slot]["item"] ~= deliveryItem then
					TriggerClientEvent("Notify",source,"negado","O slot selecionado está ocupado por outro item.",false,5000)
					TriggerClientEvent("shops:Update", source, "Request")
					return false
				end

				if (vRP.InventoryWeight(Passport) + itemWeight(deliveryItem) * deliveryAmount) > vRP.GetWeight(Passport) then
					TriggerClientEvent("Notify",source,"negado","Mochila cheia.",false,5000)
					TriggerClientEvent("shops:Update", source, "Request")
					return false
				end
			end

			local userPoliceCoins = vRP.GetPoliceCoins(Passport)
			if userPoliceCoins < price then
				TriggerClientEvent("Notify", source, "negado", "Você precisa de <b>"..price.." Police Coins</b> mas possui apenas <b>"..userPoliceCoins.." Police Coins</b>.", false, 5000)
				TriggerClientEvent("shops:Update", source, "Request")
				return false
			end

			if not vRP.PaymentPoliceCoins(Passport, price) then
				TriggerClientEvent("Notify", source, "negado", "Police Coins insuficientes.", false, 5000)
				TriggerClientEvent("shops:Update", source, "Request")
				return false
			end

			if isWeightReward then
				vRP.SetWeight(Passport, vRP.GetWeight(Passport) + deliveryAmount)
				TriggerClientEvent("Notify", source, "sucess", "Mochila aumentada em <b>"..deliveryAmount.."kg</b>!", false, 5000)
			elseif deliveryItem == "gemstone" then
				vRP._GenerateItem(Passport, deliveryItem, deliveryAmount, false, tonumber(Slot))
				TriggerClientEvent("Notify", source, "sucess", "Você recebeu <b>"..deliveryAmount.."x "..itemName(deliveryItem).."</b>.", false, 5000)
			else
				vRP._GenerateItem(Passport, deliveryItem, deliveryAmount, false, tonumber(Slot))
				TriggerClientEvent("Notify", source, "success", "Voucher resgatado! Abra um ticket em financeiro para finalizar o seu resgate.", false, 10000)
			end

			TriggerClientEvent("sounds:Private", source, "cash", 0.1)

			if List[Type]['webhook'] == true then
				local playerCoords = vRP.GetEntityCoords(source)
				local itemLabel = deliveryItem and itemName(deliveryItem) or "Aumento de Mochila"
				exports["vrp"]:Embed(Type,
					"**Comando:** Loja Police Coins" ..
					"\n**Passaporte:** " .. Passport ..
					"\n**Nome:** " .. (Identity and (Identity.name .. " " .. Identity.name2) or "N/A") ..
					"\n**Item:** " .. deliveryAmount .. "x " .. itemLabel ..
					"\n**Custo:** " .. price .. " Police Coins" ..
					"\n**CDS:** " .. formatCoords(playerCoords) ..
					"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S")
				)
			end

			TriggerClientEvent("shops:Update", source, "Request")
			return
		end

		if (Inv[Slot] and Inv[Slot]["item"] == Item) or not Inv[Slot] then
			if List[Type]["Mode"] == "Buy" then
				if vRP.MaxItens(Passport,Item,Amount) then
					TriggerClientEvent("Notify",source,"important","Limite atingido.","important",5000)
					TriggerClientEvent("shops:Update", source, "Request")
					return false
				end

				if (vRP.InventoryWeight(Passport) + itemWeight(Item) * Amount) <= vRP.GetWeight(Passport) then
					if List[Type]["Type"] == "Coins" then
						if List[Type]["List"][Item] then
							local Identity = vRP.Identity(Passport)
							local CoinsPrice = List[Type]["List"][Item] * Amount
							local UserCoins = vRP.UserGemstone(Identity.license)
							
							if UserCoins >= CoinsPrice then
								if vRP.PaymentGems(Passport, CoinsPrice) then
									vRP._GenerateItem(Passport,Item,Amount,false,tonumber(Slot))
									
									if List[Type]['webhook'] == true then
										local playerCoords = vRP.GetEntityCoords(source)
										exports["vrp"]:Embed(Type,
											"**Comando:** Compra com Coins" ..
											"\n**Passaporte:** " .. Passport ..
											"\n**Nome:** " .. (Identity and (Identity.name .. " " .. Identity.name2) or "N/A") ..
											"\n**Item:** " .. Amount .. "x " .. itemName(Item) ..
											"\n**Preço:** " .. CoinsPrice .. " coins" ..
											"\n**CDS de Compra:** " .. formatCoords(playerCoords) ..
											"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S")
										)
									end
									
									TriggerClientEvent("sounds:Private",source,"cash",0.1)
								else
									TriggerClientEvent("Notify",source,"negado","Coins insuficientes.","Atenção",5000)
								end
							else
								TriggerClientEvent("Notify",source,"negado","Você precisa de <b>"..CoinsPrice.." coins</b> mas possui apenas <b>"..UserCoins.." coins</b>.",5000)
							end
						end
					elseif List[Type]["Type"] == "Dual" then
						if List[Type]["CashList"] and List[Type]["CashList"][Item] then
							if vRP.PaymentFull(Passport, List[Type]["CashList"][Item] * Amount) then
								vRP._GenerateItem(Passport,Item,Amount,false,tonumber(Slot))
								TriggerClientEvent("sounds:Private",source,"cash",0.1)
								
								if List[Type]['webhook'] == true then
									local playerCoords = vRP.GetEntityCoords(source)
									local Identity = vRP.Identity(Passport)
									exports["vrp"]:Embed(Type,
										"**Comando:** Compra com Dinheiro" ..
										"\n**Passaporte:** " .. Passport ..
										"\n**Nome:** " .. (Identity and (Identity.name .. " " .. Identity.name2) or "N/A") ..
										"\n**Item:** " .. Amount .. "x " .. itemName(Item) ..
										"\n**Preço:** $" .. (List[Type]["CashList"][Item] * Amount) ..
										"\n**CDS de Compra:** " .. formatCoords(playerCoords) ..
										"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S")
									)
								end
							end
						elseif List[Type]["GemsList"] and List[Type]["GemsList"][Item] then
							local Identity = vRP.Identity(Passport)
							local GemsPrice = List[Type]["GemsList"][Item] * Amount
							local UserGems = vRP.UserGemstone(Identity.license)
							
							if UserGems >= GemsPrice then
								if vRP.PaymentGems(Passport, GemsPrice) then
									vRP._GenerateItem(Passport,Item,Amount,false,tonumber(Slot))
									TriggerClientEvent("sounds:Private",source,"cash",0.1)
									
									if List[Type]['webhook'] == true then
										local playerCoords = vRP.GetEntityCoords(source)
										local Identity = vRP.Identity(Passport)
										exports["vrp"]:Embed(Type,
											"**Comando:** Compra com Coins (Dual)" ..
											"\n**Passaporte:** " .. Passport ..
											"\n**Nome:** " .. (Identity and (Identity.name .. " " .. Identity.name2) or "N/A") ..
											"\n**Item:** " .. Amount .. "x " .. itemName(Item) ..
											"\n**Preço:** " .. GemsPrice .. " coins" ..
											"\n**CDS de Compra:** " .. formatCoords(playerCoords) ..
											"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S")
										)
									end
								else
									TriggerClientEvent("Notify",source,"negado","Coins insuficientes.",5000)
								end
							else
								TriggerClientEvent("Notify",source,"negado","Você precisa de <b>"..GemsPrice.." coins</b> mas possui apenas <b>"..UserGems.." coins</b>.",5000)
							end
						end
					elseif List[Type]["Type"] == "Cash" then
						if List[Type]["List"][Item] then
							if vRP.PaymentFull(Passport,List[Type]["List"][Item] * Amount) then
								if Item == "identity" then
									vRP._GiveItem(Passport,Item.."-"..Passport,Amount,false,Slot)
								elseif Item == "fidentity" then
									local Identity = vRP.Identity(Passport)
									if Identity then
										if Identity["sex"] == "M" then
											vRP._Query("fidentity/NewIdentity",{ name = MaleName[math.random(#MaleName)],name2 = RandomName[math.random(#RandomName)],blood = math.random(4) })
										else
											vRP._Query("fidentity/NewIdentity",{ name = FemaleName[math.random(#FemaleName)],name2 = RandomName[math.random(#RandomName)],blood = math.random(4) })
										end

										local Identity = vRP.Identity(Passport)
										local Consult = vRP.Query("fidentity/GetIdentity")
										if Consult[1] then
											vRP._GiveItem(Passport,Item.."-"..Consult[1]["id"],Amount,false,Slot)
										end
									end
								else
									if itemChest(Item) then
										vRP._GenerateChest(Passport,Item,Amount,Slot)
									else
										vRP._GenerateItem(Passport,Item,Amount,false,tonumber(Slot))
									end

									if Type == "Police" and List[Type]['webhook'] == "policeShop" then
										local itemPrice = List[Type]["List"][Item] or 0
										local totalPrice = itemPrice * Amount
										local playerCoords = vRP.GetEntityCoords(source)
										SendPoliceShopWebhook(Passport, itemName(Item), Amount, totalPrice, playerCoords)
									elseif List[Type]['webhook'] == true then
										local playerCoords = vRP.GetEntityCoords(source)
										local Identity = vRP.Identity(Passport)
										exports["vrp"]:Embed(Type,
											"**Comando:** Compra com Dinheiro" ..
											"\n**Passaporte:** " .. Passport ..
											"\n**Nome:** " .. (Identity and (Identity.name .. " " .. Identity.name2) or "N/A") ..
											"\n**Item:** " .. Amount .. "x " .. itemName(Item) ..
											"\n**Preço:** $" .. (List[Type]["List"][Item] * Amount) ..
											"\n**CDS de Compra:** " .. formatCoords(playerCoords) ..
											"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S")
										)
									end

									if Item == "WEAPON_PETROLCAN" then
										vRP._GenerateItem(Passport,"WEAPON_PETROLCAN_AMMO",4500,false)
									end
								end

								TriggerClientEvent("sounds:Private",source,"cash",0.1)
							end
						end
					elseif List[Type]["Type"] == "Consume" then
						if vRP.TakeItem(Passport,List[Type]["Item"],parseInt(List[Type]["List"][Item] * Amount)) then
							vRP._GenerateItem(Passport,Item,Amount,false,tonumber(Slot))
							if List[Type]['webhook'] == true then
								local playerCoords = vRP.GetEntityCoords(source)
								local Identity = vRP.Identity(Passport)
								local consumedQty = parseInt(List[Type]["List"][Item] * Amount)
								exports["vrp"]:Embed(Type,
									"**Comando:** Troca (consumo)" ..
									"\n**Passaporte:** " .. Passport ..
									"\n**Nome:** " .. (Identity and (Identity.name .. " " .. Identity.name2) or "N/A") ..
									"\n**Item recebido:** " .. Amount .. "x " .. itemName(Item) ..
									"\n**Consumido:** " .. consumedQty .. "x " .. itemName(List[Type]["Item"]) ..
									"\n**CDS:** " .. formatCoords(playerCoords) ..
									"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S")
								)
							end
							if string.find(Item, "vouncher") or string.find(Item, "voucher") then
								TriggerClientEvent("Notify",source,"success","Você resgatou com sucesso o voucher. Abra um ticket em financeiro para finalizar o seu resgate!!",10000)
							end
						else
							TriggerClientEvent("Notify",source,"important","<b>"..itemName(List[Type]["Item"]).."</b> insuficiente.","Atenção",5000)
						end
					else
						if Item == "dollars" then
							if vRP.TakeItem(Passport,List[Type]["List"][Item][1],List[Type]["List"][Item][2]) and vRP.TakeItem(Passport,"dollars2",List[Type]["List"][Item][3]) then
								vRP._GenerateItem(Passport,Item,List[Type]["Type"][Item])
								if List[Type]['webhook'] == true then
									local playerCoords = vRP.GetEntityCoords(source)
									local Identity = vRP.Identity(Passport)
									exports["vrp"]:Embed(Type,
										"**Comando:** Compra com Itens" ..
										"\n**Passaporte:** " .. Passport ..
										"\n**Nome:** " .. (Identity and (Identity.name .. " " .. Identity.name2) or "N/A") ..
										"\n**Item:** " .. List[Type]["Type"][Item] .. "x " .. itemName(Item) ..
										"\n**CDS de Compra:** " .. formatCoords(playerCoords) ..
										"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S")
									)
								end
							else
								TriggerClientEvent("Notify",source,"negado","Você não possui <b>"..itemName(List[Type]["List"][Item][1]).."</b> ou <b>"..itemName("dollars2").."</b> suficientes para este item.")
							end
						else 
							if vRP.TakeItem(Passport,List[Type]["List"][Item][1],List[Type]["List"][Item][2]) then
								vRP._GenerateItem(Passport,Item,List[Type]["Type"][Item])
								if List[Type]['webhook'] == true then
									local playerCoords = vRP.GetEntityCoords(source)
									local Identity = vRP.Identity(Passport)
									exports["vrp"]:Embed(Type,
										"**Comando:** Compra com Itens" ..
										"\n**Passaporte:** " .. Passport ..
										"\n**Nome:** " .. (Identity and (Identity.name .. " " .. Identity.name2) or "N/A") ..
										"\n**Item:** " .. List[Type]["Type"][Item] .. "x " .. itemName(Item) ..
										"\n**CDS de Compra:** " .. formatCoords(playerCoords) ..
										"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S")
									)
								end
							else
								TriggerClientEvent("Notify",source,"negado","Você não possui <b>"..itemName(List[Type]["List"][Item][1]).."</b> suficientes para este item.")
							end
						end
					end
				else
					TriggerClientEvent("Notify",source,"negado","Mochila cheia.","important",5000)
				end
			elseif List[Type]["Mode"] == "Sell" then
				local Split = splitString(Item)[1]

				if List[Type]["List"][Split] then
					local itemPrice = List[Type]["List"][Split]

					if itemPrice > 0 and vRP.CheckDamaged(Item) then
						TriggerClientEvent("Notify",source,"important","Itens danificados não podem ser vendidos.",5000)
						TriggerClientEvent("shops:Update", source, "Request")
						return false
					end

					if List[Type]["Type"] == "Cash" then
						if Passport and Item and Amount and Slot then
							if vRP.TakeItem(Passport,Item,Amount,true,Slot) then
								if itemPrice > 0 then
									vRP._GenerateItem(Passport,"dollars",parseInt(itemPrice * Amount),false)
									TriggerClientEvent("sounds:Private",source,"cash",0.1)
								end
							end
						end
					elseif List[Type]["Type"] == "Illegal" then
						if vRP.TakeItem(Passport,Item,Amount,true,Slot) then
							if itemPrice > 0 then
								vRP._GenerateItem(Passport,"dollars2",parseInt(itemPrice * Amount),false)
								TriggerClientEvent("sounds:Private",source,"cash",0.1)
							end
						end
					elseif List[Type]["Type"] == "Consume" then
						if vRP.TakeItem(Passport,Item,Amount,true,Slot) then
							if itemPrice > 0 then
								vRP._GenerateItem(Passport,List[Type]["Item"],parseInt(itemPrice * Amount),false)
							end
						end
					end
				end
			end
		end

		TriggerClientEvent("shops:Update", source, "Request")
	end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- POPULATESLOT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("shops:populateSlot")
AddEventHandler("shops:populateSlot",function(Item,Slot,Target,Amount)
	local source = source
	local Amount = parseInt(Amount,true)
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.TakeItem(Passport,Item,Amount,false,Slot) then
			vRP._GiveItem(Passport,Item,Amount,false,Target)
			TriggerClientEvent("shops:Update", source, "Request")
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- UPDATESLOT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterServerEvent("shops:updateSlot")
AddEventHandler("shops:updateSlot",function(Item,Slot,Target,Amount)
	local source = source
	local Slot = tostring(Slot)
	local Target = tostring(Target)
	local Amount = parseInt(Amount,true)
	local Passport = vRP.Passport(source)
	if Passport then
		local Inv = vRP.Inventory(Passport)
		if Inv[Slot] and Inv[Target] and Inv[Slot]["item"] == Inv[Target]["item"] then
			if vRP.TakeItem(Passport,Item,Amount,false,Slot) then
				vRP._GiveItem(Passport,Item,Amount,false,Target)
			end
		else
			vRP._SwapSlot(Passport,Slot,Target)
		end

		TriggerClientEvent("shops:Update", source, "Request")
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SHOPS:BUYGASOLINE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("shops:BuyGasoline")
AddEventHandler("shops:BuyGasoline",function()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if vRP.Request(source,"Posto de Gasolina","Comprar <b>1x "..itemName("WEAPON_PETROLCAN").."</b> com <b>4.500 Litros</b> pagando <b>$375 "..itemName("dollars").."</b>?") then
			if vRP.PaymentFull(Passport,375) then
				vRP._GenerateItem(Passport,"WEAPON_PETROLCAN",1,true)
				vRP._GenerateItem(Passport,"WEAPON_PETROLCAN_AMMO",4500,true)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SHOPS:PUBLICSHOPS
-----------------------------------------------------------------------------------------------------------------------------------------
local PublicShops = {
	["Mechanic01Public"] = {
		["Permission"] = "Mechanic01",
		["Range"] = 70,
		["Message"] = "Existem <b>Mecânicos</b> em serviço próximos, procure atendimento com eles."
	},
	["Mechanic02Public"] = {
		["Permission"] = "Mechanic02",
		["Range"] = 70,
		["Message"] = "Existem <b>Mecânicos</b> em serviço próximos, procure atendimento com eles."
	},
	["Paramedic01Public"] = {
		["Permission"] = "Paramedic01",
		["Range"] = 70,
		["Message"] = "Existem <b>Medicos</b> em serviço próximos, procure atendimento com eles."
	},
	-- ["Paramedic02Public"] = {
	-- 	["Permission"] = "Paramedic02",
	-- 	["Range"] = 70,
	-- 	["Message"] = "Existem <b>Medicos</b> em serviço próximos, procure atendimento com eles."
	-- },
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKRANGESERVICE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.CheckRangeService(ShopName)
	local source = source
	local Passport = vRP.Passport(source)
	
	if Passport then
		if PublicShops[ShopName] then
			local config = PublicShops[ShopName]
			local playerCoords = vRP.GetEntityCoords(source)
			
			if not playerCoords then
				return false
			end
			
			local Service, Total = vRP.NumPermission(config["Permission"])
			
			if Total == 0 then
				return true
			end
			
			for k, targetSource in pairs(Service) do
				if targetSource and targetSource > 0 then
					local targetCoords = vRP.GetEntityCoords(targetSource)
					
					if targetCoords then
						local distance = #(playerCoords - targetCoords)
						
						if distance <= config["Range"] then
							TriggerClientEvent("Notify", source, "important", config["Message"], 5000)
							return false
						end
					end
				end
			end
			return true
		end
		
		return true
	end
	
	return false
end
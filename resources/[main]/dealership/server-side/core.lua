-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Soul = {}
Tunnel.bindInterface("dealership",Soul)
vCLIENT = Tunnel.getInterface("dealership")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Active = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- VERIFY
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Verify()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if exports.bank:hasFines(Passport) then
			TriggerClientEvent("Notify",source,"importante","Você possui multas pendentes.",10000)
			return false
		end

		if exports["hud"]:Wanted(Passport,source) and exports["hud"]:Reposed(Passport) then
			return false
		end
	end

	return true
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- BUY
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Buy(Name)
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		local Identity = vRP.Identity(Passport)

		if not Active[Passport] then
			Active[Passport] = true

			if VehicleGems(Name) > 0 then
				Active[Passport] = nil
			else
				if VehicleMode(Name) == "Rental" then
					TriggerClientEvent("Notify",source,"importante","Veiculo não liberado pra compra",3000)
					Active[Passport] = nil
					return
				end

				local vehicle = vRP.Query("vehicles/selectVehicles",{ Passport = Passport, vehicle = Name })
				if vehicle[1] then
					TriggerClientEvent("Notify",source,"importante","Já possui um <b>"..VehicleName(Name).."</b>.",3000)
					Active[Passport] = nil
					return
				else
					if VehicleMode(Name) == "Work" then
						if vRP.PaymentFull(Passport,VehiclePrice(Name)) then
							vRP._Query("vehicles/addVehicles",{ Passport = Passport, vehicle = Name, plate = vRP.GeneratePlate(), work = "true" })
							TriggerClientEvent("Notify",source, "sucess", "Compra concluída.", 5000)
						else
							TriggerClientEvent("Notify",source, "negado", "<b>Dólares</b> insuficientes.", 5000)
						end
					else

						local AmountGarages = exports["oxmysql"]:query_async("SELECT garages FROM characters WHERE id = @id", { id = Passport })
						local AmountVehicle = exports["oxmysql"]:query_async("SELECT vehicle FROM vehicles WHERE Passport = @Passport AND work = @work", { Passport = Passport, work = "false" })

                        local garageAmount = 0
                        for k, v in pairs(AmountVehicle) do
                            if VehicleClass(v["vehicle"]) ~= "Importados" then
                                garageAmount = garageAmount + 1
                            end
                        end

						if parseInt(AmountGarages[1]["garages"]) <= garageAmount then
							TriggerClientEvent("Notify",source,"importante","Você atingiu o limite máximo de veículos em sua garagem",3000)
							Active[Passport] = nil
							return
						end

						local DiscountValue = 0
						local DiscountTable = {
							["Fotografo"] = { ["Discount"] = 5 },
							["Tiktok"] = { ["Discount"] = 5 },
							["Influencer"] = { ["Discount"] = 5 },
							["Streamer"] = { ["Discount"] = 5 },
							["Friends"] = { ["Discount"] = 25 },
							["Xtranho"] = { ["Discount"] = 35 },
							["Brasil"] = { ["Discount"] = 35 },
							["Valorant"] = { ["Discount"] = 35 },
							["Bobesponja"] = { ["Discount"] = 35 },
							["Praiano"] = { ["Discount"] = 35 },
							["Kwpass"] = { ["Discount"] = 35 },
							["Gvypass"] = { ["Discount"] = 35 },
							["Fnaf"] = { ["Discount"] = 35 },
							["Folia"] = { ["Discount"] = 35 },
							["Panico"] = { ["Discount"] = 35 },
							["SagradoProfano"] = { ["Discount"] = 35 },
							["Chihiro"] = { ["Discount"] = 35 },
							["Ohana"] = { ["Discount"] = 35 },
							["Hellokitty"] = { ["Discount"] = 35 },
							["Labubu"] = { ["Discount"] = 35 },
							["Runners"] = { ["Discount"] = 30 },
							["Grinch"] = { ["Discount"] = 30 },
							["Natal"] = { ["Discount"] = 35 },
							["Stranger"] = { ["Discount"] = 35 },
							["Mario"] = { ["Discount"] = 40 },
							["Pernalonga"] = { ["Discount"] = 30 },
							["Pascoa"] = { ["Discount"] = 30 },
							["Lolabugs"] = { ["Discount"] = 30 },
						}

						for Group,Table in pairs(DiscountTable) do
							if vRP.HasGroup(Passport,Group) then
								DiscountValue = Table["Discount"]
							end
						end

						local DiscountPrice = VehiclePrice(Name) * (DiscountValue / 100)
						local FinalPrice = VehiclePrice(Name) - DiscountPrice

						local VehiclePrice = VehiclePrice(Name)

						if vRP.Request(source,"Comprar <b>"..VehicleName(Name).."</b> por <b>$"..parseFormat(FinalPrice).."</b> dólares?","Sim, concluír pagamento","Não, mudei de ideia") then
							if vRP.PaymentFull(Passport,FinalPrice) then
								vRP._Query("vehicles/addVehicles",{ Passport = Passport, vehicle = Name, plate = vRP.GeneratePlate(), work = "false" })
								exports["vrp"]:Embed("buycar",
									"**Passaporte:** " .. Passport ..
									"\n**Carro:** " .. Name ..
									"\n**Valor:** " .. FinalPrice ..
									os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S"),
								0xa3c846)
								TriggerClientEvent("Notify",source, "sucess", "Compra concluída.", 5000)
							else
								TriggerClientEvent("Notify",source, "negado", "<b>Dólares</b> insuficientes.", 5000)
							end
						end
					end
				end
	
				Active[Passport] = nil
			end
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHECKDRIVE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.CheckDrive()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		if not Active[Passport] then
			Active[Passport] = true

			if not exports["hud"]:Wanted(Passport) then
				if vRP.Request(source,"Iniciar o teste por <b>$500</b> dólares?","Sim, iniciar o teste","Não, volto depois") then
					if vRP.PaymentFull(Passport,500) then
						TriggerEvent("vRP:BucketServer",source,"Enter",Passport)
						Active[Passport] = nil

						return true
					else
						TriggerClientEvent("Notify",source, "negado", "<b>Dólares</b> insuficientes.", 5000)
					end
				end
			end

			Active[Passport] = nil
		end
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- REMOVEDRIVE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.RemoveDrive()
	local source = source
	local Passport = vRP.Passport(source)
	if Passport then
		TriggerEvent("vRP:BucketServer",source,"Exit")
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DISCONNECT
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("Disconnect",function(Passport)
	if Active[Passport] then
		Active[Passport] = nil
	end
end)
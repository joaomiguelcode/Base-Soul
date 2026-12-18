-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- LIST
-----------------------------------------------------------------------------------------------------------------------------------------
local List = {
		{ vec3(-1234.11,-264.84,37.78),"Coffeeshop",1.0 },
		{ vec3(137.49,-1290.05,29.25),"Vanilla",1.0 },
	-- { vec3(-2002.61,-540.83,13.06),"Paradise",1.0 },
		{ vec3(1082.56,-692.82,58.54),"Minichefs",1.0 },
		{ vec3(-1172.59,-1532.55,4.58),"Yummy",1.0 },

		{ vec3(84.6,-369.07,49.49),"Police",1.0 },
		{ vec3(83.77,-370.81,49.49),"Police",1.0 },
		{ vec3(-559.25,-2378.04,15.59),"Police",1.0 },
		{ vec3(412.51,47.33,97.98),"Police",1.0 },
		{ vec3(-1100.16,-825.04,14.27),"Police",1.0 },
		{ vec3(-449.3,6012.6,31.71),"Police",1.0 },
		{ vec3(822.68,-2955.08,1.79),"Police",1.0 },
		{ vec3(440.93,-978.9,30.68),"Police",1.0 },

	
		{ vec3(-2785.01,-78.89,18.6),"Paramedic01",1.0 },
		-- { vec3(1822.24,3686.5,34),"Paramedic02",1.0 },
		{ vec3(-1039.04,-1400.78,5.09),"Bombeiro",1.0 },
		{ vec3(818.63,-903.09,26.66),"Mechanic01",1.0 },
		{ vec3(2747.85,3507.43,55.4),"Mechanic02",1.0 },

		{ vec3(-586.95,-935.09,23.81),"Jornal",1.0 },
		{ vec3(350.67,6632.77,28.75),"Juridico",1.0 },
		{ vec3(1044.7,4303.71,41.96),"Clubinho",1.0 },
		{ vec3(349.52,3553.18,35.28),"Escolinha",1.0 },

		{ vec3(-586.4,-932.16,23.81),"Fotografo",1.0 },

		{ vec3(369.87,3564.97,35.27),"Kids",1.0 },
		{ vec3(-372.54,290.29,85.5),"Hookies",1.0 },

		-- UPDATES DE MARÇO
		{ vec3(-1384.8,-592.33,30.31),"Bahamas",1.0 },
		{ vec3(-1840.6,-1174.86,13.13),"Blesseds",1.0 },
		{ vec3(-573.96,-1068.13,22.36),"Tokyocafe",1.0 },
		{ vec3(-255.37,6322.9,32.42),"AssistenteSocial",1.0 },
        { vec3(602.18,748.2,203.5), "Tarot", 1.0 },

}

-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADSTART
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
	for Number = 1,#List do
		exports["target"]:AddCircleZone("Service:"..List[Number][2].."-"..Number,List[Number][1],0.55,{
			name = "Service:"..List[Number][2].."-"..Number,
			heading = 0.0
		},{
			shop = Number,
			Distance = List[Number][3],
			options = {
				{
					label = "Entrar em Serviço",
					event = "service:Toggle",
					tunnel = "shop"
				}
			}
		})
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- SERVICE:TOGGLE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("service:Toggle")
AddEventHandler("service:Toggle",function(Service)
	if not exports["hud"]:Wanted() then
		if List[Service] then
			TriggerServerEvent("service:Toggle",List[Service][2],Service)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SERVICE:UPDATELABEL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("service:UpdateLabel")
AddEventHandler("service:UpdateLabel", function(Service, Number, isInService)
	local zoneName = "Service:"..Service.."-"..Number
	local label = isInService and "Sair de Serviço" or "Entrar em Serviço"
	
	exports["target"]:LabelText(zoneName, label)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- SERVICE:LABEL
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("service:Label")
AddEventHandler("service:Label", function(Service,Text)
	if Service == "Paramedic01" then
		exports["target"]:LabelText("Service:Paramedic01-8",Text)
	elseif Service == "Paramedic02" then
		exports["target"]:LabelText("Service:Paramedic02-9",Text)
	elseif Service == "Bombeiro" then
		exports["target"]:LabelText("Service:Bombeiro-16",Text)
    elseif Service == "Police" then
		-- TriggerServerEvent("service:ClearItens")
		exports["target"]:LabelText("Service:Police-7",Text)
	elseif Service == "Dip" then
		-- TriggerServerEvent("service:ClearItens")
		exports["target"]:LabelText("Service:Dip",Text)
	elseif Service == "PoliceNorte" then
		-- TriggerServerEvent("service:ClearItens")
		exports["target"]:LabelText("Service:PoliceNorte-10",Text)
	elseif Service == "Mechanic01" then
		exports["target"]:LabelText("Service:Mechanic01-10",Text)
	elseif Service == "Mechanic02" then
		exports["target"]:LabelText("Service:Mechanic02-11",Text)
	else
		for i = 1, #List do
			if List[i][2] == Service then
				exports["target"]:LabelText("Service:"..Service.."-"..i, Text)
				break
			end
		end
	end
end)
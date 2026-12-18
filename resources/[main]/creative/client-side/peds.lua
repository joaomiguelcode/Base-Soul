-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local localPeds = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- LIST
-----------------------------------------------------------------------------------------------------------------------------------------
local List = {
    -- { -- Desfibrilador
	--     Distance = 40,
	--     Coords = { 189.39,-1623.04,29.81,48.19 },
	--     Model = "s_m_y_fireman_01",
	--     anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
    -- },
    -- { -- Mecanica
	--     Distance = 40,
	--     Coords = { -1107.87,-2045.52,13.29,311.82 },
	--     Model = "s_m_y_xmech_01",
	--     anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
    -- },
    --  { -- Mecanica Norte
	--     Distance = 40,
	--     Coords = { 2746.9,3464.01,55.71,255.12 },
	--     Model = "s_m_y_xmech_01",
	--     anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
    -- },
    --  { -- Hospital Norte
	--     Distance = 40,
	--     Coords = { 1832.76,3687.99,34.9,158.75 },
	--     Model = "s_m_m_doctor_01",
	--     anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
    -- },
	  { -- Agencia Empregos
	    Distance = 40,
	    Coords = { -59.36,6524.18,31.49,306.15 },
	    Model = "a_m_y_business_02",
	    anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
    },
	  { -- Agencia Empregos
	    Distance = 40,
	    Coords = { 22.01,-1604.04,29.35,53.86 },
	    Model = "a_m_y_business_02",
	    anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
    },
	{ -- Agencia Empregos
	    Distance = 40,
	    Coords = { -604.72,-1594.21,26.89,340.16 },
	    Model = "s_m_y_dockwork_01",
	    anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
    },
	{ -- IMOBILIARIA
	    Distance = 40,
	    Coords = { -1379.8,-477.71,72.03,99.22 },
	    Model = "a_f_y_business_02",
	    anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
    },
	{ -- Minerador
	    Distance = 40,
	    Coords = { 1068.1,-2004.29,32.08,113.39 },
	    Model = "ig_terry",
	    anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
    },
	{ -- Minerador
	    Distance = 40,
	    Coords = { -56.8,6521.54,31.49,311.82 },
	    Model = "ig_terry",
	    anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
    },
	{ -- Impound
	    Distance = 40,
	    Coords = { 409.06,-1622.88,29.28,235.28 },
	    Model = "s_m_y_armymech_01",
	    anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
    },
	{ -- PetShop
	    Distance = 40,
	    Coords = { 563.65,2752.95,42.87,189.93 },
	    Model = "a_f_y_business_04",
	    anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
    },
	{ -- Leiteiro
	    Distance = 40,
	    Coords = { 877.11,-133.05,78.74,340.16 },
	    Model = "a_m_m_farmer_01",
	    anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
    },
	{ -- Kart
	    Distance = 40,
	    Coords = { -149.68,-2153.77,16.7,11.34 },
	    Model = "a_m_y_genstreet_01",
	    anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
    },
    --  { -- Hospital SUL
	--     Distance = 40,
	--     Coords = { -2790.42,-66.38,18.6,232.45 },
	--     Model = "s_m_m_doctor_01",
	--     anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
    -- },
    { -- ILEGAL
	    Distance = 40,
	    Coords = { 580.51,2670.32,38.47,5.67},
	    Model = "s_m_y_blackops_01",
	    anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
    },
    { -- ILEGAL
	    Distance = 40,
	    Coords = { 575.45,2665.26,41.85,229.61},
	    Model = "cs_beverly",
	    anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
    },
    { -- ILEGAL
	    Distance = 40,
	    Coords = { 573.88,2676.76,38.47,187.09},
	    Model = "cs_beverly",
	    anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
    },
    { -- ILEGAL
	    Distance = 40,
	    Coords = { 568.5,2673.91,38.47,187.09},
	    Model = "s_m_y_blackops_01",
	    anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
    },
	{ -- ROTA DE DROGAS
		Distance = 40,
		Coords = { -580.42,2670.2,38.47,8.51},
		Model = "s_m_y_pestcont_01",
		anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
	},
		{ -- PEDS 2
		Distance = 40,
		Coords = { 585.84,2676.6,38.47,198.43},
		Model = "s_m_y_pestcont_01",
		anim = { "anim@heists@heist_corona@single_team","single_team_loop_boss" } 
	},
	
	-- MERCADO DE VENDAS

	{ -- MERCADO DE DROGAS
		Distance = 40,
		Coords = { -566.58,241.53,74.88,175.75 },
		Model = "mp_m_shopkeep_01",
		anim = { "anim@heists@heist_corona@single_team", "single_team_loop_boss" }
	},
	{ -- MERCADO DE DROGAS
		Distance = 40,
		Coords = { 689.32, -1011.49, 22.78, 272.13 },
		Model = "mp_m_shopkeep_01",
		anim = { "anim@heists@heist_corona@single_team", "single_team_loop_boss" }
	},
	{ -- MERCADO DE DROGAS
		Distance = 40,
		Coords = { 95.44, -1810.54, 27.08, 232.45 },
		Model = "mp_m_shopkeep_01",
		anim = { "anim@heists@heist_corona@single_team", "single_team_loop_boss" }
	},
	{ -- MERCADO DE DROGAS
		Distance = 40,
		Coords = { -4568.33,1483.3,31.76,209.77 },
		Model = "mp_m_shopkeep_01",
		anim = { "anim@heists@heist_corona@single_team", "single_team_loop_boss" }
	},
	{ -- MERCADO DE SUMMER
		Distance = 40,
		Coords = { -1294.49,-1759.38,2.09,130.4 },
		Model = "a_f_y_beach_01",
		anim = { "anim@heists@heist_corona@single_team", "single_team_loop_boss" }
	},

	{ -- CLUBINHO
		Distance = 40,
		Coords = { -2510.2,3614.99,13.7,255.12 },
		Model = "ig_mrsphillips",
		anim = { "anim@heists@heist_corona@single_team", "single_team_loop_boss" }
	},

	{ -- JORNAL
		Distance = 40,
		Coords = { -609.38,-934.48,23.86,274.97 },
		Model = "cs_tom",
		anim = { "anim@heists@heist_corona@single_team", "single_team_loop_boss" }
	},

	{ -- SHO BREVE POLICIA
		Distance = 40,
		Coords = { -565.52,-2379.78,14.76,320.32 },
		Model = "s_m_m_fiboffice_02",
		anim = { "anim@heists@heist_corona@single_team", "single_team_loop_boss" }
	},

    { -- GASOLINA POLICIA 1
		Distance = 40,
		Coords = { -513.11,-2379.33,13.93,229.61},
		Model = "s_m_m_fiboffice_02",
		anim = { "anim@heists@heist_corona@single_team", "single_team_loop_boss" }
	},

    { -- GASOLINA POLICIA 2
		Distance = 40,
		Coords = { 1634.47,2637.45,45.56,175.75},
		Model = "s_m_m_fiboffice_02",
		anim = { "anim@heists@heist_corona@single_team", "single_team_loop_boss" }
	},

}
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADLIST
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		local Ped = PlayerPedId()
		local Coords = GetEntityCoords(Ped)

		for Number = 1,#List do
			local Distance = #(Coords - vec3(List[Number]["Coords"][1],List[Number]["Coords"][2],List[Number]["Coords"][3]))
			if Distance <= List[Number]["Distance"] then
				if not localPeds[Number] then
					if LoadModel(List[Number]["Model"]) then
						localPeds[Number] = CreatePed(4,List[Number]["Model"],List[Number]["Coords"][1],List[Number]["Coords"][2],List[Number]["Coords"][3] - 1,List[Number]["Coords"][4],false,false)
						SetPedArmour(localPeds[Number],100)
						SetEntityInvincible(localPeds[Number],true)
						FreezeEntityPosition(localPeds[Number],true)
						SetBlockingOfNonTemporaryEvents(localPeds[Number],true)

						SetModelAsNoLongerNeeded(List[Number]["Model"])

						if List[Number]["Model"] == "s_f_y_casino_01" then
							SetPedDefaultComponentVariation(localPeds[Number])
							SetPedComponentVariation(localPeds[Number],0,3,0,0)
							SetPedComponentVariation(localPeds[Number],1,0,0,0)
							SetPedComponentVariation(localPeds[Number],2,3,0,0)
							SetPedComponentVariation(localPeds[Number],3,0,1,0)
							SetPedComponentVariation(localPeds[Number],4,1,0,0)
							SetPedComponentVariation(localPeds[Number],6,1,0,0)
							SetPedComponentVariation(localPeds[Number],7,1,0,0)
							SetPedComponentVariation(localPeds[Number],8,0,0,0)
							SetPedComponentVariation(localPeds[Number],10,0,0,0)
							SetPedComponentVariation(localPeds[Number],11,0,0,0)
							SetPedPropIndex(localPeds[Number],1,0,0,false)
						end

						if List[Number]["Model"] == "mp_m_freemode_01" then

							SetPedHeadBlendData(localPeds[Number],25,0,0,21,10,0,0.73000001907348,0.80000001192092,0.0,false)
							SetPedComponentVariation(localPeds[Number],2,12,0,0)
							SetPedHairColor(localPeds[Number],61,29)
							SetPedEyeColor(localPeds[Number],31)

							local faceFeatures = {
								[0] = -0.57,
								[1] = -0.06,
								[2] = 0.02,
								[3] = 0.21,
								[4] = 0.0,
								[5] = 0.0,
								[6] = 1.0,
								[7] = 0.0,
								[8] = -0.01,
								[9] = -0.28,
								[10] = 0.12,
								[11] = 0.0,
								[12] = 0.0,
								[13] = -0.03,
								[14] = -0.19,
								[15] = 0.5,
								[16] = 0.0,
								[17] = 0.07,
								[18] = 0.0,
								[19] = 0.0
							}

							SetPedHeadOverlay(localPeds[Number],1,3,1.0)
							SetPedHeadOverlay(localPeds[Number],2,12,1.0)
							SetPedHeadOverlay(localPeds[Number],4,50,1.0)
							SetPedHeadOverlay(localPeds[Number],9,0,1.0)
							SetPedHeadOverlay(localPeds[Number],10,6,1.0)

							SetPedHeadOverlayColor(localPeds[Number],1,1,61,61)
							SetPedHeadOverlayColor(localPeds[Number],2,1,61,61)
							SetPedHeadOverlayColor(localPeds[Number],4,2,-1,-1)
							SetPedHeadOverlayColor(localPeds[Number],9,0,0,0)
							SetPedHeadOverlayColor(localPeds[Number],10,1,0,0)

							for index, key in pairs(faceFeatures) do
								SetPedFaceFeature(localPeds[Number],index,key)
							end

							-- CLOTHES
							SetPedComponentVariation(localPeds[Number],1,121,0,2) -- MASCARA
							SetPedPropIndex(localPeds[Number],1,0,0,false)
						end

						if List[Number]["anim"] ~= nil then
							if LoadAnim(List[Number]["anim"][1]) then
								TaskPlayAnim(localPeds[Number],List[Number]["anim"][1],List[Number]["anim"][2],4.0,4.0,-1,1,0,0,0,0)
							end
						end
					end
				end
			else
				if localPeds[Number] then
					if DoesEntityExist(localPeds[Number]) then
						DeleteEntity(localPeds[Number])
					end

					localPeds[Number] = nil
				end
			end
		end

		Wait(1000)
	end
end)
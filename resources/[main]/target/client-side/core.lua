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
vSERVER = Tunnel.getInterface("target")
Tunnel.bindInterface("target",Soul)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Zones = {}
local Models = {}
local Selected = {}
local Sucess = false
local Treatment = false
local inStretcher = false
local TreatmentTimer = 0
LocalPlayer["state"]["Target"] = false
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADRENALINE
-----------------------------------------------------------------------------------------------------------------------------------------
local Adrenaline = {
	{ 1266.55,-995.43,65.01 },
	{ 1196.88,-3314.8,3.98 },
	{ 1641.78,970.55,120.39 },
	{ 1213.3,-238.87,75.77 },
	{ -2659.21,1171.01,153.7 },
	{ -1884.01,2061.78,140.98 },
	{ 2143.31,192.91,230.39 },
	{ -1605.78,-837.12,10.09 },
	{ 1235.27,2727.21,38.6 },
	{ 2515.81,4095.22,38.91 },
	{ -32.45,230.84,109.56 },
	{ -328.41,-2770.41,5.36 },
	{ -854.13,-2155.8,97.81 },
	{ 2839.94,4726.51,51.16 },
	{ -693.33,2767.55,44.87 },
	{ -455.4,1617.95,356.95 },
	{ 2449.97,2379.13,64.27 },
	{ 1282.55,-1753.51,52.02 },
	{ -217.09,-1623.82,35.03 },
	{ 107.57,-1975.72,20.96 },
	{ -560.49,286.45,85.38 },
	{ -3002.96,854.19,-7.45 }
}

-----------------------------------------------------------------------------------------------------------------------------------------
-- FUELS
-----------------------------------------------------------------------------------------------------------------------------------------
local Fuels = {
	{ 273.83,-1253.46,28.29 },
	{ 273.83,-1261.29,28.29 },
	{ 273.83,-1268.63,28.29 },
	{ 265.06,-1253.46,28.29 },
	{ 265.06,-1261.29,28.29 },
	{ 265.06,-1268.63,28.29 },
	{ 256.43,-1253.46,28.29 },
	{ 256.43,-1261.29,28.29 },
	{ 256.43,-1268.63,28.29 },
	{ 2680.90,3266.40,54.39 },
	{ 2678.51,3262.33,54.39 },
	{ -2104.53,-311.01,12.16 },
	{ -2105.39,-319.21,12.16 },
	{ -2106.06,-325.57,12.16 },
	{ -2097.48,-326.48,12.16 },
	{ -2096.81,-320.11,12.16 },
	{ -2096.09,-311.90,12.16 },
	{ -2087.21,-312.81,12.16 },
	{ -2088.08,-321.03,12.16 },
	{ -2088.75,-327.39,12.16 },
	{ -2551.39,2327.11,32.24 },
	{ -2558.02,2326.70,32.24 },
	{ -2558.48,2334.13,32.24 },
	{ -2552.60,2334.46,32.24 },
	{ -2558.77,2341.48,32.24 },
	{ -2552.39,2341.89,32.24 },
	{ 186.97,6606.21,31.06 },
	{ 179.67,6604.93,31.06 },
	{ 172.33,6603.63,31.06 },
	{ 818.99,-1026.24,25.44 },
	{ 810.7,-1026.24,25.44 },
	{ 810.7,-1030.94,25.44 },
	{ 818.99,-1030.94,25.44 },
	{ 818.99,-1026.24,25.44 },
	{ 827.3,-1026.24,25.64 },
	{ 827.3,-1030.94,25.64 },
	{ 1207.07,-1398.16,34.39 },
	{ 1204.2,-1401.03,34.39 },
	{ 1210.07,-1406.9,34.39 },
	{ 1212.94,-1404.03,34.39 },
	{ 1178.97,-339.54,68.37 },
	{ 1186.4,-338.23,68.36 },
	{ 1184.89,-329.7,68.31 },
	{ 1177.46,-331.01,68.32 },
	{ 1175.71,-322.3,68.36 },
	{ 1183.13,-320.99,68.36 },
	{ 629.64,263.84,102.27 },
	{ 629.64,273.97,102.27 },
	{ 620.99,273.97,102.27 },
	{ 621.0,263.84,102.27 },
	{ 612.44,263.84,102.27 },
	{ 612.43,273.96,102.27 },
	{ 2588.41,358.56,107.66 },
	{ 2588.65,364.06,107.66 },
	{ 2581.18,364.39,107.66 },
	{ 2580.94,358.89,107.66 },
	{ 2573.55,359.21,107.66 },
	{ 2573.79,364.71,107.66 },
	{ 174.99,-1568.44,28.33 },
	{ 181.81,-1561.96,28.33 },
	{ 176.03,-1555.91,28.33 },
	{ 169.3,-1562.26,28.33 },
	{ -329.81,-1471.63,29.73 },
	{ -324.74,-1480.41,29.73 },
	{ -317.26,-1476.09,29.73 },
	{ -322.33,-1467.31,29.73 },
	{ -314.92,-1463.03,29.73 },
	{ -309.85,-1471.79,29.73 },
	{ 1786.08,3329.86,40.42 },
	{ 1785.04,3331.48,40.35 },
	{ 50.31,2778.54,57.05 },
	{ 48.92,2779.59,57.05 },
	{ 264.98,2607.18,43.99 },
	{ 263.09,2606.8,43.99 },
	{ 1035.45,2674.44,38.71 },
	{ 1043.22,2674.45,38.71 },
	{ 1043.22,2667.92,38.71 },
	{ 1035.45,2667.91,38.71 },
	{ 1209.59,2658.36,36.9 },
	{ 1208.52,2659.43,36.9 },
	{ 1205.91,2662.05,36.9 },
	{ 2539.8,2594.81,36.96 },
	{ 2001.55,3772.21,31.4 },
	{ 2003.92,3773.48,31.4 },
	{ 2006.21,3774.96,31.4 },
	{ 2009.26,3776.78,31.4 },
	{ 1684.6,4931.66,41.23 },
	{ 1690.1,4927.81,41.23 },
	{ 1705.74,6414.61,31.77 },
	{ 1701.73,6416.49,31.77 },
	{ 1697.76,6418.35,31.77 },
	{ -97.06,6416.77,30.65 },
	{ -91.29,6422.54,30.65 },
	{ -1808.71,799.96,137.69 },
	{ -1803.62,794.4,137.69 },
	{ -1797.22,800.56,137.66 },
	{ -1802.31,806.12,137.66 },
	{ -1795.93,811.97,137.7 },
	{ -1790.83,806.41,137.7 },
	{ -1438.07,-268.69,45.41 },
	{ -1444.5,-274.23,45.41 },
	{ -1435.5,-284.68,45.41 },
	{ -1429.07,-279.15,45.41 },
	{ -732.64,-932.51,18.22 },
	{ -732.64,-939.32,18.22 },
	{ -724.0,-939.32,18.22 },
	{ -724.0,-932.51,18.22 },
	{ -715.43,-932.51,18.22 },
	{ -715.43,-939.32,18.22 },
	{ -532.28,-1212.71,17.33 },
	{ -529.51,-1213.96,17.33 },
	{ -524.92,-1216.15,17.33 },
	{ -522.23,-1217.42,17.33 },
	{ -518.52,-1209.5,17.33 },
	{ -521.21,-1208.23,17.33 },
	{ -525.8,-1206.04,17.33 },
	{ -528.57,-1204.8,17.33 },
	{ -72.03,-1765.1,28.53 },
	{ -69.45,-1758.01,28.55 },
	{ -77.59,-1755.05,28.81 },
	{ -80.17,-1762.14,28.8 },
	{ -63.61,-1767.93,28.27 },
	{ -61.03,-1760.85,28.31 },
	{ 814.53,-789.63,25.251 },
	{ 812.96,-789.63,25.251 },
	{ 807.00,-789.63,25.251 },
	{ 805.42,-789.63,25.251 }
}

-----------------------------------------------------------------------------------------------------------------------------------------
-- TYRELIST
-----------------------------------------------------------------------------------------------------------------------------------------
local tyreList = {
	["wheel_lf"] = 0,
	["wheel_rf"] = 1,
	["wheel_lm"] = 2,
	["wheel_rm"] = 3,
	["wheel_lr"] = 4,
	["wheel_rr"] = 5
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- BEDS TABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Beds = {
    [1631638868] = { 0.0, 0.0 },
    [2117668672] = { 0.0, 0.0 },
    [-1498379115] = { 1.0, 90.0 },
    [-1519439119] = { 1.0, 0.0 },
    [-289946279] = { 1.0, 0.0 },
    [835950247] = { 0.0, 0.0 },
    [-1403587288] = { 0.0, 0.0 },
    [1760722572] = { 1.0, 0.0 },
}

local HPNorthBeds = {
    { coords = vec3(1839.74, 3699.95, 34.9), heading = 210.27, offset = { 1.0, 180.0 } },
    { coords = vec3(1842.73, 3701.69, 34.9), heading = 208.65, offset = { 1.0, 180.0 } },
    { coords = vec3(1845.72, 3703.35, 34.9), heading = 208.94, offset = { 1.0, 180.0 } },
    { coords = vec3(1848.55, 3705.06, 34.9), heading = 210.65, offset = { 1.0, 180.0 } },
    { coords = vec3(1851.59, 3706.75, 34.9), heading = 203.75, offset = { 1.0, 180.0 } },
    { coords = vec3(1854.42, 3708.53, 34.9), heading = 203.63, offset = { 1.0, 180.0 } },
    { coords = vec3(1849.91, 3695.99, 34.9), heading = 26.71, offset = { 1.0, 180.0 } },
    { coords = vec3(1852.77, 3697.76, 34.9), heading = 27.34, offset = { 1.0, 180.0 } },
    { coords = vec3(1855.73, 3699.51, 34.9), heading = 30.18, offset = { 1.0, 180.0 } },
    { coords = vec3(1844.20, 3700.30, 39.49), heading = 120.48, offset = { 1.0, 180.0 } },
    { coords = vec3(1862.74, 3687.51, 39.52), heading = 296.80, offset = { 1.0, 180.0 } },
    { coords = vec3(1858.62, 3701.06, 34.9), heading = 29.34, offset = { 1.0, 180.0 } },
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- GETCLOSESTHPBED
-----------------------------------------------------------------------------------------------------------------------------------------
function GetClosestHPBed(playerCoords, maxDistance)
    if not HPNorthBeds or type(HPNorthBeds) ~= "table" then
        return nil, 999
    end
    
    local closestBed = nil
    local closestDist = maxDistance or 2.0
    
    for i, bed in ipairs(HPNorthBeds) do
        if bed and bed.coords then
            local distance = #(playerCoords - bed.coords)
            if distance < closestDist then
                closestDist = distance
                closestBed = bed
            end
        end
    end
    
    return closestBed, closestDist
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- TARGET:ANIMDEITAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("target:animDeitar")
AddEventHandler("target:animDeitar", function()
    if not LocalPlayer["state"]["Handcuff"] then
        local ped = PlayerPedId()
        if GetEntityHealth(ped) >= 101 then
            local coords = GetEntityCoords(ped)
            local foundBed = false
            local bedModels = {
                1631638868, 2117668672, -1498379115, -1519439119,
                -289946279, 835950247, -1403587288,
                `shmann_ehos_resbed01`, `shmann_ehos_resbed02`,
                `shmann_ehos_resbed03`, `shmann_ehos_bed05`
            }
            for _, model in pairs(bedModels) do
                local bed = GetClosestObjectOfType(coords.x, coords.y, coords.z, 2.0, model, false, false, false)
                
                if DoesEntityExist(bed) then
                    local bedCoords = GetEntityCoords(bed)
                    local bedModel = GetEntityModel(bed)
                    local bedHeading = GetEntityHeading(bed)
                    local offset = Beds[bedModel] or { 1.0, 0.0 }
                    
                    SetEntityCoords(ped, bedCoords.x, bedCoords.y, bedCoords.z + offset[1], true, false, false, false)
                    SetEntityHeading(ped, bedHeading + offset[2] - 180.0)
                    vRP._playAnim(false, {"anim@gangops@morgue@table@", "body_search"}, true)
                    
                    foundBed = true
                    break
                end
            end

            if not foundBed then
                local NorthHPBed, distance = GetClosestHPBed(coords, 2.0)
                
                if NorthHPBed then
                    SetEntityCoords(ped, NorthHPBed.coords.x, NorthHPBed.coords.y, NorthHPBed.coords.z + NorthHPBed.offset[1], true, false, false, false)
                    SetEntityHeading(ped, NorthHPBed.heading + NorthHPBed.offset[2] - 180.0)
                    vRP._playAnim(false, {"anim@gangops@morgue@table@", "body_search"}, true)
                    
                    foundBed = true
                else
                end
            end
            
            if not foundBed then
                TriggerEvent("Notify", "error", "Nenhuma maca encontrada por perto", 3000)
            end
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- TARGET:TREATMENT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("target:Treatment")
AddEventHandler("target:Treatment", function(Number)
    if not Treatment then
        local ped = PlayerPedId()
        
        if GetEntityHealth(ped) <= 100 then
            TriggerEvent("Notify", "negado", "Você não pode iniciar o tratamento enquanto está inconsciente.", 4000)
            return
        end

        if vSERVER.HasParamedicDuty() then
            TriggerEvent("Notify", "negado", "Há paramédicos em serviço, solicite atendimento médico.", 4000)
            return
        end
        
        if vSERVER.CheckIn() then
            local coords = GetEntityCoords(ped)
            local foundBed = false
            
            local bedModels = {
                1631638868, 2117668672, -1498379115, -1519439119,
                -289946279, 835950247, -1403587288,
                `shmann_ehos_resbed01`, `shmann_ehos_resbed02`,
                `shmann_ehos_resbed03`, `shmann_ehos_bed05`
            }
            
            for _, model in pairs(bedModels) do
                local bed = GetClosestObjectOfType(coords.x, coords.y, coords.z, 2.0, model, false, false, false)
                
                if DoesEntityExist(bed) then
                    local bedCoords = GetEntityCoords(bed)
                    local bedModel = GetEntityModel(bed)
                    local bedHeading = GetEntityHeading(bed)
                    local offset = Beds[bedModel] or { 1.0, 0.0 }
                    
                    SetEntityCoords(ped, bedCoords.x, bedCoords.y, bedCoords.z + offset[1], true, false, false, false)
                    SetEntityHeading(ped, bedHeading + offset[2] - 180.0)
                    vRP._playAnim(false, {"anim@gangops@morgue@table@", "body_search"}, true)
                    
                    TriggerEvent("inventory:preventWeapon", true)
                    LocalPlayer["state"]["Commands"] = true
                    LocalPlayer["state"]["Cancel"] = true
                    TriggerEvent("paramedic:Reset")
                    
                    Treatment = true
                    foundBed = true
                    break
                end
            end
            
            if not foundBed then
                local NorthHPBed, distance = GetClosestHPBed(coords, 2.0)
                
                if NorthHPBed then
                    SetEntityCoords(ped, NorthHPBed.coords.x, NorthHPBed.coords.y, NorthHPBed.coords.z + NorthHPBed.offset[1], true, false, false, false)
                    SetEntityHeading(ped, NorthHPBed.heading + NorthHPBed.offset[2] - 180.0)
                    vRP._playAnim(false, {"anim@gangops@morgue@table@", "body_search"}, true)
                    
                    TriggerEvent("inventory:preventWeapon", true)
                    LocalPlayer["state"]["Commands"] = true
                    LocalPlayer["state"]["Cancel"] = true
                    TriggerEvent("paramedic:Reset")
                    
                    Treatment = true
                    foundBed = true
                else
                end
            end
            
            if not foundBed then
                TriggerEvent("Notify", "error", "Nenhuma maca encontrada", 3000)
            end
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADSTART
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	RegisterCommand("+entityTarget",TargetEnable)
	RegisterCommand("-entityTarget",TargetDisable)
	RegisterKeyMapping("+entityTarget","Target.","keyboard","LMENU")

	--[[AddCircleZone("jewelryHacker",vector3(-631.38,-230.24,38.05),0.75,{
		name = "jewelryHacker",
		heading = 3374176
	},{
		Distance = 0.75,
		options = {
			{
				event = "robberys:initJewelry",
				label = "Hackear",
				tunnel = "server"
			}
		}
	})]]

	AddCircleZone("Prison",vec3(1690.5,2529.67,45.56),0.5,{
		name = "Prison",
		heading = 0.0
	},{
		Distance = 0.75,
		options = {
			{
				event = "police:Scape",
				label = "Escapar",
				tunnel = "server"
			}
		}
	})

	AddCircleZone("TituloEleitorCartorio",vector3(352.38,6632.99,28.75),0.75,{
		name = "TituloEleitorCartorio",
		heading = 121.89
	},{
		Distance = 1.5,
		options = {
			{
				event = "target:TituloEleitorDesk",
				label = "Registrar título de eleitor",
				tunnel = "server"
			}
		}
	})

	AddTargetModel({ -248511340,1631638868,2117668672,-1498379115,-1519439119,-289946279,3896729515,3369935071,2430322855, `shmann_ehos_resbed01`,`shmann_ehos_resbed02`,`shmann_ehos_resbed03`,`shmann_ehos_bed05`,`energyshop_hp03bed` },{
		Distance = 1.25,
		options = {
			{
				event = "target:animDeitar",
				label = "Deitar",
				tunnel = "client"
			},
			{
				event = "target:Treatment",
				label = "Tratamento",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("Elevador01",vec3(2500.79,-339.9,94.09),1.1,{
		name = "Elevador01",
		heading = 3374176
	},{
		Distance = 1.0,
		options = {
			{
				event = "Elevador:First",
				label = "Térreo",
				tunnel = "client"
			},
			{
				event = "Elevador:Second",
				label = "Segunda Andar",
				tunnel = "client"
			},
			{
				event = "Elevador:Third",
				label = "Terceiro Andar",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("Elevador02",vec3(2500.67,-339.91,101.89),1.1,{
		name = "Elevador02",
		heading = 3374176
	},{
		Distance = 1.0,
		options = {
			{
				event = "Elevador:First",
				label = "Térreo",
				tunnel = "client"
			},
			{
				event = "Elevador:Second",
				label = "Segunda Andar",
				tunnel = "client"
			},
			{
				event = "Elevador:Third",
				label = "Terceiro Andar",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("Elevador03",vec3(2500.77,-339.89,105.68),1.1,{
		name = "Elevador03",
		heading = 3374176
	},{
		Distance = 1.0,
		options = {
			{
				event = "Elevador:First",
				label = "Térreo",
				tunnel = "client"
			},
			{
				event = "Elevador:Second",
				label = "Segunda Andar",
				tunnel = "client"
			},
			{
				event = "Elevador:Third",
				label = "Terceiro Andar",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("Elevador1",vec3(2505.67,-433.14,99.11),1.1,{
		name = "Elevador1",
		heading = 3374176
	},{
		Distance = 1.0,
		options = {
			{
				event = "Elevador:Primeiro",
				label = "Térreo",
				tunnel = "client"
			},
			{
				event = "Elevador:Segundo",
				label = "Segunda Andar",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("Elevador2",vec3(2505.67,-433.14,106.91),1.1,{
		name = "Elevador2",
		heading = 3374176
	},{
		Distance = 1.0,
		options = {
			{
				event = "Elevador:Primeiro",
				label = "Térreo",
				tunnel = "client"
			},
			{
				event = "Elevador:Segundo",
				label = "Segunda Andar",
				tunnel = "client"
			}
		}
	})

    AddCircleZone("elevator1",vec3(-585.27,-937.63,23.86),1.1,{
		name = "elevator1",
		heading = 3374176
	},{
		Distance = 1.0,
		options = {
			{
				event = "Elevador:Jornal Primeiro",
				label = "Térreo",
				tunnel = "client"
			},
			{
				event = "Elevador:Jornal Segundo",
				label = "Segunda Andar",
				tunnel = "client"
			},
			{
				event = "Elevador:Jornal Terceiro",
				label = "Terceiro Andar",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("elevator2",vec3(-585.3,-937.68,28.17),1.1,{
		name = "elevator2",
		heading = 3374176
	},{
		Distance = 1.0,
		options = {
			{
				event = "Elevador:Jornal Primeiro",
				label = "Térreo",
				tunnel = "client"
			},
			{
				event = "Elevador:Jornal Segundo",
				label = "Segunda Andar",
				tunnel = "client"
			},
			{
				event = "Elevador:Jornal Terceiro",
				label = "Terceiro Andar",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("elevator3",vec3(-585.3,-937.7,32.52),1.1,{
		name = "elevator3",
		heading = 3374176
	},{
		Distance = 1.0,
		options = {
			{
				event = "Elevador:Jornal Primeiro",
				label = "Térreo",
				tunnel = "client"
			},
			{
				event = "Elevador:Jornal Segundo",
				label = "Segunda Andar",
				tunnel = "client"
			},
			{
				event = "Elevador:Jornal Terceiro",
				label = "Terceiro Andar",
				tunnel = "client"
			}
		}
	})

    AddCircleZone("elevatorhp1",vec3(-1027.0,-421.95,33.26),1.1,{
		name = "elevatorhp1",
		heading = 3374176
	},{
		Distance = 1.0,
		options = {
			{
				event = "Elevador:Hospital Andar 1",
				label = "Primeiro Andar",
				tunnel = "client"
			},
			{
				event = "Elevador:Hospital Andar 2",
				label = "Segundo Andar",
				tunnel = "client"
			},
            {
				event = "Elevador:Hospital Andar 3",
				label = "Terceiro Andar",
				tunnel = "client"
			},
            {
				event = "Elevador:Hospital Heliponto",
				label = "Heliponto",
				tunnel = "client"
			}
		}
	})

    AddCircleZone("elevatorhp2",vec3(-1027.12,-421.56,39.61),1.1,{
		name = "elevatorhp2",
		heading = 3374176
	},{
		Distance = 1.0,
		options = {
			{
				event = "Elevador:Hospital Subsolo",
				label = "Térreo",
				tunnel = "client"
			},
			{
				event = "Elevador:Hospital Andar 2",
				label = "Segundo Andar",
				tunnel = "client"
			},
            {
				event = "Elevador:Hospital Andar 3",
				label = "Terceiro Andar",
				tunnel = "client"
			},
            {
				event = "Elevador:Hospital Heliponto",
				label = "Heliponto",
				tunnel = "client"
			}
		}
	})

    AddCircleZone("elevatorhp3",vec3(-1027.01,-422.03,43.93),1.1,{
		name = "elevatorhp3",
		heading = 3374176
	},{
		Distance = 1.0,
		options = {
			{
				event = "Elevador:Hospital Subsolo",
				label = "Térreo",
				tunnel = "client"
			},
			{
				event = "Elevador:Hospital Andar 1",
				label = "Primeiro Andar",
				tunnel = "client"
			},
            {
				event = "Elevador:Hospital Andar 3",
				label = "Terceiro Andar",
				tunnel = "client"
			},
            {
				event = "Elevador:Hospital Heliponto",
				label = "Heliponto",
				tunnel = "client"
			}
		}
	})

    AddCircleZone("elevatorhp4",vec3(-1027.05,-421.89,48.26),1.1,{
		name = "elevatorhp4",
		heading = 3374176
	},{
		Distance = 1.0,
		options = {
			{
				event = "Elevador:Hospital Subsolo",
				label = "Térreo",
				tunnel = "client"
			},
			{
				event = "Elevador:Hospital Andar 1",
				label = "Primeiro Andar",
				tunnel = "client"
			},
			{
				event = "Elevador:Hospital Andar 2",
				label = "Segundo Andar",
				tunnel = "client"
			},
            {
				event = "Elevador:Hospital Heliponto",
				label = "Heliponto",
				tunnel = "client"
			}
		}
	})

    AddCircleZone("elevatorhp5",vec3(-1030.94,-443.06,63.2),1.1,{
		name = "elevatorhp5",
		heading = 3374176
	},{
		Distance = 1.0,
		options = {
			{
				event = "Elevador:Hospital Subsolo",
				label = "Térreo",
				tunnel = "client"
			},
			{
				event = "Elevador:Hospital Andar 1",
				label = "Primeiro Andar",
				tunnel = "client"
			},
			{
				event = "Elevador:Hospital Andar 2",
				label = "Segundo Andar",
				tunnel = "client"
			},
            {
				event = "Elevador:Hospital Andar 3",
				label = "Terceiro Andar",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("elevatorEdificio1",vec3(-1096.9,-847.97,4.89),1.1,{
		name = "elevatorEdificio1",
		heading = 221.11
	},{
		Distance = 1.0,
		options = {
			{ event = "Elevador:Edificio Terreo", label = "Térreo (C)", tunnel = "client" },
			{ event = "Elevador:Edificio 1", label = "1º andar (1)", tunnel = "client" },
			{ event = "Elevador:Edificio 2", label = "2º andar (2)", tunnel = "client" },
			{ event = "Elevador:Edificio Topo", label = "Topo (T)", tunnel = "client" }
		}
	})
	AddCircleZone("elevatorEdificio2",vec3(-1096.99,-847.88,13.68),1.1,{
		name = "elevatorEdificio2",
		heading = 223.94
	},{
		Distance = 1.0,
		options = {
			{ event = "Elevador:Edificio Terreo", label = "Térreo (C)", tunnel = "client" },
			{ event = "Elevador:Edificio 1", label = "1º andar (1)", tunnel = "client" },
			{ event = "Elevador:Edificio 2", label = "2º andar (2)", tunnel = "client" },
			{ event = "Elevador:Edificio Topo", label = "Topo (T)", tunnel = "client" }
		}
	})
	AddCircleZone("elevatorEdificio3",vec3(-1096.93,-848.0,19.01),1.1,{
		name = "elevatorEdificio3",
		heading = 221.11
	},{
		Distance = 1.0,
		options = {
			{ event = "Elevador:Edificio Terreo", label = "Térreo (C)", tunnel = "client" },
			{ event = "Elevador:Edificio 1", label = "1º andar (1)", tunnel = "client" },
			{ event = "Elevador:Edificio 2", label = "2º andar (2)", tunnel = "client" },
			{ event = "Elevador:Edificio Topo", label = "Topo (T)", tunnel = "client" }
		}
	})
	AddCircleZone("elevatorEdificio4",vec3(-1097.73,-849.73,38.23),1.1,{
		name = "elevatorEdificio4",
		heading = 51.03
	},{
		Distance = 1.0,
		options = {
			{ event = "Elevador:Edificio Terreo", label = "Térreo (C)", tunnel = "client" },
			{ event = "Elevador:Edificio 1", label = "1º andar (1)", tunnel = "client" },
			{ event = "Elevador:Edificio 2", label = "2º andar (2)", tunnel = "client" },
			{ event = "Elevador:Edificio Topo", label = "Topo (T)", tunnel = "client" }
		}
	})

	AddCircleZone("Dealership01",vec3(-835.99,-2350.18,14.69),1.1,{  
		name = "Dealership01",
		heading = 3374176
	},{
		Distance = 1.0,
		options = {
			{
				event = "pdm:Open",
				label = "Abrir",
				tunnel = "shop"
			}
		}
	})

	-- Bombas de posto: opções vêm do resource `engine` (AddTargetModel via export) — evitar sobrescrever aqui.

	AddTargetModel({ 654385216,161343630,-430989390,1096374064,-1519644200,-1932041857,207578973,-487222358 },{
		options = {
			{
				event = "slotmachine:Init",
				label = "Sentar",
				tunnel = "client"
			}
		},
		Distance = 0.75
	})

	AddTargetModel({ -1691644768,-742198632 },{
		options = {
			{
				event = "inventory:MakeProducts",
				label = "Encher",
				tunnel = "proserver",
				service = "emptybottle"
			},
			{
				event = "inventory:Drink",
				label = "Beber",
				tunnel = "server"
			}
		},
		Distance = 0.75
	})

	AddTargetModel({ 200846641,-97646180,-366155374 },{
		options = {
			{
				event = "inventory:MakeProducts",
				label = "Encher",
				tunnel = "proserver",
				service = "emptybottle"
			},
		},
		Distance = 0.75
	})

	AddTargetModel(
	{ -832573324,-1430839454,1457690978,1682622302,402729631,-664053099,1794449327,307287994,-1323586730,
		111281960,-541762431,-745300483,-417505688 },{
		options = {
			{
				event = "inventory:Animals",
				label = "Esfolar",
				tunnel = "shop"
			}
		},
		Distance = 1.25
	})

	--AddTargetModel(
	--{ 684586828,577432224,-1587184881,-1426008804,-228596739,1437508529,-1096777189,-468629664,1143474856,
	--	-2096124444,-115771139,1329570871,-130812911 },{
	--	options = {
	--		{
	--			event = "inventory:ObjectsVerify",
	--			label = "Vasculhar",
	--			tunnel = "shop",
	--			service = "Lixeiro"
	--		}
	--	},
	--	Distance = 0.75
	--})

	AddTargetModel({ -206690185,666561306,218085040,-58485588,1511880420,682791951 },{
		options = {
			{
				event = "player:enterTrash",
				label = "Esconder",
				tunnel = "client"
			},{
				event = "player:checkTrash",
				label = "Verificar",
				tunnel = "server"
			},{
				event = "chest:Open",
				label = "Abrir",
				tunnel = "entity",
				service = "Custom"
			}
		},
		Distance = 0.75
	})

	AddTargetModel(
	{ 1898296526,1069797899,1434516869,-896997473,-1748303324,-1366478936,2090224559,-52638650,591265130,
		-915224107,-273279397,322493792,10106915,1120812170 },{
		options = {
			{
				event = "inventory:ObjectsVerify",
				label = "Vasculhar",
				tunnel = "shop",
				service = "CarWreck"
			}
		},
		Distance = 1.00
	})

	AddCircleZone("Impound",vec3(409.53,-1623.27,29.28),1.5,{
		name = "Impound",
		heading = 0.0
	},{
		Distance = 1.5,
		options = {
			{
				event = "garages:Impound",
				label = "Impound",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("CassinoWheel",vec3(988.37,43.06,71.3),0.5,{
		name = "CassinoWheel",
		heading = 0.0
	},{
		Distance = 1.5,
		options = {
			{
				event = "luckywheel:Target",
				label = "Roda da Fortuna",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("MacaEnergyShop01", vec3(1857.9,3700.58,34.9), 0.8, {
		name = "MacaEnergyShop01",
		heading = 0.0
	}, {
		Distance = 0.8,
		options = {
			{
				event = "target:animDeitar",
				label = "Deitar",
				tunnel = "client"
			},
			{
				event = "target:Treatment",
				label = "Tratamento",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("MacaEnergyShop02", vec3(1854.99,3699.05,34.9), 0.8, {
		name = "MacaEnergyShop02",
		heading = 0.0
	}, {
		Distance = 0.8,
		options = {
			{
				event = "target:animDeitar",
				label = "Deitar",
				tunnel = "client"
			},
			{
				event = "target:Treatment",
				label = "Tratamento",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("MacaEnergyShop03", vec3(1851.87,3697.26,34.9), 0.8, {
		name = "MacaEnergyShop03",
		heading = 0.0
	}, {
		Distance = 0.8,
		options = {
			{
				event = "target:animDeitar",
				label = "Deitar",
				tunnel = "client"
			},
			{
				event = "target:Treatment",
				label = "Tratamento",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("MacaEnergyShop04", vec3(1849.1,3695.49,34.9), 0.8, {
		name = "MacaEnergyShop04",
		heading = 0.0
	}, {
		Distance = 0.8,
		options = {
			{
				event = "target:animDeitar",
				label = "Deitar",
				tunnel = "client"
			},
			{
				event = "target:Treatment",
				label = "Tratamento",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("MacaEnergyShop05", vec3(1840.42,3700.54,34.9), 0.8, {
		name = "MacaEnergyShop05",
		heading = 0.0
	}, {
		Distance = 0.8,
		options = {
			{
				event = "target:animDeitar",
				label = "Deitar",
				tunnel = "client"
			},
			{
				event = "target:Treatment",
				label = "Tratamento",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("MacaEnergyShop06", vec3(1843.52,3702.08,34.9), 0.8, {
		name = "MacaEnergyShop06",
		heading = 0.0
	}, {
		Distance = 0.8,
		options = {
			{
				event = "target:animDeitar",
				label = "Deitar",
				tunnel = "client"
			},
			{
				event = "target:Treatment",
				label = "Tratamento",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("MacaEnergyShop07", vec3(1846.42,3703.77,34.9), 0.8, {
		name = "MacaEnergyShop07",
		heading = 0.0
	}, {
		Distance = 0.8,
		options = {
			{
				event = "target:animDeitar",
				label = "Deitar",
				tunnel = "client"
			},
			{
				event = "target:Treatment",
				label = "Tratamento",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("MacaEnergyShop08", vec3(1849.38,3705.38,34.9), 0.8, {
		name = "MacaEnergyShop08",
		heading = 0.0
	}, {
		Distance = 0.8,
		options = {
			{
				event = "target:animDeitar",
				label = "Deitar",
				tunnel = "client"
			},
			{
				event = "target:Treatment",
				label = "Tratamento",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("MacaEnergyShop09", vec3(1852.16,3707.48,34.9), 0.8, {
		name = "MacaEnergyShop09",
		heading = 0.0
	}, {
		Distance = 0.8,
		options = {
			{
				event = "target:animDeitar",
				label = "Deitar",
				tunnel = "client"
			},
			{
				event = "target:Treatment",
				label = "Tratamento",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("MacaEnergyShop10", vec3(1853.91,3707.64,34.9), 0.8, {
		name = "MacaEnergyShop10",
		heading = 0.0
	}, {
		Distance = 0.8,
		options = {
			{
				event = "target:animDeitar",
				label = "Deitar",
				tunnel = "client"
			},
			{
				event = "target:Treatment",
				label = "Tratamento",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("Dealership02",vec3(0.0,0.0,0.0),1.1,{
		name = "Dealership02",
		heading = 3374176
	},{
		Distance = 1.0,
		options = {
			{
				event = "pdm:Open",
				label = "Abrir",
				tunnel = "shop"
			}
		}
	})

	AddCircleZone("ElevadorNovo1",vec3(-1265.94,4441.8,29.42),1.1,{
		name = "ElevadorNovo1",
		heading = 3374176
	},{
		Distance = 1.0,
		options = {
			{
				event = "Elevador:Novo Subir",
				label = "Subir 2° andar",
				tunnel = "client"
			}
		}
	})

	AddCircleZone("ElevadorNovo2",vec3(-1265.77,4441.82,34.59),1.1,{
		name = "ElevadorNovo2",
		heading = 3374176
	},{
		Distance = 1.0,
		options = {
			{
				event = "Elevador:Novo Descer",
				label = "Descer 1° andar",
				tunnel = "client"
			}
		}
	})
end)
RegisterNetEvent("police:RequestVehicleDelete")
AddEventHandler("police:RequestVehicleDelete", function(netId)
    if NetworkDoesNetworkIdExist(netId) then
        local veh = NetToEnt(netId)

        if DoesEntityExist(veh) then
            local try = 0
            while not NetworkHasControlOfEntity(veh) and try < 30 do
                NetworkRequestControlOfEntity(veh)
                try = try + 1
                Wait(50)
            end

            if NetworkHasControlOfEntity(veh) then
                SetEntityAsMissionEntity(veh, true, true)
                DeleteVehicle(veh)
                DeleteEntity(veh)
            end
        end
    end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- TARGETENABLE
-----------------------------------------------------------------------------------------------------------------------------------------
function TargetEnable()
	if LocalPlayer["state"]["Active"] and not IsPauseMenuActive() and not LocalPlayer["state"]["inEvent"] then
		local Ped = PlayerPedId()

		if GetEntityHealth(Ped) <= 100 then
			return
		end

		if LocalPlayer["state"]["Buttons"] or LocalPlayer["state"]["Commands"] or LocalPlayer["state"]["Handcuff"] or Sucess or IsPedArmed(Ped,6) or IsPedInAnyVehicle(Ped) or LocalPlayer["state"]["Route"] > 900000 then
			return
		end

		SendNUIMessage({ Action = "Open" })
		LocalPlayer["state"]["Target"] = true

		while LocalPlayer["state"]["Target"] do
			local hitZone,entCoords,EntityTarget = RayCastGamePlayCamera()

			if hitZone == 1 then
				local Coords = GetEntityCoords(Ped)

				for k,v in pairs(Zones) do
					if Zones[k]:isPointInside(entCoords) then
						if #(Coords - Zones[k]["center"]) <= v["targetoptions"]["Distance"] then

							if v["targetoptions"]["shop"] ~= nil then
								Selected = v["targetoptions"]["shop"]
							end

							SendNUIMessage({ Action = "Valid", data = Zones[k]["targetoptions"]["options"] })

							Sucess = true
							while Sucess do
								local Ped = PlayerPedId()
								local Coords = GetEntityCoords(Ped)
								local _,entCoords = RayCastGamePlayCamera()

								if (IsControlJustReleased(1,24) or IsDisabledControlJustReleased(1,24)) then
									SetCursorLocation(0.5,0.5)
									SetNuiFocus(true,true)
								end

								if not Zones[k] or not Zones[k]:isPointInside(entCoords) or #(Coords - Zones[k]["center"]) > v["targetoptions"]["Distance"] then
									Sucess = false
								end

								Wait(1)
							end

							SendNUIMessage({ Action = "Left" })
						end
					end
				end

				if GetEntityType(EntityTarget) ~= 0 then
					if IsEntityAVehicle(EntityTarget) then
						local Plate = GetVehicleNumberPlateText(EntityTarget)
						if #(Coords - entCoords) <= 1.0 and Plate ~= "PDMSPORT" then
							local Network = nil
							local Combustivel = false
							local vehModel = GetEntityModel(EntityTarget)
							SetEntityAsMissionEntity(EntityTarget,true,true)

							if NetworkGetEntityIsNetworked(EntityTarget) then
								Network = VehToNet(EntityTarget)
							end

							Selected = { Plate,vRP.VehicleModel(EntityTarget),EntityTarget,Network }

							local Menu = {}

							for k,v in pairs(Fuels) do
								local Distance = #(Coords - vec3(v[1],v[2],v[3]))
								if Distance <= 2.5 then
									Combustivel = true
									break
								end
							end

							if not Combustivel then
                                if Entity(EntityTarget).state["bHotwired"] ~= nil then
                                    if GetVehicleDoorLockStatus(EntityTarget) == 1 then
                                        for k,Tyre in pairs(tyreList) do
                                            local Wheel = GetEntityBoneIndexByName(EntityTarget,k)
                                            if Wheel ~= -1 then
                                                local cWheel = GetWorldPositionOfEntityBone(EntityTarget,Wheel)
                                                local Distance = #(Coords - cWheel)
                                                if Distance <= 1.0 then
                                                    Selected[5] = Tyre
                                                    Menu[#Menu + 1] = { event = "inventory:RemoveTyres", label = "Retirar Pneu", tunnel = "client" }
                                                end
                                            end
                                        end

                                        Menu[#Menu + 1] = { event = "trunkchest:openTrunk", label = "Abrir Porta-Malas", tunnel = "server" }
                                        Menu[#Menu + 1] = { event = "player:checkTrunk", label = "Checar Porta-Malas", tunnel = "server" }
                                    end

                                    Menu[#Menu + 1] = { event = "garages:vehicleKey", label = "Criar Chave Cópia", tunnel = "police" }
                                    Menu[#Menu + 1] = { event = "inventory:applyPlate", label = "Trocar Placa", tunnel = "server" }
                                else
                                    if Selected[2] == "stockade" then
                                        Menu[#Menu + 1] = { event = "inventory:checkStockade", label = "Vasculhar", tunnel = "police" }
                                    end
                                end

                                if not IsThisModelABike(vehModel) then
                                    local Rolling = GetEntityRoll(EntityTarget)
                                    if Rolling > 75.0 or Rolling < -75.0 then
                                        Menu[#Menu + 1] = { event = "player:RollVehicle", label = "Desvirar", tunnel = "server" }
                                    else
                                        if GetEntityBoneIndexByName(EntityTarget,"boot") ~= -1 then
                                            local Trunk = GetEntityBoneIndexByName(EntityTarget,"boot")
                                            local cTrunk = GetWorldPositionOfEntityBone(EntityTarget,Trunk)
                                            local Distance = #(Coords - cTrunk)
                                            if Distance <= 1.75 then
                                                if GetVehicleDoorLockStatus(EntityTarget) == 1 then
                                                    Menu[#Menu + 1] = { event = "player:enterTrunk", label = "Entrar no Porta-Malas", tunnel = "client" }
                                                end
                                            end
                                        end
                                    end
                                end

                                if LocalPlayer["state"]["Police"] or LocalPlayer["state"]["Dip"] or LocalPlayer["state"]["PoliceNorte"] then
                                    Menu[#Menu + 1] = { event = "police:Plate", label = "Verificar Placa", tunnel = "police" }
                                    Menu[#Menu + 1] = { event = "police:Impound", label = "Registrar Veículo", tunnel = "police" }

                                    if Entity(EntityTarget).state["bHotwired"] ~= nil then
                                        Menu[#Menu + 1] = { event = "police:Arrest", label = "Apreender Veículo", tunnel = "police" }
                                    end
                                end

                                if LocalPlayer["state"]["Paramedic01"] or LocalPlayer["state"]["Paramedic02"] then
                                    Menu[#Menu + 1] = { event = "paramedic:fines", label = "Multar Veículo", tunnel = "police" }
                                end
							end

							SendNUIMessage({ Action = "Valid", data = Menu })

							Sucess = true
							while Sucess do
								local Ped = PlayerPedId()
								local Coords = GetEntityCoords(Ped)
								local _,entCoords,EntityTarget = RayCastGamePlayCamera()

								if (IsControlJustReleased(1,24) or IsDisabledControlJustReleased(1,24)) then
									SetCursorLocation(0.5,0.5)
									SetNuiFocus(true,true)
								end

								if GetEntityType(EntityTarget) == 0 or #(Coords - entCoords) > 1.0 then
									Sucess = false
								end

								Wait(1)
							end

							SendNUIMessage({ Action = "Left" })
						end
						elseif IsPedAPlayer(EntityTarget) then
							if #(Coords - entCoords) <= 1.0 then
								local index = NetworkGetPlayerIndexFromPed(EntityTarget)
								local source = GetPlayerServerId(index)
								local Menu = {}

								Selected = { source }
								
								if LocalPlayer["state"]["Police"] or LocalPlayer["state"]["Dip"] or LocalPlayer["state"]["PoliceNorte"] or LocalPlayer["state"]["APH"] then
									Menu[#Menu + 1] = { event = "police:SeizeItens", label = "Apreender Itens", tunnel = "police" }
									if LocalPlayer["state"]["APH"] then
										if GetEntityHealth(EntityTarget) <= 101 then
											Menu[#Menu + 1] = { event = "paramedic:Revive", label = "Reanimar", tunnel = "paramedic" }
										end
									end
								elseif LocalPlayer["state"]["Paramedic01"] or LocalPlayer["state"]["Paramedic02"] then
									local isInBed = IsPlayerInBedAnimation(EntityTarget)

									if GetEntityHealth(EntityTarget) <= 100 then
										Menu[#Menu + 1] = { event = "paramedic:Revive", label = "Reanimar", tunnel = "paramedic" }
										
									else
										if isInBed then
											Menu[#Menu + 1] = { event = "paramedic:Treatment", label = "Tratamento", tunnel = "paramedic" }
										else
											Menu[#Menu + 1] = { event = "paramedic:notInBed", label = "Tratamento", tunnel = "client" }
										end
									end
									Menu[#Menu + 1] = { event = "paramedic:Bed", label = "Deitar Paciente", tunnel = "paramedic" }
									Menu[#Menu + 1] = { event = "paramedic:CollectBlood", label = "Coletar Sangue", tunnel = "paramedic" }
									Menu[#Menu + 1] = {
										label = "Aparelhos médicos",
										submenu = {
											{ event = "paramedic:MedicalDevice", label = "Medidor de Pressão", tunnel = "paramedic", service = "cmedical1" },
											{ event = "paramedic:MedicalDevice", label = "Termômetro", tunnel = "paramedic", service = "cmedical10" },
											{ event = "paramedic:MedicalDevice", label = "Soro / Gotejamento", tunnel = "paramedic", service = "cmedical11" },
											-- { event = "paramedic:MedicalDevice", label = "Raio-X (tela 1)", tunnel = "paramedic", service = "cmedical13" },
											-- { event = "paramedic:MedicalDevice", label = "Raio-X (tela 2)", tunnel = "paramedic", service = "cmedical14" },
											-- { event = "paramedic:MedicalDevice", label = "Raio-X (tela 3)", tunnel = "paramedic", service = "cmedical15" },
											-- { event = "paramedic:MedicalDevice", label = "Raio-X (tela 4)", tunnel = "paramedic", service = "cmedical16" },
											-- { event = "paramedic:MedicalDevice", label = "Otoscópio", tunnel = "paramedic", service = "cmedical17" },
										}
									}
							elseif LocalPlayer["state"]["Bombeiro"] then
								local isInBed = IsPlayerInBedAnimation(EntityTarget)

								if GetEntityHealth(EntityTarget) <= 100 then
									Menu[#Menu + 1] = { event = "paramedicb:Revive", label = "Reanimar", tunnel = "paramedic" }
								end

								Menu[#Menu + 1] = { event = "paramedic:Bed", label = "Deitar Paciente", tunnel = "paramedic" }
							elseif LocalPlayer["state"]["Cupula"] then
								if GetEntityHealth(EntityTarget) <= 100 then
									Menu[#Menu + 1] = { event = "paramedic:Revive", label = "Reanimar", tunnel = "paramedic" }
								end
						elseif LocalPlayer["state"]["Hpi01"] or LocalPlayer["state"]["Hpi02"] or LocalPlayer["state"]["Hpi03"] then
							if GetEntityHealth(EntityTarget) <= 100 then
								Menu[#Menu + 1] = { event = "Morphine:Revive", label = "Reanimar HPI", tunnel = "paramedic" }
								Menu[#Menu + 1] = { event = "paramedic:BioTrackerRevive", label = "Reanimar via BioTracker", tunnel = "paramedic" }
							end
							
							if GetEntityHealth(EntityTarget) <= 101 then
								Menu[#Menu + 1] = { event = "paramedic:Adrenaline", label = "Reviver", tunnel = "paramedic" }
							end

							end
							if GetEntityHealth(Ped) > 101 then
								Menu[#Menu + 1] = { event = "player:Demand", label = "Cobrança", tunnel = "paramedic" }
							end
							Menu[#Menu + 1] = { event = "police:runInspect", label = "Revistar", tunnel = "police" }

							SendNUIMessage({ Action = "Valid", data = Menu })

								Sucess = true
								while Sucess do
									local Ped = PlayerPedId()
									local Coords = GetEntityCoords(Ped)
									local _,entCoords,EntityTarget = RayCastGamePlayCamera()

									if (IsControlJustReleased(1,24) or IsDisabledControlJustReleased(1,24)) then
										SetCursorLocation(0.5,0.5)
										SetNuiFocus(true,true)
									end

									if GetEntityType(EntityTarget) == 0 or #(Coords - entCoords) > 1.0 then
										Sucess = false
									end

									Wait(1)
								end

								SendNUIMessage({ Action = "Left" })
							end
					else
						for k,v in pairs(Models) do
							if DoesEntityExist(EntityTarget) then
								if k == GetEntityModel(EntityTarget) then
									if #(Coords - entCoords) <= Models[k]["Distance"] then
										local objNet = nil
										if NetworkGetEntityIsNetworked(EntityTarget) then
											objNet = ObjToNet(EntityTarget)
										end

										Selected = { EntityTarget,k,objNet,GetEntityCoords(EntityTarget) }

										SendNUIMessage({ Action = "Valid", data = TargetModelOptionsForNui(Models[k]["options"], EntityTarget) })

										Sucess = true
										local nextMenuRefresh = GetGameTimer() + 120
										while Sucess do
											local Ped = PlayerPedId()
											local Coords = GetEntityCoords(Ped)
											local _,entCoords,EntityTarget = RayCastGamePlayCamera()

											if (IsControlJustReleased(1,24) or IsDisabledControlJustReleased(1,24)) then
												SetCursorLocation(0.5,0.5)
												SetNuiFocus(true,true)
											end

											if GetEntityType(EntityTarget) == 0 or #(Coords - entCoords) > Models[k]["Distance"] then
												Sucess = false
											end

											local now = GetGameTimer()
											if now >= nextMenuRefresh then
												SendNUIMessage({ Action = "Valid", data = TargetModelOptionsForNui(Models[k]["options"], EntityTarget) })
												nextMenuRefresh = now + 120
											end

											Wait(1)
										end

										SendNUIMessage({ Action = "Left" })
									end
								end
							end
						end
					end
				end
			end

			Wait(100)
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PARAMEDIC:NOTINBED
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("paramedic:notInBed")
AddEventHandler("paramedic:notInBed", function()
    TriggerEvent("Notify", "negado", "O paciente precisa estar deitado na maca para receber tratamento!", 5000)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TARGET:ROLLVEHICLE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("target:RollVehicle")
AddEventHandler("target:RollVehicle",function(Network)
	if NetworkDoesNetworkIdExist(Network) then
		local Vehicle = NetToEnt(Network)
		if DoesEntityExist(Vehicle) then
			SetVehicleOnGroundProperly(Vehicle)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TARGET:ROLLVEHICLE
----------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------------------------------------
-- ELEVADOR:EDIFICIO (Térreo C, 1º 2º andar, Topo T)
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("Elevador:Edificio Terreo")
AddEventHandler("Elevador:Edificio Terreo", function()
	local ped = PlayerPedId()
	DoScreenFadeOut(500)
	Citizen.Wait(500)
	SetEntityCoords(ped, -1096.9, -847.97, 4.89, false, false, false, false)
	SetEntityHeading(ped, 221.11)
	Citizen.Wait(500)
	DoScreenFadeIn(500)
end)
RegisterNetEvent("Elevador:Edificio 1")
AddEventHandler("Elevador:Edificio 1", function()
	local ped = PlayerPedId()
	DoScreenFadeOut(500)
	Citizen.Wait(500)
	SetEntityCoords(ped, -1096.99, -847.88, 13.68, false, false, false, false)
	SetEntityHeading(ped, 223.94)
	Citizen.Wait(500)
	DoScreenFadeIn(500)
end)
RegisterNetEvent("Elevador:Edificio 2")
AddEventHandler("Elevador:Edificio 2", function()
	local ped = PlayerPedId()
	DoScreenFadeOut(500)
	Citizen.Wait(500)
	SetEntityCoords(ped, -1096.93, -848.0, 19.01, false, false, false, false)
	SetEntityHeading(ped, 221.11)
	Citizen.Wait(500)
	DoScreenFadeIn(500)
end)
RegisterNetEvent("Elevador:Edificio Topo")
AddEventHandler("Elevador:Edificio Topo", function()
	local ped = PlayerPedId()
	DoScreenFadeOut(500)
	Citizen.Wait(500)
	SetEntityCoords(ped, -1097.73, -849.73, 38.23, false, false, false, false)
	SetEntityHeading(ped, 51.03)
	Citizen.Wait(500)
	DoScreenFadeIn(500)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ELEVADOR:NOVO SUBIR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("Elevador:Novo Subir")
AddEventHandler("Elevador:Novo Subir", function()
	local ped = PlayerPedId()
	DoScreenFadeOut(500)
	Citizen.Wait(500)
	SetEntityCoords(ped, -1265.77, 4441.82, 34.59, false, false, false, false)
	SetEntityHeading(ped, 150.24)
	Citizen.Wait(500)
	DoScreenFadeIn(500)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- ELEVADOR:NOVO DESCER
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("Elevador:Novo Descer")
AddEventHandler("Elevador:Novo Descer", function()
	local ped = PlayerPedId()
	DoScreenFadeOut(500)
	Citizen.Wait(500)
	SetEntityCoords(ped, -1265.94, 4441.8, 29.42, false, false, false, false)
	SetEntityHeading(ped, 141.74)
	Citizen.Wait(500)
	DoScreenFadeIn(500)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TARGETDISABLE
-----------------------------------------------------------------------------------------------------------------------------------------
function TargetDisable()
	if Sucess or not LocalPlayer["state"]["Target"] then
		return
	end

	SendNUIMessage({ Action = "Close" })
	LocalPlayer["state"]["Target"] = false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SELECT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Select",function(Data,Callback)
	Sucess = false
	SetNuiFocus(false,false)
	SendNUIMessage({ Action = "Close" })
	LocalPlayer["state"]["Target"] = false

	if Data["tunnel"] == "client" then
		TriggerEvent(Data["event"],Selected)
	elseif Data["tunnel"] == "shop" then
		TriggerEvent(Data["event"],Selected,Data["service"])
	elseif Data["tunnel"] == "entity" then
		TriggerEvent(Data["event"],Selected[1],Data["service"])
	elseif Data["tunnel"] == "products" then
		TriggerEvent(Data["event"],Data["service"])
	elseif Data["tunnel"] == "server" then
		TriggerServerEvent(Data["event"],Selected)
	elseif Data["tunnel"] == "police" then
		TriggerServerEvent(Data["event"],Selected,Data["service"])
	elseif Data["tunnel"] == "paramedic" then
		TriggerServerEvent(Data["event"],Selected[1],Data["service"])
	elseif Data["tunnel"] == "proserver" then
		TriggerServerEvent(Data["event"],Data["service"])
	end

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLOSE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("Close",function(Data,Callback)
	Sucess = false
	SetNuiFocus(false,false)
	SendNUIMessage({ Action = "Close" })
	LocalPlayer["state"]["Target"] = false

	Callback("Ok")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DEBUG
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("target:Debug")
AddEventHandler("target:Debug",function()
	Sucess = false
	SetNuiFocus(false,false)
	SendNUIMessage({ Action = "Close" })
	LocalPlayer["state"]["Target"] = false
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GETCOORDSFROMCAM
-----------------------------------------------------------------------------------------------------------------------------------------
function GetCoordsFromCam(Distance,Coords)
	local Rotation = GetGameplayCamRot()
	local Adjuste = vec3((math.pi / 180) * Rotation["x"],(math.pi / 180) * Rotation["y"],(math.pi / 180) * Rotation["z"])
	local direction = vec3(-math.sin(Adjuste[3]) * math.abs(math.cos(Adjuste[1])),math.cos(Adjuste[3]) * math.abs(math.cos(Adjuste[1])),math.sin(Adjuste[1]))

	return vec3(Coords[1] + direction[1] * Distance, Coords[2] + direction[2] * Distance, Coords[3] + direction[3] * Distance)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- RAYCASTGAMEPLAYCAMERA
-----------------------------------------------------------------------------------------------------------------------------------------
function RayCastGamePlayCamera()
	local Ped = PlayerPedId()
	local Cam = GetGameplayCamCoord()
	local Cam2 = GetCoordsFromCam(10.0,Cam)
	local Handle = StartExpensiveSynchronousShapeTestLosProbe(Cam,Cam2,-1,Ped,4)
	local a,Hit,Coords,b,Entity = GetShapeTestResult(Handle)

	return Hit,Coords,Entity
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADDCIRCLEZONE
-----------------------------------------------------------------------------------------------------------------------------------------
function AddCircleZone(Name,Center,Radius,Options,Target)
	Zones[Name] = CircleZone:Create(Center,Radius,Options)
	Zones[Name]["targetoptions"] = Target
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- REMCIRCLEZONE
-----------------------------------------------------------------------------------------------------------------------------------------
function RemCircleZone(Name)
	if Zones[Name] then
		Zones[Name] = nil
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADDTARGETMODEL
-----------------------------------------------------------------------------------------------------------------------------------------
function AddTargetModel(Model,Options)
	for _,v in pairs(Model) do
		Models[v] = Options
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- TARGETMODELOPTIONSFORNUI (filtra opções com canInteract antes do envio à NUI)
-----------------------------------------------------------------------------------------------------------------------------------------
function TargetModelOptionsForNui(options, entityHit)
	local menu = {}
	for _, opt in ipairs(options or {}) do
		local show = true
		if type(opt["canInteract"]) == "function" then
			local ok, res = pcall(opt["canInteract"], entityHit)
			show = ok and res
		end
		if show then
			menu[#menu + 1] = {
				event = opt["event"],
				label = opt["label"],
				tunnel = opt["tunnel"],
				service = opt["service"]
			}
		end
	end
	return menu
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- LABELTEXT
-----------------------------------------------------------------------------------------------------------------------------------------
function LabelText(Name,Text,Option)
	local Index = Option or 1
	if Zones[Name] and Zones[Name]["targetoptions"] and Zones[Name]["targetoptions"]["options"][Index] then
		Zones[Name]["targetoptions"]["options"][Index]["label"] = Text
		return
	end

	if type(Name) == "table" then
		for _,Model in pairs(Name) do
			if Models[Model] and Models[Model]["options"] and Models[Model]["options"][Index] then
				Models[Model]["options"][Index]["label"] = Text
			end
		end
	elseif Models[Name] and Models[Name]["options"] and Models[Name]["options"][Index] then
		Models[Name]["options"][Index]["label"] = Text
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ADDBOXZONE
-----------------------------------------------------------------------------------------------------------------------------------------
function AddBoxZone(Name,Center,Length,Width,Options,Target)
    Zones[Name] = BoxZone:Create(Center,Length,Width,Options)
    Zones[Name]["targetoptions"] = Target
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- EXPORTS
-----------------------------------------------------------------------------------------------------------------------------------------
exports("LabelText",LabelText)
exports("AddBoxZone",AddBoxZone)
exports("RemCircleZone",RemCircleZone)
exports("AddCircleZone",AddCircleZone)
exports("AddTargetModel",AddTargetModel)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADBEDS
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		local Ped = PlayerPedId()
		if Previous and not IsEntityPlayingAnim(Ped,"anim@gangops@morgue@table@","body_search",3) then
			SetEntityCoords(Ped,Previous["x"],Previous["y"],Previous["z"] - 1,false,false,false,false)
			Previous = nil
		end

		Citizen.Wait(10000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADTREATMENT
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		if Treatment then
			if GetGameTimer() >= TreatmentTimer then
				local Ped = PlayerPedId()
				local Health = GetEntityHealth(Ped)
				TreatmentTimer = GetGameTimer() + 600

				if Health < 200 then
					SetEntityHealth(Ped,Health + 1)
				else
					Treatment = false
					LocalPlayer["state"]["Cancel"] = false
					LocalPlayer["state"]["Commands"] = false
					TriggerEvent("Notify","sucess","Tratamento concluido.",5000)
				end
			end
		end

		Wait(600)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local safeStatus = false
local voiceStatus = false
local vehicleStatus = false
local speedStatus = false
local speedLimit = nil
local speedVehicle = nil
local hospitalSafeStatus = false
-----------------------------------------------------------------------------------------------------------------------------------------
-- SAFEZONE
-----------------------------------------------------------------------------------------------------------------------------------------
local Bombeiro = PolyZone:Create({
	vector2(-1037.92,-1303.41),
	vector2(-1045.46,-1315.78),
	vector2(-1054.11,-1335.34),
	vector2(-1071.2,-1398.65),
	vector2(-1079.77,-1446.8),
	vector2(-1074.03,-1465.81),
	vector2(-1045.6,-1447.09),
	vector2(-1045.6,-1447.09),
	vector2(-1006.9,-1432.72),
	vector2(-1016.18,-1406.9),
	vector2(-1006.32,-1367.89),
	vector2(-994.41,-1363.51),
	vector2(-992.72,-1360.07),
	vector2(-1008.01,-1333.47),
	vector2(-1017.73,-1317.63),
}, {
	["name"] = "Bombeiro",
	["minZ"] = -5.00,
	["maxZ"] = 45.00,
	["debugGrid"] = false
})

Bombeiro:onPlayerInOut(function(isPointInside, point) 
	startControl(isPointInside)
	setVehicleInvisible(isPointInside)
	setVoiceStatus(isPointInside)
end)

local NorthMechanic = PolyZone:Create({
	vector2(2811.26,3509.81),
	vector2(2770.28,3525.26),
	vector2(2766.7,3516.93),
	vector2(2676.94,3554.51),
	vector2(2642.11,3469.71),
	vector2(2728.01,3422.8),
	vector2(2724.77,3414.73),
	vector2(2766.45,3397.34),
}, {
	["name"] = "NorthMechanic",
	["minZ"] = 50.00,
	["maxZ"] = 80.00,
	["debugGrid"] = false
})

NorthMechanic:onPlayerInOut(function(isPointInside, point) 
    startControl(isPointInside)
		setVehicleSpeedLimit(isPointInside, 50)
    -- setVehicleInvisible(isPointInside)
end)

local SouthMechanic = PolyZone:Create({
	vector2(787.59,-860.47),
	vector2(795.59,-998.5),
	vector2(899.53,-994.08),
	vector2(895.88,-861.13),
}, {
	["name"] = "SouthMechanic",
	["minZ"] = 15.00,
	["maxZ"] = 90.00,
	["debugGrid"] = false
})

SouthMechanic:onPlayerInOut(function(isPointInside, point) 
    startControl(isPointInside)
		setVehicleSpeedLimit(isPointInside, 50)
    -- setVehicleInvisible(isPointInside)
end)

local Clubinho = PolyZone:Create({
	vector2(1014.62,4420.78),
	vector2(913.14,4387.52),
	vector2(1018.0,4205.56),
	vector2(1114.73,4248.48),
}, {
	["name"] = "Clubinho",
	["minZ"] = 15.00,
	["maxZ"] = 90.00,
	["debugGrid"] = false
})

Clubinho:onPlayerInOut(function(isPointInside, point) 
    startControl(isPointInside)
		setVehicleSpeedLimit(isPointInside, 50)
    -- setVehicleInvisible(isPointInside)
end)


local SouthHospital = PolyZone:Create({
	vector2(-2653.79,-60.39),
	vector2(-2702.88,-5.07),
	vector2(-2735.4,20.55),
	vector2(-2778.84,44.39),
	vector2(-2823.3,63.29),
	vector2(-2906.55,-122.98),
	vector2(-2736.72,-191.93),
}, {
	["name"] = "SouthHospital",
	["minZ"] = 15.00,
	["maxZ"] = 95.00,
	["debugGrid"] = false
})

SouthHospital:onPlayerInOut(function(isPointInside, point)
	startControl(isPointInside)
	setVehicleInvisible(isPointInside)
	setVoiceStatus(isPointInside)
	setHospitalSafezone(isPointInside)
end)

local Hookies = PolyZone:Create({
	vector2(-392.53,277.35),
	vector2(-390.5,296.68),
	vector2(-366.15,297.38),
	vector2(-365.81,277.75),
}, {
	["name"] = "Hookies",
	["minZ"] = 78.00,
	["maxZ"] = 95.00,
	["debugGrid"] = false
})

Hookies:onPlayerInOut(function(isPointInside, point) 
	startControl(isPointInside)
	setVehicleInvisible(isPointInside)
	setVoiceStatus(isPointInside)
end)

local Coffeeshop = PolyZone:Create({
	vector2(-1221.75, -281.85),
	vector2(-1234.65, -288.63),
	vector2(-1244.07, -269.18),
	vector2(-1233.25, -263.41),
}, {
	["name"] = "Coffeeshop",
	["minZ"] = 15.00,
	["maxZ"] = 35.00,
	["debugGrid"] = false
})

Coffeeshop:onPlayerInOut(function(isPointInside, point) 
	startControl(isPointInside)
	setVehicleInvisible(isPointInside)
	setVoiceStatus(isPointInside)
end)


local AgenciaEmpregos = PolyZone:Create({
	vector2(11.85,-1586.01),
	vector2(29.03,-1601.6),
	vector2(13.94,-1620.89),
	vector2(-4.56,-1605.2),
}, {
	["name"] = "AgenciaEmpregos",
	["minZ"] = 15.00,
	["maxZ"] = 35.00,
	["debugGrid"] = false
})

AgenciaEmpregos:onPlayerInOut(function(isPointInside, point) 
	startControl(isPointInside)
	setVehicleInvisible(isPointInside)
	setVoiceStatus(isPointInside)
end)

local Miss = PolyZone:Create({
	vector2(-1997.68,-526.0),
	vector2(-2094.48,-653.94),
	vector2(-2192.13,-579.01),
	vector2(-2082.07,-455.36),
}, {
	["name"] = "Miss",
	["minZ"] = 0.00,
	["maxZ"] = 85.00,
	["debugGrid"] = false
})

Miss:onPlayerInOut(function(isPointInside, point) 
	startControl(isPointInside)
	setVehicleInvisible(isPointInside)
end)

local Escolinha = PolyZone:Create({
	vector2(408.15,3551.61),
	vector2(408.41,3537.71),
	vector2(403.74,3537.3),
	vector2(401.24,3539.04),
	vector2(386.78,3536.82),
	vector2(368.46,3531.64),
	vector2(360.87,3530.42),
	vector2(352.13,3528.11),
	vector2(340.48,3528.31),
	vector2(335.79,3534.48),
	vector2(326.87,3538.7),
	vector2(319.72,3544.31),
	vector2(314.28,3554.07),
	vector2(312.8,3563.46),
	vector2(313.43,3571.65),
	vector2(315.04,3578.49),
	vector2(317.87,3583.87),
	vector2(320.48,3588.81),
	vector2(325.01,3595.41),
	vector2(328.96,3599.61),
	vector2(334.44,3604.76),
	vector2(342.13,3610.56),
	vector2(348.72,3613.99),
	vector2(354.89,3616.68),
	vector2(357.2,3616.26),
	vector2(360.4,3618.46),
	vector2(363.06,3619.65),
	vector2(371.22,3620.12),
	vector2(378.09,3619.72),
	vector2(380.29,3618.98),
	vector2(382.66,3616.49),
	vector2(387.14,3615.51),
	vector2(390.77,3615.73),
	vector2(394.33,3616.28),
	vector2(396.81,3617.68),
	vector2(399.28,3618.66),
	vector2(403.11,3616.86),
	vector2(406.78,3615.44),
	vector2(410.39,3614.01),
	vector2(408.52,3605.53),
	vector2(404.31,3581.68),
	vector2(404.07,3568.09),
	vector2(408.54,3560.47),
}, {
	["name"] = "Escolinha",
	["minZ"] = 25.00,
	["maxZ"] = 55.00,
	["debugGrid"] = false
})

Escolinha:onPlayerInOut(function(isPointInside, point) 
	startControl(isPointInside)
	setVehicleInvisible(isPointInside)
end)

local Jornal = PolyZone:Create({
	vector2(-623.77,-907.27),
	vector2(-624.72,-932.54),
	vector2(-613.43,-945.49),
	vector2(-559.54,-944.21),
	vector2(-554.99,-906.09),
}, {
	["name"] = "Jornal",
	["minZ"] = 10.00,
	["maxZ"] = 45.00,
	["debugGrid"] = false
})

Jornal:onPlayerInOut(function(isPointInside, point) 
	startControl(isPointInside)
	setVehicleInvisible(isPointInside)
end)

local TokyoCafe = PolyZone:Create({
	vector2(-567.42,-1170.6),
	vector2(-555.25,-1114.53),
	vector2(-554.41,-1041.33),
	vector2(-624.42,-1038.05),
	vector2(-624.96,-1169.74),
}, {
	["name"] = "TokyoCafe",
	["minZ"] = 15.00,
	["maxZ"] = 40.00,
	["debugGrid"] = false
})

TokyoCafe:onPlayerInOut(function(isPointInside, point) 
	startControl(isPointInside)
	setVehicleInvisible(isPointInside)
end)

local Bahamas = PolyZone:Create({
    vector2(-1382.91,-583.7),
    vector2(-1357.19,-622.91),
    vector2(-1405.31,-659.48),
    vector2(-1437.95,-610.94),
}, {
	["name"] = "Bahamas",
	["minZ"] = 15.00,
	["maxZ"] = 55.00,
	["debugGrid"] = false
})

Bahamas:onPlayerInOut(function(isPointInside, point) 
	startControl(isPointInside)
	setVehicleInvisible(isPointInside)
end)

local Blesseds = PolyZone:Create({
  vector2(-1802.0635986328, -1174.6726074219),
  vector2(-1787.9683837891, -1186.1402587891),
  vector2(-1791.6942138672, -1190.9304199219),
  vector2(-1781.3916015625, -1198.9046630859),
  vector2(-1810.4786376953, -1234.2757568359),
  vector2(-1801.2504882813, -1241.9454345703),
  vector2(-1826.3021240234, -1271.3040771484),
  vector2(-1866.3646240234, -1237.5919189453),
  vector2(-1860.5638427734, -1230.8813476563),
  vector2(-1880.3990478516, -1213.4064941406),
  vector2(-1832.0618896484, -1156.0240478516),
  vector2(-1805.8040771484, -1178.8359375)
}, {
	["name"] = "Blesseds",
	["minZ"] = 0.00,
	["maxZ"] = 40.00,
	["debugGrid"] = false
})

Blesseds:onPlayerInOut(function(isPointInside, point) 
	startControl(isPointInside)
	setVehicleInvisible(isPointInside)
end)

local Yummy = PolyZone:Create({
  vector2(-1187.8228759766, -1552.7974853516),
  vector2(-1197.4285888672, -1538.5385742188),
  vector2(-1172.2023925781, -1520.7209472656),
  vector2(-1170.0435791016, -1519.1873779297),
  vector2(-1159.0426025391, -1534.5008544922)
}, {
	["name"] = "Yummy",
	["minZ"] = -2.00,
	["maxZ"] = 15.00,
	["debugGrid"] = false
})

Yummy:onPlayerInOut(function(isPointInside, point) 
	startControl(isPointInside)
	setVehicleInvisible(isPointInside)
end)


local Minichefs = PolyZone:Create({
	vector2(1108.24,-708.94),
	vector2(1065.64,-731.01),
	vector2(1051.86,-717.04),
	vector2(1056.72,-706.83),
	vector2(1056.15,-677.06),
	vector2(1089.33,-667.04),
}, {
	["name"] = "Minichefs",
	["minZ"] = 55.00,
	["maxZ"] = 70.00,
	["debugGrid"] = false
})

Minichefs:onPlayerInOut(function(isPointInside, point) 
	startControl(isPointInside)
	setVehicleInvisible(isPointInside)
end)

local Clubinho = PolyZone:Create({
	vector2(-1758.18,-780.94),
	vector2(-1731.57,-750.47),
	vector2(-1772.62,-715.14),
	vector2(-1799.93,-745.39),
}, {
	["name"] = "Clubinho",
	["minZ"] = 05.00,
	["maxZ"] = 35.00,
	["debugGrid"] = false
})

Clubinho:onPlayerInOut(function(isPointInside, point) 
	startControl(isPointInside)
	setVehicleInvisible(isPointInside)
end)

local NorthHospital = PolyZone:Create({
	vector2(1821.14,3637.23),
	vector2(1928.79,3699.68),
	vector2(1903.11,3748.22),
	vector2(1793.65,3684.35),
}, {
	["name"] = "NorthHospital",
	["minZ"] = 25.00,
	["maxZ"] = 45.00,
	["debugGrid"] = false
})

NorthHospital:onPlayerInOut(function(isPointInside, point)
	startControl(isPointInside)
	setVehicleInvisible(isPointInside)
	setHospitalSafezone(isPointInside)
end)

local Park = PolyZone:Create({
	vector2(183.39,-843.27),
	vector2(176.8,-860.18),
	vector2(168.94,-876.36),
	vector2(161.78,-886.81),
	vector2(125.42,-985.46),
	vector2(115.15,-1018.4),
	vector2(160.73,-1032.92),
	vector2(204.53,-1048.95),
	vector2(219.25,-1007.88),
    vector2(254.25,-912.25),
	vector2(267.0,-876.73),
    vector2(266.58,-870.47),
	vector2(261.22,-864.44),
    vector2(192.06,-839.41),
	vector2(185.58,-839.14)
},{
	["name"] = "Park",
	["minZ"] = 25.00,
	["maxZ"] = 60.00,
	["debugGrid"] = false
})

Park:onPlayerInOut(function(isPointInside, point) 
	startControl(isPointInside)
end)

local GaragePark = PolyZone:Create({
	vector2(104.37,-1043.52),
	vector2(88.45,-1078.89),
	vector2(95.15,-1081.8),
	vector2(112.66,-1088.2),
	vector2(126.76,-1089.52),
	vector2(127.22,-1086.35),
	vector2(166.07,-1086.58),
	vector2(166.53,-1089.2),
	vector2(173.15,-1088.74),
    vector2(174.02,-1073.35),
	vector2(170.84,-1071.11),
    vector2(151.07,-1064.08),
	vector2(148.53,-1059.41),
    vector2(123.51,-1050.32)
},{
	["name"] = "GaragePark",
	["minZ"] = 25.00,
	["maxZ"] = 60.00,
	["debugGrid"] = false
})

GaragePark:onPlayerInOut(function(isPointInside, point) 
	startControl(isPointInside)
end)

local InteriorVanilla = PolyZone:Create({
	vector2(101.36,-1317.05),
	vector2(86.04,-1290.03),
	vector2(98.47,-1283.64),
	vector2(131.82,-1277.02),
	vector2(140.71,-1289.73),
},{
	["name"] = "Interior Vanilla",
	["minZ"] = 0.00,
	["maxZ"] = 60.00,
	["debugGrid"] = false
})

InteriorVanilla:onPlayerInOut(function(isPointInside, point) 
	startControl(isPointInside)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADSAFEZONE
-----------------------------------------------------------------------------------------------------------------------------------------
function setHospitalSafezone(isPointInside)
	if isPointInside and not hospitalSafeStatus then
		hospitalSafeStatus = true
		LocalPlayer.state:set("HospitalSafezone", true, true)
	elseif not isPointInside and hospitalSafeStatus then
		hospitalSafeStatus = false
		LocalPlayer.state:set("HospitalSafezone", false, true)
	end
end

function startControl(isPointInside)
    if not isPointInside and safeStatus then
        safeStatus = false
        LocalPlayer.state:set("Safezone", false, true)
    end

    if isPointInside and not safeStatus and not LocalPlayer["state"]["Arena"] then
        safeStatus = true
        LocalPlayer.state:set("Safezone", true, true)

        Citizen.CreateThread(function()
			local weaponWrenchHash = GetHashKey("WEAPON_WRENCH")
			local weaponStungunHash = GetHashKey("WEAPON_STUNGUN")
            while safeStatus do
				local ped = PlayerPedId()
				local currentWeapon = GetSelectedPedWeapon(ped)
				local stungunActive = (currentWeapon == weaponStungunHash)

				if not IsPauseMenuActive() then
					if not stungunActive then
						DisableControlAction(0,18,true)
						DisableControlAction(0,24,true)
						DisableControlAction(0,25,true)
						DisableControlAction(2,24,true)
						DisableControlAction(2,25,true)
						DisableControlAction(0,37,true)
						DisableControlAction(0,45,true)
						DisableControlAction(0,58,true)
						DisableControlAction(0,69,true)
						DisableControlAction(0,80,true)
						DisableControlAction(0,92,true)
						DisableControlAction(0,106,true)
						DisableControlAction(0,122,true)
						DisableControlAction(0,140,true)
						DisableControlAction(0,141,true)
						DisableControlAction(0,142,true)
						DisableControlAction(2,140,true)
						DisableControlAction(2,141,true)
						DisableControlAction(2,142,true)
						DisableControlAction(0,143,true)
						DisableControlAction(0,144,true)
						DisableControlAction(0,176,true)
						DisableControlAction(0,223,true)
						DisableControlAction(0,229,true)
						DisableControlAction(0,237,true)
						DisableControlAction(0,257,true)
						DisableControlAction(0,263,true)
						DisableControlAction(0,250,true)
						DisableControlAction(0,310,true)
						DisableControlAction(0,329,true)
						DisableControlAction(0,346,true)
						DisablePlayerFiring(ped, true)
					end
				end

				if not IsPedInAnyVehicle(ped) then
					if currentWeapon ~= weaponWrenchHash and currentWeapon ~= weaponStungunHash then
						SetCurrentPedWeapon(ped, GetHashKey("WEAPON_UNARMED"), true)
					end
				end

				Citizen.Wait(0)
			end
        end)
    end
end

function setVehicleInvisible(isPointInside) 
    if not isPointInside and vehicleStatus then
        vehicleStatus = false
    end
	
	if isPointInside and not vehicleStatus then
		vehicleStatus = true
		local Ped = PlayerPedId()

		Citizen.CreateThread(function()
            while vehicleStatus do 
				local timeIdle = 500

        		if IsPedInAnyVehicle(Ped) then
        		    timeIdle = 0
        		    if not IsEntityGhostedToLocalPlayer(Ped) then
        		        SetLocalPlayerAsGhost(true)
        		        SetGhostedEntityAlpha(240)
        		    end
        		else
        		    if IsEntityGhostedToLocalPlayer(Ped) then
        		        SetLocalPlayerAsGhost(false)
        		    end
        		end

				Citizen.Wait(timeIdle)
			end
		end)

		Citizen.CreateThread(function()
			while true do
				if not vehicleStatus then
					if IsEntityGhostedToLocalPlayer(PlayerPedId()) then
						SetLocalPlayerAsGhost(false)
					end
					break
				end

				Citizen.Wait(500)
			end
		end)
	end
end

function setVoiceStatus(isPointInside) 
	if not isPointInside and voiceStatus then
        voiceStatus = false
    end

	if isPointInside and not voiceStatus then
		voiceStatus = true

		Citizen.CreateThread(function()
			while safeStatus do
				TriggerEvent("hud:Voip",2)
				TriggerEvent("pma-voice:setTalkingMode",2)

				Citizen.Wait(500)
			end
		end)
	end
end

function resetVehicleMaxSpeed(vehicle)
	if DoesEntityExist(vehicle) then
		local defaultSpeed = GetVehicleHandlingFloat(vehicle,"CHandlingData","fInitialDriveMaxFlatVel")
		SetVehicleMaxSpeed(vehicle, defaultSpeed)
	end
end

function setVehicleSpeedLimit(isPointInside, speedKmh)
	if not speedKmh then
		return
	end

	if not isPointInside and speedStatus then
		speedStatus = false
		speedLimit = nil

		if speedVehicle then
			resetVehicleMaxSpeed(speedVehicle)
			speedVehicle = nil
		end
	end

	if isPointInside and not speedStatus then
		speedStatus = true
		speedLimit = speedKmh / 3.6

		Citizen.CreateThread(function()
			while speedStatus do
				local timeIdle = 500
				local ped = PlayerPedId()

				if IsPedInAnyVehicle(ped) then
					local vehicle = GetVehiclePedIsIn(ped,false)

					if GetPedInVehicleSeat(vehicle,-1) == ped then
						timeIdle = 0
						speedVehicle = vehicle
						SetVehicleMaxSpeed(vehicle, speedLimit)
					end
				else
					if speedVehicle then
						resetVehicleMaxSpeed(speedVehicle)
						speedVehicle = nil
					end
				end

				Citizen.Wait(timeIdle)
			end
		end)
	end
end
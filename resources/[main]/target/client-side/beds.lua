-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Previous = nil
local Treatment = false
local TreatmentTimer = 0
local TreatmentStartCoords = nil
-----------------------------------------------------------------------------------------------------------------------------------------
-- TARGET:PUTBED
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("target:PutBed")
AddEventHandler("target:PutBed", function(Number)
	if not Previous then
		local Ped = PlayerPedId()
		Previous = GetEntityCoords(Ped)
		SetEntityCoords(Ped, Beds[Number]["Coords"]["x"], Beds[Number]["Coords"]["y"], Beds[Number]["Coords"]["z"] - 1, false, false, false, false)
		vRP.playAnim(false, { "amb@world_human_sunbathe@female@back@idle_a", "idle_a" }, true)
		SetEntityHeading(Ped, Beds[Number]["Heading"] - 180.0)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- TARGET:UPBED
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("target:UpBed")
AddEventHandler("target:UpBed", function()
	if Previous then
		local Ped = PlayerPedId()
		SetEntityCoords(Ped, Previous["x"], Previous["y"], Previous["z"] - 1, false, false, false, false)
		Previous = nil
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- STARTTREATMENT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("target:StartTreatment")
AddEventHandler("target:StartTreatment", function()
	if not Treatment then
		local Ped = PlayerPedId()
		TreatmentStartCoords = GetEntityCoords(Ped)
		LocalPlayer["state"]:set("Commands", true, true)
		LocalPlayer["state"]:set("Buttons", true, true)
		LocalPlayer["state"]:set("Cancel", true, true)
		NetworkSetFriendlyFireOption(false)
		TriggerEvent("paramedic:Reset")
		Treatment = true
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADBEDS
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		local Ped = PlayerPedId()
		if Previous and not IsEntityPlayingAnim(Ped, "amb@world_human_sunbathe@female@back@idle_a", "idle_a", 3) then
			SetEntityCoords(Ped, Previous["x"], Previous["y"], Previous["z"] - 1, false, false, false, false)
			Previous = nil
		end

		Wait(10000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- THREADTREATMENT
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		if Treatment then
			local Ped = PlayerPedId()
			local CurrentCoords = GetEntityCoords(Ped)

			if TreatmentStartCoords then
				local distance = #(CurrentCoords - TreatmentStartCoords)
				if distance > 2.0 then
					Treatment = false
					TreatmentStartCoords = nil
					NetworkSetFriendlyFireOption(true)
					LocalPlayer["state"]:set("Cancel", false, true)
					LocalPlayer["state"]:set("Buttons", false, true)
					LocalPlayer["state"]:set("Commands", false, true)
					TriggerEvent("Notify", "negado", "Tratamento cancelado! Você saiu da área.", 5000)
					Wait(300)
				end
			end
			
			if Treatment and GetGameTimer() >= TreatmentTimer then
				local Health = GetEntityHealth(Ped)
				TreatmentTimer = GetGameTimer() + 300

				if Health < 200 then
					SetEntityHealth(Ped, Health + 1)
				else
					Treatment = false
					TreatmentStartCoords = nil
					NetworkSetFriendlyFireOption(true)
					LocalPlayer["state"]:set("Cancel", false, true)
					LocalPlayer["state"]:set("Buttons", false, true)
					LocalPlayer["state"]:set("Commands", false, true)
					TriggerEvent("Notify","sucess","Tratamento concluido.",5000)
				end
			end
		end

		Wait(300)
	end
end)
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
-- INBED
-----------------------------------------------------------------------------------------------------------------------------------------
function IsPlayerInBedAnimation(targetPed)
    return IsEntityPlayingAnim(targetPed, "anim@gangops@morgue@table@", "body_search", 3)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- TARGET:PACIENTEDEITAR
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("target:pacienteDeitar")
AddEventHandler("target:pacienteDeitar", function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local foundBed = false
    local bedModels = {
        1631638868, 2117668672, -1498379115, -1519439119,
        -289946279, 835950247, -1403587288, 1760722572,
        `shmann_ehos_resbed01`, `shmann_ehos_resbed02`,
        `shmann_ehos_resbed03`, `shmann_ehos_bed05`
    }

    for _, model in pairs(bedModels) do
        local object = GetClosestObjectOfType(coords.x, coords.y, coords.z, 2.0, model, false, false, false)
        
        if DoesEntityExist(object) then
            local objCoords = GetEntityCoords(object)
            local bedModel = GetEntityModel(object)
            local bedHeading = GetEntityHeading(object)
            local offset = Beds[bedModel] or { 1.0, 0.0 }
            
            SetEntityCoords(ped, objCoords.x, objCoords.y, objCoords.z + offset[1], true, false, false, false)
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
        end
    end
    
    if not foundBed then
        TriggerEvent("Notify", "negado", "Nenhuma maca encontrada por perto", 3000)
    end
end)
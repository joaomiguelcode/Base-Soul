-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local robberyAnimActive = false
local robberyBag = nil
local currentRobberyNumber = nil
local cancelTriggered = false

-----------------------------------------------------------------------------------------------------------------------------------------
-- FUNCTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
function LoadAnim(dict)
	while not HasAnimDictLoaded(dict) do
		RequestAnimDict(dict)
		Wait(10)
	end
	return true
end

function StartRobberyAnimation(robberyNumber, duration)
	local ped = PlayerPedId()
	
	if robberyAnimActive then
		return
	end
	
	robberyAnimActive = true
	currentRobberyNumber = robberyNumber
	cancelTriggered = false
	
	LoadAnim("anim@heists@ornate_bank@grab_cash_heels")
	
	SetPedComponentVariation(ped, 5, 0, 0, 0)
	
	local bagHash = GetHashKey("prop_cs_heist_bag_01")
	
	RequestModel(bagHash)
	while not HasModelLoaded(bagHash) do
		Wait(10)
	end
	
	local coords = GetEntityCoords(ped)
	robberyBag = CreateObject(bagHash, coords.x, coords.y, coords.z + 20, true, true, true)
	SetEntityAsMissionEntity(robberyBag, true, true)
	
	local boneIndex = GetPedBoneIndex(ped, 57005)
	AttachEntityToEntity(robberyBag, ped, boneIndex, -0.10, 0.05, -0.48, 300.0, 200.0, 300.0, true, true, false, true, 1, true)

	TaskPlayAnim(ped, "anim@heists@ornate_bank@grab_cash_heels", "grab", 8.0, 8.0, -1, 1, 0, 0, 0, 0)

	if duration and duration > 0 then
		TriggerEvent("hud:StartRobberyCountdown", duration)
	end
end

function StopRobberyAnimation()
	if not robberyAnimActive then
		return
	end
	
	local ped = PlayerPedId()
	
	ClearPedTasks(ped)
	
	if DoesEntityExist(robberyBag) then
		DeleteEntity(robberyBag)
		robberyBag = nil
	end
	
	TriggerEvent("hud:StopRobberyCountdown")
	
	robberyAnimActive = false
	currentRobberyNumber = nil
	cancelTriggered = false
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- ROBBERYS:INIT
-----------------------------------------------------------------------------------------------------------------------------------------

CreateThread(function()
	Wait(500)

	for Number,v in pairs(Robberys) do
		exports["target"]:AddCircleZone("Robberys:"..Number,v["Coords"],0.5,{
			name = "Robberys:"..Number,
			heading = 3374176
		},{
			shop = Number,
			Distance = 1.0,
			options = {
				{
					event = "robberys:Init",
					tunnel = "server",
					label = "Roubar"
				}
			}
		})
	end
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- ROBBERYS:STARTANIMATION
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("robberys:StartAnimation")
AddEventHandler("robberys:StartAnimation", function(robberyNumber, duration)
	StartRobberyAnimation(robberyNumber, duration)
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- ROBBERYS:STOPANIMATION
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("robberys:StopAnimation")
AddEventHandler("robberys:StopAnimation", function()
	StopRobberyAnimation()
end)

-----------------------------------------------------------------------------------------------------------------------------------------
-- THREAD: MANTER ANIMAÇÃO
-----------------------------------------------------------------------------------------------------------------------------------------
CreateThread(function()
	while true do
		if robberyAnimActive then
			local ped = PlayerPedId()
			
			if not IsEntityPlayingAnim(ped, "anim@heists@ornate_bank@grab_cash_heels", "grab", 3) then
				TaskPlayAnim(ped, "anim@heists@ornate_bank@grab_cash_heels", "grab", 8.0, 8.0, -1, 1, 0, 0, 0, 0)
			end
			
			if currentRobberyNumber and Robberys[currentRobberyNumber] and not cancelTriggered then
				local coords = GetEntityCoords(ped)
				local robberyCoords = Robberys[currentRobberyNumber]["Coords"]
				local distance = #(coords - robberyCoords)
				
				if distance > 4.0 then
					cancelTriggered = true
					TriggerServerEvent("robberys:Cancel", currentRobberyNumber)
					StopRobberyAnimation()
				end
			end
			
			Wait(1000)
		else
			Wait(5000)
		end
	end
end)
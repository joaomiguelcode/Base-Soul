local Textform = {}

RegisterNetEvent("hud:Textform")
AddEventHandler("hud:Textform",function(Coords,Text,Seconds)
	Textform[#Textform + 1] = {
		["Text"] = Text,
		["Coords"] = Coords,
		["Seconds"] = GetGameTimer() + Seconds
	}
end)

CreateThread(function()
	while true do
		local TimeDistance = 999
		if LocalPlayer["state"]["Textform"] then
			local Ped = PlayerPedId()
			local Coords = GetEntityCoords(Ped)

			for Number,v in pairs(Textform) do
				local Distance = #(Coords - v["Coords"])
				if Distance <= 15 and GetGameTimer() <= v["Seconds"] then
					TimeDistance = 1
					local _,X,Y = GetScreenCoordFromWorldCoord(v["Coords"]["x"],v["Coords"]["y"],v["Coords"]["z"])

					SetTextFont(0)
					SetTextProportional(true)
					SetTextScale(0.0, 0.35)
					SetTextColour(255, 255, 255, 215)
					SetTextDropshadow(0, 0, 0, 0, 255)
					SetTextEdge(2, 0, 0, 0, 150)
					SetTextDropShadow()
					SetTextOutline()
					SetTextCentre(true)
					SetTextEntry("STRING")
					AddTextComponentString(v["Text"])
					DrawText(X, Y)
				end
			end
		end

		Wait(TimeDistance)
	end
end)

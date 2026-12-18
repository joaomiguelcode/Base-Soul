-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIÁVEIS
-----------------------------------------------------------------------------------------------------------------------------------------
local tencodeInformations = { 
	["QTI"] = "1",
	["QTH"] = "2",
	["QRR"] = "3",
	["QRT"] = "4",
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- SEND CODE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("sendCode", function(data)
	if not tencodeInformations[data["code"]] then 
		return 
	end

	TriggerServerEvent("dynamic:Tencode",tencodeInformations[data["code"]])	
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLOSE INTERFACE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("closeInterface",function()
	SetNuiFocus(false,false)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- OPEN FUNCTIONS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterKeyMapping("tencodeFunctions","Abrir menu de chamados policiais.","keyboard","F3")
RegisterCommand("tencodeFunctions",function()
	if LocalPlayer["state"]["Police"] or LocalPlayer["state"]["Dip"] or LocalPlayer["state"]["PoliceNorte"] and not IsPauseMenuActive() then
		if not LocalPlayer["state"]["Commands"] and not LocalPlayer["state"]["Handcuff"] and LocalPlayer["state"]["Route"] < 900000 then
			SetNuiFocus(true, true)
			SendNUIMessage({ setVisible = true })
		end
	end
end)
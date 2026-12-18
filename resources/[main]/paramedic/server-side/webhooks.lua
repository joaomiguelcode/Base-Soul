-----------------------------------------------------------------------------------------------------------------------------------------
-- WEBHOOKS
-----------------------------------------------------------------------------------------------------------------------------------------

local webhookURLs = {
	aphRevive = "https://discord.com/api/webhooks/1451314780668432639/v-ULKYxfKh4P3-m9Vm2uPfRm4yKEdrxGoKnNI1rWV8q4_M6vh280L1nPt9RjXLa7Ps72", 
}

local function formatMoney(value)
	local numValue = tonumber(value) or 0
	if parseFormat then
		return "$" .. parseFormat(numValue)
	else
		return "$" .. math.floor(numValue)
	end
end

function SendAPHReviveWebhook(medicID, patientID)
	local medicIdentity = vRP.Identity(medicID)
	local patientIdentity = vRP.Identity(patientID)
	
	if not medicIdentity or not patientIdentity then
		return
	end
	
	local medicName = medicIdentity.name .. " " .. medicIdentity.name2
	local patientName = patientIdentity.name .. " " .. patientIdentity.name2
	
	PerformHttpRequest(webhookURLs.aphRevive, function(err, text, headers) end, "POST", json.encode({
		embeds = {
			{
				author = {
					name = "Reanimação realizada",
					icon_url = "https://cdn-icons-png.flaticon.com/512/2689/2689886.png"
				},
				fields = {
					{
						name = "Médico Policial APH",
						value = "```ini\n[" .. medicID .. "] " .. medicName .. "\n```"
					},
					{
						name = "Paciente",
						value = "```ini\n[" .. patientID .. "] " .. patientName .. "\n```"
					}
				},
				color = 0x00BEFA
			}
		}
	}), {["Content-Type"] = "application/json"})
end


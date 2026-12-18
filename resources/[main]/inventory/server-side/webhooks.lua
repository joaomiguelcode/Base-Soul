-----------------------------------------------------------------------------------------------------------------------------------------
-- WEBHOOKS
-----------------------------------------------------------------------------------------------------------------------------------------

local webhookURLs = {
	policeHandcuff = "https://discord.com/api/webhooks/1451315504412102851/4l36EYf321BDL6nujxKQ5k5404AM55VLejpHvCZTNuNtHYsYvQ1CM9tCupzeXTILXF2S", 
}

function SendPoliceHandcuffWebhook(officerID, targetID, action)
	local officerIdentity = vRP.Identity(officerID)
	local targetIdentity = vRP.Identity(targetID)
	
	if not officerIdentity or not targetIdentity then
		return
	end
	
	local officerName = officerIdentity.name .. " " .. officerIdentity.name2
	local targetName = targetIdentity.name .. " " .. targetIdentity.name2
	
	local actionText = action == "cuff" and "Algemou" or "Desalgemou"
	local actionColor = 0x00BEFA
	
	PerformHttpRequest(webhookURLs.policeHandcuff, function(err, text, headers) end, "POST", json.encode({
		embeds = {
			{
				author = {
					name = actionText .. " um cidadão",
					icon_url = "https://cdn-icons-png.flaticon.com/512/1159/1159633.png"
				},
				fields = {
					{
						name = "Oficial",
						value = "```ini\n[" .. officerID .. "] " .. officerName .. "\n```"
					},
					{
						name = "Cidadão",
						value = "```ini\n[" .. targetID .. "] " .. targetName .. "\n```"
					},
					{
						name = "Ação",
						value = "```fix\n" .. actionText .. "\n```",
						inline = true
					}
				},
				color = actionColor
			}
		}
	}), {["Content-Type"] = "application/json"})
end


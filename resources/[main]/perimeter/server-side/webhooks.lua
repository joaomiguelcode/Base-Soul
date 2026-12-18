-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")

-----------------------------------------------------------------------------------------------------------------------------------------
-- WEBHOOKS
-----------------------------------------------------------------------------------------------------------------------------------------

local webhookURLs = {
	perimetercreated = "https://discord.com/api/webhooks/1451317734762745900/EUgpJ58yvdvqTWwQPtJq5cyVLkHXadGfFMvakAiPv1uMkIn03dBxpGKjdj3VabMpQkyW", 
	perimetercreatedstaff = "https://discord.com/api/webhooks/1487529398377648180/ZQdpeno9TN9ttOVlsZfFi__JtLdWycTsvaGUs4vIaXJdubkE78DANI_3acYHhCFcK3x1",
	perimeterremoved = "https://discord.com/api/webhooks/1451317778786029743/lXvlSbzS9ZKcUptSu5cUtfcFwCN4E6G682PzE3AqqLw92QDU7Uq8t-GoQ3TWZu_ZXvFq", 
	perimeterremovedstaff = "https://discord.com/api/webhooks/1487529620818497708/iUNHhK1sIEti56wtLRZIT68_hEokxNklq4akpZ9GApUvodnVDRD5YzG3iUvMsFIi_tYF"
}

function SendPerimeterCreatedWebhook(officerID, perimeterID, perimeterName, coords)
	local officerIdentity = vRP.Identity(officerID)
	
	if not officerIdentity then
		return
	end
	
	local officerName = officerIdentity.name .. " " .. officerIdentity.name2
	
	PerformHttpRequest(webhookURLs.perimetercreated, function(err, text, headers) end, "POST", json.encode({
		embeds = {
			{
				author = {
					name = "Perímetro criado",
					icon_url = "https://cdn-icons-png.flaticon.com/512/1159/1159633.png"
				},
				fields = {
					{
						name = "Oficial",
						value = "```ini\n[" .. officerID .. "] " .. officerName .. "\n```"
					},
					{
						name = "Nome do Perímetro",
						value = "```fix\n" .. perimeterName .. "\n```"
					},
					{
						name = "ID do Perímetro",
						value = "```fix\n" .. perimeterID .. "\n```",
						inline = true
					},
					{
						name = "Distância",
						value = "```fix\n250 metros\n```",
						inline = true
					},
					{
						name = "Coordenadas",
						value = "```fix\nX: " .. math.floor(coords.x) .. " | Y: " .. math.floor(coords.y) .. " | Z: " .. math.floor(coords.z) .. "\n```"
					}
				},
				color = 0x00BEFA
			}
		}
}), {["Content-Type"] = "application/json"})

	PerformHttpRequest(webhookURLs.perimetercreatedstaff, function(err, text, headers) end, "POST", json.encode({
		embeds = {
			{
				author = {
					name = "Perímetro criado",
					icon_url = "https://cdn-icons-png.flaticon.com/512/1159/1159633.png"
				},
				fields = {
					{
						name = "Oficial",
						value = "```ini\n[" .. officerID .. "] " .. officerName .. "\n```"
					},
					{
						name = "Nome do Perímetro",
						value = "```fix\n" .. perimeterName .. "\n```"
					},
					{
						name = "ID do Perímetro",
						value = "```fix\n" .. perimeterID .. "\n```",
						inline = true
					},
					{
						name = "Distância",
						value = "```fix\n250 metros\n```",
						inline = true
					},
					{
						name = "Coordenadas",
						value = "```fix\nX: " .. math.floor(coords.x) .. " | Y: " .. math.floor(coords.y) .. " | Z: " .. math.floor(coords.z) .. "\n```"
					}
				},
				color = 0x00BEFA
			}
		}
}), {["Content-Type"] = "application/json"})

end

function SendPerimeterRemovedWebhook(officerID, perimeterID, perimeterName, isAuto)
	local officerIdentity = vRP.Identity(officerID)
	
	local authorName = isAuto and "Perímetro removido automaticamente" or "Perímetro removido"
	local officerField = nil
	
	if officerIdentity then
		local officerName = officerIdentity.name .. " " .. officerIdentity.name2
		officerField = {
			name = "Oficial",
			value = "```ini\n[" .. officerID .. "] " .. officerName .. "\n```"
		}
	end
	
	local fields = {}
	
	if officerField then
		table.insert(fields, officerField)
	end
	
	table.insert(fields, {
		name = "Nome do Perímetro",
		value = "```fix\n" .. perimeterName .. "\n```"
	})
	
	table.insert(fields, {
		name = "ID do Perímetro",
		value = "```fix\n" .. perimeterID .. "\n```",
		inline = true
	})
	
	table.insert(fields, {
		name = "Tipo de Remoção",
		value = "```fix\n" .. (isAuto and "Automática (20 min)" or "Manual") .. "\n```",
		inline = true
	})
	
	PerformHttpRequest(webhookURLs.perimeterremoved, function(err, text, headers) end, "POST", json.encode({
		embeds = {
			{
				author = {
					name = authorName,
					icon_url = "https://cdn-icons-png.flaticon.com/512/1159/1159633.png"
				},
				fields = fields,
				color = 0x00BEFA
			}
		}
	}), {["Content-Type"] = "application/json"})

	PerformHttpRequest(webhookURLs.perimeterremovedstaff, function(err, text, headers) end, "POST", json.encode({
		embeds = {
			{
				author = {
					name = authorName,
					icon_url = "https://cdn-icons-png.flaticon.com/512/1159/1159633.png"
				},
				fields = fields,
				color = 0x00BEFA
			}
		}
	}), {["Content-Type"] = "application/json"})
end


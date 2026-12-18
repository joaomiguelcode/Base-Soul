-----------------------------------------------------------------------------------------------------------------------------------------
-- WEBHOOKS
-----------------------------------------------------------------------------------------------------------------------------------------

local function formatCoords(coords)
	if not coords then return "N/A" end
	return string.format("%.2f, %.2f, %.2f", coords.x, coords.y, coords.z)
end

function SendPoliceShopWebhook(officerID, itemName, amount, totalPrice, playerCoords)
	local identity = vRP.Identity(officerID)
	if not identity then
		return
	end
	
	local officerName = identity.name .. " " .. identity.name2
	
	exports["vrp"]:Embed("PoliceShop",
		"**Comando:** Compra na Loja Policial" ..
		"\n**Passaporte:** " .. officerID ..
		"\n**Nome:** " .. officerName ..
		"\n**Item:** " .. amount .. "x " .. itemName ..
		"\n**Valor Total:** $" .. totalPrice ..
		"\n**CDS de Compra:** " .. formatCoords(playerCoords) ..
		"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S")
	)
end


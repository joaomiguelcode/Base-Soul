-----------------------------------------------------------------------------------------------------------------------------------------
-- CARTEIRA OAB
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp", "lib/Tunnel")
local vKEYBOARD = Tunnel.getInterface("keyboard")

local CACHE_TTL_EMPTY = 60
local COUNTER_KEY = "carteiraadvogado:counter"
local OabCache = {}

local function cacheId(holderPassport)
	return tostring(holderPassport)
end

function vRP.CarteiraAdvogadoDataKey(holderPassport)
	return "carteiraadvogado:" .. tostring(holderPassport)
end

function vRP.CarteiraAdvogadoInvalidateCache(holderPassport)
	OabCache[cacheId(holderPassport)] = nil
end

function vRP.CarteiraAdvogadoGet(holderPassport)
	if not holderPassport then return nil end

	local id = cacheId(holderPassport)
	local now = os.time()
	local cached = OabCache[id]

	if cached then
		if cached.data then return cached.data end
		if cached.emptyUntil and cached.emptyUntil > now then return nil end
	end

	local rows = vRP.Query("entitydata/GetData", { dkey = vRP.CarteiraAdvogadoDataKey(holderPassport) })
	if rows and rows[1] and rows[1]["dvalue"] and rows[1]["dvalue"] ~= "" and rows[1]["dvalue"] ~= "{}" and rows[1]["dvalue"] ~= "[]" then
		local ok, data = pcall(json.decode, rows[1]["dvalue"])
		if ok and type(data) == "table" and data["holderPassport"] then
			OabCache[id] = { data = data }
			return data
		end
	end

	OabCache[id] = { emptyUntil = now + CACHE_TTL_EMPTY }
	return nil
end

local function getNextRegistrationNumber()
	local rows = vRP.Query("entitydata/GetData", { dkey = COUNTER_KEY })
	local current = 0
	if rows and rows[1] and rows[1]["dvalue"] and rows[1]["dvalue"] ~= "" then
		current = tonumber(rows[1]["dvalue"]) or 0
	end

	local next = current + 1
	vRP.Query("entitydata/SetData", {
		dkey = COUNTER_KEY,
		dvalue = tostring(next),
	})

	return string.format("%05d", next)
end

function vRP.CarteiraAdvogadoRegister(holderPassport, issuerPassport, nome, sexo, dataNasc)
	if not holderPassport or not issuerPassport then return false end

	holderPassport = parseInt(holderPassport)
	issuerPassport = parseInt(issuerPassport)

	local registrationNumber = getNextRegistrationNumber()
	local expedidoEm = os.time()
	local data = {
		["holderPassport"] = holderPassport,
		["nome"] = nome,
		["sexo"] = sexo,
		["dataNasc"] = dataNasc,
		["registrationNumber"] = registrationNumber,
		["expedidoEm"] = expedidoEm,
		["issuerPassport"] = issuerPassport,
	}

	vRP.Query("entitydata/SetData", {
		dkey = vRP.CarteiraAdvogadoDataKey(holderPassport),
		dvalue = json.encode(data),
	})

	OabCache[cacheId(holderPassport)] = { data = data }
	return true, registrationNumber
end

local function findFirstBlankSlot(issuerPassport)
	local Inventory = vRP.Inventory(issuerPassport)
	if not Inventory then return nil, nil end

	for Index, v in pairs(Inventory) do
		if v and v["item"] then
			local Split = splitString(v["item"], "-")
			if Split[1] == "carteiraadvogado" then
				return v["item"], tostring(Index)
			end
		end
	end

	return nil, nil
end

function vRP.CarteiraAdvogadoJuridicoRegister(source, fullItem, slot)
	local issuerPassport = vRP.Passport(source)
	if not issuerPassport then return end

	if not vRP.HasGroup(issuerPassport, "Juridico") then
		TriggerClientEvent("Notify", source, "negado", "Apenas membros do <b>Jurídico</b> podem registrar carteirinhas da OAB.", 5000)
		return
	end

	TriggerClientEvent("inventory:Close", source)

	local Full, Slot = fullItem, (slot ~= nil and tostring(slot) or nil)
	if not Full or not Slot then
		Full, Slot = findFirstBlankSlot(issuerPassport)
	end

	if not Full or not Slot then
		TriggerClientEvent("Notify", source, "negado", "Você precisa de uma <b>carteirinha da OAB</b> em branco no inventário.", 5000)
		return
	end

	local Keyboard = vKEYBOARD.keyFourth(source, "Passaporte do Advogado:", "Nome Completo:", "Sexo:", "Data de Nascimento:")
	if not Keyboard then return end

	local targetPassport = parseInt(Keyboard[1])
	local nome = Keyboard[2]
	local sexo = Keyboard[3]
	local dataNasc = Keyboard[4]

	if not targetPassport or targetPassport <= 0 then
		TriggerClientEvent("Notify", source, "negado", "Passaporte inválido.", 5000)
		return
	end

	local targetIdentity = vRP.Identity(targetPassport)
	if not targetIdentity then
		TriggerClientEvent("Notify", source, "negado", "Passaporte não encontrado no sistema.", 5000)
		return
	end

	local targetSource = vRP.Source(targetPassport)
	if not targetSource then
		TriggerClientEvent("Notify", source, "negado", "O advogado precisa estar online para receber a carteirinha da OAB.", 5000)
		return
	end

	local ok, regNumber = vRP.CarteiraAdvogadoRegister(targetPassport, issuerPassport, nome, sexo, dataNasc)
	if not ok then
		TriggerClientEvent("Notify", source, "negado", "Erro ao registrar a carteirinha da OAB.", 5000)
		return
	end

	if vRP.TakeItem(issuerPassport, Full, 1, true, Slot) then
		vRP.GiveItem(targetPassport, "carteiraadvogado", 1, true)
		TriggerClientEvent("Notify", source, "sucess", "Carteirinha da OAB registrada. Nº " .. regNumber, 7000)
		TriggerClientEvent("inventory:Update", source, "Backpack")
	end
end

RegisterCommand("registraroab", function(source)
	if source == 0 then return end
	vRP.CarteiraAdvogadoJuridicoRegister(source, nil, nil)
end)

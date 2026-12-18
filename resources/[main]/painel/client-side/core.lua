-----------------------------------------------------------------------------------------------------------------------------------------
-- VRP
-----------------------------------------------------------------------------------------------------------------------------------------
local Tunnel = module("vrp","lib/Tunnel")
local Proxy = module("vrp","lib/Proxy")
vRP = Proxy.getInterface("vRP")
-----------------------------------------------------------------------------------------------------------------------------------------
-- CONNECTION
-----------------------------------------------------------------------------------------------------------------------------------------
Soul = {}
Tunnel.bindInterface("painel",Soul)
vSERVER = Tunnel.getInterface("painel")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local memberData = {}
local orgRoleHierarchy = {}
local OrgName = ""
local max = 0
local MembersOnline = 0
local hasService = false
local isPanelOpen = false
-----------------------------------------------------------------------------------------------------------------------------------------
-- MUGSHOT
-----------------------------------------------------------------------------------------------------------------------------------------
local function GetPlayerMugshotUrl()
	local ped = PlayerPedId()
	local handle = RegisterPedheadshot(ped)
	if not handle or handle == 0 then return "" end
	local timeout = GetGameTimer() + 800
	while (not IsPedheadshotReady(handle) or not IsPedheadshotValid(handle)) and GetGameTimer() < timeout do
		Citizen.Wait(0)
	end
	local url = ""
	if IsPedheadshotValid(handle) then
		local txd = GetPedheadshotTxdString(handle)
		if txd and txd ~= "" then
			url = "https://nui-img/" .. txd .. "/" .. txd .. "?t" .. tostring(GetGameTimer())
			Citizen.SetTimeout(3000, function()
				if handle and handle ~= 0 then
					UnregisterPedheadshot(handle)
				end
			end)
		else
			UnregisterPedheadshot(handle)
		end
	else
		UnregisterPedheadshot(handle)
	end
	return url
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- OPEN
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Open(Data)
	memberData = Data.members
	orgRoleHierarchy = Data.roleHierarchy or {}
	OrgName = Data.groupName
	max = Data.max
	MembersOnline = Data.totalOnline
	hasService = Data.hasService or false
	isPanelOpen = true

	local playerName = (Data.playerName and tostring(Data.playerName)) or ""
	local playerId = (Data.playerId and tonumber(Data.playerId)) or 0
	local playerMugshot = GetPlayerMugshotUrl()

	SetNuiFocus(true, true)
	SendNUIMessage({
		action = "showUi",
		resourceName = GetCurrentResourceName(),
		orgName = OrgName,
		memberList = memberData,
		max = max,
		totalOnline = MembersOnline,
		hasService = hasService,
		playerName = playerName,
		playerId = playerId,
		playerMugshot = playerMugshot,
		restrictedPanel = (Data.restrictedPanel == true),
		showCupulaCategory = (Data.showCupulaCategory == true),
		cupulaMembers = Data.cupulaMembers or {},
		adminHierarchy = Data.adminHierarchy or {},
		roleHierarchy = orgRoleHierarchy
	})

	vRP._CreateObjects("amb@code_human_in_bus_passenger_idles@female@tablet@idle_a", "idle_a", "prop_cs_tablet", 49, 28422, -0.05, 0.0, 0.0, 0.0, 0.0, 0.0)
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- MEMBER LIST
-----------------------------------------------------------------------------------------------------------------------------------------
local function MemberList()
	if not isPanelOpen then return end
	
	local Data = vSERVER.MemberList(OrgName)
	if not Data then 
		return 
	end

	memberData = Data.members
	if Data.hierarchy then
		orgRoleHierarchy = Data.hierarchy
	end
	OrgName = Data.groupName
	max = Data.max
	MembersOnline = Data.totalOnline
	hasService = Data.hasService or false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ATUALIZAR SERVICE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("painel:serviceUpdated")
AddEventHandler("painel:serviceUpdated", function(orgName)
	if not isPanelOpen or OrgName ~= orgName then return end
	MemberList()
	SendNUIMessage({
		action = "updateMembers",
		memberList = memberData,
		totalOnline = MembersOnline,
		hasService = hasService,
		roleHierarchy = orgRoleHierarchy
	})
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLOSE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("removeFocus",function(Data,Callback)
	isPanelOpen = false
	TransitionFromBlurred(1000)
	SetNuiFocus(false,false)
	
	SendNUIMessage({ action = "closeUi" })
	
	Callback({})
	vRP._Destroy()
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- UPDATE DATA
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("updateData",function(Data,Callback)
	local response = {
		orgName = OrgName,
		memberList = memberData,
		max = max,
		totalOnline = MembersOnline,
		hasService = hasService,
		roleHierarchy = orgRoleHierarchy
	}
	
	Callback(response)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVITE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("inviteMember",function(Data,Callback)
	local res = vSERVER.Invite(Data)
	if res then
		Citizen.Wait(500)
		MemberList()
	end

	Callback({})
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PROMOTE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("promoteMember",function(Data,Callback)
	local res = vSERVER.Hierarchy(Data,"Promote")
	if res then
		MemberList()
	end

	Callback({})
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DEMOTE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("demoteMember",function(Data,Callback)
	local res = vSERVER.Hierarchy(Data,"Demote")
	if res then
		Citizen.Wait(500)
		MemberList()
	end

	Callback({})
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DISMISS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("dismissMember",function(Data,Callback)
	local res = vSERVER.Dismiss(Data)
	if res then 
		Citizen.Wait(500)
		MemberList()
	end

	Callback({})
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CÚPULA: 
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("setCupulaAdminLevel", function(data, cb)
	local payload = type(data) == "string" and json.decode(data) or data or {}
	local targetPassport = payload.targetPassport or payload["targetPassport"]
	local newLevel = payload.newLevel or payload["newLevel"]
	if not targetPassport or not newLevel then
		cb({ success = false })
		return
	end
	local res = vSERVER.SetAdminLevel(targetPassport, newLevel)
	if res then
		local cupulaData = vSERVER.GetCupulaMembers()
		if cupulaData and cupulaData.members then
			SendNUIMessage({
				action = "updateCupulaMembers",
				cupulaMembers = cupulaData.members,
				adminHierarchy = cupulaData.adminHierarchy or {}
			})
		end
		cb({ success = true })
	else
		cb({ success = false })
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GET BALANCE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("getBalance", function(data, cb)
	Citizen.CreateThread(function()
		local balance = vSERVER.GetPlayerBalance()
		cb(balance or 0)
	end)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GET ORG BALANCE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("getOrgBalance", function(data, cb)
	Citizen.CreateThread(function()
		local balance = vSERVER.GetOrgBalance()
		cb(balance or 0)
	end)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- UPDATE EXTRACTS
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("updateExtracts", function(data, cb)
	Citizen.CreateThread(function()
		local extracts = vSERVER.GetExtracts()
		cb(extracts or {})
	end)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- DEPOSIT
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("deposit", function(data, cb)
	local payload = type(data) == "string" and json.decode(data) or data or {}
	local amount = tonumber(payload.amount or payload["amount"]) or 0
	if amount > 0 then
		vSERVER.Deposit(amount)
		Citizen.Wait(200)
		MemberList()
	end
	cb({ ok = true })
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- WITHDRAW
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("withdraw", function(data, cb)
	local payload = type(data) == "string" and json.decode(data) or data or {}
	local amount = tonumber(payload.amount or payload["amount"]) or 0
	if amount > 0 then
		vSERVER.Withdraw(amount)
		Citizen.Wait(200)
		MemberList()
	end
	cb({ ok = true })
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GET AVISOS 
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("getAvisos", function(data, cb)
	Citizen.CreateThread(function()
		local list = vSERVER.GetAvisos()
		cb(list or {})
	end)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CREATE AVISO 
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("createAviso", function(data, cb)
	Citizen.CreateThread(function()
		local payload = type(data) == "string" and json.decode(data) or data or {}
		local title = tostring(payload.title or payload["title"] or "")
		local text = tostring(payload.text or payload["text"] or "")
		local ok = vSERVER.CreateAviso(title, text)
		cb({ ok = ok == true })
	end)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- UNIFORMES
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("getUniforms", function(data, cb)
	Citizen.CreateThread(function()
		local list = vSERVER.GetUniforms()
		cb(list or {})
	end)
end)

RegisterNUICallback("createUniform", function(data, cb)
	Citizen.CreateThread(function()
		local payload = type(data) == "string" and json.decode(data) or data or {}
		local name = tostring(payload.name or payload["name"] or "")
		local pieces = payload.pieces or payload["pieces"] or {}
		local ok = vSERVER.CreateUniform(name, pieces)
		cb({ ok = ok == true })
	end)
end)

RegisterNUICallback("equipUniform", function(data, cb)
	Citizen.CreateThread(function()
		local payload = type(data) == "string" and json.decode(data) or data or {}
		local id = payload.id or payload["id"]
		local ok = id and vSERVER.EquipUniform(id)
		cb({ ok = ok == true })
	end)
end)

RegisterNUICallback("equipUniformPiece", function(data, cb)
	Citizen.CreateThread(function()
		local payload = type(data) == "string" and json.decode(data) or data or {}
		local uniformId = payload.uniformId or payload["uniformId"]
		local pieceId = payload.pieceId or payload["pieceId"]
		local ok = uniformId and pieceId and vSERVER.EquipUniformPiece(uniformId, pieceId)
		cb({ ok = ok == true })
	end)
end)

RegisterNUICallback("removeUniform", function(data, cb)
	Citizen.CreateThread(function()
		local payload = type(data) == "string" and json.decode(data) or data or {}
		local id = payload.id or payload["id"]
		local ok = id and vSERVER.RemoveUniform(id)
		cb({ ok = ok == true })
	end)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PERMISSÕES 
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNUICallback("getPermissoes", function(data, cb)
	Citizen.CreateThread(function()
		local result = vSERVER.GetPermissoes()
		if not result then result = { bau = {}, craft = {}, rota = {} } end
		cb(result)
	end)
end)

RegisterNUICallback("getPermissaoRoles", function(data, cb)
	Citizen.CreateThread(function()
		local roles = vSERVER.GetPermissaoRoles()
		cb(roles or {})
	end)
end)

RegisterNUICallback("addPermissao", function(data, cb)
	Citizen.CreateThread(function()
		local payload = type(data) == "string" and json.decode(data) or data or {}
		local permission = payload.permission or payload["permission"]
		local typ = payload.type or payload["type"]
		local value = payload.value or payload["value"]
		local ok = permission and typ and value and vSERVER.AddPermissao(permission, typ, value)
		cb({ ok = ok == true })
	end)
end)

RegisterNUICallback("removePermissao", function(data, cb)
	Citizen.CreateThread(function()
		local payload = type(data) == "string" and json.decode(data) or data or {}
		local permission = payload.permission or payload["permission"]
		local typ = payload.type or payload["type"]
		local value = payload.value or payload["value"]
		local ok = permission and typ and value and vSERVER.RemovePermissao(permission, typ, value)
		cb({ ok = ok == true })
	end)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- Aliases
-----------------------------------------------------------------------------------------------------------------------------------------
local UNIFORM_TYPE_ALIASES = {
	["torso"] = "tops", ["blusa"] = "tops", ["jaqueta"] = "tops",
	["pants"] = "legs", ["calca"] = "legs", ["calça"] = "legs",
	["feet"] = "shoes", ["sapatos"] = "shoes", ["foot"] = "shoes",
	["mask"] = "masks", ["mascara"] = "masks",
	["hat"] = "hats", ["chapeu"] = "hats",
	["tshirt"] = "undershirts", ["camiseta"] = "undershirts",
	["vest"] = "bodyArmors", ["colete"] = "bodyArmors",
	["backpack"] = "bags", ["mochila"] = "bags",
	["accessory"] = "accessories", ["acessorio"] = "accessories",
	["glass"] = "glasses", ["oculos"] = "glasses",
	["ear"] = "ears", ["orelha"] = "ears",
	["watch"] = "watches", ["relogio"] = "watches",
	["bracelet"] = "bracelets", ["pulseira"] = "bracelets",
	["arms"] = "torsos"
}

local UNIFORM_TYPE_TO_EVENT = {
	["masks"] = "trocarmascara",
	["undershirts"] = "trocarblusa",
	["tops"] = "trocarjaqueta",
	["bodyArmors"] = "trocarcolete",
	["bags"] = "trocarmochila",
	["shoes"] = "trocarsapatos",
	["accessories"] = "trocaracessorios",
	["torsos"] = "trocarmaos",
	["legs"] = "trocarcalca",
	["hats"] = "trocarchapeu",
	["glasses"] = "trocaroculos"
}

local UNIFORM_TYPE_TO_COMPONENT = {
	["masks"] = { false, 1 },
	["torsos"] = { false, 3 },
	["legs"] = { false, 4 },
	["bags"] = { false, 5 },
	["shoes"] = { false, 6 },
	["accessories"] = { false, 7 },
	["undershirts"] = { false, 8 },
	["bodyArmors"] = { false, 9 },
	["decals"] = { false, 10 },
	["tops"] = { false, 11 },
	["hats"] = { true, 0 },
	["glasses"] = { true, 1 },
	["ears"] = { true, 2 },
	["watches"] = { true, 6 },
	["bracelets"] = { true, 7 }
}

local PED_MODEL_FEMALE = GetHashKey("mp_f_freemode_01")
local PED_MODEL_MALE = GetHashKey("mp_m_freemode_01")

local function IsPedModelFemale(ped)
	local model = GetEntityModel(ped)
	return model == PED_MODEL_FEMALE
end

local function ApplyPiece(piece)
	if not piece then return end
	local ptype = tostring(piece.type or piece["type"] or "")
	if ptype == "" then return end
	ptype = UNIFORM_TYPE_ALIASES[ptype] or ptype

	local ped = PlayerPedId()
	if GetEntityHealth(ped) <= 100 then return end

	local drawable = tonumber(piece.drawable or piece["drawable"]) or 0
	local texture = tonumber(piece.texture or piece["texture"]) or 0
	local drawableFemale = piece.drawable_female or piece["drawable_female"]
	local textureFemale = piece.texture_female or piece["texture_female"]
	if IsPedModelFemale(ped) and drawableFemale ~= nil and textureFemale ~= nil then
		local df = tonumber(drawableFemale) or 0
		local tf = tonumber(textureFemale) or 0
		if df == 0 and tf == 0 and (drawable ~= 0 or texture ~= 0) then
		else
			drawable = df
			texture = tf
		end
	end

	local comp = UNIFORM_TYPE_TO_COMPONENT[ptype]
	if comp then
		if comp[1] then
			SetPedPropIndex(ped, comp[2], drawable, texture, 2)
		else
			SetPedComponentVariation(ped, comp[2], drawable, texture, 2)
		end
	end

	local eventName = UNIFORM_TYPE_TO_EVENT[ptype]
	if eventName then
		TriggerEvent(eventName, drawable, texture)
	end
end

RegisterNetEvent("painel:ApplyUniform")
AddEventHandler("painel:ApplyUniform", function(pieces)
	if not pieces or #pieces == 0 then return end
	for i, piece in ipairs(pieces) do
		ApplyPiece(piece)
		if i < #pieces then Citizen.Wait(400) end
	end
end)

RegisterNetEvent("painel:ApplyUniformPiece")
AddEventHandler("painel:ApplyUniformPiece", function(piece)
	ApplyPiece(piece)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- PAINEL:UPDATE
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("painel:Update")
AddEventHandler("painel:Update",function(groupName)
	ExecuteCommand("painel "..groupName)
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- AUTO-REFRESH
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("painel:AutoRefresh")
AddEventHandler("painel:AutoRefresh", function(orgName)
	if isPanelOpen and OrgName == orgName then
		Citizen.Wait(500)
		MemberList()

		SendNUIMessage({
			action = "forceUpdate"
		})
	end
end)
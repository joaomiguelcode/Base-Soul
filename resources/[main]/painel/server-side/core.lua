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
vCLIENT = Tunnel.getInterface("painel")
-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
local Panel = {}
local Cooldown = {}
local Extracts = {}
local CacheOrgs = {}
local CacheLogin = {}
local ExtractsCache = {}
local CacheIdentity = {}
local CacheMemberList = {}
local CacheExpiration = {}
local ExtractsExpiration = {}
local CacheAvisos = {}
local CacheAvisosExpiration = {}
local CacheUniforms = {}
local CacheUniformsExpiration = {}
local CooldownEquip = {}
local COOLDOWN_EQUIP_SECONDS = 2
-----------------------------------------------------------------------------------------------------------------------------------------
-- ORGS COM PONTO DE SERVIÇO 
-----------------------------------------------------------------------------------------------------------------------------------------
local OrgsWithService = {
	["Uwucafe"]=true, ["Vanilla"]=true, ["Paradise"]=true, ["Minichefs"]=true,
	["Police"]=true, ["Paramedic01"]=true, ["Paramedic02"]=true, ["Mechanic01"]=true, ["Mechanic02"]=true,
	["Jornal"]=true, ["Juridico"]=true, ["Clubinho"]=true, ["Escolinha"]=true, ["Bombeiro"]=true,
	["Coffeeshop"]=true, ["Fotografo"]=true, ["Hookies"]=true,
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- WEBHOOKS
-----------------------------------------------------------------------------------------------------------------------------------------
local WEBHOOKS = {
    hire = "https://discord.com/api/webhooks/1446450590002450594/Zz2iQ7G8cdl_hlczlHjtp4sNhSlZmvmZj_XmFvTytphRRIyEbdtdN89ukO1e9leOHpv7",     
    fire = "https://discord.com/api/webhooks/1446450665126625290/Evoyknm8UXy2EnYzQp-iVevYPMmHu30owVQSUIAmb60dJUXvYoE6lk7RjDy_5ooVA8qk",  
    promote = "https://discord.com/api/webhooks/1446450739734908998/3epT_HxOk2Wo6joGosd7V3g9CDouCT-DeLAL7gbU3Gw4Hw5igvtJh3jlILv7eg6_gb31", 
    deposit = "https://discord.com/api/webhooks/1446450806936305705/5pWUD-1xxuhzJRTLodeymcw_uc992zkqBfmC-iY-N2qCZuDoLdhiHnpkN9Znr5lcDFKr", 
    withdraw = "https://discord.com/api/webhooks/1446450884824403988/dKwWXMJAySQfWf1gAPAovjkv8n2DPsGkZoH-sX3fU_Tc6aDKlvM5_N7DhR-YLnOLRM0_",
    cupula = "https://discord.com/api/webhooks/1478411717292593244/dM_fbWk92Zg4hwRW9-wN9DVwz3rjljzKf_CDM9di9MShU2HdqY1-pRU3NbKpMmamcUaf" 
}
function SendPanelLog(webhook, title, message)
	if not webhook or webhook == "" then return end

	local embed = {
		{
			["color"] = 255,
			["title"] = title,
			["description"] = message,
			["footer"] = {
				["text"] = "Painel de Organizações - Soul Roleplay"
			},
			["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%SZ")
		}
	}

	PerformHttpRequest(
		webhook,
		function(err, text, headers)
		end,
		"POST",
		json.encode({ embeds = embed }),
		{ ["Content-Type"] = "application/json" }
	)
end

-----------------------------------------------------------------------------------------------------------------------------------------
-- CONFIG
-----------------------------------------------------------------------------------------------------------------------------------------
local CONFIG = {
	CACHE_DURATION = 30,
	EXTRACTS_CACHE_DURATION = 60,
	MAX_MEMBERS_PER_REQUEST = 500,
	MAX_EXTRACTS_MEMORY = 50,
	MAX_EXTRACTS_DISPLAY = 30,
	COOLDOWN_TIME = 3,
	DEFAULT_MAX_MEMBERS = 50,
	CACHE_ORGS_REFRESH_MS = 120000,
	AVISOS_WINDOW_HOURS = 24,
	CACHE_AVISOS_DURATION = 60,
	MAX_AVISOS_DISPLAY = 50,
	CACHE_UNIFORMS_DURATION = 60
}
-----------------------------------------------------------------------------------------------------------------------------------------
local JURIDICO_PANEL_MANAGE_LEVEL = 5
-----------------------------------------------------------------------------------------------------------------------------------------
-- BLINDADO GROUPS
-----------------------------------------------------------------------------------------------------------------------------------------
local BLINDADO_GROUPS = {
	"BlindadoMaju", "BlindadoCupula",
	"BlindadoHpi01", "BlindadoHpi02", "BlindadoHpi03", "BlindadoHpi04", "BlindadoHpi05",
	"BlindadoArma01", "BlindadoArma02", "BlindadoArma03", "BlindadoArma04", "BlindadoArma05", "BlindadoArma06",
	"BlindadoDesmanche01", "BlindadoDesmanche02", "BlindadoDesmanche03", "BlindadoDesmanche04", "BlindadoDesmanche05", "BlindadoDesmanche06",
	"BlindadoDroga01", "BlindadoDroga02", "BlindadoDroga03", "BlindadoDroga04", "BlindadoDroga05", "BlindadoDroga06", "BlindadoDroga07", "BlindadoDroga08", "BlindadoDroga09", "BlindadoDroga10",
	"BlindadoLavagem01", "BlindadoLavagem02", "BlindadoLavagem03", "BlindadoLavagem04", "BlindadoLavagem05", "BlindadoLavagem06",
	"BlindadoContrabando01", "BlindadoContrabando02", "BlindadoContrabando03", "BlindadoContrabando04", "BlindadoContrabando05", "BlindadoContrabando06", "BlindadoContrabando07", "BlindadoContrabando08", "BlindadoContrabando09", "BlindadoContrabando10",
	"BlindadoMuni01", "BlindadoMuni02", "BlindadoMuni03", "BlindadoMuni04", "BlindadoMuni05", "BlindadoMuni06",
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- UNIT PANELS
-----------------------------------------------------------------------------------------------------------------------------------------
local UNIT_PANELS = {
	ROCAM = true,
	GRR = true,
	GRA = true,
	COE = true,
	GOT = true,
	DIP = true,
	UICR = true
}

local function HasAltocomandoUnitAccess(passport, orgName)
	return passport and orgName and UNIT_PANELS[orgName] and vRP.HasGroup(passport, "Altocomando")
end

local function CanAccessGRRPanel(passport)
	if not passport then return false end
	local hierarchy = vRP.GetHierarchy(passport, "GRR")
	return hierarchy <= 3
end

local function HasGRRPanelAccess(passport)
	return CanAccessGRRPanel(passport) or HasAltocomandoUnitAccess(passport, "GRR")
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CÚPULA: 
-----------------------------------------------------------------------------------------------------------------------------------------
local function CanAccessCupulaCategory(passport)
	if not passport then return false end
	if not vRP.HasGroup(passport, "Cupula") then return false end
	local hierarchy = vRP.GetHierarchy(passport, "Cupula")
	return hierarchy == 1 or hierarchy == 2
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CÚPULA: 
-----------------------------------------------------------------------------------------------------------------------------------------
local function GenerateCupulaMembersList()
	local CupulaData = vRP.DataGroups("Cupula")
	local AdminData = vRP.DataGroups("Admin")
	local AdminHierarchy = vRP.Hierarchy("Admin")
	if not CupulaData or not AdminData or not AdminHierarchy then
		return {}
	end
	local list = {}
	local count = 0
	for passportStr, _ in pairs(CupulaData) do
		if count >= CONFIG.MAX_MEMBERS_PER_REQUEST then break end
		local passport = parseInt(passportStr)
		if passport and passport > 0 and AdminData[tostring(passport)] then
			local adminLevel = parseInt(AdminData[tostring(passport)])
			if adminLevel and adminLevel >= 1 and adminLevel <= #AdminHierarchy then
				local Identity = CacheUserIdentity(passport)
				local name = (Identity and Identity["name"]) or ("Individuo Indigente")
				local phone = (Identity and Identity["phone"]) or "000-000"
				list[#list + 1] = {
					id = passport,
					name = name .. " #" .. passport,
					phone = phone,
					adminLevel = adminLevel,
					adminRole = AdminHierarchy[adminLevel] or "N/A"
				}
				count = count + 1
			end
		end
	end
	return list
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- IS BLINDADO GROUP
-----------------------------------------------------------------------------------------------------------------------------------------
function IsBlindadoGroup(groupName)
	if not groupName then return false end
	for _, group in ipairs(BLINDADO_GROUPS) do
		if groupName == group then
			return true
		end
	end
	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- IS IN BLINDADO BLOCKLIST
-----------------------------------------------------------------------------------------------------------------------------------------
function IsInBlindadoBlocklist(passport)
	if not passport then return false end
	local Consult = exports["oxmysql"]:query_async("SELECT * FROM blocklist_blindados WHERE Passport = ?", { passport })
	if Consult and Consult[1] and Consult[1]["Time"] then
		local blockTime = parseInt(Consult[1]["Time"])
		if blockTime > os.time() then
			return true
		end
	end
	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- COMMAND
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("painel",function(source,Message)
	local Passport = vRP.Passport(source)
	if Passport and Message[1] then
		if Message[1] == "coffee" then
			Message[1] = "Coffeeshop"
		end

		if Cooldown[Passport] then
			if os.time() < Cooldown[Passport] then
				TriggerClientEvent("Notify",source,"amarelo","Aguarde alguns segundos antes de executar essa função.")
				return
			end
		end

		local hasCupulaAccess = vRP.HasGroup(Passport, "Cupula")

		local specialGroups = { "GOT", "COE", "ROCAM", "GRA", "GRR", "DIP", "UICR", "APH" }
		local isSpecialGroup = false
		for _, group in ipairs(specialGroups) do
			if Message[1] == group then
				isSpecialGroup = true
				break
			end
		end

		local streamerPanels = {
			StreamerT1 = true,
			StreamerP1 = true,
			StreamerT2 = true,
			StreamerT3 = true,
			StreamerT4 = true,
			Tiktok01 = true,
			Tiktok02 = true
		}

		local canOpen = false
		local restrictedPanel = false
		if hasCupulaAccess then
			canOpen = true
		elseif Message[1] == "GRR" then
			canOpen = HasGRRPanelAccess(Passport)
		elseif HasAltocomandoUnitAccess(Passport, Message[1]) then
			canOpen = true
		elseif vRP.HasGroup(Passport, "EquipeStreamer") and streamerPanels[Message[1]] then
			canOpen = true
		elseif (Message[1] == "Paramedic01" or Message[1] == "Paramedic02" or Message[1] == "Bombeiro") and vRP.HasGroup(Passport, 'RespHp') then
			canOpen = true
		elseif (Message[1] == "Mechanic01" or Message[1] == "Mechanic02") and vRP.HasGroup(Passport, 'RespMec') then
			canOpen = true
		elseif isSpecialGroup then
			canOpen = vRP.HasPermission(Passport, Message[1], 4)
		else
			canOpen = vRP.HasPermission(Passport, Message[1], 99)
			if canOpen then
				local hierarchy = vRP.GetHierarchy(Passport, Message[1])
				local restrictAfter = (Message[1] == "Juridico") and JURIDICO_PANEL_MANAGE_LEVEL or 3
				restrictedPanel = (hierarchy == nil or hierarchy > restrictAfter)
			end
		end

		if canOpen then
			Panel[Passport] = Message[1]

			if Panel[Passport] then
				local cacheKey = Panel[Passport]
				local now = os.time()
				local Data

				if CacheMemberList[cacheKey] and CacheExpiration[cacheKey] and CacheExpiration[cacheKey] > now then
					Data = CacheMemberList[cacheKey]
				else
					Data = GenerateMemberData(Panel[Passport], source)
					if Data then
						CacheMemberList[cacheKey] = Data
						CacheExpiration[cacheKey] = now + CONFIG.CACHE_DURATION
					end
				end

				if Data then
					Cooldown[Passport] = now + CONFIG.COOLDOWN_TIME
					local payload = BuildPanelOpenPayload(Data, source, restrictedPanel)
					vCLIENT._Open(source, payload)
				end
			end
		elseif Message[1] == "GRR" and isSpecialGroup then
			TriggerClientEvent("Notify", source, "negado", "Apenas os níveis 1 a 3 do GRR ou o Altocomando podem acessar o painel.", 5000)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- BUILD PANEL OPEN PAYLOAD 
-----------------------------------------------------------------------------------------------------------------------------------------
function BuildPanelOpenPayload(Data, source, restrictedPanel)
	restrictedPanel = (restrictedPanel == true)
	local Passport = vRP.Passport(source)
	local FullName = (Passport and vRP.FullName(source)) or ""
	local payload = {
		groupName = Data.groupName,
		members = Data.members,
		max = Data.max,
		totalOnline = Data.totalOnline,
		hasService = Data.hasService or false,
		playerName = FullName or "",
		playerId = Passport or 0,
		restrictedPanel = restrictedPanel
	}
	local roleHierarchy = Data.hierarchy
	if type(roleHierarchy) ~= "table" then
		roleHierarchy = vRP.Hierarchy(Data.groupName) or {}
	end
	payload.roleHierarchy = roleHierarchy

	if Data.groupName == "Cupula" then
		if CanAccessCupulaCategory(Passport) then
			payload.showCupulaCategory = true
			payload.cupulaMembers = GenerateCupulaMembersList()
			payload.adminHierarchy = vRP.Hierarchy("Admin") or {}
		else
			payload.showCupulaCategory = false
			payload.cupulaMembers = {}
			payload.adminHierarchy = {}
		end
	end
	return payload
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GENERATEDATA
-----------------------------------------------------------------------------------------------------------------------------------------
function GenerateMemberData(orgName, source)
	local Online = 0
	local Members = {}
	local Sources = vRP.Players()
	local Entitys = vRP.DataGroups(orgName)
	local Hierarchy = vRP.Hierarchy(orgName)
	
	if not Entitys or not Hierarchy then
		return nil
	end
	
	local memberCount = 0
	for Number,v in pairs(Entitys) do
		memberCount = memberCount + 1
		if memberCount > CONFIG.MAX_MEMBERS_PER_REQUEST then
			print("^3[PAINEL] AVISO: Organização "..orgName.." tem mais de "..CONFIG.MAX_MEMBERS_PER_REQUEST.." membros!^0")
			break
		end
		
		local Number = parseInt(Number)
		local Identity = CacheUserIdentity(Number)
		local isOnline = vRP.HasService(Number, orgName)

		if Identity and Hierarchy then
			local row = { 
				["name"] = Identity["name"].." #"..Number, 
				["phone"] = Identity["phone"], 
				["status"] = isOnline, 
				["login"] = CacheLogin[Sources[Number]] or formatTime(vRP.Identity(Number) and vRP.Identity(Number)["lastlogin"] or nil), 
				["id"] = Number, 
				["role"] = Hierarchy[v] or "N/A" 
			}
			if OrgsWithService[orgName] then
				row["inService"] = vRP.HasService(Number, orgName)
			end
			Members[#Members + 1] = row
			
			if isOnline then
				Online = Online + 1
			end
		end
	end

	local MaxMembers = GetOrgMaxMembers(orgName)
	local hasService = OrgsWithService[orgName] or false

	return {
		groupName = orgName,
		members = Members,
		max = MaxMembers,
		totalOnline = Online,
		hasService = hasService,
		hierarchy = Hierarchy
	}
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CACHE
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
	while true do
		Citizen.Wait(60000)
		
		local now = os.time()

		for key, expiration in pairs(CacheExpiration) do
			if expiration < now then
				CacheMemberList[key] = nil
				CacheExpiration[key] = nil
			end
		end

		for key, expiration in pairs(ExtractsExpiration) do
			if expiration < now then
				ExtractsExpiration[key] = nil
			end
		end

		for key, expiration in pairs(CacheAvisosExpiration) do
			if expiration < now then
				CacheAvisos[key] = nil
				CacheAvisosExpiration[key] = nil
			end
		end

		for key, expiration in pairs(CacheUniformsExpiration) do
			if expiration < now then
				CacheUniforms[key] = nil
				CacheUniformsExpiration[key] = nil
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- AUTO REFRESH MEMBERS
-----------------------------------------------------------------------------------------------------------------------------------------
function NotifyOrgMembers(orgName)
	local Sources = vRP.Players()
	local Entitys = vRP.DataGroups(orgName)
	
	if not Entitys then return end
	
	for Number,_ in pairs(Entitys) do
		local source = Sources[parseInt(Number)]
		if source and Panel[parseInt(Number)] == orgName then
			TriggerClientEvent("painel:AutoRefresh", source, orgName)
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DIMISS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Dismiss(Number)
    local source = source
    local Number = parseInt(Number)
    local Passport = vRP.Passport(source)

    if Passport and Panel[Passport] and Passport ~= Number then
        local permission = Panel[Passport]
        local permKey = "Permissions:" .. permission
        local orgData = vRP.GetSrvData(permKey)

        local executorLevel = tonumber(orgData[tostring(Passport)]) or 999
        local targetLevel   = tonumber(orgData[tostring(Number)])   or 999

        local specialGroups = { "GOT", "COE", "ROCAM", "GRA", "GRR", "DIP", "UICR", "APH" }
        local isSpecialGroup = false
        for _, group in ipairs(specialGroups) do
            if permission == group then
                isSpecialGroup = true
                break
            end
        end

        local canDismiss = false

		if permission == "GRR" then
			canDismiss = (CanAccessGRRPanel(Passport) or HasAltocomandoUnitAccess(Passport, permission)) and (HasAltocomandoUnitAccess(Passport, permission) or executorLevel < targetLevel)
		elseif permission == "Juridico" then
			canDismiss = vRP.HasPermission(Passport, permission, JURIDICO_PANEL_MANAGE_LEVEL) and executorLevel < targetLevel
		elseif HasAltocomandoUnitAccess(Passport, permission) then
			canDismiss = true
		else
			if permission == "Paramedic01" or permission == "Paramedic02" or permission == "Bombeiro" then
				if executorLevel <= 3 or vRP.HasGroup(Passport, 'RespHp') then
					canDismiss = true
				else
					canDismiss = false
				end
			end

			if permission == "Mechanic01" or permission == "Mechanic02" then
				if executorLevel <= 3 or vRP.HasGroup(Passport, 'RespMec') then
					canDismiss = true
				else
					canDismiss = false
				end
			end

			if permission == "APH" then
				if executorLevel == 1 then
					canDismiss = true
				end
			elseif isSpecialGroup and executorLevel == 4 and executorLevel < targetLevel then
				canDismiss = true
			elseif permission == "Police" and vRP.HasPermission(Passport, "Police", 10) then
				canDismiss = true
			else
				if executorLevel < targetLevel then
					canDismiss = true
				end
			end
		end

        if canDismiss then
            vRP._RemovePermission(Number, permission)

            if IsBlindadoGroup(permission) then
                exports["oxmysql"]:query_async("REPLACE INTO blocklist_blindados(passport,time) VALUES(?,?)", { Number, os.time() + (72 * 60 * 60) })
            elseif vRP.GroupType(permission) == "Principal" then
                exports["oxmysql"]:query_async("INSERT INTO blocklist(passport,time) VALUES(?,?)", { Number, os.time() + (3 * 24 * 60 * 60) })
            end

            CacheMemberList[permission] = nil
            CacheExpiration[permission] = nil

            NotifyOrgMembers(permission)

            TriggerClientEvent("Notify", source, "verde", "Passaporte removido.", 5000)
			SendPanelLog(
				WEBHOOKS.fire,
				"Membro Demitido",
				"**Org:** "..permission..
				"\n**Demetido:** "..Number..
				"\n**Executor:** "..Passport..
				"\n**Data:** "..os.date("%d/%m/%Y %H:%M:%S")
			)
        else
            if permission == "GRR" then
                TriggerClientEvent("Notify", source, "negado", "Apenas os níveis 1 a 3 do GRR ou o Altocomando podem demitir membros.", 5000)
            elseif permission == "Juridico" then
                TriggerClientEvent("Notify", source, "negado", "Apenas cargos até o nível 5 da hierarquia podem demitir membros.", 5000)
            elseif permission == "APH" then
                TriggerClientEvent("Notify", source, "negado", "Apenas o Altocomando pode demitir membros no APH.", 5000)
            elseif executorLevel >= targetLevel then
                TriggerClientEvent("Notify", source, "negado", "Você não pode demitir um membro de cargo igual ou superior ao seu.", 5000)
            else
                TriggerClientEvent("Notify", source, "negado", "Você precisa ter cargo superior ao membro para demitir.", 5000)
            end
        end
    end

    return true
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- INVITE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Invite(Number)
	local source = source
	local Number = parseInt(Number)
	local Passport = vRP.Passport(source)

	if Passport and Panel[Passport] and Passport ~= Number then
        local canInvite = false
		local orgName = Panel[Passport]
		local permKey = "Permissions:" .. orgName
		local orgData = vRP.GetSrvData(permKey)
		local executorLevel = tonumber(orgData[tostring(Passport)]) or 999
		
		local specialGroups = { "GOT", "COE", "ROCAM", "GRA", "GRR", "DIP", "UICR", "APH" }
		local isSpecialGroup = false
		for _, group in ipairs(specialGroups) do
			if orgName == group then
				isSpecialGroup = true
				break
			end
		end

		if orgName == "GRR" then
			canInvite = CanAccessGRRPanel(Passport) or HasAltocomandoUnitAccess(Passport, orgName)
		elseif HasAltocomandoUnitAccess(Passport, orgName) then
			canInvite = true
		elseif orgName == "Obstetra" then
            if executorLevel == 1 then
                canInvite = true
            else
                canInvite = false
            end
        elseif orgName == "Cirurgia" then
            if executorLevel == 1 then
                canInvite = true
            else
                canInvite = false
            end
		
		elseif orgName == "Mechanic01" or orgName == "Mechanic02" then
			if executorLevel <= 3 then
				canInvite = true
			else
				canInvite = false
			end
		elseif orgName == "Paramedic01" or orgName == "Paramedic02" or orgName == "Bombeiro" then
			if executorLevel <= 3 or vRP.HasGroup(Passport, 'RespHp') then
				canInvite = true
			else
				canInvite = false
			end
		elseif IsBlindadoGroup(orgName) then
			if executorLevel == 1 then
				canInvite = true
			end
		else
			canInvite = false
			if orgName == "APH" then
				if executorLevel == 1 then
					canInvite = true
				end
			elseif isSpecialGroup and executorLevel <= 4 then
				canInvite = true
			elseif orgName == 'Bombeiro' and vRP.HasPermission(Passport, orgName, 3) then
				canInvite = true
			elseif orgName == "Juridico" and vRP.HasPermission(Passport, orgName, JURIDICO_PANEL_MANAGE_LEVEL) then
				canInvite = true
			elseif orgName ~= "Juridico" and (vRP.HasPermission(Passport, orgName, 3) or vRP.HasPermission(Passport, "Police", 5)) then
				canInvite = true
			end
		end
		
		if canInvite then
			local OtherSource = vRP.Source(Number)

			if not OtherSource then
				TriggerClientEvent("Notify",source,"vermelho","O passaporte informado não está na cidade.")
				return
			end

			local GroupType = vRP.GroupType(Panel[Passport])

			if GroupType ~= "Tertiary" and vRP.CheckType(Number,GroupType) then
				TriggerClientEvent("Notify",source,"vermelho","Parece que o passaporte informado já está em uma organização.")
				return
			end

			local maxMembers = GetOrgMaxMembers(Panel[Passport])
			if not maxMembers or maxMembers <= 0 then
				TriggerClientEvent("Notify",source,"vermelho","Não foi possível identificar o limite de membros da organização, tente contactar um desenvolvedor.")
				return
			end

			local Members = 0
			local DataGroup = vRP.DataGroups(Panel[Passport])
			for k, v in pairs(DataGroup) do
				Members = Members + 1
			end

			if Members >= maxMembers then
				TriggerClientEvent("Notify",source,"vermelho","Parece que sua organização chegou ao limite de membros.")
				return
			end
			
			if IsBlindadoGroup(orgName) then
				if IsInBlindadoBlocklist(Number) then
					TriggerClientEvent("Notify",source,"vermelho","Este passaporte está em blocklist de painéis blindados.")
					return
				end
			else
				local Consult = exports["oxmysql"]:query_async("SELECT * FROM blocklist WHERE passport = ?", { Number })
				if Consult[1] and parseInt(Consult[1]["Time"]) > os.time() then
					TriggerClientEvent("Notify",source,"vermelho","Este passaporte está em blocklist.")
					return
				end
			end

			if vRP.Request(OtherSource,"Você deseja fazer parte da organização: "..Panel[Passport]) then
				if not IsBlindadoGroup(orgName) then
					exports["oxmysql"]:query_async("DELETE FROM blocklist WHERE Passport = ?", { Number })
				end
				
				vRP._SetPermission(Number,Panel[Passport])

				CacheMemberList[Panel[Passport]] = nil
				CacheExpiration[Panel[Passport]] = nil

				NotifyOrgMembers(Panel[Passport])
				
				TriggerClientEvent("Notify",source,"sucesso","Passaporte adicionado.")
				SendPanelLog(
					WEBHOOKS.hire,
					"Novo Contratado",
					"**Org:** "..Panel[Passport]..
					"\n**Contratado:** "..Number..
					"\n**Contratado por:** "..Passport..
					"\n**Data:** "..os.date("%d/%m/%Y %H:%M:%S")
				)
				TriggerClientEvent("Notify",OtherSource,"amarelo","Agora você faz parte da organização: <b>"..Panel[Passport].."</b>")
			end
		else
			if orgName == "GRR" then
				TriggerClientEvent("Notify",source,"negado","Apenas os níveis 1 a 3 do GRR ou o Altocomando podem contratar membros.",5000)
			elseif orgName == "APH" then
				TriggerClientEvent("Notify",source,"negado","Apenas o Altocomando pode contratar membros no APH.",5000)
			elseif orgName == "Juridico" then
				TriggerClientEvent("Notify",source,"negado","Apenas cargos até o nível 5 da hierarquia podem contratar membros.",5000)
			else
				TriggerClientEvent("Notify",source,"negado","Você não tem permissão para contratar membros.",5000)
			end
		end
	end
	return true
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- HIERARCHY
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Hierarchy(OtherPassport, Mode)
	local source = source
	local Passport = vRP.Passport(source)
	
	if not Passport then
		return false
	end
	
	local orgName = Panel[Passport]
	if not orgName then
		TriggerClientEvent("Notify", source, "negado", "Organização não encontrada.", 5000)
		return false
	end
	
	OtherPassport = parseInt(OtherPassport)
	if not OtherPassport or OtherPassport <= 0 then
		TriggerClientEvent("Notify", source, "negado", "Passaporte inválido.", 5000)
		return false
	end
	
	local targetHierarchy = vRP.GetHierarchy(OtherPassport, orgName)
	if not targetHierarchy then
		TriggerClientEvent("Notify", source, "negado", "Hierarquia do membro não encontrada.", 5000)
		return false
	end
	
	local specialGroups = { "GOT", "COE", "ROCAM", "GRA", "GRR", "DIP", "UICR", "APH" }
	local isSpecialGroup = false
	for _, group in ipairs(specialGroups) do
		if orgName == group then
			isSpecialGroup = true
			break
		end
	end
	
	local mechanicGroups = {'Mechanic01', 'Mechanic02'}
	local isMechanicGroup = false
	for _, group in ipairs(mechanicGroups) do
		if orgName == group then
			isMechanicGroup = true
			break
		end
	end
	
	local hpGroups = {'Paramedic01', 'Paramedic02', 'Bombeiro'}
	local isHpGroup = false
	for _, group in ipairs(hpGroups) do
		if orgName == group then
			isHpGroup = true
			break
		end
	end
	
	local canChangeHierarchy = false
	local isAltocomandoUnitAccess = HasAltocomandoUnitAccess(Passport, orgName)
	local executorHierarchy = vRP.GetHierarchy(Passport, orgName)

	if not isAltocomandoUnitAccess and not executorHierarchy then
		TriggerClientEvent("Notify", source, "negado", "Hierarquia não encontrada.", 5000)
		return false
	end
	
	if orgName == "GRR" then
		canChangeHierarchy = (CanAccessGRRPanel(Passport) and targetHierarchy > executorHierarchy) or isAltocomandoUnitAccess
	elseif isAltocomandoUnitAccess then
		canChangeHierarchy = true
	elseif orgName == "APH" then
		if executorHierarchy == 1 then
			canChangeHierarchy = true
		end
	elseif isSpecialGroup and executorHierarchy <= 4 then
		if targetHierarchy > executorHierarchy then
			canChangeHierarchy = true
		end
	elseif orgName == "Juridico" and vRP.HasPermission(Passport, orgName, JURIDICO_PANEL_MANAGE_LEVEL) then
		if executorHierarchy < targetHierarchy then
			canChangeHierarchy = true
		end
	elseif isMechanicGroup and executorHierarchy <= 3 then
		if targetHierarchy > executorHierarchy then
			canChangeHierarchy = true
		end
	elseif hpGroups and (vRP.HasPermission(Passport, orgName, 2) or vRP.HasGroup(Passport, 'RespHp')) then
		canChangeHierarchy = true
	elseif orgName == "Police" and vRP.HasPermission(Passport, "Police", 4) then
		canChangeHierarchy = true
	elseif orgName ~= "Juridico" and vRP.HasPermission(Passport, orgName, 2) then
		if executorHierarchy < targetHierarchy then
			canChangeHierarchy = true
		end
	end
	
	if not canChangeHierarchy then
		if orgName == "GRR" then
			TriggerClientEvent("Notify", source, "negado", "Apenas os níveis 1 a 3 do GRR ou o Altocomando podem alterar hierarquia.", 5000)
		elseif orgName == "APH" then
			TriggerClientEvent("Notify", source, "negado", "Apenas o Altocomando pode alterar hierarquia no APH.", 5000)
		elseif orgName == "Juridico" then
			TriggerClientEvent("Notify", source, "negado", "Apenas cargos até o nível 5 da hierarquia podem alterar cargos.", 5000)
		else
			TriggerClientEvent("Notify", source, "negado", "Você precisa ter cargo superior ao membro para alterar hierarquia.", 5000)
		end
		return false
	end
	
	if not isAltocomandoUnitAccess then
		if not vRP.HasPermission(Passport, "Police", 4) or orgName ~= "Police" then
			if not (isSpecialGroup and executorHierarchy == 4) and orgName ~= "APH" then
				if Mode == "Promote" then
					local newLevel = targetHierarchy - 1
					if newLevel <= executorHierarchy then
						TriggerClientEvent("Notify", source, "negado", "Você não pode promover um membro para cargo igual ou superior ao seu.", 5000)
						return false
					end
				end
				
				if targetHierarchy <= executorHierarchy then
					TriggerClientEvent("Notify", source, "negado", "Você não pode alterar a hierarquia de um cargo igual ou superior ao seu.", 5000)
					return false
				end
			end
		end
	end
	
	vRP._SetPermission(OtherPassport, orgName, nil, Mode)
	
	CacheMemberList[orgName] = nil
	CacheExpiration[orgName] = nil
	
	NotifyOrgMembers(orgName)
	
	TriggerClientEvent("Notify", source, "verde", "Hierarquia atualizada com sucesso.", 5000)
	SendPanelLog(
		WEBHOOKS.promote,
		"Alteração de Hierarquia",
		"**Org:** "..orgName..
		"\n**Membro:** "..OtherPassport..
		"\n**Ação:** "..(Mode or "N/A")..
		"\n**Executor:** "..Passport..
		"\n**Data:** "..os.date("%d/%m/%Y %H:%M:%S")
	)

	
	return true
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- MEMBERLIST
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.MemberList(orgName)
	local source = source
	local Passport = vRP.Passport(source)

	if not Passport then 
		return 
	end

	if orgName == "GRR" and not CanAccessGRRPanel(Passport) and not HasAltocomandoUnitAccess(Passport, orgName) and not vRP.HasGroup(Passport, "Cupula") then
		return
	end

	Panel[Passport] = orgName

	local now = os.time()
	if CacheMemberList[orgName] and CacheExpiration[orgName] and CacheExpiration[orgName] > now then
		return CacheMemberList[orgName]
	end

	local Data = GenerateMemberData(orgName, source)
	
	if Data then
		CacheMemberList[orgName] = Data
		CacheExpiration[orgName] = now + CONFIG.CACHE_DURATION
	end

	return Data
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CÚPULA: 
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.SetAdminLevel(targetPassport, newLevel)
	local source = source
	local Passport = vRP.Passport(source)
	if not Passport then
		TriggerClientEvent("Notify", source, "negado", "Sessão inválida.", 5000)
		return false
	end
	if Panel[Passport] ~= "Cupula" then
		TriggerClientEvent("Notify", source, "negado", "Ação disponível apenas no painel Cúpula.", 5000)
		return false
	end
	if not CanAccessCupulaCategory(Passport) then
		TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para gerenciar níveis Admin na Cúpula.", 5000)
		return false
	end
	targetPassport = parseInt(targetPassport)
	newLevel = parseInt(newLevel or 0)
	if not targetPassport or targetPassport <= 0 then
		TriggerClientEvent("Notify", source, "negado", "Passaporte inválido.", 5000)
		return false
	end
	if not newLevel or newLevel < 1 or newLevel > 5 then
		TriggerClientEvent("Notify", source, "negado", "Nível Admin deve ser entre 1 e 5.", 5000)
		return false
	end
	if not vRP.HasGroup(targetPassport, "Cupula") or not vRP.HasGroup(targetPassport, "Admin") then
		TriggerClientEvent("Notify", source, "negado", "O alvo deve ter Cúpula e Admin.", 5000)
		return false
	end
	local previousLevel = vRP.GetHierarchy(targetPassport, "Admin")
	vRP._SetPermission(targetPassport, "Admin", newLevel)
	SendPanelLog(
		WEBHOOKS.cupula,
		"Cúpula - Nível Admin alterado",
		"**Executor:** " .. Passport ..
		"\n**Alvo:** " .. targetPassport ..
		"\n**Nível anterior:** " .. tostring(previousLevel or "N/A") ..
		"\n**Novo nível:** " .. newLevel ..
		"\n**Data:** " .. os.date("%d/%m/%Y %H:%M:%S")
	)
	TriggerClientEvent("Notify", source, "verde", "Nível Admin atualizado com sucesso.", 5000)
	return true
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CÚPULA: retorna lista de membros Cupula+Admin para atualizar a UI
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.GetCupulaMembers()
	local source = source
	local Passport = vRP.Passport(source)
	if not Passport or Panel[Passport] ~= "Cupula" or not CanAccessCupulaCategory(Passport) then
		return { members = {}, adminHierarchy = {} }
	end
	return {
		members = GenerateCupulaMembersList(),
		adminHierarchy = vRP.Hierarchy("Admin") or {}
	}
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ATUALIZAR TABLET 
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("servicex:service:toggle", function(Passport, orgName, inService)
	if not orgName or orgName == "" then return end
	CacheMemberList[orgName] = nil
	CacheExpiration[orgName] = nil
	for _, src in ipairs(GetPlayers()) do
		local sid = tonumber(src) or src
		local p = vRP.Passport(sid)
		if p and Panel[p] == orgName then
			TriggerClientEvent("painel:serviceUpdated", sid, orgName)
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- RBLOCKLIST
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("rblocklist", function(source,Message) 
	local Passport = vRP.Passport(source)

	if Passport then
		if vRP.HasPermission(Passport,"Admin",3) then
			if Message[1] then
				local TargetPassport = parseInt(Message[1])
				local Consult = exports["oxmysql"]:query_async("SELECT * FROM soul.blocklist WHERE Passport = ?", { TargetPassport })

				if Consult and Consult[1] then
					if vRP.Request(source,"Você deseja remover a blocklist do passaporte: "..TargetPassport.."?") then
						exports["oxmysql"]:query_async("DELETE FROM soul.blocklist WHERE Passport = ?", { TargetPassport })
						TriggerClientEvent("Notify",source,"verde","Blocklist removida com sucesso do passaporte: "..TargetPassport,5000)
						
						exports["vrp"]:Embed("rblocklist",
							"**Admin:** " .. Passport ..
							"\n**Comando:** rblocklist" ..
							"\n**Passaporte removido:** " .. TargetPassport ..
							"\n**Horário:** " .. os.date("%d/%m/%Y %H:%M:%S"),
						0xa3c846)
					end
				else
					TriggerClientEvent("Notify",source,"vermelho","Não foi possivel encontrar este passaporte em blocklist",5000)
				end
			else
				TriggerClientEvent("Notify",source,"amarelo","Use: /rblocklist [ID]",5000)
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- GET PLAYER BALANCE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.GetPlayerBalance()
	local source = source
	local Passport = vRP.Passport(source)

	if not Passport then 
		return 0
	end

	local balance = vRP.GetBank(source) or 0
	return balance
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GET ORG BALANCE
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.GetOrgBalance()
    local source = source
    local Passport = vRP.Passport(source)
    local orgName = Panel[Passport]

    if not Passport or not orgName then 
        return 0
    end

    local OrgQuery = exports["oxmysql"]:query_async("SELECT bank FROM painel_orgs WHERE org = ?", { orgName })

    if OrgQuery and OrgQuery[1] then
        return OrgQuery[1]["bank"] or 0
    end
    
    return 0
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- GET EXTRACTS
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.GetExtracts()
    local source = source 
    local Passport = vRP.Passport(source)
    local Org = Panel[Passport]

    if not Passport or not Org then 
        return {}
    end

    local now = os.time()

    if ExtractsExpiration[Org] and ExtractsExpiration[Org] > now then
        return Extracts[Org] or {}
    end

    local oneMonthAgo = os.date("%Y-%m-%d %H:%M:%S", os.time() - (30 * 24 * 60 * 60))
    local dbExtracts = exports["oxmysql"]:query_async(
        "SELECT * FROM painel_extract WHERE org = ? AND STR_TO_DATE(date, '%d/%m/%Y %H:%i:%s') >= ? ORDER BY STR_TO_DATE(date, '%d/%m/%Y %H:%i:%s') DESC LIMIT ?", 
        { Org, oneMonthAgo, CONFIG.MAX_EXTRACTS_DISPLAY }
    )
    
    local allExtracts = {}

    if ExtractsCache[Org] and #ExtractsCache[Org] > 0 then
        for _, extract in ipairs(ExtractsCache[Org]) do
            table.insert(allExtracts, extract)
        end
    end

    if dbExtracts then
        for _, extract in ipairs(dbExtracts) do
            local isDuplicate = false
            
            if ExtractsCache[Org] then
                for _, memExtract in ipairs(ExtractsCache[Org]) do
                    if memExtract.date == extract.date and 
                       memExtract.passport == extract.passport and 
                       memExtract.amount == extract.amount then
                        isDuplicate = true
                        break
                    end
                end
            end
            
            if not isDuplicate then
                table.insert(allExtracts, {
                    org = extract.org,
                    name = extract.name,
                    passport = extract.passport,
                    action = extract.action,
                    amount = extract.amount,
                    date = extract.date
                })
            end
        end
    end

    table.sort(allExtracts, function(a, b)
        return a.date > b.date
    end)

    local limitedExtracts = {}
    for i = 1, math.min(CONFIG.MAX_EXTRACTS_DISPLAY, #allExtracts) do
        limitedExtracts[i] = allExtracts[i]
    end

    Extracts[Org] = limitedExtracts
    ExtractsExpiration[Org] = now + CONFIG.EXTRACTS_CACHE_DURATION

    return limitedExtracts
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CREATE EXTRACT
-----------------------------------------------------------------------------------------------------------------------------------------
function CreateExtract(Source, Amount, Action)
	local source = Source
	local Passport = vRP.Passport(source)

	if not Passport then 
		return 
	end

	local org = Panel[Passport]
	if not org then 
		return 
	end

	if not ExtractsCache[org] then
		ExtractsCache[org] = {}
	end

	local Identity = CacheUserIdentity(Passport)
	local extractData = { 
		org = org, 
		name = Identity["name"], 
		passport = Passport, 
		action = Action, 
		amount = Amount, 
		date = os.date("%d/%m/%Y %H:%M:%S") 
	}

	table.insert(ExtractsCache[org], 1, extractData)

	if #ExtractsCache[org] > CONFIG.MAX_EXTRACTS_MEMORY then
		table.remove(ExtractsCache[org])
	end

	ExtractsExpiration[org] = nil
	Extracts[org] = nil
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- DEPOSIT
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Deposit(amount)
	local source = source
	local Passport = vRP.Passport(source)

	if not Passport then
		return
	end

	local org = Panel[Passport]
	if not org then
		return
	end

	amount = parseInt(amount or 0)
	if amount <= 0 then
		TriggerClientEvent("Notify",source,"vermelho","Você deve depositar um valor maior que 0.")
		return
	end

	local hierarchy = vRP.GetHierarchy(Passport, org)
	local canDeposit = false
	if org == "GRR" then
		canDeposit = HasGRRPanelAccess(Passport)
	elseif org == "Juridico" then
		canDeposit = hierarchy and hierarchy <= JURIDICO_PANEL_MANAGE_LEVEL
	else
		canDeposit = hierarchy and hierarchy <= 3
	end

	if not canDeposit then
		if org == "GRR" then
			TriggerClientEvent("Notify",source,"vermelho","Apenas os níveis 1 a 3 do GRR ou o Altocomando podem depositar no banco.",5000)
		else
			TriggerClientEvent("Notify",source,"vermelho","Você não possui permissão para depositar dinheiro no banco.",5000)
		end
		return
	end

	local OrgQuery = exports["oxmysql"]:query_async("SELECT org FROM painel_orgs WHERE org = ?", { org })

	if OrgQuery[1] then
		if vRP.GetBank(source) >= amount then
			vRP._PaymentFull(Passport, amount)
			exports["oxmysql"]:query_async("UPDATE painel_orgs SET bank = bank + ? WHERE org = ?", { amount, org })
			CreateExtract(source, amount, "deposit")
			TriggerClientEvent("Notify",source,"verde","Depósito realizado com sucesso.",5000)
			SendPanelLog(
				WEBHOOKS.deposit,
				"Depósito na Organização",
				"**Org:** "..org..
				"\n**Valor:** $"..amount..
				"\n**Passaporte:** "..Passport..
				"\n**Data:** "..os.date("%d/%m/%Y %H:%M:%S")
			)
		else
			TriggerClientEvent("Notify",source,"vermelho","Dinheiro insuficiente.",5000)
		end
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- WITHDRAW
-----------------------------------------------------------------------------------------------------------------------------------------
function Soul.Withdraw(amount)
	local source = source
	local Passport = vRP.Passport(source)

	if not Passport then
		return
	end

	local org = Panel[Passport]
	if not org then
		return
	end

	amount = parseInt(amount or 0)
	if amount <= 0 then
        TriggerClientEvent("Notify",source,"vermelho","Você deve remover um valor maior que 0.")
        return
    end


    local hierarchy = vRP.GetHierarchy(Passport, org)
    local maxHierarchy = (org == "Lavagem02") and 3 or ((org == "Juridico") and JURIDICO_PANEL_MANAGE_LEVEL or 2)

    local canWithdraw = false
    if org == "GRR" then
        canWithdraw = HasGRRPanelAccess(Passport)
    elseif org == "Police" then
        canWithdraw = vRP.HasGroup(Passport, "Altocomando")
    else
        canWithdraw = hierarchy and hierarchy <= maxHierarchy
    end

    if not canWithdraw then
        if org == "GRR" then
            TriggerClientEvent("Notify",source,"vermelho","Apenas os níveis 1 a 3 do GRR ou o Altocomando podem sacar do banco.",5000)
        else
            TriggerClientEvent("Notify",source,"vermelho","Você não possui permissão para remover dinheiro do banco.",5000)
        end
        return
    end

    local OrgQuery = exports["oxmysql"]:query_async("SELECT bank FROM painel_orgs WHERE org = ?", { org })

    if OrgQuery[1] then
        if OrgQuery[1]["bank"] >= amount then
            
            vRP._GiveBank(Passport, amount, "Private")
            exports["oxmysql"]:query_async("UPDATE painel_orgs SET bank = bank - ? WHERE org = ?", { amount, org })
            CreateExtract(source, amount, "withdraw")

            TriggerClientEvent("Notify",source,"verde","Saque realizado com sucesso.",5000)

            SendPanelLog(
                WEBHOOKS.withdraw,
                "Saque da Organização",
                "**Org:** "..org..
                "\n**Valor:** $"..amount..
                "\n**Executor:** "..Passport..
                "\n**Data:** "..os.date("%d/%m/%Y %H:%M:%S")
            )

        else
            TriggerClientEvent("Notify",source,"vermelho","Dinheiro insuficiente.",5000)
        end
    end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- AVISOS 
-----------------------------------------------------------------------------------------------------------------------------------------
local function FormatAvisoRow(row)
	if not row then return nil end
	return {
		title = tostring(row["title"] or ""),
		text = tostring(row["text"] or ""),
		createdAt = tostring(row["createdAt"] or ""),
		author = tostring(row["author"] or row["author_name"] or "Anônimo")
	}
end

function Soul.GetAvisos()
	local source = source
	local Passport = vRP.Passport(source)
	local orgName = Panel[Passport]

	if not Passport or not orgName or orgName == "" then
		return {}
	end

	local now = os.time()
	if CacheAvisos[orgName] and CacheAvisosExpiration[orgName] and CacheAvisosExpiration[orgName] > now then
		return CacheAvisos[orgName]
	end

	local rows = exports["oxmysql"]:query_async(
		"SELECT title, text, author_name AS author, DATE_FORMAT(created_at, '%d/%m/%Y %H:%i') AS createdAt FROM painel_avisos WHERE org = ? AND created_at >= DATE_SUB(NOW(), INTERVAL ? HOUR) ORDER BY created_at DESC LIMIT ?",
		{ orgName, CONFIG.AVISOS_WINDOW_HOURS, CONFIG.MAX_AVISOS_DISPLAY }
	)

	local list = {}
	if rows and #rows > 0 then
		for _, row in ipairs(rows) do
			list[#list + 1] = FormatAvisoRow(row)
		end
	end

	CacheAvisos[orgName] = list
	CacheAvisosExpiration[orgName] = now + CONFIG.CACHE_AVISOS_DURATION
	return list
end

function Soul.CreateAviso(title, text)
	local source = source
	local Passport = vRP.Passport(source)
	local orgName = Panel[Passport]

	if not Passport or not orgName or orgName == "" then
		return false
	end

	text = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if text == "" then
		return false
	end

	title = tostring(title or ""):gsub("^%s+", ""):gsub("%s+$", "")

	local authorName = vRP.FullName(source) or "Anônimo"
	if authorName and #authorName > 128 then
		authorName = authorName:sub(1, 128)
	end

	exports["oxmysql"]:query_async("INSERT INTO painel_avisos (org, title, text, author_name, passport) VALUES (?, ?, ?, ?, ?)", {
		orgName,
		title,
		text,
		authorName,
		Passport
	})

	CacheAvisos[orgName] = nil
	CacheAvisosExpiration[orgName] = nil
	return true
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- UNIFORMES 
-----------------------------------------------------------------------------------------------------------------------------------------
local UNIFORM_TYPE_LABELS = {
	["tops"] = "Blusa", ["legs"] = "Calça", ["shoes"] = "Sapatos", ["masks"] = "Máscara",
	["hats"] = "Chapéu", ["undershirts"] = "Camiseta", ["bodyArmors"] = "Colete", ["bags"] = "Mochila",
	["accessories"] = "Acessório", ["decals"] = "Decalque", ["torsos"] = "Torso", ["glasses"] = "Óculos",
	["ears"] = "Orelha", ["watches"] = "Relógio", ["bracelets"] = "Pulseira",
	["torso"] = "Blusa", ["jaqueta"] = "Jaqueta", ["colete"] = "Colete"
}

local function InvalidateUniformsCache(orgName)
	if orgName then
		CacheUniforms[orgName] = nil
		CacheUniformsExpiration[orgName] = nil
	end
end

function Soul.GetUniforms()
	local source = source
	local Passport = vRP.Passport(source)
	local orgName = Panel[Passport]

	if not Passport or not orgName or orgName == "" then
		return {}
	end

	local now = os.time()
	if CacheUniforms[orgName] and CacheUniformsExpiration[orgName] and CacheUniformsExpiration[orgName] > now then
		return CacheUniforms[orgName]
	end

	local rows = exports["oxmysql"]:query_async("SELECT id, org, name FROM painel_uniforms WHERE org = ? ORDER BY id ASC", { orgName })
	local list = {}
	if rows and #rows > 0 then
		for _, row in ipairs(rows) do
			local piecesRows = exports["oxmysql"]:query_async("SELECT id, type, drawable, texture FROM painel_uniform_pieces WHERE uniform_id = ? ORDER BY id ASC", { row["id"] })
			local pieces = {}
			if piecesRows and #piecesRows > 0 then
				for _, pr in ipairs(piecesRows) do
					pieces[#pieces + 1] = {
						id = pr["id"],
						label = UNIFORM_TYPE_LABELS[pr["type"]] or pr["type"]
					}
				end
			end
			list[#list + 1] = {
				id = row["id"],
				name = tostring(row["name"] or ""),
				pieces = pieces
			}
		end
	end

	CacheUniforms[orgName] = list
	CacheUniformsExpiration[orgName] = now + CONFIG.CACHE_UNIFORMS_DURATION
	return list
end

function Soul.CreateUniform(name, pieces)
	local source = source
	local Passport = vRP.Passport(source)
	local orgName = Panel[Passport]

	if not Passport or not orgName or orgName == "" then
		return false
	end

	local hierarchy = vRP.GetHierarchy(Passport, orgName)
	local maxHierarchy = orgName == "Police" and 7 or (orgName == "Juridico" and JURIDICO_PANEL_MANAGE_LEVEL or 2)
	local canUniform = (orgName == "GRR" and HasAltocomandoUnitAccess(Passport, orgName)) or (hierarchy and hierarchy <= maxHierarchy)
	if not canUniform then
		TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para adicionar uniformes.", 5000)
		return false
	end

	name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if name == "" or #name > 80 then
		return false
	end

	if not pieces or type(pieces) ~= "table" or #pieces == 0 then
		return false
	end

	exports["oxmysql"]:query_async("INSERT INTO painel_uniforms (org, name) VALUES (?, ?)", { orgName, name })
	local res = exports["oxmysql"]:query_async("SELECT LAST_INSERT_ID() as id")
	local insertId = res and res[1] and parseInt(res[1]["id"])
	if not insertId or insertId == 0 then
		return false
	end

	local function uniformPieceInt(v)
		local n = tonumber(v)
		if not n then return 0 end
		return math.max(0, math.floor(n))
	end

	for _, p in ipairs(pieces) do
		local ptype = tostring(p.type or p["type"] or ""):gsub("^%s+", ""):gsub("%s+$", "")
		local drawable = uniformPieceInt(p.number or p.drawable or p["number"] or p["drawable"])
		local texture = uniformPieceInt(p.color or p.texture or p["color"] or p["texture"])
		local drawableFemale = uniformPieceInt(p.numberFemale or p["numberFemale"] or p.drawable_female or p["drawable_female"])
		local textureFemale = uniformPieceInt(p.colorFemale or p["colorFemale"] or p.texture_female or p["texture_female"])
		if drawableFemale == 0 and textureFemale == 0 and (drawable ~= 0 or texture ~= 0) then
			drawableFemale = drawable
			textureFemale = texture
		end
		if ptype ~= "" then
			exports["oxmysql"]:query_async("INSERT INTO painel_uniform_pieces (uniform_id, type, drawable, texture, drawable_female, texture_female) VALUES (?, ?, ?, ?, ?, ?)", { insertId, ptype, drawable, texture, drawableFemale, textureFemale })
		end
	end

	InvalidateUniformsCache(orgName)
	return true
end

function Soul.RemoveUniform(uniformId)
	local source = source
	local Passport = vRP.Passport(source)
	local orgName = Panel[Passport]

	if not Passport or not orgName or orgName == "" then
		return false
	end

	local hierarchy = vRP.GetHierarchy(Passport, orgName)
	local maxHierarchy = orgName == "Police" and 7 or (orgName == "Juridico" and JURIDICO_PANEL_MANAGE_LEVEL or 2)
	local canUniform = (orgName == "GRR" and HasAltocomandoUnitAccess(Passport, orgName)) or (hierarchy and hierarchy <= maxHierarchy)
	if not canUniform then
		TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para remover uniformes.", 5000)
		return false
	end

	uniformId = parseInt(uniformId)
	if not uniformId or uniformId <= 0 then
		return false
	end

	local row = exports["oxmysql"]:query_async("SELECT id, org FROM painel_uniforms WHERE id = ? AND org = ?", { uniformId, orgName })
	if not row or not row[1] then
		TriggerClientEvent("Notify", source, "negado", "Uniforme não encontrado.", 5000)
		return false
	end

	exports["oxmysql"]:query_async("DELETE FROM painel_uniform_pieces WHERE uniform_id = ?", { uniformId })
	exports["oxmysql"]:query_async("DELETE FROM painel_uniforms WHERE id = ? AND org = ?", { uniformId, orgName })
	InvalidateUniformsCache(orgName)
	TriggerClientEvent("Notify", source, "verde", "Uniforme removido com sucesso.", 4000)
	return true
end

function Soul.EquipUniform(uniformId)
	local source = source
	local Passport = vRP.Passport(source)
	local orgName = Panel[Passport]

	if not Passport or not orgName or not uniformId then
		return false
	end

	local now = os.time()
	if CooldownEquip[Passport] and now < CooldownEquip[Passport] then
		TriggerClientEvent("Notify", source, "amarelo", "Aguarde um pouco.", 3000)
		return false
	end

	uniformId = parseInt(uniformId)
	local row = exports["oxmysql"]:query_async("SELECT id, org FROM painel_uniforms WHERE id = ? AND org = ?", { uniformId, orgName })
	if not row or not row[1] then
		return false
	end

	local piecesRows = exports["oxmysql"]:query_async("SELECT id, type, drawable, texture, drawable_female, texture_female FROM painel_uniform_pieces WHERE uniform_id = ? ORDER BY id ASC", { uniformId })
	if not piecesRows or #piecesRows == 0 then
		return false
	end

	local payload = {}
	for _, pr in ipairs(piecesRows) do
		payload[#payload + 1] = {
			type = pr["type"],
			drawable = pr["drawable"],
			texture = pr["texture"],
			drawable_female = pr["drawable_female"],
			texture_female = pr["texture_female"]
		}
	end
	TriggerClientEvent("painel:ApplyUniform", source, payload)
	CooldownEquip[Passport] = now + COOLDOWN_EQUIP_SECONDS
	TriggerClientEvent("Notify", source, "verde", "Uniforme equipado com sucesso.", 4000)
	return true
end

function Soul.EquipUniformPiece(uniformId, pieceId)
	local source = source
	local Passport = vRP.Passport(source)
	local orgName = Panel[Passport]

	if not Passport or not orgName or not uniformId or not pieceId then
		return false
	end

	local now = os.time()
	if CooldownEquip[Passport] and now < CooldownEquip[Passport] then
		TriggerClientEvent("Notify", source, "amarelo", "Aguarde um pouco.", 3000)
		return false
	end

	uniformId = parseInt(uniformId)
	pieceId = parseInt(pieceId)
	local row = exports["oxmysql"]:query_async("SELECT p.id, p.type, p.drawable, p.texture, p.drawable_female, p.texture_female FROM painel_uniform_pieces p INNER JOIN painel_uniforms u ON p.uniform_id = u.id WHERE p.id = ? AND p.uniform_id = ? AND u.org = ?", { pieceId, uniformId, orgName })
	if not row or not row[1] then
		return false
	end

	local piece = {
		type = row[1]["type"],
		drawable = row[1]["drawable"],
		texture = row[1]["texture"],
		drawable_female = row[1]["drawable_female"],
		texture_female = row[1]["texture_female"]
	}
	TriggerClientEvent("painel:ApplyUniformPiece", source, piece)
	CooldownEquip[Passport] = now + COOLDOWN_EQUIP_SECONDS
	TriggerClientEvent("Notify", source, "verde", "Peça equipada com sucesso.", 4000)
	return true
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PERMISSÕES 
-----------------------------------------------------------------------------------------------------------------------------------------
local PERMISSION_TYPES = { bau = "menu_chest", craft = "menu_crafting", rota = "menu_routes" }
local function CanEditPermissoes(Passport, orgName)
	if not Passport or not orgName or orgName == "" or Panel[Passport] ~= orgName then
		return false
	end
	if orgName == "GRR" and HasAltocomandoUnitAccess(Passport, orgName) then
		return true
	end
	local permKey = "Permissions:" .. orgName
	local orgData = vRP.GetSrvData(permKey)
	local level = tonumber(orgData[tostring(Passport)]) or 999
	if orgName == "Juridico" then
		return level <= JURIDICO_PANEL_MANAGE_LEVEL
	end
	return level == 1 or level == 2
end

local function ParseIdPermission(raw)
	if not raw or raw == "" then return {} end
	local ok, arr = pcall(json.decode, raw)
	if ok and type(arr) == "table" then
		return arr
	end
	local t = {}
	for s in string.gmatch(raw, "[^,]+") do
		t[#t + 1] = tostring(s):gsub("^%s+", ""):gsub("%s+$", "")
	end
	return t
end

local function EncodeIdPermission(ids)
	if not ids or type(ids) ~= "table" or #ids == 0 then return "[]" end
	return json.encode(ids)
end

local function RefreshPermissoesCache(orgName, permissionType)
	if not orgName or orgName == "" then return end
	local resChest = "chest_new"
	local resCraft = "crafting_new"
	local resRoute = "routes_new"
	if permissionType == "bau" and GetResourceState(resChest) == "started" then
		pcall(function()
			exports[resChest]:RefreshCacheForOrg(orgName)
		end)
	elseif permissionType == "craft" and GetResourceState(resCraft) == "started" then
		pcall(function()
			exports[resCraft]:RefreshCacheForOrg(orgName)
		end)
	elseif permissionType == "rota" and GetResourceState(resRoute) == "started" then
		pcall(function()
			exports[resRoute]:RefreshCacheForOrg(orgName)
		end)
	end
end

function Soul.GetPermissoes()
	local source = source
	local Passport = vRP.Passport(source)
	local orgName = Panel[Passport]
	local out = { bau = {}, craft = {}, rota = {} }
	if not Passport or not orgName or orgName == "" then
		return out
	end
	for permType, tableName in pairs(PERMISSION_TYPES) do
		local rows = exports["oxmysql"]:query_async("SELECT level, id_permission FROM " .. tableName .. " WHERE perm = ? LIMIT 1", { orgName })
		if rows and rows[1] then
			local level = tonumber(rows[1]["level"]) or 1
			out[permType][#out[permType] + 1] = { type = "role", value = tostring(level) }
			local ids = ParseIdPermission(rows[1]["id_permission"])
			for _, id in ipairs(ids) do
				if id and id ~= "" then
					out[permType][#out[permType] + 1] = { type = "id", value = tostring(id) }
				end
			end
		end
	end
	return out
end

function Soul.GetPermissaoRoles()
	local source = source
	local Passport = vRP.Passport(source)
	local orgName = Panel[Passport]
	if not Passport or not orgName or orgName == "" then
		return {}
	end
	local hierarchy = vRP.Hierarchy(orgName)
	if type(hierarchy) == "table" then
		return hierarchy
	end
	return {}
end

function Soul.AddPermissao(permission, grantType, value)
	local source = source
	local Passport = vRP.Passport(source)
	local orgName = Panel[Passport]
	if not Passport or not orgName or orgName == "" then
		return false
	end
	if not PERMISSION_TYPES[permission] then
		return false
	end
	if grantType ~= "role" and grantType ~= "id" then
		return false
	end
	value = tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if value == "" then
		return false
	end
	if not CanEditPermissoes(Passport, orgName) then
		TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para editar permissões.", 5000)
		return false
	end
	local tableName = PERMISSION_TYPES[permission]
	if grantType == "role" then
		local level = tonumber(value)
		if not level or level < 1 then
			local hierarchy = vRP.Hierarchy(orgName)
			if type(hierarchy) == "table" then
				for i, name in ipairs(hierarchy) do
					if tostring(name) == value then
						level = i
						break
					end
				end
			end
		end
		if not level or level < 1 then level = 1 end
		exports["oxmysql"]:query_async("UPDATE " .. tableName .. " SET level = ? WHERE perm = ?", { level, orgName })
		RefreshPermissoesCache(orgName, permission)
		return true
	end
	local rows = exports["oxmysql"]:query_async("SELECT id_permission FROM " .. tableName .. " WHERE perm = ? LIMIT 1", { orgName })
	local ids = {}
	if rows and rows[1] and rows[1]["id_permission"] then
		ids = ParseIdPermission(rows[1]["id_permission"])
	end
	for _, v in ipairs(ids) do
		if tostring(v) == value then
			return true
		end
	end
	ids[#ids + 1] = value
	local newJson = EncodeIdPermission(ids)
	exports["oxmysql"]:query_async("UPDATE " .. tableName .. " SET id_permission = ? WHERE perm = ?", { newJson, orgName })
	RefreshPermissoesCache(orgName, permission)
	return true
end

function Soul.RemovePermissao(permission, grantType, value)
	local source = source
	local Passport = vRP.Passport(source)
	local orgName = Panel[Passport]
	if not Passport or not orgName or orgName == "" then
		return false
	end
	if not PERMISSION_TYPES[permission] then
		return false
	end
	if grantType ~= "role" and grantType ~= "id" then
		return false
	end
	value = tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if value == "" then
		return false
	end
	if not CanEditPermissoes(Passport, orgName) then
		TriggerClientEvent("Notify", source, "negado", "Você não tem permissão para editar permissões.", 5000)
		return false
	end
	local tableName = PERMISSION_TYPES[permission]
	if grantType == "role" then
		return true
	end
	local rows = exports["oxmysql"]:query_async("SELECT id_permission FROM " .. tableName .. " WHERE perm = ?", { orgName })
	if not rows or #rows == 0 then
		return true
	end
	local ids = ParseIdPermission(rows[1]["id_permission"])
	local newIds = {}
	for _, v in ipairs(ids) do
		if tostring(v) ~= value then
			newIds[#newIds + 1] = v
		end
	end
	local newJson = EncodeIdPermission(newIds)
	exports["oxmysql"]:query_async("UPDATE " .. tableName .. " SET id_permission = ? WHERE perm = ?", { newJson, orgName })
	RefreshPermissoesCache(orgName, permission)
	return true
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- MANAGER: VAGAS 
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterNetEvent("manager:getVagas")
AddEventHandler("manager:getVagas", function()
	local source = source
	local rows = exports["oxmysql"]:query_async("SELECT org, value FROM painel_orgs", {}) or {}
	local list = {}
	for _, row in ipairs(rows) do
		list[#list + 1] = {
			org = tostring(row.org or ""),
			value = tonumber(row.value) or 0
		}
	end
	TriggerClientEvent("manager:receiveVagas", source, list)
end)

RegisterNetEvent("manager:updateVaga")
AddEventHandler("manager:updateVaga", function(data)
	local source = source
	if not data or not data.org or tostring(data.org):gsub("%s", "") == "" then
		TriggerClientEvent("Notify", source, "vermelho", "Organização inválida.", 5000)
		return
	end
	local org = tostring(data.org):gsub("^%s*(.-)%s*$", "%1")
	local value = tonumber(data.value)
	if value == nil or value < 0 then
		TriggerClientEvent("Notify", source, "vermelho", "Valor de vagas inválido.", 5000)
		return
	end
	local result = exports["oxmysql"]:query_async("UPDATE painel_orgs SET value = ? WHERE org = ?", { value, org })
	local affected = type(result) == "table" and (result.affectedRows or result[1]) or result
	if affected and (tonumber(affected) or 0) > 0 then
		CacheOrgs[org] = value
		TriggerClientEvent("Notify", source, "verde", "Vagas atualizadas em tempo real.", 5000)
		TriggerClientEvent("manager:vagaUpdated", source, { org = org, value = value })
	else
		TriggerClientEvent("Notify", source, "vermelho", "Organização não encontrada ou nenhuma alteração.", 5000)
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CACHE IDENTITY
-----------------------------------------------------------------------------------------------------------------------------------------
function CacheUserIdentity(Passport)
	if not CacheIdentity[Passport] then
		local Identity = vRP.Identity(Passport)
		if Identity then
			CacheIdentity[Passport] = { name = Identity["name"] .. " " .. Identity["name2"], phone = Identity["phone"] }
		else
			CacheIdentity[Passport] = { name = "Individuo Indigente", phone = "000-000" }
		end
	end
	
	return CacheIdentity[Passport]
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- TOTAL DE MEMBROS 
-----------------------------------------------------------------------------------------------------------------------------------------
local function RefreshCacheOrgs()
	local Query = exports["oxmysql"]:query_async("SELECT org, value FROM painel_orgs")
	if Query and #Query > 0 then
		for _, Row in pairs(Query) do
			local org = Row["org"]
			local val = Row["value"]
			if org then
				CacheOrgs[org] = parseInt(val) or CONFIG.DEFAULT_MAX_MEMBERS
			end
		end
	end
end

function GetOrgMaxMembers(orgName)
	if not orgName or orgName == "" then return CONFIG.DEFAULT_MAX_MEMBERS end
	if CacheOrgs[orgName] ~= nil then
		return CacheOrgs[orgName]
	end
	local Row = exports["oxmysql"]:query_async("SELECT value FROM painel_orgs WHERE org = ?", { orgName })
	if Row and Row[1] and Row[1]["value"] ~= nil then
		local val = parseInt(Row[1]["value"]) or CONFIG.DEFAULT_MAX_MEMBERS
		CacheOrgs[orgName] = val
		return val
	end
	CacheOrgs[orgName] = CONFIG.DEFAULT_MAX_MEMBERS
	return CONFIG.DEFAULT_MAX_MEMBERS
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- CACHE ORGANIZATIONS (carrega ao iniciar e refresca periodicamente)
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
	RefreshCacheOrgs()
	while true do
		Citizen.Wait(CONFIG.CACHE_ORGS_REFRESH_MS)
		RefreshCacheOrgs()
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SAVE CACHE ON THREAD
-----------------------------------------------------------------------------------------------------------------------------------------
Citizen.CreateThread(function()
	while true do
		Citizen.Wait(1000 * 60 * 2)
		
		for org, extracts in pairs(ExtractsCache) do
			if extracts and #extracts > 0 then
				local batchSize = 10
				local processed = 0
				
				for i = #extracts, 1, -1 do
					if processed >= batchSize then
						break
					end
					
					local Extract = extracts[i]
					if Extract then
						exports["oxmysql"]:query("INSERT INTO painel_extract (org,name,passport,action,amount,date) VALUES (?,?,?,?,?,?)", { 
							Extract["org"], 
							Extract["name"], 
							Extract["passport"], 
							Extract["action"], 
							Extract["amount"], 
							Extract["date"] 
						})
						table.remove(extracts, i)
						processed = processed + 1
					end
				end
			end
		end
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SAVE CACHE WHEN STOP
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("onResourceStop",function(Resource)
    if (GetCurrentResourceName() ~= Resource) then
        return
    end

	for org, extracts in pairs(ExtractsCache) do
        if extracts and #extracts > 0 then
            for i = 1, #extracts do
                local Extract = extracts[i]
                if Extract then
                    exports["oxmysql"]:query("INSERT INTO painel_extract (org,name,passport,action,amount,date) VALUES (?,?,?,?,?,?)", { 
						Extract["org"], 
						Extract["name"], 
						Extract["passport"], 
						Extract["action"], 
						Extract["amount"], 
						Extract["date"] 
					})
                end
            end
        end
    end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- FORMAT TIME
-----------------------------------------------------------------------------------------------------------------------------------------
function formatTime(Time)
	local CheckTime = "00/00/0000 00:00:00"

	if Time then
		if Time > 0 then
			CheckTime = os.date("%d/%m/%Y %H:%M:%S", Time)
		end
	end

	return CheckTime
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- LAST LOGIN
-----------------------------------------------------------------------------------------------------------------------------------------
AddEventHandler("CharacterChosen", function(Passport,source)
	CacheLogin[source] = os.date("%d/%m/%Y %H:%M:%S")
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- SEND WEBHOOK
-----------------------------------------------------------------------------------------------------------------------------------------
function SendWebhookMessage(webhook,message)
	if webhook ~= nil and webhook ~= "" then
		PerformHttpRequest(webhook, function(err, text, headers) end, "POST", json.encode({content = message}), { ["Content-Type"] = "application/json" })
	end
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- PEAK TRACKING
-----------------------------------------------------------------------------------------------------------------------------------------
local function IsInPeakWindow(hour)
	return hour >= 19 or hour <= 3
end

local function RecordOrgPlayerCounts()
	local hour = tonumber(os.date("%H"))
	if not IsInPeakWindow(hour) then return end

	local Sources = vRP.Players()

	for orgName, _ in pairs(CacheOrgs) do
		local Entitys = vRP.DataGroups(orgName)
		if Entitys then
			local count = 0
			for passportStr, _ in pairs(Entitys) do
				local passport = parseInt(passportStr)
				if Sources[passport] then
					count = count + 1
				end
			end
			if count > 0 then
				exports["oxmysql"]:query("INSERT INTO painel_players_peak (org, players, recorded_at) VALUES (?, ?, NOW())", { orgName, count })
			end
		end
	end
end

Citizen.CreateThread(function()
	local minute = tonumber(os.date("%M"))
	local second = tonumber(os.date("%S"))
	local waitMin = (minute < 30 and 30 or 60) - minute
	local waitMs  = (waitMin * 60 - second) * 1000
	if waitMs <= 0 then waitMs = 1800000 end
	Citizen.Wait(waitMs)

	RecordOrgPlayerCounts()

	while true do
		Citizen.Wait(30 * 60 * 1000)
		RecordOrgPlayerCounts()
	end
end)
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLEAR ORG EXTRACTS 
-----------------------------------------------------------------------------------------------------------------------------------------
RegisterCommand("clearextracts", function(source, args)
	if source ~= 0 then
		local Passport = vRP.Passport(source)
		if not vRP.HasPermission(Passport, "Admin", 2) then
			TriggerClientEvent("Notify", source, "negado", "Sem permissão para usar este comando.", 5000)
			return
		end
	end

	local org = args[1]
	if not org or org == "" then
		if source == 0 then
			print("[PAINEL] Uso: /clearextracts <org>")
		else
			TriggerClientEvent("Notify", source, "negado", "Uso: /clearextracts <org>", 5000)
		end
		return
	end

	exports["oxmysql"]:query_async("DELETE FROM painel_extract WHERE org = ?", { org })

	ExtractsCache[org] = nil
	Extracts[org] = nil
	ExtractsExpiration[org] = nil

	local who = source == 0 and "Console" or ("Passport:" .. tostring(vRP.Passport(source)))
	print("[PAINEL] Extratos da org '" .. org .. "' limpos por " .. who)

	if source ~= 0 then
		TriggerClientEvent("Notify", source, "success", "Extratos de " .. org .. " limpos com sucesso.", 5000)
	end
end)
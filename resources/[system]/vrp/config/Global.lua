-----------------------------------------------------------------------------------------------------------------------------------------
-- VARIABLES
-----------------------------------------------------------------------------------------------------------------------------------------
UsableF7 = true                                                          -- mostrar id encima das cabeças
Webhook = false                                                          -- ativa as webhook
Whitelisted = true                                                       -- whitelist no servidor
SalarySeconds = 1800                                                     -- tempo do salário
PoliceCoinsInterval = 3600                                              -- intervalo (segundos) para receber Police Coins (1 hora)
PoliceCoinsByCount = { [1] = 2, [2] = 1 }                              -- [1]=menos de 20 policiais, [2]=20 ou mais
BannedText = "Banido Caso seja um erro suba suporte!"                    -- texto de banimento   
CleanDeathInventory = true                                               -- limpar inventário ao dar /gg
ClearInventoryPremium = true                                             -- limpar inventário de premiums ao dar /gg     
ServerName = "Soul"                                            		     -- nome do servidor  
ServerConnect = "jogar.soulrp.com.br"                                    -- ip de connect do servidor  
ReleaseText = "Efetue sua liberação enviando o seu número de whitelist." -- texto de liberação da whitelist
SpawnCoords = vec3(-1062.02,-2711.85,0.83)                               -- coordenada padrão de spawn ao criar um personagem
BackArenaPos = vec3(-1046.43,-474.55,36.78)                              -- coordenada padrão da arena
BackPrison = vec3(1845.97,2585.86,45.66)                                 -- coordenada padrão da prisão
BackpackWeightDefault = 30                                               -- peso padrão do inventário
WipeBackpackDeath = true                                                 -- limpar inventário ao morrer
NewItemIdentity = true                                                   -- dar o item identidade ao criar um personagem  
-----------------------------------------------------------------------------------------------------------------------------------------
-- BASE
-----------------------------------------------------------------------------------------------------------------------------------------
BaseMode = "steam" -- license ou steam
-----------------------------------------------------------------------------------------------------------------------------------------
-- IGNOREF7
-----------------------------------------------------------------------------------------------------------------------------------------
IgnoreF7 = {
	[1] = true
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- HUNGER / THIRST
-----------------------------------------------------------------------------------------------------------------------------------------
ConsumeHunger = 1            -- quantos % vai consumir da fome
ConsumeThirst = 1            -- quantos % vai consumir da sede
CooldownHungerThrist = 60000 -- tempo de desgaste
-----------------------------------------------------------------------------------------------------------------------------------------
-- MAINTENANCE
-----------------------------------------------------------------------------------------------------------------------------------------
Maintenance = false
MaintenanceText = "Servidor em manutenção"
MaintenanceLicenses = {
	["110000115924247"] = true
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- ARENA
-----------------------------------------------------------------------------------------------------------------------------------------
ArenaItens = {  -- itens que são dados ao entrar na arena
  ["WEAPON_COMBATPISTOL"] = 1,
  ["WEAPON_PISTOL_MK2"] = 1,
  ["WEAPON_SPECIALCARBINE_MK2"] = 1,
  ["WEAPON_PISTOL_AMMO"] = 1000,
  ["WEAPON_RIFLE_AMMO"] = 1000
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- CHARACTERITENS
-----------------------------------------------------------------------------------------------------------------------------------------
CharacterItens = {  -- itens que são dados ao criar um personagem 
	["soulboxini"] = 1
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- GROUPBLIPS
-----------------------------------------------------------------------------------------------------------------------------------------
GroupBlips = {  -- serviços com blips em tempo real
	["Police"] = true,
	["DIP"] = true,
	["Mechanic01"] = true,
	["Mechanic02"] = true,
	["Paramedic01"] = true,
	["Paramedic02"] = true,
	["Socorrista"] = true,
	["Bombeiro"] = true
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- CLIENTSTATE
-----------------------------------------------------------------------------------------------------------------------------------------
ClientState = {  -- playerstate das permissões
	["Admin"] = true,
	["Police"] = true,
	["Paramedic01"] = true,
	["Paramedic02"] = true,
	["Mechanic01"] = true,
	["Mechanic02"] = true,
	["Escolinha"] = true,
	["Socorrista"] = true,
	["Bombeiro"] = true,
	["DIP"] = true,
	["ROCAM"] = true,
	["COE"] = true,
	["GRR"] = true
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- STARTCLOTHES
-----------------------------------------------------------------------------------------------------------------------------------------
StartClothes = {  -- roupas padrões ao criar um personagem
	["mp_m_freemode_01"] = {
		["pants"] = { item = 0, texture = 0 },
		["arms"] = { item = 0, texture = 0 },
		["tshirt"] = { item = 15, texture = 0 },
		["torso"] = { item = 0, texture = 0 },
		["vest"] = { item = 0, texture = 0 },
		["shoes"] = { item = 1, texture = 0 },
		["mask"] = { item = 0, texture = 0 },
		["backpack"] = { item = 0, texture = 0 },
		["hat"] = { item = -1, texture = 0 },
		["glass"] = { item = 0, texture = 0 },
		["ear"] = { item = -1, texture = 0 },
		["watch"] = { item = -1, texture = 0 },
		["bracelet"] = { item = -1, texture = 0 },
		["accessory"] = { item = 0, texture = 0 },
		["decals"] = { item = 0, texture = 0 }
	},
	["mp_f_freemode_01"] = {
		["pants"] = { item = 0, texture = 0 },
		["arms"] = { item = 0, texture = 0 },
		["tshirt"] = { item = 1, texture = 0 },
		["torso"] = { item = 0, texture = 0 },
		["vest"] = { item = 0, texture = 0 },
		["shoes"] = { item = 0, texture = 0 },
		["mask"] = { item = 0, texture = 0 },
		["backpack"] = { item = 0, texture = 0 },
		["hat"] = { item = -1, texture = 0 },
		["glass"] = { item = 0, texture = 0 },
		["ear"] = { item = -1, texture = 0 },
		["watch"] = { item = -1, texture = 0 },
		["bracelet"] = { item = -1, texture = 0 },
		["accessory"] = { item = 0, texture = 0 },
		["decals"] = { item = 0, texture = 0 }
	}
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- LANG
-----------------------------------------------------------------------------------------------------------------------------------------
Lang = {  -- configuração de idioma da fila
	["Join"] = "Entrando...",
	["Connecting"] = "Conectando...",
	["Position"] = "Você é o %d/%d da fila, aguarde sua conexão",
	["Error"] = "Conexão perdida."
}
-----------------------------------------------------------------------------------------------------------------------------------------
-- QUEUE
-----------------------------------------------------------------------------------------------------------------------------------------
Queue = {  -- configuração da fila
	["List"] = {},
	["Counts"] = 0,
	["Connecting"] = {},
	["Threads"] = 0,
	["Max"] = 2048
}
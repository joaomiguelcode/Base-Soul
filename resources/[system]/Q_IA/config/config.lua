cfg = {}

cfg.gerarVeiculos = false--gerar veiculos em areas de estacionamento da cidade.
cfg.gerartrems = false --gerar trems nas ferrovias da cidade.
cfg.pedsArmados = false--npcs armados.
cfg.spawArmasPed = false--npcs spawnar armas ao morrer.
cfg.armasVeiPolicia = false--dar armas ao player ao entrar na em um vtr.
cfg.procuradoPolicia = false--ser procurado pela policia npc ao atirar ou matar npcs.
--controle de spaw quando estiver com npcs ativado--
cfg.spawCaminhaoLixo = true --se caminhão de lixo pode ser spawnado no servidor
cfg.spawBarcos = true
cfg.spawVtr = false

cfg.luzesDistanteVeiculos = true --ativa/desativa luzes distante de veiculos
cfg.interactionGangs = true --ativa/desativa se gangs podem interagir com o player
cfg.interactionPED = true --ativa/desativa se os peds pode reagir a interações com ele
cfg.interactionAllNPC = true --ativa/desativa se o npc pode reagir a interações com ele

--ativa os servicos da cidade.
cfg.servicos = { 
    [1] = {"DT_PoliceAutomobile",false},
	[2] = {"DT_PoliceHelicopter",false},
	[3] = {"DT_FireDepartment",true},
	[4] = {"DT_SwatAutomobile",false},
	[5] = {"DT_AmbulanceDepartment",true},
	[6] = {"DT_PoliceRiders",false},
	[7] = {"DT_PoliceVehicleRequest",false},
	[8] = {"DT_PoliceRoadBlock",false},
	[9] = {"DT_PoliceAutomobileWaitPulledOver",false},
	[10] = {"DT_PoliceAutomobileWaitCruising",false},
	[11] = {"DT_Gangs",true},
	[12] = {"DT_SwatHelicopter",false},
	[13] = {"DT_PoliceBoat",false},
	[14] = {"DT_ArmyVehicle",false},
	[15] = {"DT_BikerBackup",true},
}

cfg.Dveh = 0.0 --desidade de veiculos padrão
cfg.Dped = 0.0 --desidade de peds padrão

cfg.areapeds = {
    {
		['x'] = 269.12, ['y'] = 192.31, ['z'] = 104.76, -- Banco Central
		['raio'] = 500, --metros
		['ped'] = 1.0,
		['veh'] = 0.0
	},
    {
		['x'] = -1872.98, ['y'] = -1259.69, ['z'] = 0.84, -- Pier
		['raio'] = 300, --metros
		['ped'] = 1.0,
		['veh'] = 0.0
	},
    {
		['x'] = -1976.08, ['y'] = -543.23, ['z'] = 11.68, -- Praia
		['raio'] = 300, --metros
		['ped'] = 1.0,
		['veh'] = 0.0
	},
    {
		['x'] = -1204.23, ['y'] = -1565.01, ['z'] = 4.6, -- Praia2
		['raio'] = 300, --metros
		['ped'] = 1.0,
		['veh'] = 0.0
	},
    {
		['x'] = -142.76, ['y'] = -1719.45, ['z'] = 30.01, -- Groove
		['raio'] = 400, --metros
		['ped'] = 1.0,
		['veh'] = 0.0
	},
    {
		['x'] = 1750.2, ['y'] = 3739.09, ['z'] = 33.88, -- Sandy
		['raio'] = 600, --metros
		['ped'] = 1.0,
		['veh'] = 0.0
	},
    {
		['x'] = -2307.38, ['y'] = 262.05, ['z'] = 169.59, -- Faculdade
		['raio'] = 500, --metros
		['ped'] = 1.0,
		['veh'] = 0.0
	},
    {
		['x'] = -1639.54, ['y'] = 220.62, ['z'] = 61.59, -- Faculdade baixo
		['raio'] = 500, --metros
		['ped'] = 1.0,
		['veh'] = 0.0
	}
}
load(LoadResourceFile("vrp","lib/utils.lua"))()

Tunnel = module("vrp","lib/Tunnel")
Proxy = module("vrp","lib/Proxy")
Tools = module("vrp","lib/Tools")

vRP = Proxy.getInterface("vRP")
vRPclient = Tunnel.getInterface("vRP")

------------------------------------------------------------------------------------------------------------------------  
-- # jobsAgencies: aqui você configura as agências de emprego
------------------------------------------------------------------------------------------------------------------------  

jobsAgencies = {

	coords = {
		{21.25,-1603.18,29.35}
	},

	blip = { 
		show = true, 
		id = 642, 
		color = 50, 
		size = 0.8, 
		name = "Agência de Empregos" 
	},

    command = {
        enabled = true,
        name = "empregos",
        permission = {"Admin"}
    }

}

------------------------------------------------------------------------------------------------------------------------  
-- # workerLevels: Níveis e quantidade de experiência necessária
------------------------------------------------------------------------------------------------------------------------  

workerLevels = {
    [1] = 1000,
    [2] = 15000,
    [3] = 45000
}

------------------------------------------------------------------------------------------------------------------------  
-- # profissions: profissões disponíveis
------------------------------------------------------------------------------------------------------------------------  

profissions = {

	["minerador"] = {

		name = "Mineração",
		description = "Realize a mineração de metais e pedras preciosas. Trabalho braçal, sob o forte sol presente na mineradora.",
		requiredLevel = 0,

        expGainPerCollect = 50,

        clothes = {
            
            ["male"] = {
                ["decals"] = {-1,0},
                ["shirts"] = {171,0},
                ["vests"] = {-1,0},
                ["shoes"] = {24,0},
                ["jackets"] = {0,2},
                ["hats"] = {0,4},
                ["hands"] = {19,0},
                ["bags"] = {-1,0},
                ["pants"] = {31,3},
            },

            ["female"] = {
                ["decals"] = {-1,0},
                ["shirts"] = {208,0},
                ["hands"] = {20,0},
                ["jackets"] = {49,1},
                ["hats"] = {0,4},
                ["shoes"] = {24,0},
                ["vests"] = {-1,0},
                ["bags"] = {-1,0},
                ["pants"] = {30,3},
            }

        },

        collectItems = {
            { item = "emerald_ore", amount = {1,3} },
            { item = "ruby_ore", amount = {1,2}  },
            { item = "gold_ore", amount = {1,5} },
            { item = "iron_ore", amount = {1,2} },
        },

        extraItemsChance = 25,
        extraItems = {
            { item = "sapphire_ore", amount = 1 }
        }

	},

    ["motorista"] = {

		name = "Motorista de Condução",
		description = "Realize a condução dos ônibus de transporte público, coletando e entregando passageiros por toda a cidade.",
		requiredLevel = 0,

        expGainPerCollect = 20,

        clothes = {

            ["male"] = {
                ["decals"] = {-1,0},
                ["shirts"] = {-1,0},
                ["vests"] = {-1,0},
                ["jackets"] = {13,1},
                ["hands"] = {11,0},
                ["shoes"] = {3,3},
                ["bags"] = {-1,0},
                ["pants"] = {10,0},
            },

            ["female"] = {
                ["decals"] = {-1,0},
                ["shirts"] = {72,0},
                ["hands"] = {3,0},
                ["vests"] = {-1,0},
                ["shoes"] = {13,0},
                ["jackets"] = {7,8},
                ["bags"] = {-1,0},
                ["pants"] = {6,1},
            }

        },

        collectItems = {
            { item = "dollars", amount = {150,180} },
        },

	},

    ["pescador"] = {

		name = "Pescador",
		description = "Trabalho tranquilo e relaxante. Ótimo para ganhar uma grana e dar uma pensada na vida. Navegue pelas águas e obtenha pescados para vender.",
		requiredLevel = 0,

        expGainPerCollect = 50,

        clothes = {

            ["male"] = {
                ["shoes"] = {24,0},
                ["hands"] = {5,0},
                ["shirts"] = {-1,0},
                ["vests"] = {-1,0},
                ["pants"] = {94,0},
                ["jackets"] = {369,6},
                ["decals"] = {-1,0},
                ["bags"] = {-1,0},
            },

            ["female"] = {
                ["shoes"] = {24,0},
                ["pants"] = {97,0},
                ["shirts"] = {7,0},
                ["vests"] = {-1,0},
                ["hands"] = {11,0},
                ["jackets"] = {233,2},
                ["decals"] = {-1,0},
                ["bags"] = {-1,0},
            }

        },

        taskCollect = function(src,characterId)

            Player(src).state:set('Cancel',true,true)
            Player(src).state:set('Buttons',true,true)
            vRPclient.CreateObjects(src,"amb@world_human_stand_fishing@idle_a","idle_c","prop_fishing_rod_01",49,60309)

            Wait(3500)
            local test = true
            
            vRPclient.Destroy(src,'one')
            Player(src).state:set('Cancel',false,true)
            Player(src).state:set('Buttons',false,true)

            if test then
                if math.random(100) <= 5 then
                    TriggerClientEvent("Notify",src,"negado","O peixe escapou!",3)
                    return false
                end
                return true
            end

        end,

        collectItems = {
            { item = "catfish", amount = {1,2} },
            { item = "salmon", amount = {1,2}  },
            { item = "tilapia", amount = {1,2} },
        },

        extraItemsChance = 50,
        extraItems = {
            { item = "octopus", amount = 1 }
        },

	},

    ["lixeiro"] = {

		name = "Lixeiro",
		description = "Em conjunto ao Projeto Recilar, este emprego tem o objetivo de promover a limpeza da cidade.",
		requiredLevel = 0,

        expGainPerCollect = 30,

        clothes = {

            ["male"] = {
                ["shirts"] = {59,0},
                ["hands"] = {19,0},
                ["shoes"] = {24,0},
                ["jackets"] = {0,1},
                ["pants"] = {31,1},
                ["bags"] = {-1,0},
                ["vests"] = {-1,0},
                ["decals"] = {-1,0}
            },

            ["female"] = {
                ["shoes"] = {24,0},
                ["shirts"] = {36,0},
                ["hands"] = {20,0},
                ["jackets"] = {49,0},
                ["pants"] = {30,1},
                ["bags"] = {-1,0},
                ["vests"] = {-1,0},
                ["decals"] = {-1,0}
            }

        },

        collectItems = {
            { item = "dollars", amount = {150,180} },
        },

        extraItemsChance = 25,
        extraItems = {
            { item = "aluminum", amount = {1,5} },
            { item = "emptybottle", amount = {1,5} },
        }

	},

    ["agricultor-trigo"] = {

		name = "Agricultor | Trigo",
		description = "Realize a colheita de trigo na fazenda utilizando um trator.",
		requiredLevel = 0,

        expGainPerCollect = 30,

        clothes = {

            ["male"] = {
                ["shoes"] = {52,0},
                ["hands"] = {0,0},
                ["bags"] = {-1,0},
                ["shirts"] = {2,0},
                ["vests"] = {-1,0},
                ["pants"] = {130,0},
                ["jackets"] = {404,1},
                ["decals"] = {-1,0},
            },

            ["female"] = {
                ["shoes"] = {53,0},
                ["hands"] = {0,0},
                ["bags"] = {-1,0},
                ["shirts"] = {59,0},
                ["vests"] = {-1,0},
                ["pants"] = {136,0},
                ["jackets"] = {428,1},
                ["decals"] = {-1,0},
            }

        },

        collectItems = {
            { item = "wheat", amount = {1,2} },
        },

	},

    ["agricultor-laranjas"] = {

		name = "Agricultor | Laranjas",
		description = "Realize a colheita de laranjas manualmente.",
		requiredLevel = 0,

        expGainPerCollect = 30,

        clothes = {

            ["male"] = {
                ["shoes"] = {52,0},
                ["hands"] = {0,0},
                ["bags"] = {-1,0},
                ["shirts"] = {2,0},
                ["vests"] = {-1,0},
                ["pants"] = {130,2},
                ["jackets"] = {404,4},
                ["decals"] = {-1,0},
            },

            ["female"] = {
                ["shoes"] = {53,0},
                ["hands"] = {0,0},
                ["bags"] = {-1,0},
                ["shirts"] = {59,0},
                ["vests"] = {-1,0},
                ["pants"] = {136,2},
                ["jackets"] = {428,4},
                ["decals"] = {-1,0},
            }

        },

        collectItems = {
            { item = "orange", amount = {1,5} },
        },

	},

    ["lenhador"] = {

		name = "Lenhador",
		description = "Realize o corte de árvores para coleta de madeira.",
		requiredLevel = 0,

        expGainPerCollect = 50,

        clothes = {

            ["male"] = {
                ["shoes"] = {24,0},
                ["hands"] = {33,1},
                ["bags"] = {-1,0},
                ["shirts"] = {-1,0},
                ["vests"] = {-1,0},
                ["pants"] = {33,0},
                ["jackets"] = {126,1},
                ["decals"] = {-1,0},
            },

            ["female"] = {
                ["shoes"] = {24,0},
                ["pants"] = {32,0},
                ["bags"] = {-1,0},
                ["shirts"] = {59,0},
                ["vests"] = {-1,0},
                ["hands"] = {36,1},
                ["jackets"] = {121,1},
                ["decals"] = {-1,0},
            }

        },

        collectItems = {
            { item = "wood", amount = {1,5} },
        },
        
	},

    ["eletricista"] = {

        name = "Eletricista",
		description = "Realize serviços técnicos pela cidade como eletricista.",
		requiredLevel = 0,

        expGainPerCollect = 20,

        clothes = {

            ["male"] = {
                ["shoes"] = {24,0},
                ["pants"] = {33,0},
                ["bags"] = {-1,0},
                ["shirts"] = {182,0},
                ["vests"] = {-1,0},
                ["hands"] = {179,0},
                ["jackets"] = {111,0},
                ["decals"] = {-1,0},
            },

            ["female"] = {
                ["shoes"] = {24,0},
                ["hands"] = {223,0},
                ["bags"] = {-1,0},
                ["shirts"] = {219,0},
                ["vests"] = {-1,0},
                ["pants"] = {32,0},
                ["jackets"] = {43,1},
                ["decals"] = {-1,0},
            }

        },

        collectItems = {
            { item = "dollars", amount = {150,180} },
        },

    },

    ["entregador"] = {

        name = "Entregador",
		description = "Realize entregas pela cidade.",
		requiredLevel = 0,

        expGainPerCollect = 20,

        clothes = {

            ["male"] = {
                ["shoes"] = {1,1},
                ["hands"] = {1,0},
                ["bags"] = {-1,0},
                ["shirts"] = {0,1},
                ["vests"] = {-1,0},
                ["pants"] = {0,0},
                ["jackets"] = {7,0},
                ["decals"] = {-1,0},
            },

            ["female"] = {
                ["shoes"] = {1,0},
                ["hands"] = {3,0},
                ["bags"] = {-1,0},
                ["shirts"] = {7,0},
                ["vests"] = {-1,0},
                ["pants"] = {0,0},
                ["jackets"] = {3,0},
                ["decals"] = {-1,0},
            }

        },

        collectItems = {
            { item = "dollars", amount = {150,180} },
        },

    },

}
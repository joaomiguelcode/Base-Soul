-----------------------------------------------------------------------------------------------------------------------------------------
-- LIST
-----------------------------------------------------------------------------------------------------------------------------------------
local List = {
	["cat"] = {
		["Index"] = "cat",
		["Name"] = "Coleira de Gato",
		["Type"] = "Animal",
		["Durability"] = 15,
		["Weight"] = 1.25,
		["Economy"] = 7500
	},
	["hen"] = {
		["Index"] = "hen",
		["Name"] = "Coleira de Galinha",
		["Type"] = "Animal",
		["Durability"] = 15,
		["Weight"] = 1.25,
		["Economy"] = 7500
	},
	["husky"] = {
		["Index"] = "husky",
		["Name"] = "Coleira de Husky",
		["Type"] = "Animal",
		["Durability"] = 15,
		["Weight"] = 1.25,
		["Economy"] = 7500
	},
	["pig"] = {
		["Index"] = "pig",
		["Name"] = "Coleira de Porco",
		["Type"] = "Animal",
		["Durability"] = 15,
		["Weight"] = 1.25,
		["Economy"] = 7500
	},
	["poodle"] = {
		["Index"] = "poodle",
		["Name"] = "Coleira de Poodle",
		["Type"] = "Animal",
		["Durability"] = 15,
		["Weight"] = 1.25,
		["Economy"] = 7500
	},
	["pug"] = {
		["Index"] = "pug",
		["Name"] = "Coleira de Pug",
		["Type"] = "Animal",
		["Durability"] = 15,
		["Weight"] = 1.25,
		["Economy"] = 7500
	},
	["retriever"] = {
		["Index"] = "retriever",
		["Name"] = "Coleira de Retriever",
		["Type"] = "Animal",
		["Durability"] = 15,
		["Weight"] = 1.25,
		["Economy"] = 7500
	},
	["rottweiler"] = {
		["Index"] = "rottweiler",
		["Name"] = "Coleira de Rottweiler",
		["Type"] = "Animal",
		["Durability"] = 15,
		["Weight"] = 1.25,
		["Economy"] = 7500
	},
	["cow"] = {
		["Index"] = "cow",
		["Name"] = "Coleira de Vaca",
		["Type"] = "Animal",
		["Durability"] = 15,
		["Weight"] = 1.25,
		["Economy"] = 7500
	},
	["chimp"] = {
		["Index"] = "chimp",
		["Name"] = "Coleira de Chimpanze",
		["Type"] = "Animal",
		["Durability"] = 15,
		["Weight"] = 1.25,
		["Economy"] = 7500
	},
	["shepherd"] = {
		["Index"] = "shepherd",
		["Name"] = "Coleira de Shepherd",
		["Type"] = "Animal",
		["Durability"] = 15,
		["Weight"] = 1.25,
		["Economy"] = 7500
	},
	["westy"] = {
		["Index"] = "westy",
		["Name"] = "Coleira de Westy",
		["Type"] = "Animal",
		["Durability"] = 15,
		["Weight"] = 1.25,
		["Economy"] = 7500
	},
	["ration"] = {
		["Index"] = "ration",
		["Name"] = "Ração Animal",
		["Type"] = "Usável",
		["Weight"] = 0.75,
		["Economy"] = 125
	},
	["coyote1star"] = {
		["Index"] = "box1star",
		["Name"] = "Coyote",
		["Type"] = "Comum",
		["Weight"] = 2.25,
		["Economy"] = 225
	},
	["coyote2star"] = {
		["Index"] = "box2star",
		["Name"] = "Coyote",
		["Type"] = "Comum",
		["Weight"] = 2.25,
		["Economy"] = 375
	},
	["coyote3star"] = {
		["Index"] = "box3star",
		["Name"] = "Coyote",
		["Type"] = "Comum",
		["Weight"] = 2.25,
		["Economy"] = 575
	},
	["mtlion1star"] = {
		["Index"] = "box1star",
		["Name"] = "Puma",
		["Type"] = "Comum",
		["Weight"] = 2.25,
		["Economy"] = 225
	},
	["mtlion2star"] = {
		["Index"] = "box2star",
		["Name"] = "Puma",
		["Type"] = "Comum",
		["Weight"] = 2.25,
		["Economy"] = 375
	},
	["mtlion3star"] = {
		["Index"] = "box3star",
		["Name"] = "Puma",
		["Type"] = "Comum",
		["Weight"] = 2.25,
		["Economy"] = 575
	},
	["boar1star"] = {
		["Index"] = "box1star",
		["Name"] = "Javali",
		["Type"] = "Comum",
		["Weight"] = 2.25,
		["Economy"] = 225
	},
	["boar2star"] = {
		["Index"] = "box2star",
		["Name"] = "Javali",
		["Type"] = "Comum",
		["Weight"] = 2.25,
		["Economy"] = 375
	},
	["boar3star"] = {
		["Index"] = "box3star",
		["Name"] = "Javali",
		["Type"] = "Comum",
		["Weight"] = 2.25,
		["Economy"] = 575
	},
	["deer1star"] = {
		["Index"] = "box1star",
		["Name"] = "Cervo",
		["Type"] = "Comum",
		["Weight"] = 2.25,
		["Economy"] = 225
	},
	["deer2star"] = {
		["Index"] = "box2star",
		["Name"] = "Cervo",
		["Type"] = "Comum",
		["Weight"] = 2.25,
		["Economy"] = 375
	},
	["deer3star"] = {
		["Index"] = "box3star",
		["Name"] = "Cervo",
		["Type"] = "Comum",
		["Weight"] = 2.25,
		["Economy"] = 575
	},

	["suitcase"] = {
		["Index"] = "suitcase",
		["Name"] = "Maleta",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 275,
		["Chest"] = true
	},
	["protectorcase"] = {
		["Index"] = "protectorcase",
		["Name"] = "Maleta Reforçada",
		["Type"] = "Usável",
		["Weight"] = 2.0,
		["Economy"] = 475,
		["Chest"] = true
	},
	["woodenbox"] = {
		["Index"] = "woodenbox",
		["Name"] = "Caixa de Madeira",
		["Description"] = "Utilizado para guardar <b>materiais</b>.",
		["Type"] = "Usável",
		["Weight"] = 5.25,
		["Chest"] = true
	},
	["presente"] = {
		["Index"] = "presente",
		["Name"] = "Presente",
		["Type"] = "Usável",
		["Durability"] = 72,
		["Weight"] = 5.25,
	},
	["carjack"] = {
		["Index"] = "carjack",
		["Name"] = "Elevador Hidráulico",
		["Description"] = "Usado para desvirar veículos.",
		["Type"] = "Comum",
		["Durability"] = 3,
		["Weight"] = 5.75,
		["Economy"] = 375
	},
	["panties"] = {
		["Index"] = "panties",
		["Name"] = "Calcinha",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 12
	},
	["condom"] = {
		["Index"] = "condom",
		["Name"] = "Camisinha",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 12
	},
	["alliancemale"] = {
		["Index"] = "alliancemale",
		["Name"] = "Aliança",
		["Description"] = "<green>Casamentos</green>, <green>Noivados</green> e <green>Namoros</green>.",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 525
	},
	["alliancefemale"] = {
		["Index"] = "alliancefemale",
		["Name"] = "Aliança",
		["Description"] = "<green>Casamentos</green>, <green>Noivados</green> e <green>Namoros</green>.",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 525
	},
	["graphite01"] = {
		["Index"] = "graphite01",
		["Name"] = "Grafite 1Mg",
		["Description"] = "Repare o <green>Freio Integral</green> do veículo.",
		["Type"] = "Usável",
		["Weight"] = 0.30,
		["Economy"] = 7
	},
	["graphite02"] = {
		["Index"] = "graphite02",
		["Name"] = "Grafite 2Mg",
		["Description"] = "Repare o <green>Freio Dianteiro</green> do veículo.",
		["Type"] = "Usável",
		["Weight"] = 0.015,
		["Economy"] = 7
	},
	["graphite03"] = {
		["Index"] = "graphite03",
		["Name"] = "Grafite 3Mg",
		["Description"] = "Repare o <green>Freio Traseiro</green> do veículo.",
		["Type"] = "Usável",
		["Weight"] = 0.015,
		["Economy"] = 7
	},
	["recyclable"] = {
		["Index"] = "recyclable",
		["Name"] = "Material Reciclável",
		["Type"] = "Usável",
		["Weight"] = 0.010,
		["Economy"] = 5
	},
	["oilgallon"] = {
		["Index"] = "oilgallon",
		["Name"] = "Galão de Petróleo",
		["Type"] = "Comum",
		["Weight"] = 5.25,
		["Economy"] = 875,
		["Max"] = 3
	},
	["coal"] = {
		["Index"] = "coal",
		["Name"] = "Carvão",
		["Type"] = "Comum",
		["Weight"] = 0.10,
		["Economy"] = 5
	},
	["scrap"] = {
		["Index"] = "scrap",
		["Name"] = "Sucata",
		["Type"] = "Comum",
		["Weight"] = 0.5,
		["Economy"] = 1
	},
	["racecoin"] = {
		["Index"] = "racecoin",
		["Name"] = "Platina",
		["Type"] = "Comum",
		["Weight"] = 0.002,
		["Economy"] = 10
	},
	["treasurebox"] = {
		["Index"] = "treasurebox",
		["Name"] = "Baú do Tesouro",
		["Type"] = "Usável",
		["Weight"] = 4.25,
		["Economy"] = 3000
	},
	["fishingrod"] = {
		["Index"] = "fishingrod",
		["Name"] = "Vara de Pescar",
		["Type"] = "Usável",
		["Weight"] = 1.25,
	},
	["bait"] = {
		["Index"] = "bait",
		["Name"] = "Isca de Pesca",
		["Type"] = "Usável",
		["Weight"] = 1.25,
	},
	["worm"] = {
		["Index"] = "worm",
		["Name"] = "Minhoca",
		["Type"] = "Comum",
		["Weight"] = 0.25,
		["Economy"] = 5
	},
	["anchovy"] = {
		["Index"] = "anchovy",
		["Name"] = "Anchova",
		["Type"] = "Usável",
		["Weight"] = 0.50,
		["Economy"] = 45
	},
	["octopus"] = {
		["Index"] = "octopus",
		["Name"] = "Polvo",
		["Type"] = "Usável",
		["Weight"] = 0.50,
	},
	["catfish"] = {
		["Index"] = "catfish",
		["Name"] = "Peixe-Gato",
		["Type"] = "Usável",
		["Weight"] = 0.50,
	},
	["tilapia"] = {
		["Index"] = "tilapia",
		["Name"] = "Tilapia",
		["Type"] = "Usável",
		["Weight"] = 0.50,
	},
	["pacu"] = {
		["Index"] = "pacu",
		["Name"] = "Pacu",
		["Type"] = "Usável",
		["Weight"] = 0.50,
	},
	["divingsuit"] = {
		["Index"] = "divingsuit",
		["Name"] = "Roupa de Mergulho",
		["Type"] = "Consumível",
		["Durability"] = 2,
		["Weight"] = 2.25,
			["Execute"] = {
			["Type"] = "Client",
			["Event"] = "inventory:ScubaRemove"
		},
		["Economy"] = 975
	},
	["tambaqui"] = {
		["Index"] = "tambaqui",
		["Name"] = "Tambaqui",
		["Type"] = "Usável",
		["Weight"] = 0.50,
	},
	["herring"] = {
		["Index"] = "herring",
		["Name"] = "Arenque",
		["Type"] = "Usável",
		["Weight"] = 0.50,
		["Economy"] = 50
	},
	["orangeroughy"] = {
		["Index"] = "orangeroughy",
		["Name"] = "Peixe Relógio",
		["Type"] = "Usável",
		["Weight"] = 0.50,
		["Economy"] = 45
	},
	["salmon"] = {
		["Index"] = "salmon",
		["Name"] = "Salmão",
		["Type"] = "Usável",
		["Weight"] = 0.50,
		["Economy"] = 55
	},
	["sardine"] = {
		["Index"] = "sardine",
		["Name"] = "Sardinha",
		["Type"] = "Usável",
		["Weight"] = 0.50,
		["Economy"] = 35
	},
	["smallshark"] = {
		["Index"] = "smallshark",
		["Name"] = "Tubarão Pequeno",
		["Type"] = "Usável",
		["Weight"] = 0.50,
		["Economy"] = 100
	},
	["smalltrout"] = {
		["Index"] = "smalltrout",
		["Name"] = "Truta Pequena",
		["Type"] = "Usável",
		["Weight"] = 0.50,
		["Economy"] = 40
	},
	["yellowperch"] = {
		["Index"] = "yellowperch",
		["Name"] = "Poleiro importante",
		["Type"] = "Usável",
		["Weight"] = 0.50,
		["Economy"] = 45
	},
	["sewingkit"] = {
		["Index"] = "sewingkit",
		["Name"] = "Kit de Costura",
		["Description"] = "Utilizado para reparar mochilas <b>Pequenas</b>, <b>Médias</b> e <b>Grandes</b>.",
		["Type"] = "Comum",
		["Weight"] = 0.55,
		["Economy"] = 70000
	},
	["backpack"] = {
		["Index"] = "backpack",
		["Name"] = "Mochila",
		["Description"] = "Um compartimento sobressalente com <b>25 Kg</b> utilizado para guardar seus pertences valiosos.",
		["Type"] = "Usável",
		["Weight"] = 10.0,
		["Economy"] = 7500
	},
	["garageslot10"] = {
		["Index"] = "garageslot10",
		["Name"] = "Pacote de Vagas",
		["Type"] = "Usável",
		["Weight"] = 0.15,
		["Economy"] = 0
	},
	["sapphire_ore"] = {
		["Index"] = "sapphire_ore",
		["Name"] = "Minério de Safira",
		["Type"] = "Comum",
		["Weight"] = 0.70,
	},
	["emerald_ore"] = {
		["Index"] = "emeral",
		["Name"] = "Minério de Esmeralda",
		["Type"] = "Comum",
		["Weight"] = 0.70,
	},
	["ruby_ore"] = {
		["Index"] = "ruby",
		["Name"] = "Minério de Ruby",
		["Type"] = "Comum",
		["Weight"] = 0.70,
		["Economy"] = 80
	},
	["gold_ore"] = {
		["Index"] = "gold_ore",
		["Name"] = "Minério de Ouro",
		["Type"] = "Comum",
		["Weight"] = 0.70,
		["Economy"] = 70
	},
	["iron_ore"] = {
		["Index"] = "iron_ore",
		["Name"] = "Minério de Ferro",
		["Type"] = "Comum",
		["Weight"] = 0.70,
		["Economy"] = 50
	},
	["lead_ore"] = {
		["Index"] = "lead_ore",
		["Name"] = "Minério de Chumbo",
		["Type"] = "Comum",
		["Weight"] = 0.70,
		["Economy"] = 50
	},
	["sulfur_ore"] = {
		["Index"] = "sulfur_ore",
		["Name"] = "Minério de Enxofre",
		["Type"] = "Comum",
		["Weight"] = 0.70,
		["Economy"] = 50
	},
	["tin_ore"] = {
		["Index"] = "tin_ore",
		["Name"] = "Minério de Estanho",
		["Type"] = "Comum",
		["Weight"] = 0.70,
		["Economy"] = 50
	},
	["diamond_ore"] = {
		["Index"] = "diamond_ore",
		["Name"] = "Minério de Diamante",
		["Type"] = "Comum",
		["Weight"] = 0.70,
	},
	["copper_ore"] = {
		["Index"] = "copper_ore",
		["Name"] = "Minério de Cobre",
		["Type"] = "Comum",
		["Weight"] = 0.70,
		["Economy"] = 60
	},
	["sapphire_pure"] = {
		["Index"] = "sapphire_pure",
		["Name"] = "Safira Lapidada",
		["Type"] = "Comum",
		["Weight"] = 0.35,
		["Economy"] = 80
	},
	["emerald_pure"] = {
		["Index"] = "emerald_pure",
		["Name"] = "Esmeralda Lapidada",
		["Type"] = "Comum",
		["Weight"] = 0.35,
		["Economy"] = 80
	},
	["ruby_pure"] = {
		["Index"] = "ruby_pure",
		["Name"] = "Ruby Lapidado",
		["Type"] = "Comum",
		["Weight"] = 0.35,
	},
	["gold_pure"] = {
		["Index"] = "gold_pure",
		["Name"] = "Barra de Ouro",
		["Type"] = "Comum",
		["Weight"] = 0.50,
		["Economy"] = 70
	},
	["iron_pure"] = {
		["Index"] = "iron_pure",
		["Name"] = "Barra de Ferro",
		["Type"] = "Comum",
		["Weight"] = 0.25,
		["Economy"] = 50
	},
	["lead_pure"] = {
		["Index"] = "lead_pure",
		["Name"] = "Barra de Chumbo",
		["Type"] = "Comum",
		["Weight"] = 0.25,
		["Economy"] = 50
	},
	["sulfur_pure"] = {
		["Index"] = "sulfur_pure",
		["Name"] = "Enxofre",
		["Type"] = "Comum",
		["Weight"] = 0.35,
		["Economy"] = 50
	},
	["tin_pure"] = {
		["Index"] = "tin_pure",
		["Name"] = "Barra de Estanho",
		["Type"] = "Comum",
		["Weight"] = 0.25,
		["Economy"] = 50
	},
	["diamond_pure"] = {
		["Index"] = "diamond_pure",
		["Name"] = "Diamante Lapidado",
		["Type"] = "Comum",
		["Weight"] = 0.40,
		["Economy"] = 70
	},
	["copper_pure"] = {
		["Index"] = "copper_pure",
		["Name"] = "Barra de Cobre",
		["Type"] = "Comum",
		["Weight"] = 0.25,
		["Economy"] = 60
	},
	["binoculars"] = {
		["Index"] = "binoculars",
		["Name"] = "Binóculos",
		["Type"] = "Usável",
		["Durability"] = 7,
		["Weight"] = 1.0,
		["Economy"] = 425
	},
	["camera"] = {
		["Index"] = "camera",
		["Name"] = "Câmera",
		["Type"] = "Usável",
		["Durability"] = 7,
		["Weight"] = 1.0,
		["Economy"] = 425
	},
	["chips"] = {
		["Index"] = "chips",
		["Name"] = "Ficha",
		["Type"] = "Comum",
		["Weight"] = 0.0,
		["Economy"] = 2
	},
	["packagebox"] = {
		["Index"] = "package",
		["Name"] = "Pacote",
		["Type"] = "Comum",
		["Weight"] = 7.25,
		["Max"] = 1
	},

	--Ilegal

	["diagramap"] = {
		["Index"] = "diagramap",
		["Name"] = "Diagrama de Pistola",
		["Type"] = "Comum",
		["Weight"] = 0.20
	},
	["diagramas"] = {
		["Index"] = "diagramas",
		["Name"] = "Diagrama de SMG",
		["Type"] = "Comum",
		["Weight"] = 0.20
	},
	["diagramar"] = {
		["Index"] = "diagramar",
		["Name"] = "Diagrama de Fuzil",
		["Type"] = "Comum",
		["Weight"] = 0.20
	},
	["diagramae"] = {
		["Index"] = "diagramae",
		["Name"] = "Diagrama de Shotgun",
		["Type"] = "Comum",
		["Weight"] = 0.20
	},
	["diagramacxp"] = {
		["Index"] = "diagramacxp",
		["Name"] = "Diagrama de Munição de Pistola",
		["Type"] = "Comum",
		["Weight"] = 0.20
	},
	["diagramacxsmg"] = {
		["Index"] = "diagramacxsmg",
		["Name"] = "Diagrama de Munição de SMG",
		["Type"] = "Comum",
		["Weight"] = 0.20
	},
	["diagramacxfuzil"] = {
		["Index"] = "diagramacxfuzil",
		["Name"] = "Diagrama de Munição de Fuzil",
		["Type"] = "Comum",
		["Weight"] = 0.20
	},
	["diagramacxshotgun"] = {
		["Index"] = "diagramacxshotgun",
		["Name"] = "Diagrama de Munição de Shotgun",
		["Type"] = "Comum",
		["Weight"] = 0.20
	},
    ["diagramael"] = {
		["Index"] = "diagramach",
		["Name"] = "Diagrama Elite",
		["Type"] = "Comum",
		["Weight"] = 0.50
	},
	["pecaarma"] = {
		["Index"] = "pecaarma",
		["Name"] = "Peça de Arma",
		["Type"] = "Comum",
		["Weight"] = 0.04
	},
	["carregador"] = {
		["Index"] = "carregador",
		["Name"] = "Carregador de Arma",
		["Type"] = "Comum",
		["Weight"] = 0.04
	},
	["diagramach"] = {
		["Index"] = "diagramach",
		["Name"] = "Diagrama de Chave",
		["Type"] = "Comum",
		["Weight"] = 0.50
	},
	["projetilm"] = {
		["Index"] = "projetilp",
		["Name"] = "Projetil de Munição",
		["Type"] = "Comum",
		["Weight"] = 0.05
	},
	["projetils"] = {
		["Index"] = "projetils",
		["Name"] = "Projetil de Sub",
		["Type"] = "Comum",
		["Weight"] = 0.02
	},
	["projetilr"] = {
		["Index"] = "projetilr",
		["Name"] = "Projetil de Rifle",
		["Type"] = "Comum",
		["Weight"] = 0.02
	},
	["projetile"] = {
		["Index"] = "projetile",
		["Name"] = "Projetil de Escopeta",
		["Type"] = "Comum",
		["Weight"] = 0.02
	},
	["polvora"] = {
		["Index"] = "polvora",
		["Name"] = "Polvora",
		["Type"] = "Comum",
		["Weight"] = 0.05
	},
	["premiumpolvora"] = {
		["Index"] = "polvora",
		["Name"] = "Polvora Premium",
		["Type"] = "Comum",
		["Weight"] = 0.5
	},
	["placaeletro"] = {
		["Index"] = "placaeletro",
		["Name"] = "Placas Eletrônicas",
		["Type"] = "Comum",
		["Weight"] = 0.10
	},
	["alvejante"] = {
		["Index"] = "alvejante",
		["Name"] = "Alvejante",
		["Type"] = "Comum",
		["Weight"] = 0.04
	},
	["fios"] = {
		["Index"] = "fios",
		["Name"] = "Fios de cobre",
		["Type"] = "Comum",
		["Weight"] = 0.05
	},
	["circuitos"] = {
		["Index"] = "circuitos",
		["Name"] = "Circuitos",
		["Type"] = "Comum",
		["Weight"] = 0.05
	},
	["detonador"] = {
		["Index"] = "detonador",
		["Name"] = "Detonador",
		["Description"] = "PRA FAZER CABUM!",
		["Type"] = "Comum",
		["Weight"] = 0.20
	},
	["corpoarma"] = {
		["Index"] = "smgbody",
		["Name"] = "Corpo de Arma",
		["Type"] = "Comum",
		["Weight"] = 0.05
	},
	["canoarma"] = {
		["Index"] = "canoarma",
		["Name"] = "Cano de Arma",
		["Type"] = "Comum",
		["Weight"] = 0.10
	},
	["estojomuni"] = {
		["Index"] = "estojomuni",
		["Name"] = "Estojo de Munição",
		["Type"] = "Comum",
		["Weight"] = 0.10
	},
	["mdma"] = {
		["Index"] = "mdma",
		["Name"] = "MDMA",
		["Type"] = "Comum",
		["Weight"] = 0.05
	},
	["chloroform"] = {
		["Index"] = "chloroform",
		["Name"] = "Clorofórmio ",
		["Type"] = "Comum",
		["Weight"] = 0.05
	},
	["essence"] = {
		["Index"] = "essence",
		["Name"] = "Essência de perfume",
		["Type"] = "Comum",
		["Weight"] = 0.10
	},
	["stove"] = {
		["Index"] = "stove",
		["Name"] = "Estufa",
		["Type"] = "Comum",
		["Weight"] = 0.10
	},
	["papelm"] = {
		["Index"] = "papelm",
		["Name"] = "Papel Moeda",
		["Type"] = "Comum",
		["Weight"] = 0.04
	},
	["ink"] = {
		["Index"] = "ink",
		["Name"] = "Tinta",
		["Type"] = "Comum",
		["Weight"] = 0.10
	},
	["selof"] = {
		["Index"] = "selof",
		["Name"] = "Selo Fiscal",
		["Type"] = "Comum",
		["Weight"] = 0.20
	},
	["kevlar"] = {
		["Index"] = "kevlar",
		["Name"] = "Material Kevlar",
		["Type"] = "Comum",
		["Weight"] = 0.20
	},
	["premiumcomparma"] = {
		["Index"] = "premiumcomparma",
		["Name"] = "Componentes de Armas Premium",
		["Type"] = "Comum",
		["Weight"] = 0.5
	},
	["chipc"] = {
		["Index"] = "chipc",
		["Name"] = "Chip Clonado",
		["Type"] = "Comum",
		["Weight"] = 0.50
	},
	["chapodea"] = {
		["Index"] = "chapodea",
		["Name"] = "Chapa de Aço",
		["Type"] = "Comum",
		["Weight"] = 0.50
	},
	["flordec"] = {
		["Index"] = "flordec",
		["Name"] = "Flor de cânhamo",
		["Type"] = "Comum",
		["Weight"] = 0.15
	},
	["haxixe"] = {
		["Index"] = "haxixe",
		["Name"] = "Haxixe",
		["Type"] = "Comum",
		["Weight"] = 0.10
	},
	["baseadohax"] = {
		["Index"] = "baseadohax",
		["Name"] = "Baseado de Haxixe",
		["Type"] = "Comum",
		["Weight"] = 0.25
	},
	["blunt"] = {
		["Index"] = "blunt",
		["Name"] = "Blunt",
		["Type"] = "Comum",
		["Weight"] = 0.10
	},
	["taurina"] = {
		["Index"] = "taurina",
		["Name"] = "Taurina",
		["Type"] = "Comum",
		["Weight"] = 0.15
	},
	["pastadecocaina"] = {
		["Index"] = "pastadecocaina",
		["Name"] = "Pasta de Cocaina",
		["Type"] = "Comum",
		["Weight"] = 0.15
	},
	["blotterpaper"] = {
		["Index"] = "blotterpaper",
		["Name"] = "Blotter Paper",
		["Type"] = "Comum",
		["Weight"] = 0.05
	},
	["contagotas"] = {
		["Index"] = "contagotas",
		["Name"] = "Frasco de conta gotas",
		["Type"] = "Comum",
		["Weight"] = 0.15
	},
	["pino"] = {
		["Index"] = "pino",
		["Name"] = "Pino",
		["Type"] = "Comum",
		["Weight"] = 0.10
	},
	["cristaisazul"] = {
		["Index"] = "cristaisazul",
		["Name"] = "Cristais azul",
		["Type"] = "Comum",
		["Weight"] = 0.10
	},
    ["efedrina"] = {
		["Index"] = "amphetamine",
		["Name"] = "Sulfato de Efedrina",
		["Type"] = "Comum",
		["Weight"] = 0.05
	},
	["gazes"] = {
		["Index"] = "gazes",
		["Name"] = "Gazes",
		["Type"] = "Comum",
		["Weight"] = 0.20
	},
	["pele"] = {
		["Index"] = "pele",
		["Name"] = "Pele",
		["Type"] = "Comum",
		["Weight"] = 0.25
	},
	["espuma"] = {
		["Index"] = "espuma",
		["Name"] = "Espuma",
		["Type"] = "Comum",
		["Weight"] = 0.50
	},
	["tecido"] = {
		["Index"] = "tecido",
		["Name"] = "Tecido",
		["Type"] = "Comum",
		["Weight"] = 0.10
	},
	["diagram"] = {
		["Index"] = "diagram",
		["Name"] = "Diagrama",
		["Description"] = "Aumenta <b>10kg</b> de um compartimento.",
		["Type"] = "Comum",
		["Weight"] = 0.75
	},
	["propertys"] = {
		["Index"] = "propertys",
		["Name"] = "Cartão de Segurança",
		["Type"] = "Comum",
		["Weight"] = 0.35,
		["Economy"] = 10
	},
	["sprays01"] = {
		["Index"] = "sprays",
		["Name"] = "Spray",
		["Type"] = "Usável",
		["Weight"] = 0.75,
		["Economy"] = 525
	},
	["spraycar"] = {
		["Index"] = "spray",
		["Name"] = "Spray Automotivo",
		["Description"] = "Usado para pintar um veículo",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 0
	},
	["remap"] = {
		["Index"] = "remap",
		["Name"] = "Remap",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.25,
		["Economy"] = 0
	},
	["repairkitpistol"] = {
		["Index"] = "repairkitpistol",
		["Name"] = "Kit de Reparos - Pistola",
		["Type"] = "Comum",
		["Weight"] = 3.25,
		["Economy"] = 975
	},
	["repairkitsmg"] = {
		["Index"] = "repairkitsmg",
		["Name"] = "Kit de Reparos - Smg",
		["Type"] = "Comum",
		["Weight"] = 3.75,
		["Economy"] = 1775
	},
	["repairkitfuzil"] = {
		["Index"] = "repairkitfuzil",
		["Name"] = "Kit de Reparos - Fuzil",
		["Type"] = "Comum",
		["Weight"] = 4.25,
		["Economy"] = 5725
	},
	["repairkitshotgun"] = {
		["Index"] = "repairkitshotgun",
		["Name"] = "Kit de Reparos - Shotgun",
		["Type"] = "Comum",
		["Weight"] = 5.75,
		["Economy"] = 9725
	},
	["c4"] = {
		["Index"] = "c4",
		["Name"] = "C4",
		["Type"] = "Comum",
		["Weight"] = 1.5,
		["Economy"] = 625,
	},
	["vpn"] = {
		["Index"] = "vpn",
		["Name"] = "Circuito VPN",
		["Description"] = "Utilizada para invadir frequências de <green>rádios</green>.",
		["Type"] = "Usável",
		["Weight"] = 2.25,
		["Durability"] = 3,
		["Economy"] = 4225
	},
	["biotracker"] = {
		["Index"] = "biotracker",
		["Name"] = "Biotracker",
		["Type"] = "Comum",
		["Weight"] = 2.0,
		["Durability"] = 2
	},
	["blocksignal"] = {
		["Index"] = "blocksignal",
		["Name"] = "Bloqueador de Sinal",
		["Durability"] = 3,
		["Type"] = "Usável",
		["Weight"] = 0.75,
		["Economy"] = 325
	},
	["sulfuric"] = {
		["Index"] = "sulfuric",
		["Name"] = "Ácido Sulfúrico",
		["Type"] = "Usável",
		["Weight"] = 0.10,
		["Economy"] = 30
	},
	["sheetmetal"] = {
		["Index"] = "sheetmetal",
		["Name"] = "Chapa de Metal",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 50
	},
	["fertilizer"] = {
		["Index"] = "fertilizer",
		["Name"] = "Fertilizante",
		["Type"] = "Comum",
		["Weight"] = 0.10,
		["Economy"] = 285
	},
	["weedclone"] = {
		["Index"] = "cloning",
		["Name"] = "Clone de Cannabis",
		["Type"] = "Usável",
		["Weight"] = 0.15,
		["Economy"] = 2
	},
	["weedbud"] = {
		["Index"] = "weedbud",
		["Name"] = "Broto de Cannabis",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 15
	},
    ["amoniaco"] = {
		["Index"] = "amoniaco",
		["Name"] = "Amoníaco",
		["Type"] = "Comum",
		["Weight"] = 1.0,
		["Economy"] = 15
	},
    ["mescla"] = {
		["Index"] = "mescla",
		["Name"] = "Mescla",
		["Type"] = "Comum",
		["Weight"] = 2.50,
		["Economy"] = 15
	},
    ["hidroxido"] = {
		["Index"] = "Hidróxido de Amônio",
		["Name"] = "hidroxido",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 15
	},
	["cetamina"] = {
		["Index"] = "cetamina",
		["Name"] = "Cetamina",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 15
	},
	["garrafadevidro"] = {
		["Index"] = "garrafadevidro",
		["Name"] = "Garrafa de Vidro",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 15
	},
	["sacodelixo"] = {
		["Index"] = "sacodelixo",
		["Name"] = "Saco Lixo",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 15
	},
	["sacoplastico"] = {
		["Index"] = "sacoplastico",
		["Name"] = "Saco Plastico",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 15
	},
	["sacodeobito"] = {
		["Index"] = "sacodeobito",
		["Name"] = "Saco de Obito",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 30
	},
	["skunk"] = {
		["Index"] = "skunk",
		["Name"] = "Skunk",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 30
	},
	["cogumelo"] = {
		["Index"] = "cogumelo",
		["Name"] = "Cogumelo",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 30
	},
	["ecstasy"] = {
		["Index"] = "ecstasy",
		["Name"] = "Ecstasy",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 30
	},
	["key"] = {
		["Index"] = "key",
		["Name"] = "Key",
		["Type"] = "Comum",
        ["Durability"] = 7,
        ["Description"] = "Utilizada para fugir das <green>grades</green>.",
		["Weight"] = 2.25,
		["Economy"] = 30
	},
	["weedsack"] = {
		["Index"] = "weedsack",
		["Name"] = "Pacote de Cannabis",
		["Type"] = "Comum",
		["Weight"] = 0.50,
		["Economy"] = 275
	},
	["treasure"] = {
		["Index"] = "treasure",
		["Name"] = "Tesouro",
		["Type"] = "Comum",
		["Weight"] = 0.50,
		["Economy"] = 275
	},
	["amphetamine"] = {
		["Index"] = "amphetamine",
		["Name"] = "Anfetamina",
		["Type"] = "Comum",
		["Weight"] = 0.10,
		["Economy"] = 40
	},
	["cokeclone"] = {
		["Index"] = "cloning",
		["Name"] = "Clone de Cocaína",
		["Type"] = "Usável",
		["Weight"] = 0.15,
		["Economy"] = 2
	},
	["cokebud"] = {
		["Index"] = "cokebud",
		["Name"] = "Broto de Cocaína",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 15
	},
	["cocaine"] = {
		["Index"] = "cocaine",
		["Name"] = "Carreira de Cocaína",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 30
	},
	["bancada"] = {
		["Index"] = "bancada",
		["Name"] = "Bancada de Drogas",
        ["Durability"] = 5,
		["Type"] = "Usável",
		["Weight"] = 5.00,
		["Economy"] = 50000
	},
	["cokesack"] = {
		["Index"] = "cokesack",
		["Name"] = "Pacote de Cocaína",
		["Type"] = "Comum",
		["Weight"] = 0.50,
		["Economy"] = 275
	},
	["heroin"] = {
		["Index"] = "heroin",
		["Name"] = "Heroína",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 30
	},
	["opio"] = {
		["Index"] = "opio",
		["Name"] = "Ópio",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 30
	},
	["thinner"] = {
		["Index"] = "thinner",
		["Name"] = "Thinner",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 30
	},
	["vidrolanca"] = {
		["Index"] = "vidrolanca",
		["Name"] = "Vidro de Lança",
		["Type"] = "Comum",
		["Weight"] = 0.10,
		["Economy"] = 30
	},
	["lanca"] = {
		["Index"] = "lanca",
		["Name"] = "Lança Perfume",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 30
	},
	["amanita"] = {
		["Index"] = "Broto de Amanita",
		["Name"] = "Amanita",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 30
	},
	["semente"] = {
		["Index"] = "semente",
		["Name"] = "Semente",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 30
	},
	["adubo"] = {
		["Index"] = "adubo",
		["Name"] = "Adubo",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 30
	},
	["meth"] = {
		["Index"] = "methsack",
		["Name"] = "Metanfetamina Cristalizada",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 75
	},
	["methsack"] = {
		["Index"] = "methsack",
		["Name"] = "Pacote de Metanfetamina",
		["Type"] = "Usável",
		["Weight"] = 0.50,
		["Economy"] = 975
	},
	["acetone"] = {
		["Index"] = "acetone",
		["Name"] = "Acetona",
		["Type"] = "Comum",
		["Weight"] = 0.25,
		["Economy"] = 40
	},
	["plate"] = {
		["Index"] = "plate",
		["Name"] = "Placa",
		["Durability"] = 5,
		["Type"] = "Comum",
		["Weight"] = 0.75,
		["Economy"] = 525
	},
	["lockpick"] = {
		["Index"] = "lockpick",
		["Name"] = "Lockpick de Alumínio",
		["Description"] = "Utilizada para roubar <green>Veículos</green>.",
		["Type"] = "Usável",
		["Durability"] = 7,
		["Weight"] = 1.25,
		["Economy"] = 625
	},
	["chavemilitar"] = {
		["Index"] = "lockpick",
		["Name"] = "Chave Militar",
		["Description"] = "Utilizada para abrir <green>Veículos</green>.",
		["Type"] = "Usável",
		["Durability"] = 7,
		["Weight"] = 1.25,
		["Economy"] = 625
	},
	["chavemestra"] = {
		["Index"] = "chavemestra",
		["Name"] = "Chave mestra",
		["Description"] = "Utilizada para roubar <green>Casas</green>.",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 1.25,
		["Economy"] = 625
	},
	["masterpick"] = {
		["Index"] = "masterpick",
		["Name"] = "Master Pick",
		["Description"] = "Você será o mestre das chaves.",
		["Type"] = "Usável",
		["Durability"] = 10,
		["Weight"] = 1.25,
	},
	["dollars2"] = {
		["Index"] = "dollars2",
		["Name"] = "Dólares Marcados",
		["Type"] = "Comum",
		["Weight"] = 0.0,
	},
	["card01"] = {
		["Index"] = "card01",
		["Name"] = "Cartão Silver",
		["Description"] = "Roubos Pequenos",
		["Repair"] = "repairkitpistol",
		["Type"] = "Comum",
		["Durability"] = 168,
		["Weight"] = 0.25,
		["Economy"] = 325
	},
	["card02"] = {
		["Index"] = "card02",
		["Name"] = "Cartão Black",
		["Description"] = "Roubos Médios.",
		["Repair"] = "repairkitpistol",
		["Type"] = "Comum",
		["Durability"] = 168,
		["Weight"] = 0.25,
		["Economy"] = 325
	},
	["card03"] = {
		["Index"] = "card03",
		["Name"] = "Cartão Gold",
		["Description"] = "Roubar Bancos.",
		["Repair"] = "repairkitpistol",
		["Type"] = "Comum",
		["Durability"] = 168,
		["Weight"] = 0.25,
		["Economy"] = 425
	},
	["metalwire"] = {
		["Index"] = "metalwire",
		["Name"] = "Fio de Metal",
		["Type"] = "Comum",
		["Weight"] = 0.20,
		["Economy"] = 275
	},
	["ziplock"] = {
		["Index"] = "ziplock",
		["Name"] = "Ziplock",
		["Type"] = "Usável",
		["Weight"] = 0.10,
		["Economy"] = 5
	},
	["pistolbody"] = {
		["Index"] = "pistolbody",
		["Name"] = "Corpo de Pistola",
		["Type"] = "Comum",
		["Weight"] = 0.75,
		["Economy"] = 425
	},
	["smgbody"] = {
		["Index"] = "smgbody",
		["Name"] = "Corpo de Submetralhadora",
		["Type"] = "Comum",
		["Weight"] = 0.85,
		["Economy"] = 525
	},
	["riflebody"] = {
		["Index"] = "riflebody",
		["Name"] = "Corpo de Rifle",
		["Type"] = "Comum",
		["Weight"] = 0.95,
		["Economy"] = 625
	},
	["adrenaline"] = {
		["Index"] = "adrenaline",
		["Name"] = "Adrenalina",
		["Type"] = "Usável",
		["Weight"] = 0.75,
		["Economy"] = 975,
	},
	["desfibrilador"] = {
		["Index"] = "desfibrilador",
		["Name"] = "Desfibrilador",
		["Type"] = "Usável",
		["Weight"] = 0.75,
		["Economy"] = 975,
	},
	["bandage"] = {
		["Index"] = "bandagem",
		["Name"] = "Bandagem",
		["Type"] = "Usável",
		["Durability"] = 3,
		["Weight"] = 0.25,
		["Economy"] = 225,
	},
	["atadura"] = {
		["Index"] = "bandagem",
		["Name"] = "Atadura",
		["Type"] = "Usável",
		["Durability"] = 3,
		["Weight"] = 0.25,
		["Economy"] = 225,
	},
    ["seda"] = {
		["Index"] = "silk",
		["Name"] = "Seda",
		["Type"] = "Comum",
		["Weight"] = 0.10
	},
    ["joint"] = {
		["Index"] = "joint",
		["Name"] = "Cigarro de Cannabis",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 30
	},
    ["thc"] = {
		["Index"] = "thc",
		["Name"] = "Tetrahidrocanabinol",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 225
	},
    ["cbd"] = {
		["Index"] = "cbd",
		["Name"] = "Canabidiol",
		["Type"] = "Comum",
		["Weight"] = 0.10,
		["Economy"] = 225
	},
    ["lean"] = {
		["Index"] = "lean",
		["Name"] = "Lean",
		["Type"] = "Usável",
		["Weight"] = 0.18,
		["Economy"] = 80
	},
	["codeine"] = {
		["Index"] = "codeine",
		["Name"] = "Composto de codeína",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 30
	},
    ["sprite2"] = {
		["Index"] = "sprite2",
		["Name"] = "Sprite",
		["Type"] = "Usável",
		["Weight"] = 0.10,
		["Economy"] = 30
	},
    ["frascoremedio"] = {
		["Index"] = "frascoremedio",
		["Name"] = "Frasco de remedio",
		["Type"] = "Comum",
		["Weight"] = 0.10,
		["Economy"] = 30
	},
	["enginea"] = {
		["Index"] = "enginea",
		["Name"] = "Motor",
		["Type"] = "Usável",
		["Weight"] = 9.25
	},
	["engineb"] = {
		["Index"] = "engineb",
		["Name"] = "Motor",
		["Type"] = "Usável",
		["Weight"] = 10.25
	},
	["enginec"] = {
		["Index"] = "enginec",
		["Name"] = "Motor",
		["Type"] = "Usável",
		["Weight"] = 11.25
	},
	["engined"] = {
		["Index"] = "engined",
		["Name"] = "Motor",
		["Type"] = "Usável",
		["Weight"] = 12.25
	},
	["enginee"] = {
		["Index"] = "enginee",
		["Name"] = "Motor",
		["Type"] = "Usável",
		["Weight"] = 13.25
	},
	["transmissiona"] = {
		["Index"] = "transmissiona",
		["Name"] = "Transmissão",
		["Type"] = "Usável",
		["Weight"] = 9.25
	},
	["transmissionb"] = {
		["Index"] = "transmissionb",
		["Name"] = "Transmissão",
		["Type"] = "Usável",
		["Weight"] = 10.25
	},
	["transmissionc"] = {
		["Index"] = "transmissionc",
		["Name"] = "Transmissão",
		["Type"] = "Usável",
		["Weight"] = 11.25
	},
	["transmissiond"] = {
		["Index"] = "transmissiond",
		["Name"] = "Transmissão",
		["Type"] = "Usável",
		["Weight"] = 12.25
	},
	["transmissione"] = {
		["Index"] = "transmissione",
		["Name"] = "Transmissão",
		["Type"] = "Usável",
		["Weight"] = 13.25
	},
	["brakea"] = {
		["Index"] = "brakea",
		["Name"] = "Freios",
		["Type"] = "Usável",
		["Weight"] = 7.25
	},
	["brakeb"] = {
		["Index"] = "brakeb",
		["Name"] = "Freios",
		["Type"] = "Usável",
		["Weight"] = 8.25
	},
	["brakec"] = {
		["Index"] = "brakec",
		["Name"] = "Freios",
		["Type"] = "Usável",
		["Weight"] = 9.25
	},
	["braked"] = {
		["Index"] = "braked",
		["Name"] = "Freios",
		["Type"] = "Usável",
		["Weight"] = 10.25
	},
	["brakee"] = {
		["Index"] = "brakee",
		["Name"] = "Freios",
		["Type"] = "Usável",
		["Weight"] = 11.25
	},
	["suspensiona"] = {
		["Index"] = "suspensiona",
		["Name"] = "Suspensão",
		["Type"] = "Usável",
		["Weight"] = 7.25
	},
	["suspensionb"] = {
		["Index"] = "suspensionb",
		["Name"] = "Suspensão",
		["Type"] = "Usável",
		["Weight"] = 8.25
	},
	["suspensionc"] = {
		["Index"] = "suspensionc",
		["Name"] = "Suspensão",
		["Type"] = "Usável",
		["Weight"] = 9.25
	},
	["suspensiond"] = {
		["Index"] = "suspensiond",
		["Name"] = "Suspensão",
		["Type"] = "Usável",
		["Weight"] = 10.25
	},
	["suspensione"] = {
		["Index"] = "suspensione",
		["Name"] = "Suspensão",
		["Type"] = "Usável",
		["Weight"] = 11.25
	},

	["paper"] = {
		["Index"] = "paper",
		["Name"] = "Papel",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 7
	},
	["WEAPON_PICKAXE"] = {
		["Index"] = "pickaxe",
		["Name"] = "Picareta",
		["Repair"] = "repairkitpistol",
		["Type"] = "Comum",
		["Durability"] = 7,
		["Weight"] = 2.25,
		["Economy"] = 725
	},
	["cappuccino"] = {
		["Index"] = "cappuccino",
		["Name"] = "Cappuccino",
		["Type"] = "Usável",
		["Durability"] = 3,
		["Weight"] = 0.45,
		["Scape"] = true,
		["Economy"] = 150,
		["Max"] = 3
	},
	["scanner"] = {
		["Index"] = "scanner",
		["Name"] = "Scanner",
		["Repair"] = "repairkitsmg",
		["Type"] = "Usável",
		["Durability"] = 168,
		["Weight"] = 4.75,
		["Economy"] = 6750
	},
	["nitro"] = {
		["Index"] = "nitro",
		["Name"] = "Nitro",
		["Type"] = "Usável",
		["Weight"] = 2.50,
		["Economy"] = 25000
	},
	["cilindronitro"] = {
		["Index"] = "cilindronitro",
		["Name"] = "Cilindro de nitro",
		["Type"] = "Usável",
		["Weight"] = 0.50,
	},
	["compattachs"] = {
		["Index"] = "compattachs",
		["Name"] = "Componente de Armas",
		["Type"] = "Usável",
		["Weight"] = 1.15,
		["Durability"] = 1,
		["Economy"] = 1750
	},
	["cheese"] = {
		["Index"] = "cheese",
		["Name"] = "Queijo",
		["Type"] = "Comum",
		["Weight"] = 0.55,
		["Economy"] = 10
	},
	["silk"] = {
		["Index"] = "silk",
		["Name"] = "Seda",
		["Type"] = "Comum",
		["Weight"] = 0.095,
		["Economy"] = 3
	},
	["chair"] = {
		["Index"] = "chair",
		["Name"] = "Cadeira",
		["Type"] = "Usável",
		["Durability"] = 168,
		["Weight"] = 7.25
	},
	["campfire"] = {
		["Index"] = "campfire",
		["Name"] = "Fogueira",
		["Type"] = "Usável",
		["Weight"] = 5.75,
		["Economy"] = 675
	},
	["barrier"] = {
		["Index"] = "barrier",
		["Name"] = "Barreira",
		["Type"] = "Usável",
		["Weight"] = 1.75,
		["Send"] = true,
		["Economy"] = 250
	},
	["spike"] = {
		["Index"] = "spike",
		["Name"] = "Barreira de Spike",
		["Type"] = "Usável",
		["Weight"] = 5.75,
		["Send"] = true,
		["Economy"] = 360
	},
	["stinger_strip"] = {
		["Index"] = "stinger_strip",
		["Name"] = "Faixa de Espinhos",
		["Type"] = "Usável",
		["Weight"] = 5.75,
		["Send"] = true,
		["Economy"] = 360
	},
	["techtrash"] = {
		["Index"] = "techtrash",
		["Name"] = "Lixo Eletrônico",
		["Type"] = "Comum",
		["Weight"] = 0.75,
		["Economy"] = 125
	},
	["tarp"] = {
		["Index"] = "tarp",
		["Name"] = "Lona",
		["Type"] = "Comum",
		["Weight"] = 0.45,
		["Economy"] = 50
	},
	["roadsigns"] = {
		["Index"] = "roadsigns",
		["Name"] = "Placas de Trânsito",
		["Type"] = "Comum",
		["Weight"] = 0.65,
		["Economy"] = 50
	},
	["fabric"] = {
		["Index"] = "fabric",
		["Name"] = "Tecido",
		["Type"] = "Comum",
		["Economy"] = 100,
		["Weight"] = 0.05
	},
	["leather"] = {
		["Index"] = "leather",
		["Name"] = "Couro",
		["Type"] = "Comum",
		["Weight"] = 0.25,
		["Economy"] = 20
	},
	["explosives"] = {
		["Index"] = "explosives",
		["Name"] = "Explosivos",
		["Type"] = "Comum",
		["Weight"] = 0.55,
		["Economy"] = 75
	},
	["animalfat"] = {
		["Index"] = "animalfat",
		["Name"] = "Gordura Animal",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 10
	},
	["carne1star"] = {
		["Index"] = "carne1star",
		["Name"] = "Carne Ruim",
		["Type"] = "Comum",
		["Weight"] = 2.25,
		["Economy"] = 1000
	},
	["carne2star"] = {
		["Index"] = "carne2star",
		["Name"] = "Carne Boa",
		["Type"] = "Comum",
		["Weight"] = 2.25,
		["Economy"] = 1000
	},
	["carne3star"] = {
		["Index"] = "carne3star",
		["Name"] = "Carne Otima",
		["Type"] = "Comum",
		["Weight"] = 2.25,
		["Economy"] = 1000
	},
	["identity"] = {
		["Index"] = "identity",
		["Name"] = "Passaporte",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 3500,
		["Send"] = true,
		["Clear"] = true
	},
	["fidentity"] = {
		["Index"] = "identity",
		["Name"] = "Passaporte",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 6500
	},
	["carteiraporte"] = {
		["Index"] = "carteiraporte",
		["Name"] = "Carteirinha do porte",
		["Type"] = "Comum",
		["Durability"] = 30,
		["Weight"] = 0.15,
		["Economy"] = 6500
	},
	["carteiraadvogado"] = {
		["Index"] = "carteiraadvogado",
		["Name"] = "Carteirinha da OAB",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 6500
	},
    ["certificadogrr"] = {
		["Index"] = "certificadogrr",
		["Name"] = "Certificado GRR",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 6500
	},
	["carteirabreve"] = {
		["Index"] = "carteirabreve",
		["Name"] = "Carteira de Piloto Brevê",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 6500
	},
	["titulo_eleitor"] = {
		["Index"] = "titulo_eleitor",
		["Name"] = "Título de Eleitor",
		["Type"] = "Comum",
		["Weight"] = 0.10,
		["Economy"] = 0
	},
	["limpezadeficha"] = {
		["Index"] = "limpezadeficha",
		["Name"] = "Limpeza de Ficha",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 6500
	},
	["cotton"] = {
		["Index"] = "cotton",
		["Name"] = "Algodão",
		["Type"] = "Comum",
		["Weight"] = 0.35,
		["Economy"] = 45
	},
	["plaster"] = {
		["Index"] = "plaster",
		["Name"] = "Esparadrapo",
		["Type"] = "Comum",
		["Weight"] = 0.45,
		["Economy"] = 35
	},
	["saline"] = {
		["Index"] = "saline",
		["Name"] = "Soro Fisiológico",
		["Type"] = "Comum",
		["Weight"] = 0.55,
		["Economy"] = 25
	},
	["alcohol"] = {
		["Index"] = "alcohol",
		["Name"] = "Álcool",
		["Type"] = "Comum",
		["Weight"] = 0.65,
		["Economy"] = 40
	},
	["alcolgel"] = {
		["Index"] = "alcolgel",
		["Name"] = "Álcool em gel",
		["Type"] = "Comum",
		["Weight"] = 0.65,
		["Economy"] = 40
	},
	["notebook"] = {
		["Index"] = "notebook",
		["Name"] = "Notebook",
		["Repair"] = "repairkitsmg",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 7.25,
		["Economy"] = 5775
	},
	["macbook"] = {
		["Index"] = "notebook",
		["Name"] = "MacBook",
		["Repair"] = "repairkitsmg",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 7.25,
		["Economy"] = 5775
	},
	["syringe"] = {
		["Index"] = "syringe",
		["Name"] = "Seringa",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 2
	},
	["metadona"] = {
		["Index"] = "metadona",
		["Name"] = "Metadona",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 10
	},
	["syringe01"] = {
		["Index"] = "syringe2",
		["Name"] = "Seringa A+",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 50
	},
	["syringe02"] = {
		["Index"] = "syringe2",
		["Name"] = "Seringa B+",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 50
	},
	["syringe03"] = {
		["Index"] = "syringe2",
		["Name"] = "Seringa A-",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 50
	},
	["syringe04"] = {
		["Index"] = "syringe2",
		["Name"] = "Seringa B-",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 50
	},
	["foodjuice"] = {
		["Index"] = "foodjuice",
		["Name"] = "Copo de Suco",
		["Type"] = "Comum",
		["Weight"] = 0.25,
		["Economy"] = 10,
		["Max"] = 1
	},
	["foodburger"] = {
		["Index"] = "foodburger",
		["Name"] = "Caixa de Lanche",
		["Type"] = "Comum",
		["Weight"] = 0.25,
		["Economy"] = 10,
		["Max"] = 1
	},
	["foodbox"] = {
		["Index"] = "foodbox",
		["Name"] = "Combo",
		["Type"] = "Comum",
		["Weight"] = 1.25,
		["Economy"] = 120,
		["Max"] = 5
	},
	["foodboxtoy"] = {
		["Index"] = "foodbox",
		["Name"] = "Combo + Brinquedo",
		["Type"] = "Comum",
		["Weight"] = 1.25,
		["Economy"] = 270,
		["Max"] = 5
	},
	["vehkey"] = {
		["Index"] = "vehkey",
		["Name"] = "Chave Cópia",
		["Type"] = "Usável",
		["Weight"] = 0.75,
		["Economy"] = 10
	},
	["evidence01"] = {
		["Index"] = "evidence01",
		["Name"] = "Evidência",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 0
	},
	["evidence02"] = {
		["Index"] = "evidence02",
		["Name"] = "Evidência",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 0
	},
	["evidence03"] = {
		["Index"] = "evidence03",
		["Name"] = "Evidência",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 0
	},
	["evidence04"] = {
		["Index"] = "evidence04",
		["Name"] = "Evidência",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 0
	},
	["tesouroemprego"] = {
		["Index"] = "tesouroemprego",
		["Name"] = "Tesouro",
		["Description"] = "Tesouro",
		["Type"] = "Comum",
		["Weight"] = 0.25,
		["Economy"] = 325
	},
	["gemstone"] = {
		["Index"] = "gemstone",
		["Name"] = "Diamante",
		["Type"] = "Usável",
		["Weight"] = 0.0,
		["Economy"] = 35,
		["SpawnStaffOnly"] = {
			{ "Clevel" },
			{ "Admin", 1 },
		},
	},
	["radio"] = {
		["Index"] = "radio",
		["Name"] = "Rádio",
		["Type"] = "Usável",
		["Durability"] = 7,
		["Weight"] = 0.75,
		["Economy"] = 975
	},
	["vest"] = {
		["Index"] = "vest",
		["Name"] = "Colete",
		["Type"] = "Usável",
		["Durability"] = 7,
		["Weight"] = 2.50,
		["Economy"] = 925,
	},
    ["vestbombeiro"] = {
		["Index"] = "vest",
		["Name"] = "Colete de Bombeiro",
		["Type"] = "Usável",
        ["Durability"] = 3,
		["Weight"] = 2.50,
		["Economy"] = 925,
        ["Max"] = 3,
        ["Send"] = true,
	},
	["medkit"] = {
		["Index"] = "medkit",
		["Name"] = "Kit Médico",
		["Type"] = "Usável",
		["Durability"] = 3,
		["Weight"] = 0.75,
		["Economy"] = 575,
		["Durability"] = 5,
	},
	["pouch"] = {
		["Index"] = "pouch",
		["Name"] = "Malote",
		["Type"] = "Comum",
		["Weight"] = 1.25,
		["Economy"] = 80
	},
	["wood"] = {
		["Index"] = "wood",
		["Name"] = "Tora de Madeira",
		["Type"] = "Comum",
		["Weight"] = 0.25,
		["Economy"] = 40
	},
	["animalpelt"] = {
		["Index"] = "animalpelt",
		["Name"] = "Pele Animal",
		["Type"] = "Comum",
		["Weight"] = 0.25,
		["Economy"] = 25
	},
	["wheat"] = {
		["Index"] = "wheat",
		["Name"] = "Trigo",
		["Type"] = "Usável",
		["Weight"] = 0.10
	},
	["wheatflour"] = {
		["Index"] = "wheatflour",
		["Name"] = "Farinha de Trigo",
		["Type"] = "Comum",
		["Weight"] = 2.00,
		["Economy"] = 45
	},
	["bottle"] = {
		["Index"] = "bottle",
		["Name"] = "Frasco",
		["Type"] = "Comum",
		["Economy"] = 100,
		["Weight"] = 0.05
	},
	["drugtoy"] = {
		["Index"] = "drugtoy",
		["Name"] = "Brinquedo",
		["Type"] = "Comum",
		["Weight"] = 0.50,
		["Economy"] = 75
	},
	["instaverify"] = {
		["Index"] = "verificado",
		["Name"] = "Verificado",
		["Description"] = "Ativa o verificado no instagram.",
		["Type"] = "Usável",
		["Send"] = true,
		["Weight"] = 0.25,
		["Economy"] = 25000
	},
	["hoverboard"] = {
		["Index"] = "hoverboard",
		["Name"] = "Hoverboard",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Durability"] = 7,
	},
	["skate"] = {
		["Index"] = "skate",
		["Name"] = "Skate",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Durability"] = 7,
	},
	["iceskate"] = {
		["Index"] = "iceskate",
		["Name"] = "Patins",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Durability"] = 7,
	},
	["rolepass"] = {
		["Index"] = "rolepass",
		["Name"] = "Rolepass",
		["Type"] = "Usável",
		["Weight"] = 0.15,
		["Economy"] = 200000
	},
	["premium"] = {
		["Index"] = "premium",
		["Name"] = "Premium",
		["Description"] = "Recebe <b>+25Kg</b> de peso na mochila<br>Salário de <b>$2.000</b> a cada <b>30</b> minutos<br>Não é cobrado o <b>Test-Drive</b>",
		["Type"] = "Usável",
		["Weight"] = 0.15,
		["Economy"] = 120000
	},
	["premiumplate"] = {
		["Index"] = "premiumplate",
		["Name"] = "Placa Premium",
		["Type"] = "Usável",
		["Description"] = "Personalize a placa do veículo.",
		["Weight"] = 0.75,
		["Economy"] = 100000
	},
	["newchars"] = {
		["Index"] = "newchars",
		["Name"] = "+1 Personagem",
		["Type"] = "Usável",
		["Description"] = "Aumenta 1 no limite de personagens.",
		["Weight"] = 0.25,
		["Economy"] = 150000
	},
	["namechange"] = {
		["Index"] = "namechange",
		["Name"] = "Troca de Nome",
		["Type"] = "Usável",
		["Description"] = "Modifica o nome.",
		["Weight"] = 0.25,
		["Economy"] = 100000
	},
	["chip"] = {
		["Index"] = "chip",
		["Name"] = "Chip Telefônico",
		["Type"] = "Usável",
		["Description"] = "Troca o número do celular.",
		["Weight"] = 0.25,
		["Economy"] = 100000
	},
	["milkbottle"] = {
		["Index"] = "milkbottle",
		["Name"] = "Garrafa de Leite",
		["Type"] = "Usável",
		["Weight"] = 0.15,
	},
	["water"] = {
		["Index"] = "water",
		["Name"] = "Água",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Scape"] = true,
		["Economy"] = 30
	},
	["dirtywater"] = {
		["Index"] = "dirtywater",
		["Name"] = "Água Suja",
		["Type"] = "Usável",
		["Weight"] = 0.50,
		["Scape"] = true,
		["Max"] = 3
	},
	["emptybottle"] = {
		["Index"] = "emptybottle",
		["Name"] = "Garrafa Vazia",
		["Type"] = "Comum",
		["Weight"] = 0.15,
	},
	["energetic"] = {
		["Index"] = "energetic",
		["Name"] = "Energético",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 75,
		["Max"] = 15
	},
	["recemnascido"] = {
		["Index"] = "recemnascido",
		["Name"] = "Recem Nascido",
		["Type"] = "Usável",
		["Weight"] = 1,
		["SendHP"] = true,
	},
	["balaoboy"] = {
		["Index"] = "balaoboy",
		["Name"] = "Balão menino",
		["Type"] = "Usável",
		["Weight"] = 0.1,
	},
	["balaogirl"] = {
		["Index"] = "balaogirl",
		["Name"] = "Balão menina",
		["Type"] = "Usável",
		["Weight"] = 0.1,
	},

	["merida"] = {
		["Index"] = "merida",
		["Name"] = "merida",
		["Type"] = "Usável",
		["Weight"] = 0.1,
	},
	["sailor"] = {
		["Index"] = "sailor",
		["Name"] = "sailor",
		["Type"] = "Usável",
		["Weight"] = 0.1,
	},
	["barbie"] = {
		["Index"] = "barbie",
		["Name"] = "barbie",
		["Type"] = "Usável",
		["Weight"] = 0.1,
	},
	["mirabel"] = {
		["Index"] = "mirabel",
		["Name"] = "mirabel",
		["Type"] = "Usável",
		["Weight"] = 0.1,
	},
	["olaf"] = {
		["Index"] = "olaf",
		["Name"] = "olaf",
		["Type"] = "Usável",
		["Weight"] = 0.1,
	},
	["woody"] = {
		["Index"] = "woody",
		["Name"] = "woody",
		["Type"] = "Usável",
		["Weight"] = 0.1,
	},
	["homemaranha"] = {
		["Index"] = "homemaranha",
		["Name"] = "homemaranha",
		["Type"] = "Usável",
		["Weight"] = 0.1,
	},
	["StrollerToyPINK"] = {
		["Index"] = "StrollerToyPINK",
		["Name"] = "StrollerToyPINK",
		["Type"] = "Usável",
		["Weight"] = 0.1,
	},
	["stollerwithcow"] = {
		["Index"] = "stollerwithcow",
		["Name"] = "stollerwithcow",
		["Type"] = "Usável",
		["Weight"] = 0.1,
	},
	["strollerdollblood"] = {
		["Index"] = "strollerdollblood",
		["Name"] = "strollerdollblood",
		["Type"] = "Usável",
		["Weight"] = 0.1,
	},
	["strollerdollblue"] = {
		["Index"] = "strollerdollblue",
		["Name"] = "strollerdollblue",
		["Type"] = "Usável",
		["Weight"] = 0.1,
	},
	["strollerdollbombom"] = {
		["Index"] = "strollerdollbombom",
		["Name"] = "strollerdollbombom",
		["Type"] = "Usável",
		["Weight"] = 0.1,
	},
	["pushertoy"] = {
		["Index"] = "pushertoy",
		["Name"] = "pushertoy",
		["Type"] = "Usável",
		["Weight"] = 0.1,
	},
	["pushertoy2"] = {
		["Index"] = "pushertoy2",
		["Name"] = "pushertoy2",
		["Type"] = "Usável",
		["Weight"] = 0.1,
	},
---------------- DROGAS
	["metanol"] = {
		["Index"] = "metanol",
		["Name"] = "Metanol",
		["Type"] = "Usável",
		["Weight"] = 0.18,
	},
	["ice"] = {
		["Index"] = "ice",
		["Name"] = "Ice",
		["Type"] = "Usável",
		["Weight"] = 0.18,
	},
	["lancheira"] = {
		["Index"] = "lancheira",
		["Name"] = "Lancheira",
		["Type"] = "Usável",
		["Weight"] = 0.25,
	},
	["materialreciclavel"] = {
		["Index"] = "materialreciclavel",
		["Name"] = "Material Reciclável",
		["Type"] = "Usável",
		["Weight"] = 0.25,
	},
	["rebite"] = {
		["Index"] = "rebite",
		["Name"] = "Rebite",
		["Type"] = "Usável",
		["Weight"] = 0.18,
	},
	["bong"] = {
		["Index"] = "bong",
		["Name"] = "Bong",
		["Type"] = "Usável",
		["Weight"] = 0.18,
	},
	["k9"] = {
		["Index"] = "k9",
		["Name"] = "K9",
		["Type"] = "Usável",
		["Weight"] = 0.18,
	},
	["ritalina"] = {
		["Index"] = "ritalina",
		["Name"] = "Ritalina",
		["Type"] = "Usável",
		["Weight"] = 0.18,
	},
	["ritakill"] = {
		["Index"] = "ritakill",
		["Name"] = "Ritakill",
		["Type"] = "Usável",
		["Weight"] = 0.18,
	},
	["metafury"] = {
		["Index"] = "metafury",
		["Name"] = "Metafury",
		["Type"] = "Usável",
		["Weight"] = 0.18,
	},
--------------  DROGAS
	["apple"] = {
		["Index"] = "apple",
		["Name"] = "Maça",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 15
	},
	["orange"] = {
		["Index"] = "orange",
		["Name"] = "Laranja",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 15
	},
	["strawberry"] = {
		["Index"] = "strawberry",
		["Name"] = "Morango",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 15
	},
	["coffee2"] = {
		["Index"] = "coffee2",
		["Name"] = "Grão de Café",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 15
	},
	["grape"] = {
		["Index"] = "grape",
		["Name"] = "Uva",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 15
	},
	["tange"] = {
		["Index"] = "tange",
		["Name"] = "Tangerina",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 15
	},
	["banana"] = {
		["Index"] = "banana",
		["Name"] = "Banana",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 15
	},
	["kiwi"] = {
		["Index"] = "kiwi",
		["Name"] = "Kiwi",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 15
	},
	["acerola"] = {
		["Index"] = "acerola",
		["Name"] = "Acerola",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 15
	},
	["passion"] = {
		["Index"] = "passion",
		["Name"] = "Maracujá",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 15
	},
	["tomato"] = {
		["Index"] = "tomato",
		["Name"] = "Tomate",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 15
	},
	["cookies"] = {
		["Index"] = "cookies",
		["Name"] = "Cookies",
		["Type"] = "Usável",
		["Durability"] = 3,
		["Weight"] = 0.25,
		["Scape"] = true,
		["Economy"] = 60,
		["Max"] = 3
	},
	["bread"] = {
		["Index"] = "bread",
		["Name"] = "Pão",
		["Type"] = "Comum",
		["Weight"] = 0.25,
		["Economy"] = 5
	},
	["ketchup"] = {
		["Index"] = "ketchup",
		["Name"] = "Ketchup",
		["Type"] = "Comum",
		["Weight"] = 0.75,
		["Economy"] = 75
	},
	["toolbox"] = {
		["Index"] = "toolbox",
		["Name"] = "Ferramentas Básicas",
		["Type"] = "Usável",
		["Durability"] = 3,
		["Weight"] = 0.05,
		["Economy"] = 975
	},
	["advancedtoolbox"] = {
		["Index"] = "advancedtoolbox",
		["Name"] = "Ferramentas Avançadas",
		["Type"] = "Usável",
		["Weight"] = 3.25,
		["Charges"] = 3,
		["Economy"] = 1525,
		["Max"] = 1
	},
	["notepad"] = {
		["Index"] = "notepad",
		["Name"] = "Bloco de Notas",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 10
	},
	["correspondencia"] = {
		["Index"] = "correspondencia",
		["Name"] = "Correspondência",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 10
	},
	["caderninho"] = {
		["Index"] = "caderninho",
		["Name"] = "Caderno de Anotações",
		["Type"] = "Usável",
		["Weight"] = 0.15,
		["Economy"] = 5,
		["Max"] = 1
	},
	["caderno_desenho"] = {
		["Index"] = "caderno_desenho",
		["Name"] = "Caderno de Desenho",
		["Type"] = "Usável",
		["Weight"] = 0.20,
		["Economy"] = 5,
		["Max"] = 1
	},
	["polaroid"] = {
		["Index"] = "polaroid",
		["Name"] = "Polaroid",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 10
	},
	["freddykrueger"] = {
		["Index"] = "freddykrueger",
		["Name"] = "Freddy Krueger",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 10
	},
	["pennywise"] = {
		["Index"] = "pennywise",
		["Name"] = "Pennywise",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 10
	},
	["ghostface"] = {
		["Index"] = "ghostface",
		["Name"] = "Ghostface",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 10
	},
	["pyramidhead"] = {
		["Index"] = "pyramidhead",
		["Name"] = "Pyramid Head",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 10
	},
	["pneu2"] = {
		["Index"] = "pneu2",
		["Name"] = "Pneu Microondas",
		["Type"] = "Usável",
		["Weight"] = 2.75,
		["Economy"] = 375
	},
	["tyres"] = {
		["Index"] = "tyres",
		["Name"] = "Pneu",
		["Type"] = "Usável",
		["Weight"] = 2.75,
		["Economy"] = 375
	},
	["roupas"] = {
		["Index"] = "roupas",
		["Name"] = "Roupas",
		["Type"] = "Usável",
		["Weight"] = 2.25,
		["Economy"] = 10000,
	},
	["cellphone"] = {
		["Index"] = "cellphone",
		["Name"] = "Celular",
		["Type"] = "Comum",
		["Durability"] = 7,
		["Weight"] = 0.75,
		["Economy"] = 725
	},
	["smartwatch"] = {
		["Index"] = "smartwatch",
		["Name"] = "Smartwatch",
		["Type"] = "Comum",
		["Durability"] = 7,
		["Weight"] = 0.75,
		["Economy"] = 725
	},
	["smartwatchmedical"] = {
		["Index"] = "smartwatch",
		["Name"] = "Smartwatch Clínico",
		["Type"] = "Comum",
		["Durability"] = 7,
		["Weight"] = 0.75,
		["Economy"] = 725
	},
	["scuba"] = {
		["Index"] = "scuba",
		["Name"] = "Roupa de Mergulho",
		["Type"] = "Usável",
		["Durability"] = 7,
		["Weight"] = 4.75,
		["Economy"] = 975
	},
	["perola"] = {
		["Index"] = "perola",
		["Name"] = "Pérola",
		["Type"] = "Usável",
		["Durability"] = 7,
		["Weight"] = 4.75,
		["Economy"] = 975
	},
	["handcuff"] = {
		["Index"] = "handcuff",
		["Name"] = "Algemas",
		["Repair"] = "repairkitsmg",
		["Type"] = "Usável",
		["Durability"] = 7,
		["Weight"] = 1.25,
		["Economy"] = 5750
	},
	["rope"] = {
		["Index"] = "rope",
		["Name"] = "Cordas",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 1.75,
		["Economy"] = 875
	},
	["ropepolicial"] = {
		["Index"] = "rope",
		["Name"] = "Cordas Policiais",
		["Type"] = "Usável",
		["Durability"] = 10,
		["SendPolice"] = true,
		["Weight"] = 1.25,
		["Economy"] = 875
	},
	["hood"] = {
		["Index"] = "hood",
		["Name"] = "Capuz",
		["Repair"] = "repairkitsmg",
		["Type"] = "Usável",
		["Durability"] = 7,
		["Weight"] = 1.75,
		["Economy"] = 5750
	},
	["tapaolhos"] = {
		["Index"] = "tapaolhos",
		["Name"] = "Tapa Olhos",
		["Type"] = "Usável",
		["Durability"] = 7,
		["Weight"] = 1.75,
		["Economy"] = 5750
	},
	["plastic"] = {
		["Index"] = "plastic",
		["Name"] = "Plástico",
		["Type"] = "Comum",
		["Weight"] = 0.045,
		["Economy"] = 20
	},
	["glass"] = {
		["Index"] = "glass",
		["Name"] = "Vidro",
		["Type"] = "Comum",
		["Weight"] = 0.045,
		["Economy"] = 20
	},
	["grampo"] = {
		["Index"] = "grampo",
		["Name"] = "Grampo",
		["Type"] = "Comum",
		["Weight"] = 0.045,
		["Economy"] = 20
	},
	["ferramenta"] = {
		["Index"] = "ferramenta",
		["Name"] = "Ferramenta",
		["Type"] = "Comum",
		["Weight"] = 0.045,
		["Economy"] = 20
	},
	["alcool"] = {
		["Index"] = "alcool",
		["Name"] = "Álcool",
		["Type"] = "Comum",
		["Weight"] = 0.045,
		["Economy"] = 20
	},
	["cpv"] = {
		["Index"] = "cpv",
		["Name"] = "CP. Vermelho",
		["Type"] = "Comum",
		["Weight"] = 0.045,
		["Economy"] = 20
	},
	["cpa"] = {
		["Index"] = "cpa",
		["Name"] = "CP. Azul",
		["Type"] = "Comum",
		["Weight"] = 0.045,
		["Economy"] = 20
	},
	["caixapapel"] = {
		["Index"] = "caixapapel",
		["Name"] = "CX. Papelão",
		["Type"] = "Comum",
		["Weight"] = 0.045,
		["Economy"] = 20
	},
	["fentanil"] = {
		["Index"] = "fentanil",
		["Name"] = "Fentanil",
		["Type"] = "Comum",
		["Weight"] = 0.045,
		["Economy"] = 20
	},
	["planta"] = {
		["Index"] = "planta",
		["Name"] = "Planta",
		["Type"] = "Comum",
		["Weight"] = 0.045,
		["Economy"] = 20
	},
	["rubber"] = {
		["Index"] = "rubber",
		["Name"] = "Borracha",
		["Type"] = "Comum",
		["Weight"] = 0.045,
		["Economy"] = 20
	},
	["aluminum"] = {
		["Index"] = "aluminum",
		["Name"] = "Alumínio",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 30
	},
	["copper"] = {
		["Index"] = "copper",
		["Name"] = "Cobre",
		["Type"] = "Comum",
		["Weight"] = 0.065,
		["Economy"] = 30
	},
	["ziper"] = {
		["Index"] = "ziper",
		["Name"] = "Ziper",
		["Type"] = "Comum",
		["Weight"] = 0.045,
		["Economy"] = 30
	},
	["newspaper"] = {
		["Index"] = "newspaper",
		["Name"] = "Jornal",
		["Type"] = "Comum",
		["Weight"] = 0.375,
		["Economy"] = 12
	},
	["cigarette"] = {
		["Index"] = "cigarette",
		["Name"] = "Cigarro",
		["Type"] = "Usável",
		["Weight"] = 0.15,
		["Economy"] = 10,
		["Max"] = 3
	},
	["lighter"] = {
		["Index"] = "lighter",
		["Name"] = "Isqueiro",
		["Repair"] = "repairkitpistol",
		["Durability"] = 168,
		["Type"] = "Comum",
		["Weight"] = 0.55,
		["Economy"] = 175
	},
	["dollars"] = {
		["Index"] = "dollars",
		["Name"] = "Dólares",
		["Type"] = "Comum",
		["Weight"] = 0.0,
	},
	["battery"] = {
		["Index"] = "battery",
		["Name"] = "Pilhas",
		["Type"] = "Comum",
		["Weight"] = 0.35,
		["Economy"] = 90
	},
	["elastic"] = {
		["Index"] = "elastic",
		["Name"] = "Elástico",
		["Type"] = "Comum",
		["Weight"] = 0.25,
		["Economy"] = 60
	},
	["plasticbottle"] = {
		["Index"] = "plasticbottle",
		["Name"] = "Garrafa Plástica",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 60
	},
	["glassbottle"] = {
		["Index"] = "glassbottle",
		["Name"] = "Garrafa de Vidro",
		["Type"] = "Comum",
		["Weight"] = 0.45,
		["Economy"] = 60
	},
	["metalcan"] = {
		["Index"] = "metalcan",
		["Name"] = "Lata de Metal",
		["Type"] = "Comum",
		["Weight"] = 0.55,
		["Economy"] = 90
	},
	["spray"] = {
		["Index"] = "spray",
		["Name"] = "Lata de Spray",
		["Type"] = "Comum",
		["Weight"] = 0.55,
		["Economy"] = 90
	},
	["arame"] = {
		["Index"] = "arame",
		["Name"] = "Arame",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 90
	},
	["chocolate"] = {
		["Index"] = "chocolatecine",
		["Name"] = "Chocolate",
		["Type"] = "Usável",
		["Weight"] = 0.15,
		["Economy"] = 15,
		["Max"] = 3
	},
	["sandwich"] = {
		["Index"] = "sandwich",
		["Name"] = "Sanduiche",
		["Type"] = "Usável",
		["Durability"] = 3,
		["Weight"] = 0.25,
		["Economy"] = 15,
		["Max"] = 3
	},
	["hotdog"] = {
		["Index"] = "hotdog",
		["Name"] = "HotDog",
		["Type"] = "Usável",
		["Durability"] = 3,
		["Weight"] = 0.25,
		["Economy"] = 15,
		["Max"] = 3
	},
	["rose"] = {
		["Index"] = "rose",
		["Name"] = "Rosa",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 25
	},
	["teddy"] = {
		["Index"] = "teddy",
		["Name"] = "Teddy",
		["Type"] = "Usável",
		["Weight"] = 1.25,
		["Economy"] = 75
	},
	["absolut"] = {
		["Index"] = "absolut",
		["Name"] = "Absolut",
		["Type"] = "Usável",
		["Durability"] = 3,
		["Weight"] = 0.55,
		["Economy"] = 15
	},
	["chandon"] = {
		["Index"] = "chandon",
		["Name"] = "Chandon",
		["Type"] = "Usável",
		["Durability"] = 3,
		["Weight"] = 0.55,
		["Economy"] = 15
	},
	["dewars"] = {
		["Index"] = "dewars",
		["Name"] = "Dewars",
		["Type"] = "Usável",
		["Durability"] = 3,
		["Weight"] = 0.55,
		["Economy"] = 15
	},
	["hennessy"] = {
		["Index"] = "hennessy",
		["Name"] = "Hennessy",
		["Type"] = "Usável",
		["Durability"] = 3,
		["Weight"] = 0.55,
		["Economy"] = 15
	},
	["WEAPON_HATCHET"] = {
		["Index"] = "hatchet",
		["Name"] = "Machado de Lenhador",
		["Type"] = "Armamento",
		["Repair"] = "repairkitpistol",
		["Durability"] = 7,
		["Weight"] = 1.75,
		["Economy"] = 975
	},
	["WEAPON_BAT"] = {
		["Index"] = "bat",
		["Name"] = "Bastão de Beisebol",
		["Repair"] = "repairkitpistol",
		["Type"] = "Armamento",
		["Durability"] = 7,
		["Weight"] = 1.75,
		["Economy"] = 975
	},
	["WEAPON_KATANA"] = {
		["Index"] = "katana",
		["Name"] = "Katana",
		["Type"] = "Armamento",
		["Repair"] = "repairkitpistol",
		["Durability"] = 7,
		["Weight"] = 1.75,
		["Economy"] = 975
	},
	["WEAPON_THERMAL"] = {
		["Index"] = "katanathermal",
		["Name"] = "Katana Flamejante",
		["Type"] = "Armamento",
		["Repair"] = "repairkitpistol",
		["Durability"] = 7,
		["Weight"] = 1.75,
		["Economy"] = 2625
	},
	["WEAPON_FROST"] = {
		["Index"] = "katanafrost",
		["Name"] = "Katana Gélida",
		["Type"] = "Armamento",
		["Repair"] = "repairkitpistol",
		["Durability"] = 7,
		["Weight"] = 1.75,
		["Economy"] = 2625
	},
	["WEAPON_KARAMBIT"] = {
		["Index"] = "karambit",
		["Name"] = "Karambit",
		["Type"] = "Armamento",
		["Repair"] = "repairkitpistol",
		["Durability"] = 7,
		["Weight"] = 1.25,
		["Economy"] = 975
	},
	["WEAPON_BATTLEAXE"] = {
		["Index"] = "battleaxe",
		["Name"] = "Machado de Batalha",
		["Repair"] = "repairkitpistol",
		["Type"] = "Armamento",
		["Durability"] = 7,
		["Weight"] = 1.75,
		["Economy"] = 975
	},
	["WEAPON_CROWBAR"] = {
		["Index"] = "crowbar",
		["Name"] = "Pé de Cabra",
		["Repair"] = "repairkitpistol",
		["Type"] = "Armamento",
		["Durability"] = 7,
		["Weight"] = 1.35,
		["Economy"] = 725
	},
	["switchblade"] = {
		["Index"] = "switchblade",
		["Name"] = "Canivete",
		["Repair"] = "repairkitpistol",
		["Type"] = "Comum",
		["Durability"] = 10,
		["Weight"] = 0.75,
		["Economy"] = 725
	},
	["WEAPON_KNIFE"] = {
		["Index"] = "knife",
		["Name"] = "Faca",
		["Repair"] = "repairkitpistol",
		["Type"] = "Armamento",
		["Durability"] = 7,
		["Weight"] = 0.75,
		["Economy"] = 725
	},
	["WEAPON_GOLFCLUB"] = {
		["Index"] = "golfclub",
		["Name"] = "Taco de Golf",
		["Repair"] = "repairkitpistol",
		["Type"] = "Armamento",
		["Durability"] = 7,
		["Weight"] = 1.65,
		["Economy"] = 975
	},
	["WEAPON_HAMMER"] = {
		["Index"] = "hammer",
		["Name"] = "Martelo",
		["Repair"] = "repairkitpistol",
		["Type"] = "Armamento",
		["Durability"] = 7,
		["Weight"] = 1.45,
		["Economy"] = 975
	},
	["WEAPON_MACHETE"] = {
		["Index"] = "machete",
		["Name"] = "Facão",
		["Repair"] = "repairkitpistol",
		["Type"] = "Armamento",
		["Durability"] = 7,
		["Weight"] = 1.35,
		["Economy"] = 975
	},
	["WEAPON_POOLCUE"] = {
		["Index"] = "poolcue",
		["Name"] = "Taco de Sinuca",
		["Repair"] = "repairkitpistol",
		["Type"] = "Armamento",
		["Durability"] = 7,
		["Weight"] = 1.25,
		["Economy"] = 975
	},
	["WEAPON_STONE_HATCHET"] = {
		["Index"] = "stonehatchet",
		["Name"] = "Machado de Pedra",
		["Repair"] = "repairkitpistol",
		["Type"] = "Armamento",
		["Durability"] = 7,
		["Weight"] = 1.55,
		["Economy"] = 975
	},
	["WEAPON_WRENCH"] = {
		["Index"] = "wrench",
		["Name"] = "Chave Inglesa",
		["Repair"] = "repairkitpistol",
		["Type"] = "Armamento",
		["Durability"] = 7,
		["Weight"] = 1.45,
		["Economy"] = 725
	},
	["WEAPON_KNUCKLE"] = {
		["Index"] = "knuckle",
		["Name"] = "Soco Inglês",
		["Repair"] = "repairkitpistol",
		["Type"] = "Armamento",
		["Durability"] = 7,
		["Weight"] = 1.15,
		["Economy"] = 975
	},
	["WEAPON_FLASHLIGHT"] = {
		["Index"] = "flashlight",
		["Name"] = "Lanterna",
		["Repair"] = "repairkitpistol",
		["Type"] = "Armamento",
		["Durability"] = 7,
		["Weight"] = 1.15,
		["Economy"] = 975
	},
	["WEAPON_NIGHTSTICK"] = {
		["Index"] = "nightstick",
		["Name"] = "Cassetete",
		["Repair"] = "repairkitpistol",
		["Type"] = "Armamento",
		["Durability"] = 7,
		["SendPolice"] = true,
		["Weight"] = 1.15,
		["Economy"] = 125
	},
	["WEAPON_PISTOL"] = {
		["Index"] = "m1911",
		["Name"] = "M1911",
		["Repair"] = "repairkitsmg",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_PISTOL_AMMO",
		["Durability"] = 15,
		["Vehicle"] = true,
		["Weight"] = 2.25,
		["Economy"] = 5750
	},
	["WEAPON_PISTOL_MK2"] = {
		["Index"] = "fiveseven",
		["Name"] = "Five Seven",
		["Repair"] = "repairkitsmg",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_PISTOL_AMMO",
		["Durability"] = 7,
		["Vehicle"] = true,
		["Weight"] = 2.75,
		["Economy"] = 6225
	},
	["WEAPON_DEAGLE"] = {
		["Index"] = "deagle",
		["Name"] = "Desert Eagle",
		["Repair"] = "repairkitsmg",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_PISTOL_AMMO",
		["Durability"] = 7,
		["Vehicle"] = true,
		["Weight"] = 2.75,
		["Economy"] = 6225
	},
    ["WEAPON_GLOCKRAJADA2"] = {
		["Index"] = "rajada",
		["Name"] = "Glock Rajada",
		["Repair"] = "repairkitsmg",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_PISTOL_AMMO",
		["Durability"] = 7,
		["Vehicle"] = true,
		["Weight"] = 2.75,
		["Economy"] = 6225
	},
    ["WEAPON_BCM4"] = {
		["Index"] = "ar15mengo",
		["Name"] = "AR15 Flamengo",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 4.25,
		["Economy"] = 13250
	},
    ["WEAPON_AKATT"] = {
		["Index"] = "ak74",
		["Name"] = "AKM",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 4.25,
		["Economy"] = 13250
	},
    ["WEAPON_G3A"] = {
		["Index"] = "sigsauer556",
		["Name"] = "G3-A",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 4.25,
		["Economy"] = 13250
	},
    ["WEAPON_MAKAROV"] = {
		["Index"] = "makarov",
		["Name"] = "Pistola Makarov",
		["Repair"] = "repairkitpistol",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_PISTOL_AMMO",
        ["Vehicle"] = true,
		["Weight"] = 4.25
	},
    ["WEAPON_AK901"] = {
		["Index"] = "AKROSA",
		["Name"] = "AK Makarov",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 4.25,
		["Economy"] = 13250
	},
	["WEAPON_COMPACTRIFLE"] = {
		["Index"] = "akcompact",
		["Name"] = "AK Compact",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 4.25,
		["Economy"] = 13250
	},
	["WEAPON_APPISTOL"] = {
		["Index"] = "appistol",
		["Name"] = "AP Pistol",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_SMG_AMMO",
		["Durability"] = 7,
		["Vehicle"] = true,
		["Weight"] = 2.75,
		["Economy"] = 6250
	},
	["WEAPON_HEAVYPISTOL"] = {
		["Index"] = "atifx45",
		["Name"] = "Heavy Pistol",
		["Repair"] = "repairkitsmg",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_PISTOL_AMMO",
		["Durability"] = 7,
		["Vehicle"] = true,
		["Weight"] = 2.75
	},
	["WEAPON_MACHINEPISTOL"] = {
		["Index"] = "tec9",
		["Name"] = "Tec-9",
		["Type"] = "Armamento",
		["Repair"] = "repairkitfuzil",
		["Ammo"] = "WEAPON_SMG_AMMO",
		["Durability"] = 7,
		["Vehicle"] = true,
		["Weight"] = 3.25,
		["Economy"] = 8250
	},
	["WEAPON_MICROSMG"] = {
		["Index"] = "uzi",
		["Name"] = "Uzi",
		["Type"] = "Armamento",
		["Repair"] = "repairkitfuzil",
		["Ammo"] = "WEAPON_SMG_AMMO",
		["Durability"] = 7,
		["Vehicle"] = true,
		["Weight"] = 4.25,
		["Economy"] = 13250
	},
	["WEAPON_FLARE"] = {
		["Index"] = "flare",
		["Name"] = "Flare",
		["Repair"] = "repairkitpistol",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["Durability"] = 6,
		["Vehicle"] = true,
		["Weight"] = 1.00,
		["Economy"] = 3250
	},
	["WEAPON_FLAREGUN"] = {
		["Index"] = "flare",
		["Name"] = "Flare",
		["Repair"] = "repairkitpistol",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["Durability"] = 6,
		["Vehicle"] = true,
		["Weight"] = 1.00,
		["Economy"] = 3250
	},

	["WEAPON_RPG"] = {
		["Index"] = "rpg",
		["Name"] = "Lança Foguete",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RPG_AMMO",
		["Durability"] = 15,
		["Vehicle"] = false,
		["Weight"] = 12.25,
		["Economy"] = 15250
	},
	["WEAPON_MINISMG"] = {
		["Index"] = "skorpionv61",
		["Name"] = "Skorpion V61",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_SMG_AMMO",
		["Durability"] = 7,
		["Vehicle"] = true,
		["Weight"] = 5.25,
		["Economy"] = 14550
	},
	["WEAPON_SNSPISTOL"] = {
		["Index"] = "amt380",
		["Name"] = "AMT 380",
		["Repair"] = "repairkitsmg",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_PISTOL_AMMO",
		["Durability"] = 30,
		["Vehicle"] = true,
		["Weight"] = 2.25,
		["Economy"] = 5750
	},
	["WEAPON_SNSPISTOL_MK2"] = {
		["Index"] = "hkp7m10",
		["Name"] = "HK P7M10",
		["Repair"] = "repairkitsmg",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_PISTOL_AMMO",
		["Durability"] = 7,
		["Vehicle"] = true,
		["Weight"] = 3.25,
		["Economy"] = 5750
	},
	["WEAPON_VINTAGEPISTOL"] = {
		["Index"] = "m1922",
		["Name"] = "M1922",
		["Repair"] = "repairkitsmg",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_M1922_AMMO",
		["Durability"] = 7,
		["Vehicle"] = true,
		["Weight"] = 3.25,
		["Economy"] = 4250
	},
	["WEAPON_PISTOL50"] = {
		["Index"] = "desert",
		["Name"] = "Desert Eagle",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_PISTOL_AMMO",
		["Durability"] = 7,
		["Vehicle"] = true,
		["Weight"] = 3.75,
		["Economy"] = 8550
	},
	["WEAPON_COMBATPISTOL"] = {
		["Index"] = "glock",
		["Name"] = "Glock",
		["Repair"] = "repairkitsmg",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_PISTOL_AMMO",
		["Durability"] = 7,
		["Vehicle"] = true,
		["Weight"] = 3.25
	},
	["WEAPON_PARAFAL"] = {
		["Index"] = "parafal",
		["Name"] = "PARA-FAL M964A1",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
	["WEAPON_FAL_VANILA"] = {
		["Index"] = "parafal",
		["Name"] = "FAL",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
	["WEAPON_GLOCK"] = {
		["Index"] = "glock",
		["Name"] = "Glock Rajada",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_SMG_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
	["WEAPON_AWRED"] = {
		["Index"] = "awred",
		["Name"] = "AWRED",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
	["WEAPON_SCARRED"] = {
		["Index"] = "scarred",
		["Name"] = "SCARRED",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
    ["WEAPON_FNFAL2"] = {
		["Index"] = "parafal2",
		["Name"] = "PARAFAL MADEIRA",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
	["WEAPON_ASSAULTRIFLE_MK2_LUX"] = {
		["Index"] = "akdeouro",
		["Name"] = "AK 47 LUX",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
	["WEAPON_FNSCAR"] = {
		["Index"] = "fnscar",
		["Name"] = "FN Scar",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
	["WEAPON_QBZ83"] = {
		["Index"] = "qbz95",
		["Name"] = "QBZ-83",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
	["WEAPON_COLTXM177"] = {
		["Index"] = "coltxm177",
		["Name"] = "Colt XM177",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
    ["WEAPON_HK_416"] = {
		["Index"] = "hk416",
		["Name"] = "HK 416",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
	["WEAPON_CARBINERIFLE"] = {
		["Index"] = "m4a1",
		["Name"] = "M4A1",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75
	},
	["WEAPON_CARBINERIFLE_MK2"] = {
		["Index"] = "m4a4",
		["Name"] = "M4A4",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 8.75,
		["Economy"] = 27550
	},
	["WEAPON_ADVANCEDRIFLE"] = {
		["Index"] = "tar21",
		["Name"] = "Tar-21",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 26550
	},
	["WEAPON_BULLPUPRIFLE"] = {
		["Index"] = "qbz95",
		["Name"] = "QBZ-95",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
	["WEAPON_BULLPUPRIFLE_MK2"] = {
		["Index"] = "l85",
		["Name"] = "L85",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
    ["WEAPON_AR15LONG"] = {
		["Index"] = "ar15",
		["Name"] = "AR-15",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
    ["WEAPON_AUGA1V2"] = {
		["Index"] = "steyraug",
		["Name"] = "Aug",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
	["WEAPON_SPECIALCARBINE"] = {
		["Index"] = "g36c",
		["Name"] = "G36C",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 8.75,
		["Economy"] = 25250
	},
	["WEAPON_SPECIALCARBINE_MK2"] = {
		["Index"] = "sigsauer556",
		["Name"] = "Sig Sauer 556",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 8.75,
		["Economy"] = 25250
	},
	["WEAPON_PUMPSHOTGUN"] = {
		["Index"] = "mossberg590",
		["Name"] = "Mossberg 590",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_SHOTGUN_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.25
	},
	["WEAPON_PUMPSHOTGUN_MK2"] = {
		["Index"] = "mossberg590a1",
		["Name"] = "Mossberg 590A1",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_SHOTGUN_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.25,
		["Economy"] = 16550
	},
	["WEAPON_MUSKET"] = {
		["Index"] = "winchester",
		["Name"] = "Winchester 1892",
		["Repair"] = "repairkitsmg",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_MUSKET_AMMO",
		["Durability"] = 7,
		["Weight"] = 6.25,
		["Economy"] = 3250
	},
	["WEAPON_SAUER"] = {
		["Index"] = "sauer101",
		["Name"] = "Sauer 101",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_MUSKET_AMMO",
		["Durability"] = 7,
		["Weight"] = 6.25,
		["Economy"] = 7225
	},
	["WEAPON_SAWNOFFSHOTGUN"] = {
		["Index"] = "mossberg500",
		["Name"] = "Mossberg 500",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_SHOTGUN_AMMO",
		["Durability"] = 7,
		["Weight"] = 5.75,
		["Economy"] = 14750
	},
	["WEAPON_SMG"] = {
		["Index"] = "mp5",
		["Name"] = "MP5",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_SMG_AMMO",
		["Durability"] = 7,
		["Weight"] = 5.25
	},
	["WEAPON_SMG_MK2"] = {
		["Index"] = "evo3",
		["Name"] = "Evo-3",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_SMG_AMMO",
		["Durability"] = 7,
		["Vehicle"] = true,
		["Weight"] = 5.25,
		["Economy"] = 16750
	},
	["WEAPON_COMBATPDW"] = {
		["Index"] = "pdw",
		["Name"] = "Sig Sauer PDW",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_SMG_AMMO",
		["Durability"] = 7,
		["Vehicle"] = true,
		["Weight"] = 5.25,
		["Economy"] = 16750
	},
	["WEAPON_TACTICALRIFLE"] = {
		["Index"] = "m16",
		["Name"] = "M16",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75
	},
	["WEAPON_HEAVYRIFLE"] = {
		["Index"] = "scarh",
		["Name"] = "Scar-H",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 27550
	},
	["WEAPON_ASSAULTRIFLE"] = {
		["Index"] = "ak103",
		["Name"] = "AK-103",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
	["WEAPON_ASSAULTRIFLE_MK2"] = {
		["Index"] = "ak74",
		["Name"] = "AK-74",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_RIFLE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
	["WEAPON_ASSAULTSMG"] = {
		["Index"] = "steyraug",
		["Name"] = "MTAR-21",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_SMG_AMMO",
		["Durability"] = 7,
		["Weight"] = 5.75,
		["Economy"] = 16750
	},
	["WEAPON_GUSENBERG"] = {
		["Index"] = "thompson",
		["Name"] = "Thompson",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_SMG_AMMO",
		["Durability"] = 7,
		["Weight"] = 6.25,
		["Economy"] = 16250
	},








	



	-- 
	-- 
	-- VERSÃO DA POLICIA
	-- 
	-- 
	["POLICE_WEAPON_GLOCK"] = {
		["Index"] = "glock",
		["Name"] = "Glock Rajada",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
	["POLICE_WEAPON_COMBATPISTOL"] = {
		["Index"] = "glock",
		["Name"] = "Glock",
		["Repair"] = "repairkitsmg",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["Durability"] = 7,
		["SendPolice"] = true,
		["Vehicle"] = true,
		["Weight"] = 3.25
	},
	["POLICE_WEAPON_PISTOL_MK2"] = {
		["Index"] = "fiveseven",
		["Name"] = "Five Seven",
		["Repair"] = "repairkitsmg",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["SendPolice"] = true,
		["Durability"] = 7,
		["Vehicle"] = true,
		["Weight"] = 2.75,
		["Economy"] = 6225
	},
	["POLICE_WEAPON_APPISTOL"] = {
		["Index"] = "appistol",
		["Name"] = "HK VP9",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["Durability"] = 7,
		["Vehicle"] = true,
		["SendPolice"] = true,
		["Weight"] = 2.75,
		["Economy"] = 6250
	},
	["POLICE_WEAPON_ASSAULTSMG"] = {
		["Index"] = "steyraug",
		["Name"] = "Steyr AUG",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["SendPolice"] = true,
		["Durability"] = 7,
		["Weight"] = 5.75,
		["Economy"] = 16750
	},
	["POLICE_WEAPON_ASSAULTSMG"] = {
		["Index"] = "steyraug",
		["Name"] = "Steyr AUG",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["SendPolice"] = true,
		["Durability"] = 7,
		["Weight"] = 5.75,
		["Economy"] = 16750
	},
	["POLICE_WEAPON_SMG"] = {
		["Index"] = "mp5",
		["Name"] = "MP5",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["SendPolice"] = true,
		["Durability"] = 7,
		["Weight"] = 5.25
	},
	["POLICE_WEAPON_SMG_MK2"] = {
		["Index"] = "evo3",
		["Name"] = "Evo-3",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["Durability"] = 7,
		["SendPolice"] = true,
		["Vehicle"] = true,
		["Weight"] = 5.25,
		["Economy"] = 16750
	},
	["POLICE_WEAPON_MACHINEPISTOL"] = {
		["Index"] = "tec9",
		["Name"] = "Tec-9",
		["Type"] = "Armamento",
		["Repair"] = "repairkitfuzil",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["SendPolice"] = true,
		["Durability"] = 7,
		["Vehicle"] = true,
		["Weight"] = 3.25,
		["Economy"] = 8250
	},
	["POLICE_WEAPON_SAWNOFFSHOTGUN"] = {
		["Index"] = "mossberg500",
		["Name"] = "Mossberg 500",
		["Repair"] = "repairkitfuzil",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["SendPolice"] = true,
		["Durability"] = 7,
		["Weight"] = 5.75,
		["Economy"] = 14750
	},
	["POLICE_WEAPON_PUMPSHOTGUN_MK2"] = {
		["Index"] = "mossberg590a1",
		["Name"] = "Mossberg 590A1",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["SendPolice"] = true,
		["Durability"] = 7,
		["Weight"] = 7.25,
		["Economy"] = 16550
	},
	["POLICE_WEAPON_SPECIALCARBINE_MK2"] = {
		["Index"] = "sigsauer556",
		["Name"] = "Sig Sauer 556",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["SendPolice"] = true,
		["Durability"] = 7,
		["Weight"] = 8.75,
		["Economy"] = 25250
	},
	["POLICE_WEAPON_FNFAL"] = {
		["Index"] = "parafal",
		["Name"] = "FN L1A1",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["Durability"] = 7,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
	["POLICE_WEAPON_TACTICALRIFLE"] = {
		["Index"] = "m16",
		["Name"] = "M16",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["SendPolice"] = true,
		["Durability"] = 7,
		["Weight"] = 7.75
	},
	["POLICE_WEAPON_CARBINERIFLE_MK2"] = {
		["Index"] = "m4a4",
		["Name"] = "M4A4",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["Durability"] = 7,
		["SendPolice"] = true,
		["Weight"] = 8.75,
		["Economy"] = 27550
	},
	["POLICE_WEAPON_ASSAULTRIFLE_MK2"] = {
		["Index"] = "ak74",
		["Name"] = "AK-74",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["Durability"] = 7,
		["SendPolice"] = true,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},
	["POLICE_WEAPON_PARAFAL"] = {
		["Index"] = "parafal",
		["Name"] = "PARA-FAL M964A1",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["Durability"] = 7,
		["SendPolice"] = true,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},

	["POLICE_WEAPON_FAL_VANILA"] = {
		["Index"] = "parafal",
		["Name"] = "FAL",
		["Repair"] = "repairkitshotgun",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_POLICE_AMMO",
		["Durability"] = 7,
		["SendPolice"] = true,
		["Weight"] = 7.75,
		["Economy"] = 25250
	},

	


	["WEAPON_PETROLCAN"] = {
		["Index"] = "gallon",
		["Name"] = "Galão",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_PETROLCAN_AMMO",
		["Weight"] = 1.25,
		["Economy"] = 375
	},
	["GADGET_PARACHUTE"] = {
		["Index"] = "parachute",
		["Name"] = "Paraquedas",
		["Description"] = "Lembrando que após <green>reconectar na cidade</green> o mesmo é removido.",
		["Type"] = "Usável",
		["Weight"] = 2.25,
		["Economy"] = 225,
		["Max"] = 2
	},
	["WEAPON_STUNGUN"] = {
		["Index"] = "stungun",
		["Name"] = "Tazer",
		["Repair"] = "repairkitsmg",
		["Type"] = "Armamento",
		["SendPolice"] = true,
		["Durability"] = 7,
		["Weight"] = 0.75,
		["Economy"] = 525
	},
	["WEAPON_RPG_AMMO"] = {
		["Index"] = "rocket",
		["Name"] = "Foguete",
		["Type"] = "Munição",
		["Weight"] = 2.25,
		["Economy"] = 725
	},
	["WEAPON_FLARE_AMMO"] = {
		["Index"] = "flare",
		["Name"] = "Flare Ammo",
		["Type"] = "Munição",
		["Weight"] = 0.05,
		["Economy"] = 2
	},
	["WEAPON_FLAREGUN_AMMO"] = {
		["Index"] = "flare",
		["Name"] = "Flare Ammo",
		["Type"] = "Munição",
		["Weight"] = 0.05,
		["Economy"] = 2
	},
	["WEAPON_NAILGUN"] = {
		["Index"] = "nailgun",
		["Name"] = "Arma de Prego",
		["Repair"] = "repairkit01",
		["Type"] = "Armamento",
		["Ammo"] = "WEAPON_NAIL_AMMO",
		["Durability"] = 7,
		["Vehicle"] = false,
		["Weight"] = 4.25,
		["Economy"] = 3250
	},
	["WEAPON_NAIL_AMMO"] = {
		["Index"] = "nails",
		["Name"] = "Pregos",
		["Type"] = "Munição",
		["Weight"] = 0.05,
		["Economy"] = 2
	},
	["WEAPON_PISTOL_AMMO"] = {
		["Index"] = "pistolammo",
		["Name"] = "Munição de Pistola",
		["Type"] = "Munição",
		["Weight"] = 0.035,
		["Economy"] = 30
	},
	["WEAPON_M1922_AMMO"] = {
		["Index"] = "pistolammo",
		["Name"] = "Munição de M1922",
		["Type"] = "Munição",
		["Weight"] = 0.035,
		["Economy"] = 30
	},
	["WEAPON_SMG_AMMO"] = {
		["Index"] = "smgammo",
		["Name"] = "Munição de Submetralhadora",
		["Type"] = "Munição",
		["Weight"] = 0.045,
		["Economy"] = 32
	},
	["WEAPON_RIFLE_AMMO"] = {
		["Index"] = "rifleammo",
		["Name"] = "Munição de Rifle",
		["Type"] = "Munição",
		["Weight"] = 0.055,
		["Economy"] = 35
	},
	["WEAPON_SHOTGUN_AMMO"] = {
		["Index"] = "shotgunammo",
		["Name"] = "Munição de Escopeta",
		["Type"] = "Munição",
		["Weight"] = 0.075,
		["Economy"] = 35
	},
	["WEAPON_POLICE_AMMO"] = {
		["Index"] = "policeammo",
		["Name"] = "Munição Policial",
		["SendPolice"] = true,
		["Type"] = "Munição",
		["Weight"] = 0.065
	},
	["WEAPON_MUSKET_AMMO"] = {
		["Index"] = "musketammo",
		["Name"] = "Munição de Mosquete",
		["Type"] = "Munição",
		["Weight"] = 0.075,
		["Economy"] = 10
	},
	["WEAPON_PETROLCAN_AMMO"] = {
		["Index"] = "fuel",
		["Name"] = "Combustível",
		["Type"] = "Munição",
		["Weight"] = 0.001,
		["Economy"] = 0
	},
	["WEAPON_BRICK"] = {
		["Index"] = "brick",
		["Name"] = "Tijolo",
		["Type"] = "Throwing",
		["Vehicle"] = true,
		["Weight"] = 0.75,
		["Economy"] = 25
	},
	["WEAPON_SNOWBALL"] = {
		["Index"] = "snowball",
		["Name"] = "Bola de Neve",
		["Type"] = "Throwing",
		["Vehicle"] = true,
		["Weight"] = 0.55,
		["Max"] = 50,
		["Economy"] = 6
	},
	["WEAPON_ACIDPACKAGE"] = {
		["Index"] = "newspaper",
		["Name"] = "Jornal",
		["Type"] = "Throwing",
		["Vehicle"] = true,
		["Weight"] = 0.35,
		["Economy"] = 6
	},
	["WEAPON_SHOES"] = {
		["Index"] = "shoes",
		["Name"] = "Tênis",
		["Type"] = "Throwing",
		["Vehicle"] = true,
		["Weight"] = 0.755,
		["Economy"] = 25
	},
	["WEAPON_PENCIL"] = {
		["Index"] = "pencil",
		["Name"] = "Lápis",
		["Repair"] = "repairkitpistol",
		["Type"] = "Armamento",
		["Durability"] = 7,
		["Weight"] = 0.755,
		["Economy"] = 15
	},
	["WEAPON_MOLOTOV"] = {
		["Index"] = "molotov",
		["Name"] = "Coquetel Molotov",
		["Type"] = "Throwing",
		["Vehicle"] = true,
		["Weight"] = 0.95,
		["Economy"] = 225,
		["Max"] = 3
	},
	-- ["WEAPON_SMOKEGRENADE"] = {
	-- 	["Index"] = "smokegrenade",
	-- 	["Name"] = "Granada de Fumaça",
	-- 	["Type"] = "Throwing",
	-- 	["Vehicle"] = true,
	-- 	["Weight"] = 0.95,
	-- 	["SendPolice"] = true,
	-- 	["Economy"] = 225,
	-- 	["Max"] = 3
	-- },
	-- ["WEAPON_SMOK2GRENADE"] = {
	-- 	["Index"] = "smok2grenade",
	-- 	["Name"] = "Granada de Fumaça",
	-- 	["Type"] = "Throwing",
	-- 	["Vehicle"] = true,
	-- 	["Weight"] = 0.95,
	-- 	["Economy"] = 225,
	-- 	["Max"] = 3
	-- },
    ["badge01"] = {
		["Index"] = "badge01",
		["Name"] = "Distintivo",
		["Type"] = "Usável",
		["Weight"] = 0.75,
		["Economy"] = 10
	},
	["analyzer"] = {
		["Index"] = "analyzer",
		["Name"] = "Kit Residual",
		["Durability"] = 5,
		["Type"] = "Usável",
		["Weight"] = 2.25,
		["Economy"] = 125
	},
	["jammer"] = {
		["Index"] = "jammer",
		["Name"] = "Jammer",
		["Durability"] = 5,
		["Type"] = "Usável",
		["Weight"] = 2.25,
		["Economy"] = 125
	},
	["pagerpolice"] = {
		["Index"] = "pager",
		["Name"] = "Pager Policial",
		["Description"] = "Usado pelo <green>Alto Escalão</green> para retirar um oficial de serviço.",
		["Durability"] = 5,
		["Type"] = "Usável",
		["Weight"] = 2.25,
		["Economy"] = 125
	},
	["leitorbiometrico"] = {
		["Index"] = "leitorbiometrico",
		["Name"] = "Leitor Biométrico",
		["Description"] = "Usado pela <blue>Alto Policia</blue> para verificar a biométria de um cidadão.",
		["Type"] = "Usável",
		["Weight"] = 0.75,
		["Economy"] = 20
	},
	["firecracker"] = {
		["Index"] = "firecracker",
		["Name"] = "Fogos de Artificio",
		["Type"] = "Usável",
		["Weight"] = 2.25,
		["Economy"] = 100
	},
	["analgesic"] = {
		["Index"] = "analgesic",
		["Name"] = "Analgésico",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 125,
		["Max"] = 6
	},
	["oxy"] = {
		["Index"] = "oxycontin",
		["Name"] = "Frasco de Oxicodona",
		["Type"] = "Usável",
        ["Durability"] = 7,
		["Weight"] = 0.25,
		["Economy"] = 30
	},
	["lsd"] = {
		["Index"] = "lsd",
		["Name"] = "Lsd",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 450
	},
	["keyboard"] = {
		["Index"] = "keyboard",
		["Name"] = "Teclado",
		["Type"] = "Comum",
		["Weight"] = 0.75,
		["Economy"] = 75
	},
	["mouse"] = {
		["Index"] = "mouse",
		["Name"] = "Mouse",
		["Type"] = "Comum",
		["Weight"] = 0.55,
		["Economy"] = 75
	},
	["silverring"] = {
		["Index"] = "silverring",
		["Name"] = "Anel de Prata",
		["Type"] = "Comum",
		["Weight"] = 0.35,
		["Economy"] = 100
	},
	["goldring"] = {
		["Index"] = "goldring",
		["Name"] = "Anel de Ouro",
		["Type"] = "Comum",
		["Weight"] = 0.45,
		["Economy"] = 125
	},
	["silvercoin"] = {
		["Index"] = "silvercoin",
		["Name"] = "Moeda de Prata",
		["Type"] = "Usável",
		["Weight"] = 0.05,
		["Economy"] = 20
	},
	["goldcoin"] = {
		["Index"] = "goldcoin",
		["Name"] = "Moeda de Ouro",
		["Type"] = "Usável",
		["Weight"] = 0.05,
		["Economy"] = 40
	},
	["watch"] = {
		["Index"] = "watch",
		["Name"] = "Relógio",
		["Type"] = "Comum",
		["Weight"] = 0.75,
		["Economy"] = 125
	},
	["shoess"] = {
		["Index"] = "shoes",
		["Name"] = "Sapatos",
		["Type"] = "Comum",
		["Weight"] = 0.75,
		["Economy"] = 125
	},
	["shoes"] = {
		["Index"] = "WEAPON_SHOES",
		["Name"] = "Sapatos",
		["Type"] = "Comum",
		["Weight"] = 0.75,
		["Economy"] = 125
	},
	["rollers"] = {
		["Index"] = "rollers",
		["Name"] = "Rollers",
		["Type"] = "Usável",
		["Weight"] = 100,
		["Economy"] = 125
	},
	["playstation"] = {
		["Index"] = "playstation",
		["Name"] = "Playstation",
		["Type"] = "Comum",
		["Weight"] = 2.25,
		["Economy"] = 75
	},
	["xbox"] = {
		["Index"] = "xbox",
		["Name"] = "Xbox",
		["Type"] = "Comum",
		["Weight"] = 2.25,
		["Economy"] = 75
	},
	["legos"] = {
		["Index"] = "legos",
		["Name"] = "Legos",
		["Type"] = "Comum",
		["Weight"] = 0.45,
		["Economy"] = 75
	},
	["ominitrix"] = {
		["Index"] = "ominitrix",
		["Name"] = "Ominitrix",
		["Type"] = "Comum",
		["Weight"] = 0.75,
		["Economy"] = 75
	},
	["bracelet"] = {
		["Index"] = "bracelet",
		["Name"] = "Bracelete",
		["Type"] = "Comum",
		["Weight"] = 0.55,
		["Economy"] = 125
	},
	["dildo"] = {
		["Index"] = "dildo",
		["Name"] = "Vibrador",
		["Type"] = "Usável",
		["Weight"] = 0.45,
		["Economy"] = 75
	},
	["dildobahamas"] = {
		["Index"] = "dildobahamas",
		["Name"] = "Vibrador",
		["Type"] = "Usável",
		["Weight"] = 0.45,
		["Economy"] = 75
	},
	["spray01"] = {
		["Index"] = "spray01",
		["Name"] = "Desodorante 24hrs",
		["Type"] = "Comum",
		["Weight"] = 0.35,
		["Economy"] = 75
	},
	["spray02"] = {
		["Index"] = "spray02",
		["Name"] = "Antisséptico",
		["Type"] = "Comum",
		["Weight"] = 0.35,
		["Economy"] = 75
	},
	["spray03"] = {
		["Index"] = "spray03",
		["Name"] = "Desodorante 48hrs",
		["Type"] = "Comum",
		["Weight"] = 0.35,
		["Economy"] = 75
	},
	["spray04"] = {
		["Index"] = "spray04",
		["Name"] = "Desodorante 72hrs",
		["Type"] = "Comum",
		["Weight"] = 0.35,
		["Economy"] = 75
	},
	["dices"] = {
		["Index"] = "dices",
		["Name"] = "Dados",
		["Type"] = "Usável",
		["Weight"] = 0.35,
		["Economy"] = 45
	},
	["dish"] = {
		["Index"] = "dish",
		["Name"] = "Prato",
		["Type"] = "Comum",
		["Weight"] = 0.55,
		["Economy"] = 75
	},
	["pan"] = {
		["Index"] = "pan",
		["Name"] = "Panela",
		["Type"] = "Usável",
		["Weight"] = 0.55,
		["Economy"] = 100
	},
	["fan"] = {
		["Index"] = "fan",
		["Name"] = "Ventilador",
		["Type"] = "Comum",
		["Weight"] = 1.15,
		["Economy"] = 75
	},
	["rimel"] = {
		["Index"] = "rimel",
		["Name"] = "Rímel",
		["Type"] = "Comum",
		["Weight"] = 0.35,
		["Economy"] = 75
	},
	["blender"] = {
		["Index"] = "blender",
		["Name"] = "Liquidificador",
		["Type"] = "Usável",
		["Weight"] = 0.75,
		["Economy"] = 75
	},
	["switch"] = {
		["Index"] = "switch",
		["Name"] = "Interruptor",
		["Type"] = "Comum",
		["Weight"] = 0.35,
		["Economy"] = 45
	},
	["horseshoe"] = {
		["Index"] = "horseshoe",
		["Name"] = "Ferradura",
		["Type"] = "Comum",
		["Weight"] = 0.45,
		["Economy"] = 75
	},
	["brush"] = {
		["Index"] = "brush",
		["Name"] = "Escova",
		["Type"] = "Comum",
		["Weight"] = 0.25,
		["Economy"] = 75
	},
	["domino"] = {
		["Index"] = "domino",
		["Name"] = "Dominó",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 45
	},
	["floppy"] = {
		["Index"] = "floppy",
		["Name"] = "Disquete",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 45
	},
	["cup"] = {
		["Index"] = "cup",
		["Name"] = "Cálice",
		["Type"] = "Comum",
		["Weight"] = 0.45,
		["Economy"] = 100
	},
	["deck"] = {
		["Index"] = "deck",
		["Name"] = "Baralho",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 75
	},
	["eraser"] = {
		["Index"] = "eraser",
		["Name"] = "Apagador",
		["Type"] = "Comum",
		["Weight"] = 0.15,
		["Economy"] = 75
	},
	["pliers"] = {
		["Index"] = "pliers",
		["Name"] = "Alicate",
		["Durability"] = 5,
		["Type"] = "Comum",
		["Weight"] = 0.75,
		["Economy"] = 55
	},
	["lampshade"] = {
		["Index"] = "lampshade",
		["Name"] = "Abajur",
		["Type"] = "Comum",
		["Weight"] = 0.75,
		["Economy"] = 75
	},
	["soap"] = {
		["Index"] = "soap",
		["Name"] = "Sabonete",
		["Type"] = "Usável",
		["Weight"] = 0.25,
		["Economy"] = 75
	},
	["slipper"] = {
		["Index"] = "slipper",
		["Name"] = "Chinelo",
		["Type"] = "Comum",
		["Weight"] = 0.35,
		["Economy"] = 75
	},
	["pendrive"] = {
		["Index"] = "pendrive",
		["Name"] = "Pendrive",
		["Type"] = "Usável",
		["Weight"] = 0.40,
	},
	["resetchar"] = {
		["Index"] = "resetchar",
		["Name"] = "Resetar Personagem",
		["Type"] = "Usável",
		["Send"] = true,
		["Weight"] = 0.0
	},
	["newchar"] = {
		["Index"] = "newchars",
		["Name"] = "+1 Slot",
		["Type"] = "Usável",
		["Send"] = true,
		["Weight"] = 0.0
	},
	["rblocklist"] = {
		["Index"] = "rblocklist",
		["Name"] = "Remover Blocklist",
		["Type"] = "Usável",
		["Send"] = true,
		["Weight"] = 0.0
	},
	["anestesia"] = {
		["Index"] = "anestesia",
		["Name"] = "Anestesia",
		["Type"] = "Usável",
		["Weight"] = 1.5
	},
	["pardeprata"] = {
		["Index"] = "pardeprata",
		["Name"] = "Par de prata",
		["Description"] = "Utilize este par de alianças para pedir sua cara metade em namoro.",
		["Type"] = "Usável",
		["Weight"] = 1.5
	},
	["aneldenoivado"] = {
		["Index"] = "aneldenoivado",
		["Name"] = "Anel de noivado",
		["Description"] = "Utilize este anel para pedir sua alma gêmea em noivado.",
		["Type"] = "Usável",
		["Weight"] = 1.5
	},
	["pardeouro"] = {
		["Index"] = "pardeouro",
		["Name"] = "Par de ouro",
		["Description"] = "Utilize este par de alianças para pedir alma gêmea em casamento.",
		["Type"] = "Usável",
		["Weight"] = 1.5
	},
	["aliancaprata"] = {
		["Index"] = "aliancaprata",
		["Name"] = "Aliança de prata",
		["Description"] = "Guarde muito bem esta aliança!",
		["Type"] = "Comum",
		["Weight"] = 1.5
	},
	["aliancaouro"] = {
		["Index"] = "aliancaouro",
		["Name"] = "Aliança de ouro",
		["Description"] = "Guarde muito bem esta aliança!",
		["Type"] = "Comum",
		["Weight"] = 1.5
	},

	-- BEBIDAS UWU CAFÉ
	["refrigeranteuwu"] = {
		["Index"] = "refrigeranteuwu",
		["Name"] = "Refrigerante",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["milkshake"] = {
		["Index"] = "milkshake",
		["Name"] = "Milkshake",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["achocolatado"] = {
		["Index"] = "achocolatado",
		["Name"] = "Achocolatado",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["cafe"] = {
		["Index"] = "cafe",
		["Name"] = "Café",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["cafetarot"] = {
		["Index"] = "cafetarot",
		["Name"] = "Café Tarot",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["sucodelaranja"] = {
		["Index"] = "sucodelaranja",
		["Name"] = "Suco de Laranja",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	-- COMIDAS UWU CAFÉ

	["gelatomiau"] = {
		["Index"] = "gelatomiau",
		["Name"] = "Gelato",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["miauzinhoquente"] = {
		["Index"] = "miauzinhoquente",
		["Name"] = "Misto Quente",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["coximiau"] = {
		["Index"] = "coximiau",
		["Name"] = "Coxinha",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["miaunuts"] = {
		["Index"] = "miaunuts",
		["Name"] = "Donuts",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["patitacake"] = {
		["Index"] = "patitacake",
		["Name"] = "Panqueca com Mel",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	-- BEBIDAS PIZZA THIS
	["sodaitaliana"] = {
		["Index"] = "sodaitaliana",
		["Name"] = "Soda italiana",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["sucodemorango"] = {
		["Index"] = "sucodemorango",
		["Name"] = "Suco de morango",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["sucodemaracuja"] = {
		["Index"] = "sucodemaracuja",
		["Name"] = "Suco de Maracujá",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["aguacomgas"] = {
		["Index"] = "aguacomgas",
		["Name"] = "Água com Gás",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	-- COMIDAS PIZZA THIS
	["lasanha"] = {
		["Index"] = "lasanha",
		["Name"] = "Lasanha",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["pizzamussarela"] = {
		["Index"] = "pizzamussarela",
		["Name"] = "Pizza Mussarela",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["pizzaportuguesa"] = {
		["Index"] = "pizzaportuguesa",
		["Name"] = "Pizza Portuguesa",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["pizzalombo"] = {
		["Index"] = "pizzalombo",
		["Name"] = "Pizza Lombo",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["pizzacalabresa"] = {
		["Index"] = "pizzacalabresa",
		["Name"] = "Pizza Calabresa",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	-- BEBIDAS VANILLA
	["aguasaborizada"] = {
		["Index"] = "aguasaborizada",
		["Name"] = "Água Saborizada",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["refrigerantevanilla"] = {
		["Index"] = "refrigerantevanilla",
		["Name"] = "Refrigerante Vanilla",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["sucodeabacaxi"] = {
		["Index"] = "sucodeabacaxi",
		["Name"] = "Suco de abacaxi",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["sucodemelancia"] = {
		["Index"] = "sucodemelancia",
		["Name"] = "Suco de Melancia",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["frozenb"] = {
		["Index"] = "frozenb",
		["Name"] = "Frozen",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	-- COMIDAS VANILLA
	["camaraoempanado"] = {
		["Index"] = "camaraoempanado",
		["Name"] = "Camarão Empanado",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["tabuadefrios"] = {
		["Index"] = "tabuadefrios",
		["Name"] = "Tábua de Frios",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["bruschetta"] = {
		["Index"] = "bruschetta",
		["Name"] = "Bruschetta",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["salame"] = {
		["Index"] = "salame",
		["Name"] = "Salame",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["pudim"] = {
		["Index"] = "pudim",
		["Name"] = "Pudim",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["crepiroca"] = {
		["Index"] = "crepiroca",
		["Name"] = "Crepiroca",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["crepepeca"] = {
		["Index"] = "crepepeca",
		["Name"] = "Crepepeca",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	
	-- BEBIDAS PARADISE
	["cocalitrao"] = {
		["Index"] = "cocalitrao",
		["Name"] = "Coca Litrão",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["aguadecoco"] = {
		["Index"] = "aguadecoco",
		["Name"] = "Água de Coco",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["caldodecana"] = {
		["Index"] = "caldodecana",
		["Name"] = "Caldo de Cana",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["icekoch"] = {
		["Index"] = "icekoch",
		["Name"] = "Ice Koch",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["suzukidrink"] = {
		["Index"] = "suzukidrink",
		["Name"] = "Suzuki Drink",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	-- BEBIDAS BAKESHOP
	["refrigerantedeuva"] = {
		["Index"] = "refrigerantedeuva",
		["Name"] = "Refrigerante de Uva",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["refrigerantebake"] = {
		["Index"] = "refrigerantebake",
		["Name"] = "Refrigerante",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["iogurtedemorango"] = {
		["Index"] = "iogurtedemorango",
		["Name"] = "Iogurte de Morango",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["frapedemorango"] = {
		["Index"] = "frapedemorango",
		["Name"] = "Frapê de Morango",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["sodademorango"] = {
		["Index"] = "sodademorango",
		["Name"] = "Soda de Morango",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	-- BEBIDAS CINESOUL
	["refrigerantecine"] = {
		["Index"] = "refrigerantecine",
		["Name"] = "Refrigerante",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["sodacine"] = {
		["Index"] = "sodacine",
		["Name"] = "Soda",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["milkshakeccine"] = {
		["Index"] = "milkshakeccine",
		["Name"] = "Milkshake de Chocolate",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["milkshakemcine"] = {
		["Index"] = "milkshakemcine",
		["Name"] = "Milkshake de Morango",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["milkshakebcine"] = {
		["Index"] = "milkshakebcine",
		["Name"] = "Milkshake de Baunilha",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	
	-- COMIDAS CINESOUL
	["pipocacine"] = {
		["Index"] = "pipocacine",
		["Name"] = "Pipoca",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["churroscine"] = {
		["Index"] = "churroscine",
		["Name"] = "Churros",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["hotdogcine"] = {
		["Index"] = "hotdogcine",
		["Name"] = "Hotdog",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["pizzacine"] = {
		["Index"] = "pizzacine",
		["Name"] = "Pizza",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["chocolatecine"] = {
		["Index"] = "chocolatecine",
		["Name"] = "Chocolate",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	-- COMIDAS BAKESHOP
	
	["picoledechocolate"] = {
		["Index"] = "picoledechocolate",
		["Name"] = "Picole de Chocolate",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["brownierosa"] = {
		["Index"] = "brownierosa",
		["Name"] = "Brownie Rosa",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["cupcakedemorango"] = {
		["Index"] = "cupcakedemorango",
		["Name"] = "Cupcake de Morango",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["sorvetedebaunilha"] = {
		["Index"] = "sorvetedebaunilha",
		["Name"] = "Sorvete de Baunilha",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["dango"] = {
		["Index"] = "dango",
		["Name"] = "Dango",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	-- Coffee Shop (novos)
	["bubbletea"] = {
		["Index"] = "bubbletea",
		["Name"] = "Bubble Tea",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["capuccino"] = {
		["Index"] = "capuccino",
		["Name"] = "Capuccino",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["chocolatequente"] = {
		["Index"] = "chocolatequente",
		["Name"] = "Chocolate Quente",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["sorvetedepretzel"] = {
		["Index"] = "sorvetedepretzel",
		["Name"] = "Sorvete de Pretzel",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["paodequeijo"] = {
		["Index"] = "paodequeijo",
		["Name"] = "Pão de Queijo",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["croissant"] = {
		["Index"] = "croissant",
		["Name"] = "Croissant",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["tortadelimao"] = {
		["Index"] = "tortadelimao",
		["Name"] = "Torta de Limão",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["pretzels"] = {
		["Index"] = "pretzels",
		["Name"] = "Pretzels",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	-- COMIDAS YUMMY

	["combopyummy"] = {
		["Index"] = "comboyummy",
		["Name"] = "Combo P Yummy",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 2.0,
	},

	["combomyummy"] = {
		["Index"] = "comboyummy",
		["Name"] = "Combo M Yummy",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 3.0,
	},

	["combogyummy"] = {
		["Index"] = "comboyummy",
		["Name"] = "Combo G Yummy",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 4.0,
	},

	["sorvetedechocolate"] = {
		["Index"] = "sorvetedechocolate",
		["Name"] = "Sorvete de Chocolate",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	["sorvetedemorango"] = {
		["Index"] = "sorvetedemorango",
		["Name"] = "Sorvete de Morango",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	["sorvetedebaunilhayummy"] = {
		["Index"] = "sorvetedebaunilhayummy",
		["Name"] = "Sorvete de Baunilha",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	
	["sorvetedementa"] = {
		["Index"] = "sorvetedementa",
		["Name"] = "Sorvete de Menta",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	["sorvetedemaracuja"] = {
		["Index"] = "sorvetedemaracuja",
		["Name"] = "Sorvete de Maracujá",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	["picoledeblueberry"] = {
		["Index"] = "picoledeblueberry",
		["Name"] = "Picolé de Blueberry",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	["picoledeuva"] = {
		["Index"] = "picoledeuva",
		["Name"] = "Picolé de Uva",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	["picoledelimao"] = {
		["Index"] = "picoledelimao",
		["Name"] = "Picolé de Limão",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	["picoledetuttifrutti"] = {
		["Index"] = "picoledetuttifrutti",
		["Name"] = "Picolé de Tutti Frutti",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	["picoledelaranja"] = {
		["Index"] = "picoledelaranja",
		["Name"] = "Picolé de Laranja",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},


	-- COMIDAS MINICHEFS
	["biscoitodemorango"] = {
		["Index"] = "biscoitodemorango",
		["Name"] = "Biscoito de Morango",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["algodaodoce"] = {
		["Index"] = "algodaodoce",
		["Name"] = "Algodão doce",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["cupcake"] = {
		["Index"] = "cupcake",
		["Name"] = "Cupcake",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["cookie"] = {
		["Index"] = "cookie",
		["Name"] = "Cookie",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["bolodechocolate"] = {
		["Index"] = "bolodechocolate",
		["Name"] = "Bolo de Chocolate",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	-- COMIDAS PARADISE
	["milhocozido"] = {
		["Index"] = "milhocozido",
		["Name"] = "Milho Cozido",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["sanduichevegano"] = {
		["Index"] = "sanduichevegano",
		["Name"] = "Sanduiche Vegano",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["pasteldecarne"] = {
		["Index"] = "pasteldecarne",
		["Name"] = "Pastel de Carne",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["saladadefrutas"] = {
		["Index"] = "saladadefrutas",
		["Name"] = "Salada de Frutas",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["feijoadadajoana"] = {
		["Index"] = "feijoadadajoana",
		["Name"] = "Feijoada da Joana",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	-- BEBIDAS CAPIVARA
	["refrigeranteborbu"] = {
		["Index"] = "refrigeranteborbu",
		["Name"] = "Borbulhinhas da Lagoa",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["capifruta"] = {
		["Index"] = "capifruta",
		["Name"] = "CapiFruta",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["tocageladinha"] = {
		["Index"] = "tocageladinha",
		["Name"] = "Toca Geladinha",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["capishake"] = {
		["Index"] = "capishake",
		["Name"] = "CapiShake",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["capink"] = {
		["Index"] = "capink",
		["Name"] = "Capink",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	-- COMIDAS CAPIVARA
	["capiburguer"] = {
		["Index"] = "capiburguer",
		["Name"] = "CapiBurguer",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["capihotdog"] = {
		["Index"] = "capihotdog",
		["Name"] = "Hot-Capi",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["aneizinhosdacapi"] = {
		["Index"] = "aneizinhosdacapi",
		["Name"] = "Anéizinhos da Capi",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["macarrons"] = {
		["Index"] = "macarrons",
		["Name"] = "Macarrons",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["capicroc"] = {
		["Index"] = "capicroc",
		["Name"] = "CapiCroc",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	-- BEBIDAS MINICHEFS
	["sucodeuva"] = {
		["Index"] = "sucodeuva",
		["Name"] = "Suco de Uva",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["nesquik"] = {
		["Index"] = "nesquik",
		["Name"] = "Nesquik",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["sucodemaca"] = {
		["Index"] = "sucodemaca",
		["Name"] = "Suco de Maçã",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["sucodemirtilo"] = {
		["Index"] = "sucodemirtilo",
		["Name"] = "Suco de Mirtilo",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["sucodefrutas"] = {
		["Index"] = "sucodefrutas",
		["Name"] = "Suco de Frutas",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	-- BEBIDAS JAMAICAN
	["sucoverde"] = {
		["Index"] = "sucoverde",
		["Name"] = "Suco verde",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["limonada"] = {
		["Index"] = "limonada",
		["Name"] = "Limonada",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["sucodemacaverde"] = {
		["Index"] = "sucodemacaverde",
		["Name"] = "Suco de maçã verde",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["sucodekiwi"] = {
		["Index"] = "sucodekiwi",
		["Name"] = "Suco de kiwi",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	-- COMIDAS JAMAICAN
	["brisadeiro"] = {
		["Index"] = "brisadeiro",
		["Name"] = "Brisadeiro",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["burguerchapado"] = {
		["Index"] = "burguerchapado",
		["Name"] = "Burguer chapado",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["nachoskush"] = {
		["Index"] = "nachoskush",
		["Name"] = "Nachos Kush",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["batata420"] = {
		["Index"] = "batata420",
		["Name"] = "Batata 4i20",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["cupcake420"] = {
		["Index"] = "cupcake420",
		["Name"] = "Cupcake",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	-- BEBIDAS COFFEE NOIR
	["expresso"] = {
		["Index"] = "expresso",
		["Name"] = "Expresso",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["chaverde"] = {
		["Index"] = "chaverde",
		["Name"] = "Chá verde",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},

	-- COMIDAS COFFEE NOIR
	["waffles"] = {
		["Index"] = "waffles",
		["Name"] = "Waffles",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["empada"] = {
		["Index"] = "empada",
		["Name"] = "Empada",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["brownie"] = {
		["Index"] = "brownie",
		["Name"] = "Brownie",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["cookies"] = {
		["Index"] = "cookies",
		["Name"] = "Cookies",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.45,
	},
	["algodaodocecoffe"] = {
		["Index"] = "algodaodocecoffe",
		["Name"] = "Algodão doce",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 0.45,
	},


	-- BEBIDAS ALCOÓLICAS
	["caipirinha"] = {
		["Index"] = "caipirinha",
		["Name"] = "Caipirinha",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.3,
	},
	["tequila"] = {
		["Index"] = "tequila",
		["Name"] = "Tequila",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.3,
	},
	["vodka"] = {
		["Index"] = "vodka3",
		["Name"] = "Vodka",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.3,
	},
	["gin"] = {
		["Index"] = "gin3",
		["Name"] = "Gin",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.3,
	},
	["whisky"] = {
		["Index"] = "whisky2",
		["Name"] = "Whisky",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.3,
	},
	["champagne"] = {
		["Index"] = "champagne",
		["Name"] = "Champagne",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.3,
	},
	["licor"] = {
		["Index"] = "licor2",
		["Name"] = "Licor",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.3,
	},
	["vinho"] = {
		["Index"] = "vinho",
		["Name"] = "Vinho",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.3,
	},
	["cerveja"] = {
		["Index"] = "cerveja",
		["Name"] = "Cerveja",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.3,
	},
	["morfine"] = {
		["Index"] = "morfine",
		["Name"] = "Morfina",
		["Type"] = "Usável",
		["Weight"] = 0.3,
	},


	-- COMBOS UWU CAFE
	["soulboxini"] = {
		["Index"] = "soulboxini",
		["Name"] = "Presente Soul",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 3.0,
	},
	["combopuwu"] = {
		["Index"] = "combopuwu",
		["Name"] = "Combo P UwU",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 2.0,
	},
	["combomuwu"] = {
		["Index"] = "combomuwu",
		["Name"] = "Combo M UwU",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 3.0,
	},
	["comboguwu"] = {
		["Index"] = "comboguwu",
		["Name"] = "Combo G UwU",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 4.0,
	},

	-- COMBOS Blesseds
	
	["combopblesseds"] = {
		["Index"] = "comboblesseds",
		["Name"] = "Combo P Blessed's",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 2.0,
	},

	["combomblesseds"] = {
		["Index"] = "comboblesseds",
		["Name"] = "Combo M Blessed's",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 3.0,
	},

	["combogblesseds"] = {
		["Index"] = "comboblesseds",
		["Name"] = "Combo G Blessed's",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 4.0,
	},

		-- COMBOS Bahamas
		["combopbahamas"] = {
			["Index"] = "combobahamas",
			["Name"] = "Combo P Bahamas",
			["Type"] = "Usável",
			["Durability"] = 2,
			["Weight"] = 2.0,
		},	
		["combombahamas"] = {
			["Index"] = "combobahamas",
			["Name"] = "Combo M Bahamas",
			["Type"] = "Usável",
			["Durability"] = 2,
			["Weight"] = 3.0,
		},

		["combogbahamas"] = {
			["Index"] = "combobahamas",
			["Name"] = "Combo G Bahamas",
			["Type"] = "Usável",
			["Durability"] = 2,
			["Weight"] = 4.0,
		},


	["pirulitopiroka"] = {
		["Index"] = "pirulitopiroka",
		["Name"] = "Pirulito de Piroka",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.35,
	},
	["pererecachocolate"] = {
		["Index"] = "pererecachocolate",
		["Name"] = "Perereca de Chocolate",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.35,
	},
	["cuscuscarne"] = {
		["Index"] = "cuscuscarne",
		["Name"] = "Cus Cus de Carne Seca",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.50,
	},
	["pirulitoaguaviva"] = {
		["Index"] = "pirulitoaguaviva",
		["Name"] = "Pirulito de Agua Viva",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.35,
	},
	["saladasalmao"] = {
		["Index"] = "saladasalmao",
		["Name"] = "Salada com Salmao",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.50,
	},
	["gelatinamorango"] = {
		["Index"] = "gelatinamorango",
		["Name"] = "Gelatina de Morango",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.40,
	},
	["corotemorango"] = {
		["Index"] = "corotemorango",
		["Name"] = "Corote de Morango",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.35,
	},
	["corotemaracuja"] = {
		["Index"] = "corotemaracuja",
		["Name"] = "Corote de Maracuja",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.35,
	},
	["vitaminafrutas"] = {
		["Index"] = "vitaminafrutas",
		["Name"] = "Vitamina de Frutas",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.40,
	},
	["ronin"] = {
		["Index"] = "ronin",
		["Name"] = "Ronin",
		["Type"] = "Usável",
		["Durability"] = 1,
		["Weight"] = 0.35,
	},

	-- COMBOS TOYKO

	["comboptokyo"] = {
		["Index"] = "combotokyo",
		["Name"] = "Combo P Tokyo",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 2.0,
	},

	["combomtokyo"] = {
		["Index"] = "combotokyo",
		["Name"] = "Combo M Tokyo",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 3.0,
	},

	["combogtokyo"] = {
		["Index"] = "combotokyo",
		["Name"] = "Combo G Tokyo",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 4.0,
	},

	-- COMBOS HOOKIES


	["combophookies"] = {
		["Index"] = "combohookies",
		["Name"] = "Combo P Hookies",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 2.0,
	},
	["combomhookies"] = {
		["Index"] = "combohookies",
		["Name"] = "Combo M Hookies",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 3.0,
	},
	["comboghookies"] = {
		["Index"] = "combohookies",
		["Name"] = "Combo G Hookies",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 4.0,
	},

	-- COMBOS COFFEE SHOP

	["combopcoffeeshop"] = {
		["Index"] = "combopcoffeeshop",
		["Name"] = "Combo P Coffeeshop",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 2.0,
	},
	["combomcoffeeshop"] = {
		["Index"] = "combopcoffeeshop",
		["Name"] = "Combo M Coffeeshop",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 3.0,
	},
	["combogcoffeeshop"] = {
		["Index"] = "combopcoffeeshop",
		["Name"] = "Combo G Coffeeshop",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 4.0,
	},
	["preacesso"] = {
		["Index"] = "preacesso",
		["Name"] = "Pré Acesso - Soul",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	
	-- COMBOS MINICHEFS
	["combopminichefs"] = {
		["Index"] = "combopminichefs",
		["Name"] = "Combo P Minichefs",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 2.0,
	},
	["combomminichefs"] = {
		["Index"] = "combomminichefs",
		["Name"] = "Combo M Minichefs",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 3.0,
	},
	["combogminichefs"] = {
		["Index"] = "combogminichefs",
		["Name"] = "Combo G Minichefs",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 4.0,
	},
	

	-- COMBOS PIZZA THIS
	["comboppizza"] = {
		["Index"] = "comboppizza",
		["Name"] = "Combo P Pizza",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 2.0,
	},
	["combompizza"] = {
		["Index"] = "combompizza",
		["Name"] = "Combo M Pizza",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 3.0,
	},
	["combogpizza"] = {
		["Index"] = "combogpizza",
		["Name"] = "Combo G Pizza",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 4.0,
	},

	-- COMBOS VANILLA
	["combopvanilla"] = {
		["Index"] = "combopvanilla",
		["Name"] = "Combo P Vanilla",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 2.0,
	},
	["combomvanilla"] = {
		["Index"] = "combomvanilla",
		["Name"] = "Combo M Vanilla",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 3.0,
	},
	["combogvanilla"] = {
		["Index"] = "combogvanilla",
		["Name"] = "Combo G Vanilla",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 4.0,
	},

	-- COMBOS PARADISE
	["combopparadise"] = {
		["Index"] = "combopparadise",
		["Name"] = "Combo P Paradise",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 2.0,
	},
	["combomparadise"] = {
		["Index"] = "combomparadise",
		["Name"] = "Combo M Paradise",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 3.0,
	},
	["combogparadise"] = {
		["Index"] = "combogparadise",
		["Name"] = "Combo G Paradise",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 4.0,
	},
	["boxhpsul"] = {
		["Index"] = "boxhps",
		["Name"] = "Box HP Sul",
		["Type"] = "Usável",
		["Weight"] = 3.0,
	},
	["boxmylittlepony"] = {
		["Index"] = "boxhps",
		["Name"] = "Box My Little Pony",
		["Type"] = "Usável",
		["Weight"] = 3.0,
	},
	-- COMBOS JAMAICAN
	["combopjamaican"] = {
		["Index"] = "combopjamaican",
		["Name"] = "Combo P Jamaican",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 2.0,
	},
	["combomjamaican"] = {
		["Index"] = "combomjamaican",
		["Name"] = "Combo M Jamaican",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 3.0,
	},
	["combogjamaican"] = {
		["Index"] = "combogjamaican",
		["Name"] = "Combo G Jamaican",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 4.0,
	},

	-- COMBOS COFFEE NOIR
	["combopcoffee"] = {
		["Index"] = "combopcoffee",
		["Name"] = "Combo P Coffee",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 2.0,
	},
	["combomcoffee"] = {
		["Index"] = "combomcoffee",
		["Name"] = "Combo M Coffee",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 3.0,
	},
	["combogcoffee"] = {
		["Index"] = "combogcoffee",
		["Name"] = "Combo G Coffee",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 4.0,
	},
	
	-- COMBOS CINE
	["combopcine"] = {
		["Index"] = "combopcine",
		["Name"] = "Combo P Cinesoul",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 2.0,
	},
	["combomcine"] = {
		["Index"] = "combomcine",
		["Name"] = "Combo M Cinesoul",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 3.0,
	},
	["combogcine"] = {
		["Index"] = "combogcine",
		["Name"] = "Combo G Cinesoul",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 4.0,
	},

	-- CLUBINHO
	["acucar"] = {
		["Index"] = "acucar",
		["Name"] = "Açucar",
		["Type"] = "Usável",
		["Weight"] = 0.02,
	},
	["palito"] = {
		["Index"] = "palito",
		["Name"] = "Palito",
		["Type"] = "Usável",
		["Weight"] = 0.02,
	},
	["mamadeira"] = {
		["Index"] = "mamadeira",
		["Name"] = "Mamadeira",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 0.3,
	},
	["mamadeiravazia"] = {
		["Index"] = "mamadeiravazia",
		["Name"] = "Mamadeira Vazia",
		["Type"] = "Usável",
		["Weight"] = 0.3,
	},
	["pirulito"] = {
		["Index"] = "pirulito",
		["Name"] = "Pirulito",
		["Type"] = "Usável",
		["Durability"] = 3,
		["Weight"] = 0.20,
	},
	["copo"] = {
		["Index"] = "copo",
		["Name"] = "Copo",
		["Type"] = "Usável",
		["Weight"] = 0.3,
	},
	["leite"] = {
		["Index"] = "leite",
		["Name"] = "Leite",
		["Type"] = "Usável",
		["Durability"] = 2,
		["Weight"] = 0.3,
	},

	
	["boxuwu"] = {
		["Index"] = "boxuwu",
		["Name"] = "Box Universo Sanrio",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxrepo"] = {
		["Index"] = "boxtokyocafe",
		["Name"] = "Box Repo",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	
	["boxwinxclub"] = {
		["Index"] = "boxlooneytunes",
		["Name"] = "Box Winx Club",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	
	["boxmonsterhigh"] = {
		["Index"] = "boxlooneytunes",
		["Name"] = "Box Monster High",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	
	["boxsuperheroes"] = {
		["Index"] = "boxlooneytunes",
		["Name"] = "Box Heróis",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["bundlestranger"] = {
        ["Index"] = "bundlestranger",
        ["Name"] = "Bundle Stranger Things",
        ["Type"] = "Usável",
        ["Weight"] = 2.0,
	},

	["bundleval"] = {
		["Index"] = "bundleval",
		["Name"] = "Bundle Valentines",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["bundleangels"] = {
		["Index"] = "bundleangels",
		["Name"] = "Bundle Angel",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["bundledevil"] = {
		["Index"] = "bundledevil",
		["Name"] = "Bundle Devil",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["bundlesp"] = {
		["Index"] = "bundlesp",
		["Name"] = "Bundle Sagrado Profano",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["bundlerio"] = {
		["Index"] = "bundlerio",
		["Name"] = "Bundle Rio",
		["Type"] = "Usável",
		["Weight"] = 2.0,
},

	["bundlefadas"] = {
			["Index"] = "bundlefadas",
			["Name"] = "Bundle Fadas",
			["Type"] = "Usável",
			["Weight"] = 2.0,
	},	
	
	["boxfadas"] = {
		["Index"] = "bundlefadas",
		["Name"] = "Box Fadas",
		["Type"] = "Usável",
		["Weight"] = 2.0,
},

["bundledragoes"] = {
	["Index"] = "bundledragoes",
	["Name"] = "Bundle Dragões",
	["Type"] = "Usável",
	["Weight"] = 2.0,
},	

["boxdragoes"] = {
	["Index"] = "bundledragoes",
	["Name"] = "Box Dragões",
	["Type"] = "Usável",
	["Weight"] = 2.0,
},	


	["bundlebobesponja"] = {
        ["Index"] = "bundlebobesponja",
        ["Name"] = "Bundle Bob Esponja",
        ["Type"] = "Usável",
        ["Weight"] = 2.0,
    },

	["bundlefnaf"] = {
			["Index"] = "bundlefnaf",
			["Name"] = "Bundle FNAF",
			["Type"] = "Usável",
			["Weight"] = 2.0,
	},
    
	["boxstranger"] = {
			["Index"] = "boxstranger",
			["Name"] = "Box Stranger Things",
			["Type"] = "Usável",
			["Weight"] = 2.0,
	},

	["boxvalorant"] = {
        ["Index"] = "boxvalorant",
        ["Name"] = "Box Valorant",
        ["Type"] = "Usável",
        ["Weight"] = 2.0,
    },

	["boxvingadores"] = {
        ["Index"] = "boxjornal",
        ["Name"] = "Box Vingadores",
        ["Type"] = "Usável",
        ["Weight"] = 2.0,
    },

	["boxmeninassuperpoderosas"] = {
		["Index"] = "boxmeninassuperpoderosas",
		["Name"] = "Box Meninas Super Poderosas",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxlol"] = {
		["Index"] = "boxminichefs",
		["Name"] = "Box LOL",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxpacman"] = {
        ["Index"] = "boxpatos",
        ["Name"] = "Box Pac Man",
        ["Type"] = "Usável",
        ["Weight"] = 2.0,
    },

    ["boxbobesponja"] = {
        ["Index"] = "boxbobesponja",
        ["Name"] = "Box Bob Esponja",
        ["Type"] = "Usável",
        ["Weight"] = 2.0,
    },

	["boxhellokitty"] = {
        ["Index"] = "boxhellokitty",
        ["Name"] = "Box Hello Kitty",
        ["Type"] = "Usável",
        ["Weight"] = 2.0,
    },

	["boxnaruto"] = {
        ["Index"] = "boxhookies",
        ["Name"] = "Box Naruto",
        ["Type"] = "Usável",
        ["Weight"] = 2.0,
    },

	["boxrio"] = {
		["Index"] = "boxrio",
		["Name"] = "Box Rio",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxsp"] = {
		["Index"] = "boxsp",
		["Name"] = "Box Sagrado Profano",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	["boxpuccaegaru"] = {
		["Index"] = "boxtokyo",
		["Name"] = "Box Pucca e Garu",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	["boxcomotreinarseudragao"] = {
		["Index"] = "boxminichefs",
		["Name"] = "Box Treinar Seu Dragão",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	["boxdiabinhos"] = {
		["Index"] = "boxvanilla",
		["Name"] = "Box Diabinhos",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	["boxhazbinhotel"] = {
		["Index"] = "boxvanilla",
		["Name"] = "Box Hazbin Hotel",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	["boxscoobydoo"] = {
		["Index"] = "boxcoffeeshop",
		["Name"] = "Box Scooby Doo",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	["boxcoelhinhos"] = {
		["Index"] = "boxcoffeeshop",
		["Name"] = "Box Coelhinhos",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	["boxscoobyloo"] = {
		["Index"] = "boxcoffeeshop",
		["Name"] = "Box Scooby Doo",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	["boxsimpsions"] = {
		["Index"] = "boxminichefs",
		["Name"] = "Box Simpsons",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	["boxsnoopy"] = {
		["Index"] = "boxminichefs",
		["Name"] = "Box Turma do Snoopy",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	["boxdivertidamente"] = {
		["Index"] = "boxhookies",
		["Name"] = "Box Divertidamente",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	["boxnemo"] = {
		["Index"] = "boxblesseds",
		["Name"] = "Box Procurando o Nemo",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	["boxby"] = {
		["Index"] = "boxby",
		["Name"] = "Box Backyardigans",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	["boxbahamas"] = {
		["Index"] = "boxbahamas",
		["Name"] = "Box Bahamas",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	["boxvogais"] = {
		["Index"] = "boxvogais",
		["Name"] = "Box Vogais",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	["boxjornal"] = {
		["Index"] = "boxjornal",
		["Name"] = "Box Jornal",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxgrinch"] = {
		["Index"] = "boxgrinch",
		["Name"] = "Box Grinch",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["spitz"] = {
		["Index"] = "spitz",
		["Name"] = "Spitz",
		["Description"] = "Use o item para resgatar a pelucia do Spitz.",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["chowchow"] = {
		["Index"] = "chowchow",
		["Name"] = "Chow Chow",
		["Description"] = "Use o item para resgatar a pelucia do Chow Chow.",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["pugg"] = {
		["Index"] = "pugg",
		["Name"] = "Pug",
		["Description"] = "Use o item para resgatar a pelucia do Pug",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["huskyy"] = {
		["Index"] = "huskyy",
		["Name"] = "Husky",
		["Description"] = "Use o item para resgatar a pelucia do Husky",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["sharpei"] = {
		["Index"] = "sharpei",
		["Name"] = "Sharpei",
		["Description"] = "Use o item para resgatar a pelucia do Sharpei",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["freddy"] = {
		["Index"] = "freddy",
		["Name"] = "Freddy",
		["Description"] = "Use o item para resgatar a pelucia do Freddy.",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["roxy"] = {
		["Index"] = "roxy",
		["Name"] = "Roxy",
		["Description"] = "Use o item para resgatar a pelucia do Roxy.",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["monty"] = {
		["Index"] = "Monty",
		["Name"] = "Monty",
		["Description"] = "Use o item para resgatar a pelucia do Monty",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["chica"] = {
		["Index"] = "Chica",
		["Name"] = "Chica",
		["Description"] = "Use o item para resgatar a pelucia da Chica",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["baby"] = {
		["Index"] = "baby",
		["Name"] = "Baby Dragão Roxo",
		["Description"] = "Use o item para resgatar a pelucia do Baby Dragão Roxo",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["baby2"] = {
		["Index"] = "baby2",
		["Name"] = "Baby Dragão Azul",
		["Description"] = "Use o item para resgatar a pelucia do Baby Dragão Azul",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["baby3"] = {
		["Index"] = "baby3",
		["Name"] = "Baby Dragão Rosa",
		["Description"] = "Use o item para resgatar a pelucia do Baby Dragão Rosa",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["baby4"] = {
		["Index"] = "baby4",
		["Name"] = "Baby Dragão Verde",
		["Description"] = "Use o item para resgatar a pelucia do Baby Dragão Verde",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["baby5"] = {
		["Index"] = "baby5",
		["Name"] = "Baby Dragão Laranja",
		["Description"] = "Use o item para resgatar a pelucia do Baby Dragão Laranja",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["baby6"] = {
		["Index"] = "baby6",
		["Name"] = "Baby Dragão Preto",
		["Description"] = "Use o item para resgatar a pelucia do Baby Dragão Preto",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["pixie"] = {
		["Index"] = "pixie",
		["Name"] = "Pixie Fairy Rosa",
		["Description"] = "Use o item para resgatar a pelucia do Pixie Fairy Rosa",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["pixie2"] = {
		["Index"] = "pixie2",
		["Name"] = "Pixie Fairy Roxo",
		["Description"] = "Use o item para resgatar a pelucia do Pixie Fairy Roxo",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["pixie3"] = {
		["Index"] = "pixie3",
		["Name"] = "Pixie Fairy Roxo Claro",
		["Description"] = "Use o item para resgatar a pelucia do Pixie Fairy Roxo Claro",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["pixie4"] = {
		["Index"] = "pixie4",
		["Name"] = "Pixie Fairy Laranja",
		["Description"] = "Use o item para resgatar a pelucia do Pixie Fairy Laranja",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["pixie5"] = {
		["Index"] = "pixie5",
		["Name"] = "Pixie Fairy Verde",
		["Description"] = "Use o item para resgatar a pelucia do Pixie Fairy Verde",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["pixie6"] = {
		["Index"] = "pixie6",
		["Name"] = "Pixie Fairy Amarelo",
		["Description"] = "Use o item para resgatar a pelucia do Pixie Fairy Amarelo",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["gatosiames"] = {
		["Index"] = "gatosiames",
		["Name"] = "Gato Siames",
		["Description"] = "Use o item para resgatar a pelucia do Gato Siamês",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["gatobranco"] = {
		["Index"] = "gatobranco",
		["Name"] = "Gato Branco",
		["Description"] = "Use o item para resgatar a pelucia do Gato Branco",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["gatopreto"] = {
		["Index"] = "gatopreto",
		["Name"] = "Gato Preto",
		["Description"] = "Use o item para resgatar a pelucia do Gato Preto",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["gatolaranja"] = {
		["Index"] = "gatolaranja",
		["Name"] = "Gato Laranja",
		["Description"] = "Use o item para resgatar a pelucia do Gato Laranja",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["gatorajado"] = {
		["Index"] = "gatorajado",
		["Name"] = "Gato Rajado",
		["Description"] = "Use o item para resgatar a pelucia do Gato Rajado",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},


    ["labubu_alorny"] = {
		["Index"] = "labubu_alorny",
		["Name"] = "Labubu Alorny",
		["Description"] = "Use o item para resgatar a pelucia do Labubu Alorny",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

    ["labubu_juliana"] = {
		["Index"] = "labubu_juliana",
		["Name"] = "Labubu Juliana",
		["Description"] = "Use o item para resgatar a pelucia do Labubu Juliana",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},


    ["urso_espinhoso"] = {
		["Index"] = "urso_espinhoso",
		["Name"] = "Urso Espinhoso",
		["Description"] = "Use o item para resgatar a pelucia do Urso Espinhoso",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

    ["coelho_ombro"] = {
		["Index"] = "coelho_ombro",
		["Name"] = "Coelho Ombro",
		["Description"] = "Use o item para resgatar a pelucia do Coelho Ombro",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

    ["torat_labubu"] = {
        ["Index"] = "torat_labubu",
        ["Name"] = "Torat Labubu",
        ["Description"] = "Use o item para resgatar a pelucia do Torat Labubu",
        ["Type"] = "Usável",
        ["Weight"] = 1.0,
    },



	
	["globoazza"] = {
		["Index"] = "globoazza",
		["Name"] = "Globo AZZA",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},

	["boxnatal"] = {
		["Index"] = "boxnatal",
		["Name"] = "Box Natal",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	
	["boxcarros"] = {
		["Index"] = "boxmecn",
		["Name"] = "Box Carros",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxcartoon"] = {
		["Index"] = "boxmecn",
		["Name"] = "Box Cartoon",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxhoradeaventura"] = {
		["Index"] = "boxmecn",
		["Name"] = "Box Horas de Aventura",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxhorror"] = {
		["Index"] = "boxmecn",
		["Name"] = "Box Horror",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},


	["boxmecsul"] = {
		["Index"] = "boxmecs",
		["Name"] = "Box Mec Sul",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxmecsul2"] = {
		["Index"] = "boxmecs",
		["Name"] = "Box Mec Sul 2",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["piscapisca"] = {
		["Index"] = "piscapisca",
		["Name"] = "Pisca Pisca",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	
	["treno"] = {
		["Index"] = "treno",
		["Name"] = "Trenó",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	
	["noel"] = {
		["Index"] = "noel",
		["Name"] = "Noel Dançarino",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxcapivara"] = {
		["Index"] = "boxcapivara",
		["Name"] = "Box Capivaras",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	
	["boxlabubu"] = {
		["Index"] = "boxyummy",
		["Name"] = "Box Labubu",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxchaves"] = {
		["Index"] = "boxyummy",
		["Name"] = "Box Chaves",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},


    ["boxcdz"] = {
		["Index"] = "boxyummy",
		["Name"] = "Os Cavaleiros do Zodíaco",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},


	["boxquartetofantastico"] = {
		["Index"] = "boxyummy",
		["Name"] = "Box Quarteto Fantástico",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	
	["boxstitch"] = {
		["Index"] = "boxstitch",
		["Name"] = "Box Stitch",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxshrek"] = {
		["Index"] = "boxshrek",
		["Name"] = "Box Shrek",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	
	["boxbrainrots"] = {
		["Index"] = "boxbrainrots",
		["Name"] = "Box Brainrots",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	
	["boxlooneytunes"] = {
		["Index"] = "boxlooneytunes",
		["Name"] = "Box Looney Tunes",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	
	["boxpatos"] = {
		["Index"] = "boxpatos",
		["Name"] = "Box Patos de Natal",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxmonstrossa"] = {
		["Index"] = "boxminichefs",
		["Name"] = "Box Monstros S.A",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxursinhos"] = {
		["Index"] = "boxcoffeeshop",
		["Name"] = "Box Ursinhos Carinhosos",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxsonic"] = {
		["Index"] = "boxcoffeeshop",
		["Name"] = "Box Sonic",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxdragonball"] = {
		["Index"] = "boxhookies",
		["Name"] = "Box Dragon Ball",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxmario"] = {
		["Index"] = "boxhookies",
		["Name"] = "Box Mario",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxjujutsukaisen"] = {
		["Index"] = "boxhookies",
		["Name"] = "Box Jujutsu Kaisen",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxminecraft"] = {
		["Index"] = "boxhookies",
		["Name"] = "Box Minecraft",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxonepiece"] = {
		["Index"] = "boxhookies",
		["Name"] = "Box One Piece",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},



	["boxphineasferb"] = {
		["Index"] = "boxcoffeeshop",
		["Name"] = "Box Phineas e Ferb",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	
	["boxpokemon"] = {
		["Index"] = "boxminichefs",
		["Name"] = "Box Pokémon",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	
	["boxharrypotter"] = {
		["Index"] = "boxminichefs",
		["Name"] = "Box Harry Potter",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

    ["boxjoventitas"] = {
		["Index"] = "boxhookies",
		["Name"] = "Box Jovem Titãs",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxsupernatural"] = {
		["Index"] = "boxminichefs",
		["Name"] = "Box Supernatural",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxpatrulhacaninina"] = {
		["Index"] = "boxbombeiros",
		["Name"] = "Box Patrulha Caninina",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},

	["boxdemonslayer"] = {
		["Index"] = "boxbahamas",
		["Name"] = "Box Demon Slayer",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	
	-- ["resetcharhp"] = {
	-- 	["Index"] = "resetcharhp",
	-- 	["Name"] = "Plástica",
	-- 	["Type"] = "Usável",
	-- 	["Weight"] = 5.0,
	-- },
	["resetcharhp1"] = {
		["Index"] = "resetcharhp1",
		["Name"] = "Cirurgia",
		["Type"] = "Usável",
		["Weight"] = 5.0,
	},
	["ultrassom"] = {
		["Index"] = "ultrassom",
		["Name"] = "Ultrassom",
		["Type"] = "Usável",
		["Weight"] = 0.1,
	},
	["testedegravidez"] = {
		["Index"] = "testedegravidez",
		["Name"] = "Teste de Gravidez",
		["Type"] = "Usável",
		["Durability"] = 7,
		["Weight"] = 0.3,
	},
	["testedegravidezp"] = {
		["Index"] = "testedegravidezp",
		["Name"] = "Teste de Gravidez Positivo",
		["Type"] = "Usável",
		["Weight"] = 0.3,
	},
	["testedegravidezn"] = {
		["Index"] = "testedegravidezn",
		["Name"] = "Teste de Gravidez Negativo",
		["Type"] = "Usável",
		["Weight"] = 0.3,
	},
	["betahcg"] = {
		["Index"] = "betahcg",
		["Name"] = "Exame Beta HCG",
		["Type"] = "Usável",
		["Weight"] = 0.3,
	},

	["credential"] = {
		["Index"] = "credential",
		["Name"] = "Ticket de Corrida",
		["Type"] = "Comum",
		["Weight"] = 0.85,
		["Economy"] = 3150
	},

	["sacopreto"] = {
		["Index"] = "sacopreto",
		["Name"] = "Saco Preto",
		["Type"] = "Comum",
		["Weight"] = 7.25,
		["Economy"] = 3150
	},

	["DarkSoul"] = {
		["Index"] = "darksoul",
		["Name"] = "Dark Coin",
		["Type"] = "Comum",
		["Weight"] = 0.0,
	},

	["camisinha"] = {
		["Index"] = "camisinha",
		["Name"] = "Camisinha",
		["Type"] = "Comum",
		["Weight"] = 0.01,
		["Economy"] = 45
	},
	["estrelinha"] = {
		["Index"] = "estrelinha",
		["Name"] = "Estrelinha",
		["Type"] = "Comum",
		["Weight"] = 0.0,
		["Economy"] = 45
	},
	["anticoncepcional"] = {
		["Index"] = "anticoncepcional",
		["Name"] = "Anticoncepcional",
		["Type"] = "Comum",
		["Weight"] = 0.01,
		["Economy"] = 45
	},
	["dopamina"] = {
		["Index"] = "dopamina",
		["Name"] = "dopamina",
		["Type"] = "Comum",
		["Weight"] = 0.01,
		["Economy"] = 500
	},
	["amoxicilina"] = {
		["Index"] = "amoxicilina",
		["Name"] = "Amoxicilina",
		["Type"] = "Comum",
		["Weight"] = 0.01,
		["Economy"] = 45
	},
	["midazolam"] = {
		["Index"] = "midazolam",
		["Name"] = "Midazolam",
		["Type"] = "Comum",
		["Weight"] = 0.01,
		["Economy"] = 45
	},
	["salbutamol"] = {
		["Index"] = "salbutamol",
		["Name"] = "Salbutamol",
		["Type"] = "Comum",
		["Weight"] = 0.01,
		["Economy"] = 45
	},
	["dicoflenaco"] = {
		["Index"] = "dicoflenaco",
		["Name"] = "Dicoflenaco",
		["Type"] = "Comum",
		["Weight"] = 0.01,
		["Economy"] = 45
	},
	["dipirona"] = {
		["Index"] = "dipirona",
		["Name"] = "Dipirona",
		["Type"] = "Comum",
		["Weight"] = 0.01,
		["Economy"] = 45
	},
	["Midazolam"] = {
		["Index"] = "midazolam",
		["Name"] = "Midazolam",
		["Type"] = "Comum",
		["Weight"] = 0.01,
		["Economy"] = 45
	},
	["flanela"] = {
		["Index"] = "flanela",
		["Name"] = "Flanela",
		["Type"] = "Usável",
		["Weight"] = 0.01,
		["Economy"] = 250
	},
	["tabletcorrida"] = {
		["Index"] = "tabletcorrida",
		["Name"] = "Tablet",
		["Type"] = "Comum",
		["Durability"] = 15,
		["Weight"] = 1.5,
		["Economy"] = 3150
	},
	["radar"] = {
		["Index"] = "radar",
		["Name"] = "Radar",
		["Type"] = "Comum",
		["Durability"] = 5,
		["Weight"] = 0.85,
		["Economy"] = 3150
	},
	["smokegrenade"] = {
		["Index"] = "smokegrenade",
		["Name"] = "Granada de fumaça",
		["Type"] = "Usável",
		["Vehicle"] = true,
		["Weight"] = 0.95,
		["Economy"] = 225,
		["Max"] = 3
	},
	["kitpolicial"] = {
		["Index"] = "kitpolicial",
		["Name"] = "Kit Policial",
		["Type"] = "Comum",
		["Durability"] = 1,
		["Weight"] = 0.85,
		["Economy"] = 3150,
		["Max"] = 1
	},
	["kittatico"] = {
		["Index"] = "kitpolicial",
		["Name"] = "Kit Tatico",
		["Type"] = "Comum",
		["Durability"] = 1,
		["Weight"] = 0.85,
		["Economy"] = 3150,
		["Max"] = 1
	},
	["bolsadesangue"] = {
		["Index"] = "bolsadesangue",
		["Name"] = "Bolsa de Sangue",
		["Type"] = "Usável",
		["Weight"] = 0.55,
		["Economy"] = 20
	},
	["bananaboat"] = {
		["Index"] = "banana",
		["Name"] = "Boia Banana",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 500
	},
	["inflatable"] = {
		["Index"] = "inflatable",
		["Name"] = "Boia Inflável",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 500
	},
	["parasailing"] = {
		["Index"] = "parasailing",
		["Name"] = "Parasailing",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 1000
	},
	["ski"] = {
		["Index"] = "ski",
		["Name"] = "Ski Aquático",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 800
	},
	["circle"] = {
		["Index"] = "circle",
		["Name"] = "Boia Circular",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 500
	},
	["bed1"] = {
		["Index"] = "bed1",
		["Name"] = "Espreguiçadeira Tipo 1",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 300
	},
	["bed2"] = {
		["Index"] = "bed2",
		["Name"] = "Espreguiçadeira Tipo 2",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 300
	},
	["bed3"] = {
		["Index"] = "bed3",
		["Name"] = "Espreguiçadeira Tipo 3",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 300
	},
	["bed4"] = {
		["Index"] = "bed4",
		["Name"] = "Espreguiçadeira Tipo 4",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 400
	},
	["spotlight1"] = {
		["Index"] = "spotlight-padrao2",
		["Name"] = "Spotlight 1",
		["Type"] = "Usável",
		["Durability"] = 3,
		["Weight"] = 1.0,
		["Economy"] = 400
	},
	["spotlight2"] = {
		["Index"] = "spotlight-padrao1",
		["Name"] = "Spotlight 2",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 400
	},
	["spotlightbranco"] = {
		["Index"] = "spotlight-branca",
		["Name"] = "Spotlight — branco",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 400
	},
	["spotlightamarelo"] = {
		["Index"] = "spotlight-amarela",
		["Name"] = "Spotlight — amarelo",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 400
	},
	["spotlightlaranja"] = {
		["Index"] = "spotlight-laranja",
		["Name"] = "Spotlight — laranja",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 400
	},
	["spotlightrosa"] = {
		["Index"] = "spotlight-rosa",
		["Name"] = "Spotlight — rosa",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 400
	},
	["spotlightroxo"] = {
		["Index"] = "spotlight-roxa",
		["Name"] = "Spotlight — roxo",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 400
	},
	["spotlightvermelho"] = {
		["Index"] = "spotlight-vermelha",
		["Name"] = "Spotlight — vermelho",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 400
	},
	["spotlightazul"] = {
		["Index"] = "spotlight-azul",
		["Name"] = "Spotlight — azul",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 400
	},
	["spotlightverde"] = {
		["Index"] = "spotlight-verde",
		["Name"] = "Spotlight — verde",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 400
	},
	["tubelightbranco"] = {
		["Index"] = "tubelight-branca",
		["Name"] = "Tubelight — branco",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 400
	},
	["tubelightamarelo"] = {
		["Index"] = "tubelight-amarela",
		["Name"] = "Tubelight — amarelo",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 400
	},
	["tubelightlaranja"] = {
		["Index"] = "tubelight-laranja",
		["Name"] = "Tubelight — laranja",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 400
	},
	["tubelightrosa"] = {
		["Index"] = "tubelight-rosa",
		["Name"] = "Tubelight — rosa",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 400
	},
	["tubelightroxo"] = {
		["Index"] = "tubelight-roxa",
		["Name"] = "Tubelight — roxo",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 400
	},
	["tubelightvermelho"] = {
		["Index"] = "tubelight-vermelha",
		["Name"] = "Tubelight — vermelho",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 400
	},
	["tubelightazul"] = {
		["Index"] = "tubelight-azul",
		["Name"] = "Tubelight — azul",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 400
	},
	["tubelightverde"] = {
		["Index"] = "tubelight-verde",
		["Name"] = "Tubelight — verde",
		["Type"] = "Usável",
		["Weight"] = 1.0,
		["Economy"] = 400
	},
	["ghostscan"] = {
		["Index"] = "ghostscan",
		["Name"] = "Ghost Scanner",
		["Type"] = "Usável",
		["Durability"] = 15,
		["Weight"] = 0.5,
		["Economy"] = 400
	},
	["uno"] = {
		["Index"] = "uno",
		["Name"] = "Jogo de cartas Uno",
		["Type"] = "Usável",
		["Durability"] = 7,
		["Max"] = 1,
		["Weight"] = 0.5,
		["Description"] = "Um jogo de cartas UNO para jogar com amigos"
	},
	["caixademunicao"] = {
		["Index"] = "caixademunicao",
		["Name"] = "Caixa de Munição",
		["Type"] = "Usável",
		["Weight"] = 2.0,
	},
	["dronepolicial"] = {
		["Index"] = "dronepolicial",
		["Name"] = "Drone",
		["Description"] = "Drone para monitorar a cidade.",
		["Type"] = "Usável",
		["Weight"] = 1.5,
		["Economy"] = 1000
	},
	["ingresso"] = {
		["Index"] = "ingresso",
		["Name"] = "Ingresso",
		["Description"] = "Ingresso para entrar no evento.",
		["Type"] = "Comum",
		["Weight"] = 0.1,
	},
	["ingressobahamas"] = {
		["Index"] = "ingressobahamas",
		["Name"] = "Ingresso Bahamas",
		["Description"] = "Ingresso para entrar no Bahamas.",
		["Type"] = "Comum",
		["Weight"] = 0.1,
	},
	["pano"] = {
		["Index"] = "pano",
		["Name"] = "Pano",
		["Description"] = "Pano",
		["Type"] = "Comum",
		["Weight"] = 0.02,
	},
	["pano2"] = {
		["Index"] = "pano",
		["Name"] = "Pano",
		["Description"] = "Pano",
		["Type"] = "Comum",
		["Weight"] = 0.15,
	},
	["cola"] = {
		["Index"] = "cola",
		["Name"] = "Cola",
		["Description"] = "Cola",
		["Type"] = "Comum",
		["Weight"] = 0.02,
	},
	["sucata"] = {
		["Index"] = "sucata",
		["Name"] = "Sucata",
		["Description"] = "Sucata",
		["Type"] = "Comum",
		["Weight"] = 0.3,
	},
	["bilhetecomum"] = {
		["Index"] = "bilhetecomum",
		["Name"] = "Bilhete Comum",
		["Description"] = "Bilhete Comum",
		["Type"] = "Comum",
		["Weight"] = 0.3,
	},
	["bilheteraro"] = {
		["Index"] = "bilheteraro",
		["Name"] = "Bilhete Raro",
		["Description"] = "Bilhete Raro",
		["Type"] = "Comum",
		["Weight"] = 0.3,
	},
	["bilheteepico"] = {
		["Index"] = "bilheteepico",
		["Name"] = "Bilhete Epico",
		["Description"] = "Bilhete Epico",
		["Type"] = "Comum",
		["Weight"] = 0.3,
	},
	["bilhetelendario"] = {
		["Index"] = "bilhetelendario",
		["Name"] = "Bilhete Lendário",
		["Description"] = "Bilhete Lendário",
		["Type"] = "Comum",
		["Weight"] = 0.3,
	},
	["pacotedefraldas"] = {
		["Index"] = "pacotedefraldas",
		["Name"] = "Pacote de Fraldas",
		["Description"] = "Pacote de Fraldas",
		["Type"] = "Comum",
		["Weight"] = 0.3,
	},
	["formuladeleite"] = {
		["Index"] = "formuladeleite",
		["Name"] = "Fórmula de Leite",
		["Description"] = "Fórmula de Leite",
		["Type"] = "Comum",
		["Weight"] = 0.02,
	},
	["tradecoin"] = {
		["Index"] = "tradecoin",
		["Name"] = "Trade Coin",
		["Description"] = "Moeda para troca de skins",
		["Type"] = "Comum",
		["Weight"] = 0.3,
	},
	["alcool70"] = {
		["Index"] = "alcool70",
		["Name"] = "Alcool 70%",
		["Description"] = "Alcool 70%",
		["Type"] = "Comum",
		["Weight"] = 0.15,
	},
	["secador"] = {
		["Index"] = "secador",
		["Name"] = "Secador",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},
	["sedativo"] = {
		["Index"] = "sedativo",
		["Name"] = "Sedativo",
		["Type"] = "Usável",
		["Weight"] = 0.5,
	},
    ["balamenta"] = {
		["Index"] = "balamenta",
		["Name"] = "Bala Menta",
		["Type"] = "Usável",
		["Weight"] = 0.5,
	},
    ["maletatatica"] = {
		["Index"] = "maletatatica",
		["Name"] = "Maleta Tática",
		["Type"] = "Comum",
		["Weight"] = 0.5,
	},
	["embalagem"] = {
		["Index"] = "embalagem",
		["Name"] = "Embalagem",
		["Type"] = "Comum",
		["Weight"] = 0.25,
	},
	["cravodaindia"] = {
		["Index"] = "cravodaindia",
		["Name"] = "Cravo de Índia",
		["Type"] = "Comum",
		["Weight"] = 0.02,
	},
	["frascovazio"] = {
		["Index"] = "frascovazio",
		["Name"] = "Frasco Vazio",
		["Type"] = "Comum",
		["Weight"] = 0.10,
	},
	["repelente"] = {
		["Index"] = "repelente",
		["Name"] = "Repelente",
		["Type"] = "Comum",
		["Weight"] = 0.30,
	},
	["coelhofujao"] = {
		["Index"] = "coelhofujao",
		["Name"] = "Coelho Fujão",
		["Type"] = "Comum",
		["Weight"] = 1.0,
	},
	["ovorosa"] = {
		["Index"] = "ovorosa",
		["Name"] = "Ovo Rosa",
		["Type"] = "Comum",
		["Weight"] = 0.5,
	},
	["ovoazul"] = {
		["Index"] = "ovoazul",
		["Name"] = "Ovo Azul",
		["Type"] = "Comum",
		["Weight"] = 0.5,
	},
	["ovoamarelo"] = {
		["Index"] = "ovoamarelo",
		["Name"] = "Ovo Amarelo",
		["Type"] = "Comum",
		["Weight"] = 0.5,
	},
	["ovoverde"] = {
		["Index"] = "ovoverde",
		["Name"] = "Ovo Verde",
		["Type"] = "Comum",
		["Weight"] = 0.5,
	},
	["patinhas"] = {
		["Index"] = "patinhas",
		["Name"] = "Patinhas",
		["Type"] = "Comum",
		["Weight"] = 0.5,
	},
	["caixadepirulito"] = {
		["Index"] = "caixadepirulito",
		["Name"] = "Caixa de Pirulitos",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},
	["caixademamadeira"] = {
		["Index"] = "caixademamadeira",
		["Name"] = "Caixa de Mamadeira",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},
	["caixaderepelente"] = {
		["Index"] = "caixaderepelente",
		["Name"] = "Caixa de Repelente",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},
	["envelopem"] = {
		["Index"] = "envelopem",
		["Name"] = "Envelope Misterioso",
		["Type"] = "Usável",
		["Weight"] = 1.0,
	},
	["tacticalglasses"] = {
		["Index"] = "tacticalglasses",
		["Name"] = "Óculos Táticos",
		["Type"] = "Usável",
		["Weight"] = 0.3,
		["Economy"] = 500,
	},

	["cestabasica"] = {
		["Index"] = "cestabasica",
		["Name"] = "Cesta Básica",
		["Type"] = "Usável",
		["Weight"] = 0.3,
		["Economy"] = 500,
	},
	["arroz"] = {
		["Index"] = "arroz",
		["Name"] = "Arroz",
		["Weight"] = 0.3,
		["Economy"] = 500,
	},
	["feijao"] = {
		["Index"] = "feijao",
		["Name"] = "Feijão",
		["Weight"] = 0.3,
		["Economy"] = 500,
	},
	["oleodesoja"] = {
		["Index"] = "oleodesoja",
		["Name"] = "Óleo de Soja",
		["Weight"] = 0.3,
		["Economy"] = 500,
	},
	["sal"] = {
		["Index"] = "sal",
		["Name"] = "Sal",
		["Weight"] = 0.3,
		["Economy"] = 500,
	},
	["sacodecafe"] = {
		["Index"] = "sacodecafe",
		["Name"] = "Saco de Café",
		["Weight"] = 0.3,
		["Economy"] = 500,
	},
	["macarrao"] = {
		["Index"] = "macarrao",
		["Name"] = "Macarrão",
		["Weight"] = 0.3,
		["Economy"] = 500,
	},
	["farinhadetrigo"] = {
		["Index"] = "farinhadetrigo",
		["Name"] = "Farinha de Trigo",
		["Weight"] = 0.3,
		["Economy"] = 500,
	},
	["leitopo"] = {
		["Index"] = "leitopo",
		["Name"] = "Leite em Pó",
		["Weight"] = 0.3,
		["Economy"] = 500,
	},

	["ovocomum"] = {
		["Index"] = "ovocomum",
		["Name"] = "Ovo Comum",
		["Weight"] = 0.3,
		["Economy"] = 500,
	},
	["ovoraro"] = {
		["Index"] = "ovoraro",
		["Name"] = "Ovo Raro",
		["Weight"] = 0.3,
		["Economy"] = 500,
	},
	["ovoepico"] = {
		["Index"] = "ovoepico",
		["Name"] = "Ovo Épico",
		["Weight"] = 0.3,
		["Economy"] = 500,
	},
	["ovolendario"] = {
		["Index"] = "ovolendario",
		["Name"] = "Ovo Lendário",
		["Weight"] = 0.3,
		["Economy"] = 500,
	},
	["caixa"] = {
		["Index"] = "caixa",
		["Name"] = "Caixa",
		["Weight"] = 0.3,
		["Economy"] = 500,
	},
	["convitevip"] = {
		["Index"] = "convitevip",
		["Name"] = "Convite Vip",
		["Type"] = "Comum",
		["Weight"] = 0.1,
		["Economy"] = 0,
	},
	["zegotinha"] = {
		["Index"] = "zegotinha",
		["Name"] = "Zé Gotinha",
		["Type"] = "Comum",
		["Weight"] = 0.1,
		["Economy"] = 0,
	},
	["carrinhobebe"] = {
		["Index"] = "carrinhobebe",
		["Name"] = "Carrinho de Bebê",
		["Type"] = "Usável",
		["Weight"] = 3.0,
		["Economy"] = 0,
	},
	["registro_vacina"] = {
		["Index"] = "registro_vacina",
		["Name"] = "Registro de Vacinação",
		["Type"] = "Usável",
		["Weight"] = 0.10,
		["Economy"] = 500,
	},
	["cartao_vacina"] = {
		["Index"] = "cartao_vacina",
		["Name"] = "Cartão de Vacinação",
		["Type"] = "Usável",
		["Weight"] = 0.05,
		["Economy"] = 0,
	},
    ["vouncerdoadorprata"] = {
		["Index"] = "vouncerdoadorprata",
		["Name"] = "Doador Prata",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 0,
	},
    ["vouncerdoadorouro"] = {
		["Index"] = "vouncerdoadorouro",
		["Name"] = "Doador Ouro",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 0,
	},
    ["vouncherdoadoresmeralda"] = {
		["Index"] = "vouncherdoadoresmeralda",
		["Name"] = "Doador Esmeralda",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 0,
	},
    ["vouncherdoadorpolice1"] = {
		["Index"] = "vouncherdoadorpolice1",
		["Name"] = "Doador Police I",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 0,
	},
    ["vouncherdoadorpolice2"] = {
		["Index"] = "vouncherdoadorpolice2",
		["Name"] = "Doador Police II",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 0,
	},
    ["vounchercarroexclusivo"] = {
		["Index"] = "vounchercarroexclusivo",
		["Name"] = "Carro Exclusivo",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 0,
	},
    ["vouncherpetmedic"] = {
		["Index"] = "vouncherpetmedic",
		["Name"] = "Pet Animado",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 0,
	},
    ["vounchercarro30medic"] = {
		["Index"] = "vounchercarro30medic",
		["Name"] = "Carro Comum (30 dias)",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 0,
	},
    ["vounchercaquinhomedic"] = {
		["Index"] = "vounchercaquinhomedic",
		["Name"] = "Caquinho",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 0,
	},
    ["vouncherbundlemedic"] = {
		["Index"] = "vouncherbundlemedic",
		["Name"] = "Bundle de Pelúcia",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 0,
	},
    ["vouncherhypermedic"] = {
		["Index"] = "vouncherhypermedic",
		["Name"] = "Veículo Hyper",
		["Type"] = "Comum",
		["Weight"] = 0.05,
		["Economy"] = 0,
	},
    ["trocadeskin"] = {
		["Index"] = "trocadeskin",
		["Name"] = "Troca de Skin",
		["Type"] = "Comum",
        ["Send"] = true,
		["Clear"] = true,
		["Weight"] = 0.01,
		["Economy"] = 0,
	},
    ["adicao60mb"] = {
		["Index"] = "adicao60mb",
		["Name"] = "Adição de 60mb",
		["Type"] = "Comum",
        ["Send"] = true,
		["Clear"] = true,
		["Weight"] = 0.01,
		["Economy"] = 0,
	},
    ["adicao30mb"] = {
		["Index"] = "adicao30mb",
		["Name"] = "Adição de 30mb",
		["Type"] = "Comum",
        ["Send"] = true,
		["Clear"] = true,
		["Weight"] = 0.01,
		["Economy"] = 0,
	},
    ["gatonft"] = {
		["Index"] = "gatonft",
		["Name"] = "Gato NFT",
		["Type"] = "Comum",
        ["Send"] = true,
		["Clear"] = true,
		["Weight"] = 0.01,
		["Economy"] = 0,
	},
    ["cachorronft"] = {
		["Index"] = "cachorronft",
		["Name"] = "Cachorro NFT",
		["Type"] = "Comum",
        ["Send"] = true,
		["Clear"] = true,
		["Weight"] = 0.01,
		["Economy"] = 0,
	},
    ["pelucianft"] = {
		["Index"] = "pelucianft",
		["Name"] = "Pelúcia NFT",
		["Type"] = "Comum",
        ["Send"] = true,
		["Clear"] = true,
		["Weight"] = 0.01,
		["Economy"] = 0,
	},
    ["carro15dias"] = {
		["Index"] = "carro15dias",
		["Name"] = "Carro por 15 Dias",
		["Type"] = "Comum",
        ["Send"] = true,
		["Clear"] = true,
		["Weight"] = 0.01,
		["Economy"] = 0,
	},
    ["carro30dias"] = {
		["Index"] = "carro30dias",
		["Name"] = "Carro por 30 Dias",
		["Type"] = "Comum",
        ["Send"] = true,
		["Clear"] = true,
		["Weight"] = 0.01,
		["Economy"] = 0,
	},
    ["carrowipe"] = {
		["Index"] = "carrowipe",
		["Name"] = "Carro Wipe",
		["Type"] = "Comum",
        ["Send"] = true,
		["Clear"] = true,
		["Weight"] = 0.01,
		["Economy"] = 0,
	},
    ["mochila180"] = {
		["Index"] = "mochila180",
		["Name"] = "Mochila 180Kg",
		["Type"] = "Comum",
        ["Send"] = true,
		["Clear"] = true,
		["Weight"] = 0.01,
		["Economy"] = 0,
	},
    ["carro60dias"] = {
		["Index"] = "carro60dias",
		["Name"] = "Carro por 60 Dias",
		["Type"] = "Comum",
        ["Send"] = true,
		["Clear"] = true,
		["Weight"] = 0.01,
		["Economy"] = 0,
	},
    ["urna"] = {
		["Index"] = "urna",
		["Name"] = "Urna",
		["Type"] = "Usável",
		["Weight"] = 0.01,
		["Economy"] = 0,
	},
    ["bundlelights"] = {
        ["Index"] = "bundlelights",
        ["Name"] = "Bundle Luzes",
        ["Type"] = "Usável",
        ["Weight"] = 2.0,
    },

}
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEMBODY
-----------------------------------------------------------------------------------------------------------------------------------------
function itemBody(Item)
	local Split = splitString(Item,"-")
	local Item = Split[1]

	if List[Item] then
		return List[Item]
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEMIndex
-----------------------------------------------------------------------------------------------------------------------------------------
function itemIndex(Item)
	local Split = splitString(Item,"-")
	local Item = Split[1]

	if List[Item] and List[Item]["Index"] then
		return List[Item]["Index"]
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEMName
-----------------------------------------------------------------------------------------------------------------------------------------
function itemName(Item)
	local Split = splitString(Item,"-")
	local Item = Split[1]

	if List[Item] and List[Item]["Name"] then
		return List[Item]["Name"]
	end

	return "Deletado"
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEMType
-----------------------------------------------------------------------------------------------------------------------------------------
function itemType(Item)
	local Split = splitString(Item,"-")
	local Item = Split[1]

	if List[Item] and List[Item]["Type"] then
		return List[Item]["Type"]
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEMAMMO
-----------------------------------------------------------------------------------------------------------------------------------------
function itemAmmo(Item)
	local Item = SplitOne(Item)
	if List[Item] and List[Item]["Ammo"] then
		return List[Item]["Ammo"]
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEMVEHICLE
-----------------------------------------------------------------------------------------------------------------------------------------
function itemVehicle(Item)
	local Item = SplitOne(Item)
	if List[Item] and List[Item]["Vehicle"] then
		return List[Item]["Vehicle"]
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEMWeight
-----------------------------------------------------------------------------------------------------------------------------------------
function itemWeight(Item)
	local Split = splitString(Item,"-")
	local Item = Split[1]

	if List[Item] and List[Item]["Weight"] then
		return List[Item]["Weight"] + 0.0
	end

	return 0.0
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEMMaxAMOUNT
-----------------------------------------------------------------------------------------------------------------------------------------
function itemMaxAmount(Item)
	local Split = splitString(Item,"-")
	local Item = Split[1]

	if List[Item] and List[Item]["Max"] then
		return List[Item]["Max"]
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEMSCAPE
-----------------------------------------------------------------------------------------------------------------------------------------
function itemScape(Item)
	local Item = SplitOne(Item)
	if List[Item] and List[Item]["Scape"] then
		return List[Item]["Scape"]
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEMDESCRIPTION
-----------------------------------------------------------------------------------------------------------------------------------------
function itemDescription(Item)
	local Item = SplitOne(Item)
	if List[Item] and List[Item]["Description"] then
		return List[Item]["Description"]
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEMDDURABILITY
-----------------------------------------------------------------------------------------------------------------------------------------
function itemDurability(Item)
	local Item = SplitOne(Item)
	if List[Item] and List[Item]["Durability"] then
		return List[Item]["Durability"]
	end

	return false
end

function getDurability(item)
    local durability = itemDurability(item)
	if durability then
        local Split = splitString(item,"-")
        if Split[2] then
            local result = math.ceil(100 - (100 * ((os.time() - parseInt(Split[2])) / (parseInt(parseInt(Split[2])+60*60*24*durability) - parseInt(Split[2])))))
            if result > 100 then result = 100 elseif result < 0 then result = 0  end			
            return result
        end
    end
	return -1
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEMCHARGES
-----------------------------------------------------------------------------------------------------------------------------------------
function itemCharges(Item)
	local Item = SplitOne(Item)
	if List[Item] and List[Item]["Charges"] then
		return List[Item]["Charges"]
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEMECONOMY
-----------------------------------------------------------------------------------------------------------------------------------------
function itemEconomy(Item,Format)
	local Item = SplitOne(Item)
	if List[Item] and List[Item]["Economy"] then
		return "$"..parseFormat(List[Item]["Economy"])
	end

	return "S/V"
end
-- -----------------------------------------------------------------------------------------------------------------------------------------
-- -- ITEMBLOCK
-- -----------------------------------------------------------------------------------------------------------------------------------------
function itemBlock(Item)
	local Item = SplitOne(Item)
	if List[Item] and List[Item]["Send"] then
		return true
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEMREPAIR
-----------------------------------------------------------------------------------------------------------------------------------------
function itemRepair(Item)
	local Item = SplitOne(Item)
	if List[Item] and List[Item]["Repair"] then
		return List[Item]["Repair"]
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEMUNIQUE
-----------------------------------------------------------------------------------------------------------------------------------------
function itemUnique(Item)
	local Item = SplitOne(Item)
	if List[Item] and List[Item]["Unique"] then
		return true
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- ITEMCHEST
-----------------------------------------------------------------------------------------------------------------------------------------
function itemChest(Item)
	local Item = SplitOne(Item)
	if List[Item] and List[Item]["Chest"] then
		return true
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- BLOCKCLEAR
-----------------------------------------------------------------------------------------------------------------------------------------
function BlockClear(Item)
	local Item = SplitOne(Item)
	if List[Item] and List[Item]["Clear"] then
		return true
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- BLOCKDROPS
-----------------------------------------------------------------------------------------------------------------------------------------
function BlockDrops(Item)
	local Item = SplitOne(Item)
	if List[Item] and List[Item]["Drops"] then
		return true
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SENDITEM
-----------------------------------------------------------------------------------------------------------------------------------------
function sendItem(Item)
	local Item = SplitOne(Item)
	if List[Item]["Send"] == true then
		return false
	end

	return true
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SENDITEMPOLICE
-----------------------------------------------------------------------------------------------------------------------------------------
function sendItemPolice(Item)
	local Item = SplitOne(Item)
	if List[Item] and List[Item]["SendPolice"] == true then
		return true
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SENDITEMPOLICE
-----------------------------------------------------------------------------------------------------------------------------------------
function sendItemHP(Item)
	local Item = SplitOne(Item)
	if List[Item] and List[Item]["SendHP"] == true then
		return true
	end

	return false
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- SPAWNSTAFFONLY 
-----------------------------------------------------------------------------------------------------------------------------------------
function itemSpawnStaffAllowed(StaffPassport, Item)
	local Item = SplitOne(Item)
	if not List[Item] or not List[Item]["SpawnStaffOnly"] then
		return true
	end
	if not StaffPassport then
		return false
	end
	for _, Rule in ipairs(List[Item]["SpawnStaffOnly"]) do
		if Rule[2] ~= nil then
			if vRP.HasGroup(StaffPassport, Rule[1], Rule[2]) then
				return true
			end
		else
			if vRP.HasGroup(StaffPassport, Rule[1]) then
				return true
			end
		end
	end
	return false
end
config = {}


config.showUsers = 200 -- quantidade de players que serão apresentados no ranking

config.webhook = 'https://discord.com/api/webhooks/1119860812694163508/Da9Cnrpki56DXERmHqk1q8ChfkJba0dnhenJb9yB3QIPG54_GdOTVZ-IFzcvBu91Llbb' -- Utilize seu webhook para armazenar as fotos

config.timeSave = 120

config.cacheTime = 120 
config.rewards = { -- lista de recompensas
    [1] = { -- 06 horas (21600 segundos)
        Items = { 
            { index = "backpack", amount = 1, name = "Mochila"},
            { index = "cellphone", amount = 1, name = "Celular" },
            { index = "pizzacalabresa", amount = 1, name = "Pizza" },
            { index = "water", amount = 1, name = "Agua" },
        },
        car_list = { },
        set_money = 1000, 
        played_hour = 21600 -- Segundos (6HRS)
    },
    [2] = { -- 24 horas (86400 segundos)
        Items = { 
            { index = "backpack", amount = 1, name = "Mochila"},
            { index = "radio", amount = 1, name = "Rádio" },
            { index = "cellphone", amount = 1, name = "Celular" },
            { index = "pizzacalabresa", amount = 2, name = "Pizza" },
            { index = "water", amount = 2, name = "Agua" },
            { index = "joint", amount = 5, name = "Baseado" },
            { index = "metadona", amount = 5, name = "Metadona" },
        },
        car_list = { },
        set_money = 5000,
        played_hour = 86400 -- Segundos (24HRS)
    },
    [3] = { -- 48 horas (172800 segundos)
        Items = { 
            { index = "backpack", amount = 1, name = "Mochila"},
            { index = "radio", amount = 1, name = "Rádio" },
            { index = "cellphone", amount = 1, name = "Celular" },
            { index = "medkit", amount = 1, name = "Kit Médico" },
            { index = "pizzacalabresa", amount = 3, name = "Pizza" },
            { index = "water", amount = 3, name = "Agua" },
            { index = "joint", amount = 10, name = "Baseado" },
            { index = "metadona", amount = 10, name = "Metadona" },
        },
        car_list = { },
        set_money = 7000,
        played_hour = 172800 -- Segundos (48HRS)
    },
    [4] = { -- 96 horas (345600 segundos)
        Items = { 
            { index = "backpack", amount = 1, name = "Mochila"},
            { index = "radio", amount = 1, name = "Rádio" },
            { index = "cellphone", amount = 1, name = "Celular" },
            { index = "medkit", amount = 1, name = "Kit Médico" },
            { index = "pizzacalabresa", amount = 3, name = "Pizza" },
            { index = "water", amount = 3, name = "Agua" },
            { index = "toolbox", amount = 1, name = "Kit de Reparo" },
            { index = "joint", amount = 10, name = "Baseado" },
            { index = "metadona", amount = 10, name = "Metadona" },
        },
        car_list = { },
        set_money = 10000,
        played_hour = 345600 -- Segundos (96HRS)
    },
    [5] = { -- 120 horas (432000 segundos)
        Items = { 
            { index = "backpack", amount = 2, name = "Mochila"},
            { index = "radio", amount = 1, name = "Rádio" },
            { index = "cellphone", amount = 1, name = "Celular" },
            { index = "medkit", amount = 1, name = "Kit Médico" },
            { index = "pizzacalabresa", amount = 5, name = "Pizza" },
            { index = "water", amount = 5, name = "Agua" },
            { index = "toolbox", amount = 1, name = "Kit de Reparo" },
            { index = "roupas", amount = 1, name = "Roupas" },
            { index = "joint", amount = 15, name = "Baseado" },
            { index = "metadona", amount = 15, name = "Metadona" },
        },
        car_list = {
            { spawn_car = "exemplar", name = "Exemplar" },
        },
        set_money = 12000,
        played_hour = 432000 -- Segundos (120HRS)
    },
    [6] = { -- 240 horas (864000 segundos)
        Items = { 
            { index = "backpack", amount = 2, name = "Mochila"},
            { index = "radio", amount = 2, name = "Rádio" },
            { index = "cellphone", amount = 2, name = "Celular" },
            { index = "medkit", amount = 2, name = "Kit Médico" },
            { index = "credential", amount = 1, name = "Ticket de Corrida" },
            { index = "pizzacalabresa", amount = 5, name = "Pizza" },
            { index = "water", amount = 5, name = "Agua" },
            { index = "toolbox", amount = 1, name = "Kit de Reparo" },
            { index = "lockpick", amount = 1, name = "Lockpick" },
            { index = "roupas", amount = 1, name = "Roupas" },
            { index = "joint", amount = 15, name = "Baseado" },
            { index = "metadona", amount = 15, name = "Metadona" },
        },
        car_list = {
            { spawn_car = "euros", name = "Euros" },
        },
        set_money = 15000,
        played_hour = 864000 -- Segundos (240HRS)
    },
    [7] = { -- 360 horas (1296000 segundos)
        Items = { 
            { index = "backpack", amount = 2, name = "Mochila"},
            { index = "radio", amount = 2, name = "Rádio" },
            { index = "cellphone", amount = 2, name = "Celular" },
            { index = "medkit", amount = 2, name = "Kit Médico" },
            { index = "credential", amount = 1, name = "Ticket de Corrida" },
            { index = "pizzacalabresa", amount = 6, name = "Pizza" },
            { index = "water", amount = 6, name = "Agua" },
            { index = "toolbox", amount = 2, name = "Kit de Reparo" },
            { index = "WEAPON_WRENCH", amount = 1, name = "Chave Inglesa" },
            { index = "lockpick", amount = 1, name = "Lockpick" },
            { index = "premiumplate", amount = 1, name = "Placa Premium" },
            { index = "joint", amount = 20, name = "Baseado" },
            { index = "metadona", amount = 20, name = "Metadona" },
        },
        car_list = {
            { spawn_car = "t20", name = "T20" },
        },
        set_money = 17000,
        played_hour = 1296000 -- Segundos (360HRS)
    },
    [8] = { -- 576 horas (2073600 segundos)
        Items = { 
            { index = "backpack", amount = 3, name = "Mochila"},
            { index = "radio", amount = 3, name = "Rádio" },
            { index = "cellphone", amount = 3, name = "Celular" },
            { index = "medkit", amount = 3, name = "Kit Médico" },
            { index = "credential", amount = 2, name = "Ticket de Corrida" },
            { index = "pizzacalabresa", amount = 6, name = "Pizza" },
            { index = "water", amount = 6, name = "Agua" },
            { index = "energetic", amount = 3, name = "Energético" },
            { index = "toolbox", amount = 2, name = "Kit de Reparo" },
            { index = "WEAPON_WRENCH", amount = 1, name = "Chave Inglesa" },
            { index = "lockpick", amount = 1, name = "Lockpick" },
            { index = "roupas", amount = 1, name = "Roupas" },
            { index = "joint", amount = 20, name = "Baseado" },
            { index = "metadona", amount = 20, name = "Metadona" },
        },
        car_list = {
            -- ATENÇÃO: Verificar spawn correto do carro "FK8" no Vehicle.lua
            { spawn_car = "sugoi", name = "FK8" },
        },
        set_money = 20000,
        played_hour = 2073600 -- Segundos (576HRS)
    },
    [9] = { -- 700 horas (2520000 segundos)
        Items = { 
            { index = "backpack", amount = 3, name = "Mochila"},
            { index = "radio", amount = 3, name = "Rádio" },
            { index = "cellphone", amount = 3, name = "Celular" },
            { index = "medkit", amount = 3, name = "Kit Médico" },
            { index = "credential", amount = 2, name = "Ticket de Corrida" },
            { index = "pizzacalabresa", amount = 7, name = "Pizza" },
            { index = "water", amount = 7, name = "Agua" },
            { index = "toolbox", amount = 3, name = "Kit de Reparo" },
            { index = "WEAPON_WRENCH", amount = 1, name = "Chave Inglesa" },
            { index = "lockpick", amount = 2, name = "Lockpick" },
            { index = "premiumplate", amount = 1, name = "Placa Premium" },
            { index = "roupas", amount = 1, name = "Roupas" },
            { index = "joint", amount = 25, name = "Baseado" },
            { index = "metadona", amount = 25, name = "Metadona" },
        },
        car_list = {
            { spawn_car = "mobi", name = "Mobilete" },
        },
        set_money = 25000,
        played_hour = 2520000 -- Segundos (700HRS)
    },
    [10] = { -- 1200 horas (4320000 segundos)
        Items = { 
            { index = "backpack", amount = 4, name = "Mochila"},
            { index = "radio", amount = 4, name = "Rádio" },
            { index = "cellphone", amount = 3, name = "Celular" },
            { index = "medkit", amount = 4, name = "Kit Médico" },
            { index = "credential", amount = 2, name = "Ticket de Corrida" },
            { index = "pizzacalabresa", amount = 7, name = "Pizza" },
            { index = "water", amount = 7, name = "Agua" },
            { index = "toolbox", amount = 3, name = "Kit de Reparo" },
            { index = "WEAPON_WRENCH", amount = 2, name = "Chave Inglesa" },
            { index = "lockpick", amount = 2, name = "Lockpick" },
            { index = "premiumplate", amount = 1, name = "Placa Premium" },
            { index = "roupas", amount = 2, name = "Roupas" },
            { index = "joint", amount = 25, name = "Baseado" },
            { index = "metadona", amount = 25, name = "Metadona" },
        },
        car_list = {
            { spawn_car = "UP45A", name = "Benefactor 45A" },
        },
        set_money = 30000,
        played_hour = 4320000 -- Segundos (1200HRS)
    },
    [11] = { -- 1500 horas (5400000 segundos)
        Items = { 
            { index = "backpack", amount = 4, name = "Mochila"},
            { index = "radio", amount = 4, name = "Rádio" },
            { index = "cellphone", amount = 4, name = "Celular" },
            { index = "medkit", amount = 5, name = "Kit Médico" },
            { index = "credential", amount = 3, name = "Ticket de Corrida" },
            { index = "pizzacalabresa", amount = 8, name = "Pizza" },
            { index = "water", amount = 8, name = "Agua" },
            { index = "toolbox", amount = 3, name = "Kit de Reparo" },
            { index = "WEAPON_WRENCH", amount = 2, name = "Chave Inglesa" },
            { index = "lockpick", amount = 2, name = "Lockpick" },
            { index = "premiumplate", amount = 2, name = "Placa Premium" },
            { index = "roupas", amount = 2, name = "Roupas" },
            { index = "joint", amount = 25, name = "Baseado" },
            { index = "metadona", amount = 25, name = "Metadona" },
        },
        car_list = {
            { spawn_car = "UP15sbooster", name = "Annis Silva C15 LBK" },
        },
        set_money = 40000,
        played_hour = 5400000 -- Segundos (1500HRS)
    },
    [12] = { -- 2000 horas (7200000 segundos)
        Items = { 
            { index = "backpack", amount = 8, name = "Mochila"},
            { index = "radio", amount = 8, name = "Rádio" },
            { index = "cellphone", amount = 8, name = "Celular" },
            { index = "medkit", amount = 10, name = "Kit Médico" },
            { index = "credential", amount = 6, name = "Ticket de Corrida" },
            { index = "pizzacalabresa", amount = 16, name = "Pizza" },
            { index = "water", amount = 16, name = "Agua" },
            { index = "toolbox", amount = 6, name = "Kit de Reparo" },
            { index = "WEAPON_WRENCH", amount = 4, name = "Chave Inglesa" },
            { index = "lockpick", amount = 4, name = "Lockpick" },
            { index = "premiumplate", amount = 4, name = "Placa Premium" },
            { index = "roupas", amount = 4, name = "Roupas" },
            { index = "joint", amount = 50, name = "Baseado" },
            { index = "metadona", amount = 50, name = "Metadona" },
        },
        car_list = {
            { spawn_car = "33rtbk", name = "Annis Elegy E33" },
        },
        set_money = 50000,
        played_hour = 7200000 -- Segundos (2000HRS)
    },
}
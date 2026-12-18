Config = {}

Config.Permissions = {
    'Police',
    'GOT',
    'COE',
    'GRR',
    'ROCAM',
}

Config.CreateActionPermissions = {
    Police = 15,
    GOT = 9,
    COE = 9,
}

Config.CanViewGrafics = {
    GOT = 4,
    Police = 7,
    COE = 7,
}

Config.ManageAnyActionGroups = {
    "Altocomando",
    {"GOT", 2}, 
}

Config.ActionTypes = {
    Pequena = {
        "Igreja",
        "Ammunation",
        "Lojinha",
        "Barbearia",
        "Planet",
        "Comedy",
        "Hiper Mercado",
        "Estábulo",
        "Campo de Golf",
        "McDonald's",
        "Fast Food",
        "Bebidas Samir",
        "Bebidas Lifeinvader",
        "Antena",
        "Aeroporto Trevor",
        "Auditorio",
        "Spitroaster",
        "Lava Jato",
        "Navio Porto",
        "Pier",
        "Bebidas Burger Shot",
        "Bebidas Life-Invader",
        "Yellow Jack",
    },
    Media = {
        "Observatório",
        "Mergulhador",
        "Açougue",
        "Galinheiro",
        "Joalheria",
        "Bobcat",
        "Fleeca Shopping",
        "Fleeca Praia",
        "Fleeca Chaves",
        "Fleeca Rota 68",
        "Fleeca Praça",
        "Fleeca Life",
        "Maze Bank Arena",
        "Container",
        "Estacionamento Marrom",
        "Hotel Rosa",
        "Pelados",
        "Prefeitura",
    },
    Grande = {
        "Banco Central",
        "Banco de Paleto",
        "Nióbio",
        "Porto",
        "Madeireira",
        "Forte Zancudo",
        "Fábrica de Cimento",
    }
}

Config.AdminPermissions = {
}

Config.AdminIDs = {

}

Config.BlockedIDs = {}

Config.Discord = {
    WebhookEnabled = true,
    Webhooks = {
        ActionCreated = "https://discord.com/api/webhooks/1446595440706584766/5x64zIXAOsKahs04l8yXqH-uCuZnaRE9W_mTg1JlVLe13BPjiSSqIlYeYaxfyJHMFRSu ",
        Victory = "https://discord.com/api/webhooks/1446595631983497359/Ty3wAfpBTt__XnBVlWTUbthfxepK5ZRXLlErpXL5592As_TcyDg34-NMK9J7rF_D9TKn", 
        Defeat = "https://discord.com/api/webhooks/1446595631983497359/Ty3wAfpBTt__XnBVlWTUbthfxepK5ZRXLlErpXL5592As_TcyDg34-NMK9J7rF_D9TKn",
        Cancelled = "https://discord.com/api/webhooks/1446595631983497359/Ty3wAfpBTt__XnBVlWTUbthfxepK5ZRXLlErpXL5592As_TcyDg34-NMK9J7rF_D9TKn",
    }
} 

Config.policeUnits = {
    ['GOT'] = true,
    ['UICR'] = true,
    ['COE'] = true,
    ['GRR'] = true,
    ['ROCAM'] = true,
    ['GRA'] = true,
    ['APH'] = true,
    ['DIP'] = 'Agente Dip',
}
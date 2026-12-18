Config = {}

-- ============================================
-- CONFIGURAÇÕES DE CORRIDAS
-- ============================================

Config.MinPlayers = 2 -- Mínimo de jogadores para iniciar
Config.MaxPlayers = 16 -- Máximo de jogadores por corrida
Config.WaitingTime = 180 -- Tempo de espera antes da corrida iniciar (segundos)
Config.MinPoliceOfficers = 5 -- Mínimo de oficiais em serviço para iniciar uma corrida
Config.RaceCooldown = 300 -- Cooldown após finalizar uma corrida (em segundos - 10 minutos)

Config.AllRacesGhost = true

Config.RewardDistribution = {
    [1] = 1.0,    -- 1º lugar: 100% do valor
    [2] = 0.9,    -- 2º lugar: 90% do valor
    [3] = 0.75,    -- 3º lugar: 75% do valor
    default = 0.75 -- Demais: 30% do valor 
}

Config.RaceCoinsPodium = {
    [1] = 3,       -- 1º lugar
    [2] = 2,       -- 2º lugar
    default = 1,   -- 3º em diante
}


-- ============================================
-- CONFIGURAÇÕES VISUAIS
-- ============================================

Config.CameraRotacionando = false -- Habilita câmera rotacionando no grid antes da corrida

Config.Blips = {
    Race = {
        sprite = 315,    
        color = 0,        
        scale = 0.5,      
        name = "Circuito"  
    },
    Categories = {
        explosive = {
            sprite = 610,
            name = "Corrida Explosiva",
            category = 10
        },
        time_attack = {
            sprite = 611,
            name = "Corrida Contra o Tempo",
            category = 11
        },
        ghost = {
            sprite = 571,
            name = "Corrida Ghost",
            category = 12
        },
        training = {
            sprite = 127,
            name = "Corrida Treino",
            category = 13
        },
        default = {
            sprite = 315,
            name = "Corrida",
            category = 14
        }
    }
}

Config.Markers = {
    Creation = {
        color = {255, 255, 255, 150}
    },
    Start = {
        color = {255, 255, 255, 150}
    }
}

-- ============================================
-- CONFIGURAÇÕES DE CORES DOS BLIPS DE CHECKPOINT
-- ============================================

Config.CheckpointBlipColors = {
    passed = 40,      -- cinza para checkpoints já passados
    future = 26,      -- azul claro para checkpoints futuros
    current = 69,    -- verde limão claro para checkpoint atual
    next = 26        -- azul claro para próximo checkpoint
}

-- ============================================
-- CONFIGURAÇÕES DE CRIAÇÃO DE CORRIDAS
-- ============================================


Config.MaxStartPositions = 16
Config.DefaultStartSpacing = 3.0 

-- ============================================
-- CONFIGURAÇÕES DE INTEGRAÇÃO
-- ============================================

Config.VRP = {

    cleanMoney = "dollars",
    dirtyMoney = "dollars2",
    
    permissions = {
        create = "Races",
        manage = "Races",
        admin = "Races",
        police = "Police" 
    }
}

-- ============================================
-- CONFIGURAÇÕES DE SISTEMA POLICIAL
-- ============================================

Config.Police = {
    enabled = true, -- Habilita notificações policiais para corridas ilegais
    updateCooldown = 30000, -- Cooldown entre atualizações (ms) - 30 segundos
    blipSprite = 227, -- Sprite do blip no mapa
    blipColor = 33, -- Cor do blip (vermelho)
    notificationCode = 71, -- Código notifycall (amarelo na UI — classe code-race)
}


-- ============================================
-- CONFIGURAÇÕES DE PERFORMANCE
-- ============================================

Config.ServerRequestCooldown = 2000 -- Cooldown entre requisições ao servidor (ms)
Config.MaxDistanceForLocalCalc = 500.0 -- Distância máxima para calcular localmente
Config.CheckpointDistance = 15.0 -- Distância padrão para passar checkpoint
Config.CacheDuration = 120000 -- 2 minutos em milissegundos
Config.MaxCacheSize = 100 -- Tamanho máximo do cache por tipo

-- ============================================
-- CONFIGURAÇÕES DE CACHE DE TABLET
-- ============================================

Config.TabletCache = {
    enabled = true,          
    updateInterval = 30000, 
}

return Config
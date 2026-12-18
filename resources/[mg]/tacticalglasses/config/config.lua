Config = {}

Config.ITEM        = "tacticalglasses"
Config.FREQUENCIES = 100   -- frequências disponíveis

Config.PING = {
    COOLDOWN          = 2500,    -- ms mínimo entre pings do mesmo jogador
    DURATION          = 10000,   -- ms de exibição do marcador
    MAX_DIST          = 1000.0,  -- distância máxima do raycast
    MAX_RECEIVE_DIST  = 500.0,   -- distância máxima para receber o ping (jogadores além disso são ignorados)
    SOUND             = true,    -- tocar som ao receber ping
}

Config.EQUIP = {
    CAM_BLEND_IN  = 380,
    CAM_BLEND_OUT = 420,
    ANIM_MS       = 950,
    FOV           = 42.0,
}

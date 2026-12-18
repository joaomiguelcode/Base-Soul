Config = Config or {}

Config.Default = {
    foot = {
        distance = 2.5,
        close    = 1.5,
        height   = -0.1,
        close_h  = -0.1,
        fov      = 70.0,
    },
    vehicle = {
        distance = 4.5,
        close    = 2.5,
        height   = 1.0,
        close_h  = 0.8,
    },
}

Config.ExcludeFromCampedCamera = {
    "BAJU_Ian",
    "CherryStore_Nixie",
    "Miaushroom_Mayu",
    "Cloud_NoahFonteno",
    "BAJU_Yan",
    "SKY_AmoraRico"
}

Config.Peds = Config.pedModels and Config.pedModels.baby or {}

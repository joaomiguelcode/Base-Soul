CFG['preferences'] = {
  locale = 'pt',
  iptuPercentage = 0.15,
  iptuMaxAdvanceMonths = 3,
  removeHomeOnOverdueIptu = false,
  iptuOverdueDaysToRemove = 7,
  debug = false,
  usePhoneAnimation = false,
  governmentSellPercentage = 0.7,
  blacklistStoreItems = {},
  imagesDirectory = "http://images.soulrpgg.com.br/soulimages/newImages/%s.png",
  garageEnabled = false,
  maxGarageDistance = 800.0,

  garageInterior = {
    coords = vector3(-1507.56, -3013.62, -79.24),
    heading = 90.0
  },

  garageExit = {
    coords = vector3(-1507.56, -3013.62, -79.24),
    heading = 270.0
  },

  garageSpots = {
    vector4(-1518.15, -2998.14, -82.21, 358.7),
    vector4(-1514.3, -2998.4, -82.21, 359.52),
    vector4(-1511.07, -2998.35, -82.21, 355.71),
    vector4(-1508.41, -2998.41, -82.21, 359.87),
    vector4(-1504.08, -2998.44, -82.21, 2.09),
    vector4(-1500.98, -2998.62, -82.21, 0.72),
    vector4(-1497.5, -2998.66, -82.21, 356.57),
    vector4(-1497.04, -2988.73, -82.21, 180.7),
    vector4(-1499.98, -2988.52, -82.21, 181.21),
    vector4(-1503.23, -2988.05, -82.21, 179.14),
    vector4(-1505.9, -2987.97, -82.21, 178.46),
    vector4(-1508.49, -2987.68, -82.21, 178.57),
    vector4(-1511.35, -2987.69, -82.21, 181.42),
    vector4(-1514.65, -2987.34, -82.21, 181.42),
    vector4(-1518.0, -2987.26, -82.21, 181.43),

  },

  garageBlip = {
    sprite = 357,
    color = 3,
    scale = 0.6,
    name = "Garagem"
  },

  chestProvider = "builtin",
  defaultChestSlots = 50,

  houseBlip = {
    sprite = 40,
    color = 2,
    scale = 0.7,
    showRoute = true
  },

  garageMarker = {
    type = 27,
    r = 0,
    g = 255,
    b = 0,
    a = 200,
    scale = vector3(1.5, 1.5, 1.5),
    bobUpAndDown = false,
    faceCamera = false,

    rotate = true
  },

  rental = {
    enabled = true,
    minRentPrice = 5000,
    maxRentPrice = 500000,
    minDurationDays = 1,
    maxDurationDays = 30,
    gracePeriodHours = 24,
    maxMissedPayments = 2,
    ownerTaxPercentage = 0.05,
  },

  financing = {
    enabled = false,
    downPaymentPercentage = 0.30,
    interestRate = 0.05,
    maxInstallments = 12,
    minInstallments = 3,
    installmentIntervalDays = 15,
    gracePeriodHours = 48,
    maxMissedPayments = 3,
    earlyPayoffDiscount = 0.02,
  },

  notifications = {
    enabled = true,
    entryAlert = true,
    iptuWarningDays = 3,
    robberyAlert = true,
    maxStoredNotifications = 50,
  },

  chestUpgrade = {
    pricePerKg = 1500,
    maxUpgradeKg = 500,
    minUpgradeKg = 10,
  },

  admin = {
    permission = "Admin",
  },

  adminOnly = false,


  webhooks = {
    enabled = true,
    default =
    "https://discord.com/api/webhooks/1483911863464100002/hQmUOTVYSUflrBwl3_4yHN7TYUie2uF0byg3rjr2U5BEeYwg93lAYKd2NzQgqkpigJpK",
    properties =
    "https://discord.com/api/webhooks/1444930893188956180/j5rXhQt_fmTa8qfMxV2Pgt1CYBAKjX_mfEaly8m9-XpgbhR0WQSpYX4PUB56YHT5c7-f",
    chest =
    "https://discord.com/api/webhooks/1446391365184520273/liHbXSIrZC8eQuDSeVV6xsALnRelNClZ0sh0V4Qhv53TgjG325nV4vzVal_XKkBKXKCb",
    residents =
    "https://discord.com/api/webhooks/1483912268897845299/SvB4SD5ta77dDH4s-vxs2zp7d2ttBZLS0wKq5no2wRsc87kAWn0dUhGseQKOSukOjIyE",
    furniture =
    "https://discord.com/api/webhooks/1483912365333545131/23_88YMPpSie41GjyDwAIaxXGRUeT671a0bO7ILaOqH1dsp0WWmLeBTzj6wk-N9DaW42",
    marketplace =
    "https://discord.com/api/webhooks/1483912437840220381/d2TwWVysHnz0eQBDBxN_uNM7HYBoT0QWRQT2AkrAxIqIVpTMM3M3WovFpx8KHrnl_QEb",
    financial =
    "https://discord.com/api/webhooks/1483912533835518073/8RtxJZaiWYxJKGtgMjHblDWWIPtqLAqHyvIgVDTxihNjA32fPR8hO__YW3GCesoX-Gv9",
    admin =
    "https://discord.com/api/webhooks/1483912654048329809/QZBMa8fns5-yOJ7gP3OhoWOex-5hNb1pt3piypETfWltRrBNtD8tQHWbFxQb6OeTizh9",
    interior =
    "https://discord.com/api/webhooks/1483912731504546002/MBcefWGn2qdziY2kj4ilwtEf-FowQ9OSyH97yjNGIYao_MEaIPrcwDMSje7JoQMg4PRX",
    garage =
    "https://discord.com/api/webhooks/1483912799707988032/2xsd2rGtXCAdeXMSX8hccrOCqrHOY3Q_PjHqDnicpIQjZKk2pO7Z-pQdirFGPJW_BlQl",
  },

  robbery = {
    enabled = true,
    robberyTime = 30000,
    cooldownTime = 3600000,
    requiredItem = "lockpick",
    policeAlertChance = 70,
    policeAlertDuration = 300000,
    minPoliceOnline = 2,
    policePermission = "policia.permissao",

    robbableItems = {
      { item = "dinheirosujo", min = 1000, max = 5000, chance = 80 },
      { item = "dolares",      min = 500,  max = 2000, chance = 60 },
      { item = "relogio",      min = 1,    max = 3,    chance = 50 },
      { item = "colar",        min = 1,    max = 2,    chance = 40 },
      { item = "anel",         min = 1,    max = 3,    chance = 45 },
      { item = "radio",        min = 1,    max = 1,    chance = 35 },
      { item = "celular",      min = 1,    max = 2,    chance = 55 },
      { item = "notebook",     min = 1,    max = 1,    chance = 25 },
      { item = "pendrive",     min = 1,    max = 3,    chance = 30 },
    },

    maxItemsPerRobbery = 3,

    blipConfig = {
      sprite = 161,
      color = 1,
      scale = 1.2,
      duration = 300000
    }
  }
}

CFG['interiors'] = {
  upgradePrice = 500,

  robberyLocations = {
    { coords = vector3(-232.6, 588.2, 190.54), offset = { 3.24, -1.81, -0.40 },  interior = "shell_michael",   policeAlertChance = 60 },
    { coords = vector3(-773.34, 313.1, 85.7),  offset = { 0.92, -1.99, -0.49 },  interior = "shell_trailer",   policeAlertChance = 45 },
    { coords = vector3(1266.0, -1620.0, 54.0), offset = { 4.11, -4.13, -0.37 },  interior = "shell_lester",    policeAlertChance = 70 },
    { coords = vector3(1392.0, -1763.0, 64.0), offset = { 7.64, 0.91, -1.65 },   interior = "shell_v16low",    policeAlertChance = 55 },
    { coords = vector3(-1449.0, -519.0, 34.0), offset = { 3.24, -1.81, -0.40 },  interior = "shell_trevor",    policeAlertChance = 65 },
    { coords = vector3(-1470.0, -541.0, 34.0), offset = { 12.99, -6.08, -0.49 }, interior = "shell_v16mid",    policeAlertChance = 75 },
    { coords = vector3(-1492.0, -381.0, 40.0), offset = { 4.52, -3.0, -0.57 },   interior = "shell_frankaunt", policeAlertChance = 80 },
    { coords = vector3(-906.0, -365.0, 39.0),  offset = { 1.02, -6.17, 1.00 },   interior = "creative_simple", policeAlertChance = 85 },
  },

  ["shell_trailer"] = {
    title = "Trailer",
    price = 30000,
    bedrooms = 4,
    bathrooms = 3,
    images = {
      'nui://ds-homes/foto-interiores/shell_trailer/1.webp',
      'nui://ds-homes/foto-interiores/shell_trailer/2.webp',
      'nui://ds-homes/foto-interiores/shell_trailer/3.webp',
    },
    storage = 500,
    spawnHeading = 59.53,
    exitOffsets = { 0.92, -1.99, -0.49 },
    chestOffsets = { -1.06, -4.52, -0.48 },
    lootSpots = {
      { offset = { -2.0, -3.0, -0.49 }, label = "Gaveta" },
      { offset = { 3.0, 1.0, -0.49 },   label = "Armario" },
    }
  },
  ["shell_lester"] = {
    title = "Casa Simples",
    price = 75000,
    bedrooms = 4,
    bathrooms = 3,
    images = {
      'nui://ds-homes/foto-interiores/shell_lester/1.webp',
      'nui://ds-homes/foto-interiores/shell_lester/2.webp',
      'nui://ds-homes/foto-interiores/shell_lester/3.webp',
    },
    storage = 500,
    spawnHeading = 59.53,
    exitOffsets = { 4.11, -4.13, -0.37 },
    chestOffsets = { -3.07, 0.89, -0.37 },
    lootSpots = {
      { offset = { -1.0, 2.0, -0.37 }, label = "Mesa" },
      { offset = { 5.0, -2.0, -0.37 }, label = "Estante" },
    }
  },
  ["shell_v16low"] = {
    title = "Hotel Simples",
    price = 80000,
    bedrooms = 4,
    bathrooms = 3,
    images = {
      'nui://ds-homes/foto-interiores/shell_v16low/1.webp',
      'nui://ds-homes/foto-interiores/shell_v16low/2.webp',
    },
    storage = 500,
    spawnHeading = 59.53,
    exitOffsets = { 7.64, 0.91, -1.65 },
    chestOffsets = { -1.89, -2.38, 0.34 },
    lootSpots = {
      { offset = { 3.0, -1.0, -1.65 }, label = "Comoda" },
      { offset = { 9.0, 2.0, -1.65 },  label = "Criado-mudo" },
    }
  },
  ["shell_trevor"] = {
    title = "Apartamento Simples",
    price = 60000,
    bedrooms = 4,
    bathrooms = 3,
    images = {
      'nui://ds-homes/foto-interiores/shell_trevor/1.webp',
      'nui://ds-homes/foto-interiores/shell_trevor/2.webp',
    },
    storage = 500,
    spawnHeading = 59.53,
    exitOffsets = { 3.24, -1.81, -0.40 },
    chestOffsets = { -0.67, 5.18, -0.40 },
    lootSpots = {
      { offset = { 1.0, 3.0, -0.40 },  label = "Gaveta" },
      { offset = { -2.0, 6.0, -0.40 }, label = "Armario" },
    }
  },
  ["shell_v16mid"] = {
    title = "Apartamento Médio",
    price = 120000,
    bedrooms = 4,
    bathrooms = 3,
    images = {
      'nui://ds-homes/foto-interiores/shell_v16mid/1.webp',
      'nui://ds-homes/foto-interiores/shell_v16mid/2.webp',
    },
    storage = 500,
    spawnHeading = 59.53,
    exitOffsets = { 12.99, -6.08, -0.49 },
    chestOffsets = { 10.67, -0.60, -0.49 },
    lootSpots = {
      { offset = { 8.0, -3.0, -0.49 },  label = "Mesa de escritorio" },
      { offset = { 14.0, -1.0, -0.49 }, label = "Estante" },
      { offset = { 11.0, 2.0, -0.49 },  label = "Criado-mudo" },
    }
  },
  ["shell_frankaunt"] = {
    title = "Casa Média",
    price = 150000,
    bedrooms = 4,
    bathrooms = 3,
    images = {
      'nui://ds-homes/foto-interiores/shell_frankaunt/1.webp',
      'nui://ds-homes/foto-interiores/shell_frankaunt/2.webp',
      'nui://ds-homes/foto-interiores/shell_frankaunt/3.webp',
      'nui://ds-homes/foto-interiores/shell_frankaunt/4.webp',
      'nui://ds-homes/foto-interiores/shell_frankaunt/5.webp',
      'nui://ds-homes/foto-interiores/shell_frankaunt/6.webp',
    },
    storage = 500,
    spawnHeading = 59.53,
    exitOffsets = { 4.52, -3.0, -0.57 },
    chestOffsets = { -4.34, 3.68, -0.56 },
    lootSpots = {
      { offset = { 0.0, 1.0, -0.57 },  label = "Comoda" },
      { offset = { -3.0, 5.0, -0.57 }, label = "Armario" },
      { offset = { 6.0, -1.0, -0.57 }, label = "Gaveta" },
    }
  },
  ["creative_simple"] = {
    title = "Loft de Luxo",
    price = 200000,
    bedrooms = 4,
    bathrooms = 3,
    images = {
      'nui://ds-homes/foto-interiores/creative_simple/1.webp',
      'nui://ds-homes/foto-interiores/creative_simple/2.webp',
    },
    storage = 500,
    spawnHeading = 59.53,
    exitOffsets = { 1.02, -6.17, 1.00 },
    chestOffsets = { -2.35, -4.37, 1.00 },
    lootSpots = {
      { offset = { 3.0, -3.0, 1.00 },  label = "Mesa" },
      { offset = { -1.0, -8.0, 1.00 }, label = "Estante" },
      { offset = { 4.0, 0.0, 1.00 },   label = "Cofre" },
    }
  },
  ["creative_modern"] = {
    title = "Hotel de Luxo",
    price = 250000,
    bedrooms = 4,
    bathrooms = 3,
    images = {
      'nui://ds-homes/foto-interiores/creative_modern/1.webp',
      'nui://ds-homes/foto-interiores/creative_modern/2.webp',
      'nui://ds-homes/foto-interiores/creative_modern/3.webp',
    },
    storage = 500,
    spawnHeading = 59.53,
    exitOffsets = { 4.17, -4.33, -0.37 },
    chestOffsets = { -0.46, -1.96, -0.37 }
  },
  ["creative_mansion"] = {
    title = "Cobertura",
    price = 300000,
    bedrooms = 4,
    bathrooms = 3,
    images = {
      'nui://ds-homes/foto-interiores/creative_mansion/1.png',
      'nui://ds-homes/foto-interiores/creative_mansion/2.png',
    },
    storage = 500,
    spawnHeading = 59.53,
    exitOffsets = { -1.49, -9.47, 1.94 },
    chestOffsets = { 9.69, -2.51, 1.33 }
  },
  ["shell_ranch"] = {
    title = "Rancho",
    price = 180000,
    bedrooms = 4,
    bathrooms = 3,
    images = {
      'nui://ds-homes/foto-interiores/shell_ranch/1.webp',
      'nui://ds-homes/foto-interiores/shell_ranch/2.webp',
      'nui://ds-homes/foto-interiores/shell_ranch/3.webp',
    },
    storage = 500,
    spawnHeading = 59.53,
    exitOffsets = { 4.27, -3.25, -1.43 },
    chestOffsets = { -5.94, 2.79, -1.42 }
  },
  ["shell_michael"] = {
    title = "Mansão",
    price = 500000,
    bedrooms = 4,
    bathrooms = 3,
    images = {
      'nui://ds-homes/foto-interiores/shell_michael/1.webp',
      'nui://ds-homes/foto-interiores/shell_michael/2.webp',
      'nui://ds-homes/foto-interiores/shell_michael/3.webp',
      'nui://ds-homes/foto-interiores/shell_michael/4.webp',
      'nui://ds-homes/foto-interiores/shell_michael/5.webp',
      'nui://ds-homes/foto-interiores/shell_michael/6.webp',
      'nui://ds-homes/foto-interiores/shell_michael/7.webp',
      'nui://ds-homes/foto-interiores/shell_michael/8.webp',
    },
    storage = 500,
    spawnHeading = 59.53,
    exitOffsets = { -9.53, -4.95, -4.06 },
    chestOffsets = { -3.96, -4.72, 0.52 },
    lootSpots = {
      { offset = { -5.0, -2.0, -4.06 }, label = "Gaveta" },
      { offset = { -2.0, 3.0, -4.06 },  label = "Estante" },
      { offset = { -8.0, -8.0, 0.52 },  label = "Cofre" },
    }
  },
  ["shell_office1"] = {
    title = "Escritório",
    price = 100000,
    bedrooms = 4,
    bathrooms = 3,
    images = {
      'nui://ds-homes/foto-interiores/shell_office1/1.webp',
      'nui://ds-homes/foto-interiores/shell_office1/2.webp',
      'nui://ds-homes/foto-interiores/shell_office1/3.webp',
    },
    storage = 500,
    spawnHeading = 59.53,
    exitOffsets = { -3.7692504882812, 3.4852685546875, -0.5 },
    chestOffsets = { 1.49, -7.08, -0.72 }
  },
}

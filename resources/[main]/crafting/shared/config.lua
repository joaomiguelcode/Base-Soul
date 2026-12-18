CraftingConfig = CraftingConfig or {}

-- =========================================================
-- SISTEMA DE SLOTS DE PRODUÇÃO 
-- =========================================================
CraftingConfig.ProductionSlotsEnabled = false

CraftingConfig.MaxSlots = 6

CraftingConfig.SlotCosts = {
    5000000,   -- 1º slot
    7000000,   -- 2º slot
    9000000,   -- 3º slot
    11000000,  -- 4º slot
    13000000,  -- 5º slot
}

-- =========================================================
-- SISTEMA DE UPGRADES DE TEMPO 
-- =========================================================

CraftingConfig.TimeUpgradeEnabled = false

CraftingConfig.MaxTimeUpgradeSlots = 3

CraftingConfig.TimeUpgradeCosts = {
    10000000,  -- 1º upgrade
    15000000,  -- 2º upgrade
    20000000,  -- 3º upgrade
}

CraftingConfig.TimeReductionPerUpgrade = 2

CraftingConfig.TimeUpgradeMinTime = 1

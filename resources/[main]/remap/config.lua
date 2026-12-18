Config = {}
-----------------------------------------------------------------------------------------------------------------------------------------
-- Permission System
-----------------------------------------------------------------------------------------------------------------------------------------
Config.UsePermissionSystem = false
Config.Permission = ""
-----------------------------------------------------------------------------------------------------------------------------------------
-- Limits
-----------------------------------------------------------------------------------------------------------------------------------------
Config.Limits = {
    motorForce = { min = 0.1, max = 0.30, default = 0.25 },
    curveForce = { min = 20.0, max = 25.0, default = 22.5 },
    brakeForce = { min = 0.1, max = 5.0, default = 0.3 },
    lowTraction = { min = 0.1, max = 0.5, default = 0.3 },
    frontTraction = { min = 0.28, max = 0.68, default = 0.48 },
    upshiftSpeed = { min = 5.0, max = 9.0, default = 7.0 },
    downshiftSpeed = { min = 4.0, max = 8.0, default = 6.0 }
}

function Config.GetDefaults()
    local defaults = {}
    for key, data in pairs(Config.Limits) do
        defaults[key] = data.default
    end
    return defaults
end
-----------------------------------------------------------------------------------------------------------------------------------------
-- Notifys
-----------------------------------------------------------------------------------------------------------------------------------------
Config.Messages = {
    NoPermission = "Você não tem permissão para usar o sistema de remap!",
    NotInVehicle = "Você precisa estar em um veículo!",
    NotDriver = "Você precisa ser o motorista!",
    ConfigApplied = "Modificações aplicadas.",
    ConfigReset = "Configuração padrão restaurada!",
    ConfigImported = "Configuração importada!",
    InvalidCode = "Código inválido!",
}
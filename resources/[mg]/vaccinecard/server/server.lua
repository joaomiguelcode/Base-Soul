local Proxy = module("vrp", "lib/Proxy")
local Tunnel = module("vrp", "lib/Tunnel")

vRP = Proxy.getInterface("vRP")

local src = {}
local cln = {}

Proxy.addInterface("vaccinecard", src)
Tunnel.bindInterface("vaccinecard", cln)

-------------------------------------------------------------------------
-- BANCO DE DADOS
-------------------------------------------------------------------------
AddEventHandler("onResourceStart", function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end

    exports.oxmysql:query([[
        CREATE TABLE IF NOT EXISTS `vacinas` (
            `id`              INT AUTO_INCREMENT PRIMARY KEY,
            `user_id`         INT NOT NULL,
            `nome_vacina`     VARCHAR(100) NOT NULL,
            `dose`            VARCHAR(30) NOT NULL,
            `data_aplicacao`  DATE NOT NULL,
            `aplicado_por`    VARCHAR(100) NOT NULL,
            `created_at`      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
            INDEX `idx_user_id` (`user_id`)
        )
    ]], {})

    vRP.Prepare("vaccinecard/get_vaccines",
        "SELECT nome_vacina, dose, DATE_FORMAT(data_aplicacao,'%d/%m/%Y') AS data_aplicacao, aplicado_por "..
        "FROM vacinas WHERE user_id = @user_id ORDER BY data_aplicacao DESC LIMIT 12")

    vRP.Prepare("vaccinecard/check_duplicate",
        "SELECT id FROM vacinas WHERE user_id = @user_id AND LOWER(nome_vacina) = LOWER(@nome_vacina) AND dose = @dose LIMIT 1")

    vRP.Prepare("vaccinecard/insert_vaccine",
        "INSERT INTO vacinas (user_id, nome_vacina, dose, data_aplicacao, aplicado_por) "..
        "VALUES (@user_id, @nome_vacina, @dose, @data_aplicacao, @aplicado_por)")
end)

-------------------------------------------------------------------------
-- PROXY
-------------------------------------------------------------------------
function src.GetVaccines(Passport)
    return vRP.Query("vaccinecard/get_vaccines", { user_id = Passport }) or {}
end

-------------------------------------------------------------------------
-- TUNNEL
-------------------------------------------------------------------------
function cln.BuscarPaciente(data)
    local targetId = parseInt(data.user_id)
    if not targetId or targetId <= 0 then
        return { success = false, error = "ID inválido" }
    end

    local identity = vRP.Identity(targetId)
    if not identity then
        return { success = false, error = "Paciente não encontrado ou offline" }
    end

    return { success = true, name = identity.name .. " " .. identity.name2, user_id = targetId }
end

function cln.RegistrarVacina(data)
    local source = source

    -- if exports["cerberus"] then
    --     if not exports["cerberus"]:SafeEvent(source, "vaccinecard:registrar", { time = 10 }) then
    --         return { success = false, error = "Aguarde antes de registrar novamente" }
    --     end
    -- end

    local targetId   = parseInt(data.user_id)
    local nomeVacina = tostring(data.nome_vacina or ""):match("^%s*(.-)%s*$")
    local dose       = tostring(data.dose or "")
    local dataAplic  = tostring(data.data_aplicacao or "")

    if not targetId or targetId <= 0 then
        return { success = false, error = "ID de paciente inválido" }
    end
    if nomeVacina == "" or dose == "" or dataAplic == "" then
        return { success = false, error = "Preencha todos os campos obrigatórios" }
    end
    if not Config.VacinasValidas[nomeVacina] then
        return { success = false, error = "Vacina inválida" }
    end
    if not Config.DosesValidas[dose] then
        return { success = false, error = "Dose inválida" }
    end

    local targetIdentity = vRP.Identity(targetId)
    if not targetIdentity then
        return { success = false, error = "Paciente não encontrado" }
    end

    local existing = vRP.Query("vaccinecard/check_duplicate", {
        user_id = targetId, nome_vacina = nomeVacina, dose = dose
    })
    if existing and #existing > 0 then
        return { success = false, error = "Esta vacina + dose já foi registrada para este paciente" }
    end

    local Passport    = vRP.Passport(source)
    local appIdentity = Passport and vRP.Identity(Passport)
    local aplicadoPor = appIdentity and (appIdentity.name .. " " .. appIdentity.name2) or "Desconhecido"

    vRP.Query("vaccinecard/insert_vaccine", {
        user_id        = targetId,
        nome_vacina    = nomeVacina,
        dose           = dose,
        data_aplicacao = dataAplic,
        aplicado_por   = aplicadoPor,
    })

    local targetSource = vRP.Source(targetId)
    if targetSource then
        TriggerClientEvent("Notify", targetSource, "success",
            "Nova vacina registrada no seu cartão de vacinação.", false, 5000)
    end

    return { success = true, aplicado_por = aplicadoPor }
end

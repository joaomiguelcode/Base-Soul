------------------------------------------------------------------------------------------------------------------------  
-- # notify: função de notificação.
------------------------------------------------------------------------------------------------------------------------ 


local lang = {

    --[[
        Formato:
        ["key"] = { -- NÃO ALTERE A KEY
            "Mensagem",
            "estilo"
        }  
    --]]

    ["INVALID_IDENTITY"] = {
        "Identidade inválida.",
        "negado"
    },
    
    ["BONUS_RECEIVED"] = {
        "Você recebeu um bônus por horas trabalhadas de R$ @value. Parabéns!",
        "sucesso"
    },

    ["INVALID_LEVEL"] = {
        "Nível insuficiente, melhore sua carreira para trabalhar neste emprego!",
        "negado"
    },

    ["UNAVAILABLE_PROFISSION"] = {
        "A profissão escolhida não está disponível no momento.",
        "negado"
    },

    ["ALREADY_ARE_IN_A_PROFISSION"] = {
        "Você já está em uma profissão. Encerre o serviço antes de entrar em outra.",
        "negado"
    },

    ["YOU_ARENT_WORKING"] = {
        "Você não está trabalhando!",
        "negado"
    },


}

notify = function(src,msgKey,extras)

    if not lang[msgKey] then
        return
    end

    local msg = lang[msgKey][1]
    local style = lang[msgKey][2]
    local time = lang[msgKey][3] or 3000
    if extras and type(extras) == "table" then
        for i,v in pairs(extras) do
            msg = msg:gsub(i,v)
        end
    end

    if IsDuplicityVersion() then
        -- # server
        if not src or src == 0 then
            return
        end
        TriggerClientEvent("Notify",src,style,msg,time)
    else
        -- # client
        TriggerEvent("Notify",style,msg,time)
    end

end
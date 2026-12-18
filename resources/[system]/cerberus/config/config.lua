local config = {
    webhook = "https://ptb.discord.com/api/webhooks/1444874173120778250/zsDJsO2vPd8npJQupm5bCwhHwS58-roz3xCCmmqsy7Zb9nm5AN4SLEPQoDDAvPJLeAQq",
    defaultTime = 30, -- tempo padrão por requisição
    interPorDetect = 15, -- intervalo de tempo para contar uma suspeita
    suspectCount = 4, -- quantidade de suspeitas para banir
    blockThreshold = 1, -- quantas suspeitas antes de bloquear (retornar true)
    logThreshold = 1, -- quantas suspeitas antes de mostrar logs

    BlackListEvents = {
        "robberys:part1",
        "robberys:part2",
        "robberys:part3"
    },
}

config.modules = {
    banned = false,
    safeEvent = true,
    analytics = true,
}

return config
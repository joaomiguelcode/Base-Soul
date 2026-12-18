
Design = {
    Size = 1.3 -- Aumente gradativamente para aumentar o tamanho do radio na tela do jogador
}

ItemName = 'radio'
VoipType = 'pma'
Commands = {
    name = 'handleRadioDirection',
    binds = {
        'PAGEUP',
        'PAGEDOWN'
    }
}

Marker = {
    r = 0,
    g = 200,
    b = 100,
    a = 100
}

Config = {
    maxFrequencys = 25,
    serverName = 'SOUL',
    defaultVolume = 100,
    PrivateFrequencys = {}
}

Notify = {
    ["success"] = 'success',
    ['aviso'] = 'important',
    ['erro'] = 'negado'
}
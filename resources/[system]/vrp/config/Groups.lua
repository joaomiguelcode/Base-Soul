-----------------------------------------------------------------------------------------------------------------------------------------
-- GROUPS
-----------------------------------------------------------------------------------------------------------------------------------------
Groups = {
    -----------------------------------------------------------------------------------------------------------------------------------------
    -- FRAMEWORK / SISTEMA
    -----------------------------------------------------------------------------------------------------------------------------------------
    ["HPIALL"] = {
        ["Parent"] = {
            ["Hpi01"] = true,
            ["Hpi02"] = true,
            ["Hpi03"] = true,
            ["Hpi04"] = true,
            ["Hpi05"] = true,
        },
        ["Hierarchy"] = { "Membro" },
        ["Service"] = {},
    },
    ["Ilegal"] = {
        ["Parent"] = {
            ["Cupula"] = true,
            ["Droga01"] = true,
            ["Droga02"] = true,
            ["Droga03"] = true,
            ["Droga04"] = true,
            ["Droga05"] = true,
            ["Droga06"] = true,
            ["Droga07"] = true,
            ["Droga08"] = true,
            ["Droga09"] = true,
            ["Droga10"] = true,

            ["Hpi01"] = true,
            ["Hpi02"] = true,
            ["Hpi03"] = true,
            ["Hpi04"] = true,
            ["Hpi05"] = true,

            ["Contrabando01"] = true,
            ["Contrabando02"] = true,
            ["Contrabando03"] = true,
            ["Contrabando04"] = true,
            ["Contrabando05"] = true,
            ["Contrabando06"] = true,
            ["Contrabando07"] = true,
            ["Contrabando08"] = true,
            ["Contrabando09"] = true,
            ["Contrabando10"] = true,

            ["Lavagem01"] = true,
            ["Lavagem02"] = true,
            ["Lavagem03"] = true,
            ["Lavagem04"] = true,
            ["Lavagem05"] = true,
            ["Lavagem06"] = true,

            ["Desmanche01"] = true,
            ["Desmanche02"] = true,
            ["Desmanche03"] = true,
            ["Desmanche04"] = true,
            ["Desmanche05"] = true,
            ["Desmanche06"] = true,

            ["Muni01"] = true,
            ["Muni02"] = true,
            ["Muni03"] = true,
            ["Muni04"] = true,
            ["Muni05"] = true,
            ["Muni06"] = true,

            ["Arma01"] = true,
            ["Arma02"] = true,
            ["Arma03"] = true,
            ["Arma04"] = true,
            ["Arma05"] = true,
            ["Arma06"] = true,
        },
        ["Hierarchy"] = { "Membro" },
        ["Service"] = {},
    },
    -----------------------------------------------------------------------------------------------------------------------------------------
    -- FRAMEWORK / SISTEMA
    -----------------------------------------------------------------------------------------------------------------------------------------
    ["Clevel"] = {
        ["Parent"] = {
            ["Clevel"] = true
        },
        ["Hierarchy"] = { "C-Level" },
        ["Salary"] = { 25000 },
        ["Name"] = "Staff",
        ["Service"] = {}
    },

    ["Admin"] = {
        ["Parent"] = {
            ["Admin"] = true
        },
        ["Hierarchy"] = { "C-Level", "Administrador", "Supervisor/Head Staff", "Moderador", "Suporte" },
        ["Salary"] = { 5500, 3500, 2500, 2500, 1500 },
        ["Name"] = "Staff",
        ["Service"] = {}
    },

    ["VAR"] = {
        ["Parent"] = {
            ["VAR"] = true
        },
        ["Hierarchy"] = { "VAR" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Clothes"] = {
        ["Parent"] = {
            ["Clothes"] = true
        },
        ["Hierarchy"] = { "Clothes", "Acesso" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["DevClothes"] = {
        ["Parent"] = {
            ["DevClothes"] = true
        },
        ["Hierarchy"] = { "DevClothes" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["SocialMedia"] = {
        ["Parent"] = {
            ["SocialMedia"] = true
        },
        ["Hierarchy"] = { "SocialMedia" },
        ["Salary"] = {},
        ["Service"] = {}
    },


    ["EquipeStreamer"] = {
        ["Parent"] = {
            ["EquipeStreamer"] = true
        },
        ["Hierarchy"] = { "EquipeStreamer" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Eventos"] = {
        ["Parent"] = {
            ["Eventos"] = true,
        },
        ["Hierarchy"] = { "Eventos" },
        ["Salary"] = { 10000 },
        ["Name"] = "Staff Eventos",
        ["Service"] = {}
    },

    ["Prefeitura"] = {
        ["Parent"] = {
            ["Prefeitura"] = true
        },
        ["Hierarchy"] = { "Prefeita", "Vice-Prefeita" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Peds"] = {
        ["Parent"] = {
            ["Peds"] = true,
        },
        ["Hierarchy"] = { "Respkids" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["DjEscolinha"] = {
        ["Parent"] = {
            ["DjEscolinha"] = true,
        },
        ["Hierarchy"] = { "DjEscolinha" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["RespHp"] = {
        ["Parent"] = {
            ["RespHp"] = true,
            ["Paramedic01"] = true,
            ["Paramedic02"] = true,
        },
        ["Hierarchy"] = { "RespHp" },
        ["Salary"] = {},
        ["Service"] = {}
    },
    ["RespRestaurante"] = {
        ["Parent"] = {
            ["RespRestaurante"] = true,
        },
        ["Hierarchy"] = { "RespRestaurante" },
        ["Salary"] = {},
        ["Service"] = {}
    },
    ["RespMec"] = {
        ["Parent"] = {
            ["RespMec"] = true,
            ["Mechanic01"] = true,
            ["Mechanic02"] = true,
        },
        ["Hierarchy"] = { "RespMec" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Resetchar"] = {
        ["Parent"] = {
            ["Resetchar"] = true
        },
        ["Hierarchy"] = { "Resetchar" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work"
    },

    ["Judficha"] = {
        ["Parent"] = {
            ["Judficha"] = true
        },
        ["Hierarchy"] = { "Judficha" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work"
    },

    -----------------------------------------------------------------------------------------------------------------------------------------
    -- GRUPOS DE EMERGÊNCIA
    -----------------------------------------------------------------------------------------------------------------------------------------

    ["Emergency"] = {
        ["Parent"] = {
            ["Police"] = true,
            ["Paramedic01"] = true,
            ["Paramedic02"] = true,
            ["Socorrista"] = true,
            ["Bombeiro"] = true,
        },
        ["Hierarchy"] = { "Diretor", "Vice Diretor(a)", "Coordenador(a)", "Supervisor(a)", "Médico(a) Chefe", "Médico(a) Especialista", "Médico(a)", "Enfermeiro", "Estagiário", "Jovem aprendiz" },
        ["Salary"] = { 6500, 6000, 5500, 5000, 4500, 4000, 3500, 3000, 2500, 2000 },
        ["Service"] = {}
    },

    -----------------------------------------------------------------------------------------------------------------------------------------
    -- POLÍCIA
    -----------------------------------------------------------------------------------------------------------------------------------------
    ["Police"] = {
        ["Parent"] = {
            ["Police"] = true
        },
        ["Hierarchy"] = { "SSP", "Corregedoria", "Comando Geral", "Coronel", "Tenente-Coronel", "Major", "Capitão", "1ºTenente", "2ºTenente", "Aspirante", "Sub-Tentente", "1ºSargento", "2ºSargento", "3ºSargento", "Cabo", "Soldado", "Recruta" },
        ["Salary"] = { 32500, 32500, 32500, 31500, 30500, 29500, 28500, 27500, 26500, 25500, 24500, 23500, 22500, 21500, 20500, 19500, 18000 },
        ["Service"] = {},
   
        ["Type"] = "Work",
        ["Name"] = "D.P.S",
        ["Level"] = "Principal",
        ["JoinService"] = false,
        ['RequestService'] = true,
   
    },

    ["Altocomando"] = {
        ["Parent"] = {
            ["Altocomando"] = true
        },
        ["Hierarchy"] = { "SSP", "Corregedoria", "Comando Geral", "Comando", "Alto Comando" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Alto Comando",
        ["JoinService"] = false
    },

    ["UICR"] = {
        ["Parent"] = {
            ["UICR"] = true
        },
        ["Hierarchy"] = { "Alto Comando", "Comando", "Sub Comando", "Coordenador MAP", "Coordenador REC", "Instrutor", "Auxiliar" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Alto Comando",
        ["JoinService"] = false
    },

    ["GOT"] = {
        ["Parent"] = {
            ["GOT"] = true
        },
        ["Hierarchy"] = { "Altocomando", "Comando", "Subcomando", "Coordenador", "Executor", "Operador", "Membro", "Probatório" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["JoinService"] = false
    },

    ["COE"] = {
        ["Parent"] = {
            ["COE"] = true
        },
        ["Hierarchy"] = { "Comando", "Sub Comando", "Diretor", "Supervisor", "Coordenador", "Instrutor", "Operador Tático", "Agente Tático", "Probatório" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["JoinService"] = false
    },

    ["GRR"] = {
        ["Parent"] = {
            ["GRR"] = true
        },
        ["Hierarchy"] = { "Comando", "Sub Comando", "Coordenador", "Piloto Veterano", "Piloto Oficial", "Piloto", "Piloto Estagiário", "Piloto Probatório" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["JoinService"] = false
    },

    ["ROCAM"] = {
        ["Parent"] = {
            ["ROCAM"] = true
        },
        ["Hierarchy"] = { "Altocomando", "Comando", "Sub Comando", "Instrutor", "Piloto Veterano", "Piloto Oficial", "Probatório" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["JoinService"] = false
    },

    ["GRA"] = {
        ["Parent"] = {
            ["GRA"] = true
        },
        ["Hierarchy"] = { "Alto Comando", "Comando", "Subcomando", "Coordenador", "Instrutor", "Piloto Comandante", "Piloto Sênior", "Piloto", "Co-piloto", "Piloto Cadete", "Piloto Probatório" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["JoinService"] = false
    },

    ["APH"] = {
        ["Parent"] = {
            ["APH"] = true
        },
        ["Hierarchy"] = { "Altocomando", "APH" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["JoinService"] = false
    },

    ["DIP"] = {
        ["Parent"] = {
            ["DIP"] = true
        },
        ["Hierarchy"] = { "Altocomando", "Comando", "Sub-Comando", "Supervisor", "Chefe de Inteligência", "Chefe de Operação", "Invetigador Geral", "Secretário", "Coordenador", "Agt Especial", "Agt Sênior", "Agnte", "Aspirante", "Estagiário" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["JoinService"] = false
    },

    -----------------------------------------------------------------------------------------------------------------------------------------
    -- HOSPITAIS / MÉDICOS
    -----------------------------------------------------------------------------------------------------------------------------------------

    ["Paramedic01"] = {
        ["Parent"] = {
            ["Paramedic01"] = true
        },
        ["Hierarchy"] = { "Diretor", "Vice Diretor", "Coordenador", "Supervisor", "Médico Especialista", "Médico Residente", "Médico Interno/Enfermeiro", "Estagiário", "Jovem Aprendiz" },
        ["Salary"] = { 8500, 8000, 7500, 7000, 6500, 6000, 5500, 5350, 5000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Hospital Sul",
        ["Level"] = "Principal",
        ["JoinService"] = false
    },

    ["AssistenteSocial"] = {
        ["Parent"] = {
            ["AssistenteSocial"] = true
        },
        ["Hierarchy"] = { "Líder", "Gerente", "Membro" },
        ["Salary"] = { 1000, 1000, 1000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Assistente Social",
        ["Level"] = "Secondary",
        ["JoinService"] = false
    },

    ["Paramedic02"] = {
        ["Parent"] = {
            ["Paramedic02"] = true
        },
        ["Hierarchy"] = { "Diretor(a)", "Vice Diretor(a)", "Coordenador(a)", "Supervisor(a)", "Médico(a) Especialista", "Médico(a)", "Enfermeiro", "Jovem aprendiz", "Estagiário" },
        ["Salary"] = { 20000, 19000, 18000, 17000, 16000, 15000, 14000, 13000, 12000, 11000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Hospital Norte",
        ["Level"] = "Principal",
        ["JoinService"] = false
    },

    ["Bombeiro"] = {
        ["Parent"] = {
            ["Bombeiro"] = true
        },
        ["Hierarchy"] = { "Comando", "Tenente Coronel", "Major", "Capitão", "Tenente", "SubTenente", "Sargento", "Cabo", "Soldado", "Aluno", "Jovem Aprendiz" },
        ["Salary"] = { 22000, 20000, 19500, 19000, 18500, 18000, 17500, 17000, 16500, 16000, 15500 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Bombeiro",
        ["Level"] = "Principal",
        ["JoinService"] = false,
        ['RequestService'] = true,
    },
    ---------------------- RESTAURANTES -----
    ["Minichefs"] = {
        ["Parent"] = {
            ["Minichefs"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sub Chefe", "Gerente", "Membro" },
        ["Salary"] = { 1500, 1500, 1000, 500 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Minichefs",
        ["Level"] = "Secondary",
        ["JoinService"] = false
    },
    ["Vanilla"] = {
        ["Parent"] = {
            ["Vanilla"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sub Chefe", "Gerente", "Membro" },
        ["Salary"] = { 1500, 1500, 1000, 500 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Vanilla",
        ["Level"] = "Secondary",
        ["JoinService"] = false
    },
    ["Paradise"] = {
        ["Parent"] = {
            ["Paradise"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sub Chefe", "Gerente", "Membro" },
        ["Salary"] = { 1500, 1500, 1000, 500 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Paradise",
        ["Level"] = "Secondary",
        ["JoinService"] = false
    },
    ["Tokyocafe"] = {
        ["Parent"] = {
            ["Tokyocafe"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sub Chefe", "Gerente", "Membro" },
        ["Salary"] = { 1500, 1500, 1000, 500 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Tokyo Café",
        ["Level"] = "Secondary",
        ["JoinService"] = false
    },
    ["Hookies"] = {
        ["Parent"] = {
            ["Hookies"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sub Chefe", "Gerente", "Membro" },
        ["Salary"] = { 1500, 1500, 1000, 500 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Hookies",
        ["Level"] = "Secondary",
        ["JoinService"] = false
    },
    ["Coffeeshop"] = {
        ["Parent"] = {
            ["Coffeeshop"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sub Chefe", "Gerente", "Membro" },
        ["Salary"] = { 1500, 1500, 1000, 500 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Coffeeshop",
        ["Level"] = "Secondary",
        ["JoinService"] = false
    },
    ------------------- RESTAURANTES -----
    ["Socorrista"] = {
        ["Parent"] = {
            ["Socorrista"] = true
        },
        ["Hierarchy"] = { "Diretor(a)", "Vice Diretor(a)", "Supervisor(a)", "Socorrista" },
        ["Salary"] = { 5500, 5000, 4500, 4350 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Socorrista",
        ["Level"] = "Secondary",
        ["JoinService"] = false
    },

    ["Cirurgia"] = {
        ["Parent"] = {
            ["Cirurgia"] = true
        },
        ["Hierarchy"] = { "Diretoria Hospital", "Coordenador(a)", "Supervisor(a)", "Cirurgião(ã)" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
    },

    ["Obstetra"] = {
        ["Parent"] = {
            ["Obstetra"] = true
        },
        ["Hierarchy"] = { "Diretoria Hospital", "Coordenador(a)", "Supervisor(a)", "Obstetra" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
    },

    -----------------------------------------------------------------------------------------------------------------------------------------
    -- MECÂNICAS
    -----------------------------------------------------------------------------------------------------------------------------------------

    ["Mechanic01"] = {
        ["Parent"] = {
            ["Mechanic01"] = true,
        },
        ["Hierarchy"] = { "Chefe", "Sub-Chefe", "Gerente", "Mecânico", "Estagiário" },
        ["Salary"] = { 4000, 3000, 2000, 1500, 1000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Autocar Sul",
        ["Level"] = "Principal",
        ["JoinService"] = false
    },

    ["Mechanic02"] = {
        ["Parent"] = {
            ["Mechanic02"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sub-Chefe", "Gerente", "Mecânico", "Estagiário" },
        ["Salary"] = { 4000, 3000, 2000, 1500, 1000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Autocar Norte",
        ["Level"] = "Principal",
        ["JoinService"] = false
    },
    -----------------------------------------------------------------------------------------------------------------------------------------
    -- SERVIÇOS TERCIÁRIOS
    -----------------------------------------------------------------------------------------------------------------------------------------
    ["Kids"] = {
        ["Parent"] = {
            ["Kids"] = true
        },
        ["Hierarchy"] = { "Kids" },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Tertiary",
        ["JoinService"] = true

    },

    ["Escolinha"] = {
        ["Parent"] = {
            ["Escolinha"] = true
        },
        ["Hierarchy"] = { "Diretor", "Vice-Diretor", "Coordenador", "Professor", "Monitor" },
        ["Salary"] = { 10000, 9000, 8000, 6000, 4000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Tertiary",
        ["JoinService"] = true
    },

    ["Jornal"] = {
        ["Parent"] = {
            ["Jornal"] = true
        },
        ["Hierarchy"] = { "Staff Resp", "Diretor", "Vice-Diretor", "Supervisor", "Jornalista", "Fotógrafo", "Assistente", "Estagiário" },
        ["Service"] = {},
        ["Salary"] = { 7500, 20000, 18000, 12000, 10000, 8000, 6500, 5000 },
        ["Type"] = "Work",
        ["Level"] = "Tertiary",
        ["JoinService"] = false
    },

    ["Juridico"] = {
        ["Parent"] = {
            ["Juridico"] = true
        },
        ["Hierarchy"] = { "Desembargador(a) Federal", "Procurador(a) Geral da Republica", "Juízes de direito", "Promotor", "Adv. Chefe", "Advogados Sênior", "Advogados Jr.", "Estagiário em Direito" },
        ["Service"] = {},
        ["Salary"] = { 20000, 19500, 19500, 18000, 17500, 16000, 15000, 10000 },
        ["Type"] = "Work",
        ["Level"] = "Tertiary",
        ["JoinService"] = false
    },
    -----------------------------------------------------------------------------------------------------------------------------------------
    -- RESTAURANTES
    -----------------------------------------------------------------------------------------------------------------------------------------
    -- ["Restaurants"] = {
    --     ["Parent"] = {
    --         ["Restaurants"] = true,
    --         ["Uwucafe"] = true,
    --         ["Minichefs"] = true,
    --         ["Paradise"] = true,
    --         ["Bakeshop"] = true,
    --         ["Vanilla"] = true
    --     },
    --     ["Hierarchy"] = { "Chefe" },
    --     ["Service"] = {}
    -- },

    ["Clubinho"] = {
        ["Parent"] = {
            ["Clubinho"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sub Chefe", "Gerente", "Escoteiro sênior","Escoteiro", "Estagiário" },
        ["Salary"] = { 6000, 6000, 5000, 4000, 3000, 2000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Tertiary",
        ["JoinService"] = false
    },
    ["Pizzathis"] = {
        ["Parent"] = {
            ["Pizzathis"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sub Chefe", "Gerente", "Membro" },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Secondary",
        ["JoinService"] = false
    },

    ["Coffeenoir"] = {
        ["Parent"] = {
            ["Coffeenoir"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sub Chefe", "Gerente", "Membro" },
        ["Service"] = {},
        ["Salary"] = { 1500, 1500, 1000, 500 },
        ["Type"] = "Work",
        ["Level"] = "Secondary",
        ["JoinService"] = false
    },
    ["Jamaicanroast"] = {
        ["Parent"] = {
            ["Jamaicanroast"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sub Chefe", "Gerente", "Membro" },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Secondary",
        ["JoinService"] = false
    },
    -----------------------------------------------------------------------------------------------------------------------------------------
    -- GRUPOS PRIVADOS
    -----------------------------------------------------------------------------------------------------------------------------------------
    ["Leah"] = {
        ["Parent"] = {
            ["Leah"] = true
        },
        ["Hierarchy"] = { "Leah", "Acesso" },
        ["Service"] = {}
    },
    ["Alice"] = {
        ["Parent"] = {
            ["Alice"] = true
        },
        ["Hierarchy"] = { "Alice", "Acesso" },
        ["Service"] = {}
    },
    ["Fade"] = {
        ["Parent"] = {
            ["Fade"] = true
        },
        ["Hierarchy"] = { "Fade", "Acesso" },
        ["Service"] = {}
    },
    ["Lysa"] = {
        ["Parent"] = {
            ["Lysa"] = true
        },
        ["Hierarchy"] = { "Lysa", "Acesso" }, -- CABELO ID 1264
        ["Service"] = {}
    },
    ["Nala"] = {
        ["Parent"] = {
            ["Nala"] = true
        },
        ["Hierarchy"] = { "Nala", "Acesso" }, -- CABELO ID 5035
        ["Service"] = {}
    },
    ["Kyomi"] = {
        ["Parent"] = {
            ["Kyomi"] = true
        },
        ["Hierarchy"] = { "Kyomi", "Acesso" }, -- CABELO ID 5102
        ["Service"] = {}
    },
    ["Vick"] = {
        ["Parent"] = {
            ["Vick"] = true
        },
        ["Hierarchy"] = { "Vick", "Acesso" }, -- CABELO ID 1837
        ["Service"] = {}
    },
    ["Jatoba"] = {
        ["Parent"] = {
            ["Jatoba"] = true
        },
        ["Hierarchy"] = { "Jatoba", "Acesso" }, -- CABELO ID 237
        ["Service"] = {}
    },
    ["Yuna"] = {
        ["Parent"] = {
            ["Yuna"] = true
        },
        ["Hierarchy"] = { "Yuna", "Acesso" },
        ["Service"] = {}
    },
    ["Kaori"] = {
        ["Parent"] = {
            ["Kaori"] = true
        },
        ["Hierarchy"] = { "Kaori", "Acesso" }, -- CABELO ID 55
        ["Service"] = {}
    },
    ["Elise"] = {
        ["Parent"] = {
            ["Elise"] = true
        },
        ["Hierarchy"] = { "Elise", "Acesso" }, -- CABELO ID 140
        ["Service"] = {}
    },
    ["Safira"] = {
        ["Parent"] = {
            ["Safira"] = true
        },
        ["Hierarchy"] = { "Safira", "Acesso" }, -- CABELO
        ["Service"] = {}
    },
    ["Gabby"] = {
        ["Parent"] = {
            ["Gabby"] = true
        },
        ["Hierarchy"] = { "Gabby", "Acesso" }, -- CABELO ID 26
        ["Service"] = {}
    },
    ["Yuki"] = {
        ["Parent"] = {
            ["Yuki"] = true
        },
        ["Hierarchy"] = { "Yuki", "Acesso" }, -- CABELO ID
        ["Service"] = {}
    },
    ["Rafa"] = {
        ["Parent"] = {
            ["Rafa"] = true
        },
        ["Hierarchy"] = { "Rafa", "Acesso" }, -- CABELO ID
        ["Service"] = {}
    },
    ["Breno"] = {
        ["Parent"] = {
            ["Breno"] = true
        },
        ["Hierarchy"] = { "Breno", "Acesso" }, -- CABELO ID
        ["Service"] = {}
    },
    ["Aoi"] = {
        ["Parent"] = {
            ["Aoi"] = true
        },
        ["Hierarchy"] = { "Aoi", "Acesso" }, -- CABELO ID 142
        ["Service"] = {}
    },
    ["Anny"] = {
        ["Parent"] = {
            ["Anny"] = true
        },
        ["Hierarchy"] = { "Anny", "Acesso" }, -- CABELO ID 672
        ["Service"] = {}
    },
    ["Kemmi"] = {
        ["Parent"] = {
            ["Kemmi"] = true
        },
        ["Hierarchy"] = { "Kemmi", "Acesso" }, -- CABELO ID 672
        ["Service"] = {}
    },
    ["RoupaCupula"] = {
        ["Parent"] = {
            ["RoupaCupula"] = true
        },
        ["Hierarchy"] = { "RoupaCupula", "Acesso" }, -- CABELO ID 672
        ["Service"] = {}
    },
    ["Juh"] = {
        ["Parent"] = {
            ["Juh"] = true
        },
        ["Hierarchy"] = { "Juh", "Acesso" }, -- CABELO ID 672
        ["Service"] = {}
    },
    ["Marie"] = {
        ["Parent"] = {
            ["Marie"] = true
        },
        ["Hierarchy"] = { "Marie", "Acesso" }, -- CABELO ID 672
        ["Service"] = {}
    },
    ["Samuk"] = {
        ["Parent"] = {
            ["Samuk"] = true
        },
        ["Hierarchy"] = { "Samuk", "Acesso" }, -- CABELO ID 672
        ["Service"] = {}
    },
    -----------------------------------------------------------------------------------------------------------------------------------------
    -- TAGSOUL
    ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
    ["TagSoul"] = {
        ["Parent"] = {
            ["TagSoul"] = true
        },
        ["Hierarchy"] = { "TagSoul" },
        ["Salary"] = { 500 },
        ["Service"] = {}
    },
    ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
    -- INFLUENCERS / CRIADORES DE CONTEÚDO
    -----------------------------------------------------------------------------------------------------------------------------------------
    ["Artista"] = {
        ["Parent"] = {
            ["Artista"] = true
        },
        ["Hierarchy"] = { "Artista" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },

    ["Influencert1"] = {
        ["Parent"] = {
            ["Influencert1"] = true
        },
        ["Hierarchy"] = { "Influencert1" },
        ["Salary"] = { 2000 },
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["Influencert2"] = {
        ["Parent"] = {
            ["Influencert2"] = true
        },
        ["Hierarchy"] = { "Influencert2" },
        ["Salary"] = { 3000 },
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["Influencert3"] = {
        ["Parent"] = {
            ["Influencert3"] = true
        },
        ["Hierarchy"] = { "Influencert3" },
        ["Salary"] = { 4000 },
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["Influencert4"] = {
        ["Parent"] = {
            ["Influencert4"] = true
        },
        ["Hierarchy"] = { "Influencert4" },
        ["Salary"] = { 5000 },
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["Influencert5"] = {
        ["Parent"] = {
            ["Influencert5"] = true
        },
        ["Hierarchy"] = { "Influencert5" },
        ["Salary"] = { 6000 },
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["InfluencerKidst1"] = {
        ["Parent"] = {
            ["InfluencerKidst1"] = true
        },
        ["Hierarchy"] = { "InfluencerKidst1" },
        ["Salary"] = { 2000 },
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["InfluencerKidst2"] = {
        ["Parent"] = {
            ["InfluencerKidst2"] = true
        },
        ["Hierarchy"] = { "InfluencerKidst2" },
        ["Salary"] = { 3000 },
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["InfluencerKidst3"] = {
        ["Parent"] = {
            ["InfluencerKidst3"] = true
        },
        ["Hierarchy"] = { "InfluencerKidst3" },
        ["Salary"] = { 4000 },
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["InfluencerKidst4"] = {
        ["Parent"] = {
            ["InfluencerKidst4"] = true
        },
        ["Hierarchy"] = { "InfluencerKidst4" },
        ["Salary"] = { 5000 },
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["InfluencerKidst5"] = {
        ["Parent"] = {
            ["InfluencerKidst5"] = true
        },
        ["Hierarchy"] = { "InfluencerKidst5" },
        ["Salary"] = { 6000 },
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["Fotografo"] = {
        ["Parent"] = {
            ["Fotografo"] = true
        },
        ["Hierarchy"] = { "Fotografo" },
        ["Salary"] = { 3000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Tertiary",
        ["JoinService"] = false
    },

    ["Tiktok01"] = {
        ["Parent"] = {
            ["Tiktok01"] = true
        },
        ["Hierarchy"] = { "Tiktok01" },
        ["Salary"] = { 3000 },
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["Tiktok02"] = {
        ["Parent"] = {
            ["Tiktok02"] = true
        },
        ["Hierarchy"] = { "Tiktok02" },
        ["Salary"] = { 5000 },
        ["Service"] = {},
        ["JoinService"] = true
    },
    -----------------------------------------------------------------------------------------------------------------------------------------
    -- FACÇÕES ILEGAIS - ARMAS
    -----------------------------------------------------------------------------------------------------------------------------------------

    ["Arma01"] = {
        ["Parent"] = {
            ["Arma01"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 2000, 2000, 2000, 2000, 2000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Arma02"] = {
        ["Parent"] = {
            ["Arma02"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 5000, 5000, 5000, 5000, 5000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Arma03"] = {
        ["Parent"] = {
            ["Arma03"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Service"] = {},
        ["Salary"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Arma04"] = {
        ["Parent"] = {
            ["Arma04"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Arma05"] = {
        ["Parent"] = {
            ["Arma05"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 5000, 5000, 5000, 5000, 5000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Arma06"] = {
        ["Parent"] = {
            ["Arma06"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 5000, 5000, 5000, 5000, 5000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    -----------------------------------------------------------------------------------------------------------------------------------------
    -- FACÇÕES ILEGAIS - MUNIÇÃO
    -----------------------------------------------------------------------------------------------------------------------------------------

    ["Muni01"] = {
        ["Parent"] = {
            ["Muni01"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 2000, 2000, 2000, 2000, 2000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Muni02"] = {
        ["Parent"] = {
            ["Muni02"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 5000, 5000, 5000, 5000, 5000  },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Dj"] = {
        ["Parent"] = {
            ["Dj"] = true
        },
        ["Hierarchy"] = { "Dj" },
        ["Service"] = {}
    },

    ["Races"] = {
        ["Parent"] = {
            ["Races"] = true
        },
        ["Hierarchy"] = { "Races" },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Tertiary",
    },

    ["Muni03"] = {
        ["Parent"] = {
            ["Muni03"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 5000, 5000, 5000, 5000, 5000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Muni04"] = {
        ["Parent"] = {
            ["Muni04"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 2000, 2000, 2000, 2000, 2000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Muni05"] = {
        ["Parent"] = {
            ["Muni05"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Service"] = {},
        ["Salary"] = { 2000, 2000, 2000, 2000, 2000 },
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Muni06"] = {
        ["Parent"] = {
            ["Muni06"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 2000, 2000, 2000, 2000, 2000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    -----------------------------------------------------------------------------------------------------------------------------------------
    -- FACÇÕES ILEGAIS - DESMANCHES
    -----------------------------------------------------------------------------------------------------------------------------------------

    ["Desmanche01"] = {
        ["Parent"] = {
            ["Desmanche01"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 5000, 5000, 5000, 5000, 5000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Desmanche 01",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Desmanche02"] = {
        ["Parent"] = {
            ["Desmanche02"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Service"] = {},
        ["Salary"] = { },
        ["Type"] = "Work",
        ["Name"] = "Desmanche 02",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Desmanche03"] = {
        ["Parent"] = {
            ["Desmanche03"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Service"] = {},
        ["Salary"] = { 2000, 2000, 2000, 2000, 2000 },
        ["Type"] = "Work",
        ["Name"] = "Desmanche 03",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Desmanche04"] = {
        ["Parent"] = {
            ["Desmanche04"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Desmanche 04",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Desmanche05"] = {
        ["Parent"] = {
            ["Desmanche05"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Service"] = {},
        ["Salary"] = { 5000, 5000, 5000, 5000, 5000 },
        ["Type"] = "Work",
        ["Name"] = "Desmanche 05",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Desmanche06"] = {
        ["Parent"] = {
            ["Desmanche06"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Desmanche 06",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    -----------------------------------------------------------------------------------------------------------------------------------------
    -- FACÇÕES ILEGAIS - LAVAGEM DE DINHEIRO
    -----------------------------------------------------------------------------------------------------------------------------------------

    ["Lavagem01"] = {
        ["Parent"] = {
            ["Lavagem01"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = {2000, 2000, 2000, 2000, 2000},
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Lavagem02"] = {
        ["Parent"] = {
            ["Lavagem02"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 5000, 5000, 5000, 5000, 5000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Lavagem03"] = {
        ["Parent"] = {
            ["Lavagem03"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Lavagem04"] = {
        ["Parent"] = {
            ["Lavagem04"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 5000, 5000, 5000, 5000, 5000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Lavagem05"] = {
        ["Parent"] = {
            ["Lavagem05"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 5000, 5000, 5000, 5000, 5000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Lavagem06"] = {
        ["Parent"] = {
            ["Lavagem06"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 2000, 2000, 2000, 2000, 2000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Lavagem07"] = {
        ["Parent"] = {
            ["Lavagem07"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    -----------------------------------------------------------------------------------------------------------------------------------------
    -- FACÇÕES ILEGAIS - DROGAS
    -----------------------------------------------------------------------------------------------------------------------------------------
    ["Cupula"] = {
        ["Parent"] = {
            ["Cupula"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Service"] = {},
        ["Salary"] = { 10000, 10000, 10000, 10000, 10000 },
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Droga01"] = {
        ["Parent"] = {
            ["Droga01"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 2000, 2000, 2000, 2000, 2000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Droga02"] = {
        ["Parent"] = {
            ["Droga02"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Droga03"] = {
        ["Parent"] = {
            ["Droga03"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Droga04"] = {
        ["Parent"] = {
            ["Droga04"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Droga05"] = {
        ["Parent"] = {
            ["Droga05"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 1200, 1200, 1200, 1200, 1200 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Droga06"] = {
        ["Parent"] = {
            ["Droga06"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 2000, 2000, 2000, 2000, 2000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Droga07"] = {
        ["Parent"] = {
            ["Droga07"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 5000, 5000, 5000, 5000, 5000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Droga08"] = {
        ["Parent"] = {
            ["Droga08"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Droga09"] = {
        ["Parent"] = {
            ["Droga09"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Droga10"] = {
        ["Parent"] = {
            ["Droga10"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    -----------------------------------------------------------------------------------------------------------------------------------------
    -- FACÇÕES ILEGAIS - HPI
    -----------------------------------------------------------------------------------------------------------------------------------------
    ["Hpi01"] = {
        ["Parent"] = {
            ["Hpi01"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = {2000, 2000, 2000, 2000, 2000},
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Hpi02"] = {
        ["Parent"] = {
            ["Hpi02"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Service"] = {},
        ["Salary"] = {2000, 2000, 2000, 2000, 2000},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Hpi03"] = {
        ["Parent"] = {
            ["Hpi03"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = {2000, 2000, 2000, 2000, 2000},
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Hpi04"] = {
        ["Parent"] = {
            ["Hpi04"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Hpi05"] = {
        ["Parent"] = {
            ["Hpi05"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    -----------------------------------------------------------------------------------------------------------------------------------------
    -- FACÇÕES ILEGAIS - HPI
    -----------------------------------------------------------------------------------------------------------------------------------------
    ["Contrabando01"] = {
        ["Parent"] = {
            ["Contrabando01"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Contrabando02"] = {
        ["Parent"] = {
            ["Contrabando02"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Contrabando03"] = {
        ["Parent"] = {
            ["Contrabando03"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 5000, 5000, 5000, 5000, 5000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Contrabando04"] = {
        ["Parent"] = {
            ["Contrabando04"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 2000, 2000, 2000, 2000, 2000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Contrabando05"] = {
        ["Parent"] = {
            ["Contrabando05"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 2000, 2000, 2000, 2000, 2000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Contrabando06"] = {
        ["Parent"] = {
            ["Contrabando06"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Contrabando07"] = {
        ["Parent"] = {
            ["Contrabando07"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 5000, 5000, 5000, 5000, 5000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Contrabando08"] = {
        ["Parent"] = {
            ["Contrabando08"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Contrabando09"] = {
        ["Parent"] = {
            ["Contrabando09"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = { 5000, 5000, 5000, 5000, 5000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    ["Contrabando10"] = {
        ["Parent"] = {
            ["Contrabando10"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Gerente", "Membro", "Morador" },
        ["Salary"] = {},
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Principal",
        ["JoinService"] = true
    },

    -----------------------------------------------------------------------------------------------------------------------------------------
    -- VIPS - UTILIDADES ESPECIAIS
    -----------------------------------------------------------------------------------------------------------------------------------------
    ["Cam"] = {
        ["Parent"] = {
            ["Cam"] = true
        },
        ["Hierarchy"] = { "Acesso" },
        ["Service"] = {}
    },
    ["Roupa"] = {
        ["Parent"] = {
            ["Roupa"] = true
        },
        ["Hierarchy"] = { "Acesso" },
        ["Service"] = {}
    },
    ["Mochila"] = {
        ["Parent"] = {
            ["Mochila"] = true
        },
        ["Hierarchy"] = { "Acesso" },
        ["Service"] = {}
    },
    ["Cor"] = {
        ["Parent"] = {
            ["Cor"] = true
        },
        ["Hierarchy"] = { "Acesso" },
        ["Service"] = {}
    },
    ["Attachs"] = {
        ["Parent"] = {
            ["Attachs"] = true
        },
        ["Hierarchy"] = { "Attachs" },
        ["Service"] = {}
    },
    ["Kimetsu"] = {
        ["Parent"] = {
            ["Kimetsu"] = true
        },
        ["Hierarchy"] = { "Kimetsu" },
        ["Salary"] = { 7000 },
        ["Service"] = {}
    },
    ["Attachs2"] = {
        ["Parent"] = {
            ["Attachs2"] = true
        },
        ["Hierarchy"] = { "Attachs2" },
        ["Service"] = {}
    },
    ["Verificado"] = {
        ["Parent"] = {
            ["Verificado"] = true
        },
        ["Hierarchy"] = { "Verificado" },
        ["Service"] = {}
    },
    ["Som"] = {
        ["Parent"] = {
            ["Som"] = true
        },
        ["Hierarchy"] = { "Som" },
        ["Service"] = {}
    },
    ["Obito"] = {
        ["Parent"] = {
            ["Obito"] = true
        },
        ["Hierarchy"] = { "Obito" },
        ["Salary"] = { 3000 },
        ["Service"] = {}
    },
    -----------------------------------------------------------------------------------------------------------------------------------------
    -- VIPS - Salarios + Beneficios
    -----------------------------------------------------------------------------------------------------------------------------------------
    ["Boost"] = {
        ["Parent"] = {
            ["Boost"] = true,
            ["Roupa"] = true,
            ["Som"] = true,
            ["Attachs2"] = true
        },
        ["Hierarchy"] = { "Boost" },
        ["Salary"] = { 1000 },
        ["Service"] = {}
    },
    ["Prata"] = {
        ["Parent"] = {
            ["Prata"] = true,
            ["Roupa"] = true,
            ["Verificado"] = true
        },
        ["Hierarchy"] = { "Prata" },
        ["Salary"] = { 2000 },
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["Ouro"] = {
        ["Parent"] = {
            ["Ouro"] = true,
            ["Roupa"] = true,
            ["Attachs2"] = true,
            ["Verificado"] = true
        },
        ["Hierarchy"] = { "Ouro" },
        ["Salary"] = { 3000 },
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["Booster"] = {
        ["Parent"] = {
            ["Booster"] = true,
        },
        ["Hierarchy"] = { "Booster" },
        ["Salary"] = { 1000 },
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["Platina"] = {
        ["Parent"] = {
            ["Platina"] = true,
            ["Roupa"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true,
            ["Verificado"] = true
        },
        ["Hierarchy"] = { "Platina" },
        ["Salary"] = { 4000 },
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["preacesso"] = {
        ["Parent"] = {
            ["preacesso"] = true
        },
        ["Hierarchy"] = { "preacesso" },
        ["Salary"] = { 2500 },
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["Xtranho"] = {
        ["Parent"] = {
            ["Xtranho"] = true
        },
        ["Hierarchy"] = { "Xtranho" },
        ["Salary"] = { 9000 },
        ["Service"] = {}
    },
    ["Brasil"] = {
        ["Parent"] = {
            ["Brasil"] = true
        },
        ["Hierarchy"] = { "Brasil" },
        ["Salary"] = { 9000 },
        ["Service"] = {}
    },
    ["Valorant"] = {
        ["Parent"] = {
            ["Valorant"] = true
        },
        ["Hierarchy"] = { "Valorant" },
        ["Salary"] = { 9000 },
        ["Service"] = {}
    },
    ["Bobesponja"] = {
        ["Parent"] = {
            ["Bobesponja"] = true
        },
        ["Hierarchy"] = { "Bobesponja" },
        ["Salary"] = { 9000 },
        ["Service"] = {}
    },
    ["Chihiro"] = {
        ["Parent"] = {
            ["Chihiro"] = true
        },
        ["Hierarchy"] = { "Chihiro" },
        ["Salary"] = { 9000 },
        ["Service"] = {}
    },
    ["Ohana"] = {
        ["Parent"] = {
            ["Ohana"] = true
        },
        ["Hierarchy"] = { "Ohana" },
        ["Salary"] = { 9000 },
        ["Service"] = {}
    },
    ["Hellokitty"] = {
        ["Parent"] = {
            ["Hellokitty"] = true
        },
        ["Hierarchy"] = { "Hellokitty" },
        ["Salary"] = { 9000 },
        ["Service"] = {}
    },
    ["Labubu"] = {
        ["Parent"] = {
            ["Labubu"] = true
        },
        ["Hierarchy"] = { "Labubu" },
        ["Salary"] = { 9000 },
        ["Service"] = {}
    },
    ["Runners"] = {
        ["Parent"] = {
            ["Runners"] = true
        },
        ["Hierarchy"] = { "Runners" },
        ["Salary"] = { 8000 },
        ["Service"] = {}
    },
    ["Grinch"] = {
        ["Parent"] = {
            ["Grinch"] = true
        },
        ["Hierarchy"] = { "Grinch" },
        ["Salary"] = { 8000 },
        ["Service"] = {}
    },
    ["Natal"] = {
        ["Parent"] = {
            ["Natal"] = true
        },
        ["Hierarchy"] = { "Natal" },
        ["Salary"] = { 9000 },
        ["Service"] = {}
    },
    ["Stranger"] = {
        ["Parent"] = {
            ["Stranger"] = true
        },
        ["Hierarchy"] = { "Stranger" },
        ["Salary"] = { 9000 },
        ["Service"] = {}
    },
    ["Babystranger"] = {
        ["Parent"] = {
            ["Babystranger"] = true
        },
        ["Hierarchy"] = { "Babystranger" },
        ["Salary"] = { 6000 },
        ["Service"] = {}
    },
    ["Friends"] = {
        ["Parent"] = {
            ["Friends"] = true
        },
        ["Hierarchy"] = { "Friends" },
        ["Salary"] = { 5000 },
        ["Service"] = {}
    },
    ["Demogorgon"] = {
        ["Parent"] = {
            ["Demogorgon"] = true
        },
        ["Hierarchy"] = { "Demogorgon" },
        ["Salary"] = {},
        ["Service"] = {}
    },
    ["Caquinho"] = {
        ["Parent"] = {
            ["Caquinho"] = true
        },
        ["Hierarchy"] = { "Caquinho" },
        ["Salary"] = {},
        ["Service"] = {}
    },
    ["RespVehs"] = {
        ["Parent"] = {
            ["RespVehs"] = true
        },
        ["Hierarchy"] = { "RespVehs" },
        ["Salary"] = {},
        ["Service"] = {}
    },
    ["BestSoul"] = {
        ["Parent"] = {
            ["BestSoul"] = true
        },
        ["Hierarchy"] = { "BestSoul" },
        ["Salary"] = { 15000 },
        ["Service"] = {}
    },
    ["Babygrinch"] = {
        ["Parent"] = {
            ["Babygrinch"] = true
        },
        ["Hierarchy"] = { "Babygrinch" },
        ["Salary"] = { 5000 },
        ["Service"] = {}
    },
    ["Babynatal"] = {
        ["Parent"] = {
            ["Babynatal"] = true
        },
        ["Hierarchy"] = { "Babynatal" },
        ["Salary"] = { 6000 },
        ["Service"] = {}
    },
    ["Esmeralda"] = {
        ["Parent"] = {
            ["Esmeralda"] = true,
            ["Roupa"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true,
            ["Verificado"] = true
        },
        ["Hierarchy"] = { "Esmeralda" },
        ["Salary"] = { 5000 },
        ["Service"] = {}
    },
    ["Rubi"] = {
        ["Parent"] = {
            ["Rubi"] = true,
            ["Roupa"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true,
            ["Verificado"] = true
        },
        ["Hierarchy"] = { "Rubi" },
        ["Salary"] = { 7000 },
        ["Service"] = {}
    },
    ["Diamante"] = {
        ["Parent"] = {
            ["Diamante"] = true,
            ["Roupa"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true,
            ["Verificado"] = true
        },
        ["Hierarchy"] = { "Diamante" },
        ["Salary"] = { 9000 },
        ["Service"] = {}
    },
    ["Soul"] = {
        ["Parent"] = {
            ["Soul"] = true,
            ["Roupa"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true,
            ["Verificado"] = true
        },
        ["Hierarchy"] = { "Soul" },
        ["Salary"] = { 12000 },
        ["Service"] = {}
    },
    ["Baby"] = {
        ["Parent"] = {
            ["Baby"] = true,
            ["Verificado"] = true
        },
        ["Hierarchy"] = { "Baby" },
        ["Salary"] = { 2500 },
        ["Service"] = {}
    },
    ["Babysoul"] = {
        ["Parent"] = {
            ["Babysoul"] = true,
            ["Verificado"] = true
        },
        ["Hierarchy"] = { "Babysoul" },
        ["Salary"] = { 3000 },
        ["Service"] = {}
    },
    ["Police16"] = {
        ["Parent"] = {
            ["Police16"] = true,
            ["Roupa"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true
        },
        ["Hierarchy"] = { "Police16" },
        ["Salary"] = { 5000 },
        ["Service"] = {}
    },
    ["Police32"] = {
        ["Parent"] = {
            ["Police32"] = true,
            ["Roupa"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true
        },
        ["Hierarchy"] = { "Police32" },
        ["Salary"] = { 7000 },
        ["Service"] = {}
    },
    ["DoadorMec"] = {
        ["Parent"] = {
            ["DoadorMec"] = true,
            ["Roupa"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true
        },
        ["Hierarchy"] = { "DoadorMec" },
        ["Salary"] = { 2500 },
        ["Service"] = {}
    },
    ["DoadorHp"] = {
        ["Parent"] = {
            ["DoadorHp"] = true,
            ["Roupa"] = true
        },
        ["Hierarchy"] = { "DoadorHp" },
        ["Salary"] = { 2500 },
        ["Service"] = {}
    },
    --------------
    ["Advanced"] = {
        ["Parent"] = {
            ["Advanced"] = true
        },
        ["Hierarchy"] = { "Advanced" },
        ["Salary"] = { 15000 },
        ["Service"] = {}
    },
    ["Slotcasa"] = {
        ["Parent"] = {
            ["Slotcasa"] = true
        },
        ["Hierarchy"] = { "Slotcasa" },
        ["Service"] = {},
    },

    ["Frank"] = {
        ["Parent"] = {
            ["Frank"] = true
        },
        ["Hierarchy"] = { "Frank" },
        ["Service"] = {},
    },

    ["Passepremium"] = {
        ["Parent"] = {
            ["Passepremium"] = true
        },
        ["Hierarchy"] = { "Passepremium" },
        ["Service"] = {}
    },

    -- Vips Facs
    ["Tier01"] = {
        ["Parent"] = {
            ["Tier01"] = true
        },
        ["Hierarchy"] = { "Tier01" },
        ["Salary"] = { 1000 },
        ["Service"] = {}
    },
    ["Tier02"] = {
        ["Parent"] = {
            ["Tier02"] = true
        },
        ["Hierarchy"] = { "Tier02" },
        ["Salary"] = { 2000 },
        ["Service"] = {}
    },
    ["Tier03"] = {
        ["Parent"] = {
            ["Tier03"] = true
        },
        ["Hierarchy"] = { "Tier03" },
        ["Salary"] = { 3000 },
        ["Service"] = {}
    },
    ["Tier04"] = {
        ["Parent"] = {
            ["Tier04"] = true
        },
        ["Hierarchy"] = { "Tier04" },
        ["Salary"] = { 4000 },
        ["Service"] = {}
    },
    ["StreamerT1"] = {
        ["Parent"] = {
            ["StreamerT1"] = true
        },
        ["Hierarchy"] = { "StreamerT1" },
        ["Salary"] = { 2500 },
        ["Service"] = {}
    },
    ["StreamerP1"] = {
        ["Parent"] = {
            ["StreamerP1"] = true
        },
        ["Hierarchy"] = { "StreamerP1" },
        ["Salary"] = { 6000 },
        ["Service"] = {}
    },
    ["StreamerT2"] = {
        ["Parent"] = {
            ["StreamerT2"] = true
        },
        ["Hierarchy"] = { "StreamerT2" },
        ["Salary"] = { 3500 },
        ["Service"] = {}
    },
    ["StreamerT3"] = {
        ["Parent"] = {
            ["StreamerT3"] = true
        },
        ["Hierarchy"] = { "StreamerT3" },
        ["Salary"] = { 5000 },
        ["Service"] = {}
    },
    ["StreamerT4"] = {
        ["Parent"] = {
            ["StreamerT4"] = true
        },
        ["Hierarchy"] = { "StreamerT4" },
        ["Salary"] = { 7000 },
        ["Service"] = {}
    },
    ["StreamerT1Ped"] = {
        ["Parent"] = {
            ["StreamerT1Ped"] = true
        },
        ["Hierarchy"] = { "StreamerT1Ped" },
        ["Salary"] = { 2500 },
        ["Service"] = {}
    },
    ["StreamerT2Ped"] = {
        ["Parent"] = {
            ["StreamerT2Ped"] = true
        },
        ["Hierarchy"] = { "StreamerT2Ped" },
        ["Salary"] = { 3500 },
        ["Service"] = {}
    },
    ["StreamerT3Ped"] = {
        ["Parent"] = {
            ["StreamerT3Ped"] = true
        },
        ["Hierarchy"] = { "StreamerT3Ped" },
        ["Salary"] = { 5000 },
        ["Service"] = {}
    },
    ["StreamerT4Ped"] = {
        ["Parent"] = {
            ["StreamerT4Ped"] = true
        },
        ["Hierarchy"] = { "StreamerT4Ped" },
        ["Salary"] = { 7000 },
        ["Service"] = {}
    },



    ["permItem"] = {
        ["Parent"] = {
            ["permItem"] = true,
        },
        ["Hierarchy"] = { "permItem" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["permTp"] = {
        ["Parent"] = {
            ["permTp"] = true,
        },
        ["Hierarchy"] = { "permTp" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["permCar"] = {
        ["Parent"] = {
            ["permCar"] = true,
        },
        ["Hierarchy"] = { "permCar" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["permGod"] = {
        ["Parent"] = {
            ["permGod"] = true,
        },
        ["Hierarchy"] = { "permGod" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["permNation"] = {
        ["Parent"] = {
            ["permNation"] = true,
        },
        ["Hierarchy"] = { "permNation" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["permKitPvp"] = {
        ["Parent"] = {
            ["permKitPvp"] = true,
        },
        ["Hierarchy"] = { "permKitPvp" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["permOutros"] = {
        ["Parent"] = {
            ["permOutros"] = true,
        },
        ["Hierarchy"] = { "permOutros" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["permAnims"] = {
        ["Parent"] = {
            ["permAnims"] = true,
        },
        ["Hierarchy"] = { "permAnims" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["permLimparinv"] = {
        ["Parent"] = {
            ["permLimparinv"] = true,
        },
        ["Hierarchy"] = { "permLimparinv" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["CrestView"] = {
        ["Parent"] = {
            ["CrestView"] = true,
        },
        ["Hierarchy"] = { "CrestView" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["HydrusMoutain"] = {
        ["Parent"] = {
            ["HydrusMoutain"] = true,
        },
        ["Hierarchy"] = { "HydrusMoutain" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["MansaoMalibu"] = {
        ["Parent"] = {
            ["MansaoMalibu"] = true,
        },
        ["Hierarchy"] = { "MansaoMalibu" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Cabana01"] = {
        ["Parent"] = {
            ["Cabana01"] = true,
        },
        ["Hierarchy"] = { "Cabana01" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Cabana02"] = {
        ["Parent"] = {
            ["Cabana02"] = true,
        },
        ["Hierarchy"] = { "Cabana02" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Cabana03"] = {
        ["Parent"] = {
            ["Cabana03"] = true,
        },
        ["Hierarchy"] = { "Cabana03" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Cabana04"] = {
        ["Parent"] = {
            ["Cabana04"] = true,
        },
        ["Hierarchy"] = { "Cabana04" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Cabana05"] = {
        ["Parent"] = {
            ["Cabana05"] = true,
        },
        ["Hierarchy"] = { "Cabana05" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Cabana06"] = {
        ["Parent"] = {
            ["Cabana06"] = true,
        },
        ["Hierarchy"] = { "Cabana06" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["MansaoSoul7"] = {
        ["Parent"] = {
            ["MansaoSoul7"] = true,
        },
        ["Hierarchy"] = { "MansaoSoul7" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["CasaBranca"] = {
        ["Parent"] = {
            ["CasaBranca"] = true,
        },
        ["Hierarchy"] = { "CasaBranca" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["mansaosoul5"] = {
        ["Parent"] = {
            ["mansaosoul5"] = true,
        },
        ["Hierarchy"] = { "mansaosoul5" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["mansaocabana"] = {
        ["Parent"] = {
            ["mansaocabana"] = true,
        },
        ["Hierarchy"] = { "mansaocabana" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["mansaosoul10"] = {
        ["Parent"] = {
            ["mansaosoul10"] = true,
        },
        ["Hierarchy"] = { "mansaosoul10" },
        ["Salary"] = {},
        ["Service"] = {}
    },


    ["Mansaodanara"] = {
        ["Parent"] = {
            ["Mansaodanara"] = true,
        },
        ["Hierarchy"] = { "Mansaodanara" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["rooftopeclipse"] = {
        ["Parent"] = {
            ["rooftopeclipse"] = true,
        },
        ["Hierarchy"] = { "rooftopeclipse" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["lakeview"] = {
        ["Parent"] = {
            ["lakeview"] = true,
        },
        ["Hierarchy"] = { "lakeview" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["permManageCars"] = {
        ["Parent"] = {
            ["permManageCars"] = true,
        },
        ["Hierarchy"] = { "permManageCars" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["permPresente"] = {
        ["Parent"] = {
            ["permPresente"] = true,
        },
        ["Hierarchy"] = { "permPresente" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["permGroup"] = {
        ["Parent"] = {
            ["permGroup"] = true,
        },
        ["Hierarchy"] = { "permGroup" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    -- PAINEL DE BLINDADOS

    ["BlindadoMaju"] = {
        ["Parent"] = {
            ["BlindadoMaju"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoCupula"] = {
        ["Parent"] = {
            ["BlindadoCupula"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },

    ["BlindadoHpi01"] = {
        ["Parent"] = {
            ["BlindadoHpi01"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoHpi02"] = {
        ["Parent"] = {
            ["BlindadoHpi02"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoHpi03"] = {
        ["Parent"] = {
            ["BlindadoHpi03"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoHpi04"] = {
        ["Parent"] = {
            ["BlindadoHpi04"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoHpi05"] = {
        ["Parent"] = {
            ["BlindadoHpi05"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoArma01"] = {
        ["Parent"] = {
            ["BlindadoArma01"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoArma02"] = {
        ["Parent"] = {
            ["BlindadoArma02"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoArma04"] = {
        ["Parent"] = {
            ["BlindadoArma04"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoArma06"] = {
        ["Parent"] = {
            ["BlindadoArma06"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoDesmanche01"] = {
        ["Parent"] = {
            ["BlindadoDesmanche01"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoDesmanche02"] = {
        ["Parent"] = {
            ["BlindadoDesmanche02"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoDesmanche03"] = {
        ["Parent"] = {
            ["BlindadoDesmanche03"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoDesmanche04"] = {
        ["Parent"] = {
            ["BlindadoDesmanche04"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoDesmanche05"] = {
        ["Parent"] = {
            ["BlindadoDesmanche05"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoDesmanche06"] = {
        ["Parent"] = {
            ["BlindadoDesmanche06"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoDroga01"] = {
        ["Parent"] = {
            ["BlindadoDroga01"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoDroga02"] = {
        ["Parent"] = {
            ["BlindadoDroga02"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoDroga03"] = {
        ["Parent"] = {
            ["BlindadoDroga03"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoDroga04"] = {
        ["Parent"] = {
            ["BlindadoDroga04"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoDroga05"] = {
        ["Parent"] = {
            ["BlindadoDroga05"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoDroga06"] = {
        ["Parent"] = {
            ["BlindadoDroga06"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoDroga07"] = {
        ["Parent"] = {
            ["BlindadoDroga07"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoDroga08"] = {
        ["Parent"] = {
            ["BlindadoDroga08"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoDroga10"] = {
        ["Parent"] = {
            ["BlindadoDroga10"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoLavagem01"] = {
        ["Parent"] = {
            ["BlindadoLavagem01"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoLavagem04"] = {
        ["Parent"] = {
            ["BlindadoLavagem04"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoLavagem06"] = {
        ["Parent"] = {
            ["BlindadoLavagem06"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },

    ["BlindadoArma03"] = {
        ["Parent"] = {
            ["BlindadoArma03"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },

    ["BlindadoArma05"] = {
        ["Parent"] = {
            ["BlindadoArma05"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },

    ["BlindadoContrabando01"] = {
        ["Parent"] = {
            ["BlindadoContrabando01"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoContrabando02"] = {
        ["Parent"] = {
            ["BlindadoContrabando02"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoContrabando03"] = {
        ["Parent"] = {
            ["BlindadoContrabando03"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoContrabando04"] = {
        ["Parent"] = {
            ["BlindadoContrabando04"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoContrabando05"] = {
        ["Parent"] = {
            ["BlindadoContrabando05"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoContrabando06"] = {
        ["Parent"] = {
            ["BlindadoContrabando06"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoContrabando10"] = {
        ["Parent"] = {
            ["BlindadoContrabando10"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoLavagem03"] = {
        ["Parent"] = {
            ["BlindadoLavagem03"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },


    ["BlindadoMuni01"] = {
        ["Parent"] = {
            ["BlindadoMuni01"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },

    ["BlindadoMuni05"] = {
        ["Parent"] = {
            ["BlindadoMuni05"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },

    ["BlindadoMuni06"] = {
        ["Parent"] = {
            ["BlindadoMuni06"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoMuni02"] = {
        ["Parent"] = {
            ["BlindadoMuni02"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoMuni03"] = {
        ["Parent"] = {
            ["BlindadoMuni03"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoDroga09"] = {
        ["Parent"] = {
            ["BlindadoDroga09"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoMuni04"] = {
        ["Parent"] = {
            ["BlindadoMuni04"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoContrabando08"] = {
        ["Parent"] = {
            ["BlindadoContrabando08"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoContrabando07"] = {
        ["Parent"] = {
            ["BlindadoContrabando07"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoContrabando09"] = {
        ["Parent"] = {
            ["BlindadoContrabando09"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },

    ["BlindadoLavagem02"] = {
        ["Parent"] = {
            ["BlindadoLavagem02"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["BlindadoLavagem05"] = {
        ["Parent"] = {
            ["BlindadoLavagem05"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sublider", "Membro" },
        ["Salary"] = {},
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["Puka"] = {
        ["Parent"] = {
            ["Puka"] = true
        },
        ["Hierarchy"] = { "Puka" },
        ["Salary"] = {},
        ["Service"] = {},
    },
    ["SRXSkip"] = {
        ["Parent"] = {
            ["SRXSkip"] = true
        },
        ["Hierarchy"] = { "SRXSkip" },
        ["Salary"] = {},
        ["Service"] = {},
    },

    ["Ariel"] = {
        ["Parent"] = {
            ["Ariel"] = true
        },
        ["Hierarchy"] = { "Ariel" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Emige"] = {
        ["Parent"] = {
            ["Emige"] = true
        },
        ["Hierarchy"] = { "Emige" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Mihzavati"] = {
        ["Parent"] = {
            ["Mihzavati"] = true
        },
        ["Hierarchy"] = { "Mihzavati" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Black"] = {
        ["Parent"] = {
            ["Black"] = true
        },
        ["Hierarchy"] = { "Black" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Pudim"] = {
        ["Parent"] = {
            ["Pudim"] = true
        },
        ["Hierarchy"] = { "Pudim" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Saraxis"] = {
        ["Parent"] = {
            ["Saraxis"] = true
        },
        ["Hierarchy"] = { "Saraxis" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Millsz"] = {
        ["Parent"] = {
            ["Millsz"] = true
        },
        ["Hierarchy"] = { "Millsz" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Danara"] = {
        ["Parent"] = {
            ["Danara"] = true
        },
        ["Hierarchy"] = { "Danara" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Nmry"] = {
        ["Parent"] = {
            ["Nmry"] = true
        },
        ["Hierarchy"] = { "Nmry" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Yamaguchi"] = {
        ["Parent"] = {
            ["Yamaguchi"] = true
        },
        ["Hierarchy"] = { "Yamaguchi" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Falkon"] = {
        ["Parent"] = {
            ["Falkon"] = true
        },
        ["Hierarchy"] = { "Falkon" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Greene"] = {
        ["Parent"] = {
            ["Greene"] = true
        },
        ["Hierarchy"] = { "Greene" },
        ["Salary"] = {},
        ["Service"] = {}
    },


    ["RespDenuncias"] = {
        ["Parent"] = {
            ["RespDenuncias"] = true
        },
        ["Hierarchy"] = { "RespDenuncias" },
        ["Salary"] = {},
        ["Service"] = {}
    },



    ["Solzinho"] = {
        ["Parent"] = {
            ["Solzinho"] = true,
            ["Verificado"] = true
        },
        ["Hierarchy"] = { "Solzinho" },
        ["Salary"] = { 7000 },
        ["Service"] = {}
    },

    ["Praiano"] = {
        ["Parent"] = {
            ["Praiano"] = true,
            ["Verificado"] = true,
            ["Roupa"] = true,
            ["Som"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true,
            ["Attachs"] = true,
            ["Mochila"] = true,

        },
        ["Hierarchy"] = { "Praiano" },
        ["Salary"] = { 10000 },
        ["Service"] = {}
    },

    ["Fnaf"] = {
        ["Parent"] = {
            ["Praiano"] = true,
            ["Verificado"] = true,
            ["Roupa"] = true,
            ["Som"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true,
            ["Attachs"] = true,
            ["Mochila"] = true,

        },
        ["Hierarchy"] = { "Fnaf" },
        ["Salary"] = { 9000 },
        ["Service"] = {}
    },

    ["Folia"] = {
        ["Parent"] = {
            ["Folia"] = true,
            ["Verificado"] = true,
            ["Roupa"] = true,
            ["Som"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true,
            ["Attachs"] = true,
            ["Mochila"] = true,

        },
        ["Hierarchy"] = { "Folia" },
        ["Salary"] = { 10000 },
        ["Service"] = {}
    },

    ["Panico"] = {
        ["Parent"] = {
            ["Panico"] = true,
            ["Verificado"] = true,
            ["Roupa"] = true,
            ["Som"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true,
            ["Attachs"] = true,
            ["Mochila"] = true,

        },
        ["Hierarchy"] = { "Panico" },
        ["Salary"] = { 9000 },
        ["Service"] = {}
    },

    ["Kwpass"] = {
        ["Parent"] = {
            ["Kwpass"] = true,
            ["Verificado"] = true,
            ["Roupa"] = true,
            ["Som"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true,
            ["Attachs"] = true,
            ["Mochila"] = true,

        },
        ["Hierarchy"] = { "Kwpass" },
        ["Salary"] = { 9000 },
        ["Service"] = {}
    },

    ["Gvypass"] = {
        ["Parent"] = {
            ["Gvypass"] = true,
            ["Verificado"] = true,
            ["Roupa"] = true,
            ["Som"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true,
            ["Attachs"] = true,
            ["Mochila"] = true,

        },
        ["Hierarchy"] = { "Gvypass" },
        ["Salary"] = { 9000 },
        ["Service"] = {}
    },

    ["Mario"] = {
        ["Parent"] = {
            ["Mario"] = true,
            ["Verificado"] = true,
            ["Roupa"] = true,
            ["Som"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true,
            ["Attachs"] = true,
            ["Mochila"] = true,

        },
        ["Hierarchy"] = { "Mario" },
        ["Salary"] = { 8000 },
        ["Service"] = {}
    },

    ["Pascoa"] = {
        ["Parent"] = {
            ["Pascoa"] = true,
            ["Verificado"] = true,
            ["Roupa"] = true,
            ["Som"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true,
            ["Attachs"] = true,
            ["Mochila"] = true,

        },
        ["Hierarchy"] = { "Pascoa" },
        ["Salary"] = { 7000 },
        ["Service"] = {}
    },

    ["Pernalonga"] = {
        ["Parent"] = {
            ["Pernalonga"] = true,
            ["Verificado"] = true,
            ["Roupa"] = true,
            ["Som"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true,
            ["Attachs"] = true,
            ["Mochila"] = true,

        },
        ["Hierarchy"] = { "Pernalonga" },
        ["Salary"] = { 8000 },
        ["Service"] = {}
    },

    ["Lola"] = {
        ["Parent"] = {
            ["Lola"] = true,
            ["Verificado"] = true,
            ["Roupa"] = true,
            ["Som"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true,
            ["Attachs"] = true,
            ["Mochila"] = true,

        },
        ["Hierarchy"] = { "Lola" },
        ["Salary"] = { 8000 },
        ["Service"] = {}
    },

    ["Lolabugs"] = {
        ["Parent"] = {
            ["Lolabugs"] = true,
            ["Verificado"] = true,
            ["Roupa"] = true,
            ["Som"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true,
            ["Attachs"] = true,
            ["Mochila"] = true,

        },
        ["Hierarchy"] = { "Lolabugs" },
        ["Salary"] = { 8000 },
        ["Service"] = {}
    },


    ["SagradoProfano"] = {
        ["Parent"] = {
            ["SagradoProfano"] = true,
            ["Verificado"] = true,
            ["Roupa"] = true,
            ["Som"] = true,
            ["Cor"] = true,
            ["Attachs2"] = true,
            ["Attachs"] = true,
            ["Mochila"] = true,

        },
        ["Hierarchy"] = { "SagradoProfano" },
        ["Salary"] = { 10000 },
        ["Service"] = {}
    },

    ["Bloquinho"] = {
        ["Parent"] = {

            ["Bloquinho"] = true,
            ["Verificado"] = true,
            ["Som"] = true,
            ["Mochila"] = true,

        },
        ["Hierarchy"] = { "Bloquinho" },
        ["Salary"] = { 10000 },
        ["Service"] = {}
    },

    ["Spkids"] = {
        ["Parent"] = {

            ["Spkids"] = true,
            ["Verificado"] = true,
            ["Som"] = true,
            ["Mochila"] = true,

        },
        ["Hierarchy"] = { "Spkids" },
        ["Salary"] = { 10000 },
        ["Service"] = {}
    },

    ["Punicao"] = {
        ["Parent"] = {
            ["Punicao"] = true
        },
        ["Hierarchy"] = { "Punicao" },
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["Punicao2"] = {
        ["Parent"] = {
            ["Punicao2"] = true
        },
        ["Hierarchy"] = { "Punicao2" },
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["Doors"] = {
        ["Parent"] = {
            ["Doors"] = true
        },
        ["Hierarchy"] = { "Doors" },
        ["Service"] = {},
        ["JoinService"] = true
    },
    ["AcessoManager"] = {
        ["Parent"] = {
            ["AcessoManager"] = true
        },
        ["Hierarchy"] = { "AcessoManager" },
        ["Service"] = {},
        ["JoinService"] = true
    },

    -- UPDATES DE MARÇO

    ["Blesseds"] = {
        ["Parent"] = {
            ["Blesseds"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sub Chefe", "Gerente", "Membro" },
        ["Salary"] = { 1500, 1500, 1000, 500 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Blesseds",
        ["Level"] = "Secondary",
        ["JoinService"] = false
    },

    ["Bahamas"] = {
        ["Parent"] = {
            ["Bahamas"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sub Chefe", "Gerente", "Membro" },
        ["Salary"] = { 1500, 1500, 1000, 500 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Bahamas",
        ["Level"] = "Secondary",
        ["JoinService"] = false
    },

    ["Yummy"] = {
        ["Parent"] = {
            ["Yummy"] = true
        },
        ["Hierarchy"] = { "Chefe", "Sub Chefe", "Gerente", "Membro" },
        ["Salary"] = { 1500, 1500, 1000, 500 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Name"] = "Yummy",
        ["Level"] = "Secondary",
        ["JoinService"] = false
    },

    ["Time1"] = {
        ["Parent"] = {
            ["Time1"] = true
        },
        ["Hierarchy"] = { "Time1" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Time2"] = {
        ["Parent"] = {
            ["Time2"] = true
        },
        ["Hierarchy"] = { "Time2" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["Yomozuki"] = {
        ["Parent"] = {
            ["Yomozuki"] = true
        },
        ["Hierarchy"] = { "Yomozuki" },
        ["Salary"] = {},
        ["Service"] = {}
    },

    ["CabanaHall"] = {
        ["Parent"] = {
            ["CabanaHall"] = true
        },
        ["Hierarchy"] = { "CabanaHall" },
        ["Salary"] = {},
        ["Service"] = {}
    },
    ["MissSoul"] = {
        ["Parent"] = {
            ["MissSoul"] = true
        },
        ["Hierarchy"] = { "MissSoul" },
        ["Salary"] = {},
        ["Service"] = {}
    },
    ["MissSimpatia"] = {
        ["Parent"] = {
            ["MissSimpatia"] = true
        },
        ["Hierarchy"] = { "MissSimpatia" },
        ["Salary"] = {},
        ["Service"] = {}
    },
    ["Tadashi"] = {
        ["Parent"] = {
            ["Tadashi"] = true
        },
        ["Hierarchy"] = { "Tadashi" },
        ["Salary"] = {},
        ["Service"] = {}
    },
    ["Clube77"] = {
        ["Parent"] = {
            ["Clube77"] = true
        },
        ["Hierarchy"] = { "Clube77" },
        ["Salary"] = {},
        ["Service"] = {}
    },
    ["HeliArma05"] = {
        ["Parent"] = {
            ["HeliArma05"] = true
        },
        ["Hierarchy"] = { "HeliArma05" },
        ["Salary"] = {},
        ["Service"] = {}
    },
    ["mansaovader"] = {
        ["Parent"] = {
            ["mansaovader"] = true
        },
        ["Hierarchy"] = { "mansaovader" },
        ["Salary"] = {},
        ["Service"] = {}
    },
    ["Ballet"] = {
        ["Parent"] = {
            ["Ballet"] = true
        },
        ["Hierarchy"] = { "Ballet" },
        ["Salary"] = {},
        ["Service"] = {}
    },
    ["Tarot"] = {
        ["Parent"] = {
            ["Tarot"] = true
        },
        ["Hierarchy"] = { "Dono", "Diretor", "Segurança", "Modelo", "Recepcionista", "Estagiário" },
        ["Salary"] = { 4000, 4000, 3000, 2500, 2000, 1000 },
        ["Service"] = {},
        ["Type"] = "Work",
        ["Level"] = "Secondary",
        ["JoinService"] = false
    },
}

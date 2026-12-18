config = {}
local object = nil

-- COMANDO PARA REALIZAR AS ANIMAÇOES /G
config.comando = "g" 

-- LISTA DE ANIMAÇOES
config.animacoes = {
	{ nome = "Otoscopio" , couple = true, otoscopio = true, request = true, dict01 = "gndostopiomedic@animations" , anim01 = "gndostopiomedic_clip", dict02 = "gndostopiopacient@animations" , anim02 = "gndostopiopacient_clip", flag01 = 15, flag02 = 15, osso = 0, ajustex = 0.0, ajustey = 0.0, ajustez = 0.0, ajusterx = 0.0, ajustery = 0.0, ajusterz = 0.0 },
	{ nome = "OtoscopioKid" , couple = true, otoscopiokid = true, request = true, dict01 = "gndkidotoscopiomedic@animations" , anim01 = "gndkidotoscopiomedic_clip", dict02 = "gndkidotoscopiopacient@animations" , anim02 = "gndkidotoscopiopacient_clip", flag01 = 15, flag02 = 15, osso = 0, ajustex = 0.0, ajustey = 0.0, ajustez = 0.0, ajusterx = 0.0, ajustery = 0.0, ajusterz = 0.0},
	{ nome = "SocorroEmpurrandoMaca" , couple = true, maca = true, request = true, dict01 = "gndempurrandomacasospackhospital@animations" , anim01 = "gndempurrandomacasospackhospital_clip", dict02 = "gnddeitadomacasocorros@animations" , anim02 = "gnddeitadomacasocorros_clip", flag01 = 49, flag02 = 15, osso = 28422, ajustex = 1.05, ajustey = 0.07, ajustez = 0.07, ajusterx = 0.0, ajustery = -3.02, ajusterz = -97.56 },
	{ nome = "SocorroMaca" , dict = "gndempurrandomacasospackhospital@animations" , anim = "gndempurrandomacasospackhospital_clip", prop = "gnd_maca_socorros", flag01 = 50 , hand = 26614, pos1 = 1.17, pos2 = -0.23, pos3 = -0.05, pos4 = -101.17, pos5 = -258.46, pos6 = 5.43},
	{ nome = "SocorroMaleta" , prop = "gnd_bag_paramedic" , flag01 = 50 , hand = 28422 , pos1 = 0.19, pos2 = -0.01, pos3 = 0.03, pos4 = 6.04 , pos5 = -87.58 , pos6 = -124.32},
	{ nome = "SocorroDesfribiladorMontado" , prop = "gnd_desfribilador_maleta" , flag01 = 50 , hand = 28422 , pos1 = 0.2, pos2 = 0.0, pos3 = 0.04, pos4 = -14.52 , pos5 = -84.7 , pos6 = 68.97},
	{ nome = "EmpurrandoCadeiraDeRodas" , couple = true, cadeiraderodas = true, request = true, dict01 = "gndempurrandochairwhell@animations" , anim01 = "gndempurrandochairwhell_clip", dict02 = "gndcadeirantepernaquebrada@animations" , anim02 = "gndcadeirantepernaquebrada_clip", flag01 = 49, flag02 = 15, osso = 28422, ajustex = 0.42, ajustey = 0.31, ajustez = -0.17, ajusterx = 125.93, ajustery = 90.33, ajusterz = -164.26},
	{ nome = "RaioXAvaliando" , dict = "gndraioxavaliando@animations" , anim = "gndraioxavaliando_clip", prop = "gnd_raio_x_paper", flag01 = 50 , hand = 28422, pos1 = 0.07, pos2 = 0.09, pos3 = -0.16, pos4 = -54.53, pos5 = 89.82, pos6 = 11.75 },
	{ nome = "EmpurrandoCadeiraDeRodasVazia" , dict = "gndempurrandochairwhell@animations" , anim = "gndempurrandochairwhell_clip", prop = "gnd_cadeira_de_rodas_prop", flag01 = 50 , hand = 28422, pos1 = 0.81, pos2 = 0.09, pos3 = -0.24, pos4 = 51.64, pos5 = -91.5, pos6 = 160.97 },
	{ nome = "PacienteTesteDedo" , dict = "gndtestdedomacapacientepackhospital@animations" , anim = "gndtestdedomacapacientepackhospital_clip", prop = "gnd_test_dedo_prop", flag01 = 15, hand = 28422, pos1 = 0.14, pos2 = 0.03, pos3 = -0.03, pos4 = -34.12, pos5 = 11.51, pos6 = -108.09 },
	{ nome = "PacienteSoro" , dict = "gndpacientecarregandosoro@animations" , anim = "gndpacientecarregandosoro_clip", prop = "gnd_prop_soro", flag01 = 50, hand = 60309, pos1 = 0.0, pos2 = -0.28, pos3 = 0.04, pos4 = -97.4, pos5 = -98.66, pos6 = 10.89 },
	{ nome = "PacienteInalacao" , dict = "gndinalacaopacientepackhospital@animations" , anim = "gndinalacaopacientepackhospital_clip", prop = "gnd_inalacao_prop", flag01 = 15 , hand = 60309, pos1 = 0.09, pos2 = 0.01, pos3 = 0.04, pos4 = -191.18, pos5 = -2.42, pos6 = 113.74 },
}
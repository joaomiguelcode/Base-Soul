-----------------------------------------------------------------------------
--------------------[ DEVELOPED BY BJORN IRONSIDE ]--------------------------
-----------------------[  Discord: bjorn_01  ]-------------------------------
-----------------------------------------------------------------------------

----- Para alterar a tecla do menu o player deve alterar a mesma na config de seu jogo (Configuraçoes/Teclado/Fivem/PainelDj)


SystemConfig = {
	["Framework"] = "CreativeNetwork",							----- VRP / VRPEX / CreativeV5  / CreativeV6 / CreativeNetwork
	["CreateCommand"] = "mesadj",							---- Defina o comando de criar aqui.
	["RemoveCommand"] = "rmesadj",						---- Defina o comando de deletar aqui.
	["UsePermTable"] = true,							---- Define se irá usar permissão para criar a mesa de DJ
	["PermTable"] = {"Dj", "DjEscolinha"}, 					---- Define as permissões caso acima esteja true
	["UsePermPanel"] = true,							---- Define se irá usar permissão para mexer no menu
	["PermPanel"] = {"Dj", "DjEscolinha"},					---- Define as permissões caso acima esteja true
	["InitialSoundValue"] = 0.2,						---- Define o som inicial de cada mesa entre 0 e 1
	["DistanceSound"] = 70, 							---- Distancia do som em metros
	["DistanceFireWork"] = 100,							---- Distancia que os fogos carregam em metros
	["Log"] = "",										---- Link de sua log (Se quiser configurar a log basta descer mais o config que tem a função)
	["LogOnlyCreate"] = false,							---- Se tiver true só irá enviar log quando a mesa for criada/removida.
}

Lights = {
	["Static"] = false, 								---- Se true as luzes ficarão em uma cor só definida abaixo.(Consequentemente reduz o consumo)
	["LeftLight"] = {255,0,0},							---- Cor da luz esquerda quando estática (R,G,B)
	["RightLight"] = {0,0,255},							---- Cor da luz direita quando estática (R,G,B)
	["DLeftLight"] = {255,0,0},							---- Cor da luz de baixo da esquerda quando estática (R,G,B)
	["DRightLight"] = {0,0,255},						---- Cor da luz de baixo da direita quando estática (R,G,B)
	["MovementDelay"] = 10,								---- Velocidade em que as luzes se movimentam, quanto menor mais rápido porém o consumo aumenta.
	["ChangeDelay"] = 300,								---- Velocidade em que a cor randomica muda, quanto menor o valor mais rapido muda porém o consumo de processamento aumenta.
}


DjAnims = {
	["CancelAnimOnExit"] = false,	---- Define se irá cancelar a animação do DJ ao sair do menu.

	["InitialDance"] = {"anim@amb@nightclub@djs@solomun@","sol_idle_ctr_mid_a_sol"},	---- Essa será a dança inicial ao entrar na mesa

	["Dances"] = {																		---- Dancas disponiveis para o player alterar, fique a vontade para adicionar/remover.
		{"anim@amb@nightclub@djs@dixon@","dixn_idle_cntr_m_dix"},
		{"anim@amb@nightclub@djs@solomun@","sol_dance_l_sol"},
		{"anim@amb@nightclub@djs@black_madonna@","dance_b_idle_a_blamadon"},
		{"anim@amb@nightclub@djs@dixon@","dixn_end_dix"},
		{"anim@amb@nightclub@djs@dixon@","dixn_idle_cntr_a_dix"},
		{"anim@amb@nightclub@djs@dixon@","dixn_idle_cntr_b_dix"},
		{"anim@amb@nightclub@djs@dixon@","dixn_idle_cntr_g_dix"},
		{"anim@amb@nightclub@djs@dixon@","dixn_idle_cntr_gb_dix"},
		{"anim@amb@nightclub@djs@dixon@","dixn_sync_cntr_j_dix"},
		{"anim@amb@nightclub@djs@dixon@","dixn_dance_open_a_dix"},
		{"anim@amb@nightclub@djs@solomun@","sol_idle_ctr_mid_a_sol"},	---- Dança inicial
	}
}


Translate = {
	["NoPerm"] = "Você não tem permissão para isto.",
	["Create"] = "Equipamento montado!",
	["Delete"] = "Equipamento desmontado!",
	["errDistance"] = "Já tem um equipamento próximo.",
	["errDelDistance"] = "Nenhum equipamento próximo.",
	["InvalidLink"] = "Musica não encontrada ou site inválido.",
	["addedMusic"] = "Musica adicionada!",
	["removedMusic"] = "Musica removida!",
	["errAdd"] = "Essa musica ja foi adicionada.",
	["SmokeOn"] = "Fumaça ligada!",
	["SmokeOff"] = "Fumaça desligada!",
	["FireworkOn"] = "Fogos ativados!",
	["FireworkOff"] = "Fogos desativados, aguarde finalizar os ultimos fogos!",
	["LightOn"] = "Luz ligada!",
	["LightOff"] = "Luz desligada!",
	["Paused"] = "Musica Pausada!",
	["UnPaused"] = "Musica Retomada!",
	["forward"] = "Musica Avançada!",
	["rewind"] = "Musica Retrocedida!",
	["noFwMusic"] = "Nenhuma musica para avançar!",
	["noReMusic"] = "Nenhuma musica para retroceder!",
	["DanceChanged"] = "Dança alterada!",
	["DanceNumber"] = "Dança atual %s, número de danças %s!",
}


BlipConfig = {
	["MapBlip"] = false,								---- Define se irá aparecer o Blip no mapa e abaixo é configurações do blip.
	["BlipType"] = 162,								---- Tipo do blip
	["BlipColor"] = 1,								---- Cor do blip
	["BlipScale"] = 1.0,							---- Escala do blip
	["BlipText"] = "Bjorn Dj",						---- Texto Do Blip
}

-------------------------------------------------------------
-------------------- Funções --------------------------------
-------------------------------------------------------------

Log = function(type,id,cds,idmesa,link)
	if type == "Criou" then
		SendWebhookMessage(SystemConfig["Log"],"```cs\nㅤㅤㅤㅤㅤㅤㅤㅤㅤㅤㅤㅤ[ BJORN DJ ]  \n\n[ ID ]: "..id.."\n[ AÇÃO ]: Criou mesa \n[ ID DA MESA ]: "..idmesa.." \n[ COORDENADAS ]: "..cds[1]..","..cds[2]..","..cds[3].." \n "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").."  \r```")
	elseif type == "Removeu" then
		SendWebhookMessage(SystemConfig["Log"],"```cs\nㅤㅤㅤㅤㅤㅤㅤㅤㅤㅤㅤㅤ[ BJORN DJ ]  \n\n[ ID ]: "..id.."\n[ AÇÃO ]: Removeu mesa \n[ ID DA MESA ]: "..idmesa.." \n[ COORDENADAS ]: "..cds[1]..","..cds[2]..","..cds[3].." \n "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").."  \r```")
	elseif type == "AdicionouMusica" then
		SendWebhookMessage(SystemConfig["Log"],"```cs\nㅤㅤㅤㅤㅤㅤㅤㅤㅤㅤㅤㅤ[ BJORN DJ ]  \n\n[ ID ]: "..id.."\n[ AÇÃO ]: Adicionou musica \n[ ID DA MESA ]: "..idmesa.."  \n[ LINK ]: "..link.." \n "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").."  \r```")
	elseif type == "RemoveuMusica" then
		SendWebhookMessage(SystemConfig["Log"],"```cs\nㅤㅤㅤㅤㅤㅤㅤㅤㅤㅤㅤㅤ[ BJORN DJ ]  \n\n[ ID ]: "..id.."\n[ AÇÃO ]: Removeu musica \n[ ID DA MESA ]: "..idmesa.." \n[ LINK ]: "..link.." \n "..os.date("\n[Data]: %d/%m/%Y [Hora]: %H:%M:%S").."  \r```")
	end
end
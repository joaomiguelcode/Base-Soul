--[[
	Config central do toast Notify (HUD).
	- aliases: chave vinda do TriggerClientEvent("Notify", chave, ...) → tipo canônico em types
	- types: aparência por tipo (icon = só nome do arquivo em web build ./assets/notify/)
	- defaultIcon / defaultType: fallback quando tipo ou ícone não existir
]]

NotifyHudConfig = {
	defaultType = "important",
	defaultIcon = "important.svg",

	types = {
		["success"] = {
			title = "Sucesso",
			background = "linear-gradient(0deg, rgba(110, 191, 79, 0.25) 0%, rgba(110, 191, 79, 0.25) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#6EBF4F",
			icon = "sucess.svg",
			iconLarge = true,
		},
		["alert"] = {
			title = "Alerta",
			background = "linear-gradient(0deg, rgba(255, 206, 33, 0.25) 0%, rgba(255, 206, 33, 0.25) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#FFCE21",
			icon = "alert.svg",
			iconLarge = true,
		},
		["important"] = {
			title = "Informação",
			background = "linear-gradient(0deg, rgba(33, 202, 255, 0.25) 0%, rgba(33, 202, 255, 0.25) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#00A3FF",
			icon = "important.svg",
		},
		["tarot"] = {
			title = "Tarot",
			background = "linear-gradient(0deg, rgba(33, 202, 255, 0.25) 0%, rgba(33, 202, 255, 0.25) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#00A3FF",
			icon = "tarot.png",
		},
		["error"] = {
			title = "Erro",
			background = "linear-gradient(0deg, rgba(255, 33, 33, 0.25) 0%, rgba(255, 33, 33, 0.25) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#E85758",
			icon = "error.svg",
		},
		["blessed"] = {
			title = "Blessed",
			background = "linear-gradient(0deg, rgba(212, 175, 55, 0.25) 0%, rgba(212, 175, 55, 0.25) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#D4AF37",
			icon = "blessed.png",
		},
		[" "] = {
			title = "Tokyo Café",
			background = "linear-gradient(0deg, rgba(248, 117, 226, 0.25) 0%, rgba(248, 117, 226, 0.25) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#F875E2",
			icon = "tokyo.png",
		},
		["yummy"] = {
			title = "Yummy",
			background = "linear-gradient(0deg, rgba(123, 177, 240, 0.25) 0%, rgba(236, 121, 226, 0.7) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#7BB1F0",
			icon = "yummy.png",
		},
		["coffeeshop"] = {
			title = "Coffeeshop",
			background = "linear-gradient(0deg, rgba(238, 46, 126, 0.25) 0%, rgba(231, 29, 170, 0.66) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#E8467E",
			icon = "coffeeshop.png",
		},
		["minichefs"] = {
			title = "Minichefs",
			background = "linear-gradient(0deg, rgba(128, 119, 42, 0.53) 0%,rgba(128, 235, 86, 0.42) 50%, rgba(68, 202, 243, 0.47) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#80EB56",
			icon = "minichefs.png",
		},
		["hookies"] = {
			title = "Hookies",
			background = "linear-gradient(0deg, rgba(0, 225, 255, 0.39) 0%, rgba(0, 225, 255, 0.39) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#00E1FF",
			icon = "hookies.png",
		},
		["vanilla"] = {
			title = "Vanilla",
			background = "linear-gradient(0deg, rgba(232, 230, 235, 0.45) 0%, rgba(247, 53, 53, 0.51)100%), rgba(0, 0, 0, 0.55)",
			stroke = "#E8E6EB",
			icon = "vanilla.png",
		},
		["eventos"] = {
			title = "Eventos 🎉",
			background = "linear-gradient(0deg, rgba(241, 102, 8, 0.3) 0%, rgba(243, 152, 17, 0.3) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#F16608",
			icon = "eventos.png",
		},
		["bahamas"] = {
			title = "Bahamas",
			background = "linear-gradient(0deg, rgba(223, 104, 247, 0.63) 0%, rgba(55, 235, 241, 0.43) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#DF68F7",
			icon = "bahamas.png",
		},
		["clube77"] = {
			title = "Clube 77",
			background = "linear-gradient(0deg, rgba(223, 104, 247, 0.63) 0%, rgba(55, 235, 241, 0.43) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#DF68F7",
			icon = "bahamas.png",
		},
		["mec01"] = {
			title = "AutoCar Sul",
			background = "linear-gradient(0deg, rgba(233, 220, 34, 0.25) 0%, rgba(231, 181, 18, 0.25) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#E9DC22",
			icon = "mec01.png",
		},
		["mec02"] = {
			title = "AutoCar Norte",
			background = "linear-gradient(0deg, rgba(16, 236, 170, 0.36) 0%, rgba(53, 233, 224, 0.25) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#10ECA9",
			icon = "mec02.png",
		},
		["cupula"] = {
			title = "Cupula",
			background = "linear-gradient(0deg, rgba(241, 58, 58, 0.64) 0%, rgba(22, 22, 22, 0.56) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#F13A3A",
			icon = "cupula.png",
		},
		["clubinho"] = {
			title = "Escoteiros",
			background = "linear-gradient(0deg, rgba(255, 206, 33, 0.25) 0%, rgba(255, 206, 33, 0.25) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#FFCE21",
			icon = "clubinho.png",
		},
		["easter"] = {
			title = "A CAÇA AOS OVOS COMEÇOU!!",
			background = "linear-gradient(0deg, rgba(85, 43, 22, 0.53) 0%, rgba(159, 111, 51, 0.25) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#9F6F33",
			icon = "easter.png",
		},
		["easter2"] = {
			title = "PÁSCOA SOUL",
			background = "linear-gradient(0deg, rgba(85, 43, 22, 0.53) 0%, rgba(159, 111, 51, 0.25) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#9F6F33",
			icon = "easter2.png",
		},
		["bomb"] = {
			title = "BOMBEIROS",
			background = "linear-gradient(0deg, rgba(255, 33, 33, 0.43) 0%, rgba(255, 33, 33, 0.57) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#E85758",
			icon = "bomb.png",
		},
		["escolinha"] = {
			title = "Escolinha",
			background = "linear-gradient(0deg, rgba(255, 206, 33, 0.25) 0%, rgba(255, 206, 33, 0.25) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#FFCE21",
			icon = "escolinha.png",
		},
		["ilegal"] = {
			title = "Ilegal",
			background = "linear-gradient(0deg, rgba(255, 0, 0, 0.32) 0%, rgba(22, 22, 22, 0.56) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#FF0000",
			icon = "ilegal.png",
		},
		["dps"] = {
			title = "D.P.S Informa:",
			background = "linear-gradient(0deg, rgba(0, 0, 0, 0.64) 0%, rgba(6, 194, 254, 0.25) 100%), rgba(0, 0, 0, 0.55)",
			stroke = "#06C2FD",
			icon = "dps.png",
		},
	},
}

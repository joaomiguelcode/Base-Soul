Config = {}

-- Framework Configuration
Config.Framework = "" -- VRP Framework - Using standalone mode
Config.UseVRP = true -- Enable VRP integration

-- VRP Configuration
Config.VRPResource = "vrp" -- VRP resource name
Config.PoliceGroup = "Police" -- Police group name for permission check

-- Drone Controls
Config.Controls = { -- FiveM Controls: https://docs.fivem.net/docs/game-references/controls/
	Forward			= 32,	-- W for Qwerty / Z for Azerty
	Backward		= 33,	-- S
	Left			= 34,	-- A for Qwerty / Q for Azerty
	Right			= 35,	-- D
	Up				= 51,	-- E
	Down			= 52,	-- Q for Qwerty / A for Azerty
	Stop			= 22,	-- Space
	ZoomOut			= 16,	-- Mouse Scroll Whell Down
	ZoomIn			= 17,	-- Mouse Scroll Whell Up
	Nightvision		= 140,	-- R
	Heatvision		= 75,	-- F
	Spotlight		= 47,	-- G
	ReleaseDrone	= 168,	-- F7
	Scanner			= 24,	-- Left Mouse Button
	SoundBoard		= 29,	-- B
	Cancel			= 200,	-- ESC
}

Config.SyncDroneSound = false -- if you set it to "true" you may experience a little performance issue, test it
Config.DroneInitAnimations = true -- drone initiation animations (requested by customer)

-- Drone Scanner
Config.ScannerRange = 3000.0
Config.ScannerIgnoreMask = false
Config.NoMaskComponentId = 0

-- Drone Text Font
Config.TextFont = 4 -- Text font type
Config.TextCustomFont = { -- This option for servers that use custom fonts or other languages - Used Natives: RegisterFontFile(FontName) / RegisterFontId(FontName)
	UseCustomFont = false, -- Set to "true" to enable using custom font
	FontName = '', -- Custom font file name
}

-- Drone Transition
Config.Transition = {
	['direction']       	= 'Direção',
	['height']          	= 'Altura',
	['camera']          	= 'Câmera',
	['zoom']            	= 'Zoom',
	['nightvision']     	= 'Visão Noturna',
	['heatvision']      	= 'Visão Térmica',
	['spotlight']       	= 'Holofote',
	['scan_player']     	= 'Escanear Jogador',
	['soundboard']    	 	= 'Caixa de Som',
	['cancel']          	= 'Cancelar',
	['cant_use_drone']  	= 'Você não pode usar o drone',
	
	['release_drone']  		= 'Liberar Drone',
	['reconnect_drone']  	= 'Reconectar ao Drone',
	
	['scan_searching']  	= 'Procurando...',
	['scan_searching_db']	= 'Procurando no banco de dados...',
	['scan_unknown']		= 'Desconhecido',
	['scan_not_recognized']	= 'Alvo não pode ser reconhecido',
}
Config.UseDroneInVehicle = true

-- This two commands are made for servers that want to toggle ON/OFF the Instructional Buttons or Cam Scaleforms - Default is ON
Config.DroneCamScaleforms = "dronecamscaleforms"
Config.DroneInstructionalButtons = "droneinstructionalbuttons"


-- Drone play sound option settings

Config.SoundsRange = 50.0

Config.SoundsList = {
	{
		Text = "Pull the car over",
		File = "car_over.ogg",
	},
	{
		Text = "LSPD! Pull your car over immediately",
		File = "pull_imm.ogg",
	},
	{
		Text = "San Andreas Highway Patrol, stop the car",
		File = "sahp_stop.ogg",
	},
	{
		Text = "Last Chance! Stop the car",
		File = "last_chance.ogg",
	},
	{
		Text = "Los Santos Police Department, stop the vehicle",
		File = "los_santos.ogg",
	},
	{
		Text = "Turn off the engine in your vehicle",
		File = "engine_off.ogg",
	},
	{
		Text = "Stop of the vehicle and get out",
		File = "get_out.ogg",
	},
	{
		Text = "Freeze! LSPD",
		File = "freeze_lspd.ogg",
	},
	{
		Text = "You are not getting away that easy",
		File = "away_easy.ogg",
	},
	{
		Text = "The warning is going to be a bullet a******, stop",
		File = "bullet_ass.ogg",
	},
	{
		Text = "You can't Hide boy, we will track you down",
		File = "cant_hide_boi.ogg",
	},
	{
		Text = "Stop! Don't make me shoot you, give yourself up",
		File = "dont_make_me.ogg",
	},
	{
		Text = "LSPD! Give up",
		File = "give_up.ogg",
	},
	{
		Text = "This is the LSPD, disperse now",
		File = "disperse_now.ogg",
	},
	{
		Text = "Get out of here now, this is the LSPD",
		File = "get_out_of_here_now.ogg",
	},
	{
		Text = "This is the LSPD, clear the area now",
		File = "clear_the_area.ogg",
	},
	{
		Text = "Move along people! We don't want trouble",
		File = "move_along_people.ogg",
	},
	{
		Text = "This is the LSPD, go away now or there will be trouble",
		File = "this_is_the_lspd.ogg",
	},
}




Config.DevDebug = false -- Just prints few lines for test purposes
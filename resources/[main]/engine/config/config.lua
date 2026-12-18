Config.valorMinimo = 20
Config.valorPorLitro = 300

-- Galão (inventário): arma vazia e munição/combustível vendidos separadamente no posto
Config.PrecoPetrolCan = 1000
Config.PrecoPetrolCanAmmo = 2500
Config.QtdPetrolCanAmmo = 2004
-- Tanque 0% → 100% com galão (ritmo do loop em refuelWithCan; ~200 ticks/s com Wait(5))
Config.GalaoAbastecerSegundos = 5
Config.AircraftRefuelDistance = 3.0

Config.PumpModels = {
	'-2007231801',
	'1339433404',
	'1694452750',
	'1933174915',
	'-462817101',
	'-469694731',
	'-164877493',
	'486135101',
}

Config.VehicleEletrical = {
	['tesla'] = true,
	['teslaprior'] = true,
	['hummerflk'] = true,
	['wheelchair'] = true,
    ['imorgon'] = true,
	['neon'] = true,
	['raiden'] = true,
	['cyclone'] = true,
	['voltic'] = true,
	['voltic2'] = true,
	['tezeract'] = true,
	['dilettante'] = true,
	['dilettante2'] = true,
	['airtug'] = true,
	['caddy'] = true,
	['caddy2'] = true,
	['caddy3'] = true,
	['surge'] = true,
	['khamelion'] = true,
	['rCBandito'] = true,
}

Config.Classes = {
	[0] = 1.5,
	[1] = 1.5,
	[2] = 1.5,
	[3] = 1.5,
	[4] = 1.5,
	[5] = 1.5,
	[6] = 1.5,
	[7] = 1.5,
	[8] = 1.5,
	[9] = 1.5,
	[10] = 1.5,
	[11] = 1.5,
	[12] = 1.5,
	[13] = 0.0,
	[14] = 0.0,
	[15] = 1.5,
	[16] = 1.5,
	[17] = 1.5,
	[18] = 1.5,
	[19] = 1.5,
	[20] = 1.5,
	[21] = 0.0,
	[22] = 1.5
}

Config.FuelUsage = {
	[1.0] = 1.0,
	[0.9] = 0.9,
	[0.8] = 0.8,
	[0.7] = 0.7,
	[0.6] = 0.6,
	[0.5] = 0.5,
	[0.4] = 0.4,
	[0.3] = 0.3,
	[0.2] = 0.2,
	[0.1] = 0.1,
	[0.0] = 0.0,
}

Config.extrablips = {
	{ coords = vec3(-513.11,-2379.33,13.93) },
    { coords = vec3(1634.47,2637.45,45.56) },
}

Config.blips = {
	{ ['coords'] = vec3(265.64, -1261.30, 29.29), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(819.65, -1028.84, 26.40), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(1208.95, -1402.56, 35.22), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(1181.38, -330.84, 69.31), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(620.84, 269.10, 103.08), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(2581.32, 362.03, 108.46), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(176.63, -1562.02, 29.26), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(176.63, -1562.02, 29.26), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(-319.29, -1471.71, 30.54), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(1784.32, 3330.55, 41.25), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(49.418, 2778.79, 58.04), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(263.89, 2606.46, 44.98), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(1039.95, 2671.13, 39.55), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(1207.26, 2660.17, 37.89), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(2539.68, 2594.19, 37.94), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(2679.85, 3263.94, 55.24), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(2005.05, 3773.88, 32.40), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(1687.15, 4929.39, 42.07), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(1701.31, 6416.02, 32.76), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(179.85, 6602.83, 31.86), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(-94.46, 6419.59, 31.48), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(-2554.99, 2334.40, 33.07), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(-1800.37, 803.66, 138.65), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(-1437.62, -276.74, 46.20), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(-2096.24, -320.28, 13.16), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(-724.61, -935.16, 19.21), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
	{ ['coords'] = vec3(-526.01, -1211.00, 18.18), ['sprite'] = 361, ['color'] = 41, ['nome'] = "Posto de Gasolina", ['scale'] = 0.4 },
}
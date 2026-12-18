------------------------------------------------------------------------------------------------------------------------  
-- # bonusByWorkedHours: sistema de bônus por horas trabalhadas
------------------------------------------------------------------------------------------------------------------------  

bonusByWorkedHours = {

    -- # Habilitar este sistema? (true = sim | false = não)
	enabled = true,

    -- # A contagem deve ser resetada a cada quantos dias?
	resetEveryDays = 12,

    -- # Recompensas 
    rewards = {
        
        {
            workedHours = 1,
            reward = 400
        },

        {
            workedHours = 3,
            reward = 1400
        },

        {
            workedHours = 5,
            reward = 2600
        },

        {
            workedHours = 10,
            reward = 4500
        },

        {
            workedHours = 15,
            reward = 6700
        },

        {
            workedHours = 20,
            reward = 8500
        },

        {
            workedHours = 25,
            reward = 12500
        },

        {
            workedHours = 30,
            reward = 18000
        },

        {
            workedHours = 35,
            reward = 25000
        },

        {
            workedHours = 40,
            reward = 31000
        },

        {
            workedHours = 45,
            reward = 39000
        },

        {
            workedHours = 50,
            reward = 45000
        },

        {
            workedHours = 55,
            reward = 50000
        },

        {
            workedHours = 60,
            reward = 55000
        },

        {
            workedHours = 65,
            reward = 55000
        },

        {
            workedHours = 70,
            reward = 61000
        },

        {
            workedHours = 75,
            reward = 67000
        },

    }

}
Langs = {
  ['game_starting'] = {
    type = 'importante',
    message = 'O jogo de %s está iniciando! Prepare-se!'
  },

  ['game_ended'] = {
    type = 'importante',
    message = 'O jogo terminou! Você será teleportado.'
  },

  ['game_cancelled'] = {
    type = 'importante',
    message = 'O jogo foi cancelado.'
  },

  ['game_cancelled_admin'] = {
    type = 'aviso',
    message = 'O jogo foi cancelado pelo administrador.'
  },

  ['teleport_warning'] = {
    type = 'importante',
    message = 'Você será teleportado em 2 segundos...'
  },

  ['player_kicked'] = {
    type = 'negado',
    message = 'Você foi removido do jogo por um administrador.'
  },

  ['staged_game_created'] = {
    type = 'sucesso',
    message = 'Jogo %s criado com sucesso'
  },

  ['staged_game_deleted'] = {
    type = 'sucesso',
    message = 'Jogo cancelado'
  },

  ['team_created'] = {
    type = 'sucesso',
    message = 'Time %s criado'
  },

  ['team_removed'] = {
    type = 'sucesso',
    message = 'Time removido'
  },

  ['player_added_to_team'] = {
    type = 'sucesso',
    message = '%s adicionado ao time %s'
  },

  ['player_removed_from_team'] = {
    type = 'sucesso',
    message = 'Jogador removido do time'
  },

  ['game_started_admin'] = {
    type = 'sucesso',
    message = 'Jogo %s iniciado'
  },

  ['player_not_found_id'] = {
    type = 'negado',
    message = 'Jogador com ID %d nao encontrado'
  },

  ['team_already_exists'] = {
    type = 'negado',
    message = 'Time %s ja existe'
  },

  ['player_already_in_team'] = {
    type = 'negado',
    message = 'Jogador ja esta em um time'
  },

  ['min_teams_required'] = {
    type = 'negado',
    message = 'Crie pelo menos 2 times antes de iniciar'
  },

  ['no_players_in_teams'] = {
    type = 'negado',
    message = 'Adicione jogadores aos times'
  },

  ['config_not_found'] = {
    type = 'negado',
    message = 'Configuracao de jogo nao encontrada'
  },

  ['game_already_active'] = {
    type = 'negado',
    message = 'Ja existe um jogo ativo para %s'
  },

  ['admin_no_permission'] = {
    type = 'negado',
    message = 'Sem permissao para gerenciar jogos'
  },
}

function SendNotification(source, notifType, message)
  TriggerClientEvent('Notify', source, notifType, message)
end

function SendNotificationClient(notifType, message)
  TriggerEvent('Notify', notifType, message)
end

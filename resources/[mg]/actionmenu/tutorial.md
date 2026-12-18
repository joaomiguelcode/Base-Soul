# Action Menu - Sistema de Escalação

Sistema de escalação para ações policiais no FiveM. Permite criar ações, escalar membros, gerenciar rádios e acompanhar estatísticas.

## Dependências

Precisa ter instalado:
- **oxmysql** - pra banco de dados
- **ox_lib** - biblioteca básica
- **pma-voice** - sistema do voice
- **trig_radio** - sistema de rádio (opcional, mas recomendo) - *pode adaptar pro seu sistema de rádio*

## Como instalar

1. Coloca a pasta `actionmenu` dentro de `resources`
2. Adiciona no `server.cfg`:
```lua
ensure actionmenu
```

## Banco de dados

Roda o SQL que tá em `sql/database.sql` no seu MySQL. Ele cria duas tabelas:
- `police_actions` - guarda as ações
- `police_action_members` - guarda quem tá escalado

Depois disso, abre o `config.lua` e configura do jeito que você precisa.

## Configuração

### Permissões pra ver o menu

```lua
Config.Permissions = {
    'Police',
    'Core',
    'Cot',
    'Dip',
}
```
Quem tiver essas permissões consegue abrir o menu.

### Permissões pra criar ações

```lua
Config.CreateActionPermissions = {
    Police = 9,  -- precisa ser nível 9 ou mais
    Core = 3,   -- precisa ser nível 3 ou mais
    Cot = 3,
    Coe = 3,
    Dip = 9,
}
```
Aqui você define quem pode criar ações novas. Ajusta os níveis como quiser.

### Permissões pra ver gráficos

```lua
Config.CanViewGrafics = {
    Core = 2,
    Cot = 2,
    Coe = 2,
    Police = 5,
}
```
Quem pode ver as estatísticas e gráficos.

### Tipos de ações

```lua
Config.ActionTypes = {
    Pequena = {
        "Ammunation",
        "Lojinha",
        -- adiciona mais aq
    },
    Media = {
        "Auditório",
        "Iate Roxwood",
        -- adiciona mais aq
    },
    Grande = {
        "Banco Central",
        "Banco de Paleto",
        -- adiciona mais aq
    }
}
```
Lista de ações disponíveis. Adiciona ou remove o que quiser.

### Webhooks do Discord

```lua
Config.Discord = {
    WebhookEnabled = true,
    Webhooks = {
        ActionCreated = "URL_DO_WEBHOOK_AQUI",
        Victory = "URL_DO_WEBHOOK_AQUI",
        Defeat = "URL_DO_WEBHOOK_AQUI",
        Cancelled = "URL_DO_WEBHOOK_AQUI",
    }
}
```
Se não quiser usar webhooks, só coloca `WebhookEnabled = false`.

## Funções disponíveis

### Server-side

- `HasPermission(source)` - checa se o jogador tem permissão básica
- `HasCreateActionPermission(source)` - checa se pode criar ações
- `HasAdminPermission(source)` - checa se é admin
- `GetUserRank(user_id)` - retorna o rank do jogador
- `CreateRobberyAction(robberyData)` - cria ação de roubo automaticamente
- `CompleteRobberyAction(robberyId, result)` - finaliza ação de roubo

### Client-side

- `OpenPoliceActions()` - abre o menu NUI
- `ClosePoliceActions()` - fecha o menu NUI

## Integração com sistema de roubos

O sistema aceita ações de roubo automaticamente via eventos. Se você tem um script de roubos, pode integrar assim:

```lua
-- Criar ação quando um roubo começa
TriggerEvent('robberys:createActionMenuAction', {
    robberyId = 123,
    name = "Banco Central",
    type = "Grande",
    startTime = os.time()
})

-- Finalizar ação quando o roubo termina
TriggerEvent('robberys:completeActionMenuAction', {
    robberyId = 123,
    result = "victory"  -- ou "defeat"
})
```

## Sistema de rádio

Quando uma ação é criada, os web policiais são conectados automaticamente na rádio configurada. Funciona com `pma-voice` e `trig_radio`. Se você usa outro sistema de rádio, vai precisar adaptar no código.

## Modo de ação

O sistema usa as funções do vRP pra controlar o modo de ação:
- `vRP.HasAction(user_id)` - verifica se tá em ação
- `vRP.SetAction(user_id, true/false)` - define status de ação

*Se vc usa outra framework, precisa adaptar essas funções no código.*

# Alguns erros comuns

**Menu não abre:**
- Confere se você tem uma das permissões em `Config.Permissions`
- Confere se compilou o frontend (`npm run build` na pasta `web-side`)
- Olha o console do servidor pra ver se tem erro

**Erro de banco de dados:**
- Confere se rodou o SQL direito
- Confere se a tabela `characters` existe
- Confere se o `oxmysql` tá rodando

**Webhooks não funcionam:**
- Confere se `WebhookEnabled = true` no config
- Confere se as URLs dos webhooks tão certas
- Testa as URLs manualmente

## Observações importantes

- O sistema usa cache pra melhorar performance. O cache limpa sozinho a cada hora
- As estatísticas são calculadas com base nos últimos 7 dias
- Só aparecem ações não finalizadas no menu principal
- Quem cria a ação já é escalado automaticamente

## Personalização do frontend

O frontend tá em `web-side/src/` e usa React + TypeScript + TailwindCSS. Se quiser mudar a interface, edita os componentes e roda `npm run build` de novo.

---

**Desenvolvido por Miguel, qualquer coisa me chama ai no discord :)**


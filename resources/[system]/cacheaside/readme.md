# 🧠 cacheaside

Sistema de **cache centralizado para FiveM**, inspirado no padrão **Cache-Aside**, semelhante ao uso de Redis, mas totalmente implementado em **Lua**.

O objetivo é reduzir chamadas repetitivas ao banco de dados, armazenando dados temporariamente na memória do servidor.

---

## 📦 Instalação

1. Adicione a linha abaixo ao seu `server.cfg` antes de todas as resources:

   ```cfg
   ensure cacheaside
   ```

2. (Opcional) Se quiser que outros scripts dependam do cache, adicione no `fxmanifest.lua` deles:
   ```lua
   dependency 'cacheaside'
   ```

---

## ⚙️ Uso

O sistema funciona por **namespaces**, permitindo separar caches de diferentes partes do sistema (ex: `users`, `vehicles`, `bans`).

### 🔹 Criar/Atualizar um cache

```lua
exports["cacheaside"]:Set("users", "user:123", { name = "Elias", money = 5000 }, 60)
```

- **"users"** → namespace
- **"user:123"** → chave do cache
- **{ name = "Elias", money = 5000 }** → valor armazenado
- **60** → TTL (tempo em segundos, opcional)

Se o TTL for omitido, o cache será permanente até ser removido manualmente.
obs: Evite armazenas dados muito grande sem TTL caso não exclua manualmente no script

---

### 🔹 Obter valor do cache

```lua
local data = exports["cacheaside"]:Get("users", "user:123")

if data then
    print("Usuário:", data.name, "Dinheiro:", data.money)
else
    print("Cache expirado ou inexistente")
end
```

---

### 🔹 Excluir uma entrada do cache

```lua
exports["cacheaside"]:Delete("users", "user:123")
```

---

### 🔹 Limpar todas as chaves de um namespace

```lua
exports["cacheaside"]:FlushNamespace("users")
```

---

### 🔹 Obter dados completos de um NameSpace

```lua
exports["cacheaside"]:GetNamespace("users")
```

---

## 🔁 Exemplo de uso com banco de dados

Padrão **Cache-Aside**:

```lua
-- Apenas cache
local data1 = exports["cacheaside"]:Get("users", "user:123")

-- Cache com TTL e callback
local data2 = exports["cacheaside"]:Get("users", "user:123", {
    ttl = 300,
    callback = function()
        return exports.oxmysql:query_async("SELECT * FROM vrp_users WHERE id = ?", {123})[1]
    end
})

-- Cache com forceRefresh e logger
local data3 = exports["cacheaside"]:Get("users", "user:123", {
    forceRefresh = true,
    callback = function()
        return exports.oxmysql:query_async("SELECT * FROM vrp_users WHERE id = ?", {123})[1]
    end,
    logger = fuction(msg)
        print(msg)
    end,
})
```

---

## 🧰 Funções disponíveis

| Função | Descrição |
|--------|------------|
| `Set(namespace, key, value)` | Armazena um valor no cache. |
| `Get(namespace, key, { ttl = 60, forceRefresh = true, callback = function() .. end})` | Retorna o valor armazenado (ou `nil` se expirado ou caso tenha um callback atualiza a cache e retorna o dado). |
| `Delete(namespace, key)` | Remove uma chave específica. |
| `FlushNamespace(namespace)` | Limpa todas as chaves do namespace. |
| `GetNamespace(namespace)` | obtem todos os dados do namespace. |


---

## 🧩 Sugestões de uso

- Cache de bans, players, veículos, configs.
- Cache temporário de resultados de queries SQL pesadas.
- Cache de status de entidades (blips, facções, negócios, etc).

---

## 🧹 Estratégia de Expiração

Cada entrada pode ter um **TTL (Time-To-Live)** configurado.
Quando o tempo expira, ela é automaticamente removida da memória durante a varredura de limpeza interna do cache.

---

## 📋 Licença

Livre para uso em servidores FiveM, sem restrições comerciais.  
Créditos são apreciados ❤️ – desenvolvido com inspiração no padrão **Redis Cache-Aside**.

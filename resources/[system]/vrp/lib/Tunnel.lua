local Tools = module("lib/Tools")

local t_pack = table.pack or function(...) 
	local t = {...}
	t.n = select('#', ...)
	return t
end
local t_unpack = table.unpack or unpack
local s_sub = string.sub
local s_format = string.format

local t_move = table.move or function(a1, f, e, t, a2)
	a2 = a2 or a1
	if f < t then
		for i = e - f, 0, -1 do
			a2[t + i] = a1[f + i]
		end
	else
		for i = 0, e - f do
			a2[t + i] = a1[f + i]
		end
	end
	return a2
end

local CONFIG = {
	-- Payload
	PAYLOAD_WARNING_SIZE = 64000,    -- 64KB - aviso de payload grande
	PAYLOAD_MAX_SIZE = 256000,       -- 256KB - bloqueia payloads muito grandes (evita crash)
	
	-- Anti-flood (ajustado para alta população)
	FLOOD_WINDOW_MS = 1000,          -- Janela de tempo para contagem (1 segundo)
	FLOOD_MAX_CALLS = 150,           -- Máximo de chamadas por janela (aumentado para 800 players)
	FLOOD_BLOCK_MS = 3000,           -- Tempo de bloqueio após flood (3 segundos - reduzido)
	
	-- Timeout
	CALLBACK_TIMEOUT_MS = 30000,     -- 30 segundos de timeout para callbacks
	TIMEOUT_CHECK_INTERVAL = 10000,  -- Verificar timeouts a cada 10 segundos (reduz overhead)
	
	-- Debug
	DEBUG_ENABLED = false,           -- Desabilitado em produção (menos logs)
}

local stats = {
	total_calls = 0,
	large_payloads = 0,
	floods_detected = 0,
	timeouts = 0,
}

local rate_limits = {}

local TriggerRemoteEvent = nil
local RegisterLocalEvent = nil
local SIDE = "CLIENT"

if SERVER then
	TriggerRemoteEvent = TriggerClientEvent
	RegisterLocalEvent = RegisterServerEvent
	SIDE = "SERVER"
else
	TriggerRemoteEvent = TriggerServerEvent
	RegisterLocalEvent = RegisterNetEvent
end

local Tunnel = {}

-- ============================================================================
-- FUNÇÕES DE MONITORAMENTO
-- ============================================================================

--- Calcula o tamanho aproximado do payload
---@param args table
---@return number
local function getPayloadSize(args)
	if not args then return 0 end
	
	if msgpack and msgpack.pack then
		local ok, encoded = pcall(msgpack.pack, args)
		if ok and type(encoded) == "string" then
			return #encoded
		end
	end
	
	local size = 0
	local n = args.n or #args
	for i = 1, n do
		local v = args[i]
		local t = type(v)
		if t == "string" then
			size = size + #v
		elseif t == "table" then
			size = size + #tostring(v) * 2
		else
			size = size + 8
		end
	end
	return size
end

---@return number
local function getTimer()
	if GetGameTimer then
		return GetGameTimer()
	end
	return os.time() * 1000
end

--- Verifica e loga payloads grandes (ENTRADA - argumentos)
---@param name string Nome do tunnel
---@param member string Nome da função
---@param args table Argumentos
---@param source number|nil Source (server-side)
---@return boolean blocked Se o payload foi bloqueado
local function checkPayloadSize(name, member, args, source)
	local size = getPayloadSize(args)
	
	if size >= CONFIG.PAYLOAD_MAX_SIZE then
		stats.large_payloads = stats.large_payloads + 1
		if SERVER then
			local srcInfo = source and s_format(" [source: %d]", source) or ""
			print(s_format(
				"^1[TUNNEL][%s] BLOQUEADO - Payload de ENTRADA muito grande!%s\n" ..
				"  Tunnel: %s | Funcao: %s | Tamanho: %d bytes (max: %d)^0",
				SIDE, srcInfo, name, tostring(member), size, CONFIG.PAYLOAD_MAX_SIZE
			))
		end
		return true
	elseif size >= CONFIG.PAYLOAD_WARNING_SIZE then
		stats.large_payloads = stats.large_payloads + 1
		if SERVER then
			local srcInfo = source and s_format(" [source: %d]", source) or ""
			print(s_format(
				"^3[TUNNEL][%s] AVISO - Payload de ENTRADA grande detectado!%s\n" ..
				"  Tunnel: %s | Funcao: %s | Tamanho: %d bytes^0",
				SIDE, srcInfo, name, tostring(member), size
			))
		end
	end
	
	return false
end

--- Verifica e loga payloads grandes na RESPOSTA (SAIDA)
---@param name string Nome do tunnel
---@param member string Nome da função
---@param rets table Retorno da função
---@param source number|nil Source (server-side)
---@return boolean blocked Se o payload foi bloqueado
---@return table rets Retorno (vazio se bloqueado)
local function checkResponseSize(name, member, rets, source)
	local size = getPayloadSize(rets)
	
	if size >= CONFIG.PAYLOAD_MAX_SIZE then
		stats.large_payloads = stats.large_payloads + 1
		if SERVER then
			local srcInfo = source and s_format(" [source: %d]", source) or ""
			print(s_format(
				"^1[TUNNEL][%s] BLOQUEADO - Payload de RESPOSTA muito grande!%s\n" ..
				"  Tunnel: %s | Funcao: %s | Tamanho: %d bytes (max: %d)\n" ..
				"  RESPOSTA NAO ENVIADA - Pode causar crash no cliente!^0",
				SIDE, srcInfo, name, tostring(member), size, CONFIG.PAYLOAD_MAX_SIZE
			))
		end
		return true, { n = 0 }
	elseif size >= CONFIG.PAYLOAD_WARNING_SIZE then
		stats.large_payloads = stats.large_payloads + 1
		if SERVER then
			local srcInfo = source and s_format(" [source: %d]", source) or ""
			print(s_format(
				"^3[TUNNEL][%s] AVISO - Payload de RESPOSTA grande detectado!%s\n" ..
				"  Tunnel: %s | Funcao: %s | Tamanho: %d bytes\n" ..
				"  Considere otimizar os dados retornados!^0",
				SIDE, srcInfo, name, tostring(member), size
			))
		end
	end
	
	return false, rets
end

--- Verifica rate limiting / anti-flood
---@param identifier string Identificador único (source ou resource name)
---@param name string Nome do tunnel
---@return boolean blocked Se está bloqueado por flood
local function checkRateLimit(identifier, name)
	local now = getTimer()
	local key = s_format("%s:%s", tostring(identifier), name)
	local limit = rate_limits[key]
	
	if not limit then
		rate_limits[key] = {
			calls = 1,
			window_start = now,
			blocked_until = 0,
		}
		return false
	end
	
	if limit.blocked_until > now then
		return true
	end
	
	if now - limit.window_start > CONFIG.FLOOD_WINDOW_MS then
		limit.calls = 1
		limit.window_start = now
		return false
	end
	
	limit.calls = limit.calls + 1
	
	if limit.calls > CONFIG.FLOOD_MAX_CALLS then
		stats.floods_detected = stats.floods_detected + 1
		limit.blocked_until = now + CONFIG.FLOOD_BLOCK_MS
		
		if SERVER then
			print(s_format(
				"^1[TUNNEL][%s] FLOOD DETECTADO!\n" ..
				"  Identificador: %s | Tunnel: %s\n" ..
				"  Chamadas: %d em %dms (max: %d)\n" ..
				"  Bloqueado por: %dms^0",
				SIDE, tostring(identifier), name, limit.calls, CONFIG.FLOOD_WINDOW_MS,
				CONFIG.FLOOD_MAX_CALLS, CONFIG.FLOOD_BLOCK_MS
			))
		end
		return true
	end
	
	return false
end

--- Limpa entradas antigas de rate limit (garbage collection)
local function cleanupRateLimits()
	local now = getTimer()
	local threshold = now - (CONFIG.FLOOD_WINDOW_MS * 10) -- 10x a janela
	
	for key, limit in pairs(rate_limits) do
		if limit.window_start < threshold and limit.blocked_until < now then
			rate_limits[key] = nil
		end
	end
end

--- Verifica callbacks com timeout
---@param callbacks table Tabela de callbacks
---@param ids table ID generator
---@param timestamps table Tabela de timestamps
local function checkCallbackTimeouts(callbacks, ids, timestamps)
	local now = getTimer()
	local timeouts = {}
	
	for rid, ts in pairs(timestamps) do
		if now - ts > CONFIG.CALLBACK_TIMEOUT_MS then
			timeouts[#timeouts + 1] = rid
		end
	end
	
	for _, rid in ipairs(timeouts) do
		local callback = callbacks[rid]
		if callback then
			stats.timeouts = stats.timeouts + 1
			ids:free(rid)
			callbacks[rid] = nil
			timestamps[rid] = nil
			
			if CONFIG.DEBUG_ENABLED and SERVER then
				print(s_format(
					"^3[TUNNEL][%s] TIMEOUT - Callback %d expirou apos %dms^0",
					SIDE, rid, CONFIG.CALLBACK_TIMEOUT_MS
				))
			end
			
			pcall(callback, nil)
		end
	end
end

-- ============================================================================
-- FUNÇÕES PRINCIPAIS DO TUNNEL
-- ============================================================================

local function tunnel_resolve(itable, key)
	local mtable = getmetatable(itable)
	local iname = mtable.name
	local ids = mtable.tunnel_ids
	local callbacks = mtable.tunnel_callbacks
	local callback_ts = mtable.callback_timestamps
	local identifier = mtable.identifier
	local reqEvent = mtable.reqEvent
	local fname = key
	local no_wait = false
	
	if s_sub(key, 1, 1) == "_" then
		fname = s_sub(key, 2)
		no_wait = true
	end

	local fcall = function(...)
		local r = nil
		local dest = nil
		local args_packed = t_pack(...)
		
		stats.total_calls = stats.total_calls + 1
		
		if SERVER then
			dest = args_packed[1]
			local n = args_packed.n
			if n > 1 then
				t_move(args_packed, 2, n, 1)
				args_packed[n] = nil
				args_packed.n = n - 1
			else
				args_packed = { n = 0 }
			end
			
			if dest and dest >= 0 and not no_wait then
				r = async()
			end
			
			if dest and dest >= 0 then
				local outKey = "out:" .. tostring(dest)
				if checkRateLimit(outKey, iname) then
					if r then
						return nil, "flood_blocked"
					end
					return
				end
			end
		else
			local outKey = "out:server"
			if checkRateLimit(outKey, iname) then
				if not no_wait then
					return nil, "flood_blocked"
				end
				return
			end
			
			if not no_wait then
				r = async()
			end
		end

		if checkPayloadSize(iname, fname, args_packed, nil) then
			if r then
				return nil, "payload_too_large"
			end
			return
		end

		local rid = -1
		if r then
			rid = ids:gen()
			callbacks[rid] = r
			callback_ts[rid] = getTimer()
		end

		if SERVER then
			if dest and dest >= 0 then
				TriggerRemoteEvent(reqEvent, dest, fname, args_packed, identifier, rid)
			elseif no_wait then
				TriggerRemoteEvent(reqEvent, dest or -1, fname, args_packed, identifier, rid)
			elseif r then
				ids:free(rid)
				callbacks[rid] = nil
				callback_ts[rid] = nil
				return nil, "invalid_destination"
			end
		else
			TriggerRemoteEvent(reqEvent, fname, args_packed, identifier, rid)
		end

		if r then
			local rets = t_pack(r:wait())
			return t_unpack(rets, 1, rets.n)
		end
	end

	itable[key] = fcall
	return fcall
end

function Tunnel.bindInterface(name, interface)
	local reqEvent = name .. ":tunnel_req"
	local resEventPrefix = name .. ":"
	local resEventSuffix = ":tunnel_res"
	
	RegisterLocalEvent(reqEvent)
	
	AddEventHandler(reqEvent, function(member, args, identifier, rid)
		local source = source
		local sourceId = tostring(source or identifier)
		
		if checkRateLimit(sourceId, name) then
			if rid >= 0 then
				local resEvent = resEventPrefix .. identifier .. resEventSuffix
				if SERVER then
					TriggerRemoteEvent(resEvent, source, rid, { n = 0 })
				else
					TriggerRemoteEvent(resEvent, rid, { n = 0 })
				end
			end
			return
		end
		
		if checkPayloadSize(name, member, args, source) then
			if rid >= 0 then
				local resEvent = resEventPrefix .. identifier .. resEventSuffix
				if SERVER then
					TriggerRemoteEvent(resEvent, source, rid, { n = 0 })
				else
					TriggerRemoteEvent(resEvent, rid, { n = 0 })
				end
			end
			return
		end
		
		local f = interface[member]
		
		if rid < 0 then
			if type(f) == "function" then
				pcall(f, t_unpack(args, 1, args.n or #args))
			end
			return
		end

		local rets = {}
		if type(f) == "function" then
			local ok, packed_rets = pcall(function()
				return t_pack(f(t_unpack(args, 1, args.n or #args)))
			end)
			
			if ok then
				rets = packed_rets
			else
				if SERVER then
					print(s_format("^1[TUNNEL] Erro em %s:%s -> %s^0", name, tostring(member), tostring(packed_rets)))
				end
				rets = { n = 0 }
			end
		else
			rets = { n = 0 }
		end

		local blocked
		blocked, rets = checkResponseSize(name, member, rets, source)
		
		local resEvent = resEventPrefix .. identifier .. resEventSuffix
		if SERVER then
			TriggerRemoteEvent(resEvent, source, rid, rets)
		else
			TriggerRemoteEvent(resEvent, rid, rets)
		end
	end)
end

function Tunnel.getInterface(name, identifier)
	if not identifier then
		identifier = GetCurrentResourceName()
	end
  
	local callbacks = {}
	local callback_ts = {}
	local ids = Tools.newIDGenerator()
	local reqEvent = name .. ":tunnel_req"
	local resEvent = name .. ":" .. identifier .. ":tunnel_res"
	
	local r = setmetatable({}, {
		__index = tunnel_resolve,
		name = name,
		tunnel_ids = ids,
		tunnel_callbacks = callbacks,
		callback_timestamps = callback_ts,
		identifier = identifier,
		reqEvent = reqEvent
	})

	RegisterLocalEvent(resEvent)
	AddEventHandler(resEvent, function(rid, args)
		local callback = callbacks[rid]
		if callback then
			ids:free(rid)
			callbacks[rid] = nil
			callback_ts[rid] = nil
			callback(t_unpack(args, 1, args.n or #args))
		end
	end)
	
	Citizen.CreateThread(function()
		while true do
			Citizen.Wait(CONFIG.TIMEOUT_CHECK_INTERVAL)
			checkCallbackTimeouts(callbacks, ids, callback_ts)
			cleanupRateLimits()
		end
	end)
	
	return r
end

-- ============================================================================
-- FUNÇÕES UTILITÁRIAS PÚBLICAS
-- ============================================================================

--- Retorna estatísticas de monitoramento
---@return table
function Tunnel.getStats()
	return {
		total_calls = stats.total_calls,
		large_payloads = stats.large_payloads,
		floods_detected = stats.floods_detected,
		timeouts = stats.timeouts,
	}
end

--- Atualiza configurações em runtime
---@param config table
function Tunnel.configure(config)
	for k, v in pairs(config) do
		if CONFIG[k] ~= nil then
			CONFIG[k] = v
		end
	end
end

function Tunnel.resetStats()
	stats.total_calls = 0
	stats.large_payloads = 0
	stats.floods_detected = 0
	stats.timeouts = 0
end

---@param identifier string|nil Se nil, limpa todos
function Tunnel.clearRateLimits(identifier)
	if identifier then
		for key in pairs(rate_limits) do
			if key:find(tostring(identifier), 1, true) then
				rate_limits[key] = nil
			end
		end
	else
		rate_limits = {}
	end
end

return Tunnel

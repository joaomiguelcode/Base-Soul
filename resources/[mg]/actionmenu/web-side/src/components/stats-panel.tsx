import { useState, useEffect } from "react"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { usePoliceStore } from "@/lib/store"
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "../../components/ui/select"

export function StatsPanel() {
  const { getUserStats, getGlobalStats, getActionStats, getActionTypes } = usePoliceStore()
  const [userId, setUserId] = useState("")
  const [loading, setLoading] = useState(false)
  const [stats, setStats] = useState<{ total: number; victories: number; defeats: number } | null>(null)
  const [error, setError] = useState<string | null>(null)
  const [global, setGlobal] = useState<{ total: number; victories: number; defeats: number } | null>(null)
  const [globalError, setGlobalError] = useState<string | null>(null)
  const [actionTypes, setActionTypes] = useState<any>({})
  const [selectedSize, setSelectedSize] = useState("")
  const [selectedAction, setSelectedAction] = useState("")
  const [actionStats, setActionStats] = useState<{ total: number; victories: number; defeats: number } | null>(null)
  const [actionError, setActionError] = useState<string | null>(null)
  const [actionLoading, setActionLoading] = useState(false)

  const handleFetch = async () => {
    setError(null)
    setStats(null)
    const id = userId.trim()
    if (!id || isNaN(Number(id))) {
      setError("Informe um ID numérico válido")
      return
    }
    setLoading(true)
    try {
      const res = await getUserStats(id)
      if (res && res.ok && res.stats) {
        setStats(res.stats)
      } else {
        const msg = (res as any)?.message || "Não foi possível obter as estatísticas"
        setError(msg)
      }
    } finally {
      setLoading(false)
    }
  }

  const victoryPercent = stats ? (stats.victories + stats.defeats > 0 ? Math.round((stats.victories / (stats.victories + stats.defeats)) * 100) : 0) : 0
  const defeatPercent = stats ? (stats.victories + stats.defeats > 0 ? 100 - victoryPercent : 0) : 0
  const gVictoryPercent = global ? (global.victories + global.defeats > 0 ? Math.round((global.victories / (global.victories + global.defeats)) * 100) : 0) : 0
  const gDefeatPercent = global ? (global.victories + global.defeats > 0 ? 100 - gVictoryPercent : 0) : 0

  const handleSizeChange = (size: string) => {
    setSelectedSize(size)
    setSelectedAction("")
    setActionStats(null)
    setActionError(null)
  }

  const handleFetchActionStats = async () => {
    setActionError(null)
    setActionStats(null)
    if (!selectedAction) {
      setActionError("Selecione uma ação")
      return
    }
    setActionLoading(true)
    try {
      const res = await getActionStats(selectedAction)
      if (res && res.ok && res.stats) {
        setActionStats(res.stats)
      } else {
        const msg = (res as any)?.message || "Não foi possível obter as estatísticas"
        setActionError(msg)
      }
    } finally {
      setActionLoading(false)
    }
  }

  const actionVictoryPercent = actionStats ? (actionStats.victories + actionStats.defeats > 0 ? Math.round((actionStats.victories / (actionStats.victories + actionStats.defeats)) * 100) : 0) : 0
  const actionDefeatPercent = actionStats ? (actionStats.victories + actionStats.defeats > 0 ? 100 - actionVictoryPercent : 0) : 0

  useEffect(() => {
    let mounted = true
    ;(async () => {
      try {
        setGlobalError(null)
        const res = await getGlobalStats()
        if (mounted) {
          if (res && res.ok && res.stats) setGlobal(res.stats)
          else setGlobalError("Não foi possível obter o winrate geral")
        }
      } catch (e) {
        if (mounted) setGlobalError("Não foi possível obter o winrate geral")
      }
    })()
    return () => { mounted = false }
  }, [getGlobalStats])

  useEffect(() => {
    let mounted = true
    ;(async () => {
      try {
        const res = await getActionTypes()
        if (mounted && res && res.ok && res.types) {
          setActionTypes(res.types)
        }
      } catch (e) {
        console.error("Erro ao carregar tipos de ação:", e)
      }
    })()
    return () => { mounted = false }
  }, [getActionTypes])

  return (
    <div className="flex-1 overflow-y-auto p-3 min-h-0">
      <div className="space-y-3">
        <div className="rounded-md p-3 border" style={{ backgroundColor: "rgba(0, 0, 0, 0.4)", borderColor: "rgba(86,196,242, 0.2)" }}>
          <p className="text-xs font-semibold text-white mb-2">Estatísticas do Jogador</p>
          <div className="flex gap-2">
            <Input
              value={userId}
              onChange={(e) => setUserId(e.target.value)}
              placeholder="ID do jogador"
              className="text-white bg-transparent border text-xs h-8"
              style={{ borderColor: "rgba(86,196,242, 0.3)", backgroundColor: "rgba(0, 0, 0, 0.5)" }}
            />
            <Button onClick={handleFetch} disabled={loading} className="text-white text-xs h-8 px-3" style={{ backgroundColor: "rgba(86,196,242, 0.9)" }}>
              {loading ? "Buscando..." : "Buscar"}
            </Button>
          </div>

          {error && (
            <div className="text-xs text-red-400 mt-2">{error}</div>
          )}

          {stats && (
            <div className="space-y-2 mt-3">
              <div className="grid grid-cols-3 gap-2">
                <div className="rounded-md p-2 text-center border" style={{ backgroundColor: "rgba(0, 0, 0, 0.6)", borderColor: "rgba(86,196,242, 0.3)" }}>
                  <p className="text-[10px] text-gray-400">Participações</p>
                  <p className="text-xs font-bold" style={{ color: "rgba(86,196,242, 0.9)" }}>{stats.total}</p>
                </div>
                <div className="rounded-md p-2 text-center border" style={{ backgroundColor: "rgba(0, 0, 0, 0.6)", borderColor: "rgba(86,196,242, 0.3)" }}>
                  <p className="text-[10px] text-gray-400">Vitórias</p>
                  <p className="text-xs font-bold text-green-400">{stats.victories}</p>
                </div>
                <div className="rounded-md p-2 text-center border" style={{ backgroundColor: "rgba(0, 0, 0, 0.6)", borderColor: "rgba(86,196,242, 0.3)" }}>
                  <p className="text-[10px] text-gray-400">Derrotas</p>
                  <p className="text-xs font-bold text-red-400">{stats.defeats}</p>
                </div>
              </div>

              <div className="rounded-md p-2 border" style={{ backgroundColor: "rgba(0, 0, 0, 0.6)", borderColor: "rgba(86,196,242, 0.3)" }}>
                <p className="text-[10px] text-gray-300 mb-1.5">Taxa de Vitória</p>
                <div className="w-full h-2.5 rounded bg-black/40 overflow-hidden flex">
                  <div style={{ width: `${victoryPercent}%`, backgroundColor: "rgba(86,196,242, 0.9)" }} className="h-2.5" />
                  <div style={{ width: `${defeatPercent}%` }} className="h-2.5 bg-red-500/70" />
                </div>
                <div className="flex justify-between text-[9px] text-gray-400 mt-1">
                  <span>Vitórias: {victoryPercent}%</span>
                  <span>Derrotas: {defeatPercent}%</span>
                </div>
              </div>
            </div>
          )}
        </div>
      </div>

      <div className="space-y-3 mt-3">
        <div className="p-3 border rounded-md" style={{ backgroundColor: "rgba(0, 0, 0, 0.4)", borderColor: "rgba(86,196,242, 0.2)" }}>
          <p className="text-xs font-semibold text-white mb-2">Winrate Geral</p>
          {globalError && (
            <div className="text-xs text-red-400">{globalError}</div>
          )}
          {global && (
            <div className="space-y-2">
              <div className="grid grid-cols-3 gap-2">
                <div className="rounded-md p-2 text-center border" style={{ backgroundColor: "rgba(0, 0, 0, 0.6)", borderColor: "rgba(86,196,242, 0.3)" }}>
                  <p className="text-xs text-gray-400">Finalizadas</p>
                  <p className="text-sm font-bold" style={{ color: "rgba(86,196,242, 0.9)" }}>{global.total}</p>
                </div>
                <div className="rounded-md p-2 text-center border" style={{ backgroundColor: "rgba(0, 0, 0, 0.6)", borderColor: "rgba(86,196,242, 0.3)" }}>
                  <p className="text-xs text-gray-400">Vitórias</p>
                  <p className="text-sm font-bold text-green-400">{global.victories}</p>
                </div>
                <div className="rounded-md p-2 text-center border" style={{ backgroundColor: "rgba(0, 0, 0, 0.6)", borderColor: "rgba(86,196,242, 0.3)" }}>
                  <p className="text-xs text-gray-400">Derrotas</p>
                  <p className="text-sm font-bold text-red-400">{global.defeats}</p>
                </div>
              </div>
              <div className="rounded-md p-3 border" style={{ backgroundColor: "rgba(0, 0, 0, 0.6)", borderColor: "rgba(86,196,242, 0.3)" }}>
                <div className="w-full h-3 rounded bg-black/40 overflow-hidden flex">
                  <div style={{ width: `${gVictoryPercent}%`, backgroundColor: "rgba(86,196,242, 0.9)" }} className="h-3" />
                  <div style={{ width: `${gDefeatPercent}%` }} className="h-3 bg-red-500/70" />
                </div>
                <div className="flex justify-between text-[10px] text-gray-400 mt-1">
                  <span>Vitórias: {gVictoryPercent}%</span>
                  <span>Derrotas: {gDefeatPercent}%</span>
                </div>
              </div>
            </div>
          )}
        </div>
      </div>

      <div className="space-y-3 mt-3">
        <div className="p-3 border rounded-md" style={{ backgroundColor: "rgba(0, 0, 0, 0.4)", borderColor: "rgba(86,196,242, 0.2)" }}>
          <p className="text-xs font-semibold text-white mb-2">Winrate por Ação</p>
          <div className="space-y-2 mb-2">
            <Select value={selectedSize} onValueChange={handleSizeChange}>
              <SelectTrigger className="w-full text-white bg-transparent border" style={{ borderColor: "rgba(86,196,242, 0.3)" }}>
                <SelectValue placeholder="1. Selecione o tamanho da ação" />
              </SelectTrigger>
              <SelectContent className="border" style={{ backgroundColor: "rgba(0, 0, 0, 0.85)", borderColor: "rgba(86,196,242, 0.3)" }}>
                {Object.keys(actionTypes).map((size) => (
                  <SelectItem key={size} value={size} className="text-white hover:bg-white/10">
                    {size === "Pequena" ? "Pequena" : size === "Media" ? "Média" : "Grande"}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>

            {selectedSize && (
              <div className="flex gap-2">
                <Select value={selectedAction} onValueChange={(value: string) => setSelectedAction(value)}>
                  <SelectTrigger className="flex-1 text-white bg-transparent border" style={{ borderColor: "rgba(86,196,242, 0.3)" }}>
                    <SelectValue placeholder="2. Selecione a ação" />
                  </SelectTrigger>
                  <SelectContent className="border" style={{ backgroundColor: "rgba(0, 0, 0, 0.85)", borderColor: "rgba(86,196,242, 0.3)" }}>
                    {actionTypes[selectedSize] && (actionTypes[selectedSize] as string[]).map((action: string) => (
                      <SelectItem key={action} value={action} className="text-white hover:bg-white/10">
                        {action}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
                <Button onClick={handleFetchActionStats} disabled={actionLoading} className="text-white" style={{ backgroundColor: "rgba(86,196,242, 0.9)" }}>
                  {actionLoading ? "Buscar" : "Buscar"}
                </Button>
              </div>
            )}
          </div>

          {actionError && (
            <div className="text-xs text-red-400">{actionError}</div>
          )}

          {actionStats && (
            <div className="space-y-2">
              <div className="grid grid-cols-3 gap-2">
                <div className="rounded-md p-2 text-center border" style={{ backgroundColor: "rgba(0, 0, 0, 0.6)", borderColor: "rgba(86,196,242, 0.3)" }}>
                  <p className="text-xs text-gray-400">Finalizadas</p>
                  <p className="text-sm font-bold" style={{ color: "rgba(86,196,242, 0.9)" }}>{actionStats.total}</p>
                </div>
                <div className="rounded-md p-2 text-center border" style={{ backgroundColor: "rgba(0, 0, 0, 0.6)", borderColor: "rgba(86,196,242, 0.3)" }}>
                  <p className="text-xs text-gray-400">Vitórias</p>
                  <p className="text-sm font-bold text-green-400">{actionStats.victories}</p>
                </div>
                <div className="rounded-md p-2 text-center border" style={{ backgroundColor: "rgba(0, 0, 0, 0.6)", borderColor: "rgba(86,196,242, 0.3)" }}>
                  <p className="text-xs text-gray-400">Derrotas</p>
                  <p className="text-sm font-bold text-red-400">{actionStats.defeats}</p>
                </div>
              </div>
              <div className="rounded-md p-3 border" style={{ backgroundColor: "rgba(0, 0, 0, 0.6)", borderColor: "rgba(86,196,242, 0.3)" }}>
                <div className="w-full h-3 rounded bg-black/40 overflow-hidden flex">
                  <div style={{ width: `${actionVictoryPercent}%`, backgroundColor: "rgba(86,196,242, 0.9)" }} className="h-3" />
                  <div style={{ width: `${actionDefeatPercent}%` }} className="h-3 bg-red-500/70" />
                </div>
                <div className="flex justify-between text-[10px] text-gray-400 mt-1">
                  <span>Vitórias: {actionVictoryPercent}%</span>
                  <span>Derrotas: {actionDefeatPercent}%</span>
                </div>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  )
}



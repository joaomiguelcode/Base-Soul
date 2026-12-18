import { useState } from "react"
import { Dialog, DialogContent, DialogHeader, DialogTitle } from "@/components/ui/dialog"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { usePoliceStore } from "@/lib/store"

type Props = {
  isOpen: boolean
  onClose: () => void
}

export function StatsModal({ isOpen, onClose }: Props) {
  const { getUserStats } = usePoliceStore()
  const [userId, setUserId] = useState("")
  const [loading, setLoading] = useState(false)
  const [stats, setStats] = useState<{ total: number; victories: number; defeats: number } | null>(null)
  const [error, setError] = useState<string | null>(null)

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
        setError("Não foi possível obter as estatísticas")
      }
    } finally {
      setLoading(false)
    }
  }

  const victoryPercent = stats ? (stats.victories + stats.defeats > 0 ? Math.round((stats.victories / (stats.victories + stats.defeats)) * 100) : 0) : 0
  const defeatPercent = stats ? (stats.victories + stats.defeats > 0 ? 100 - victoryPercent : 0) : 0

  return (
    <Dialog open={isOpen} onOpenChange={(open) => { if (!open) onClose() }}>
      <DialogContent className="font-rubik" style={{ backgroundColor: "rgba(0, 0, 0, 0.85)", borderColor: "rgba(86,196,242, 0.3)" }}>
        <DialogHeader>
          <DialogTitle className="text-white">Gráfico de Participação</DialogTitle>
        </DialogHeader>
        <div className="space-y-3">
          <div className="flex gap-2">
            <Input
              value={userId}
              onChange={(e) => setUserId(e.target.value)}
              placeholder="ID do jogador"
              className="text-white bg-transparent border"
              style={{ borderColor: "rgba(86,196,242, 0.3)" }}
            />
            <Button onClick={handleFetch} disabled={loading} className="text-white" style={{ backgroundColor: "rgba(86,196,242, 0.9)" }}>
              {loading ? "Buscando..." : "Buscar"}
            </Button>
          </div>

          {error && (
            <div className="text-xs text-red-400">{error}</div>
          )}

          {stats && (
            <div className="space-y-3">
              <div className="grid grid-cols-3 gap-2">
                <div className="rounded-md p-2 text-center border" style={{ backgroundColor: "rgba(0, 0, 0, 0.6)", borderColor: "rgba(86,196,242, 0.3)" }}>
                  <p className="text-xs text-gray-400">Participações</p>
                  <p className="text-sm font-bold" style={{ color: "rgba(86,196,242, 0.9)" }}>{stats.total}</p>
                </div>
                <div className="rounded-md p-2 text-center border" style={{ backgroundColor: "rgba(0, 0, 0, 0.6)", borderColor: "rgba(86,196,242, 0.3)" }}>
                  <p className="text-xs text-gray-400">Vitórias</p>
                  <p className="text-sm font-bold text-green-400">{stats.victories}</p>
                </div>
                <div className="rounded-md p-2 text-center border" style={{ backgroundColor: "rgba(0, 0, 0, 0.6)", borderColor: "rgba(86,196,242, 0.3)" }}>
                  <p className="text-xs text-gray-400">Derrotas</p>
                  <p className="text-sm font-bold text-red-400">{stats.defeats}</p>
                </div>
              </div>

              <div className="rounded-md p-3 border" style={{ backgroundColor: "rgba(0, 0, 0, 0.6)", borderColor: "rgba(86,196,242, 0.3)" }}>
                <p className="text-xs text-gray-300 mb-2">Taxa de Vitória</p>
                <div className="w-full h-3 rounded bg-black/40 overflow-hidden flex">
                  <div style={{ width: `${victoryPercent}%`, backgroundColor: "rgba(86,196,242, 0.9)" }} className="h-3" />
                  <div style={{ width: `${defeatPercent}%` }} className="h-3 bg-red-500/70" />
                </div>
                <div className="flex justify-between text-[10px] text-gray-400 mt-1">
                  <span>Vitórias: {victoryPercent}%</span>
                  <span>Derrotas: {defeatPercent}%</span>
                </div>
              </div>
            </div>
          )}
        </div>
      </DialogContent>
    </Dialog>
  )
}



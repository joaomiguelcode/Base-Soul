import type React from "react"

import { usePoliceStore } from "@/lib/store"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { Users, Radio, Clock, CheckCircle, AlertCircle, Trophy, X, AlertTriangle } from "lucide-react"
import { formatDistanceToNow } from "date-fns"
import { ptBR } from "date-fns/locale"

interface ActionCardProps {
  action: any
  onSelect: () => void
  isSelected: boolean
  disabled?: boolean
}

export function ActionCard({ action, onSelect, isSelected, disabled = false }: ActionCardProps) {
  const { currentUser, applyToAction, confirmEscalation, removeCandidate, notifyActionAvailable } = usePoliceStore()

  if (!currentUser) return null

  const isCreator = action.createdBy.id === currentUser.id
  const isCandidate = action.candidates.some((c: any) => c.id === currentUser.id)
  const isEscalated = action.escalated.some((e: any) => e.id === currentUser.id)
  const canApply = !isCandidate && !isEscalated && !isCreator && action.status === "Escalação Pendente"

  const handleApply = async (e: React.MouseEvent) => {
    e.stopPropagation()
    await applyToAction(action.id)
  }

  const handleConfirmEscalation = async (e: React.MouseEvent) => {
    e.stopPropagation()
    await confirmEscalation(action.id)
  }

  const handleSendNotification = async (e: React.MouseEvent) => {
    e.stopPropagation()
    await notifyActionAvailable(action.id)
  }

  const handleLeaveAction = async (e: React.MouseEvent) => {
    e.stopPropagation()
    await removeCandidate(action.id, currentUser.id)
  }

  const getStatusColor = (status: string) => {
    switch (status) {
      case "Escalação Pendente":
        return "rgba(86,196,242, 0.7)" // Cyan para pendente
      case "Em Andamento":
        return "rgba(86,196,242, 0.9)" // Cyan para em andamento
      case "Escalação Confirmada":
        return "rgba(86,196,242, 0.9)" // Cyan para confirmada
      case "Vitória":
        return "rgba(34, 197, 94, 0.8)" // Verde para vitória
      case "Derrota":
        return "rgba(239, 68, 68, 0.8)" // Vermelho para derrota
      default:
        return "rgba(86,196,242, 0.6)" // Cyan padrão
    }
  }

  const getStatusIcon = (status: string) => {
    switch (status) {
      case "Escalação Pendente":
        return <AlertTriangle className="w-2.5 h-2.5" />
      case "Em Andamento":
        return <AlertCircle className="w-2.5 h-2.5" />
      case "Escalação Confirmada":
        return <CheckCircle className="w-2.5 h-2.5" />
      case "Vitória":
        return <Trophy className="w-2.5 h-2.5" />
      case "Derrota":
        return <X className="w-2.5 h-2.5" />
      default:
        return <Clock className="w-2.5 h-2.5" />
    }
  }

  return (
    <div
      className={`rounded-md border-l-4 transition-all cursor-pointer hover:opacity-90 ${
        disabled ? "opacity-60" : ""
      }`}
      style={{
        backgroundColor: "rgba(0, 0, 0, 0.4)",
        borderLeftColor: isSelected ? "rgba(86,196,242, 0.9)" : getStatusColor(action.status),
        borderTopColor: "rgba(86,196,242, 0.2)",
        borderRightColor: "rgba(86,196,242, 0.2)",
        borderBottomColor: "rgba(86,196,242, 0.2)",
        borderTopWidth: "1px",
        borderRightWidth: "1px",
        borderBottomWidth: "1px",
      }}
      onClick={disabled ? undefined : onSelect}
    >
      <div className="p-3">
        <div className="flex items-start justify-between mb-2">
          <div className="flex-1 min-w-0">
            <div className="flex items-center gap-2 mb-1.5">
              <h3 className="text-sm font-bold text-white truncate">{action.name}</h3>
              <Badge
                className="text-white border-0 text-[9px] px-1.5 py-0.5"
                style={{ backgroundColor: getStatusColor(action.status) }}
              >
                <div className="flex items-center gap-0.5">
                  {getStatusIcon(action.status)}
                  <span className="hidden sm:inline">{action.status}</span>
                </div>
              </Badge>
            </div>
            <div className="flex items-center gap-3 text-[10px] text-gray-400">
              <div className="flex items-center gap-1">
                <Radio className="w-3 h-3" style={{ color: "rgba(86,196,242, 0.9)" }} />
                <span>Rádio: {action.radio}</span>
              </div>
              <div className="flex items-center gap-1">
                <Users className="w-3 h-3" style={{ color: "rgba(86,196,242, 0.9)" }} />
                <span>{action.escalated.length}/{action.memberLimit}</span>
              </div>
              <div className="flex items-center gap-1">
                <Clock className="w-3 h-3" style={{ color: "rgba(86,196,242, 0.9)" }} />
                <span>
                  {formatDistanceToNow(new Date(action.createdAt), { addSuffix: true, locale: ptBR })
                    .replace("aproximadamente ", "")
                    .replace("há ", "")}
                </span>
              </div>
            </div>
          </div>
        </div>

        <div className="flex items-center justify-between pt-2 border-t" style={{ borderTopColor: "rgba(86,196,242, 0.15)" }}>
          <div className="flex items-center gap-1.5">
            <span className="text-[10px] text-gray-500">Por:</span>
            <span className="text-[10px] font-medium text-gray-300">{action.createdBy.name.split(" ")[0]}</span>
            {action.candidates.length > 0 && action.status === "Escalação Pendente" && (
              <>
                <span className="text-[10px] text-gray-500">•</span>
                <span className="text-[10px] text-gray-400">{action.candidates.length} candidato{action.candidates.length > 1 ? 's' : ''}</span>
              </>
            )}
            {(isCandidate || isEscalated) && (
              <>
                <span className="text-[10px] text-gray-500">•</span>
                <Badge
                  className="text-[9px] px-1.5 py-0.5"
                  style={{
                    backgroundColor: "rgba(86,196,242, 0.2)",
                    color: "rgba(86,196,242, 0.9)",
                    border: "1px solid rgba(86,196,242, 0.4)",
                  }}
                >
                  {isCandidate ? "C" : "E"}
                </Badge>
              </>
            )}
          </div>
          <div className="flex items-center gap-1.5">
            {canApply && (
              <Button
                onClick={handleApply}
                className="text-white text-[10px] px-2 h-6 hover:opacity-80"
                style={{ backgroundColor: "rgba(86,196,242, 0.9)" }}
              >
                +
              </Button>
            )}
            {isCandidate && action.status === "Escalação Pendente" && (
              <Button
                onClick={handleLeaveAction}
                className="bg-red-600 hover:bg-red-700 text-white text-[10px] px-2 h-6"
              >
                -
              </Button>
            )}
            {isCreator && action.status === "Escalação Pendente" && (
              <>
                <Button
                  onClick={handleConfirmEscalation}
                  className="text-white text-[10px] px-2 h-6 hover:opacity-80"
                  style={{ backgroundColor: "rgba(86,196,242, 0.9)" }}
                >
                  ✓
                </Button>
                <Button
                  onClick={handleSendNotification}
                  className="text-[10px] px-2 h-6 hover:opacity-80"
                  style={{
                    backgroundColor: "rgba(86,196,242, 0.8)",
                    color: "white",
                  }}
                >
                  !
                </Button>
              </>
            )}
          </div>
        </div>
      </div>
    </div>
  )
} 
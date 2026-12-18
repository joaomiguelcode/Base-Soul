"use client"

import type React from "react"

import { usePoliceStore } from "@/lib/store"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { Users, Radio, Clock, User, CheckCircle, AlertCircle, Trophy, X, AlertTriangle } from "lucide-react"
import { formatDistanceToNow } from "date-fns"
import { ptBR } from "date-fns/locale"

interface ActionCardProps {
  action: any
  onSelect: () => void
  isSelected: boolean
  disabled?: boolean
}

export function ActionCard({ action, onSelect, isSelected, disabled = false }: ActionCardProps) {
  const { currentUser, applyToAction, confirmEscalation, sendNotification, removeCandidate } = usePoliceStore()

  const isCreator = action.createdBy.id === currentUser.id
  const isCandidate = action.candidates.some((c: any) => c.id === currentUser.id)
  const isEscalated = action.escalated.some((e: any) => e.id === currentUser.id)
  const canApply = !isCandidate && !isEscalated && !isCreator && action.status === "Escalação Pendente"

  const handleApply = (e: React.MouseEvent) => {
    e.stopPropagation()
    applyToAction(action.id, currentUser)
  }

  const handleConfirmEscalation = (e: React.MouseEvent) => {
    e.stopPropagation()
    confirmEscalation(action.id)
  }

  const handleSendNotification = (e: React.MouseEvent) => {
    e.stopPropagation()
    sendNotification(action.id)
  }

  const handleLeaveAction = (e: React.MouseEvent) => {
    e.stopPropagation()
    removeCandidate(action.id, currentUser.id)
  }

  const getStatusColor = (status: string) => {
    switch (status) {
      case "Escalação Pendente":
        return "rgba(255, 193, 7, 0.9)"
      case "Em Andamento":
        return "rgba(0,188,125, 0.9)"
      case "Escalação Confirmada":
        return "rgba(59, 130, 246, 0.9)"
      case "Vitória":
        return "rgba(34, 197, 94, 0.8)"
      case "Derrota":
        return "rgba(239, 68, 68, 0.8)"
      default:
        return "rgba(107, 114, 128, 0.8)"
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
      className={`rounded-md border transition-all cursor-pointer ${disabled ? "opacity-60" : ""}`}
      style={{
        backgroundColor: "rgba(13, 13, 13, 0.4)",
        borderColor: isSelected ? "rgba(0,188,125, 0.8)" : "rgba(0,188,125, 0.3)",
      }}
      onClick={disabled ? undefined : onSelect}
    >
      <div className="p-3">
        <div className="flex items-start justify-between mb-1">
          <div className="flex-1 min-w-0">
            <div className="flex items-center gap-1 mb-1">
              <h3 className="text-sm font-semibold text-white truncate">{action.name}</h3>
              <Badge
                className="text-white border-0 text-xs px-1 py-0"
                style={{ backgroundColor: getStatusColor(action.status) }}
              >
                <div className="flex items-center gap-0.5">
                  {getStatusIcon(action.status)}
                  <span className="hidden sm:inline">{action.status}</span>
                </div>
              </Badge>
            </div>
            <div className="flex items-center gap-2 text-xs text-gray-400">
              <div className="flex items-center gap-0.5">
                <Radio className="w-3.5 h-3.5" />
                <span>{action.radio}</span>
              </div>
              <div className="flex items-center gap-0.5">
                <Users className="w-3.5 h-3.5" />
                <span>
                  {action.escalated.length}/{action.memberLimit}
                </span>
              </div>
              <div className="flex items-center gap-0.5">
                <User className="w-3.5 h-3.5" />
                <span className="truncate">{action.createdBy.name.split(" ")[0]}</span>
              </div>
            </div>
          </div>
        </div>

        <div className="flex items-center justify-between">
          <div className="flex items-center gap-0.5 text-xs text-gray-500">
            <Clock className="w-3.5 h-3.5" />
            <span>
              {formatDistanceToNow(new Date(action.createdAt), { addSuffix: true, locale: ptBR })
                .replace("aproximadamente ", "")
                .replace("há ", "")}
            </span>
          </div>

          <div className="flex items-center gap-1">
            {canApply && (
              <Button
                size="sm"
                variant="outline"
                onClick={handleApply}
                className="bg-transparent text-xs px-2 py-1 h-6 hover:opacity-80 rounded-md"
                style={{
                  borderColor: "rgba(0,188,125, 0.6)",
                  color: "rgba(0,188,125, 0.9)",
                }}
              >
                +
              </Button>
            )}

            {isCandidate && action.status === "Escalação Pendente" && (
              <Button
                size="sm"
                variant="outline"
                onClick={handleLeaveAction}
                className="border-red-600 text-red-400 hover:bg-red-600 hover:text-white bg-transparent text-xs px-2 py-1 h-6 rounded-md"
                title="Sair da candidatura"
              >
                -
              </Button>
            )}

            {isCreator && action.status === "Escalação Pendente" && (
              <>
                <Button
                  size="sm"
                  onClick={handleConfirmEscalation}
                  className="text-white text-xs px-1.5 py-0.5 h-5 hover:opacity-80 rounded-md"
                  style={{ backgroundColor: "rgba(0,188,125, 0.9)" }}
                >
                  ✓
                </Button>
                <Button
                  size="sm"
                  variant="outline"
                  onClick={handleSendNotification}
                  className="bg-transparent text-xs px-1.5 py-0.5 h-5 hover:opacity-80 rounded-md"
                  style={{
                    borderColor: "rgba(0,188,125, 0.6)",
                    color: "rgba(0,188,125, 0.9)",
                  }}
                >
                  !
                </Button>
              </>
            )}

            {isCandidate && (
              <Badge
                variant="outline"
                className="text-xs px-1 rounded-md"
                style={{
                  borderColor: "rgba(0,188,125, 0.6)",
                  color: "rgba(0,188,125, 0.9)",
                }}
              >
                C
              </Badge>
            )}

            {isEscalated && (
              <Badge
                variant="outline"
                className="text-xs px-1 rounded-md"
                style={{
                  borderColor: "rgba(0,188,125, 0.6)",
                  color: "rgba(0,188,125, 0.9)",
                }}
              >
                E
              </Badge>
            )}
          </div>
        </div>

        {action.candidates.length > 0 && action.status === "Escalação Pendente" && (
          <div className="mt-1 pt-1 border-t" style={{ borderTopColor: "rgba(0,188,125, 0.3)" }}>
            <div className="flex items-center justify-between">
              <p className="text-xs text-gray-400">{action.candidates.length} candidatos</p>
            </div>
          </div>
        )}
      </div>
    </div>
  )
}

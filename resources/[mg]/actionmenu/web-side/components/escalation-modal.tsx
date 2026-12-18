"use client"

import { usePoliceStore } from "@/lib/store"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { ScrollArea } from "@/components/ui/scroll-area"
import { Dialog, DialogContent } from "@/components/ui/dialog"
import {
  Users,
  UserPlus,
  UserMinus,
  X,
  CheckCircle,
  Bell,
  Trophy,
  Star,
  Shield,
  Clock,
  Radio,
  Activity,
} from "lucide-react"

interface EscalationModalProps {
  actionId: string | null
  isOpen: boolean
  onClose: () => void
}

export function EscalationModal({ actionId, isOpen, onClose }: EscalationModalProps) {
  const {
    actions,
    currentUser,
    escalateUser,
    removeEscalatedUser,
    confirmEscalation,
    finalizeAction,
    removeCandidate,
  } = usePoliceStore()

  const action = actionId ? actions.find((a) => a.id === actionId) : null

  if (!action) {
    return null
  }

  const isCreator = action.createdBy.id === currentUser.id
  const canManage = isCreator && action.status === "Escalação Pendente"
  const canConfirm = isCreator && action.status === "Escalação Pendente" && action.escalated.length > 0
  const canFinalize = isCreator && action.status === "Em Andamento"

  const handleEscalate = (user: any) => {
    if (action.escalated.length < action.memberLimit) {
      escalateUser(actionId!, user)
    }
  }

  const handleRemoveEscalated = (userId: string) => {
    removeEscalatedUser(actionId!, userId)
  }

  const handleConfirmEscalation = () => {
    confirmEscalation(actionId!)
  }

  const handleFinalize = (result: "Vitória" | "Derrota") => {
    finalizeAction(actionId!, result)
  }

  const handleLeaveAction = (userId: string) => {
    removeCandidate(actionId!, userId)
  }

  const getRankIcon = (rank?: string) => {
    switch (rank) {
      case "Capitão":
      case "Tenente":
        return <Star className="w-3 h-3" style={{ color: "rgba(0, 188, 125, 0.9)" }} />
      case "Sargento":
        return <Shield className="w-3 h-3" style={{ color: "rgba(0, 188, 125, 0.7)" }} />
      default:
        return <Users className="w-3 h-3 text-gray-400" />
    }
  }

  const getRankColor = (rank?: string) => {
    switch (rank) {
      case "Capitão":
      case "Tenente":
        return "text-purple-400"
      case "Sargento":
        return "text-purple-300"
      default:
        return "text-gray-400"
    }
  }

  const getActivityColor = (dailyActions: number) => {
    if (dailyActions >= 15) return "text-green-400"
    if (dailyActions >= 10) return "text-blue-400"
    if (dailyActions >= 5) return "text-yellow-400"
    return "text-gray-400"
  }

  const getActivityBadgeColor = (dailyActions: number) => {
    if (dailyActions >= 15) return "bg-green-600"
    if (dailyActions >= 10) return "bg-blue-600"
    if (dailyActions >= 5) return "bg-yellow-600"
    return "bg-gray-600"
  }

  const getStatusColor = (status: string) => {
    switch (status) {
      case "Escalação Pendente":
        return "rgba(255, 193, 7, 0.9)"
      case "Em Andamento":
        return "rgba(0, 188, 125, 0.9)"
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

  return (
    <Dialog open={isOpen} onOpenChange={onClose}>
      <DialogContent
        className="max-w-lg w-[480px] max-h-[520px] text-white p-0 gap-0"
        style={{
          backgroundColor: "rgba(13, 13, 13, 0.95)",
          borderColor: "rgba(0, 188, 125, 0.3)",
        }}
      >
        <div
          className="flex items-center justify-between p-4 border-b"
          style={{
            backgroundColor: "rgba(13, 13, 13, 0.8)",
            borderBottomColor: "rgba(0, 188, 125, 0.3)",
          }}
        >
          <div className="flex items-center gap-3">
            <div
              className="w-8 h-8 rounded flex items-center justify-center"
              style={{ backgroundColor: "rgba(0, 188, 125, 0.9)" }}
            >
              <Radio className="w-4 h-4 text-white" />
            </div>
            <div>
              <h2 className="text-lg font-bold text-white">{action.name}</h2>
              <p className="text-xs text-gray-400">Gerenciamento</p>
            </div>
          </div>
        </div>

        <ScrollArea className="flex-1 max-h-[440px]">
          <div className="p-4 space-y-4">
            <div className="rounded-md p-3" style={{ backgroundColor: "rgba(13, 13, 13, 0.6)" }}>
              <div className="grid grid-cols-2 gap-3 text-sm">
                <div className="flex justify-between">
                  <span className="text-gray-400">Rádio:</span>
                  <span className="text-white font-medium">{action.radio}</span>
                </div>
                <div className="flex justify-between">
                  <span className="text-gray-400">Vagas:</span>
                  <span className="text-white font-medium">
                    {action.escalated.length}/{action.memberLimit}
                  </span>
                </div>
                <div className="flex justify-between">
                  <span className="text-gray-400">Criador:</span>
                  <span className="text-white font-medium">{action.createdBy.name.split(" ")[0]}</span>
                </div>
                <div className="flex justify-between">
                  <span className="text-gray-400">Criado:</span>
                  <span className="text-white font-medium">
                    {new Date(action.createdAt).toLocaleTimeString("pt-BR", {
                      hour: "2-digit",
                      minute: "2-digit",
                    })}
                  </span>
                </div>
              </div>
              <div className="mt-3">
                <Badge
                  className="text-white border-0 text-sm w-full justify-center py-1"
                  style={{
                    backgroundColor: getStatusColor(action.status),
                  }}
                >
                  {action.status}
                </Badge>
              </div>
            </div>

            {canFinalize && (
              <div className="rounded-md p-3" style={{ backgroundColor: "rgba(13, 13, 13, 0.6)" }}>
                <h4 className="text-sm font-medium text-white mb-3 text-center flex items-center justify-center gap-2">
                  <Trophy className="w-4 h-4" style={{ color: "rgba(0, 188, 125, 0.9)" }} />
                  Finalizar Ação
                </h4>
                <div className="grid grid-cols-2 gap-2">
                  <Button
                    onClick={() => handleFinalize("Vitória")}
                    className="bg-green-600 hover:bg-green-700 text-white text-sm py-2 rounded-md"
                  >
                    <Trophy className="w-3 h-3 mr-1" />
                    Vitória
                  </Button>
                  <Button
                    onClick={() => handleFinalize("Derrota")}
                    className="bg-red-600 hover:bg-red-700 text-white text-sm py-2 rounded-md"
                  >
                    <X className="w-3 h-3 mr-1" />
                    Derrota
                  </Button>
                </div>
              </div>
            )}

            {(action.status === "Vitória" || action.status === "Derrota") && (
              <div className="rounded-md p-4 text-center" style={{ backgroundColor: "rgba(13, 13, 13, 0.6)" }}>
                <h4 className="text-sm font-medium text-white mb-2">Resultado Final</h4>
                <div
                  className={`inline-flex items-center gap-2 px-3 py-2 rounded-md text-sm font-medium ${
                    action.status === "Vitória" ? "bg-green-600 text-white" : "bg-red-600 text-white"
                  }`}
                >
                  {action.status === "Vitória" ? <Trophy className="w-4 h-4" /> : <X className="w-4 h-4" />}
                  {action.status}
                </div>
              </div>
            )}

            {action.status !== "Vitória" && action.status !== "Derrota" && (
              <>
                <div className="rounded-md" style={{ backgroundColor: "rgba(13, 13, 13, 0.6)" }}>
                  <div className="p-3 border-b" style={{ borderBottomColor: "rgba(0, 188, 125, 0.2)" }}>
                    <div className="flex items-center justify-between">
                      <div className="flex items-center gap-2">
                        <Users className="w-4 h-4" style={{ color: "rgba(0, 188, 125, 0.9)" }} />
                        <h4 className="text-sm font-medium text-white">Candidatos</h4>
                        <Badge
                          variant="secondary"
                          className="text-xs"
                          style={{
                            backgroundColor: "rgba(0, 188, 125, 0.3)",
                            color: "white",
                          }}
                        >
                          {action.candidates.length}
                        </Badge>
                      </div>
                      {action.candidates.length > 0 && canManage && (
                        <span className="text-xs text-gray-400">Clique + para escalar</span>
                      )}
                    </div>
                  </div>

                  <div className="p-3">
                    {action.candidates.length === 0 ? (
                      <div className="text-center py-4">
                        <Users className="w-6 h-6 text-gray-500 mx-auto mb-2" />
                        <p className="text-gray-400 text-xs">Nenhum candidato</p>
                        <p className="text-gray-500 text-xs">Aguardando inscrições</p>
                      </div>
                    ) : (
                      <div className="space-y-2 max-h-32 overflow-y-auto">
                        {action.candidates.map((candidate: any) => (
                          <div
                            key={candidate.id}
                            className="flex items-center justify-between rounded-md p-2 hover:opacity-80 transition-all"
                            style={{
                              backgroundColor: "rgba(13, 13, 13, 0.4)",
                              border: "1px solid rgba(0, 188, 125, 0.2)",
                            }}
                          >
                            <div className="flex items-center gap-2 flex-1 min-w-0">
                              <div
                                className="w-6 h-6 rounded-full flex items-center justify-center text-white font-medium text-xs"
                                style={{ backgroundColor: "rgba(0, 188, 125, 0.8)" }}
                              >
                                {candidate.name.charAt(0)}
                              </div>
                              <div className="flex-1 min-w-0">
                                <div className="flex items-center gap-2">
                                  <p className="text-white text-sm font-medium truncate">{candidate.name}</p>
                                  <Badge
                                    className={`${getActivityBadgeColor(candidate.dailyActions || 0)} text-white border-0 text-xs px-1.5 py-0.5`}
                                    title={`${candidate.dailyActions || 0} ações hoje`}
                                  >
                                    <Activity className="w-2.5 h-2.5 mr-0.5" />
                                    {candidate.dailyActions || 0}
                                  </Badge>
                                </div>
                                <div className="flex items-center gap-1">
                                  {getRankIcon(candidate.rank)}
                                  <span className={`text-xs ${getRankColor(candidate.rank)}`}>
                                    {candidate.rank || "Soldado"}
                                  </span>
                                </div>
                              </div>
                            </div>
                            <div className="flex items-center gap-1">
                              {canManage && action.escalated.length < action.memberLimit && (
                                <Button
                                  size="sm"
                                  onClick={() => handleEscalate(candidate)}
                                  className="text-white p-1 h-6 w-6 hover:opacity-80 rounded-md"
                                  style={{ backgroundColor: "rgba(0, 188, 125, 0.9)" }}
                                  title="Escalar oficial"
                                >
                                  <UserPlus className="w-3 h-3" />
                                </Button>
                              )}
                              {candidate.id === currentUser.id && action.status === "Escalação Pendente" && (
                                <Button
                                  size="sm"
                                  variant="outline"
                                  onClick={() => handleLeaveAction(candidate.id)}
                                  className="border-red-600 text-red-400 hover:bg-red-600 hover:text-white p-1 h-6 w-6 rounded-md"
                                  title="Sair da candidatura"
                                >
                                  <UserMinus className="w-3 h-3" />
                                </Button>
                              )}
                            </div>
                          </div>
                        ))}
                      </div>
                    )}
                  </div>
                </div>

                <div className="rounded-md" style={{ backgroundColor: "rgba(13, 13, 13, 0.6)" }}>
                  <div className="p-3 border-b" style={{ borderBottomColor: "rgba(0, 188, 125, 0.2)" }}>
                    <div className="flex items-center justify-between">
                      <div className="flex items-center gap-2">
                        <CheckCircle className="w-4 h-4" style={{ color: "rgba(0, 188, 125, 0.9)" }} />
                        <h4 className="text-sm font-medium text-white">Escalados</h4>
                        <Badge
                          variant="secondary"
                          className="text-xs"
                          style={{
                            backgroundColor:
                              action.escalated.length >= action.memberLimit
                                ? "rgba(0, 188, 125, 0.9)"
                                : "rgba(0, 188, 125, 0.3)",
                            color: "white",
                          }}
                        >
                          {action.escalated.length}/{action.memberLimit}
                        </Badge>
                      </div>
                      {action.escalated.length < action.memberLimit && (
                        <span className="text-xs" style={{ color: "rgba(0, 188, 125, 0.7)" }}>
                          {action.memberLimit - action.escalated.length} vagas
                        </span>
                      )}
                    </div>
                  </div>

                  <div className="p-3">
                    {action.escalated.length === 0 ? (
                      <div className="text-center py-4">
                        <CheckCircle className="w-6 h-6 text-gray-500 mx-auto mb-2" />
                        <p className="text-gray-400 text-xs">Nenhum oficial escalado</p>
                        <p className="text-gray-500 text-xs">Selecione candidatos</p>
                      </div>
                    ) : (
                      <div className="space-y-2 max-h-32 overflow-y-auto">
                        {action.escalated.map((escalated: any, index: number) => (
                          <div
                            key={escalated.id}
                            className="flex items-center justify-between rounded-md p-2 hover:opacity-80 transition-all"
                            style={{
                              backgroundColor: "rgba(0, 188, 125, 0.1)",
                              border: "1px solid rgba(0, 188, 125, 0.4)",
                            }}
                          >
                            <div className="flex items-center gap-2 flex-1 min-w-0">
                              <div className="relative">
                                <div
                                  className="w-6 h-6 rounded-full flex items-center justify-center text-white font-medium text-xs"
                                  style={{ backgroundColor: "rgba(0, 188, 125, 0.9)" }}
                                >
                                  {escalated.name.charAt(0)}
                                </div>
                                {index === 0 && (
                                  <div className="absolute -top-1 -right-1 w-3 h-3 bg-yellow-500 rounded-full flex items-center justify-center">
                                    <Star className="w-2 h-2 text-white" />
                                  </div>
                                )}
                              </div>
                              <div className="flex-1 min-w-0">
                                <div className="flex items-center gap-2">
                                  <p className="text-white text-sm font-medium truncate">{escalated.name}</p>
                                  {index === 0 && (
                                    <span className="text-xs" style={{ color: "rgba(0, 188, 125, 0.9)" }}>
                                      Líder
                                    </span>
                                  )}
                                  <Badge
                                    className={`${getActivityBadgeColor(escalated.dailyActions || 0)} text-white border-0 text-xs px-1.5 py-0.5`}
                                    title={`${escalated.dailyActions || 0} ações hoje`}
                                  >
                                    <Activity className="w-2.5 h-2.5 mr-0.5" />
                                    {escalated.dailyActions || 0}
                                  </Badge>
                                </div>
                                <div className="flex items-center gap-1">
                                  {getRankIcon(escalated.rank)}
                                  <span className={`text-xs ${getRankColor(escalated.rank)}`}>
                                    {escalated.rank || "Soldado"}
                                  </span>
                                  <Clock className="w-3 h-3 text-gray-400 ml-1" />
                                  <span className="text-xs text-gray-400">2min</span>
                                </div>
                              </div>
                            </div>
                            {canManage && (
                              <Button
                                size="sm"
                                variant="outline"
                                onClick={() => handleRemoveEscalated(escalated.id)}
                                className="border-red-600 text-red-400 hover:bg-red-600 hover:text-white p-1 h-6 w-6 ml-2 rounded-md"
                                title="Remover oficial"
                              >
                                <UserMinus className="w-3 h-3" />
                              </Button>
                            )}
                          </div>
                        ))}
                      </div>
                    )}
                  </div>
                </div>
              </>
            )}

            {canManage && (
              <div className="space-y-2">
                <Button
                  onClick={handleConfirmEscalation}
                  className="w-full text-white text-sm py-2 hover:opacity-80 rounded-md"
                  style={{ backgroundColor: "rgba(0, 188, 125, 0.9)" }}
                  disabled={!canConfirm}
                >
                  <CheckCircle className="w-4 h-4 mr-2" />
                  Iniciar Ação
                </Button>
                {/* <Button
                  variant="outline"
                  className="w-full bg-transparent text-sm py-2 hover:opacity-80 rounded-md"
                  style={{
                    borderColor: "rgba(0, 188, 125, 0.6)",
                    color: "rgba(0, 188, 125, 0.9)",
                  }}
                >
                  <Bell className="w-4 h-4 mr-2" />
                  Notificar Escalados
                </Button> */}
              </div>
            )}

            {!isCreator && action.status !== "Vitória" && action.status !== "Derrota" && (
              <div className="rounded-md p-3 text-center" style={{ backgroundColor: "rgba(13, 13, 13, 0.6)" }}>
                <p className="text-gray-400 text-sm">
                  {action.status === "Em Andamento"
                    ? "Ação em andamento - aguarde finalização"
                    : action.status === "Escalação Pendente"
                      ? "Apenas o criador pode gerenciar a escalação"
                      : "Aguardando ação do criador"}
                </p>
              </div>
            )}
          </div>
        </ScrollArea>
      </DialogContent>
    </Dialog>
  )
}

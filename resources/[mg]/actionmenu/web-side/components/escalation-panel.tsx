"use client"

import { usePoliceStore } from "@/lib/store"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { ScrollArea } from "@/components/ui/scroll-area"
import { Users, UserPlus, UserMinus, X, CheckCircle, Bell, Trophy, Star, Shield, Clock } from "lucide-react"

interface EscalationPanelProps {
  actionId: string
  onClose: () => void
}

export function EscalationPanel({ actionId, onClose }: EscalationPanelProps) {
  const { actions, currentUser, escalateUser, removeEscalatedUser, confirmEscalation, finalizeAction, notifyActionAvailable } =
    usePoliceStore()

  const action = actions.find((a) => a.id === actionId)

  if (!action) {
    return null
  }

  const isCreator = action.createdBy.id === currentUser.id
  const canManage = isCreator && action.status === "Escalação Pendente"
  const canConfirm = isCreator && action.status === "Escalação Pendente" && action.escalated.length > 0
  const canFinalize = isCreator && action.status === "Em Andamento"

  const handleEscalate = (user: any) => {
    if (action.escalated.length < action.memberLimit) {
      escalateUser(actionId, user)
    }
  }

  const handleRemoveEscalated = (userId: string) => {
    removeEscalatedUser(actionId, userId)
  }

  const handleConfirmEscalation = () => {
    confirmEscalation(actionId)
  }

  const handleFinalize = (result: "Vitória" | "Derrota") => {
    finalizeAction(actionId, result)
  }

  const handleNotifyAction = () => {
    notifyActionAvailable(actionId)
  }

  const getRankIcon = (rank?: string) => {
    switch (rank) {
      case "Capitão":
      case "Tenente":
        return <Star className="w-3 h-3 text-yellow-400" />
      case "Sargento":
        return <Shield className="w-3 h-3 text-blue-400" />
      default:
        return <Users className="w-3 h-3 text-gray-400" />
    }
  }

  const getRankColor = (rank?: string) => {
    switch (rank) {
      case "Capitão":
      case "Tenente":
        return "text-yellow-400"
      case "Sargento":
        return "text-blue-400"
      default:
        return "text-gray-400"
    }
  }

  return (
    <div className="bg-gray-800 rounded border border-gray-700 h-full flex flex-col min-h-0">
      <div className="p-3 border-b border-gray-700">
        <div className="flex items-center justify-between">
          <div className="min-w-0 flex-1">
            <h3 className="text-sm font-semibold text-white truncate">{action.name}</h3>
            <p className="text-xs text-gray-400">
              {action.status === "Vitória" || action.status === "Derrota" ? "Finalizada" : "Gerenciamento"}
            </p>
          </div>
          <Button variant="ghost" size="sm" onClick={onClose} className="text-gray-400 hover:text-white p-0.5 h-5 w-5">
            <X className="w-3 h-3" />
          </Button>
        </div>
      </div>

      <div className="flex-1 overflow-y-auto p-3 space-y-3 min-h-0">
        <div className="bg-gray-700 rounded-lg p-3">
          <div className="grid grid-cols-2 gap-3 text-sm">
            <div className="flex items-center justify-between">
              <span className="text-gray-400">Rádio:</span>
              <span className="text-white font-medium">{action.radio}</span>
            </div>
            <div className="flex items-center justify-between">
              <span className="text-gray-400">Vagas:</span>
              <span className="text-white font-medium">
                {action.escalated.length}/{action.memberLimit}
              </span>
            </div>
          </div>
          <div className="mt-2">
            <Badge
              className={`${
                action.status === "Escalação Pendente"
                  ? "bg-yellow-600"
                  : action.status === "Em Andamento"
                    ? "bg-green-600"
                    : action.status === "Escalação Confirmada"
                      ? "bg-blue-600"
                      : action.status === "Vitória"
                        ? "bg-green-500"
                        : "bg-red-600"
              } text-white border-0 text-sm w-full justify-center py-1`}
            >
              {action.status}
            </Badge>
          </div>
        </div>

        {canFinalize && (
          <div className="bg-gray-700 rounded-lg p-3">
            <h4 className="text-sm font-medium text-white mb-3 text-center flex items-center justify-center gap-2">
              <Trophy className="w-4 h-4" />
              Finalizar Ação
            </h4>
            <div className="grid grid-cols-2 gap-3">
              <Button
                onClick={() => handleFinalize("Vitória")}
                className="bg-green-600 hover:bg-green-700 text-white text-sm py-2 h-8"
              >
                <Trophy className="w-4 h-4 mr-2" />
                Vitória
              </Button>
              <Button
                onClick={() => handleFinalize("Derrota")}
                className="bg-red-600 hover:bg-red-700 text-white text-sm py-2 h-8"
              >
                <X className="w-4 h-4 mr-2" />
                Derrota
              </Button>
            </div>
          </div>
        )}

        {(action.status === "Vitória" || action.status === "Derrota") && (
          <div className="bg-gray-700 rounded-lg p-3 text-center">
            <h4 className="text-sm font-medium text-white mb-2">Resultado Final</h4>
            <div
              className={`inline-flex items-center gap-2 px-4 py-2 rounded-lg text-sm font-medium ${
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
            <div className="bg-gray-700 rounded-lg">
              <div className="p-3 border-b border-gray-600">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-2">
                    <Users className="w-4 h-4 text-yellow-400" />
                    <h4 className="text-sm font-medium text-white">Candidatos</h4>
                    <Badge variant="secondary" className="text-xs">
                      {action.candidates.length}
                    </Badge>
                  </div>
                  {action.candidates.length > 0 && canManage && (
                    <span className="text-xs text-gray-400">Clique + para escalar</span>
                  )}
                </div>
              </div>

              <ScrollArea className="h-32">
                <div className="p-3 space-y-2">
                  {action.candidates.length === 0 ? (
                    <div className="text-center py-4">
                      <Users className="w-6 h-6 text-gray-500 mx-auto mb-2" />
                      <p className="text-gray-400 text-xs">Nenhum candidato</p>
                      <p className="text-gray-500 text-xs">Aguardando inscrições</p>
                    </div>
                  ) : (
                    action.candidates.map((candidate: any) => (
                      <div
                        key={candidate.id}
                        className="flex items-center justify-between bg-gray-600 rounded-lg p-2 hover:bg-gray-550 transition-colors"
                      >
                        <div className="flex items-center gap-2 flex-1 min-w-0">
                          <div className="w-8 h-8 bg-yellow-600 rounded-full flex items-center justify-center text-white font-medium text-sm">
                            {candidate.name.charAt(0)}
                          </div>
                          <div className="flex-1 min-w-0">
                            <p className="text-white text-sm font-medium truncate">{candidate.name}</p>
                            <div className="flex items-center gap-1">
                              {getRankIcon(candidate.rank)}
                              <span className={`text-xs ${getRankColor(candidate.rank)}`}>
                                {candidate.rank || "Soldado"}
                              </span>
                            </div>
                          </div>
                        </div>
                        {canManage && action.escalated.length < action.memberLimit && (
                          <Button
                            size="sm"
                            onClick={() => handleEscalate(candidate)}
                            className="bg-green-600 hover:bg-green-700 text-white p-1 h-7 w-7 ml-2"
                            title="Escalar oficial"
                          >
                            <UserPlus className="w-3 h-3" />
                          </Button>
                        )}
                      </div>
                    ))
                  )}
                </div>
              </ScrollArea>
            </div>

            <div className="bg-gray-700 rounded-lg">
              <div className="p-3 border-b border-gray-600">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-2">
                    <CheckCircle className="w-4 h-4 text-green-400" />
                    <h4 className="text-sm font-medium text-white">Escalados</h4>
                    <Badge
                      variant="secondary"
                      className={`text-xs ${
                        action.escalated.length >= action.memberLimit ? "bg-green-600 text-white" : ""
                      }`}
                    >
                      {action.escalated.length}/{action.memberLimit}
                    </Badge>
                  </div>
                  {action.escalated.length < action.memberLimit && (
                    <span className="text-xs text-orange-400">
                      {action.memberLimit - action.escalated.length} vagas restantes
                    </span>
                  )}
                </div>
              </div>

              <ScrollArea className="h-32">
                <div className="p-3 space-y-2">
                  {action.escalated.length === 0 ? (
                    <div className="text-center py-4">
                      <CheckCircle className="w-6 h-6 text-gray-500 mx-auto mb-2" />
                      <p className="text-gray-400 text-xs">Nenhum oficial escalado</p>
                      <p className="text-gray-500 text-xs">Selecione candidatos</p>
                    </div>
                  ) : (
                    action.escalated.map((escalated: any, index: number) => (
                      <div
                        key={escalated.id}
                        className="flex items-center justify-between bg-green-900/30 border border-green-700 rounded-lg p-2 hover:bg-green-900/40 transition-colors"
                      >
                        <div className="flex items-center gap-2 flex-1 min-w-0">
                          <div className="relative">
                            <div className="w-8 h-8 bg-green-600 rounded-full flex items-center justify-center text-white font-medium text-sm">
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
                              {index === 0 && <span className="text-xs text-yellow-400">Líder</span>}
                            </div>
                            <div className="flex items-center gap-1">
                              {getRankIcon(escalated.rank)}
                              <span className={`text-xs ${getRankColor(escalated.rank)}`}>
                                {escalated.rank || "Soldado"}
                              </span>
                              <Clock className="w-3 h-3 text-gray-400 ml-1" />
                              <span className="text-xs text-gray-400">Há 2min</span>
                            </div>
                          </div>
                        </div>
                        {canManage && (
                          <Button
                            size="sm"
                            variant="outline"
                            onClick={() => handleRemoveEscalated(escalated.id)}
                            className="border-red-600 text-red-400 hover:bg-red-600 hover:text-white p-1 h-7 w-7 ml-2"
                            title="Remover oficial"
                          >
                            <UserMinus className="w-3 h-3" />
                          </Button>
                        )}
                      </div>
                    ))
                  )}
                </div>
              </ScrollArea>
            </div>
          </>
        )}
      </div>

      {canManage && (
        <div className="p-3 space-y-2 border-t border-gray-700">
          <Button
            onClick={handleConfirmEscalation}
            className="w-full bg-blue-600 hover:bg-blue-700 text-white text-sm py-2 h-8"
            disabled={!canConfirm}
          >
            <CheckCircle className="w-4 h-4 mr-2" />
            Iniciar Ação
          </Button>
          <Button
            variant="outline"
            onClick={handleNotifyAction}
            className="w-full border-purple-600 text-purple-400 hover:bg-purple-600 hover:text-white bg-transparent text-xs py-1 h-6"
          >
            <Bell className="w-3 h-3 mr-1" />
            Notificar Policiais
          </Button>
        </div>
      )}

      {!isCreator && action.status !== "Vitória" && action.status !== "Derrota" && (
        <div className="p-3 border-t border-gray-700">
          <div className="bg-gray-700 rounded-lg p-3 text-center">
            <p className="text-gray-400 text-sm">
              {action.status === "Em Andamento"
                ? "Ação em andamento - aguarde finalização"
                : action.status === "Escalação Pendente"
                  ? "Apenas o criador pode gerenciar a escalação"
                  : "Aguardando ação do criador"}
            </p>
          </div>
        </div>
      )}
    </div>
  )
}

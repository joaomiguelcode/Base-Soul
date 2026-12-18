import { usePoliceStore } from "@/lib/store"
import { Button } from "@/components/ui/button"
import { Badge } from "@/components/ui/badge"
import { MemberCard } from "@/components/escalation/member-card"
import { useEffect } from "react"
import {
  Users,
  CheckCircle,
  Radio,
  Clock,
} from "lucide-react"

interface ActionDetailsPanelProps {
  actionId: string
  onBack: () => void
}

export function ActionDetailsPanel({ actionId, onBack }: ActionDetailsPanelProps) {
  const {
    actions,
    currentUser,
    escalateUser,
    removeEscalatedUser,
    assignResponsibility,
    confirmEscalation,
    finalizeAction,
    cancelAction,
    removeCandidate,
    hasFinalizePermission,
    hasManageAnyActionPermission,
    checkFinalizePermission,
    checkManageAnyActionPermission,
  } = usePoliceStore()

  const action = actions.find((a) => a.id === actionId)

  useEffect(() => {
    if (currentUser) {
      checkFinalizePermission()
      checkManageAnyActionPermission()
    }
  }, [currentUser, checkFinalizePermission, checkManageAnyActionPermission])

  if (!action || !currentUser) return null

  const isCreator = action.createdBy.id === currentUser.id
  const canManage = (isCreator || hasManageAnyActionPermission) && action.status === "Escalação Pendente"
  const canConfirm = (isCreator || hasManageAnyActionPermission) && action.status === "Escalação Pendente" && action.escalated.length > 0
  const canFinalize = (isCreator || hasFinalizePermission || hasManageAnyActionPermission) && action.status === "Em Andamento"

  const handleEscalate = async (user: any) => {
    if (action.escalated.length < action.memberLimit) {
      await escalateUser(actionId, user.id)
    }
  }

  const handleRemoveEscalated = async (userId: string) => {
    await removeEscalatedUser(actionId, userId)
  }

  const handleAssignResponsibility = async (userId: string, responsibility: string) => {
    await assignResponsibility(actionId, userId, responsibility)
  }

  const handleConfirmEscalation = async () => {
    await confirmEscalation(actionId)
  }

  const handleFinalize = async (result: "Vitória" | "Derrota") => {
    const backendResult = result === "Vitória" ? "victory" : "defeat"
    await finalizeAction(actionId, backendResult)
    onBack()
  }

  const handleCancel = async () => {
    await cancelAction(actionId)
    onBack()
  }

  const handleLeaveAction = async (userId: string) => {
    await removeCandidate(actionId, userId)
  }


  const getResponsibilityText = (responsibility?: string) => {
    switch (responsibility) {
      case "P1":
        return "P1"
      case "P2":
        return "P2"
      case "C":
        return "Comandante"
      default:
        return null
    }
  }

  const getResponsibilityColor = (responsibility?: string) => {
    switch (responsibility) {
      case "P1":
        return "rgba(86,196,242, 0.9)"
      case "P2":
        return "rgba(86,196,242, 0.7)"
      case "C":
        return "rgba(86,196,242, 1)"
      default:
        return "rgba(86,196,242, 0.5)"
    }
  }

  const isResponsibilityAssigned = (responsibility: string) => {
    return action.escalated.some((member: any) => member.responsibility === responsibility)
  }

  const getStatusColor = (status: string) => {
    switch (status) {
      case "Escalação Pendente":
        return "rgba(86,196,242, 0.7)" 
      case "Em Andamento":
        return "rgba(86,196,242, 0.9)" 
      case "Escalação Confirmada":
        return "rgba(86,196,242, 0.9)" 
      case "Vitória":
        return "rgba(34, 197, 94, 0.8)" 
      case "Derrota":
        return "rgba(239, 68, 68, 0.8)" 
      case "Expirada":
        return "rgba(156, 163, 175, 0.8)" 
      default:
        return "rgba(86,196,242, 0.6)" 
    }
  }

  return (
    <div className="h-full flex flex-col">
      <div className="flex items-center justify-between mb-4 pb-3 border-b gap-2" style={{ borderBottomColor: "rgba(86,196,242, 0.2)" }}>
        <Button
          onClick={onBack}
          className="text-white px-4 py-2 text-xs h-8 hover:opacity-80 flex-shrink-0 whitespace-nowrap"
          style={{ backgroundColor: "rgba(86,196,242, 0.8)" }}
        >
          Voltar
        </Button>
        <div className="flex items-center gap-3 flex-1 min-w-0 overflow-hidden">
          <h2 className="text-base font-bold text-white truncate">{action.name}</h2>
          <Badge
            className="text-white border-0 text-xs px-2 py-1 flex-shrink-0"
            style={{ backgroundColor: getStatusColor(action.status) }}
          >
            {action.status}
          </Badge>
        </div>
      </div>

      <div className="flex-1 overflow-y-auto overflow-x-hidden space-y-4 custom-scrollbar">
        <div className="grid grid-cols-3 gap-3">
          <div className="rounded-md p-3 border min-w-0" style={{ backgroundColor: "rgba(0, 0, 0, 0.4)", borderColor: "rgba(86,196,242, 0.2)" }}>
            <div className="flex items-center gap-2 mb-1">
              <Radio className="w-4 h-4 flex-shrink-0" style={{ color: "rgba(86,196,242, 0.9)" }} />
              <span className="text-xs text-gray-400 truncate">Frequência do Rádio</span>
            </div>
            <p className="text-sm font-bold text-white truncate">{action.radio}</p>
          </div>
          <div className="rounded-md p-3 border min-w-0" style={{ backgroundColor: "rgba(0, 0, 0, 0.4)", borderColor: "rgba(86,196,242, 0.2)" }}>
            <div className="flex items-center gap-2 mb-1">
              <Users className="w-4 h-4 flex-shrink-0" style={{ color: "rgba(86,196,242, 0.9)" }} />
              <span className="text-xs text-gray-400 truncate">Escalados</span>
            </div>
            <p className="text-sm font-bold text-white">{action.escalated.length}/{action.memberLimit}</p>
          </div>
          <div className="rounded-md p-3 border min-w-0" style={{ backgroundColor: "rgba(0, 0, 0, 0.4)", borderColor: "rgba(86,196,242, 0.2)" }}>
            <div className="flex items-center gap-2 mb-1">
              <Clock className="w-4 h-4 flex-shrink-0" style={{ color: "rgba(86,196,242, 0.9)" }} />
              <span className="text-xs text-gray-400 truncate">Criado em</span>
            </div>
            <p className="text-sm font-bold text-white">
              {new Date(action.createdAt).toLocaleTimeString("pt-BR", { hour: "2-digit", minute: "2-digit" })}
            </p>
          </div>
        </div>

        {canFinalize && (
          <div className="rounded-md p-3 border" style={{ backgroundColor: "rgba(0, 0, 0, 0.4)", borderColor: "rgba(86,196,242, 0.2)" }}>
            <p className="text-xs text-gray-400 mb-3">Finalizar Ação</p>
            <div className="flex gap-2">
              <Button
                onClick={() => handleFinalize("Vitória")}
                className="flex-1 bg-green-600 hover:bg-green-700 text-white text-xs py-2 h-9"
              >
                Vitória
              </Button>
              <Button
                onClick={() => handleFinalize("Derrota")}
                className="flex-1 bg-red-600 hover:bg-red-700 text-white text-xs py-2 h-9"
              >
                Derrota
              </Button>
              <Button
                onClick={handleCancel}
                className="flex-1 text-white text-xs py-2 h-9"
                style={{ backgroundColor: "rgba(107, 114, 128, 0.8)" }}
              >
                Cancelar
              </Button>
            </div>
          </div>
        )}

        {(action.status === "Vitória" || action.status === "Derrota" || action.status === "Expirada") && (
          <div className="rounded p-2 text-center border" style={{ backgroundColor: "rgba(0, 0, 0, 0.4)", borderColor: "rgba(86,196,242, 0.2)" }}>
            <div
              className={`inline-flex items-center gap-1 px-2 py-1 rounded text-[10px] font-medium ${
                action.status === "Vitória" ? "bg-green-600 text-white" : action.status === "Derrota" ? "bg-red-600 text-white" : "bg-gray-500 text-white"
              }`}
            >
              {action.status}
            </div>
          </div>
        )}

        {action.status !== "Vitória" && action.status !== "Derrota" && action.status !== "Expirada" && (
          <>
            <div className="rounded-md border overflow-hidden" style={{ backgroundColor: "rgba(0, 0, 0, 0.4)", borderColor: "rgba(86,196,242, 0.2)" }}>
              <div className="p-3 border-b" style={{ borderBottomColor: "rgba(86,196,242, 0.15)" }}>
                <div className="flex items-center gap-2">
                  <Users className="w-4 h-4 flex-shrink-0" style={{ color: "rgba(86,196,242, 0.9)" }} />
                  <h4 className="text-sm font-semibold text-white">Candidatos</h4>
                  <Badge className="text-xs px-2 py-0.5 flex-shrink-0" style={{ backgroundColor: "rgba(86,196,242, 0.3)", color: "white" }}>
                    {action.candidates.length}
                  </Badge>
                </div>
              </div>
              <div className="p-3">
                {action.candidates.length === 0 ? (
                  <div className="text-center py-4">
                    <p className="text-gray-400 text-xs">Nenhum candidato</p>
                  </div>
                ) : (
                  <div className="space-y-2">
                    {action.candidates.map((candidate: any) => (
                      <div
                        key={candidate.id}
                        className="flex items-center justify-between gap-2 rounded-md p-2.5 hover:opacity-90 transition-all min-w-0"
                        style={{ backgroundColor: "rgba(0, 0, 0, 0.5)", border: "1px solid rgba(86,196,242, 0.2)" }}
                      >
                        <div className="flex items-center gap-2 flex-1 min-w-0 overflow-hidden">
                          <div
                            className="w-8 h-8 rounded-full flex items-center justify-center text-white font-medium text-xs flex-shrink-0"
                            style={{ backgroundColor: "rgba(86,196,242, 0.8)" }}
                          >
                            {candidate.name.charAt(0)}
                          </div>
                          <p className="text-white text-xs font-medium truncate min-w-0">{candidate.name}</p>
                        </div>
                        <div className="flex items-center gap-2 flex-shrink-0">
                          {canManage && action.escalated.length < action.memberLimit && (
                            <Button
                              size="sm"
                              onClick={() => handleEscalate(candidate)}
                              className="text-white px-2 h-7 hover:opacity-80 text-[10px] whitespace-nowrap"
                              style={{ backgroundColor: "rgba(86,196,242, 0.9)" }}
                            >
                              Escalar
                            </Button>
                          )}
                          {candidate.id === currentUser.id && action.status === "Escalação Pendente" && (
                            <Button
                              size="sm"
                              onClick={() => handleLeaveAction(candidate.id)}
                              className="bg-red-600 hover:bg-red-700 text-white px-2 h-7 text-[10px] whitespace-nowrap"
                            >
                              Sair
                            </Button>
                          )}
                        </div>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            </div>

            <div className="rounded-md border overflow-hidden" style={{ backgroundColor: "rgba(0, 0, 0, 0.4)", borderColor: "rgba(86,196,242, 0.2)" }}>
              <div className="p-3 border-b" style={{ borderBottomColor: "rgba(86,196,242, 0.15)" }}>
                <div className="flex items-center gap-2">
                  <CheckCircle className="w-4 h-4 flex-shrink-0" style={{ color: "rgba(86,196,242, 0.9)" }} />
                  <h4 className="text-sm font-semibold text-white">Escalados</h4>
                  <Badge
                    className="text-xs px-2 py-0.5 flex-shrink-0"
                    style={{
                      backgroundColor: action.escalated.length >= action.memberLimit ? "rgba(86,196,242, 0.9)" : "rgba(86,196,242, 0.3)",
                      color: "white",
                    }}
                  >
                    {action.escalated.length}/{action.memberLimit}
                  </Badge>
                </div>
              </div>
              <div className="p-3">
                {action.escalated.length === 0 ? (
                  <div className="text-center py-4">
                    <p className="text-gray-400 text-xs">Nenhum oficial escalado</p>
                  </div>
                ) : (
                  <div className="space-y-2">
                    {action.escalated.map((escalated: any, index: number) => (
                      <MemberCard
                        key={escalated.id}
                        member={escalated}
                        index={index}
                        canManage={canManage}
                        isResponsibilityAssigned={isResponsibilityAssigned}
                        onAssignResponsibility={handleAssignResponsibility}
                        onRemove={handleRemoveEscalated}
                        getResponsibilityText={getResponsibilityText}
                        getResponsibilityColor={getResponsibilityColor}
                      />
                    ))}
                  </div>
                )}
              </div>
            </div>
          </>
        )}

        {canManage && (
          <div className="flex gap-2">
            <Button
              onClick={handleConfirmEscalation}
              className="flex-1 text-white text-xs py-2.5 h-10 hover:opacity-80 whitespace-nowrap"
              style={{ backgroundColor: "rgba(86,196,242, 0.9)" }}
              disabled={!canConfirm}
            >
              Iniciar Ação
            </Button>
            <Button
              onClick={handleCancel}
              className="flex-1 bg-red-600 hover:bg-red-700 text-white text-xs py-2.5 h-10 hover:opacity-80 whitespace-nowrap"
            >
              Cancelar Ação
            </Button>
          </div>
        )}

        {!isCreator && !hasFinalizePermission && !hasManageAnyActionPermission && action.status !== "Vitória" && action.status !== "Derrota" && action.status !== "Expirada" && (
          <div className="rounded p-2 text-center border" style={{ backgroundColor: "rgba(0, 0, 0, 0.4)", borderColor: "rgba(86,196,242, 0.2)" }}>
            <p className="text-gray-400 text-[10px]">
              {action.status === "Em Andamento"
                ? "Ação em andamento - aguarde finalização"
                : action.status === "Escalação Pendente"
                ? "Apenas o criador pode gerenciar a escalação"
                : "Aguardando ação do criador"}
            </p>
          </div>
        )}
      </div>
    </div>
  )
}


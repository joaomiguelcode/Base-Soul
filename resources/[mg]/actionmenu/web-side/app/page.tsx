"use client"

import { useState } from "react"
import { usePoliceStore } from "@/lib/store"
import { ActionCard } from "@/components/action-card"
import { NewActionModal } from "@/components/new-action-modal"
import { EscalationModal } from "@/components/escalation-modal"
import { Button } from "@/components/ui/button"
import { Plus, Users, Wifi, Battery, Signal, AlertTriangle } from "lucide-react"

export default function PoliceDashboard() {
  const { actions, currentUser } = usePoliceStore()
  const [showNewActionModal, setShowNewActionModal] = useState(false)
  const [selectedAction, setSelectedAction] = useState<string | null>(null)

  const pendingActions = actions.filter((action) => action.status === "Escalação Pendente")
  const activeActions = actions.filter((action) => action.status === "Em Andamento")
  const confirmedActions = actions.filter((action) => action.status === "Escalação Confirmada")

  const currentTime = new Date().toLocaleTimeString("pt-BR", {
    hour: "2-digit",
    minute: "2-digit",
  })

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-600 via-slate-700 to-slate-800 p-8 flex items-center justify-center">
      <div className="relative">
        <div
          className="w-[800px] h-[600px] rounded-2xl p-5 shadow-2xl border-2"
          style={{
            backgroundColor: "rgba(13, 13, 13, 0.9)",
            borderColor: "rgba(0, 188, 125, 0.3)",
          }}
        >
          <div className="w-full h-full bg-black rounded-xl overflow-hidden relative">
            <div
              className="px-3 py-1 flex items-center justify-between text-white text-xs border-b"
              style={{
                backgroundColor: "rgba(13, 13, 13, 0.8)",
                borderBottomColor: "rgba(0, 188, 125, 0.3)",
              }}
            >
              <div className="flex items-center gap-2">
                <div className="w-1.5 h-1.5 rounded-full" style={{ backgroundColor: "rgba(0, 188, 125, 0.9)" }}></div>
                <span className="text-xs">Departamento Policial Soul</span>
              </div>
              <div className="flex items-center gap-2">
                <Wifi className="w-3 h-3" />
                <Signal className="w-3 h-3" />
                <Battery className="w-3 h-3" />
                <span className="font-mono text-xs">{currentTime}</span>
              </div>
            </div>

            <div
              className="h-[calc(100%-28px)] overflow-hidden text-white"
              style={{ backgroundColor: "rgba(13, 13, 13, 0.8)" }}
            >
              <div className="p-4 h-full flex flex-col">
                <div className="flex items-center justify-between mb-3">
                  <div>
                    <h1 className="text-xl font-bold text-white">Central de Escalação</h1>
                    <p className="text-gray-400 text-xs">Sistema FiveM</p>
                  </div>
                  <div className="flex items-center gap-2">
                    <div className="text-right text-xs">
                      <p className="text-gray-400">{currentUser.name}</p>
                      <p className="text-gray-500">ID: {currentUser.id}</p>
                    </div>
                    <Button
                      onClick={() => setShowNewActionModal(true)}
                      className="text-white px-3 py-1 text-xs h-7 hover:opacity-80"
                      style={{ backgroundColor: "rgba(0, 188, 125, 0.9)" }}
                    >
                      <Plus className="w-4 h-4 mr-1" />
                      NOVA
                    </Button>
                  </div>
                </div>

                <div className="grid grid-cols-2 gap-2 mb-3">
                  <div
                    className="rounded-md p-2 text-center border"
                    style={{
                      backgroundColor: "rgba(13, 13, 13, 0.6)",
                      borderColor: "rgba(0, 188, 125, 0.3)",
                    }}
                  >
                    <div
                      className="w-6 h-6 rounded mx-auto mb-1 flex items-center justify-center"
                      style={{ backgroundColor: "rgba(0, 188, 125, 0.8)" }}
                    >
                      <AlertTriangle className="w-4 h-4 text-white" />
                    </div>
                    <p className="text-sm font-bold" style={{ color: "rgba(0, 188, 125, 0.9)" }}>
                      {pendingActions.length}
                    </p>
                    <p className="text-xs text-gray-400">Pendentes</p>
                  </div>
                  <div
                    className="rounded-md p-2 text-center border"
                    style={{
                      backgroundColor: "rgba(13, 13, 13, 0.6)",
                      borderColor: "rgba(0, 188, 125, 0.3)",
                    }}
                  >
                    <div
                      className="w-6 h-6 rounded mx-auto mb-1 flex items-center justify-center"
                      style={{ backgroundColor: "rgba(0, 188, 125, 0.8)" }}
                    >
                      <Users className="w-4 h-4 text-white" />
                    </div>
                    <p className="text-sm font-bold" style={{ color: "rgba(0, 188, 125, 0.9)" }}>
                      {activeActions.length + confirmedActions.length}
                    </p>
                    <p className="text-xs text-gray-400">Ativas</p>
                  </div>
                </div>

                <div
                  className="flex-1 rounded-md border flex flex-col min-h-0"
                  style={{
                    backgroundColor: "rgba(13, 13, 13, 0.6)",
                    borderColor: "rgba(0, 188, 125, 0.3)",
                  }}
                >
                  <div className="p-2 border-b" style={{ borderBottomColor: "rgba(0, 188, 125, 0.3)" }}>
                    <h2 className="text-sm font-semibold text-white">Ações Ativas</h2>
                  </div>
                  <div className="flex-1 overflow-y-auto p-2 min-h-0">
                    {[...pendingActions, ...activeActions, ...confirmedActions].length === 0 ? (
                      <div className="text-center py-8">
                        <Users className="w-12 h-12 text-gray-600 mx-auto mb-3" />
                        <p className="text-gray-400 text-sm">Nenhuma ação ativa</p>
                        <p className="text-gray-500 text-xs mt-1">Clique em "NOVA" para criar uma ação</p>
                      </div>
                    ) : (
                      <div className="grid grid-cols-2 gap-2">
                        {[...pendingActions, ...activeActions, ...confirmedActions].map((action) => (
                          <ActionCard
                            key={action.id}
                            action={action}
                            onSelect={() => setSelectedAction(action.id)}
                            isSelected={selectedAction === action.id}
                          />
                        ))}
                      </div>
                    )}
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>

        <div className="absolute bottom-2 left-1/2 transform -translate-x-1/2">
          <div
            className="w-8 h-8 rounded-md border flex items-center justify-center"
            style={{
              backgroundColor: "rgba(13, 13, 13, 0.8)",
              borderColor: "rgba(0, 188, 125, 0.3)",
            }}
          >
            <div className="w-4 h-4 rounded-md" style={{ backgroundColor: "rgba(0, 188, 125, 0.6)" }}></div>
          </div>
        </div>
      </div>

      <NewActionModal isOpen={showNewActionModal} onClose={() => setShowNewActionModal(false)} />
      <EscalationModal actionId={selectedAction} isOpen={!!selectedAction} onClose={() => setSelectedAction(null)} />
    </div>
  )
}

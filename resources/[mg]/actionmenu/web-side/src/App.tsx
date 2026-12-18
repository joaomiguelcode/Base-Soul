import { useState, useEffect } from "react"
import { motion, AnimatePresence } from 'framer-motion'
import { usePoliceStore } from "@/lib/store"
import { isFiveMEnvironment, fetchNui } from "@/lib/fivem"
import { ActionCard } from "@/components/action-card"
import { NewActionPanel } from "@/components/new-action-panel"
import { StatsPanel } from "@/components/stats-panel"
import { ActionDetailsPanel } from "@/components/action-details-panel"
import { Plus, Radio, BarChart3, Wifi, Battery, Signal } from "lucide-react"

function App() {
  const isFiveM = isFiveMEnvironment()
  
  const { actions, hasGraficsPermission, checkGraficsPermission } = usePoliceStore()
  const [showNewActionModal, setShowNewActionModal] = useState(false)
  const [selectedAction, setSelectedAction] = useState<string | null>(null)
  const [visible, setVisible] = useState(!isFiveM)
  const [activeTab, setActiveTab] = useState<'actions' | 'stats'>('actions')

  useEffect(() => {
    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.key === 'Escape' && visible) {
        event.preventDefault()
        event.stopPropagation()

        if (showNewActionModal) {
          setShowNewActionModal(false)
          return
        }
        if (selectedAction) {
          setSelectedAction(null)
          return
        }
        
        fetchNui('closeNUI').then(() => {})
      }
    }

    if (visible) {
      document.addEventListener('keydown', handleKeyDown, { passive: false })
    }

    return () => {
      document.removeEventListener('keydown', handleKeyDown)
    }
  }, [visible, showNewActionModal, selectedAction])

  useEffect(() => {
    const handler = (event: MessageEvent) => {
      if (event.data.action === 'setVisible') {
        setVisible(!!event.data.payload)
      }
    }
    window.addEventListener('message', handler)
    return () => window.removeEventListener('message', handler)
  }, [])

  useEffect(() => {
    if (visible) {
      checkGraficsPermission()
    }
  }, [visible, checkGraficsPermission])

  const pendingActions = actions.filter((action: any) => action.status === "Escalação Pendente")
  const activeActions = actions.filter((action: any) => action.status === "Em Andamento")
  const confirmedActions = actions.filter((action: any) => action.status === "Escalação Confirmada")

  if (!visible) return null

  const renderEmptyState = (icon: any, title: string, subtitle: string) => (
    <div className="h-full flex flex-col items-center justify-center">
      {icon}
      <p className="text-white text-sm mt-3">{title}</p>
      <p className="text-gray-400 text-xs mt-1">{subtitle}</p>
    </div>
  )

  const renderContent = () => {
    if (activeTab === 'stats') return <StatsPanel />

    const items = [...pendingActions, ...activeActions, ...confirmedActions]

    if (items.length === 0) {
      return renderEmptyState(
        <Radio className="w-12 h-12" style={{ color: "rgba(86,196,242, 0.5)" }} />,
        "Nenhuma ação ativa",
        "Clique em 'Nova Ação' para criar uma ação"
      )
    }

    return (
      <div className="space-y-2">
        {items.map((action: any) => (
          <ActionCard
            key={action.id}
            action={action}
            onSelect={() => setSelectedAction(action.id)}
            isSelected={selectedAction === action.id}
          />
        ))}
      </div>
    )
  }

  const currentTime = new Date().toLocaleTimeString("pt-BR", {
    hour: "2-digit",
    minute: "2-digit",
  })

  return (
    <div className="min-h-screen flex items-center justify-center font-rubik" style={{ background: 'transparent' }}>
      <div className="relative font-rubik">
        <div
          className="w-[900px] h-[650px] p-6 font-rubik relative overflow-hidden"
          style={{
            backgroundColor: "rgba(15, 15, 25, 0.96)",
            border: "2px solid rgba(86, 196, 242, 0.25)",
            borderRadius: "32px",
            outline: "none",
            boxShadow: "0 25px 60px rgba(0,0,0,0.6), inset 0 1px 2px rgba(86, 196, 242, 0.15)",
          }}
        >
          {/* Decorative corner elements */}
          <div className="absolute top-0 left-0 w-32 h-32 opacity-20" style={{
            background: 'radial-gradient(circle at top left, rgba(86, 196, 242, 0.4) 0%, transparent 70%)'
          }} />
          <div className="absolute bottom-0 right-0 w-32 h-32 opacity-20" style={{
            background: 'radial-gradient(circle at bottom right, rgba(86, 196, 242, 0.4) 0%, transparent 70%)'
          }} />

          {/* Header with horizontal navigation */}
          <div className="relative z-10 grid grid-cols-3 items-center mb-5">
            {/* Logo and Status */}
            <div className="flex items-center gap-3">
              <div 
                className="w-10 h-10 rounded-xl flex items-center justify-center relative overflow-hidden"
                style={{
                  background: 'linear-gradient(135deg, rgba(86, 196, 242, 0.3) 0%, rgba(86, 196, 242, 0.1) 100%)',
                  border: '1px solid rgba(86, 196, 242, 0.4)',
                }}
              >
                <Radio className="w-5 h-5 text-white relative z-10" />
                <div className="absolute inset-0 bg-gradient-to-br from-transparent to-cyan-500/10" />
              </div>
              <div>
                <div className="flex items-center gap-2">
                  <span className="text-white font-bold text-sm tracking-wide">Escalação</span>
                  <div className="w-1.5 h-1.5 rounded-full animate-pulse" style={{ backgroundColor: '#56c4f2' }} />
                </div>
                <div className="flex items-center gap-2 text-[10px] text-gray-500 mt-0.5">
                  <Wifi className="w-3 h-3" />
                  <Signal className="w-3 h-3" />
                  <Battery className="w-3 h-3" />
                  <span className="font-mono ml-1">{currentTime}</span>
                </div>
              </div>
            </div>

            {/* Horizontal Navigation Tabs - Centered */}
            <div className="flex justify-center">
              <div 
                className="flex items-center gap-1 p-1.5 rounded-2xl"
                style={{
                  backgroundColor: "rgba(0, 0, 0, 0.3)",
                  border: "1px solid rgba(86, 196, 242, 0.2)",
                }}
              >
                <button
                  onClick={() => {
                    setActiveTab('actions')
                    setShowNewActionModal(false)
                    setSelectedAction(null)
                  }}
                  className="px-4 py-2 rounded-xl flex items-center gap-2 transition-all duration-200"
                  style={{
                    backgroundColor: activeTab === 'actions' ? 'rgba(86, 196, 242, 0.25)' : 'transparent',
                    border: activeTab === 'actions' ? '1px solid rgba(86, 196, 242, 0.4)' : '1px solid transparent',
                  }}
                >
                  <Radio className="w-4 h-4 text-white" />
                  <span className="text-[11px] text-white font-medium">Ações</span>
                </button>
                
                {hasGraficsPermission && (
                  <button
                    onClick={() => {
                      setActiveTab('stats')
                      setShowNewActionModal(false)
                      setSelectedAction(null)
                    }}
                    className="px-4 py-2 rounded-xl flex items-center gap-2 transition-all duration-200"
                    style={{
                      backgroundColor: activeTab === 'stats' ? 'rgba(86, 196, 242, 0.25)' : 'transparent',
                      border: activeTab === 'stats' ? '1px solid rgba(86, 196, 242, 0.4)' : '1px solid transparent',
                    }}
                  >
                    <BarChart3 className="w-4 h-4 text-white" />
                    <span className="text-[11px] text-white font-medium">Estatísticas</span>
                  </button>
                )}
              </div>
            </div>

            {/* Action Buttons */}
            <div className="flex items-center justify-end gap-2">
              {activeTab === 'actions' && !showNewActionModal && !selectedAction && (
                <button
                  onClick={() => {
                    setShowNewActionModal(true)
                    setSelectedAction(null)
                  }}
                  className="px-4 py-2 rounded-xl flex items-center gap-2 transition-all duration-200"
                  style={{
                    background: showNewActionModal 
                      ? 'linear-gradient(135deg, rgba(86, 196, 242, 0.4) 0%, rgba(86, 196, 242, 0.2) 100%)'
                      : 'rgba(86, 196, 242, 0.15)',
                    border: '1px solid rgba(86, 196, 242, 0.3)',
                  }}
                >
                  <Plus className="w-4 h-4 text-white" />
                  <span className="text-[11px] text-white font-medium">Nova Ação</span>
                </button>
              )}
            </div>
          </div>

          {/* Main Content Area with new styling */}
          <div 
            className="relative z-10 h-[calc(100%-120px)] rounded-2xl overflow-hidden"
            style={{
              background: 'linear-gradient(180deg, rgba(20, 30, 50, 0.5) 0%, rgba(10, 20, 35, 0.5) 100%)',
              border: '1px solid rgba(86, 196, 242, 0.15)',
              boxShadow: 'inset 0 2px 10px rgba(0, 0, 0, 0.3)',
            }}
          >
            <div className="h-full p-5 overflow-y-auto custom-scrollbar">
              <AnimatePresence mode="wait">
                <motion.div
                  key={`${activeTab}-${showNewActionModal}-${selectedAction}`}
                  initial={{ opacity: 0, scale: 0.98 }}
                  animate={{ opacity: 1, scale: 1 }}
                  exit={{ opacity: 0, scale: 0.98 }}
                  transition={{ duration: 0.25, ease: [0.4, 0, 0.2, 1] }}
                  className="h-full"
                >
                  {showNewActionModal && activeTab === 'actions' ? (
                    <NewActionPanel 
                      onBack={() => {
                        setShowNewActionModal(false)
                      }} 
                    />
                  ) : selectedAction && activeTab === 'actions' ? (
                    <ActionDetailsPanel actionId={selectedAction} onBack={() => setSelectedAction(null)} />
                  ) : (
                    renderContent()
                  )}
                </motion.div>
              </AnimatePresence>
            </div>
          </div>

          {/* Footer */}
          <div className="relative z-10 mt-4 flex items-center justify-between">
            <div className="flex items-center gap-2 text-[10px] text-gray-500">
              <div className="w-1 h-1 rounded-full bg-cyan-500/50" />
              <span>Sistema de Escalação v1.0</span>
            </div>
            <div className="flex items-center gap-2 text-[10px] text-gray-500">
              {activeTab === 'actions' && !showNewActionModal && !selectedAction && (
                <div className="flex items-center gap-2">
                  <div className="px-2 py-0.5 rounded-lg bg-black/30 text-cyan-400 border border-cyan-500/30 font-mono text-[9px]">
                    {pendingActions.length} Pendentes
                  </div>
                  <div className="px-2 py-0.5 rounded-lg bg-black/30 text-cyan-400 border border-cyan-500/30 font-mono text-[9px]">
                    {activeActions.length + confirmedActions.length} Ativas
                  </div>
                </div>
              )}
              <kbd className="px-2 py-0.5 rounded-lg bg-black/30 text-cyan-400 border border-cyan-500/30 font-mono">ESC</kbd>
              <span className="ml-2">{selectedAction || showNewActionModal ? 'Voltar' : 'Fechar'}</span>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

export default App

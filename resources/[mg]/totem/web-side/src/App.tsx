import { useState, useEffect } from "react"
import { isFiveMEnvironment } from "@/lib/fivem"
import { nuiRequest } from "@/lib/nui"
import { TotemInterface } from "@/components/totem-interface"
import { ShoppingBag } from "lucide-react"

function App() {
  const isFiveM = isFiveMEnvironment()

  const mockContext = !isFiveM ? {
    restaurantId: 1,
    stationLabel: 'Totem Principal',
    restaurantName: 'Burger Soul',
    restaurantImage: 'https://ui-avatars.com/api/?name=Burger+Soul&background=56c4f2&color=fff&size=128'
  } : null

  const [visible, setVisible] = useState(!isFiveM)
  const [displayVisible, setDisplayVisible] = useState(false)
  const [panelLeaving, setPanelLeaving] = useState(false)
  const [panelEntered, setPanelEntered] = useState(false)
  const [totemContext, setTotemContext] = useState<any | null>(mockContext)

  useEffect(() => {
    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.key === 'Escape' && visible) {
        event.preventDefault()
        event.stopPropagation()
        nuiRequest('closeNUI')
      }
    }

    if (visible) {
      document.addEventListener('keydown', handleKeyDown)
    }

    return () => {
      document.removeEventListener('keydown', handleKeyDown)
    }
  }, [visible])
  
  useEffect(() => {
    const handler = (event: MessageEvent) => {
      if (event.data.action === 'openTotem') {
        setTotemContext(event.data.payload)
        setVisible(true)
        return
      }

      if (event.data.action === 'setVisible') {
        setVisible(!!event.data.payload)
      }
    }
    window.addEventListener('message', handler)
    return () => window.removeEventListener('message', handler)
  }, [])

  useEffect(() => {
    if (visible && totemContext) {
      setDisplayVisible(true)
      setPanelLeaving(false)
      const raf = requestAnimationFrame(() => setPanelEntered(true))
      return () => cancelAnimationFrame(raf)
    } else {
      setPanelLeaving(true)
      const t = setTimeout(() => {
        setDisplayVisible(false)
        setPanelEntered(false)
        setTotemContext(null)
      }, 300)
      return () => clearTimeout(t)
    }
  }, [visible, totemContext])

  const slidePanelClass = [
    'slide-panel',
    panelLeaving ? 'slide-panel-leave' : panelEntered ? 'slide-panel-enter-to' : 'slide-panel-enter-from',
  ].join(' ')

  if (!displayVisible || !totemContext) return null

  return (
    <div className="min-h-screen flex items-center justify-center font-rubik" style={{ background: 'transparent' }}>
      <div className={`relative font-rubik ${slidePanelClass}`}>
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
          <div className="absolute top-0 left-0 w-32 h-32 opacity-20" style={{
            background: 'radial-gradient(circle at top left, rgba(86, 196, 242, 0.4) 0%, transparent 70%)'
          }} />
          <div className="absolute bottom-0 right-0 w-32 h-32 opacity-20" style={{
            background: 'radial-gradient(circle at bottom right, rgba(86, 196, 242, 0.4) 0%, transparent 70%)'
          }} />

          <div className="relative z-10 flex items-center justify-between mb-5">
            <div className="flex items-center gap-3">
              <div 
                className="w-10 h-10 rounded-xl flex items-center justify-center relative overflow-hidden"
                style={{
                  background: 'linear-gradient(135deg, rgba(86, 196, 242, 0.3) 0%, rgba(86, 196, 242, 0.1) 100%)',
                  border: '1px solid rgba(86, 196, 242, 0.4)',
                }}
              >
                <ShoppingBag className="w-5 h-5 text-white relative z-10" />
                <div className="absolute inset-0 bg-gradient-to-br from-transparent to-cyan-500/10" />
              </div>
              <div>
                <span className="text-white font-bold text-sm tracking-wide">Totem de Vendas</span>
              </div>
            </div>
            <div className="flex items-center">
              <img 
                src="https://i.postimg.cc/6QS8Qg7F/LOGO-Soul-2000x2000-Transparente-by-Design-Ideal.png" 
                alt="Logo" 
                className="h-12 w-auto opacity-90"
              />
            </div>
          </div>

          <div 
            className="relative z-10 h-[calc(100%-120px)] rounded-2xl overflow-hidden"
            style={{
              background: 'linear-gradient(180deg, rgba(20, 30, 50, 0.5) 0%, rgba(10, 20, 35, 0.5) 100%)',
              border: '1px solid rgba(86, 196, 242, 0.15)',
              boxShadow: 'inset 0 2px 10px rgba(0, 0, 0, 0.3)',
            }}
          >
            <div className="h-full overflow-y-auto custom-scrollbar">
              <TotemInterface
                context={totemContext}
                onClose={() => nuiRequest('closeNUI')}
              />
            </div>
          </div>

          <div className="relative z-10 mt-4 flex items-center justify-end">
            <div className="text-[10px] text-gray-500">
              <kbd className="px-2 py-0.5 rounded-lg bg-black/30 text-cyan-400 border border-cyan-500/30 font-mono">ESC</kbd>
              <span className="ml-2">Fechar</span>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

export default App

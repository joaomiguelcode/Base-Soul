import { useEffect, useState } from 'react'

export function RaceCreationHUD() {
  const [visible, setVisible] = useState(false)
  const [step, setStep] = useState(0)
  const [message, setMessage] = useState('')

  useEffect(() => {
    const handleMessage = (event: MessageEvent) => {
      if (event.data.action === 'showRaceCreation') {
        setVisible(true)
        setStep(event.data.step || 0)
        setMessage(event.data.message || '')
      } else if (event.data.action === 'hideRaceCreation') {
        setVisible(false)
        setStep(0)
        setMessage('')
      } else if (event.data.action === 'updateRaceCreation') {
        setVisible(true)
        setStep(event.data.step || 0)
        setMessage(event.data.message || '')
      }
    }

    window.addEventListener('message', handleMessage)
    return () => window.removeEventListener('message', handleMessage)
  }, [])

  if (!visible) return null

  const stepMessages = {
    0: 'Pressione E para definir o blip de início',
    1: 'Pressione E para adicionar posição de largada',
    2: 'Pressione E para adicionar checkpoint',
  }

  const currentMessage = message || stepMessages[step as keyof typeof stepMessages] || ''
  const accentColor = '#56c4f2'
  const backgroundColor = 'rgba(20, 25, 35, 0.75)'

  const stepLabels = {
    0: 'INÍCIO',
    1: 'LARGADAS',
    2: 'CHECKPOINTS',
  }

  const stepLabel = stepLabels[step as keyof typeof stepLabels] || 'CRIAÇÃO'

  return (
    <div className="fixed inset-0 pointer-events-none z-50">
      <div
        className="absolute left-16 top-32 animate-css-panel-left"
        style={{
          transformStyle: 'preserve-3d',
        }}
      >
        <div
          style={{
            transform: 'perspective(20cm) rotateX(-5deg) rotateY(5deg)',
            transformStyle: 'preserve-3d',
          }}
        >
          <div className="flex flex-col gap-3">
            <div
              className="flex items-center gap-3 px-4 py-3 rounded-lg backdrop-blur-sm animate-css-slide-left"
              style={{
                backgroundColor: backgroundColor,
                border: '1px solid rgba(255, 255, 255, 0.15)',
                animationDelay: '0.1s',
              }}
            >
              <div className="w-5 h-5 rounded-full flex items-center justify-center" style={{ backgroundColor: `${accentColor}30`, border: `2px solid ${accentColor}` }}>
                <div
                  className="w-2 h-2 rounded-full animate-css-pulse-scale"
                  style={{ backgroundColor: accentColor }}
                />
              </div>
              <div className="flex flex-col">
                <span className="text-white text-xs font-semibold uppercase tracking-wide">ETAPA</span>
                <span className="text-lg font-bold" style={{ color: accentColor }}>
                  {stepLabel}
                </span>
              </div>
            </div>

            <div
              className="flex items-center gap-3 px-4 py-3 rounded-lg backdrop-blur-sm animate-css-slide-left"
              style={{
                backgroundColor: backgroundColor,
                border: '1px solid rgba(255, 255, 255, 0.15)',
                animationDelay: '0.2s',
              }}
            >
              <div className="w-5 h-5 flex items-center justify-center">
                <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" style={{ width: '20px', height: '20px', color: accentColor }}>
                  <path d="M12 2L2 7L12 12L22 7L12 2Z" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
                  <path d="M2 17L12 22L22 17" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
                  <path d="M2 12L12 17L22 12" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
                </svg>
              </div>
              <div className="flex flex-col">
                <span className="text-white text-xs font-semibold uppercase tracking-wide">AÇÃO</span>
                <span
                  key={currentMessage}
                  className="text-sm font-semibold text-white animate-css-rise"
                >
                  {currentMessage}
                </span>
              </div>
            </div>

            <div
              className="px-4 py-3 rounded-lg backdrop-blur-sm animate-css-slide-left"
              style={{
                backgroundColor: backgroundColor,
                border: '1px solid rgba(255, 255, 255, 0.15)',
                animationDelay: '0.3s',
              }}
            >
              <span className="text-white text-xs font-semibold uppercase tracking-wide mb-2 block">CONTROLES</span>
              <div className="space-y-2 mt-2">
                <div className="flex items-center justify-between">
                  <span className="text-gray-300 text-[10px] uppercase tracking-wide">Definir ponto</span>
                  <span
                    className="px-2 py-0.5 rounded text-[9px] font-bold uppercase css-hover-grow"
                    style={{
                      backgroundColor: `${accentColor}20`,
                      color: accentColor,
                      border: `1px solid ${accentColor}60`,
                    }}
                  >
                    E
                  </span>
                </div>
                <div className="flex items-center justify-between">
                  <span className="text-gray-300 text-[10px] uppercase tracking-wide">Apagar último</span>
                  <span
                    className="px-2 py-0.5 rounded text-[9px] font-bold uppercase css-hover-grow"
                    style={{
                      backgroundColor: 'rgba(239, 68, 68, 0.2)',
                      color: '#EF4444',
                      border: '1px solid rgba(239, 68, 68, 0.6)',
                    }}
                  >
                    DEL
                  </span>
                </div>
                <div className="flex items-center justify-between">
                  <span className="text-gray-300 text-[10px] uppercase tracking-wide">Avançar</span>
                  <span
                    className="px-2 py-0.5 rounded text-[9px] font-bold uppercase css-hover-grow"
                    style={{
                      backgroundColor: 'rgba(255, 255, 255, 0.2)',
                      color: '#EAB308',
                      border: '1px solid rgba(255, 255, 255, 0.6)',
                    }}
                  >
                    F2
                  </span>
                </div>
                <div className="flex items-center justify-between">
                  <span className="text-gray-300 text-[10px] uppercase tracking-wide">Cancelar</span>
                  <span
                    className="px-2 py-0.5 rounded text-[9px] font-bold uppercase css-hover-grow"
                    style={{
                      backgroundColor: 'rgba(255, 255, 255, 0.1)',
                      color: '#fff',
                      border: '1px solid rgba(255, 255, 255, 0.3)',
                    }}
                  >
                    ESC
                  </span>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}

import { useEffect } from 'react'

interface RaceFinishProps {
  finishTime: number
  position: number
  eliminated?: boolean
  onClose?: () => void
}

function formatTime(seconds: number | undefined): string {
  if (seconds === undefined || seconds === null || isNaN(seconds)) return '00:00.00'
  
  const safeSeconds = Math.max(0, seconds)
  const mins = Math.floor(safeSeconds / 60)
  const secs = Math.floor(safeSeconds % 60)
  const ms = Math.floor((safeSeconds % 1) * 100)
  
  return `${mins.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}.${ms.toString().padStart(2, '0')}`
}

export function RaceFinish({
  finishTime,
  position,
  eliminated = false,
  onClose
}: RaceFinishProps) {
  const positionColor = eliminated ? '#EF4444' 
                      : position === 1 ? '#EAB308'
                      : position === 2 ? '#C0C0C0'
                      : position === 3 ? '#FFFFFF'
                      : '#FFFFFF'

  const positionText = eliminated ? 'ELIMINADO'
                      : position === 1 ? '1º LUGAR'
                      : position === 2 ? '2º LUGAR'
                      : position === 3 ? '3º LUGAR'
                      : `${position}º LUGAR`

  useEffect(() => {
    const timer = setTimeout(() => {
      if (onClose) {
        onClose()
      }
    }, 5000)

    return () => clearTimeout(timer)
  }, [onClose])

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center pointer-events-none animate-css-fade"
      style={{
        backgroundColor: 'rgba(0, 0, 0, 0.7)',
      }}
    >
      <div className="text-center animate-css-scale" style={{ animationDelay: '0.2s' }}>
        {!eliminated && (
          <div className="mb-4 animate-css-rise" style={{ animationDelay: '0.3s' }}>
            <p className="text-gray-400 text-[10px] uppercase tracking-wider mb-0.5">Tempo Final</p>
            <p className="text-white text-4xl font-bold font-mono tabular-nums leading-none">
              {formatTime(finishTime)}
            </p>
          </div>
        )}
        
        {eliminated && (
          <div className="mb-4 animate-css-rise" style={{ animationDelay: '0.3s' }}>
            <p className="text-gray-400 text-[10px] uppercase tracking-wider mb-0.5">Status</p>
            <p className="text-white text-2xl font-bold leading-none" style={{ color: positionColor }}>
              Você foi eliminado
            </p>
          </div>
        )}

        <div className="animate-css-rise" style={{ animationDelay: '0.4s' }}>
          <p className="text-gray-400 text-[10px] uppercase tracking-wider mb-0.5">Posição</p>
          <p className="text-5xl font-bold leading-none" style={{ color: positionColor }}>
            {positionText}
          </p>
        </div>
      </div>
    </div>
  )
}

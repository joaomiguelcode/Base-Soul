import { useMemo } from 'react'

interface Top3Player {
  position: number
  name: string
  checkpoints: number
  currentTime: number
}

interface RaceScoreboardProps {
  currentTime: number
  checkpointsPassed: number
  totalCheckpoints: number
  position: number
  totalPlayers: number
  bestLapTime?: number
  currentLap?: number
  totalLaps?: number
  top3?: Top3Player[]
  isTimeAttack?: boolean
  timeLimit?: number
}

function formatTime(seconds: number | undefined): string {
  if (seconds === undefined || seconds === null || isNaN(seconds)) return '00:00.000'
  
  const safeSeconds = Math.max(0, seconds)
  const mins = Math.floor(safeSeconds / 60)
  const secs = Math.floor(safeSeconds % 60)
  const ms = Math.floor((safeSeconds % 1) * 1000)
  
  return `${mins.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}:${ms.toString().padStart(3, '0')}`
}
    
function FlagIcon({ className, style }: { className?: string; style?: React.CSSProperties }) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" className={className} style={style}>
      <path d="M5 2V22M5 2H19L15 8L19 14H5" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
      <path d="M5 2H19L15 8L19 14H5" fill="currentColor" opacity="0.8"/>
    </svg>
  )
}

function ClockIcon({ className, style }: { className?: string; style?: React.CSSProperties }) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" className={className} style={style}>
      <circle cx="12" cy="12" r="9" stroke="currentColor" strokeWidth="2"/>
      <path d="M12 7V12L15 15" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
    </svg>
  )
}

function PinIcon({ className, style }: { className?: string; style?: React.CSSProperties }) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" className={className} style={style}>
      <path d="M12 22C12 22 20 16 20 10C20 5.58172 16.4183 2 12 2C7.58172 2 4 5.58172 4 10C4 16 12 22 12 22Z" stroke="currentColor" strokeWidth="2" fill="currentColor" opacity="0.2"/>
      <circle cx="12" cy="10" r="3" stroke="currentColor" strokeWidth="2" fill="currentColor" opacity="0.4"/>
    </svg>
  )
}

export function RaceScoreboard({
  currentTime,
  checkpointsPassed,
  totalCheckpoints,
  currentLap,
  totalLaps,
  isTimeAttack = false,
}: RaceScoreboardProps) {
  const isLastLap = useMemo(() => {
    return currentLap !== undefined && totalLaps !== undefined && currentLap === totalLaps
  }, [currentLap, totalLaps])

  const accentColor = '#56c4f2'
  const backgroundColor = 'rgba(20, 25, 35, 0.75)'
  
  const displayTime = currentTime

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
            transform: 'perspective(15cm) rotateX(-10deg) rotateY(10deg)',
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
            <FlagIcon className="w-5 h-5" style={{ color: accentColor }} />
            <div className="flex items-center gap-2">
              <span className="text-white text-sm font-semibold">LAP</span>
              <span className="text-white text-sm font-bold">
                {currentLap ?? 1}/{totalLaps ?? 1}
              </span>
              {isLastLap && (
                <button
                  className="ml-2 px-2.5 py-1 rounded text-xs font-semibold text-white"
                  style={{
                    backgroundColor: 'rgba(20, 25, 35, 0.9)',
                    border: '1px solid rgba(255, 255, 255, 0.2)',
                  }}
                >
                  ÚLTIMA VOLTA
                </button>
              )}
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
            <ClockIcon className="w-5 h-5" style={{ color: accentColor }} />
            <div className="flex flex-col">
              <span className="text-white text-sm font-semibold">
                {isTimeAttack ? 'TEMPO RESTANTE' : 'TOTAL'}
              </span>
              <span 
                className="text-lg font-bold font-mono tabular-nums"
                style={{ 
                  color: isTimeAttack && displayTime < 10 ? '#EF4444' : 'white' 
                }}
              >
                {formatTime(displayTime)}
              </span>
            </div>
          </div>

          <div
            className="flex items-center gap-3 px-4 py-3 rounded-lg backdrop-blur-sm animate-css-slide-left"
            style={{
              backgroundColor: backgroundColor,
              border: '1px solid rgba(255, 255, 255, 0.15)',
              animationDelay: '0.3s',
            }}
          >
            <PinIcon className="w-5 h-5" style={{ color: accentColor }} />
            <div className="flex items-center gap-2">
              <span className="text-white text-sm font-semibold">CHECKPOINT</span>
              <span className="text-lg font-bold" style={{ color: accentColor }}>
                {checkpointsPassed ?? 0}
              </span>
              <span className="text-white text-sm"> / {totalCheckpoints ?? 0}</span>
            </div>
          </div>
        </div>
        </div>
      </div>
    </div>
  )
}


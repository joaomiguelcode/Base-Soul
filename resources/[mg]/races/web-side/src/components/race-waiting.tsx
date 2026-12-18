import { fetchNui } from '@/lib/fivem'

interface RaceWaitingProps {
  timeLeft: number
  playersCount?: number
  maxPlayers?: number
  canLeave?: boolean
}

function ClockIcon({ className, style }: { className?: string; style?: React.CSSProperties }) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" className={className} style={style}>
      <circle cx="12" cy="12" r="9" stroke="currentColor" strokeWidth="2"/>
      <path d="M12 7V12L15 15" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
    </svg>
  )
}

function UsersIcon({ className, style }: { className?: string; style?: React.CSSProperties }) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" className={className} style={style}>
      <circle cx="9" cy="7" r="3" stroke="currentColor" strokeWidth="2"/>
      <path d="M3 21C3 17.134 5.68629 14 9 14C12.3137 14 15 17.134 15 21" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
      <circle cx="17" cy="7" r="3" stroke="currentColor" strokeWidth="2" opacity="0.6"/>
      <path d="M21 21C21 18.5 19.5 16.5 17 16" stroke="currentColor" strokeWidth="2" strokeLinecap="round" opacity="0.6"/>
    </svg>
  )
}

export function RaceWaiting({ timeLeft, playersCount = 0, maxPlayers = 8, canLeave = true }: RaceWaitingProps) {
  const minutes = Math.floor(timeLeft / 60)
  const seconds = timeLeft % 60
  const formattedTime = `${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`

  const accentColor = '#56c4f2'
  const backgroundColor = 'rgba(20, 25, 35, 0.75)'

  const handleLeave = () => {
    if (canLeave) {
      fetchNui('leaveRace', {}).catch(() => {})
    }
  }

  return (
    <>
      <div className="fixed inset-0 pointer-events-none z-[9999]">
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
                <ClockIcon className="w-5 h-5" style={{ color: accentColor }} />
                <div className="flex flex-col">
                  <span className="text-white text-sm font-semibold">CORRIDA INICIARÁ EM</span>
                  <span className="text-white text-lg font-bold font-mono tabular-nums" style={{ color: accentColor }}>
                    {formattedTime}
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
                <UsersIcon className="w-5 h-5" style={{ color: accentColor }} />
                <div className="flex items-center gap-2">
                  <span className="text-white text-sm font-semibold">CORREDORES</span>
                  <span className="text-lg font-bold" style={{ color: accentColor }}>
                    {playersCount}
                  </span>
                  <span className="text-white text-sm"> / {maxPlayers}</span>
                </div>
              </div>                  
              {canLeave && (
                <button
                  className="flex items-center justify-center px-4 py-2 rounded-lg backdrop-blur-sm pointer-events-auto text-red-400 text-sm font-medium transition-colors hover:text-red-300 whitespace-nowrap animate-css-slide-left css-active-press"
                  onClick={handleLeave}
                  style={{
                    backgroundColor: backgroundColor,
                    border: '1px solid rgba(255, 255, 255, 0.15)',
                    animationDelay: '0.3s',
                  }}
                >
                  <span>Pressione</span>
                  <span className="font-bold text-red-300 mx-1">E</span>
                  <span>para sair</span>
                </button>
              )}
            </div>
          </div>
        </div>
      </div>
    </>
  )
}


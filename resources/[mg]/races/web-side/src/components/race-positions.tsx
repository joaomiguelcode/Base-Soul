import { useMemo } from 'react'

interface PlayerPosition {
  position: number
  name: string
  checkpoints?: number
  currentTime?: number
}

interface RacePositionsProps {
  top5: PlayerPosition[]
  currentPlayer: PlayerPosition | null
  totalPlayers: number
}

export function RacePositions({
  top5,
  currentPlayer,
}: RacePositionsProps) {
  const accentColor = '#56c4f2'
  const backgroundColor = 'rgba(20, 25, 35, 0.75)'

  const isCurrentPlayerInTop5 = useMemo(() => {
    if (!currentPlayer) return false
    return top5?.some(p => p.position === currentPlayer.position) ?? false
  }, [top5, currentPlayer])

  if (!top5 || top5.length === 0) {
    return null
  }

  const getPositionColor = (position: number) => {
    if (position === 1) return accentColor
    if (position === 2) return accentColor
    if (position === 3) return accentColor
    return 'rgba(255, 255, 255, 0.1)'
  }

  return (
    <div className="fixed inset-0 pointer-events-none z-50">
      <div
        className="absolute right-16 top-32 animate-css-panel-right"
        style={{
          transformStyle: 'preserve-3d',
        }}
      >
        <div
          style={{
            transform: 'perspective(15cm) rotateX(-10deg) rotateY(-10deg)',
            transformStyle: 'preserve-3d',
          }}
        >
          <div className="flex flex-col gap-2">   
            {top5.map((player, index) => (
              <div
                key={player.position}
                className="flex items-center gap-3 px-4 py-2.5 rounded-lg backdrop-blur-sm animate-css-slide-right"
                style={{
                  backgroundColor: backgroundColor,
                  border: '1px solid rgba(255, 255, 255, 0.15)',
                  animationDelay: `${0.1 + index * 0.05}s`,
                }}
              >
                <div
                  className="w-8 h-8 rounded flex items-center justify-center font-bold text-white text-sm"
                  style={{
                    backgroundColor: getPositionColor(player.position),
                  }}
                >
                  {player.position}
                </div>
                <span className="text-white text-sm font-semibold flex-1">
                  {player.name}
                </span>
              </div>
            ))}

            {!isCurrentPlayerInTop5 && currentPlayer && (
              <div
                className="h-px my-1 animate-css-fade"
                style={{
                  backgroundColor: 'rgba(255, 255, 255, 0.2)',
                  animationDelay: '0.4s',
                }}
              />
            )}

            {!isCurrentPlayerInTop5 && currentPlayer && (
              <div
                className="flex items-center gap-3 px-4 py-2.5 rounded-lg backdrop-blur-sm animate-css-slide-right"
                style={{
                  backgroundColor: backgroundColor,
                  border: '2px solid ' + accentColor,
                  animationDelay: '0.5s',
                }}
              >
                <div
                  className="w-8 h-8 rounded flex items-center justify-center font-bold text-white text-sm"
                  style={{
                    backgroundColor: 'rgba(255, 255, 255, 0.1)',
                  }}
                >
                  {currentPlayer.position}
                </div>
                <span className="text-white text-sm font-semibold flex-1" style={{ color: accentColor }}>
                  {currentPlayer.name}
                </span>
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  )
}

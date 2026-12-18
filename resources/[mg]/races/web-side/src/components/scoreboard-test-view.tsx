import { useState, useEffect } from 'react'
import { RaceScoreboard } from './race-scoreboard'

export function ScoreboardTestView() {
  const [currentTime, setCurrentTime] = useState(0)
  const [checkpointsPassed, setCheckpointsPassed] = useState(0)
  const [position, setPosition] = useState(2)
  const [currentLap, setCurrentLap] = useState(1)

  useEffect(() => {
    const interval = setInterval(() => {
      setCurrentTime(prev => prev + 0.1)
    }, 100)

    return () => clearInterval(interval)
  }, [])

  return (
    <div className="w-full h-full relative" style={{ backgroundColor: 'rgba(0, 0, 0, 0.3)' }}>
      <RaceScoreboard
        currentTime={currentTime}
        checkpointsPassed={checkpointsPassed}
        totalCheckpoints={12}
        position={position}
        totalPlayers={8}
        bestLapTime={98.32}
        currentLap={currentLap}
        totalLaps={3}
      />
      
      <div className="absolute bottom-4 left-4 right-4 p-4 rounded-lg backdrop-blur-md" style={{ backgroundColor: 'rgba(20, 25, 35, 0.9)', border: '1px solid rgba(255,255,255, 0.2)' }}>
        <div className="grid grid-cols-4 gap-2">
          <button
            onClick={() => setCheckpointsPassed(prev => Math.min(prev + 1, 12))}
            className="px-3 py-2 rounded text-white text-sm"
            style={{ backgroundColor: 'rgba(59, 130, 246, 0.3)', border: '1px solid rgba(59, 130, 246, 0.5)' }}
          >
            + Checkpoint
          </button>
          <button
            onClick={() => setCheckpointsPassed(prev => Math.max(prev - 1, 0))}
            className="px-3 py-2 rounded text-white text-sm"
            style={{ backgroundColor: 'rgba(239, 68, 68, 0.3)', border: '1px solid rgba(239, 68, 68, 0.5)' }}
          >
            - Checkpoint
          </button>
          <button
            onClick={() => setPosition(prev => prev === 1 ? 8 : prev - 1)}
            className="px-3 py-2 rounded text-white text-sm"
            style={{ backgroundColor: 'rgba(255, 255, 255, 0.3)', border: '1px solid rgba(255, 255, 255, 0.5)' }}
          >
            Posição: {position}º
          </button>
          <button
            onClick={() => setCurrentLap(prev => prev === 3 ? 1 : prev + 1)}
            className="px-3 py-2 rounded text-white text-sm"
            style={{ backgroundColor: 'rgba(0, 188, 125, 0.3)', border: '1px solid rgba(0, 188, 125, 0.5)' }}
          >
            Volta: {currentLap}/3
          </button>
        </div>
      </div>
    </div>
  )
}


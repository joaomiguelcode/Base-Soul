import { useEffect, useState } from 'react'
import { fetchNui } from '@/lib/fivem'

interface RaceCountdownProps {
  countdown: number
  onComplete?: () => void
}

export function RaceCountdown({ countdown, onComplete }: RaceCountdownProps) {
  const [currentNumber, setCurrentNumber] = useState<number | null>(null)
  const [isVisible, setIsVisible] = useState(true)

  useEffect(() => {
    if (countdown !== null && countdown !== undefined) {
      setCurrentNumber(countdown)
      
      fetchNui('playCountdownSound', { number: countdown })
      
      if (countdown === 0) {
        setTimeout(() => {
          setIsVisible(false)
          if (onComplete) onComplete()
        }, 1000)
      }
    }
  }, [countdown, onComplete])

  if (!isVisible || currentNumber === null) return null

  return (
    <div className="fixed inset-0 flex items-center justify-center pointer-events-none z-[10000]">
      {currentNumber > 0 ? (
        <div key={currentNumber} className="relative">
          <div
            className="text-white text-[200px] font-black leading-none animate-css-countdown"
            style={{
              color: '#FFFFFF',
              fontFamily: 'system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif',
              fontWeight: 900,
              letterSpacing: '0.05em',
              textShadow: '2px 2px 4px rgba(0,0,0,0.8)',
            }}
          >
            {currentNumber}
          </div>
        </div>
      ) : (
        <div key="go" className="relative">
          <div
            className="text-white text-[180px] font-black leading-none uppercase animate-css-go"
            style={{
              color: '#FFFFFF',
              fontFamily: 'system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif',
              fontWeight: 900,
              letterSpacing: '0.05em',
              textShadow: '2px 2px 4px rgba(0,0,0,0.8)',
            }}
          >
            GO!
          </div>
        </div>
      )}
    </div>
  )
}


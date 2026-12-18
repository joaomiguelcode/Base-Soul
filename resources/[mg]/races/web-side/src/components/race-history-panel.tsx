import { useEffect } from 'react'
import { useRaceStore } from '@/lib/store'
import { fetchNui } from '@/lib/fivem'
import { formatTime } from '@/lib/utils'
import { Button } from './ui/button'
import { ArrowLeftIcon, TrophyIcon } from './icons/race-icons'

export function RaceHistoryPanel() {
  const { setCurrentView, raceHistory, setRaceHistory } = useRaceStore()
  
  useEffect(() => {
    const loadHistory = async () => {
      const result = await fetchNui('getRaceHistory')
      if (result?.success) {
        setRaceHistory(result.history || [])
      }
    }
    loadHistory()
  }, [setRaceHistory])
  
  
  return (
    <div className="h-full flex flex-col gap-4">
      <div className="flex items-center justify-between">
        <div className="flex items-center gap-3">
          <Button
            size="sm"
            variant="ghost"
            onClick={() => setCurrentView('home')}
            className="!p-2 !rounded-xl"
          >
            <ArrowLeftIcon className="w-5 h-5 text-white" />
          </Button>
          <div>
            <h2 className="text-white font-bold text-xl tracking-wide">Histórico</h2>
            <p className="text-gray-400 text-xs mt-0.5">Suas corridas anteriores</p>
          </div>
        </div>
        
        {raceHistory.length > 0 && (
          <div 
            className="px-3 py-1.5 rounded-lg text-xs font-medium"
            style={{
              backgroundColor: 'rgba(86, 196, 242, 0.15)',
              border: '1px solid rgba(86, 196, 242, 0.3)',
              color: 'rgba(86, 196, 242, 1)',
            }}
          >
            {raceHistory.length} Corrida{raceHistory.length !== 1 ? 's' : ''}
          </div>
        )}
      </div>
      
      <div className="flex-1 overflow-y-auto custom-scrollbar pr-2">
        {raceHistory.length === 0 ? (
          <div className="h-full flex items-center justify-center">
            <div className="text-center animate-css-scale">
              <div className="animate-css-float">
                <TrophyIcon className="w-20 h-20 text-gray-600 mx-auto mb-4" />
              </div>
              <p className="text-gray-300 font-medium text-lg mb-2">Nenhuma corrida no histórico</p>
              <p className="text-gray-500 text-sm">
                Participe de corridas para ver seu histórico aqui
              </p>
            </div>
          </div>
        ) : (
          <div className="space-y-3 pb-4">
            {raceHistory.map((race, index) => {
              const positionColor = race.position === 1 ? 'rgba(255, 255, 255, 0.9)' :
                                   race.position === 2 ? 'rgba(255, 255, 255, 0.9)' :
                                   race.position === 3 ? 'rgba(255, 255, 255, 0.9)' :
                                   'rgba(86, 196, 242, 0.9)'
              
              return (
                <div
                  key={race.race_id || race.id}
                  className="relative overflow-hidden group animate-css-slide-left css-hover-lift"
                  style={{
                    background: 'linear-gradient(90deg, rgba(20, 35, 55, 0.7) 0%, rgba(15, 25, 40, 0.8) 100%)',
                    border: '2px solid rgba(86, 196, 242, 0.25)',
                    borderRadius: '12px',
                    padding: '10px',
                    animationDelay: `${Math.min(index * 0.04, 0.3)}s`,
                  }}
                >
                  <div className="relative z-10 flex items-center gap-2.5">
                    <div
                      className="w-11 h-11 rounded-xl flex flex-col items-center justify-center flex-shrink-0"
                      style={{ 
                        background: `linear-gradient(135deg, ${positionColor}25 0%, ${positionColor}12 100%)`,
                        border: `2px solid ${positionColor}50`,
                        boxShadow: `0 2px 8px ${positionColor}15`,
                      }}
                    >
                      <span className="text-xl font-bold" style={{ color: positionColor }}>
                        {race.position}
                      </span>
                      <span className="text-[7px] text-gray-400 uppercase tracking-wide">º</span>
                    </div>
                    
                    <div className="flex-1 min-w-0">
                      <div className="flex items-start justify-between mb-1">
                        <h3 className="text-white font-bold text-xs truncate pr-1">{race.name}</h3>
                        <span 
                          className="text-[8px] px-1.5 py-0.5 rounded whitespace-nowrap"
                          style={{
                            backgroundColor: 'rgba(0, 0, 0, 0.3)',
                            border: '1px solid rgba(255, 255, 255, 0.1)',
                            color: 'rgba(255, 255, 255, 0.6)',
                          }}
                        >
                          {race.date}
                        </span>
                      </div>
                      
                      <div className="flex items-center gap-2.5 text-[10px]">
                        <span className="text-gray-400">
                          {race.position}º/{race.totalPlayers}
                        </span>
                        <span className="text-gray-400 font-mono">
                          {formatTime(race.time)}
                        </span>
                        {race.prize > 0 ? (
                          <span className="font-bold" style={{ color: 'rgba(0, 188, 125, 0.9)' }}>
                            ${race.prize.toLocaleString('pt-BR')}
                          </span>
                        ) : (
                          <span 
                            className="px-1.5 py-0.5 rounded text-[9px] font-medium"
                            style={{
                              backgroundColor: 'rgba(239, 68, 68, 0.2)',
                              border: '1px solid rgba(239, 68, 68, 0.3)',
                              color: 'rgba(239, 68, 68, 0.9)',
                            }}
                          >
                            Eliminado
                          </span>
                        )}
                      </div>
                    </div>
                  </div>
                </div>
              )
            })}
          </div>
        )}
      </div>
    </div>
  )
}


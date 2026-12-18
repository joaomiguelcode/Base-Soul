import { useEffect, useState } from 'react'
import { useRaceStore } from '@/lib/store'
import { fetchNui } from '@/lib/fivem'
import { formatTime } from '@/lib/utils'
import { Button } from './ui/button'
import { Select } from './ui/select'
import { ArrowLeftIcon, TrophyIcon } from './icons/race-icons'

export function LeaderboardPanel() {
  const { setCurrentView, leaderboard, setLeaderboard, raceCategories } = useRaceStore()
  const [selectedCategory, setSelectedCategory] = useState('all')
  
  useEffect(() => {
    const loadLeaderboard = async () => {
      const result = await fetchNui('getLeaderboard', { category: selectedCategory })
      if (result?.success) {
        setLeaderboard(result.leaderboard || [])
      }
    }
    loadLeaderboard()
  }, [selectedCategory, setLeaderboard])
  
  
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
            <h2 className="text-white font-bold text-xl tracking-wide">Ranking</h2>
            <p className="text-gray-400 text-xs mt-0.5">Os melhores pilotos</p>
          </div>
        </div>
        
        <TrophyIcon className="w-8 h-8 text-white opacity-50" />
      </div>
      
      <div>
        <Select
          value={selectedCategory}
          onChange={(e) => setSelectedCategory(e.target.value)}
          options={[
            { value: 'all', label: 'Todas as Categorias' },
            ...raceCategories.map(cat => ({ value: cat.id, label: cat.name }))
          ]}
        />
      </div>
      
      <div className="flex-1 overflow-y-auto custom-scrollbar pr-2">
        {leaderboard.length === 0 ? (
          <div className="h-full flex items-center justify-center">
            <div className="text-center animate-css-scale">
              <div className="animate-css-trophy">
                <TrophyIcon className="w-20 h-20 text-gray-600 mx-auto mb-4" />
              </div>
              <p className="text-gray-300 font-medium text-lg mb-2">Nenhum dado de ranking</p>
              <p className="text-gray-500 text-sm">
                Os rankings aparecerão conforme corridas forem realizadas
              </p>
            </div>
          </div>
        ) : (
          <div className="space-y-3 pb-4">
            {leaderboard.map((entry, index) => {
              const position = index + 1
              const winRate = Number(entry.winRate) || 0
              const totalRaces = Number(entry.totalRaces) || 0
              const bestTime = Number(entry.bestTime) || 0
              
              const positionColors = {
                1: { bg: 'rgba(255, 255, 255, 0.9)', border: 'rgba(255, 255, 255, 0.5)', glow: 'rgba(255, 255, 255, 0.3)' },
                2: { bg: 'rgba(255, 255, 255, 0.9)', border: 'rgba(255, 255, 255, 0.5)', glow: 'rgba(255, 255, 255, 0.3)' },
                3: { bg: 'rgba(255, 255, 255, 0.9)', border: 'rgba(255, 255, 255, 0.5)', glow: 'rgba(255, 255, 255, 0.3)' },
              }
              const colors = position <= 3 ? positionColors[position as 1 | 2 | 3] : 
                             { bg: 'rgba(86, 196, 242, 0.9)', border: 'rgba(86, 196, 242, 0.5)', glow: 'rgba(86, 196, 242, 0.3)' }
              
              return (
                <div
                  key={entry.user_id}
                  className="relative overflow-hidden group animate-css-slide-left css-hover-lift"
                  style={{
                    background: position <= 3 
                      ? `linear-gradient(90deg, ${colors.glow}12 0%, rgba(15, 25, 40, 0.8) 50%)`
                      : 'linear-gradient(90deg, rgba(20, 35, 55, 0.7) 0%, rgba(15, 25, 40, 0.8) 100%)',
                    border: `2px solid ${colors.border}`,
                    borderRadius: '12px',
                    padding: '10px',
                    boxShadow: position <= 3 ? `0 4px 15px ${colors.glow}` : 'none',
                    animationDelay: `${Math.min(index * 0.04, 0.3)}s`,
                  }}
                >
                  <div className="absolute -left-1 top-1/2 -translate-y-1/2">
                    <div
                      className="w-10 h-10 rounded-xl flex items-center justify-center"
                      style={{
                        background: `linear-gradient(135deg, ${colors.bg} 0%, ${colors.bg.replace('0.9', '0.7')} 100%)`,
                        border: `2px solid ${colors.border}`,
                        boxShadow: `0 3px 12px ${colors.glow}`,
                      }}
                    >
                      <span className="text-lg font-black text-white">
                        {position}
                      </span>
                    </div>
                  </div>

                  <div className="relative z-10 flex items-center gap-2 ml-10"> 
                    {entry.avatar && (
                      <img
                        src={entry.avatar}
                        alt={entry.name}
                        className="w-10 h-10 rounded-xl object-cover css-hover-grow"
                        style={{ 
                          border: `2px solid ${colors.border}`,
                        }}
                        onError={(e) => {
                          e.currentTarget.style.display = 'none'
                        }}
                      />
                    )}
                    
                    <div className="flex-1 min-w-0">
                      <div className="flex items-center gap-1.5 mb-0.5">
                        <h3 className="text-white font-bold text-sm truncate">{entry.name}</h3>
                        {position <= 3 && (
                          <TrophyIcon 
                            className="w-4 h-4 flex-shrink-0" 
                            style={{ color: colors.bg }} 
                          />
                        )}
                      </div>
                      
                      <div className="flex items-center gap-3 text-[10px]">
                        <span className="text-gray-400">{entry.wins}V</span>
                        <span className="text-gray-400">{totalRaces}C</span>
                        <span className="font-bold" style={{ color: colors.bg }}>
                          {winRate.toFixed(0)}%
                        </span>
                        {bestTime > 0 && (
                          <span className="text-gray-400 font-mono">{formatTime(bestTime)}</span>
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


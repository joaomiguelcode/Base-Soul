import { useEffect, useState } from 'react'
import { useRaceStore, ActiveRace } from '@/lib/store'
import { fetchNui } from '@/lib/fivem'
import { Button } from './ui/button'
import { ArrowLeftIcon, CheckpointIcon as FlagIcon } from './icons/race-icons'
import { RaceDetailPanel } from './race-detail-panel'

export function ActiveRacesPanel() {
  const { setCurrentView, activeRaces, setActiveRaces, selectedCategory, raceCategories } = useRaceStore()
  const [selectedRace, setSelectedRace] = useState<ActiveRace | null>(null)
  
  useEffect(() => {
    const loadActiveRaces = async () => {
      const result = await fetchNui('getActiveRaces')
      if (result?.success) {
        setActiveRaces(result.races || [])
      }
    }
    loadActiveRaces()
    
    const interval = setInterval(loadActiveRaces, 5000)
    return () => clearInterval(interval)
  }, [setActiveRaces])
  
  const filteredRaces = selectedCategory
    ? activeRaces.filter(race => race.category === selectedCategory)
    : activeRaces
  
  const category = raceCategories.find(cat => cat.id === selectedCategory)
  
  if (selectedRace) {
    return (
      <RaceDetailPanel 
        race={selectedRace} 
        onBack={() => setSelectedRace(null)}
      />
    )
  }
  
  return (
    <div className="h-full flex flex-col">
      <div className="flex items-center gap-2 mb-4">
        <Button
          size="sm"
          variant="ghost"
          onClick={() => setCurrentView('home')}
          className="px-2"
        >
          <ArrowLeftIcon className="w-4 h-4 text-white" />
        </Button>
        <h2 className="text-white font-bold text-lg">
          Corridas Ativas {category && `- ${category.name}`}
        </h2>
      </div>
      
      <div className="flex-1 overflow-y-auto custom-scrollbar pr-2">
        {filteredRaces.length === 0 ? (
          <div className="h-full flex items-center justify-center animate-css-scale">
            <div className="text-center">
              <div className="animate-css-scale" style={{ animationDelay: '0.1s' }}>
                <FlagIcon className="w-16 h-16 text-gray-600 mx-auto mb-4" />
              </div>
              <p className="text-gray-400 animate-css-rise" style={{ animationDelay: '0.2s' }}>
                Nenhuma corrida disponível
              </p>
              <p className="text-gray-500 text-sm mt-2 animate-css-rise" style={{ animationDelay: '0.3s' }}>
                Aguardando novas corridas...
              </p>
            </div>
          </div>
        ) : (
          <div className="space-y-2 pb-4 animate-css-fade">
            {filteredRaces.map((race, index) => {
              return (
                <button
                  key={race.id}
                  onClick={() => setSelectedRace(race)}
                  className="relative w-full rounded-xl overflow-hidden text-left animate-css-slide-left css-active-press"
                  style={{
                    background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                    border: '2px solid rgba(86, 196, 242, 0.3)',
                    animationDelay: `${index * 0.08}s`,
                  }}
                >
                  <div className="relative p-3">
                    <div className="flex items-start justify-between mb-2">
                      <div className="flex-1 min-w-0">
                        <h3 className="text-white font-bold text-sm line-clamp-1">
                          {race.name}
                        </h3>
                      </div>
                      <div 
                        className="ml-2 px-2 py-0.5 rounded-lg text-[10px] font-semibold whitespace-nowrap"
                        style={{
                          background: 'linear-gradient(135deg, rgba(86, 196, 242, 0.3) 0%, rgba(70, 160, 200, 0.2) 100%)',
                          border: '1px solid rgba(86, 196, 242, 0.4)',
                          color: 'rgba(86, 196, 242, 1)',
                        }}
                      >
                        {race.status === 'waiting' ? 'Aguardando' : race.status === 'starting' ? 'Iniciando' : 'Ativa'}
                      </div>
                    </div>
                        
                    <div className="grid grid-cols-3 gap-2">
                      <div className="text-center">
                        <p className="text-gray-400 text-[9px] uppercase tracking-wider mb-0.5">Jogadores</p>
                        <p className="text-base font-bold text-white">
                          {race.currentPlayers}<span className="text-gray-400 text-xs font-normal">/{race.maxPlayers}</span>
                        </p>
                      </div>
                      <div className="text-center">
                        <p className="text-gray-400 text-[9px] uppercase tracking-wider mb-0.5">Voltas</p>
                        <p className="text-base font-bold text-white">{race.laps}x</p>
                      </div>
                      <div className="text-center">
                        <p className="text-gray-400 text-[9px] uppercase tracking-wider mb-0.5">Categoria</p>
                        <p className="text-base font-bold text-white capitalize">{race.category}</p>
                      </div>
                    </div>
                  </div>
                </button>
              )
            })}
          </div>
        )}
      </div>
    </div>
  )
}


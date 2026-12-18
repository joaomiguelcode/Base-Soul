import { useMemo, useState, useEffect } from 'react'
import { useRaceStore, ActiveRace } from '@/lib/store'
import { fetchNui } from '@/lib/fivem'
import { Button } from './ui/button'
import { ArrowLeftIcon, UsersIcon, CheckpointIcon as FlagIcon, TrophyIcon, DollarIcon, CrownIcon } from './icons/race-icons'
import { formatTime } from '@/lib/utils'

interface TopPlayer {
  name: string
  position: number
  time?: number
  prize?: number
}

interface RaceDetailPanelProps {
  race: ActiveRace
  onBack: () => void
}

export function RaceDetailPanel({ race, onBack }: RaceDetailPanelProps) {
  const { raceCategories } = useRaceStore()
  const [topPlayers, setTopPlayers] = useState<TopPlayer[]>([])
  const [isMarking, setIsMarking] = useState(false)
  const category = raceCategories.find(cat => cat.id === race.category)
  
  const racePlayers = race.players || []
  
  useEffect(() => {
    const loadTopPlayers = async () => {
      try {
        const result = await fetchNui('getRaceTopPlayers', { raceId: race.id })
        if (result?.success && result.players && result.players.length > 0) {
          const formattedPlayers = result.players.map((player: any) => ({
            name: player.name || 'Jogador',
            position: player.position || 0,
            time: player.time || 0,
            prize: player.prize || 0
          }))
          setTopPlayers(formattedPlayers)
        } else {
          if (racePlayers.length > 0) {
            setTopPlayers(
              racePlayers.slice(0, 3).map((player, index) => ({
                name: player,
                position: index + 1,
              }))
            )
          }
        }
      } catch (error) {
        if (racePlayers.length > 0) {
          setTopPlayers(
            racePlayers.slice(0, 3).map((player, index) => ({
              name: player,
              position: index + 1,
            }))
          )
        }
      }
    }
    
    loadTopPlayers()
  }, [race.id])
  
  const handleMarkRace = async () => {
    setIsMarking(true)
    try {
      await fetchNui('markRaceOnMap', { raceId: race.id })
    } catch (error) {
    } finally {
      setTimeout(() => setIsMarking(false), 1000)
    }
  }
  
  
  const rewardAmount = useMemo(() => {      
    return (race as any).rewardAmount || race.betAmount * race.maxPlayers || 0
  }, [race])
  
  const rewardType = useMemo(() => {
    const type = (race as any).rewardType || 'clean'
    return type === 'clean' || type === 'dirty' ? type : 'clean'
  }, [race])
  
  const rewardColors = {
    clean: 'rgba(86, 196, 242,0.9)',
    dirty: 'rgba(239, 68, 68, 0.9)',
  } as const
  
  const formattedReward = useMemo(
    () => rewardAmount.toLocaleString('pt-BR', {
      style: 'currency',
      currency: 'BRL',
      maximumFractionDigits: 0,
    }),
    [rewardAmount]
  )
    
  return (
    <div className="h-full flex flex-col">
      <div className="flex items-center justify-between mb-4">
        <div className="flex items-center gap-3">
          <Button
            size="sm"
            variant="ghost"
            onClick={onBack}
            className="!p-2 !rounded-xl"
          >
            <ArrowLeftIcon className="w-5 h-5 text-white" />
          </Button>
          <h2 className="text-white font-bold text-xl tracking-wide">Detalhes da Corrida</h2>
        </div>
      </div>
      
      <div className="flex-1 overflow-y-auto custom-scrollbar pr-2">
        <div className="space-y-4">
          <div
            className="relative overflow-hidden rounded-2xl animate-css-rise"
            style={{
              background: 'linear-gradient(135deg, rgba(86, 196, 242, 0.15) 0%, rgba(20, 30, 50, 0.8) 50%, rgba(15, 25, 40, 0.9) 100%)',
              border: '2px solid rgba(86, 196, 242, 0.25)',
            }}
          >
            <div className="absolute inset-0 opacity-20">
              <div 
                className="absolute top-0 right-0 w-32 h-32 rounded-full blur-2xl"
                style={{ background: 'radial-gradient(circle, rgba(86, 196, 242, 0.4) 0%, transparent 70%)' }}
              />
            </div>

            <div className="relative z-10 p-4">
              <div className="text-center">
                <h3 className="text-white font-bold text-lg mb-1">{race.name}</h3>
                <p className="text-gray-300 text-xs capitalize mb-3">
                  {category?.name || race.category}
                </p>
                
                <div className="grid grid-cols-3 gap-2 max-w-md mx-auto">
                  <div className="text-center">
                    <UsersIcon className="w-4 h-4 mx-auto mb-0.5" style={{ color: 'rgba(86, 196, 242, 0.8)' }} />
                    <p className="text-base font-bold text-white">
                      {race.currentPlayers}<span className="text-gray-400 text-xs font-normal">/{race.maxPlayers}</span>
                    </p>
                    <p className="text-gray-400 text-[9px] uppercase tracking-wider mt-0.5">Jogadores</p>
                  </div>
                  
                  <div className="text-center">
                    <FlagIcon className="w-4 h-4 mx-auto mb-0.5" style={{ color: 'rgba(86, 196, 242, 0.8)' }} />
                    <p className="text-base font-bold text-white">{race.laps}x</p>
                    <p className="text-gray-400 text-[9px] uppercase tracking-wider mt-0.5">Voltas</p>
                  </div>
                  
                  <div className="text-center">
                    <TrophyIcon className="w-4 h-4 mx-auto mb-0.5" style={{ color: 'rgba(86, 196, 242, 0.8)' }} />
                    <p className="text-base font-bold text-white">{racePlayers.length}</p>
                    <p className="text-gray-400 text-[9px] uppercase tracking-wider mt-0.5">Participantes</p>
                  </div>
                </div>
              </div>
            </div>
          </div>

          {rewardAmount > 0 && (
            <div
              className="rounded-xl p-4 animate-css-rise"
              style={{
                background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                border: `2px solid ${rewardType === 'clean' ? rewardColors.clean : rewardColors.dirty}40`,
                animationDelay: '0.1s',
              }}
            >
              <div className="flex items-center gap-3">
                <DollarIcon className="w-6 h-6" style={{ color: rewardType === 'clean' ? rewardColors.clean : rewardColors.dirty }} />
                <div>
                  <p className="text-gray-400 text-[10px] uppercase tracking-wider mb-0.5">Recompensa</p>
                  <p className="text-xl font-bold text-white truncate" style={{ color: rewardType === 'clean' ? rewardColors.clean : rewardColors.dirty }}>
                    {formattedReward}
                  </p>
                  <p className="text-gray-400 text-[9px] mt-0.5">{rewardType === 'clean' ? 'Limpo' : 'Sujo'}</p>
                </div>
              </div>
            </div>
          )}

          {topPlayers.length > 0 && (
            <div
              className="rounded-xl p-4 animate-css-rise"
              style={{
                background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                border: '2px solid rgba(86, 196, 242, 0.3)',
                animationDelay: '0.3s',
              }}
            >
              <div className="flex items-center gap-2 mb-4">
                <TrophyIcon className="w-5 h-5" style={{ color: 'rgba(86, 196, 242, 0.8)' }} />
                <h4 className="text-white font-bold text-sm">Top 3</h4>
              </div>
              
              <div className="space-y-2">
                {topPlayers.slice(0, 3).map((player, index) => {
                  const position = index + 1
                  return (
                    <div
                      key={position}
                      className="flex items-center gap-3 p-3 rounded-lg animate-css-slide-left"
                      style={{
                        background: position === 1 
                          ? 'linear-gradient(135deg, rgba(86, 196, 242, 0.2) 0%, rgba(70, 160, 200, 0.1) 100%)'
                          : 'rgba(20, 25, 35, 0.4)',
                        border: `1px solid ${position === 1 ? 'rgba(86, 196, 242, 0.4)' : 'rgba(86, 196, 242, 0.2)'}`,
                        animationDelay: `${0.3 + index * 0.1}s`,
                      }}
                    >
                      <div 
                        className="w-8 h-8 rounded-lg flex items-center justify-center font-bold text-sm"
                        style={{
                          background: position === 1 
                            ? 'linear-gradient(135deg, rgba(86, 196, 242, 0.6) 0%, rgba(70, 160, 200, 0.5) 100%)'
                            : 'rgba(86, 196, 242, 0.3)',
                          border: `2px solid rgba(86, 196, 242, 0.5)`,
                          color: 'white',
                        }}
                      >
                        {position === 1 ? <CrownIcon className="w-4 h-4" /> : `${position}º`}
                      </div>
                      <div className="flex-1 min-w-0">
                        <p className="text-white font-semibold text-sm truncate">{player.name}</p>
                        {player.time && (
                          <p className="text-gray-400 text-xs">{formatTime(player.time)}</p>
                        )}
                      </div>
                      {player.prize && (
                        <div className="flex items-center gap-1">
                          <DollarIcon className="w-4 h-4" style={{ color: 'rgba(86, 196, 242, 0.8)' }} />
                          <p className="text-white text-xs font-semibold">
                            {player.prize.toLocaleString('pt-BR', { style: 'currency', currency: 'BRL', maximumFractionDigits: 0 })}
                          </p>
                        </div>
                      )}
                    </div>
                  )
                })}
              </div>
            </div>
          )}

          {racePlayers.length > 0 && (
            <div
              className="rounded-xl p-4 animate-css-rise"
              style={{
                background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                border: '2px solid rgba(86, 196, 242, 0.3)',
                animationDelay: '0.4s',
              }}
            >
              <div className="flex items-center gap-2 mb-3">
                <UsersIcon className="w-5 h-5" style={{ color: 'rgba(86, 196, 242, 0.8)' }} />
                <h4 className="text-white font-bold text-sm">Participantes ({racePlayers.length})</h4>
              </div>
              <div className="space-y-1.5 max-h-48 overflow-y-auto custom-scrollbar">
                {racePlayers.map((player, index) => {
                  const isTop3 = topPlayers.some(p => p.name === player && p.position <= 3)
                  return (
                    <div
                      key={index}
                      className="flex items-center gap-2 p-2 rounded-lg"
                      style={{
                        background: isTop3 
                          ? 'rgba(86, 196, 242, 0.15)' 
                          : 'rgba(20, 25, 35, 0.4)',
                        border: `1px solid ${isTop3 ? 'rgba(86, 196, 242, 0.3)' : 'rgba(86, 196, 242, 0.2)'}`,
                      }}
                    >
                      <div
                        className="w-6 h-6 rounded-lg flex items-center justify-center text-xs font-bold"
                        style={{
                          background: isTop3 
                            ? 'linear-gradient(135deg, rgba(86, 196, 242, 0.4) 0%, rgba(70, 160, 200, 0.3) 100%)'
                            : 'rgba(86, 196, 242, 0.2)',
                          color: 'white',
                        }}
                      >
                        {player.charAt(0).toUpperCase()}
                      </div>
                      <span className="text-white text-sm font-medium flex-1">{player}</span>
                      {isTop3 && <TrophyIcon className="w-4 h-4" style={{ color: 'rgba(86, 196, 242, 0.8)' }} />}
                    </div>
                  )
                })}
              </div>
            </div>
          )}
        </div>
      </div>
        
      <div className="mt-4 pt-4 border-t" style={{ borderColor: 'rgba(86, 196, 242, 0.2)' }}>
        <div className="flex gap-3">
          <Button
            variant="outline"
            size="sm"
            className="flex-1"
            onClick={onBack}
          >
            Voltar
          </Button>
          <Button
            variant="outline"
            size="sm"
            className="flex-1"
            onClick={handleMarkRace}
            disabled={isMarking || race.status !== 'waiting'}
            style={{
              backgroundColor: race.status !== 'waiting' 
                ? 'rgba(100, 100, 100, 0.3)' 
                : race.currentPlayers >= race.maxPlayers 
                ? 'rgba(200, 50, 50, 0.3)' 
                : 'rgba(86, 196, 242, 0.2)',
              border: '1px solid rgba(86, 196, 242, 0.3)',
              opacity: isMarking ? 0.6 : 1,
            }}
          >
            {isMarking 
              ? 'Marcando...' 
              : race.status !== 'waiting' 
              ? 'Iniciada' 
              : race.currentPlayers >= race.maxPlayers 
              ? 'Cheia' 
              : 'Marcar no mapa'}
          </Button>
        </div>
      </div>
    </div>
  )
}

import { useState, useEffect, useMemo } from 'react'
import { useRaceStore } from '@/lib/store'
import { fetchNui } from '@/lib/fivem'
import { Button } from './ui/button'
import { Input } from './ui/input'
import { ArrowLeftIcon, XIcon } from './icons/race-icons'
import {
  ExplosiveIcon,
  GhostIcon,
  TrainingIcon,
  DriftIcon,
  BetIcon,
  CheckpointIcon,
  TimeAttackIcon,
  EliminationIcon,
} from './icons/race-icons'

interface UserRace {
  id: string
  name: string
  category: string
  maxPlayers: number
  laps: number
  rewardAmount: number
  rewardType: 'clean' | 'dirty'
  status: string
  timeLimit?: number
}

export function ManageRacesPanel() {
  const { setCurrentView, raceCategories } = useRaceStore()
  const [userRaces, setUserRaces] = useState<UserRace[]>([])
  const [selectedCategory, setSelectedCategory] = useState('')
  const [selectedRace, setSelectedRace] = useState<UserRace | null>(null)
  const [isEditing, setIsEditing] = useState(false)
    
  const [raceName, setRaceName] = useState('')
  const [selectedFormCategory, setSelectedFormCategory] = useState('')
  const [maxPlayers, setMaxPlayers] = useState(8)
  const [laps, setLaps] = useState(1)
  const [rewardAmount, setRewardAmount] = useState(5000)
  const [rewardType, setRewardType] = useState<'clean' | 'dirty'>('clean')
  const [timeLimit, setTimeLimit] = useState(300)
  
  const rewardColors = {
    clean: 'rgba(86, 196, 242,0.9)',
    dirty: 'rgba(239, 68, 68, 0.9)',
  } as const
  
  const formattedReward = useMemo(
    () =>
      rewardAmount.toLocaleString('pt-BR', {
        style: 'currency',
        currency: 'BRL',
        maximumFractionDigits: 0,
      }),
    [rewardAmount],
  )
  const rewardAccent = rewardColors[rewardType]
  
  useEffect(() => {
    loadUserRaces(true)
  }, [])
  
  const loadUserRaces = async (forceRefresh = false) => {
    try {
      const result = await fetchNui('getUserRaces', { forceRefresh })
      if (result?.success) {
        const races = result.races || []
        setUserRaces(races)
      }
    } catch (error) {

    }
  }
  
  const handleEditRace = async () => {
    if (!selectedRace) return
    
    if (!raceName || !selectedFormCategory) {
      return
    }
    
    try {
      const updateData: any = {
        raceId: selectedRace.id,
        name: raceName,
        category: selectedFormCategory,
        maxPlayers,
        laps,
        rewardAmount,
        rewardType,
      }
      
      if (selectedFormCategory === 'time_attack' || selectedFormCategory === 'explosive') {
        updateData.timeLimit = timeLimit && timeLimit >= 60 ? timeLimit : undefined
      }
      
      const result = await fetchNui('updateRace', updateData)
      
      if (result?.success) {
        setIsEditing(false)
        setSelectedRace(null)
        await loadUserRaces()
        resetForm()
      }
    } catch (error) {
    }
  }
  
  const handleDeleteRace = async (raceId: string) => {
    try {
      const result = await fetchNui('deleteRace', { raceId })
      if (result?.success) {
        await loadUserRaces()
        if (selectedRace?.id === raceId) {
          setSelectedRace(null)
          setIsEditing(false)
          resetForm()
        }
      }
    } catch (error) {
    }
  }
  
  const handleSelectRaceToEdit = (race: UserRace) => {
    setSelectedRace(race)
    setRaceName(race.name)
    setSelectedFormCategory(race.category)
    setMaxPlayers(race.maxPlayers)
    setLaps(race.laps)
    setRewardAmount(race.rewardAmount)
    setRewardType(race.rewardType)
    setTimeLimit(race.timeLimit && race.timeLimit > 0 ? race.timeLimit : 300)
    setIsEditing(true)
  }
  
  const resetForm = () => {
    setRaceName('')
    setSelectedFormCategory('')
    setMaxPlayers(8)
    setLaps(1)
    setRewardAmount(5000)
    setRewardType('clean')
    setTimeLimit(300)
  }
  
  const filteredRaces = useMemo(() => {
    if (!selectedCategory) return []
    const filtered = userRaces.filter(race => race.category === selectedCategory)
    return filtered
  }, [userRaces, selectedCategory])
  
  return (
    <div className="h-full flex flex-col">
      <div className="flex items-center justify-between mb-4">
        <div className="flex items-center gap-3">
          <Button
            size="sm"
            variant="ghost"
            onClick={() => {
              if (isEditing) {
                setIsEditing(false)
                setSelectedRace(null)
                resetForm()
              } else {
                setCurrentView('home')
              }
            }}
            className="!p-2 !rounded-xl"
          >
            <ArrowLeftIcon className="w-5 h-5 text-white" />
          </Button>
          <h2 className="text-white font-bold text-xl tracking-wide">
            {isEditing ? 'Editar Corrida' : 'Gerenciar Corridas'}
          </h2>
        </div>
      </div>
      
      <div className="flex-1 overflow-y-auto custom-scrollbar pr-2">
        {!isEditing ? (
          <div className="space-y-4">
            <div>
              <label className="text-gray-400 text-xs uppercase tracking-wider block mb-3">Selecione a Categoria</label>
              <div className="grid grid-cols-4 gap-2">
                {raceCategories.map((cat, index) => {
                  const Icon = cat.icon === 'Flame' ? ExplosiveIcon :
                              cat.icon === 'Ghost' ? GhostIcon :
                              cat.icon === 'Target' ? TrainingIcon :
                              cat.icon === 'Wind' ? DriftIcon :
                              cat.icon === 'Dollar' ? BetIcon :
                              cat.icon === 'Flag' ? CheckpointIcon :
                              cat.icon === 'Timer' ? TimeAttackIcon :
                              cat.icon === 'Zap' ? EliminationIcon : CheckpointIcon
                  
                  return (
                    <button
                      key={cat.id}
                      onClick={() => setSelectedCategory(cat.id)}
                      className="p-3 rounded-xl flex flex-col items-center justify-center gap-2 animate-css-scale css-active-press"
                      style={{
                        background: selectedCategory === cat.id 
                          ? 'linear-gradient(135deg, rgba(86, 196, 242, 0.3) 0%, rgba(70, 160, 200, 0.2) 100%)'
                          : 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                        border: `2px solid ${selectedCategory === cat.id ? 'rgba(86, 196, 242, 0.5)' : 'rgba(86, 196, 242, 0.3)'}`,
                        animationDelay: `${index * 0.05}s`,
                      }}
                    >
                      <Icon className="w-6 h-6" style={{ color: selectedCategory === cat.id ? 'rgba(86, 196, 242, 1)' : 'rgba(255, 255, 255, 0.7)' }} />
                      <span className="text-white text-xs font-semibold text-center">{cat.name}</span>
                    </button>
                  )
                })}
              </div>
            </div>
            
            {selectedCategory ? (
              filteredRaces.length === 0 ? (
                <div className="h-64 flex items-center justify-center">
                  <div className="text-center">
                    <p className="text-gray-400 text-sm">
                      {userRaces.length === 0 
                        ? 'Você ainda não criou nenhuma corrida' 
                        : `Nenhuma corrida na categoria selecionada`}
                    </p>
                    {userRaces.length > 0 && (
                      <p className="text-gray-500 text-xs mt-1">
                        {userRaces.length} corrida{userRaces.length !== 1 ? 's' : ''} no total
                      </p>
                    )}
                  </div>
                </div>
              ) : (
                <div className="space-y-2">
                  {filteredRaces.map((race, index) => (
                    <div
                      key={race.id}
                      className="rounded-xl p-4 flex items-center justify-between animate-css-slide-left css-active-press"
                      style={{
                        background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                        border: '2px solid rgba(86, 196, 242, 0.3)',
                        animationDelay: `${index * 0.05}s`,
                      }}
                    >
                      <div className="flex-1 min-w-0">
                        <p className="text-white font-bold text-sm mb-1 truncate">{race.name}</p>
                        <div className="flex items-center gap-3 text-xs text-gray-400">
                          <span>{race.maxPlayers} jogadores</span>
                          <span>•</span>
                          <span>{race.laps} voltas</span>
                        </div>
                      </div>
                      <div className="flex gap-2 ml-3">
                        <button
                          onClick={() => handleSelectRaceToEdit(race)}
                          className="px-3 py-1.5 rounded-lg text-xs font-semibold css-hover-grow"
                          style={{
                            background: 'linear-gradient(135deg, rgba(86, 196, 242, 0.3) 0%, rgba(70, 160, 200, 0.2) 100%)',
                            border: '1px solid rgba(86, 196, 242, 0.5)',
                            color: '#fff',
                          }}
                        >
                          Editar
                        </button>
                        <button
                          onClick={() => handleDeleteRace(race.id)}
                          className="px-3 py-1.5 rounded-lg text-xs font-semibold flex items-center gap-1 css-hover-grow"
                          style={{
                            background: 'linear-gradient(135deg, rgba(239, 68, 68, 0.3) 0%, rgba(200, 50, 50, 0.2) 100%)',
                            border: '1px solid rgba(239, 68, 68, 0.5)',
                            color: '#fff',
                          }}
                        >
                          <XIcon className="w-4 h-4" />
                        </button>
                      </div>
                    </div>
                  ))}
                </div>
              )
            ) : (
              <div className="h-64 flex items-center justify-center">
                <div className="text-center">
                  <p className="text-gray-400 text-sm">
                    {userRaces.length === 0 
                      ? 'Você ainda não criou nenhuma corrida' 
                      : `Selecione uma categoria para ver suas corridas`}
                  </p>
                  {userRaces.length > 0 && (
                    <p className="text-gray-500 text-xs mt-1">
                      {userRaces.length} corrida{userRaces.length !== 1 ? 's' : ''} no total
                    </p>
                  )}
                </div>
              </div>
            )}
          </div>
        ) : (
          <div className="space-y-4">   
            <div>
              <label className="text-gray-400 text-xs uppercase tracking-wider block mb-3">Categoria</label>
              <div className="grid grid-cols-4 gap-2">
                {raceCategories.map((cat, index) => {
                  const Icon = cat.icon === 'Flame' ? ExplosiveIcon :
                              cat.icon === 'Ghost' ? GhostIcon :
                              cat.icon === 'Target' ? TrainingIcon :
                              cat.icon === 'Wind' ? DriftIcon :
                              cat.icon === 'Dollar' ? BetIcon :
                              cat.icon === 'Flag' ? CheckpointIcon :
                              cat.icon === 'Timer' ? TimeAttackIcon :
                              cat.icon === 'Zap' ? EliminationIcon : CheckpointIcon
                  
                  return (
                    <button
                      key={cat.id}
                      onClick={() => setSelectedFormCategory(cat.id)}
                      className="p-3 rounded-xl flex flex-col items-center justify-center gap-2 animate-css-scale css-active-press"
                      style={{
                        background: selectedFormCategory === cat.id 
                          ? 'linear-gradient(135deg, rgba(86, 196, 242, 0.3) 0%, rgba(70, 160, 200, 0.2) 100%)'
                          : 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                        border: `2px solid ${selectedFormCategory === cat.id ? 'rgba(86, 196, 242, 0.5)' : 'rgba(86, 196, 242, 0.3)'}`,
                        animationDelay: `${index * 0.05}s`,
                      }}
                    >
                      <Icon className="w-6 h-6" style={{ color: selectedFormCategory === cat.id ? 'rgba(86, 196, 242, 1)' : 'rgba(255, 255, 255, 0.7)' }} />
                      <span className="text-white text-xs font-semibold text-center">{cat.name}</span>
                    </button>
                  )
                })}
              </div>
            </div>
            
            <div>
              <label className="text-gray-400 text-xs uppercase tracking-wider block mb-2">Nome da Corrida</label>
              <Input
                placeholder="Nome da corrida"
                value={raceName}
                onChange={(e) => setRaceName(e.target.value)}
              />
            </div>
            
            <div className="grid grid-cols-2 gap-3">
              <div
                className="rounded-xl p-4"
                style={{
                  background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                  border: '2px solid rgba(86, 196, 242, 0.3)',
                }}
              >
                <div className="text-center mb-3">
                  <p className="text-gray-400 text-[10px] uppercase tracking-wider mb-1">Jogadores</p>
                  <p className="text-2xl font-bold text-white">{maxPlayers}</p>
                </div>
                <input
                  type="range"
                  min={2}
                  max={16}
                  value={maxPlayers}
                  onChange={(e) => setMaxPlayers(Number(e.target.value))}
                  className="w-full h-1.5 rounded-full appearance-none cursor-pointer"
                  style={{
                    background: `linear-gradient(90deg, rgba(86, 196, 242, 0.6) 0%, rgba(86, 196, 242, 0.6) ${((maxPlayers - 2) / 14) * 100}%, rgba(86, 196, 242, 0.1) ${((maxPlayers - 2) / 14) * 100}%, rgba(86, 196, 242, 0.1) 100%)`,
                  }}
                />
              </div>
              
              <div
                className="rounded-xl p-4"
                style={{
                  background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                  border: '2px solid rgba(86, 196, 242, 0.3)',
                }}
              >
                <div className="text-center mb-3">
                  <p className="text-gray-400 text-[10px] uppercase tracking-wider mb-1">Voltas</p>
                  <p className="text-2xl font-bold text-white">{laps}</p>
                </div>
                <input
                  type="range"
                  min={1}
                  max={10}
                  value={laps}
                  onChange={(e) => setLaps(Number(e.target.value))}
                  className="w-full h-1.5 rounded-full appearance-none cursor-pointer"
                  style={{
                    background: `linear-gradient(90deg, rgba(86, 196, 242, 0.6) 0%, rgba(86, 196, 242, 0.6) ${((laps - 1) / 9) * 100}%, rgba(86, 196, 242, 0.1) ${((laps - 1) / 9) * 100}%, rgba(86, 196, 242, 0.1) 100%)`,
                  }}
                />
              </div>
            </div>
            {(selectedFormCategory === 'time_attack' || selectedFormCategory === 'explosive') && (
              <div
                className="rounded-xl p-4"
                style={{
                  background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                  border: '2px solid rgba(86, 196, 242, 0.3)',
                }}
              >
                <div className="text-center mb-3">
                  <p className="text-gray-400 text-[10px] uppercase tracking-wider mb-1">Tempo Limite</p>
                  <p 
                    className="text-2xl font-bold"
                    style={{ color: 'rgba(86, 196, 242, 1)' }}
                  >
                    {Math.floor(timeLimit / 60)}:{(timeLimit % 60).toString().padStart(2, '0')}
                  </p>
                </div>
                <input
                  type="range"
                  min={60}
                  max={1800}
                  step={30}
                  value={timeLimit}
                  onChange={(e) => setTimeLimit(Number(e.target.value))}
                  className="w-full h-1.5 rounded-full appearance-none cursor-pointer"
                  style={{
                    background: `linear-gradient(90deg, rgba(86, 196, 242, 0.6) 0%, rgba(86, 196, 242, 0.6) ${((timeLimit - 60) / 1740) * 100}%, rgba(86, 196, 242, 0.1) ${((timeLimit - 60) / 1740) * 100}%, rgba(86, 196, 242, 0.1) 100%)`,
                  }}
                />
              </div>
            )}
            
            {selectedFormCategory !== 'training' && (
              <div
                className="rounded-xl p-4"
                style={{
                  background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                  border: `2px solid ${rewardType === 'clean' ? rewardColors.clean : rewardColors.dirty}40`,
                }}
              >
                <div className="flex items-center justify-between mb-3">
                  <p className="text-gray-400 text-xs uppercase tracking-wider">Recompensa</p>
                  <div className="flex gap-2">
                    <button
                      type="button"
                      onClick={() => setRewardType('clean')}
                      className="px-3 py-1 rounded-lg text-xs font-semibold"
                      style={{
                        background: rewardType === 'clean' 
                          ? 'linear-gradient(135deg, rgba(86, 196, 242, 0.4) 0%, rgba(70, 160, 200, 0.3) 100%)'
                          : 'rgba(20, 25, 35, 0.4)',
                        border: `1px solid ${rewardType === 'clean' ? 'rgba(86, 196, 242, 0.5)' : 'rgba(86, 196, 242, 0.2)'}`,
                        color: '#fff',
                      }}
                    >
                      Limpo
                    </button>
                    <button
                      type="button"
                      onClick={() => setRewardType('dirty')}
                      className="px-3 py-1 rounded-lg text-xs font-semibold"
                      style={{
                        background: rewardType === 'dirty' 
                          ? 'linear-gradient(135deg, rgba(239, 68, 68, 0.4) 0%, rgba(200, 50, 50, 0.3) 100%)'
                          : 'rgba(20, 25, 35, 0.4)',
                        border: `1px solid ${rewardType === 'dirty' ? 'rgba(239, 68, 68, 0.5)' : 'rgba(239, 68, 68, 0.2)'}`,
                        color: '#fff',
                      }}
                    >
                      Sujo
                    </button>
                  </div>
                </div>
                
                <div className="space-y-3">
                  <Input
                    type="number"
                    min={100}
                    step={100}
                    value={rewardAmount}
                    onChange={(e) => setRewardAmount(Math.max(100, Number(e.target.value)))}
                    placeholder="Valor da recompensa"
                  />
                  <div 
                    className="p-3 rounded-lg flex items-center justify-center"
                    style={{
                      background: `linear-gradient(135deg, ${rewardAccent}20 0%, ${rewardAccent}10 100%)`,
                      border: `1px solid ${rewardAccent}40`,
                    }}
                  >
                    <span 
                      className="text-lg font-bold"
                      style={{ color: rewardAccent }}
                    >
                      {formattedReward}
                    </span>
                  </div>
                </div>
              </div>
            )}
          </div>
        )}
      </div>
      
      <div className="mt-4 pt-4 border-t" style={{ borderColor: 'rgba(86, 196, 242, 0.2)' }}>
        <div className="flex gap-3">
          <Button
            variant="outline"
            className="flex-1"
            onClick={() => {
              if (isEditing) {
                setIsEditing(false)
                setSelectedRace(null)
                resetForm()
              } else {
                setCurrentView('home')
              }
            }}
          >
            {isEditing ? 'Cancelar' : 'Voltar'}
          </Button>
          {isEditing && selectedRace && (
            <Button
              className="flex-1"
              onClick={handleEditRace}
              disabled={!raceName || !selectedFormCategory}
            >
              Salvar Alterações
            </Button>
          )}
        </div>
      </div>
    </div>
  )
}


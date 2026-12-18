import { useMemo, useState } from 'react'
import { useRaceStore } from '@/lib/store'
import { fetchNui } from '@/lib/fivem'
import { Button } from './ui/button'
import { Input } from './ui/input'
import { 
  ArrowLeftIcon, 
  ExplosiveIcon, 
  GhostIcon, 
  TrainingIcon, 
  DriftIcon, 
  BetIcon, 
  CheckpointIcon, 
  TimeAttackIcon, 
  EliminationIcon
} from './icons/race-icons'

export function CreateRacePanel() {
  const { setCurrentView, raceCategories } = useRaceStore()
  const rewardColors = {
    clean: 'rgba(86, 196, 242,0.9)',
    dirty: 'rgba(239, 68, 68, 0.9)',
  } as const
  const [selectedCategory, setSelectedCategory] = useState('')
  const [raceName, setRaceName] = useState('')
  const [maxPlayers, setMaxPlayers] = useState(8)
  const [laps, setLaps] = useState(1)
  const [rewardAmount, setRewardAmount] = useState(5000)
  const [rewardType, setRewardType] = useState<'clean' | 'dirty'>('clean')
  const [timeLimit, setTimeLimit] = useState(300)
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
  
  const handleCreateRace = async () => {
    if (!raceName || !selectedCategory) {
      return
    }

    await fetchNui('startRaceCreation', {
      name: raceName,
      category: selectedCategory,
      maxPlayers,
      laps,
      rewardAmount,
      rewardType,
      timeLimit: (selectedCategory === 'time_attack' || selectedCategory === 'explosive') ? timeLimit : undefined,
    })
    
    await fetchNui('closeNUI')
  }
  
  return (
    <div className="h-full flex flex-col">
      <div className="flex items-center justify-between mb-4">
        <div className="flex items-center gap-3">
          <Button
            size="sm"
            variant="ghost"
            onClick={() => setCurrentView('home')}
            className="!p-2 !rounded-xl"
          >
            <ArrowLeftIcon className="w-5 h-5 text-white" />
          </Button>
          <h2 className="text-white font-bold text-xl tracking-wide">Nova Corrida</h2>
        </div>
      </div>
      
      <div className="flex-1 overflow-y-auto custom-scrollbar pr-2">
        <div className="space-y-4">
          <div className="animate-css-rise">
            <label className="text-gray-400 text-xs uppercase tracking-wider block mb-2">Nome da Corrida</label>
            <Input
              placeholder="Digite o nome da corrida..."
              value={raceName}
              onChange={(e) => setRaceName(e.target.value)}
            />
          </div>

          <div className="animate-css-rise" style={{ animationDelay: '0.1s' }}>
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
                
                const isSelected = selectedCategory === cat.id
                
                return (
                  <button
                    key={cat.id}
                    onClick={() => setSelectedCategory(cat.id)}
                    className="p-3 rounded-xl flex flex-col items-center justify-center gap-2 animate-css-scale css-active-press"
                    style={{
                      background: isSelected 
                        ? 'linear-gradient(135deg, rgba(86, 196, 242, 0.3) 0%, rgba(70, 160, 200, 0.2) 100%)'
                        : 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                      border: `2px solid ${isSelected ? 'rgba(86, 196, 242, 0.5)' : 'rgba(86, 196, 242, 0.3)'}`,
                      animationDelay: `${index * 0.05}s`,
                    }}
                  >
                    <Icon className="w-6 h-6" style={{ color: isSelected ? 'rgba(86, 196, 242, 1)' : 'rgba(255, 255, 255, 0.7)' }} />
                    <span className="text-white text-xs font-semibold text-center">
                      {cat.name}
                    </span>
                  </button>
                )
              })}
            </div>
          </div>


          <div className="grid grid-cols-2 gap-3 animate-css-rise" style={{ animationDelay: '0.2s' }}>
            <div
              className="rounded-xl p-4"
              style={{
                background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                border: '2px solid rgba(86, 196, 242, 0.3)',
              }}
            >
              <div className="text-center mb-3">
                <p className="text-gray-400 text-[10px] uppercase tracking-wider mb-1">Jogadores</p>
                <p 
                  className="text-2xl font-bold"
                  style={{ color: 'rgba(86, 196, 242, 1)' }}
                >
                  {maxPlayers}
                </p>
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
                <p 
                  className="text-2xl font-bold"
                  style={{ color: 'rgba(86, 196, 242, 1)' }}
                >
                  {laps}
                </p>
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

          {(selectedCategory === 'time_attack' || selectedCategory === 'explosive') && (
            <div
              className="rounded-xl p-4 animate-css-rise"
              style={{
                background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                border: '2px solid rgba(86, 196, 242, 0.3)',
                animationDelay: '0.25s',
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

          <div
            className="rounded-xl p-4 animate-css-rise"
            style={{
              background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
              border: `2px solid ${rewardType === 'clean' ? rewardColors.clean : rewardColors.dirty}40`,
              animationDelay: '0.3s',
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
                className="p-3 rounded-lg flex items-center justify-center gap-2"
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
        </div>
      </div>
      <div className="mt-4 pt-4 border-t" style={{ borderColor: 'rgba(86, 196, 242, 0.2)' }}>
        <Button
          className="w-full"
          onClick={handleCreateRace}
          disabled={!raceName || !selectedCategory}
        >
          Criar e Marcar Rota
        </Button>
      </div>
    </div>
  )
}

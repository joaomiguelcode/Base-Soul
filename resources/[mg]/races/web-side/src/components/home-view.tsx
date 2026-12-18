import { useRaceStore } from '@/lib/store'
import { CategoryCard } from './category-card'
import { StatCard } from './ui/stat-card'
import { TrophyIcon, TargetIcon, TrendingUpIcon } from './icons/race-icons'

export function HomeView() {
  const { raceCategories, playerProfile, setCurrentView, setSelectedCategory } = useRaceStore()
  const orderedCategories = [...raceCategories]
    .filter((c) => c.id !== 'shop')
    .sort((a, b) => {
      if (a.requiredLevel === b.requiredLevel) {
        return a.name.localeCompare(b.name)
      }
      return a.requiredLevel - b.requiredLevel
    })

  const handleCategoryClick = (categoryId: string) => {
    setSelectedCategory(categoryId)
    setCurrentView('active-races')
  }
  
  return (
    <div className="h-full flex flex-col gap-4">  
      <div className="grid grid-cols-3 gap-3">
        <StatCard
          icon={TargetIcon}
          label="Corridas"
          value={playerProfile?.totalRaces || 0}
        />
        <StatCard
          icon={TrophyIcon}
          label="Vitórias"
          value={playerProfile?.wins || 0}
        />
        <StatCard
          icon={TrendingUpIcon}
          label="Pódios"
          value={playerProfile?.podiums || 0}
        />
      </div>
      
      <div className="relative h-px">
        <div 
          className="absolute inset-0"
          style={{
            background: 'linear-gradient(90deg, transparent 0%, rgba(20, 129, 165, 0.35) 50%, transparent 100%)',
          }}
        />
      </div>

      <div className="flex-1 overflow-hidden animate-css-fade">
        <div className="h-full flex flex-col">
          <div className="flex items-center justify-between mb-4">
            <div className="animate-css-slide-left" style={{ animationDelay: '0.1s' }}>
              <h2 className="font-bold text-base tracking-wide" style={{ color: '#7dd3fc' }}>Categorias de Corrida</h2>
              <p className="text-[10px] mt-0.5" style={{ color: '#94a3b8' }}>Escolha seu estilo de competição</p>
            </div>
            
            <div
              className="px-3 py-1.5 rounded-lg text-[10px] font-medium animate-css-scale"
              style={{
                backgroundColor: 'rgba(20, 129, 165, 0.15)',
                border: '1px solid rgba(20, 129, 165, 0.3)',
                color: '#7dd3fc',
                animationDelay: '0.2s',
              }}
            >
              {orderedCategories.length} Disponíveis
            </div>
          </div>
              
          <div className="grid grid-cols-4 gap-3 overflow-y-auto custom-scrollbar pr-1" style={{ height: 'calc(100% - 60px)' }}>
            {orderedCategories.map((category, index) => (
              <div key={category.id}>
                <CategoryCard
                  category={category}
                  index={index}
                  onClick={() => handleCategoryClick(category.id)}
                />
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  )
}


import { memo, useMemo } from 'react'
import { RaceCategory } from '@/lib/store'
import {
  ExplosiveIcon,
  GhostIcon,
  TrainingIcon,
  CheckpointIcon,
  TimeAttackIcon,
  StoreIcon,
} from './icons/race-icons'

const iconMap: Record<string, any> = {
  Flame: ExplosiveIcon,
  Ghost: GhostIcon,
  Target: TrainingIcon,
  Flag: CheckpointIcon,
  Timer: TimeAttackIcon,
  Store: StoreIcon,
}

interface CategoryCardProps {
  category: RaceCategory
  onClick: () => void
  index?: number
}

function CategoryCardComponent({ category, onClick, index = 0 }: CategoryCardProps) {
  const Icon = iconMap[category.icon] || CheckpointIcon
  const delay = Math.min(index * 0.08, 0.4)
  const borderStyle = useMemo(
    () => ({
      border: `2px solid ${category.color}60`,
    }),
    [category.color],
  )
  const iconBackground = useMemo(
    () => ({
      backgroundColor: `${category.color}40`,
      border: `1px solid ${category.color}60`,
    }),
    [category.color],
  )
  
  return (
    <button
      onClick={onClick}
      className="relative overflow-hidden text-left w-full h-full min-h-[230px] flex flex-col group rounded-2xl animate-css-rise css-hover-lift"
      style={{ ...borderStyle, animationDelay: `${delay}s` }}
    >
      <div className="absolute inset-0">
        <div 
          className="absolute inset-0" 
          style={{
            background: `linear-gradient(145deg, ${category.color.replace('0.9', '0.25')} 0%, rgba(10, 20, 35, 0.95) 100%)`,
          }} 
        />
        
        {category.backgroundImage && (
          <div 
            className="absolute inset-0 opacity-[0.35] group-hover:opacity-[0.15] transition-opacity duration-500"
            style={{
              backgroundImage: `url('${category.backgroundImage}')`,
              backgroundSize: '120%',
              backgroundPosition: 'center',
              backgroundRepeat: 'no-repeat',
              filter: 'brightness(1.5)',
            }}
          />
        )}
        
        <div 
          className="absolute inset-0 opacity-5"
          style={{
            backgroundImage: `repeating-linear-gradient(45deg, transparent, transparent 10px, ${category.color} 10px, ${category.color} 12px)`,
          }}
        />

        <div 
          className="absolute -bottom-10 -right-10 w-32 h-32 rounded-full opacity-0 group-hover:opacity-30 transition-opacity duration-500 blur-2xl"
          style={{ backgroundColor: category.color }}
        />
      </div>
      
      <div className="relative p-4 h-full flex flex-col">
        <div className="flex items-start justify-between mb-3">
          <div 
            className="w-12 h-12 rounded-2xl flex items-center justify-center backdrop-blur-sm relative overflow-hidden" 
            style={{
              ...iconBackground,
              boxShadow: `0 4px 15px ${category.color}40`,
            }}
          >
            <Icon className="w-6 h-6 text-white relative z-10" />
            <div 
              className="absolute inset-0 opacity-0 group-hover:opacity-100 transition-opacity duration-300"
              style={{
                background: `radial-gradient(circle at center, ${category.color}50 0%, transparent 70%)`,
              }}
            />
          </div>
          
          <div 
            className="w-8 h-8 rounded-lg opacity-30"
            style={{
              background: `linear-gradient(135deg, ${category.color}60 0%, transparent 100%)`,
            }}
          />
        </div>
        
        <div className="mt-auto">
          <h3 className="text-white font-bold text-sm mb-2 drop-shadow-lg uppercase tracking-wider leading-tight">
            {category.name}
          </h3>
          <p className="text-gray-300 text-[10px] line-clamp-3 drop-shadow leading-relaxed opacity-90">
            {category.description}
          </p>
        </div>
      </div>

      <div 
        className="absolute bottom-0 left-0 right-0 h-0.5"
        style={{
          background: `linear-gradient(90deg, transparent 0%, ${category.color} 50%, transparent 100%)`,
        }}
      />
    </button>
  )
}

export const CategoryCard = memo(CategoryCardComponent)


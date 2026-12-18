import { ComponentType, SVGProps } from 'react'

interface StatCardProps {
  icon: ComponentType<SVGProps<SVGSVGElement>>
  label: string
  value: string | number
  color?: string
  backgroundImage?: string
}

export function StatCard({ icon: Icon, label, value, color = 'rgba(20, 129, 165, 0.9)', backgroundImage }: StatCardProps) {
  return (
    <div
      className="rounded-2xl p-4 flex flex-col gap-3 relative overflow-hidden group hover:scale-[1.02] transition-all duration-300"
      style={{
        background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
        border: `2px solid ${color}30`,
        boxShadow: `0 4px 15px ${color}15`,
      }}
    >
      {backgroundImage && (
        <div 
          className="absolute inset-0 opacity-[0.06] group-hover:opacity-[0.12] transition-opacity duration-300"
          style={{
            backgroundImage: `url('${backgroundImage}')`,
            backgroundSize: '80%',
            backgroundPosition: 'center',
            backgroundRepeat: 'no-repeat',
            filter: 'brightness(1.8)',
          }}
        />
      )}
      
      <div 
        className="absolute -right-8 -top-8 w-24 h-24 rounded-full opacity-10 group-hover:opacity-20 transition-opacity duration-300"
        style={{
          background: `radial-gradient(circle, ${color} 0%, transparent 70%)`,
        }}
      />
      
      <div className="relative z-10 flex items-center justify-between">
        <div
          className="w-11 h-11 rounded-xl flex items-center justify-center relative"
          style={{
            background: `linear-gradient(135deg, ${color}25 0%, ${color}10 100%)`,
            border: `1px solid ${color}40`,
            boxShadow: `0 0 20px ${color}20`,
          }}
        >
          <Icon className="w-5 h-5 text-white relative z-10" />
          <div 
            className="absolute inset-0 rounded-xl opacity-0 group-hover:opacity-100 transition-opacity duration-300"
            style={{
              background: `radial-gradient(circle at center, ${color}30 0%, transparent 70%)`,
            }}
          />
        </div>
        <div className="text-right">
          <p className="text-2xl font-bold tracking-tight" style={{ color: '#e2e8f0' }}>{value}</p>
          <p className="text-[10px] uppercase tracking-wider mt-0.5" style={{ color: '#94a3b8' }}>{label}</p>
        </div>
      </div>
    </div>
  )
}


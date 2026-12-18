import { LucideIcon } from 'lucide-react'

interface TabButtonProps {
  icon: LucideIcon
  label: string
  isActive: boolean
  onClick: () => void
  badge?: number
}

export function TabButton({ icon: Icon, label, isActive, onClick, badge }: TabButtonProps) {
  return (
    <button
      onClick={onClick}
      className="relative px-4 py-2.5 rounded-xl text-xs font-medium transition-all duration-200 flex items-center gap-2 hover:scale-[1.02]"
      style={{
        background: isActive 
          ? 'linear-gradient(135deg, rgba(86, 196, 242, 0.25) 0%, rgba(70, 160, 200, 0.2) 100%)'
          : 'rgba(0, 0, 0, 0.2)',
        color: isActive ? 'rgba(86, 196, 242, 1)' : 'rgba(255,255,255, 0.6)',
        border: `2px solid ${isActive ? 'rgba(86, 196, 242, 0.4)' : 'rgba(86, 196, 242, 0.15)'}`,
        boxShadow: isActive ? '0 4px 15px rgba(86, 196, 242, 0.2)' : 'none',
      }}
    >
      <Icon className="w-4 h-4" />
      <span className="tracking-wide">{label}</span>
      {badge !== undefined && badge > 0 && (
        <span
          className="absolute -top-2 -right-2 min-w-[18px] h-[18px] px-1 rounded-full text-[9px] flex items-center justify-center font-bold"
          style={{
            background: 'linear-gradient(135deg, rgba(239, 68, 68, 0.95) 0%, rgba(220, 38, 38, 0.95) 100%)',
            color: 'white',
            border: '2px solid rgba(15, 15, 25, 1)',
            boxShadow: '0 2px 8px rgba(239, 68, 68, 0.4)',
          }}
        >
          {badge > 99 ? '99+' : badge}
        </span>
      )}
    </button>
  )
}


interface ProgressBarProps {
  value: number
  max: number
  showLabel?: boolean
  color?: string
  height?: string
}

export function ProgressBar({ 
  value, 
  max, 
  showLabel = false, 
  color = 'rgba(86, 196, 242, 0.9)',
  height = 'h-2'
}: ProgressBarProps) {
  const percentage = Math.min((value / max) * 100, 100)
  
  return (
    <div className="w-full">
      {showLabel && (
        <div className="flex justify-between text-xs text-gray-400 mb-2 font-medium">
          <span>{value}</span>
          <span>{max}</span>
        </div>
      )}
      <div
        className={`w-full rounded-xl overflow-hidden relative ${height}`}
        style={{ 
          background: 'linear-gradient(90deg, rgba(20, 35, 55, 0.6) 0%, rgba(15, 25, 40, 0.7) 100%)',
          border: '1px solid rgba(86, 196, 242, 0.2)'
        }}
      >
        <div
          className="h-full transition-all duration-500 ease-out rounded-xl relative overflow-hidden"
          style={{
            width: `${percentage}%`,
            background: `linear-gradient(90deg, ${color} 0%, ${color.replace('0.9', '0.7')} 100%)`,
            boxShadow: `0 0 15px ${color.replace('0.9', '0.4')}`,
          }}
        >
          <div 
            className="absolute inset-0 bg-gradient-to-r from-transparent via-white/20 to-transparent animate-shimmer"
            style={{
              animation: 'shimmer 2s infinite',
            }}
          />
        </div>
      </div>
    </div>
  )
}


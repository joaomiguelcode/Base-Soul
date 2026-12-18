import { SelectHTMLAttributes, forwardRef } from 'react'
import { cn } from '@/lib/utils'

interface SelectProps extends SelectHTMLAttributes<HTMLSelectElement> {
  label?: string
  options: { value: string | number; label: string }[]
}

export const Select = forwardRef<HTMLSelectElement, SelectProps>(
  ({ className, label, options, ...props }, ref) => {
    return (
      <div className="flex flex-col gap-2">
        {label && (
          <label className="text-xs text-gray-300 font-medium tracking-wide uppercase">
            {label}
          </label>
        )}
        <select
          ref={ref}
          className={cn(
            'w-full px-4 py-3 text-sm text-white rounded-xl border-2 transition-all duration-200 cursor-pointer',
            'focus:border-[rgba(86, 196, 242,0.7)] focus:shadow-lg focus:shadow-cyan-500/10',
            'disabled:opacity-50 disabled:pointer-events-none',
            className
          )}
          style={{
            background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.6) 0%, rgba(15, 25, 40, 0.7) 100%)',
            borderColor: 'rgba(86, 196, 242, 0.3)',
          }}
          {...props}
        >
          {options.map((option) => (
            <option 
              key={option.value} 
              value={option.value} 
              className="bg-[rgba(20,15,35,1)] text-white py-2"
            >
              {option.label}
            </option>
          ))}
        </select>
      </div>
    )
  }
)

Select.displayName = 'Select'


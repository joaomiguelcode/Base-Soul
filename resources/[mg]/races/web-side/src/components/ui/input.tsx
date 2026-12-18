import { InputHTMLAttributes, forwardRef } from 'react'
import { cn } from '@/lib/utils'

interface InputProps extends InputHTMLAttributes<HTMLInputElement> {
  label?: string
}

export const Input = forwardRef<HTMLInputElement, InputProps>(
  ({ className, label, ...props }, ref) => {
    return (
      <div className="flex flex-col gap-2">
        {label && (
          <label className="text-xs text-gray-300 font-medium tracking-wide uppercase">
            {label}
          </label>
        )}
        <input
          ref={ref}
          className={cn(
            'w-full px-4 py-3 text-sm text-white rounded-xl border-2 transition-all duration-200',
            'placeholder:text-gray-500',
            'focus:border-[rgba(86, 196, 242,0.7)] focus:shadow-lg focus:shadow-cyan-500/10',
            'disabled:opacity-50 disabled:pointer-events-none',
            className
          )}
          style={{
            background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.6) 0%, rgba(15, 25, 40, 0.7) 100%)',
            borderColor: 'rgba(86, 196, 242, 0.3)',
          }}
          {...props}
        />
      </div>
    )
  }
)

Input.displayName = 'Input'


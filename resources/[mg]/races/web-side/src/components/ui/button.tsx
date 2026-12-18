import { ButtonHTMLAttributes, forwardRef } from 'react'
import { cn } from '@/lib/utils'

interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: 'default' | 'outline' | 'ghost' | 'danger'
  size?: 'sm' | 'md' | 'lg'
}

export const Button = forwardRef<HTMLButtonElement, ButtonProps>(
  ({ className, variant = 'default', size = 'md', children, ...props }, ref) => {
    const baseStyles = 'inline-flex items-center justify-center rounded-xl font-medium transition-all duration-200 disabled:opacity-50 disabled:pointer-events-none relative overflow-hidden group'
    
    const variantStyles = {
      default: 'text-white hover:scale-[1.02]',
      outline: 'border-2 hover:scale-[1.02]',
      ghost: 'text-white hover:bg-[rgba(255,255,255,0.08)]',
      danger: 'text-white shadow-lg shadow-red-500/20 hover:shadow-red-500/40 hover:scale-[1.02]'
    }
    
    const sizeStyles = {
      sm: 'px-4 py-2 text-xs',
      md: 'px-5 py-2.5 text-sm',
      lg: 'px-7 py-3.5 text-base'
    }

    const backgroundStyles = {
      default: { background: 'linear-gradient(135deg, rgba(20, 129, 165, 0.9) 0%, rgba(15, 100, 130, 0.9) 100%)', boxShadow: '0 4px 12px rgba(20, 129, 165, 0.35)' },
      outline: { borderColor: 'rgba(20, 129, 165, 0.5)', color: '#7dd3fc' },
      ghost: {},
      danger: { background: 'linear-gradient(135deg, rgba(239, 68, 68, 0.9) 0%, rgba(220, 38, 38, 0.9) 100%)' }
    }
    
    return (
      <button
        ref={ref}
        className={cn(baseStyles, variantStyles[variant], sizeStyles[size], className)}
        style={backgroundStyles[variant]}
        {...props}
      >
        {(variant === 'default' || variant === 'danger') && (
          <div className="absolute inset-0 bg-gradient-to-r from-transparent via-white/10 to-transparent -translate-x-full group-hover:translate-x-full transition-transform duration-700" />
        )}
        <span className="relative z-10">{children}</span>
      </button>
    )
  }
)

Button.displayName = 'Button'


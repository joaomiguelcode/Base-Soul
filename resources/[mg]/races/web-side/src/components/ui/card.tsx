import { HTMLAttributes, forwardRef } from 'react'
import { cn } from '@/lib/utils'

interface CardProps extends HTMLAttributes<HTMLDivElement> {
  hover?: boolean
}

export const Card = forwardRef<HTMLDivElement, CardProps>(
  ({ className, hover = false, children, ...props }, ref) => {
    return (
      <div
        ref={ref}
        className={cn(
          'rounded-2xl border-2 p-4 relative overflow-hidden',
          hover && 'cursor-pointer transition-all duration-300 hover:border-[rgba(86, 196, 242,0.6)] hover:scale-[1.01] hover:shadow-lg hover:shadow-cyan-500/10',
          className
        )}
        style={{
          background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.7) 0%, rgba(15, 25, 40, 0.8) 100%)',
          borderColor: 'rgba(86, 196, 242, 0.25)',
        }}
        {...props}
      >
        {hover && (
          <div 
            className="absolute top-0 right-0 w-24 h-24 opacity-0 hover:opacity-10 transition-opacity duration-300"
            style={{
              background: 'radial-gradient(circle at top right, rgba(86, 196, 242, 0.6) 0%, transparent 70%)',
            }}
          />
        )}
        {children}
      </div>
    )
  }
)

Card.displayName = 'Card'

export const CardHeader = forwardRef<HTMLDivElement, HTMLAttributes<HTMLDivElement>>(
  ({ className, ...props }, ref) => (
    <div ref={ref} className={cn('flex flex-col space-y-1.5 pb-3', className)} {...props} />
  )
)
CardHeader.displayName = 'CardHeader'

export const CardTitle = forwardRef<HTMLHeadingElement, HTMLAttributes<HTMLHeadingElement>>(
  ({ className, ...props }, ref) => (
    <h3 ref={ref} className={cn('text-sm font-semibold text-white', className)} {...props} />
  )
)
CardTitle.displayName = 'CardTitle'

export const CardDescription = forwardRef<HTMLParagraphElement, HTMLAttributes<HTMLParagraphElement>>(
  ({ className, ...props }, ref) => (
    <p ref={ref} className={cn('text-xs text-gray-400', className)} {...props} />
  )
)
CardDescription.displayName = 'CardDescription'

export const CardContent = forwardRef<HTMLDivElement, HTMLAttributes<HTMLDivElement>>(
  ({ className, ...props }, ref) => (
    <div ref={ref} className={cn('', className)} {...props} />
  )
)
CardContent.displayName = 'CardContent'


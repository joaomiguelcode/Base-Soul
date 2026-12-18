import * as React from "react"
import { Slot } from "@radix-ui/react-slot"
import { cva, type VariantProps } from "class-variance-authority"
import { cn } from "@/lib/utils"

const buttonVariants = cva(
  "inline-flex items-center justify-center gap-2 whitespace-nowrap rounded-xl font-medium transition-all duration-200 focus-visible:outline-none disabled:pointer-events-none disabled:opacity-50 relative overflow-hidden group [&_svg]:pointer-events-none [&_svg]:size-4 [&_svg]:shrink-0",
  {
    variants: {
      variant: {
        default: "text-white shadow-lg shadow-cyan-500/20 hover:shadow-cyan-500/40 hover:scale-[1.02]",
        destructive:
          "text-white shadow-lg shadow-red-500/20 hover:shadow-red-500/40 hover:scale-[1.02]",
        outline:
          "border-2 border-[rgba(86, 196, 242,0.5)] text-white hover:bg-[rgba(86, 196, 242,0.15)] hover:border-[rgba(86, 196, 242,0.7)]",
        secondary:
          "bg-secondary text-secondary-foreground hover:bg-secondary/80",
        ghost: "text-white hover:bg-[rgba(255,255,255,0.08)]",
        link: "text-primary underline-offset-4 hover:underline",
      },
      size: {
        default: "h-10 px-5 py-2.5 text-sm",
        sm: "h-9 px-4 py-2 text-xs",
        lg: "h-11 px-7 py-3.5 text-base",
        icon: "h-10 w-10",
      },
    },
    defaultVariants: {
      variant: "default",
      size: "default",
    },
  }
)

export interface ButtonProps
  extends React.ButtonHTMLAttributes<HTMLButtonElement>,
    VariantProps<typeof buttonVariants> {
  asChild?: boolean
}

const Button = React.forwardRef<HTMLButtonElement, ButtonProps>(
  ({ className, variant, size, asChild = false, ...props }, ref) => {
    const Comp = asChild ? Slot : "button"
    
    const backgroundStyle = variant === 'default' 
      ? { background: 'linear-gradient(135deg, rgba(86, 196, 242, 0.9) 0%, rgba(70, 160, 200, 0.9) 100%)' }
      : variant === 'destructive'
      ? { background: 'linear-gradient(135deg, rgba(239, 68, 68, 0.9) 0%, rgba(220, 38, 38, 0.9) 100%)' }
      : {}
    
    return (
      <Comp
        className={cn(buttonVariants({ variant, size, className }))}
        style={backgroundStyle}
        ref={ref}
        {...props}
      >
        {(variant === 'default' || variant === 'destructive') && (
          <div className="absolute inset-0 bg-gradient-to-r from-transparent via-white/10 to-transparent -translate-x-full group-hover:translate-x-full transition-transform duration-700" />
        )}
        <span className="relative z-10">{props.children}</span>
      </Comp>
    )
  }
)
Button.displayName = "Button"

export { Button, buttonVariants }

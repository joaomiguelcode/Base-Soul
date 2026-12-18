import { LucideIcon } from "lucide-react"
import { Button } from "./button"

interface TabButtonProps {
  icon: LucideIcon
  label: string
  isActive: boolean
  onClick: () => void
  badge?: number
}

export function TabButton({ icon: Icon, label, isActive, onClick, badge }: TabButtonProps) {
  return (
    <Button
      onClick={onClick}
      className={`text-xs px-3 py-1.5 h-8 hover:opacity-80 relative transition-all ${
        isActive ? "text-white" : "text-gray-400"
      }`}
      style={{
        backgroundColor: isActive ? "rgba(86,196,242, 0.9)" : "rgba(0, 0, 0, 0.5)",
        borderColor: "rgba(86,196,242, 0.3)",
      }}
      variant="outline"
    >
      <Icon className="w-3.5 h-3.5 mr-1.5" />
      {label}
      {badge !== undefined && badge > 0 && (
        <span
          className="absolute -top-1 -right-1 w-4 h-4 rounded-full text-[10px] flex items-center justify-center text-white font-bold"
          style={{ backgroundColor: "rgba(239, 68, 68, 0.9)" }}
        >
          {badge}
        </span>
      )}
    </Button>
  )
}


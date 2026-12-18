import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import {Clock, AlertTriangle, Plus, Check } from "lucide-react"

interface RobberyActionCardProps {
  robberyAction: any
  onSelect?: () => void
  isSelected?: boolean
  onCreateAction?: () => void
  onFinalizeAction?: () => void
}

export function RobberyActionCard({ robberyAction, onSelect, isSelected, onCreateAction, onFinalizeAction }: RobberyActionCardProps) {
  const getStatusColor = () => {
    return "rgba(86,196,242, 0.9)" 
  }

  const getStatusIcon = () => {
    return <AlertTriangle className="w-3 h-3" />
  }

  const getStatusText = () => {
    return "Roubo Detectado"
  }

  const getStartTime = (startTime: number) => {
    const date = new Date(startTime * 1000)
    return date.toLocaleTimeString("pt-BR", {
      hour: "2-digit",
      minute: "2-digit"
    })
  }

  return (
    <div
      className={`rounded-md border-l-4 transition-all cursor-pointer hover:opacity-90`}
      style={{
        backgroundColor: "rgba(0, 0, 0, 0.4)",
        borderLeftColor: isSelected ? "rgba(86,196,242, 0.9)" : getStatusColor(),
        borderTopColor: "rgba(86,196,242, 0.2)",
        borderRightColor: "rgba(86,196,242, 0.2)",
        borderBottomColor: "rgba(86,196,242, 0.2)",
        borderTopWidth: "1px",
        borderRightWidth: "1px",
        borderBottomWidth: "1px",
      }}
      onClick={onSelect}
    >
      <div className="p-3">
        <div className="flex items-start justify-between mb-2">
          <div className="flex-1 min-w-0">
            <div className="flex items-center gap-2 mb-1.5">
              <h3 className="text-sm font-bold text-white truncate">{robberyAction.name}</h3>
              <Badge
                className="text-white border-0 text-[9px] px-1.5 py-0.5"
                style={{ backgroundColor: getStatusColor() }}
              >
                <div className="flex items-center gap-0.5">
                  {getStatusIcon()}
                  <span className="hidden sm:inline">{getStatusText()}</span>
                </div>
              </Badge>
            </div>
            <div className="flex items-center gap-3 text-[10px] text-gray-400">
              <div className="flex items-center gap-1">
                <Clock className="w-3 h-3" style={{ color: "rgba(86,196,242, 0.9)" }} />
                <span>Início: {getStartTime(robberyAction.startTime)}</span>
              </div>
            </div>
          </div>
        </div>

        <div className="flex items-center justify-between pt-2 border-t" style={{ borderTopColor: "rgba(86,196,242, 0.15)" }}>
          <div className="text-[10px] text-gray-500">
            Roubo detectado
          </div>
          <div className="flex items-center gap-1.5">
            <Button
              variant="outline"
              onClick={(e) => {
                e.stopPropagation()
                onCreateAction?.()
              }}
              className="text-[10px] px-2 h-6 hover:opacity-80"
              style={{
                borderColor: "rgba(86,196,242, 0.6)",
                color: "rgba(86,196,242, 0.9)",
                backgroundColor: "transparent",
              }}
            >
              <Plus className="w-3 h-3 mr-1" />
              Criar
            </Button>
            
            <Button
              variant="outline"
              onClick={(e) => {
                e.stopPropagation()
                onFinalizeAction?.()
              }}
              className="text-[10px] px-2 h-6 hover:opacity-80"
              style={{
                borderColor: "rgba(239, 68, 68, 0.6)",
                color: "rgba(239, 68, 68, 0.9)",
                backgroundColor: "transparent",
              }}
            >
              <Check className="w-3 h-3 mr-1" />
              Finalizar
            </Button>
          </div>
        </div>
      </div>
    </div>
  )
}
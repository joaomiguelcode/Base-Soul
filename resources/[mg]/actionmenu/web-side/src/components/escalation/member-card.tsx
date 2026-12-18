import { Button } from "@/components/ui/button"
import { UserMinus, Star } from "lucide-react"

interface MemberCardProps {
  member: any
  index: number
  canManage: boolean
  isResponsibilityAssigned: (resp: string) => boolean
  onAssignResponsibility: (userId: string, responsibility: string) => void
  onRemove: (userId: string) => void
  getResponsibilityText: (resp?: string) => string | null
  getResponsibilityColor: (resp?: string) => string
}

export function MemberCard({
  member,
  index,
  canManage,
  isResponsibilityAssigned,
  onAssignResponsibility,
  onRemove,
  getResponsibilityText,
  getResponsibilityColor,
}: MemberCardProps) {
  return (
    <div
      className="flex items-center justify-between gap-2 rounded p-1.5 hover:opacity-90 transition-all min-w-0 overflow-hidden"
      style={{
        backgroundColor: "rgba(86,196,242, 0.1)",
        border: "1px solid rgba(86,196,242, 0.4)",
      }}
    >
      <div className="flex items-center gap-1.5 flex-1 min-w-0 overflow-hidden">
        <div className="relative flex-shrink-0">
          <div
            className="w-6 h-6 rounded-full flex items-center justify-center text-white font-medium text-[10px]"
            style={{ backgroundColor: "rgba(86,196,242, 0.9)" }}
          >
            {member.name.charAt(0)}
          </div>
          {index === 0 && (
            <div className="absolute -top-0.5 -right-0.5 w-2 h-2 rounded-full flex items-center justify-center" style={{ backgroundColor: "rgba(86,196,242, 0.9)" }}>
              <Star className="w-1.5 h-1.5 text-white" />
            </div>
          )}
        </div>
        <div className="flex items-center gap-1.5 flex-1 min-w-0 overflow-hidden">
          <p className="text-white text-[11px] font-medium truncate min-w-0">{member.name}</p>
          {member.responsibility && (
            <span
              className="text-[10px] px-1.5 py-0.5 rounded font-medium flex-shrink-0"
              style={{
                backgroundColor: getResponsibilityColor(member.responsibility),
                color: "white",
              }}
            >
              {getResponsibilityText(member.responsibility)}
            </span>
          )}
        </div>
      </div>
      {canManage && (
        <div className="flex items-center gap-1 flex-shrink-0">
          {["P1", "P2", "C"].map((resp) => (
            <Button
              key={resp}
              size="sm"
              onClick={() => onAssignResponsibility(member.id, resp)}
              className="text-white text-[10px] px-1.5 py-0.5 h-6 rounded hover:opacity-80"
              style={{
                backgroundColor: isResponsibilityAssigned(resp)
                  ? "rgba(107, 114, 128, 0.5)"
                  : "rgba(86,196,242, 0.9)",
              }}
              disabled={isResponsibilityAssigned(resp)}
            >
              {resp}
            </Button>
          ))}
          <Button
            size="sm"
            variant="outline"
            onClick={() => onRemove(member.id)}
            className="border-red-600 text-red-400 hover:bg-red-600 hover:text-white p-0.5 h-6 w-6 rounded flex-shrink-0"
          >
            <UserMinus className="w-3 h-3" />
          </Button>
        </div>
      )}
    </div>
  )
}


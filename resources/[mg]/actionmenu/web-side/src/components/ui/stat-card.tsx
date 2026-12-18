import { LucideIcon } from "lucide-react"

interface StatCardProps {
  icon: LucideIcon
  value: number
  label: string
}

export function StatCard({ icon: Icon, value, label }: StatCardProps) {
  return (
    <div
      className="rounded-lg p-3 text-center border"
      style={{
        backgroundColor: "rgba(0, 0, 0, 0.5)",
        borderColor: "rgba(86,196,242, 0.2)",
      }}
    >
      <Icon className="w-5 h-5 mx-auto mb-2" style={{ color: "rgba(86,196,242, 0.9)" }} />
      <p className="text-lg font-bold" style={{ color: "rgba(86,196,242, 0.9)" }}>
        {value}
      </p>
      <p className="text-xs text-gray-400">{label}</p>
    </div>
  )
}


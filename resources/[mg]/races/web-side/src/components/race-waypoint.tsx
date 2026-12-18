interface RaceWaypointProps {
  distance: number
  checkpointNumber?: number
}

export function RaceWaypoint({ distance, checkpointNumber }: RaceWaypointProps) {
  const distanceText = distance >= 1000 
    ? `${(distance / 1000).toFixed(1)} km`
    : `${Math.round(distance)} m`

  return (
    <div className="fixed bottom-32 left-1/2 transform -translate-x-1/2 z-[9999] pointer-events-none animate-css-rise">
      <div className="bg-black/80 backdrop-blur-sm rounded-lg px-6 py-4 border-2 border-cyan-500 shadow-2xl">
        <div className="text-center">
          <div className="text-cyan-400 text-sm font-semibold uppercase tracking-wider mb-1">
            CHECKPOINT
          </div>
          {checkpointNumber && (
            <div className="text-white/60 text-xs mb-2">
              CP {checkpointNumber}
            </div>
          )}
          <div className="text-white text-2xl font-bold font-mono tabular-nums">
            {distanceText}
          </div>
        </div>
      </div>
    </div>
  )
}


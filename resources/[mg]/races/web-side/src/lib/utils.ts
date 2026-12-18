export function cn(...classes: (string | boolean | undefined)[]) {
  return classes.filter(Boolean).join(' ')
}

export function formatTime(milliseconds: number): string {
  // Converter milissegundos para segundos
  const totalSeconds = milliseconds / 1000
  const mins = Math.floor(totalSeconds / 60)
  const secs = Math.floor(totalSeconds % 60)
  const ms = Math.floor((totalSeconds % 1) * 100)
  return `${mins}:${secs.toString().padStart(2, '0')}.${ms.toString().padStart(2, '0')}`
}

export function formatDistance(meters: number): string {
  if (meters >= 1000) {
    return `${(meters / 1000).toFixed(2)} km`
  }
  return `${meters.toFixed(0)} m`
}

export function getExpForLevel(level: number): number {
  return level * 500
}

export function getLevelProgress(exp: number, level: number): number {
  const currentLevelExp = getExpForLevel(level - 1)
  const nextLevelExp = getExpForLevel(level)
  const expInLevel = exp - currentLevelExp
  const expNeeded = nextLevelExp - currentLevelExp
  return (expInLevel / expNeeded) * 100
}


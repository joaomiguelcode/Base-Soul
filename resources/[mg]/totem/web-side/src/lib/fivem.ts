declare global {
  interface Window {
    GetParentResourceName?: () => string
  }
}

export function getResourceName(): string {
  if (typeof window !== 'undefined' && window.GetParentResourceName) {
    return window.GetParentResourceName()
  }
  return 'ifood'
}

export function isFiveMEnvironment(): boolean {
  return typeof window !== 'undefined' && typeof window.GetParentResourceName === 'function'
}

export function isFiveMEnvironment(): boolean {
  return typeof (window as any).GetParentResourceName === 'function'
}

export async function fetchNui<T = any>(event: string, data?: any): Promise<T> {
  const resourceName = (window as any).GetParentResourceName?.() || 'races'
  
  try {
    const response = await fetch(`https://${resourceName}/${event}`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: JSON.stringify(data || {}),
    })
    
    const result = await response.json()
    return result
  } catch (error) {
    return undefined as T
  }
}


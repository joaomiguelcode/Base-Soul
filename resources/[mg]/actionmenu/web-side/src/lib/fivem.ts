export function isFiveMEnvironment(): boolean {
  return typeof (window as any).GetParentResourceName === 'function'
}

export async function fetchNui<T = any>(event: string, data?: any): Promise<T> {
  const resourceName = (window as any).GetParentResourceName?.() || 'actionmenu'
  
  try {
    const response = await fetch(`https://${resourceName}/${event}`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: JSON.stringify(data || {}),
    })

    if (!response.ok) {
      console.error(`Erro HTTP ${response.status}: ${response.statusText}`)
      return { ok: false } as T
    }

    const text = await response.text()
    
    if (!text) {
      console.error('Resposta vazia do servidor')
      return { ok: false } as T
    }

    try {
      return JSON.parse(text) as T
    } catch (parseError) {
      console.error('Erro ao fazer parse do JSON:', parseError)
      console.error('Texto recebido:', text)
      return { ok: false } as T
    }
  } catch (error) {
    console.error(`Erro na comunicação NUI para ${event}:`, error)
    return { ok: false } as T
  }
}


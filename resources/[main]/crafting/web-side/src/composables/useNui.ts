declare global {
  interface Window {
    GetParentResourceName?: () => string
  }
}

function getResourceName(): string {
  return typeof window.GetParentResourceName === 'function'
    ? window.GetParentResourceName()
    : 'crafting_new'
}

export function useNui() {
  async function post<T = unknown>(action: string, data?: Record<string, unknown>): Promise<T | null> {
    try {
      const res = await fetch(`https://${getResourceName()}/${action}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body: JSON.stringify(data ?? {}),
      })
      if (!res.ok) return null
      return (await res.json()) as T
    } catch {
      return null
    }
  }

  function closeNUI(): Promise<unknown> {
    return post('Close') ?? Promise.resolve(null)
  }

  return { post, closeNUI }
}

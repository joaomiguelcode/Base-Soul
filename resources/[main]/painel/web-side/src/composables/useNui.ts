declare global {
  interface Window {
    GetParentResourceName?: () => string
  }
}

function getResourceName(): string {
  return typeof window.GetParentResourceName === 'function'
    ? window.GetParentResourceName()
    : 'painelnew'
}

export function useNui() {
  async function post<T = unknown>(action: string, data?: Record<string, unknown> | number): Promise<T | null> {
    try {
      const body = data !== undefined && data !== null ? JSON.stringify(data) : '{}'
      const res = await fetch(`https://${getResourceName()}/${action}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body,
      })
      if (!res.ok) return null
      const text = await res.text()
      if (!text) return null
      return JSON.parse(text) as T
    } catch {
      return null
    }
  }

  function closeNUI(): Promise<unknown> {
    return post('removeFocus')
  }

  return { post, closeNUI }
}

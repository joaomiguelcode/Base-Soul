declare global {
  interface Window {
    GetParentResourceName?: () => string
  }
}

function getResourceName(): string {
  return typeof window.GetParentResourceName === 'function' ? window.GetParentResourceName() : 'tradeskins'
}

export function useNui() {
  async function post<T = unknown>(action: string, data?: Record<string, unknown>): Promise<T | null> {
    try {
      const body = data != null ? JSON.stringify(data) : '{}'
      const res = await fetch(`https://${getResourceName()}/${action}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json; charset=UTF-8' },
        body,
      })
      if (!res.ok) {
        return null
      }
      const text = await res.text()
      if (!text) {
        return null
      }
      return JSON.parse(text) as T
    } catch {
      return null
    }
  }

  function close() {
    return post('removeFocus')
  }

  return { post, close }
}

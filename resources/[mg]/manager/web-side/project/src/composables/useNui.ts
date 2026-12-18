
const NUI_RESOURCE_NAME = 'manager'

function isFiveM(): boolean {
  return typeof (window as unknown as { GetParentResourceName?: () => string }).GetParentResourceName === 'function'
}

export function useNui() {
  function sendNui<T = unknown>(eventName: string, data?: T): Promise<unknown> {
    if (import.meta.env.DEV) {
      console.log('[Manager NUI]', eventName, data)
    }
    if (!isFiveM()) {
      return Promise.resolve({})
    }
    return fetch(`https://${NUI_RESOURCE_NAME}/${eventName}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(data ?? {}),
    })
      .then((r) => r.json().catch(() => ({})))
      .catch(() => ({}))
  }

  function closeNUI(): Promise<unknown> {
    return sendNui('closeNUI')
  }

  return { sendNui, closeNUI }
}

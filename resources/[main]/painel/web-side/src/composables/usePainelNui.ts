import { ref } from 'vue'

export interface CupulaMember {
  id: number
  name: string
  phone: string
  adminLevel: number
  adminRole: string
}

const resourceName = ref('painelnew')
const showCupulaCategory = ref(false)
const cupulaMembers = ref<CupulaMember[]>([])
const adminHierarchy = ref<string[]>([])

function isFiveM(): boolean {
  return typeof (window as unknown as { GetParentResourceName?: () => string }).GetParentResourceName === 'function'
}

function getResourceName(): string {
  if (isFiveM() && (window as unknown as { GetParentResourceName?: () => string }).GetParentResourceName) {
    return (window as unknown as { GetParentResourceName: () => string }).GetParentResourceName()
  }
  return resourceName.value
}

export function usePainelNui() {
  function sendNui<T = unknown>(eventName: string, data?: T): Promise<{ success?: boolean }> {
    if (import.meta.env.DEV) {
      console.log('[Painel NUI]', eventName, data)
    }
    if (!isFiveM()) {
      return Promise.resolve({ success: true })
    }
    const name = getResourceName()
    return fetch(`https://${name}/${eventName}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(data ?? {}),
    })
      .then((r) => r.json().catch(() => ({})))
      .catch(() => ({}))
  }

  function setCupulaAdminLevel(targetPassport: number, newLevel: number): Promise<{ success: boolean }> {
    return sendNui('setCupulaAdminLevel', { targetPassport, newLevel }) as Promise<{ success: boolean }>
  }

  return {
    resourceName,
    showCupulaCategory,
    cupulaMembers,
    adminHierarchy,
    setCupulaAdminLevel,
    sendNui,
    isFiveM,
  }
}

export function useCupulaState() {
  return {
    showCupulaCategory,
    cupulaMembers,
    adminHierarchy,
  }
}

export function initPainelNuiListener() {
  const handleMessage = (event: MessageEvent) => {
    const data = event.data
    if (!data || typeof data !== 'object') return
    if (data.action === 'showUi') {
      resourceName.value = data.resourceName || 'painelnew'
      showCupulaCategory.value = data.showCupulaCategory === true
      cupulaMembers.value = Array.isArray(data.cupulaMembers) ? data.cupulaMembers : []
      adminHierarchy.value = Array.isArray(data.adminHierarchy) ? data.adminHierarchy : []
    } else if (data.action === 'updateCupulaMembers') {
      cupulaMembers.value = Array.isArray(data.cupulaMembers) ? data.cupulaMembers : []
      if (Array.isArray(data.adminHierarchy)) adminHierarchy.value = data.adminHierarchy
    } else if (data.action === 'closeUi') {
      showCupulaCategory.value = false
      cupulaMembers.value = []
      adminHierarchy.value = []
    }
  }
  window.addEventListener('message', handleMessage)
  return () => window.removeEventListener('message', handleMessage)
}

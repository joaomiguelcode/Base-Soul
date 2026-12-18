import { create } from "zustand"
import { subscribeWithSelector } from "zustand/middleware"
import { fetchNui } from "./fivem"

interface User {
  id: string
  name: string
  rank?: string
}

interface User {
  id: string
  name: string
  rank?: string
  responsibility?: string
}

interface Action {
  id: string
  name: string
  radio: string
  memberLimit: number
  status: "Escalação Pendente" | "Em Andamento" | "Escalação Confirmada" | "Vitória" | "Derrota" | "Expirada"
  createdAt: string
  createdBy: User
  candidates: User[]
  escalated: User[]
  finalResult?: "Vitória" | "Derrota"
}

interface RobberyAction {
  id: string
  name: string
  type: "robbery"
  status: "active" | "completed"
  robberyId: string
  coords: number[]
  playerId: number
  playerName: any
  startTime: number
  timer: number
  robberyType: string
  locate: string
  createdAt: string
  result?: "victory" | "defeat"
}

interface PoliceStore {
  currentUser: User | null
  actions: Action[]
  robberyActions: RobberyAction[]
  isLoading: boolean
  hasFinalizePermission: boolean
  hasManageAnyActionPermission: boolean
  hasGraficsPermission: boolean
  setActions: (actions: Action[]) => void
  setRobberyActions: (robberyActions: RobberyAction[]) => void
  setCurrentUser: (user: User) => void
  setLoading: (loading: boolean) => void
  setFinalizePermission: (permission: boolean) => void
  setManageAnyActionPermission: (permission: boolean) => void
  setGraficsPermission: (permission: boolean) => void
  createAction: (data: { name: string; radio: string; memberLimit: number }) => Promise<boolean>
  applyToAction: (actionId: string) => Promise<boolean>
  escalateUser: (actionId: string, userId: string) => Promise<boolean>
  removeEscalatedUser: (actionId: string, userId: string) => Promise<boolean>
  assignResponsibility: (actionId: string, userId: string, responsibility: string) => Promise<boolean>
  confirmEscalation: (actionId: string) => Promise<boolean>
  finalizeAction: (actionId: string, result: "victory" | "defeat") => Promise<boolean>
  cancelAction: (actionId: string) => Promise<boolean>
  removeCandidate: (actionId: string, userId: string) => Promise<boolean>
  checkFinalizePermission: () => Promise<boolean>
  checkManageAnyActionPermission: () => Promise<boolean>
  checkGraficsPermission: () => Promise<boolean>
  notifyActionAvailable: (actionId: string) => Promise<boolean>
  finalizeRobbery: (robberyId: string) => Promise<boolean>
  getUserStats: (userId: string) => Promise<{ ok: boolean; stats?: { total: number; victories: number; defeats: number }; message?: string }>
  getGlobalStats: () => Promise<{ ok: boolean; stats?: { total: number; victories: number; defeats: number }; message?: string }>
  getActionStats: (actionName: string) => Promise<{ ok: boolean; stats?: { total: number; victories: number; defeats: number }; message?: string }>
  getActionTypes: () => Promise<{ ok: boolean; types: any }>
}


const exampleUser: User = {
  id: "12345",
  name: "João Silva",
  rank: "Sargento"
}

const exampleActions: Action[] = [
  {
    id: "action-1",
    name: "Roubo em Banco Central",
    radio: "112.5",
    memberLimit: 4,
    status: "Escalação Pendente",
    createdAt: new Date().toISOString(),
    createdBy: exampleUser,
    candidates: [
      { id: "user-1", name: "Carlos Santos" },
      { id: "user-2", name: "Ana Maria" }
    ],
    escalated: []
  },
  {
    id: "action-2", 
    name: "Perseguição Alta Velocidade",
    radio: "113.2",
    memberLimit: 3,
    status: "Em Andamento",
    createdAt: new Date().toISOString(),
    createdBy: exampleUser,
    candidates: [],
    escalated: [
      { id: "user-3", name: "Pedro Lima" },
      { id: "user-4", name: "Maria Costa" }
    ]
  }
]

const isFiveM = typeof (window as any).GetParentResourceName === 'function'

export const usePoliceStore = create<PoliceStore>()(
  subscribeWithSelector((set) => ({
    currentUser: isFiveM ? null : exampleUser,
    actions: isFiveM ? [] : exampleActions,
    robberyActions: [],
    isLoading: false,
    hasFinalizePermission: false,
    hasManageAnyActionPermission: false,
    hasGraficsPermission: false,

    setActions: (actions) => set({ actions }),
    setRobberyActions: (robberyActions) => set({ robberyActions }),
    setCurrentUser: (user) => set({ currentUser: user }),
    setLoading: (loading) => set({ isLoading: loading }),
    setFinalizePermission: (permission) => set({ hasFinalizePermission: permission }),
    setManageAnyActionPermission: (permission) => set({ hasManageAnyActionPermission: permission }),
    setGraficsPermission: (permission) => set({ hasGraficsPermission: permission }),

    createAction: async (data) => {
      try {
        set({ isLoading: true })
        const result = await fetchNui('police:createAction', data)
        return result.ok
      } catch (error) {
        console.error('Erro ao criar ação:', error)
        return false
      } finally {
        set({ isLoading: false })
      }
    },

    applyToAction: async (actionId) => {
      try {
        set({ isLoading: true })
        const result = await fetchNui('police:applyToAction', { actionId })
        if (result.ok) {  
          const isFiveM = typeof (window as any).GetParentResourceName === 'function'
          if (isFiveM) {
            fetchNui('police:requestDataUpdate').catch(() => {})
          }
        }
        return result.ok
      } catch (error) {
        console.error('Erro ao se candidatar:', error)
        return false
      } finally {
        set({ isLoading: false })
      }
    },

    escalateUser: async (actionId, userId) => {
      try {
        set({ isLoading: true })
        const result = await fetchNui('police:escalateUser', { actionId, userId })
        if (result.ok) {
          const isFiveM = typeof (window as any).GetParentResourceName === 'function'
          if (isFiveM) {
            fetchNui('police:requestDataUpdate').catch(() => {})
          }
        }
        return result.ok
      } catch (error) {
        console.error('Erro ao escalar usuário:', error)
        return false
      } finally {
        set({ isLoading: false })
      }
    },

    removeEscalatedUser: async (actionId, userId) => {
      try {
        set({ isLoading: true })
        const result = await fetchNui('police:removeUser', { actionId, userId })
        if (result.ok) {
          const isFiveM = typeof (window as any).GetParentResourceName === 'function'
          if (isFiveM) {
            fetchNui('police:requestDataUpdate').catch(() => {})
          }
        }
        return result.ok
      } catch (error) {
        console.error('Erro ao remover usuário:', error)
        return false
      } finally {
        set({ isLoading: false })
      }
    },

    assignResponsibility: async (actionId, userId, responsibility) => {
      try {
        set({ isLoading: true })
        const result = await fetchNui('police:updateMemberResponsibility', { actionId, userId, responsibility })
        if (result && result.ok) {
          const isFiveM = typeof (window as any).GetParentResourceName === 'function'
          if (isFiveM) {
            fetchNui('police:requestDataUpdate').catch(() => {})
          }
          return true
        } else {
          console.error('Erro na designação:', result)
          return false
        }
      } catch (error) {
        console.error('Erro ao designar responsabilidade:', error)
        return false
      } finally {
        set({ isLoading: false })
      }
    },

    confirmEscalation: async (actionId) => {
      try {
        set({ isLoading: true })
        const result = await fetchNui('police:updateActionStatus', { 
          actionId, 
          status: 'active' 
        })
        if (result.ok) {
          const isFiveM = typeof (window as any).GetParentResourceName === 'function'
          if (isFiveM) {
            fetchNui('police:requestDataUpdate').catch(() => {})
          }
        }
        return result.ok
      } catch (error) {
        console.error('Erro ao confirmar escalação:', error)
        return false
      } finally {
        set({ isLoading: false })
      }
    },

    finalizeAction: async (actionId, result) => {
      try {
        set({ isLoading: true })
        const response = await fetchNui('police:updateActionStatus', { 
          actionId, 
          status: 'completed',
          result 
        })
        if (response.ok) {
          const isFiveM = typeof (window as any).GetParentResourceName === 'function'
          if (isFiveM) {
            fetchNui('police:requestDataUpdate').catch(() => {})
          }
        }
        return response.ok
      } catch (error) {
        console.error('Erro ao finalizar ação:', error)
        return false
      } finally {
        set({ isLoading: false })
      }
    },

    cancelAction: async (actionId) => {
      try {
        set({ isLoading: true })
        const response = await fetchNui('police:updateActionStatus', { 
          actionId, 
          status: 'cancelled' 
        })
        if (response.ok) {
          const isFiveM = typeof (window as any).GetParentResourceName === 'function'
          if (isFiveM) {
            fetchNui('police:requestDataUpdate').catch(() => {})
          }
        }
        return response.ok
      } catch (error) {
        console.error('Erro ao cancelar ação:', error)
        return false
      } finally {
        set({ isLoading: false })
      }
    },

    removeCandidate: async (actionId, userId) => {
      try {
        set({ isLoading: true })
        const result = await fetchNui('police:removeUser', { actionId, userId })
        if (result.ok) {
          const isFiveM = typeof (window as any).GetParentResourceName === 'function'
          if (isFiveM) {
            fetchNui('police:requestDataUpdate').catch(() => {})
          }
        }
        return result.ok
      } catch (error) {
        console.error('Erro ao remover candidato:', error)
        return false
      } finally {
        set({ isLoading: false })
      }
    },

    checkFinalizePermission: async () => {
      try {
        const result = await fetchNui('checkFinalizePermission', {})
        set({ hasFinalizePermission: result })
        return result
      } catch (error) {
        console.error('Erro ao verificar permissão de finalização:', error)
        set({ hasFinalizePermission: false })
        return false
      }
    },

    checkManageAnyActionPermission: async () => {
      try {
        const result = await fetchNui('checkManageAnyActionPermission', {})
        set({ hasManageAnyActionPermission: result })
        return result
      } catch (error) {
        console.error('Erro ao verificar permissão de gerenciar qualquer ação:', error)
        set({ hasManageAnyActionPermission: false })
        return false
      }
    },

    checkGraficsPermission: async () => {
      try {
        const result = await fetchNui('checkGraficsPermission', {})
        set({ hasGraficsPermission: result })
        return result
      } catch (error) {
        console.error('Erro ao verificar permissão de gráficos:', error)
        set({ hasGraficsPermission: false })
        return false
      }
    },

    notifyActionAvailable: async (actionId) => {
      try {
        set({ isLoading: true })
        const result = await fetchNui('police:notifyActionAvailable', { actionId })
        return result
      } catch (error) {
        console.error('Erro ao notificar ação disponível:', error)
        return false
      } finally {
        set({ isLoading: false })
      }
    },

    finalizeRobbery: async (robberyId) => {
      try {
        set({ isLoading: true })
        const result = await fetchNui('police:finalizeRobbery', { robberyId })
        return result
      } catch (error) {
        console.error('Erro ao finalizar roubo:', error)
        return false
      } finally {
        set({ isLoading: false })
      }
    },

    getUserStats: async (userId) => {
      try {
        const result = await fetchNui('police:getUserStats', { userId })
        return result
      } catch (error) {
        console.error('Erro ao buscar estatísticas do usuário:', error)
        return { ok: false }
      }
    },

    getGlobalStats: async () => {
      try {
        const result = await fetchNui('police:getGlobalStats', {})
        return result
      } catch (error) {
        console.error('Erro ao buscar estatísticas globais:', error)
        return { ok: false }
      }
    },

    getActionStats: async (actionName) => {
      try {
        const result = await fetchNui('police:getActionStats', { actionName })
        return result
      } catch (error) {
        console.error('Erro ao buscar estatísticas da ação:', error)
        return { ok: false }
      }
    },

    getActionTypes: async () => {
      try {
        const result = await fetchNui('getActionTypes', {})
        return result
      } catch (error) {
        console.error('Erro ao buscar tipos de ação:', error)
        return { ok: false, types: {} }
      }
    },
  })),
)

window.addEventListener('message', (event) => {
  const store = usePoliceStore.getState()
  
  if (event.data.action === 'syncActions') {
    store.setActions(event.data.payload || [])
  }
  
  if (event.data.action === 'syncRobberyActions') {
    store.setRobberyActions(event.data.payload || [])
  }
  
  if (event.data.action === 'syncCurrentUser') {
    store.setCurrentUser(event.data.payload)
  }
  
  if (event.data.action === 'setVisible') {
  }
})

export const closeNUI = () => {
  fetchNui('closeNUI')
} 
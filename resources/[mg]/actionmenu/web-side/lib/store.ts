"use client"

import { create } from "zustand"
import { subscribeWithSelector } from "zustand/middleware"

interface User {
  id: string
  name: string
  rank?: string
  dailyActions?: number
}

interface Action {
  id: string
  name: string
  radio: string
  memberLimit: number
  status: "Escalação Pendente" | "Em Andamento" | "Escalação Confirmada" | "Vitória" | "Derrota"
  createdAt: string
  createdBy: User
  candidates: User[]
  escalated: User[]
  finalResult?: "Vitória" | "Derrota"
}

interface PoliceStore {
  currentUser: User
  actions: Action[]
  createAction: (data: Omit<Action, "id" | "status" | "createdAt" | "candidates" | "escalated">) => void
  applyToAction: (actionId: string, user: User) => void
  escalateUser: (actionId: string, user: User) => void
  removeEscalatedUser: (actionId: string, userId: string) => void
  confirmEscalation: (actionId: string) => void
  sendNotification: (actionId: string) => void
  finalizeAction: (actionId: string, result: "Vitória" | "Derrota") => void
  setCurrentUser: (user: User) => void
  removeCandidate: (actionId: string, userId: string) => void
}

// Simulated users for demo with daily action counts
const demoUsers: User[] = [
  { id: "1", name: "Sgt. Silva", rank: "Sargento", dailyActions: 12 },
  { id: "2", name: "Cabo Santos", rank: "Cabo", dailyActions: 8 },
  { id: "3", name: "Sd. Oliveira", rank: "Soldado", dailyActions: 15 },
  { id: "4", name: "Ten. Costa", rank: "Tenente", dailyActions: 6 },
  { id: "5", name: "Sd. Ferreira", rank: "Soldado", dailyActions: 9 },
  { id: "6", name: "Cabo Lima", rank: "Cabo", dailyActions: 11 },
  { id: "7", name: "Cap. Mendes", rank: "Capitão", dailyActions: 4 },
  { id: "8", name: "Sd. Rocha", rank: "Soldado", dailyActions: 18 },
  { id: "9", name: "Sgt. Martins", rank: "Sargento", dailyActions: 7 },
  { id: "10", name: "Cabo Dias", rank: "Cabo", dailyActions: 13 },
]

export const usePoliceStore = create<PoliceStore>()(
  subscribeWithSelector((set, get) => ({
    currentUser: { id: "user1", name: "Miguel", rank: "Capitão", dailyActions: 5 },
    actions: [
      {
        id: "1",
        name: "Banco Paleto",
        radio: "919",
        memberLimit: 8,
        status: "Escalação Pendente",
        createdAt: new Date(Date.now() - 1000 * 60 * 15).toISOString(), // 15 min ago
        createdBy: { id: "user2", name: "Ten. Almeida", rank: "Tenente", dailyActions: 3 },
        candidates: [demoUsers[0], demoUsers[1], demoUsers[2], demoUsers[7], demoUsers[8]],
        escalated: [demoUsers[3], demoUsers[4], demoUsers[6]],
      },
      {
        id: "2",
        name: "Banco Central",
        radio: "920",
        memberLimit: 6,
        status: "Em Andamento",
        createdAt: new Date(Date.now() - 1000 * 60 * 30).toISOString(), // 30 min ago
        createdBy: { id: "user1", name: "Miguel", rank: "Capitão", dailyActions: 5 },
        candidates: [],
        escalated: [demoUsers[0], demoUsers[1], demoUsers[2], demoUsers[5]],
      },
      {
        id: "3",
        name: "Assalto Loja Central",
        radio: "921",
        memberLimit: 4,
        status: "Vitória",
        createdAt: new Date(Date.now() - 1000 * 60 * 60).toISOString(), // 1 hour ago
        createdBy: { id: "user3", name: "Sgt. Pereira", rank: "Sargento", dailyActions: 10 },
        candidates: [],
        escalated: [demoUsers[0], demoUsers[1]],
        finalResult: "Vitória",
      },
      {
        id: "4",
        name: "Fuga de Prisão",
        radio: "922",
        memberLimit: 10,
        status: "Derrota",
        createdAt: new Date(Date.now() - 1000 * 60 * 90).toISOString(), // 1.5 hours ago
        createdBy: { id: "user4", name: "Lt. Santos", rank: "Tenente", dailyActions: 8 },
        candidates: [],
        escalated: [demoUsers[2], demoUsers[3], demoUsers[4]],
        finalResult: "Derrota",
      },
    ],

    createAction: (data) => {
      const newAction: Action = {
        ...data,
        id: Date.now().toString(),
        status: "Escalação Pendente",
        createdAt: new Date().toISOString(),
        candidates: [],
        escalated: [],
      }

      set((state) => ({
        actions: [newAction, ...state.actions],
      }))

      // Simulate real-time updates - add some candidates after creation
      setTimeout(() => {
        const randomUsers = demoUsers.slice(0, Math.floor(Math.random() * 4) + 2)
        set((state) => ({
          actions: state.actions.map((action) =>
            action.id === newAction.id ? { ...action, candidates: randomUsers } : action,
          ),
        }))
      }, 2000)
    },

    applyToAction: (actionId, user) => {
      set((state) => ({
        actions: state.actions.map((action) =>
          action.id === actionId
            ? {
                ...action,
                candidates: action.candidates.some((c) => c.id === user.id)
                  ? action.candidates
                  : [...action.candidates, user],
              }
            : action,
        ),
      }))
    },

    escalateUser: (actionId, user) => {
      set((state) => ({
        actions: state.actions.map((action) =>
          action.id === actionId
            ? {
                ...action,
                candidates: action.candidates.filter((c) => c.id !== user.id),
                escalated: [...action.escalated, user],
              }
            : action,
        ),
      }))
    },

    removeEscalatedUser: (actionId, userId) => {
      set((state) => ({
        actions: state.actions.map((action) =>
          action.id === actionId
            ? {
                ...action,
                escalated: action.escalated.filter((e) => e.id !== userId),
                candidates: [...action.candidates, ...action.escalated.filter((e) => e.id === userId)],
              }
            : action,
        ),
      }))
    },

    removeCandidate: (actionId, userId) => {
      set((state) => ({
        actions: state.actions.map((action) =>
          action.id === actionId
            ? {
                ...action,
                candidates: action.candidates.filter((c) => c.id !== userId),
              }
            : action,
        ),
      }))
    },

    confirmEscalation: (actionId) => {
      set((state) => ({
        actions: state.actions.map((action) =>
          action.id === actionId ? { ...action, status: "Em Andamento" } : action,
        ),
      }))
    },

    sendNotification: (actionId) => {

    },

    finalizeAction: (actionId, result) => {
      set((state) => ({
        actions: state.actions.map((action) =>
          action.id === actionId
            ? {
                ...action,
                status: result,
                finalResult: result,
              }
            : action,
        ),
      }))
    },

    setCurrentUser: (user) => {
      set({ currentUser: user })
    },
  })),
)

// Simulate real-time updates
setInterval(() => {
  const store = usePoliceStore.getState()
  const activeActions = store.actions.filter((a) => a.status === "Escalação Pendente")

  if (activeActions.length > 0 && Math.random() > 0.7) {
    const randomAction = activeActions[Math.floor(Math.random() * activeActions.length)]
    const randomUser = demoUsers[Math.floor(Math.random() * demoUsers.length)]

    // Sometimes add a new candidate
    if (
      !randomAction.candidates.some((c) => c.id === randomUser.id) &&
      !randomAction.escalated.some((e) => e.id === randomUser.id)
    ) {
      store.applyToAction(randomAction.id, randomUser)
    }
  }
}, 10000) // Every 10 seconds

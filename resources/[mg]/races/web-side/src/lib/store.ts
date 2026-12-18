import { create } from 'zustand'

export interface RaceCategory {
  id: string
  name: string
  icon: string
  description: string
  color: string
  enabled: boolean
  requiredLevel: number
  backgroundImage?: string
}

export interface PlayerProfile {
  user_id: number
  name: string
  avatar: string
  banner: string
  level: number
  exp: number
  totalRaces: number
  wins: number
  podiums: number
  totalDistance: number
  bestLapTime: number
  favoriteCategory: string
  rank: string
  rankIcon: string
  permissions?: {
    canCreate: boolean
    canManage: boolean
    isAdmin: boolean
  }
  raceCoins?: number
}

export interface ActiveRace {
  id: string
  creator: string
  name: string
  category: string
  maxPlayers: number
  currentPlayers: number
  vehicleClass: string
  laps: number
  betAmount: number
  status: 'waiting' | 'starting' | 'active'
  players?: string[]
  checkpoints?: { x: number; y: number; index: number }[]
  rewardAmount?: number
  rewardType?: 'clean' | 'dirty'
}

export interface RaceHistory {
  id?: string
  race_id?: number
  race_number?: number
  name: string
  category: string
  position: number
  totalPlayers: number
  time: number
  prize: number
  expGained?: number
  date: string
}

export interface LeaderboardEntry {
  position: number
  user_id: number
  name: string
  avatar: string
  wins: number
  totalRaces: number
  bestTime: number
  winRate: number
}

interface RaceStore {
  // Visibility
  visible: boolean
  setVisible: (visible: boolean) => void
  
  // Player Data
  playerProfile: PlayerProfile | null
  setPlayerProfile: (profile: PlayerProfile | null) => void
  
  // Categories
  raceCategories: RaceCategory[]
  setRaceCategories: (categories: RaceCategory[]) => void
  
  // Active Races
  activeRaces: ActiveRace[]
  setActiveRaces: (races: ActiveRace[]) => void
  
  // History
  raceHistory: RaceHistory[]
  setRaceHistory: (history: RaceHistory[]) => void
  
  // Leaderboard
  leaderboard: LeaderboardEntry[]
  setLeaderboard: (leaderboard: LeaderboardEntry[]) => void
  
  // UI State
  currentView: 'home' | 'create' | 'profile' | 'history' | 'leaderboard' | 'active-races' | 'manage' | 'shop' | 'scoreboard-test'
  setCurrentView: (view: 'home' | 'create' | 'profile' | 'history' | 'leaderboard' | 'active-races' | 'manage' | 'shop' | 'scoreboard-test') => void
  
  selectedCategory: string | null
  setSelectedCategory: (category: string | null) => void
  
  selectedRace: ActiveRace | null
  setSelectedRace: (race: ActiveRace | null) => void
}

export const useRaceStore = create<RaceStore>((set) => ({
  // Visibility
  visible: false,
  setVisible: (visible) => set({ visible }),
  
  // Player Data
  playerProfile: null,
  setPlayerProfile: (profile) => set({ playerProfile: profile }),
  
  // Categories
  raceCategories: [
    {
      id: 'training',
      name: 'Treino',
      icon: 'Target',
      description: 'Modo prática sem competição',
      color: 'rgba(20, 129, 165, 0.9)',
      enabled: true,
      requiredLevel: 0,
      backgroundImage: 'https://i.postimg.cc/9FnK4mbN/imagem-2024-01-31-120459404-(1).webp' // Imagem de treino/prática
    },
    {
      id: 'explosive',
      name: 'Explosiva',
      icon: 'Flame',
      description: 'Corrida contra o relógio explosiva',
      color: 'rgba(20, 129, 165, 0.9)',
      enabled: true,
      requiredLevel: 0,
      backgroundImage: 'https://i.postimg.cc/ZRzhWbbB/unnamed.jpg' // Imagem de explosão/velocidade
    },
    {
      id: 'ghost',
      name: 'Ghost',
      icon: 'Ghost',
      description: 'Corrida de checkpoints onde veículos dos corredores não colidem entre si',
      color: 'rgba(20, 129, 165, 0.9)',
      enabled: true,
      requiredLevel: 5,
      backgroundImage: 'https://i.postimg.cc/XqFLpWv3/unnamed-(4).jpg' // Imagem de fantasma/transparente
    },
    {
      id: 'time_attack',
      name: 'Contra-Relógio',
      icon: 'Timer',
      description: 'O melhor tempo vence',
      color: 'rgba(20, 129, 165, 0.9)',
      enabled: true,
      requiredLevel: 3,
      backgroundImage: 'https://i.postimg.cc/1tmJC2Mq/unnamed-(2).jpg' // Imagem de cronômetro
    },
    {
      id: 'shop',
      name: 'Loja',
      icon: 'Store',
      description: 'Compre veículos com Race Coins',
      color: 'rgba(20, 129, 165, 0.9)',
      enabled: true,
      requiredLevel: 0
    }
  ],
  setRaceCategories: (categories) => set({ raceCategories: categories }),
  
  // Active Races
  activeRaces: [],
  setActiveRaces: (races) => set({ activeRaces: races }),
  
  // History
  raceHistory: [],
  setRaceHistory: (history) => set({ raceHistory: history }),
  
  // Leaderboard
  leaderboard: [],
  setLeaderboard: (leaderboard) => set({ leaderboard: leaderboard }),
  
  // UI State
  currentView: 'home',
  setCurrentView: (view) => set({ currentView: view }),
  
  selectedCategory: null,
  setSelectedCategory: (category) => set({ selectedCategory: category }),
  
  selectedRace: null,
  setSelectedRace: (race) => set({ selectedRace: race }),
}))


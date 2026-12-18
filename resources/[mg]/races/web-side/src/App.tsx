import { useState, useEffect, useRef } from 'react'
import { useRaceStore } from '@/lib/store'
import { isFiveMEnvironment, fetchNui } from '@/lib/fivem'
import { HomeView } from '@/components/home-view'
import { CreateRacePanel } from '@/components/create-race-panel'
import { ProfilePanel } from '@/components/profile-panel'
import { RaceHistoryPanel } from '@/components/race-history-panel'
import { LeaderboardPanel } from '@/components/leaderboard-panel'
import { ActiveRacesPanel } from '@/components/active-races-panel'
import { ManageRacesPanel } from '@/components/manage-races-panel'
import { ShopView } from '@/components/shop-view'
import { ScoreboardTestView } from '@/components/scoreboard-test-view'
import { RaceCreationHUD } from '@/components/race-creation-hud'
import { RaceCountdown } from '@/components/race-countdown'
import { RaceWaiting } from '@/components/race-waiting'
import { RaceScoreboard } from '@/components/race-scoreboard'
import { RacePositions } from '@/components/race-positions'
import { RaceFinish } from '@/components/race-finish'
import { Blackbars } from '@/components/blackbars'
import { Wifi, Battery, Signal, Flag } from 'lucide-react'
import { HomeIcon, PlusIcon, HistoryIcon, TrophyIcon, UserIcon, SettingsIcon, StoreIcon } from '@/components/icons/race-icons'

function App() {
  const isFiveM = isFiveMEnvironment()
  
  const SHOW_SCOREBOARD_TEST = !isFiveM && window.location.search.includes('scoreboard')
  
  const { 
    currentView, 
    setCurrentView, 
    setPlayerProfile,
    setVisible,
    playerProfile
  } = useRaceStore()
  
  const [localVisible, setLocalVisible] = useState(!isFiveM)
  const [displayVisible, setDisplayVisible] = useState(false)
  const [panelLeaving, setPanelLeaving] = useState(false)
  const [panelEntered, setPanelEntered] = useState(false)
  const [raceCountdown, setRaceCountdown] = useState<number | null>(null)
  const [raceWaiting, setRaceWaiting] = useState<{ timeLeft: number; playersCount?: number; maxPlayers?: number; canLeave?: boolean } | null>(null)
  const [raceScoreboard, setRaceScoreboard] = useState<{
    currentTime: number
    checkpointsPassed: number
    totalCheckpoints: number
    position: number
    totalPlayers: number
    bestLapTime?: number
    currentLap?: number
    totalLaps?: number
    top3?: Array<{ position: number; name: string; checkpoints: number; currentTime: number }>
    isTimeAttack?: boolean
    timeLimit?: number
  } | null>(null)
  const [racePositions, setRacePositions] = useState<{
    top5: Array<{ position: number; name: string; checkpoints?: number; currentTime?: number }>
    currentPlayer: { position: number; name: string } | null
    totalPlayers: number
  } | null>(null)
  const [raceFinish, setRaceFinish] = useState<{
    finishTime: number
    position: number
    eliminated?: boolean
  } | null>(null)
  const raceFinishActiveRef = useRef(false)

  useEffect(() => {
    const handler = (event: MessageEvent) => {
      if (event.data.action === 'setVisible') {
        setLocalVisible(!!event.data.payload)
        setVisible(!!event.data.payload)
      }
    }
    window.addEventListener('message', handler)
    return () => window.removeEventListener('message', handler)
  }, [setVisible])

  useEffect(() => {
    if (localVisible) {
      setDisplayVisible(true)
      setPanelLeaving(false)
      const raf = requestAnimationFrame(() => {
        setPanelEntered(true)
      })
      return () => cancelAnimationFrame(raf)
    } else {
      setPanelLeaving(true)
      const t = setTimeout(() => {
        setDisplayVisible(false)
        setPanelEntered(false)
      }, 300)
      return () => clearTimeout(t)
    }
  }, [localVisible])

  useEffect(() => {
    const handler = (event: MessageEvent) => {
      if (event.data.action === 'showRaceCountdown') {
        setRaceWaiting(null)
      } else if (event.data.action === 'showRaceWaiting') {
        setRaceWaiting({
          timeLeft: event.data.timeLeft || 15,
          playersCount: event.data.playersCount,
          maxPlayers: event.data.maxPlayers,
          canLeave: event.data.canLeave !== false
        })
      } else if (event.data.action === 'hideRaceWaiting') {
        setRaceWaiting(null)
      } else if (event.data.action === 'showRaceScoreboard') {
        const initialData = {
          currentTime: 0,
          checkpointsPassed: 0,
          totalCheckpoints: event.data.raceData?.totalCheckpoints || 0,
          position: 1,
          totalPlayers: 1,
          currentLap: 1,
          totalLaps: event.data.raceData?.totalLaps || 1,
          isTimeAttack: false,
          timeLimit: undefined
        }
        setRaceScoreboard(initialData)
      } else if (event.data.action === 'hideRaceScoreboard') {
        setRaceScoreboard(null)
        setRacePositions(null)
      } else if (event.data.action === 'updateRaceScoreboard') {
        if (raceFinishActiveRef.current) return
        setRaceScoreboard(prev => {
          if (!prev) return null
          
          const data = event.data.data || {}
          return {
            ...prev,
            currentTime: typeof data.currentTime === 'number' ? data.currentTime : prev.currentTime,
            checkpointsPassed: typeof data.checkpointsPassed === 'number' ? data.checkpointsPassed : prev.checkpointsPassed,
            totalCheckpoints: typeof data.totalCheckpoints === 'number' ? data.totalCheckpoints : prev.totalCheckpoints,
            position: typeof data.position === 'number' ? data.position : prev.position,
            totalPlayers: typeof data.totalPlayers === 'number' ? data.totalPlayers : prev.totalPlayers,
            bestLapTime: typeof data.bestLapTime === 'number' ? data.bestLapTime : prev.bestLapTime,
            currentLap: typeof data.currentLap === 'number' ? data.currentLap : prev.currentLap,
            totalLaps: typeof data.totalLaps === 'number' ? data.totalLaps : prev.totalLaps,
            isTimeAttack: typeof data.isTimeAttack === 'boolean' ? data.isTimeAttack : prev.isTimeAttack,
            timeLimit: typeof data.timeLimit === 'number' ? data.timeLimit : prev.timeLimit
          }
        })
      } else if (event.data.action === 'updateRaceTop3') {
        if (raceFinishActiveRef.current) return
        setRaceScoreboard(prev => {
          if (!prev) return null
          return {
            ...prev,
            top3: event.data.top3 || []
          }
        })
      } else if (event.data.action === 'updateRacePositions') {
        if (raceFinishActiveRef.current) return
        setRacePositions({
          top5: event.data.top5 || [],
          currentPlayer: event.data.currentPlayer || null,
          totalPlayers: event.data.totalPlayers || 0
        })
      } else if (event.data.action === 'hideRacePositions') {
        setRacePositions(null)
      } else if (event.data.action === 'showRaceFinish') {
        raceFinishActiveRef.current = true
        setRaceScoreboard(null)
        setRacePositions(null)
        setRaceFinish({
          finishTime: event.data.finishTime || 0,
          position: event.data.position || 1,
          eliminated: event.data.eliminated || false
        })
      }
    }
    window.addEventListener('message', handler)
    return () => window.removeEventListener('message', handler)
  }, [])
  
  useEffect(() => {
    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.key === 'Escape' && localVisible) {
        event.preventDefault()
        event.stopPropagation()
        
        if (currentView !== 'home') {
          setCurrentView('home')
          return
        }
        
        fetchNui('closeNUI').then(() => {})
      }
    }

    if (localVisible) {
      document.addEventListener('keydown', handleKeyDown, { passive: false })
    }

    return () => {
      document.removeEventListener('keydown', handleKeyDown)
    }
  }, [localVisible, currentView, setCurrentView])
  
  useEffect(() => {
    if (localVisible) {
      const loadPlayerData = async () => {
        const result = await fetchNui('getPlayerData')
        if (result?.success && result.data) {
          setPlayerProfile(result.data)
        } else {
          setPlayerProfile({
            user_id: 1,
            name: 'Piloto Soul',
            avatar: 'https://i.imgur.com/default-avatar.png',
            banner: 'default',
            level: 15,
            exp: 3750,
            totalRaces: 47,
            wins: 12,
            podiums: 28,
            totalDistance: 125000,
            bestLapTime: 98.5,
            favoriteCategory: 'explosive',
            rank: 'Profissional',
            rankIcon: '🏆'
          })
          
          useRaceStore.setState({
            activeRaces: [
              {
                id: '1',
                creator: 'SpeedKing',
                name: 'Corrida Explosiva Downtown',
                category: 'explosive',
                maxPlayers: 8,
                currentPlayers: 5,
                vehicleClass: 'Super Esportivos',
                laps: 3,
                betAmount: 0,
                status: 'waiting',
                players: ['SpeedKing', 'TurboRacer', 'NitroX', 'FastLane', 'DriftMaster'],
                checkpoints: [
                  { x: -248.21, y: -2030.43, index: 0 },
                  { x: -362.18, y: -131.85, index: 1 },
                  { x: 120.5, y: -1290.2, index: 2 },
                  { x: -1034.97, y: -2735.61, index: 3 }
                ]
              },
              {
                id: '2',
                creator: 'GhostRider',
                name: 'Ghost Race - Vinewood Hills',
                category: 'ghost',
                maxPlayers: 12,
                currentPlayers: 8,
                vehicleClass: 'Esportivos',
                laps: 2,
                betAmount: 0,
                status: 'waiting',
                players: ['GhostRider', 'Phantom', 'ShadowRun', 'EclipseRacer', 'NightDrive', 'DarkSpeed', 'Specter', 'VoidRun'],
                checkpoints: [
                  { x: 750.2, y: 1280.5, index: 0 },
                  { x: 1200.8, y: 850.3, index: 1 },
                  { x: 950.4, y: 350.7, index: 2 }
                ]
              },
              {
                id: '3',
                creator: 'BetMaster',
                name: 'Corrida Apostada - Porto',
                category: 'bet',
                maxPlayers: 6,
                currentPlayers: 4,
                vehicleClass: 'Muscle',
                laps: 5,
                betAmount: 0,
                status: 'starting',
                players: ['BetMaster', 'MoneyRacer', 'HighStakes', 'AllInRacer'],
                checkpoints: [
                  { x: -1500.5, y: -2800.2, index: 0 },
                  { x: -800.3, y: -2400.8, index: 1 },
                  { x: -400.7, y: -1900.4, index: 2 },
                  { x: -100.2, y: -1500.9, index: 3 },
                  { x: 300.6, y: -2100.3, index: 4 }
                ]
              }
            ],
            raceHistory: [
              {
                id: 'h1',
                name: 'Checkpoint Classic - Circuito Centro',
                category: 'training',
                position: 1,
                totalPlayers: 12,
                time: 156.78,
                prize: 5000,
                expGained: 100,
                date: '03/11/2025'
              },
              {
                id: 'h2',
                name: 'Corrida Contra-Relógio Aeroporto',
                category: 'time_attack',
                position: 3,
                totalPlayers: 8,
                time: 203.45,
                prize: 1500,
                expGained: 50,
                date: '02/11/2025'
              },
              {
                id: 'h3',
                name: 'Off-Road Extreme - Monte Chiliad',
                category: 'offroad',
                position: 2,
                totalPlayers: 10,
                time: 287.92,
                prize: 3000,
                expGained: 75,
                date: '01/11/2025'
              },
              {
                id: 'h4',
                name: 'Eliminação Total - Highway',
                category: 'elimination',
                position: 5,
                totalPlayers: 16,
                time: 189.23,
                prize: 500,
                expGained: 25,
                date: '31/10/2025'
              },
              {
                id: 'h5',
                name: 'Corrida Apostada - Docks',
                category: 'bet',
                position: 1,
                totalPlayers: 6,
                time: 145.67,
                prize: 7500,
                expGained: 150,
                date: '30/10/2025'
              }
            ],
            leaderboard: [
              {
                position: 1,
                user_id: 42,
                name: 'SpeedDemon',
                avatar: 'https://ui-avatars.com/api/?name=SpeedDemon&background=56c4f2&color=fff&size=128',
                wins: 89,
                totalRaces: 156,
                bestTime: 142.34,
                winRate: 57.1
              },
              {
                position: 2,
                user_id: 13,
                name: 'NitroQueen',
                avatar: 'https://ui-avatars.com/api/?name=NitroQueen&background=56c4f2&color=fff&size=128',
                wins: 76,
                totalRaces: 143,
                bestTime: 145.89,
                winRate: 53.1
              },
              {
                position: 3,
                user_id: 88,
                name: 'TurboLegend',
                avatar: 'https://ui-avatars.com/api/?name=TurboLegend&background=56c4f2&color=fff&size=128',
                wins: 68,
                totalRaces: 134,
                bestTime: 148.23,
                winRate: 50.7
              },
              {
                position: 4,
                user_id: 1,
                name: 'Piloto Soul',
                avatar: 'https://ui-avatars.com/api/?name=Piloto&background=56c4f2&color=fff&size=128',
                wins: 12,
                totalRaces: 47,
                bestTime: 156.78,
                winRate: 25.5
              },
              {
                position: 5,
                user_id: 27,
                name: 'DriftMaster',
                avatar: 'https://ui-avatars.com/api/?name=DriftMaster&background=56c4f2&color=fff&size=128',
                wins: 54,
                totalRaces: 118,
                bestTime: 151.45,
                winRate: 45.8
              },
              {
                position: 6,
                user_id: 99,
                name: 'GhostRacer',
                avatar: 'https://ui-avatars.com/api/?name=GhostRacer&background=56c4f2&color=fff&size=128',
                wins: 48,
                totalRaces: 102,
                bestTime: 153.67,
                winRate: 47.1
              },
              {
                position: 7,
                user_id: 55,
                name: 'FastFury',
                avatar: 'https://ui-avatars.com/api/?name=FastFury&background=56c4f2&color=fff&size=128',
                wins: 41,
                totalRaces: 95,
                bestTime: 159.12,
                winRate: 43.2
              },
              {
                position: 8,
                user_id: 73,
                name: 'RaceKing',
                avatar: 'https://ui-avatars.com/api/?name=RaceKing&background=56c4f2&color=fff&size=128',
                wins: 38,
                totalRaces: 89,
                bestTime: 161.89,
                winRate: 42.7
              }
            ]
          })
        }
      }
      loadPlayerData()
    }
  }, [localVisible, setPlayerProfile])

  const currentTime = new Date().toLocaleTimeString("pt-BR", {
    hour: "2-digit",
    minute: "2-digit",
  })

  const renderView = () => {
    switch (currentView) {
      case 'home':
        return <HomeView />
      case 'create':
        return <CreateRacePanel />
      case 'profile':
        return <ProfilePanel />
      case 'history':
        return <RaceHistoryPanel />
      case 'leaderboard':
        return <LeaderboardPanel />
      case 'active-races':
        return <ActiveRacesPanel />
      case 'manage':
        return <ManageRacesPanel />
      case 'shop':
        return <ShopView />
      case 'scoreboard-test':
        return <ScoreboardTestView />
      default:
        return <HomeView />
    }
  }

  if (currentView === 'scoreboard-test' || SHOW_SCOREBOARD_TEST) {
    return <ScoreboardTestView />
  }

  const slidePanelClass = [
    'slide-panel',
    panelLeaving ? 'slide-panel-leave' : panelEntered ? 'slide-panel-enter-to' : 'slide-panel-enter-from',
  ].join(' ')

  return (
    <>
      <RaceCreationHUD />
      {displayVisible && (
        <div className="min-h-screen flex items-center justify-center font-geist" style={{ background: 'transparent' }}>
          <div className={`relative font-geist ${slidePanelClass}`}>
            <div
              className="w-[900px] h-[650px] p-6 font-geist relative overflow-hidden"
              style={{
                background: "linear-gradient(165deg, rgba(18, 22, 30, 0.97) 0%, rgba(12, 15, 22, 0.98) 100%)",
                border: "1px solid rgba(20, 129, 165, 0.35)",
                borderRadius: "16px",
                outline: "none",
                boxShadow: "0 0 0 1px rgba(20, 129, 165, 0.2), 0 25px 50px -12px rgba(0,0,0,0.5), inset 0 1px 0 rgba(255,255,255,0.03)",
              }}
            >
              <div className="absolute top-0 left-0 w-32 h-32 opacity-15" style={{
                background: 'radial-gradient(circle at top left, rgba(20, 129, 165, 0.35) 0%, transparent 70%)'
              }} />
              <div className="absolute bottom-0 right-0 w-32 h-32 opacity-15" style={{
                background: 'radial-gradient(circle at bottom right, rgba(20, 129, 165, 0.35) 0%, transparent 70%)'
              }} />

              <div className="relative z-10 flex items-center justify-between mb-5">
                <div className="flex items-center gap-3">
                  <div 
                    className="w-10 h-10 rounded-xl flex items-center justify-center relative overflow-hidden"
                    style={{
                      background: 'linear-gradient(135deg, rgba(20, 129, 165, 0.25) 0%, rgba(20, 129, 165, 0.08) 100%)',
                      border: '1px solid rgba(20, 129, 165, 0.35)',
                    }}
                  >
                    <Flag className="w-5 h-5 relative z-10" style={{ color: '#7dd3fc' }} />
                    <div className="absolute inset-0 opacity-30" style={{ background: 'linear-gradient(to bottom right, transparent, rgba(20, 129, 165, 0.1))' }} />
                  </div>
                  <div>
                    <div className="flex items-center gap-2">
                      <span className="font-bold text-sm tracking-wide" style={{ color: '#7dd3fc' }}>Soul Racing</span>
                      <div className="w-1.5 h-1.5 rounded-full animate-pulse" style={{ backgroundColor: '#1481a5' }} />
                    </div>
                    <div className="flex items-center gap-2 text-[10px] mt-0.5" style={{ color: '#94a3b8' }}>
                      <Wifi className="w-3 h-3" />
                      <Signal className="w-3 h-3" />
                      <Battery className="w-3 h-3" />
                      <span className="font-mono ml-1">{currentTime}</span>
                    </div>
                    {playerProfile?.raceCoins !== undefined && (
                      <div
                        className="flex items-center gap-1 mt-1 px-2 py-0.5 rounded-md text-[10px] font-medium w-fit"
                        style={{
                          backgroundColor: 'rgba(20, 129, 165, 0.15)',
                          border: '1px solid rgba(20, 129, 165, 0.3)',
                          color: '#7dd3fc',
                        }}
                      >
                        <StoreIcon className="w-3 h-3" />
                        <span>{playerProfile.raceCoins} Race Coins</span>
                      </div>
                    )}
                  </div>
                </div>

                <div 
                  className="flex items-center gap-1 p-1.5 rounded-2xl"
                  style={{
                    backgroundColor: "rgba(10, 12, 18, 0.5)",
                    border: "1px solid rgba(20, 129, 165, 0.2)",
                  }}
                >
                  <button
                    onClick={() => setCurrentView('home')}
                    className="px-4 py-2 rounded-xl flex items-center gap-2 transition-all duration-200"
                    style={{
                      backgroundColor: currentView === 'home' ? 'rgba(20, 129, 165, 0.15)' : 'transparent',
                      border: currentView === 'home' ? '1px solid rgba(20, 129, 165, 0.35)' : '1px solid transparent',
                      color: currentView === 'home' ? '#7dd3fc' : 'rgba(255,255,255,0.7)',
                    }}
                  >
                    <HomeIcon className="w-4 h-4" />
                    <span className="text-[11px] font-medium">Início</span>
                  </button>
                  
                  <button
                    onClick={() => setCurrentView('history')}
                    className="px-4 py-2 rounded-xl flex items-center gap-2 transition-all duration-200"
                    style={{
                      backgroundColor: currentView === 'history' ? 'rgba(20, 129, 165, 0.15)' : 'transparent',
                      border: currentView === 'history' ? '1px solid rgba(20, 129, 165, 0.35)' : '1px solid transparent',
                      color: currentView === 'history' ? '#7dd3fc' : 'rgba(255,255,255,0.7)',
                    }}
                  >
                    <HistoryIcon className="w-4 h-4" />
                    <span className="text-[11px] font-medium">Histórico</span>
                  </button>
                  
                  <button
                    onClick={() => setCurrentView('leaderboard')}
                    className="px-4 py-2 rounded-xl flex items-center gap-2 transition-all duration-200"
                    style={{
                      backgroundColor: currentView === 'leaderboard' ? 'rgba(20, 129, 165, 0.15)' : 'transparent',
                      border: currentView === 'leaderboard' ? '1px solid rgba(20, 129, 165, 0.35)' : '1px solid transparent',
                      color: currentView === 'leaderboard' ? '#7dd3fc' : 'rgba(255,255,255,0.7)',
                    }}
                  >
                    <TrophyIcon className="w-4 h-4" />
                    <span className="text-[11px] font-medium">Ranking</span>
                  </button>
                  
                  <button
                    onClick={() => setCurrentView('shop')}
                    className="px-4 py-2 rounded-xl flex items-center gap-2 transition-all duration-200"
                    style={{
                      backgroundColor: currentView === 'shop' ? 'rgba(20, 129, 165, 0.15)' : 'transparent',
                      border: currentView === 'shop' ? '1px solid rgba(20, 129, 165, 0.35)' : '1px solid transparent',
                      color: currentView === 'shop' ? '#7dd3fc' : 'rgba(255,255,255,0.7)',
                    }}
                  >
                    <StoreIcon className="w-4 h-4" />
                    <span className="text-[11px] font-medium">Loja</span>
                  </button>
                  <button
                    onClick={() => setCurrentView('profile')}
                    className="px-4 py-2 rounded-xl flex items-center gap-2 transition-all duration-200"
                    style={{
                      backgroundColor: currentView === 'profile' ? 'rgba(20, 129, 165, 0.15)' : 'transparent',
                      border: currentView === 'profile' ? '1px solid rgba(20, 129, 165, 0.35)' : '1px solid transparent',
                      color: currentView === 'profile' ? '#7dd3fc' : 'rgba(255,255,255,0.7)',
                    }}
                  >
                    <UserIcon className="w-4 h-4" />
                    <span className="text-[11px] font-medium">Perfil</span>
                  </button>
                </div>
                <div className="flex items-center gap-2">
                  {playerProfile?.permissions?.canCreate !== false && (
                    <button
                      onClick={() => setCurrentView('create')}
                      className="px-4 py-2 rounded-xl flex items-center gap-2 transition-all duration-200"
                      style={{
                        background: currentView === 'create' 
                          ? 'linear-gradient(135deg, rgba(20, 129, 165, 0.3) 0%, rgba(20, 129, 165, 0.15) 100%)'
                          : 'rgba(20, 129, 165, 0.12)',
                        border: '1px solid rgba(20, 129, 165, 0.3)',
                        color: '#7dd3fc',
                      }}
                    >
                      <PlusIcon className="w-4 h-4" />
                      <span className="text-[11px] font-medium">Criar</span>
                    </button>
                  )}
                  
                  {playerProfile?.permissions?.canManage !== false && (
                    <button
                      onClick={() => setCurrentView('manage')}
                      className="w-9 h-9 rounded-xl flex items-center justify-center transition-all duration-200"
                      style={{
                        backgroundColor: currentView === 'manage' ? 'rgba(20, 129, 165, 0.2)' : 'rgba(10, 12, 18, 0.5)',
                        border: '1px solid rgba(20, 129, 165, 0.3)',
                        color: '#7dd3fc',
                      }}
                    >
                      <SettingsIcon className="w-4 h-4" />
                    </button>
                  )}
                </div>
              </div>

              <div 
                className="relative z-10 h-[calc(100%-120px)] rounded-xl overflow-hidden"
                style={{
                  background: 'rgba(8, 12, 20, 0.6)',
                  border: '1px solid rgba(20, 129, 165, 0.15)',
                  boxShadow: 'inset 0 2px 10px rgba(0, 0, 0, 0.25)',
                }}
              >
                <div className="h-full p-5 overflow-y-auto custom-scrollbar">
                  <div key={currentView} className="h-full view-transition-enter">
                    {renderView()}
                  </div>
                </div>
              </div>

              <div className="relative z-10 mt-4 flex items-center justify-between">
                <div className="flex items-center gap-2 text-[10px]" style={{ color: '#94a3b8' }}>
                  <div className="w-1 h-1 rounded-full" style={{ backgroundColor: '#1481a5' }} />
                  <span>Sistema de Corridas v2.0</span>
                </div>
                <div className="text-[10px]" style={{ color: '#94a3b8' }}>
                  <kbd className="px-2 py-0.5 rounded-lg font-mono" style={{ backgroundColor: 'rgba(0,0,0,0.3)', color: '#7dd3fc', border: '1px solid rgba(20, 129, 165, 0.3)' }}>ESC</kbd>
                  <span className="ml-2">{currentView !== 'home' ? 'Voltar' : 'Fechar'}</span>
                </div>
              </div>
            </div>
          </div>
        </div>
      )}

      {raceCountdown !== null && (
        <RaceCountdown 
          countdown={raceCountdown}
          onComplete={() => setRaceCountdown(null)}
        />
      )}

      <Blackbars show={!!raceWaiting} />

      {raceWaiting && (
        <div className="overlay-enter">
          <RaceWaiting 
            timeLeft={raceWaiting.timeLeft}
            playersCount={raceWaiting.playersCount}
            maxPlayers={raceWaiting.maxPlayers}
            canLeave={raceWaiting.canLeave}
          />
        </div>
      )}

      {raceScoreboard && (
        <div className="overlay-enter">
          <RaceScoreboard
            currentTime={raceScoreboard.currentTime}
            checkpointsPassed={raceScoreboard.checkpointsPassed}
            totalCheckpoints={raceScoreboard.totalCheckpoints}
            position={raceScoreboard.position}
            totalPlayers={raceScoreboard.totalPlayers}
            bestLapTime={raceScoreboard.bestLapTime}
            currentLap={raceScoreboard.currentLap}
            totalLaps={raceScoreboard.totalLaps}
            top3={raceScoreboard.top3}
            isTimeAttack={raceScoreboard.isTimeAttack}
            timeLimit={raceScoreboard.timeLimit}
          />
        </div>
      )}

      {racePositions && (
        <div className="overlay-enter">
          <RacePositions
            top5={racePositions.top5}
            currentPlayer={racePositions.currentPlayer}
            totalPlayers={racePositions.totalPlayers}
          />
        </div>
      )}

      {raceFinish && (
        <div className="overlay-enter">
          <RaceFinish
            finishTime={raceFinish.finishTime}
            position={raceFinish.position}
            eliminated={raceFinish.eliminated}
            onClose={() => { raceFinishActiveRef.current = false; setRaceFinish(null) }}
          />
        </div>
      )}
    </>
  )
}

export default App


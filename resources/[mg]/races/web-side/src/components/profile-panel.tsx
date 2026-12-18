import { useState, useEffect } from 'react'
import { useRaceStore } from '@/lib/store'
import { fetchNui } from '@/lib/fivem'
import { Button } from './ui/button'
import { Input } from './ui/input'
import { ArrowLeftIcon, TrophyIcon, TargetIcon, TrendingUpIcon, AwardIcon } from './icons/race-icons'

export function ProfilePanel() {
  const { setCurrentView, playerProfile, setPlayerProfile } = useRaceStore()
  const [isEditing, setIsEditing] = useState(false)
  const [editName, setEditName] = useState(playerProfile?.name || '')
  const [editAvatar, setEditAvatar] = useState(playerProfile?.avatar || '')

  useEffect(() => {
    const loadProfile = async () => {
      const result = await fetchNui('getPlayerData')
      if (result?.success && result.data) {
        setPlayerProfile(result.data)
        setEditName(result.data.name || '')
        setEditAvatar(result.data.avatar || '')
      }
    }
    loadProfile()
  }, [setPlayerProfile])
  
  const handleSaveProfile = async () => {
    const result = await fetchNui('updateProfile', {
      name: editName,
      avatar: editAvatar
    })
    
    if (result?.success) {
      if (playerProfile) {
        setPlayerProfile({
          ...playerProfile,
          name: editName,
          avatar: editAvatar
        })
      }
      setIsEditing(false)
    }
  }

  const winRate = playerProfile && playerProfile.totalRaces > 0 
    ? ((playerProfile.wins / playerProfile.totalRaces) * 100).toFixed(1)
    : '0.0'
  
  return (
    <div className="h-full flex flex-col">
      <div className="flex items-center justify-between mb-6">
        <div className="flex items-center gap-3">
          <Button
            size="sm"
            variant="ghost"
            onClick={() => setCurrentView('home')}
            className="!p-2 !rounded-xl"
          >
            <ArrowLeftIcon className="w-5 h-5 text-white" />
          </Button>
          <h2 className="text-white font-bold text-xl tracking-wide">Perfil do Piloto</h2>
        </div>
        <div className="css-hover-grow">
          <Button
            size="sm"
            variant={isEditing ? 'default' : 'outline'}
            onClick={() => {
              if (isEditing) {
                handleSaveProfile()
              } else {
                setIsEditing(true)
              }
            }}
          >
            {isEditing ? 'Salvar' : 'Editar'}
          </Button>
        </div>
      </div>
      
      <div className="flex-1 overflow-y-auto custom-scrollbar pr-2">
        <div className="space-y-6">
          <div
            className="relative overflow-hidden rounded-2xl animate-css-rise"
            style={{
              background: 'linear-gradient(135deg, rgba(86, 196, 242, 0.15) 0%, rgba(20, 30, 50, 0.8) 50%, rgba(15, 25, 40, 0.9) 100%)',
              border: '2px solid rgba(86, 196, 242, 0.25)',
              minHeight: '200px',
            }}
          >
            <div className="absolute inset-0 opacity-30">
              <div 
                className="absolute top-0 right-0 w-64 h-64 rounded-full blur-3xl"
                style={{ background: 'radial-gradient(circle, rgba(86, 196, 242, 0.4) 0%, transparent 70%)' }}
              />
            </div>

            <div className="relative z-10 p-8 flex flex-col items-center">
              <div className="relative mb-4 animate-css-scale" style={{ animationDelay: '0.2s' }}>
                <img
                  src={playerProfile?.avatar || 'https://ui-avatars.com/api/?name=Piloto&background=56c4f2&color=fff&size=128'}
                  alt="Avatar"
                  className="w-32 h-32 rounded-2xl object-cover css-hover-grow"
                  style={{ 
                    border: '4px solid rgba(86, 196, 242, 0.6)',
                    boxShadow: '0 8px 32px rgba(86, 196, 242, 0.4), inset 0 0 20px rgba(86, 196, 242, 0.1)',
                  }}
                />
                <div 
                  className="absolute -bottom-2 -right-2 w-10 h-10 rounded-xl flex items-center justify-center"
                  style={{
                    background: 'linear-gradient(135deg, rgba(86, 196, 242, 0.95) 0%, rgba(70, 160, 200, 0.95) 100%)',
                    border: '3px solid rgba(15, 15, 25, 1)',
                    boxShadow: '0 4px 12px rgba(86, 196, 242, 0.5)',
                  }}
                >
                  <TrophyIcon className="w-5 h-5 text-white" />
                </div>
              </div>

              {isEditing ? (
                <div key="editing" className="w-full max-w-md space-y-3 animate-css-rise">
                  <Input
                    value={editName}
                    onChange={(e) => setEditName(e.target.value)}
                    placeholder="Nome do piloto"
                    className="text-center"
                  />
                  <Input
                    value={editAvatar}
                    onChange={(e) => setEditAvatar(e.target.value)}
                    placeholder="URL da foto (opcional)"
                    className="text-center"
                  />
                </div>
              ) : (
                <div key="display" className="text-center animate-css-rise">
                  <h3 className="text-white font-bold text-2xl tracking-wide">
                    {playerProfile?.name || 'Piloto'}
                  </h3>
                </div>
              )}
            </div>
          </div>

          <div className="grid grid-cols-2 gap-4">
            <div
              className="relative overflow-hidden rounded-xl p-3 animate-css-slide-left"
              style={{
                background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                border: '2px solid rgba(86, 196, 242, 0.3)',
                animationDelay: '0.3s',
              }}
            >
              <div className="flex items-start justify-between mb-2">
                <div>
                  <p className="text-gray-400 text-[10px] uppercase tracking-wider mb-0.5">Total de Corridas</p>
                  <p className="text-2xl font-bold text-white">{playerProfile?.totalRaces || 0}</p>
                </div>
                <TargetIcon className="w-6 h-6" style={{ color: 'rgba(86, 196, 242, 0.8)' }} />
              </div>
              <div className="h-1 rounded-full overflow-hidden" style={{ backgroundColor: 'rgba(86, 196, 242, 0.1)' }}>
                <div
                  className="h-full rounded-full animate-css-width"
                  style={{ backgroundColor: 'rgba(86, 196, 242, 0.8)', width: '100%', animationDelay: '0.5s' }}
                />
              </div>
            </div>

            <div
              className="relative overflow-hidden rounded-xl p-3 animate-css-slide-right"
              style={{
                background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                border: '2px solid rgba(86, 196, 242, 0.3)',
                animationDelay: '0.35s',
              }}
            >
              <div className="flex items-start justify-between mb-2">
                <div>
                  <p className="text-gray-400 text-[10px] uppercase tracking-wider mb-0.5">Vitórias</p>
                  <p className="text-2xl font-bold text-white">{playerProfile?.wins || 0}</p>
                </div>
                <TrophyIcon className="w-6 h-6" style={{ color: 'rgba(86, 196, 242, 0.8)' }} />
              </div>
              <div className="h-1 rounded-full overflow-hidden" style={{ backgroundColor: 'rgba(86, 196, 242, 0.1)' }}>
                <div
                  className="h-full rounded-full animate-css-width"
                  style={{
                    backgroundColor: 'rgba(86, 196, 242, 0.8)',
                    width: `${playerProfile && playerProfile.totalRaces > 0 ? (playerProfile.wins / playerProfile.totalRaces) * 100 : 0}%`,
                    animationDelay: '0.55s',
                  }}
                />
              </div>
            </div>

            <div
              className="relative overflow-hidden rounded-xl p-3 animate-css-slide-left"
              style={{
                background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                border: '2px solid rgba(86, 196, 242, 0.3)',
                animationDelay: '0.4s',
              }}
            >
              <div className="flex items-start justify-between mb-2">
                <div>
                  <p className="text-gray-400 text-[10px] uppercase tracking-wider mb-0.5">Pódios</p>
                  <p className="text-2xl font-bold text-white">{playerProfile?.podiums || 0}</p>
                </div>
                <TrendingUpIcon className="w-6 h-6" style={{ color: 'rgba(86, 196, 242, 0.8)' }} />
              </div>
              <div className="h-1 rounded-full overflow-hidden" style={{ backgroundColor: 'rgba(86, 196, 242, 0.1)' }}>
                <div
                  className="h-full rounded-full animate-css-width"
                  style={{
                    backgroundColor: 'rgba(86, 196, 242, 0.8)',
                    width: `${playerProfile && playerProfile.totalRaces > 0 ? (playerProfile.podiums / playerProfile.totalRaces) * 100 : 0}%`,
                    animationDelay: '0.6s',
                  }}
                />
              </div>
            </div>

            <div
              className="relative overflow-hidden rounded-xl p-3 animate-css-slide-right"
              style={{
                background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                border: '2px solid rgba(86, 196, 242, 0.3)',
                animationDelay: '0.45s',
              }}
            >
              <div className="flex items-start justify-between mb-2">
                <div>
                  <p className="text-gray-400 text-[10px] uppercase tracking-wider mb-0.5">Taxa de Vitória</p>
                  <p className="text-2xl font-bold text-white">{winRate}%</p>
                </div>
                <AwardIcon className="w-6 h-6" style={{ color: 'rgba(86, 196, 242, 0.8)' }} />
              </div>
              <div className="h-1 rounded-full overflow-hidden" style={{ backgroundColor: 'rgba(86, 196, 242, 0.1)' }}>
                <div
                  className="h-full rounded-full animate-css-width"
                  style={{ backgroundColor: 'rgba(86, 196, 242, 0.8)', width: `${winRate}%`, animationDelay: '0.65s' }}
                />
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  )
}


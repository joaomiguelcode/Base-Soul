import { useEffect, useState } from 'react'
import { createPortal } from 'react-dom'
import { useRaceStore } from '@/lib/store'
import { fetchNui } from '@/lib/fivem'
import { Button } from './ui/button'
import { ArrowLeftIcon, StoreIcon, CarIcon } from './icons/race-icons'

export interface ShopVehicle {
  displayName: string
  spawn: string
  raceCoins: number
  permanent: boolean
  durationSeconds?: number
  image?: string
}

function formatDuration(seconds: number): string {
  const days = Math.floor(seconds / 86400)
  if (days >= 1) return `${days} dia${days !== 1 ? 's' : ''}`
  const hours = Math.floor(seconds / 3600)
  if (hours >= 1) return `${hours}h`
  const mins = Math.floor(seconds / 60)
  return `${mins} min`
}

export function ShopView() {
  const { setCurrentView, playerProfile, setPlayerProfile } = useRaceStore()
  const [vehicles, setVehicles] = useState<ShopVehicle[]>([])
  const [loading, setLoading] = useState(true)
  const [buyingIndex, setBuyingIndex] = useState<number | null>(null)
  const [confirmVehicle, setConfirmVehicle] = useState<ShopVehicle | null>(null)
  const [confirmIndex, setConfirmIndex] = useState<number | null>(null)

  useEffect(() => {
    const load = async () => {
      const result = await fetchNui<{ success: boolean; vehicles?: ShopVehicle[] }>('getShopVehicles')
      if (result?.success && result.vehicles) {
        setVehicles(result.vehicles)
      }
      setLoading(false)
    }
    load()
  }, [])

  const raceCoins = playerProfile?.raceCoins ?? 0

  const handleBuy = async (index: number) => {
    setBuyingIndex(index)
    const result = await fetchNui<{ success: boolean; message?: string; raceCoins?: number }>('buyShopVehicle', { index: index + 1 })
    setBuyingIndex(null)
    setConfirmVehicle(null)
    setConfirmIndex(null)
    if (result?.success && typeof result.raceCoins === 'number') {
      const current = useRaceStore.getState().playerProfile
      if (current) {
        setPlayerProfile({ ...current, raceCoins: result.raceCoins })
      }
    }
  }

  const openConfirmModal = (vehicle: ShopVehicle, index: number) => {
    setConfirmVehicle(vehicle)
    setConfirmIndex(index)
  }

  const closeConfirmModal = () => {
    setConfirmVehicle(null)
    setConfirmIndex(null)
  }

  return (
    <div className="h-full flex flex-col">
      <div className="flex items-center justify-between mb-4">
        <div className="flex items-center gap-2">
          <Button
            size="sm"
            variant="ghost"
            onClick={() => setCurrentView('home')}
            className="px-2"
          >
            <ArrowLeftIcon className="w-4 h-4 text-white" />
          </Button>
          <h2 className="font-bold text-base" style={{ color: '#7dd3fc' }}>Loja</h2>
        </div>
        <div
          className="flex items-center gap-2 px-3 py-2 rounded-xl text-sm font-medium"
          style={{
            backgroundColor: 'rgba(20, 129, 165, 0.15)',
            border: '1px solid rgba(20, 129, 165, 0.35)',
            color: '#7dd3fc',
          }}
        >
          <StoreIcon className="w-4 h-4" />
          <span>{raceCoins} Race Coins</span>
        </div>
      </div>

      <div className="relative h-px mb-4">
        <div
          className="absolute inset-0"
          style={{
            background: 'linear-gradient(90deg, transparent 0%, rgba(20, 129, 165, 0.35) 50%, transparent 100%)',
          }}
        />
      </div>

      <div className="flex-1 overflow-y-auto custom-scrollbar pr-2">
        {loading ? (
          <div className="flex items-center justify-center py-12 text-gray-400 text-sm">Carregando...</div>
        ) : vehicles.length === 0 ? (
          <div className="flex flex-col items-center justify-center py-12 text-gray-400 text-sm">
            <CarIcon className="w-12 h-12 mb-3 opacity-50" />
            <p>Nenhum veículo disponível na loja.</p>
          </div>
        ) : (
          <div className="grid grid-cols-3 gap-2">
            {vehicles.map((vehicle, index) => (
              <div
                key={`${vehicle.spawn}-${index}`}
                className="rounded-xl flex flex-col p-2 animate-css-rise"
                style={{
                  background: 'linear-gradient(145deg, rgba(20, 129, 165, 0.1) 0%, rgba(8, 12, 20, 0.95) 100%)',
                  border: '1px solid rgba(20, 129, 165, 0.25)',
                  animationDelay: `${index * 0.04}s`,
                }}
              >
                <div className="w-full aspect-square max-h-24 flex items-center justify-center overflow-hidden flex-shrink-0">
                  {vehicle.image && vehicle.image.trim() ? (
                    <img
                      src={vehicle.image}
                      alt={vehicle.displayName}
                      className="w-full h-full object-contain"
                    />
                  ) : (
                    <div className="w-full h-full flex items-center justify-center" style={{ backgroundColor: 'rgba(20, 129, 165, 0.08)' }}>
                      <CarIcon className="w-8 h-8 text-white opacity-50" />
                    </div>
                  )}
                </div>
                <div className="mt-2 flex flex-col flex-1 min-h-0">
                  <h3 className="font-bold text-[11px] truncate mb-0.5" style={{ color: '#e2e8f0' }}>{vehicle.displayName}</h3>
                  <p className="text-[9px] mb-1.5 leading-tight" style={{ color: '#94a3b8' }}>
                    {vehicle.permanent ? 'Permanente' : `${formatDuration(vehicle.durationSeconds || 604800)}`}
                  </p>
                  <div className="flex items-center justify-between gap-1.5 mt-auto">
                    <span
                      className="text-[10px] font-medium px-1.5 py-0.5 rounded-md"
                      style={{
                        backgroundColor: 'rgba(20, 129, 165, 0.2)',
                        color: '#7dd3fc',
                      }}
                    >
                      {vehicle.raceCoins} RC
                    </span>
                    <Button
                      size="sm"
                      variant="default"
                      disabled={raceCoins < vehicle.raceCoins || buyingIndex === index}
                      onClick={() => openConfirmModal(vehicle, index)}
                      className="text-[10px] px-2 py-1 min-h-0"
                    >
                      {buyingIndex === index ? '...' : 'Comprar'}
                    </Button>
                  </div>
                </div>
              </div>
            ))}
          </div>
        )}
      </div>

      {confirmVehicle !== null && confirmIndex !== null && createPortal(
        <div
          className="fixed inset-0 z-[9999] flex items-center justify-center p-4"
          style={{ backgroundColor: 'rgba(0,0,0,0.75)' }}
          onClick={closeConfirmModal}
        >
          <div
            className="rounded-xl p-4 w-full max-w-sm"
            style={{
              background: 'linear-gradient(145deg, rgba(18, 22, 30, 0.98) 0%, rgba(8, 12, 20, 0.99) 100%)',
              border: '1px solid rgba(20, 129, 165, 0.45)',
            }}
            onClick={(e) => e.stopPropagation()}
          >
            <h3 className="font-bold text-base mb-3" style={{ color: '#7dd3fc' }}>Confirmar compra?</h3>
            <p className="text-sm font-medium mb-1" style={{ color: '#e2e8f0' }}>{confirmVehicle.displayName}</p>
            <p className="text-xs mb-1" style={{ color: '#94a3b8' }}>
              {confirmVehicle.raceCoins} Race Coins
            </p>
            <p className="text-xs mb-4" style={{ color: '#94a3b8' }}>
              {confirmVehicle.permanent ? 'Permanente' : `${formatDuration(confirmVehicle.durationSeconds || 604800)} na garagem`}
            </p>
            <div className="flex gap-2 justify-end">
              <Button
                size="sm"
                variant="ghost"
                onClick={closeConfirmModal}
                className="text-[11px]"
              >
                Cancelar
              </Button>
              <Button
                size="sm"
                variant="default"
                disabled={buyingIndex === confirmIndex}
                onClick={() => handleBuy(confirmIndex)}
                className="text-[11px]"
              >
                {buyingIndex === confirmIndex ? '...' : 'Confirmar'}
              </Button>
            </div>
          </div>
        </div>,
        document.body
      )}
    </div>
  )
}

import { useState } from 'react'
import { Button } from './ui/button'
import { ZoomInIcon, ZoomOutIcon, ArrowLeftIcon } from './icons/race-icons'

interface Checkpoint {
  x: number
  y: number
  index: number
}

interface MapViewerPanelProps {
  onBack: () => void
  raceName: string
  checkpoints?: Checkpoint[]
}

export function MapViewerPanel({ onBack, raceName, checkpoints = [] }: MapViewerPanelProps) {
  const [zoom, setZoom] = useState(2.7)
  const [position, setPosition] = useState({ x: 0, y: 0 })
  const [isDragging, setIsDragging] = useState(false)
  const [dragStart, setDragStart] = useState({ x: 0, y: 0 })
  
  const validCheckpoints = (() => {
    if (!checkpoints) return []
    if (Array.isArray(checkpoints)) return checkpoints
    if (typeof checkpoints === 'string') {
      try {
        const parsed = JSON.parse(checkpoints)
        return Array.isArray(parsed) ? parsed : []
      } catch {
        return []
      }
    }
    return []
  })()

  const handleZoomIn = () => setZoom(prev => Math.min(prev + 0.2, 5))
  const handleZoomOut = () => setZoom(prev => Math.max(prev - 0.2, 0.5))
  const handleResetZoom = () => {
    setZoom(2.7)
    setPosition({ x: 0, y: 0 })
  }

  const handleMouseDown = (e: React.MouseEvent) => {
    setIsDragging(true)
    setDragStart({ x: e.clientX - position.x, y: e.clientY - position.y })
  }

  const handleMouseMove = (e: React.MouseEvent) => {
    if (!isDragging) return
    setPosition({
      x: e.clientX - dragStart.x,
      y: e.clientY - dragStart.y
    })
  }

  const handleMouseUp = () => {
    setIsDragging(false)
  }
  
  const handleWheel = (e: React.WheelEvent) => {
    e.preventDefault()
    const delta = e.deltaY * -0.001
    setZoom(prev => Math.max(0.5, Math.min(5, prev + delta)))
  }
  
  const convertCoords = (x: number, y: number) => {
    const minX = -4000
    const maxX = 4000
    const minY = -4000
    const maxY = 8000
    
    const normX = (x - minX) / (maxX - minX)
    const normY = (maxY - y) / (maxY - minY)
    
    const mapX = (normX * 100) - 3
    const mapY = normY * 100
    
    return { x: mapX, y: mapY }
  }

  return (
    <div className="h-full flex flex-col">
      <div className="flex items-center gap-2 mb-4">
        <Button
          size="sm"
          variant="ghost"
          onClick={onBack}
          className="px-2"
        >
          <ArrowLeftIcon className="w-4 h-4 text-white" />
        </Button>
        <div className="flex-1">
          <h2 className="text-white font-bold text-lg">{raceName}</h2>
          <p className="text-gray-400 text-xs">
            {validCheckpoints.length > 0 ? `${validCheckpoints.length} checkpoints` : 'Rota da corrida'}
          </p>
        </div>
        <div className="flex items-center gap-1">
          <Button
            size="sm"
            variant="ghost"
            onClick={handleZoomOut}
            className="w-7 h-7 p-0"
          >
            <ZoomOutIcon className="w-4 h-4 text-white" />
          </Button>
          <span className="text-white text-xs font-mono w-12 text-center">
            {Math.round(zoom * 100)}%
          </span>
          <Button
            size="sm"
            variant="ghost"
            onClick={handleZoomIn}
            className="w-7 h-7 p-0"
          >
            <ZoomInIcon className="w-4 h-4 text-white" />
          </Button>
          <Button
            size="sm"
            variant="ghost"
            onClick={handleResetZoom}
            className="text-xs px-2 h-7"
          >
            Reset
          </Button>
        </div>
      </div>

      <div
        className="flex-1 overflow-hidden relative rounded-lg"
        style={{
          backgroundColor: 'rgba(20, 25, 35, 0.6)',
          border: '1px solid rgba(86, 196, 242, 0.3)',
          cursor: isDragging ? 'grabbing' : 'grab'
        }}
        onMouseDown={handleMouseDown}
        onMouseMove={handleMouseMove}
        onMouseUp={handleMouseUp}
        onMouseLeave={handleMouseUp}
        onWheel={handleWheel}
      >
        <div
          className="absolute inset-0 pointer-events-none"
          style={{
            transform: `translate(${position.x}px, ${position.y}px) scale(${zoom})`,
            transformOrigin: 'center',
            transition: isDragging ? 'none' : 'transform 0.15s ease',
          }}
        >
          <img
            src="./gtav.jpg"
            alt="Mapa GTA V"
            className="w-full h-full object-contain"
            draggable={false}
          />
          
          {validCheckpoints.map((checkpoint, index) => {
            const pos = convertCoords(checkpoint.x, checkpoint.y)
            
            return (
              <div
                key={index}
                className="absolute"
                style={{
                  left: `${pos.x}%`,
                  top: `${pos.y}%`,
                  transform: 'translate(-50%, -50%)',
                }}
              >
                <div
                  style={{
                    width: '8px',
                    height: '8px',
                    borderRadius: '50%',
                    backgroundColor: index === 0 
                      ? '#56c4f2'
                      : index === validCheckpoints.length - 1
                      ? '#ef4444'
                      : '#56c4f2',
                    border: '0.5px solid white',
                    boxShadow: '0 0 2px rgba(0,0,0,0.8)',
                    position: 'relative',
                  }}
                >
                  <span 
                    style={{
                      position: 'absolute',
                      top: '50%',
                      left: '50%',
                      transform: 'translate(-50%, -50%)',
                      color: 'white',
                      fontSize: '5px',
                      fontWeight: 'bold',
                      lineHeight: '1',
                      userSelect: 'none',
                    }}
                  >
                    {index + 1}
                  </span>
                </div>
              </div>
            )
          })}
        </div>
        
        {validCheckpoints.length === 0 && (
          <div className="absolute inset-0 flex items-center justify-center pointer-events-none">
            <div className="text-center">
              <p className="text-gray-400 text-sm">Rota ainda não definida</p>
              <p className="text-gray-500 text-xs mt-1">
                  Os checkpoints aparecerão aqui quando configurados
              </p>
            </div>
          </div>
        )}
        
        <div
          className="absolute bottom-3 left-1/2 -translate-x-1/2 px-3 py-1.5 rounded backdrop-blur-sm pointer-events-none"
          style={{
            backgroundColor: 'rgba(20, 25, 35, 0.85)',
            border: '1px solid rgba(86, 196, 242, 0.3)',
          }}
        >
          <p className="text-gray-300 text-xs text-center">
            🖱️ Arraste para mover • 🔍 Scroll para zoom
          </p>
        </div>
      </div>
    </div>
  )
}


import { useState } from 'react'
import { Button } from './ui/button'
import { ZoomInIcon, ZoomOutIcon, XIcon } from './icons/race-icons'

interface Checkpoint {
  x: number
  y: number
  index: number
}

interface MapViewerModalProps {
  isOpen: boolean
  onClose: () => void
  raceName: string
  checkpoints?: Checkpoint[]
}

export function MapViewerModal({ isOpen, onClose, raceName, checkpoints = [] }: MapViewerModalProps) {
  const [zoom, setZoom] = useState(1)
  const [position, setPosition] = useState({ x: 0, y: 0 })
  const [isDragging, setIsDragging] = useState(false)
  const [dragStart, setDragStart] = useState({ x: 0, y: 0 })

  if (!isOpen) return null

  const handleZoomIn = () => setZoom(prev => Math.min(prev + 0.2, 2))
  const handleZoomOut = () => setZoom(prev => Math.max(prev - 0.2, 0.5))
  const handleResetZoom = () => {
    setZoom(1)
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
    <div
      className="fixed inset-0 z-50 flex items-center justify-center"
      style={{ backgroundColor: 'rgba(0, 0, 0, 0.85)' }}
      onClick={onClose}
    >
      <div
        className="relative w-[700px] h-[550px] rounded-lg overflow-hidden"
        style={{
          backgroundColor: 'rgba(20, 25, 35, 0.98)',
          border: '1px solid rgba(86, 196, 242, 0.3)',
        }}
        onClick={(e) => e.stopPropagation()}
      >
        <div
          className="px-4 py-2 border-b flex items-center justify-between"
          style={{ borderColor: 'rgba(86, 196, 242, 0.2)' }}
        >
          <div>
            <h3 className="text-white font-bold text-sm">{raceName}</h3>
            <p className="text-gray-400 text-xs">
              {checkpoints.length > 0 ? `${checkpoints.length} checkpoints` : 'Rota da corrida'}
            </p>
          </div>
          <div className="flex items-center gap-2">
            <Button
              size="sm"
              variant="ghost"
              onClick={handleZoomOut}
              className="w-7 h-7 p-0"
            >
              <ZoomOutIcon className="w-4 h-4 text-white" />
            </Button>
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
              className="text-xs px-2"
            >
              Reset
            </Button>
            <button
              onClick={onClose}
              className="w-7 h-7 rounded flex items-center justify-center hover:bg-[rgba(255,255,255,0.1)] transition-colors"
            >
              <XIcon className="w-4 h-4 text-white" />
            </button>
          </div>
        </div>

        <div
          className="w-full h-[calc(100%-50px)] overflow-hidden relative bg-[rgba(22,21,30,0.5)]"
          onMouseDown={handleMouseDown}
          onMouseMove={handleMouseMove}
          onMouseUp={handleMouseUp}
          onMouseLeave={handleMouseUp}
          style={{ cursor: isDragging ? 'grabbing' : 'grab' }}
        >
          <div
            className="absolute inset-0 pointer-events-none"
            style={{
              transform: `translate(${position.x}px, ${position.y}px) scale(${zoom})`,
              transformOrigin: 'center',
              transition: isDragging ? 'none' : 'transform 0.2s ease',
            }}
          >
            <img
              src="./gtav.jpg"
              alt="Mapa GTA V"
              className="w-full h-full object-contain"
              draggable={false}
            />
            
            {checkpoints.map((checkpoint, index) => {
              const pos = convertCoords(checkpoint.x, checkpoint.y)
              
              return (
                <div
                  key={index}
                  className="absolute animate-pulse"
                  style={{
                    left: `${pos.x}%`,
                    top: `${pos.y}%`,
                    transform: 'translate(-50%, -50%)',
                  }}
                >
                  <div
                    className="w-8 h-8 rounded-full flex items-center justify-center"
                    style={{
                      backgroundColor: index === 0 
                        ? 'rgba(86, 196, 242, 0.8)'
                        : index === checkpoints.length - 1
                        ? 'rgba(239, 68, 68, 0.8)'
                        : 'rgba(86, 196, 242, 0.8)',
                      border: '2px solid white',
                      boxShadow: '0 0 10px rgba(0,0,0,0.5)',
                    }}
                  >
                    <span className="text-white text-xs font-bold">{index + 1}</span>
                  </div>
                  
                  {index < checkpoints.length - 1 && (
                    <svg
                      className="absolute top-4 left-4 pointer-events-none"
                      style={{
                        width: '100px',
                        height: '100px',
                        overflow: 'visible',
                      }}
                    >
                      <line
                        x1="0"
                        y1="0"
                        x2={`${(convertCoords(checkpoints[index + 1].x, checkpoints[index + 1].y).x - pos.x) * 10}`}
                        y2={`${(convertCoords(checkpoints[index + 1].x, checkpoints[index + 1].y).y - pos.y) * 10}`}
                        stroke="rgba(86, 196, 242,0.6)"
                        strokeWidth="2"
                        strokeDasharray="5,5"
                      />
                    </svg>
                  )}
                </div>
              )
            })}
          </div>
          
          {checkpoints.length === 0 && (
            <div className="absolute inset-0 flex items-center justify-center pointer-events-none">
              <div className="text-center">
                <p className="text-gray-400 text-sm">Rota ainda não definida</p>
                <p className="text-gray-500 text-xs mt-1">
                  Os checkpoints aparecerão aqui quando configurados
                </p>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  )
}


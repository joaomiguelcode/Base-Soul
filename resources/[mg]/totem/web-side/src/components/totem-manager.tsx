import { useState, useEffect, useCallback } from "react"
import { X, Package, TrendingUp, TrendingDown, Minus, Plus } from "lucide-react"
import { nuiRequest } from "@/lib/nui"

interface TotemManagerProps {
  restaurantId: number
  onClose: () => void
  mode?: "overlay" | "inline"
  onStockUpdated?: () => void
}

interface TotemProduct {
  id: number
  name: string
  price: number
  totemPrice?: number
  staffPrice?: number
  available: number
  capacity: number
  category?: string
  image?: string
  index?: number | string
  item?: string
}

interface TotemPayload {
  restaurant: {
    id: number
    name: string
    image: string
  }
  products: TotemProduct[]
  hasStaffOnDuty?: boolean
}

const DEFAULT_IMAGE = 'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iMTAwIiBoZWlnaHQ9IjEwMCIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj48cmVjdCB3aWR0aD0iMTAwJSIgaGVpZ2h0PSIxMDAlIiBmaWxsPSJyZ2JhKDg2LCAxOTYsIDI0MiwgMC4xNSkiLz48cGF0aCBkPSJNMzAgNDBoNDBNNTAgMzB2NDAiIHN0cm9rZT0icmdiYSg4NiwgMTk2LCAyNDIsIDAuNSkiIHN0cm9rZS13aWR0aD0iMiIgZmlsbD0ibm9uZSIvPjwvc3ZnPg=='
const IMAGES_BASE_URL = 'http://images.soulrpgg.com.br/soulimages/newImages'

function formatBRL(n: number) {
  return n.toLocaleString("pt-BR", { minimumFractionDigits: 2 })
}

function ManagerProductPrice({
  product,
  hasStaffOnDuty,
  size = "xs",
}: {
  product: TotemProduct
  hasStaffOnDuty?: boolean
  size?: "xs" | "sm"
}) {
  const base = product.totemPrice ?? product.price
  const staff = product.staffPrice
  const isCombo = product.category === "COMBOS"
  const weight = size === "sm" ? "text-sm" : "text-xs"

  if (!isCombo || staff === undefined) {
    return (
      <span className={`${weight} font-medium text-cyan-400/80 flex-shrink-0`}>
        R$ {formatBRL(product.price)}
      </span>
    )
  }

  if (hasStaffOnDuty) {
    return (
      <div className={`flex flex-col items-end gap-0.5 flex-shrink-0 ${weight}`}>
        <span className="text-[9px] font-semibold text-cyan-400/70 uppercase tracking-wide">Atendimento</span>
        <span className="font-medium text-cyan-400/80">R$ {formatBRL(product.price)}</span>
        <span className="text-[9px] text-white/40 line-through">Totem R$ {formatBRL(base)}</span>
      </div>
    )
  }

  return (
    <div className={`flex flex-col items-end gap-0.5 flex-shrink-0 ${weight}`}>
      <span className="font-medium text-cyan-400/80">R$ {formatBRL(product.price)}</span>
      <span className="text-[9px] text-cyan-400/65">Func.: R$ {formatBRL(staff)}</span>
    </div>
  )
}

const getProductImageUrl = (product: TotemProduct): string => {
  if (product.index !== undefined && product.index !== null && String(product.index).trim() !== '') {
    return `${IMAGES_BASE_URL}/${String(product.index).trim()}.png`
  }

  if (product.item && product.item.trim() !== '') {
    return `${IMAGES_BASE_URL}/${product.item.trim().toLowerCase()}.png`
  }

  if (product.image && product.image.trim() !== '') {
    return product.image
  }

  return DEFAULT_IMAGE
}

export function TotemManager({ restaurantId, onClose, mode = "overlay", onStockUpdated }: TotemManagerProps) {
  const [data, setData] = useState<TotemPayload | null>(null)
  const [loading, setLoading] = useState(true)
  const [amounts, setAmounts] = useState<Record<number, number>>({})
  const [processingProduct, setProcessingProduct] = useState<number | null>(null)

  const fetchStock = useCallback(async () => {
    setLoading(true)

    const response = await nuiRequest('getTotemStockStaff', { restaurantId })

    if (response?.success) {
      setData(response.data)
    } else {
      if (response?.message === "Sem permissão.") {
        setTimeout(onClose, 1500)
      }
    }

    setLoading(false)
  }, [restaurantId, onClose])

  useEffect(() => {
    fetchStock()
  }, [fetchStock])

  const handleAmountChange = (productId: number, delta: number) => {
    const current = amounts[productId] || 1
    const newValue = Math.max(1, current + delta)
    setAmounts(prev => ({ ...prev, [productId]: newValue }))
  }

  const handleAction = async (type: "deposit" | "withdraw", product: TotemProduct) => {
    const quantity = amounts[product.id] || 1
    setProcessingProduct(product.id)

    const endpoint = type === "deposit" ? 'totemDeposit' : 'totemWithdraw'

    const response = await nuiRequest(endpoint, {
      restaurantId,
      productId: product.id,
      quantity
    })

    if (response?.success) {
      fetchStock()
      if (onStockUpdated) {
        onStockUpdated()
      }
    }

    setProcessingProduct(null)
  }

  const getStockPercentage = (available: number, capacity: number) => {
    return Math.round((available / capacity) * 100)
  }

  const getStockColor = (percentage: number) => {
    if (percentage >= 70) return "#10b981"
    if (percentage >= 40) return "#f59e0b"
    if (percentage >= 10) return "#ef4444"
    return "#dc2626"
  }

  if (mode === "inline") {
    return (
      <div className="w-full h-full flex flex-col">
        {loading ? (
          <div className="flex-1 flex items-center justify-center">
            <div className="text-center">
              <div className="w-8 h-8 border-2 border-cyan-400 border-t-transparent rounded-full animate-spin mx-auto mb-3"></div>
              <p className="text-cyan-400/60 text-sm">Carregando estoque...</p>
            </div>
          </div>
        ) : !data?.products.length ? (
          <div className="flex-1 flex items-center justify-center">
            <div className="text-center">
              <Package className="w-12 h-12 text-cyan-400/30 mx-auto mb-3" />
              <p className="text-cyan-400/60 text-sm">Nenhum produto configurado</p>
            </div>
          </div>
        ) : (
          <div className="flex-1 overflow-y-auto custom-scrollbar space-y-2.5 pr-1">
            {data.products.map((product) => {
              const stockPercentage = getStockPercentage(product.available, product.capacity)
              const stockColor = getStockColor(stockPercentage)
              const isProcessing = processingProduct === product.id

              return (
                <div
                  key={product.id}
                  className="rounded-lg p-3 transition-all duration-200"
                  style={{
                    backgroundColor: "rgba(15, 25, 40, 0.6)",
                    border: "1px solid rgba(86, 196, 242, 0.15)",
                  }}
                >
                  <div className="flex items-center gap-3">
                    {/* Imagem do Produto */}
                    <div className="relative flex-shrink-0">
                      <div
                        className="w-16 h-16 rounded-lg overflow-hidden relative"
                        style={{
                          backgroundColor: "rgba(86, 196, 242, 0.1)",
                          border: "1px solid rgba(86, 196, 242, 0.2)",
                        }}
                      >
                        <img
                          src={getProductImageUrl(product)}
                          alt={product.name}
                          className="w-full h-full object-cover"
                          onError={(e) => {
                            e.currentTarget.style.display = 'none';
                            e.currentTarget.parentElement!.style.backgroundColor = 'rgba(86, 196, 242, 0.15)';
                          }}
                        />
                      </div>
                    </div>

                    {/* Informações do Produto */}
                    <div className="flex-1 min-w-0">
                      <div className="flex items-start justify-between gap-2 mb-1.5">
                        <h4 className="text-sm font-semibold text-white truncate">
                          {product.name}
                        </h4>
                        <ManagerProductPrice product={product} hasStaffOnDuty={data?.hasStaffOnDuty} size="xs" />
                      </div>

                      {/* Barra de progresso linear */}
                      <div className="mb-2.5">
                        <div className="flex items-center justify-between mb-1">
                          <span className="text-[10px] text-gray-400">
                            Estoque: {product.available} / {product.capacity}
                          </span>
                        </div>
                        <div
                          className="h-1.5 rounded-full overflow-hidden"
                          style={{
                            backgroundColor: "rgba(86, 196, 242, 0.1)",
                          }}
                        >
                          <div
                            className="h-full rounded-full transition-all duration-300"
                            style={{
                              width: `${stockPercentage}%`,
                              backgroundColor: stockColor,
                            }}
                          />
                        </div>
                      </div>

                      {/* Controles de Quantidade e Ações */}
                      <div className="flex items-center gap-2">
                        {/* Controle de Quantidade */}
                        <div className="flex items-center gap-1">
                          <button
                            onClick={() => handleAmountChange(product.id, -1)}
                            disabled={isProcessing || (amounts[product.id] || 1) <= 1}
                            className="w-6 h-6 rounded flex items-center justify-center transition-colors disabled:opacity-40 disabled:cursor-not-allowed"
                            style={{
                              backgroundColor: "rgba(0, 0, 0, 0.3)",
                              border: "1px solid rgba(86, 196, 242, 0.3)",
                            }}
                          >
                            <Minus className="w-3 h-3 text-cyan-400" />
                          </button>
                          <span className="w-8 text-center text-xs font-medium text-white">
                            {amounts[product.id] || 1}
                          </span>
                          <button
                            onClick={() => handleAmountChange(product.id, 1)}
                            disabled={isProcessing}
                            className="w-6 h-6 rounded flex items-center justify-center transition-colors disabled:opacity-40 disabled:cursor-not-allowed"
                            style={{
                              backgroundColor: "rgba(0, 0, 0, 0.3)",
                              border: "1px solid rgba(86, 196, 242, 0.3)",
                            }}
                          >
                            <Plus className="w-3 h-3 text-cyan-400" />
                          </button>
                        </div>

                        {/* Botões de Ação */}
                        <div className="flex items-center gap-1.5 flex-1">
                          <button
                            onClick={() => handleAction("deposit", product)}
                            disabled={isProcessing}
                            className="flex-1 h-6 rounded text-[10px] font-semibold flex items-center justify-center gap-1 transition-all disabled:opacity-50 disabled:cursor-not-allowed"
                            style={{
                              backgroundColor: "rgba(16, 185, 129, 0.15)",
                              border: "1px solid rgba(16, 185, 129, 0.4)",
                              color: "#10b981",
                            }}
                          >
                            {isProcessing ? (
                              <div className="w-3 h-3 border-2 border-current border-t-transparent rounded-full animate-spin" />
                            ) : (
                              <>
                                <TrendingUp className="w-3 h-3" />
                                Abastecer
                              </>
                            )}
                          </button>
                          <button
                            onClick={() => handleAction("withdraw", product)}
                            disabled={isProcessing}
                            className="flex-1 h-6 rounded text-[10px] font-semibold flex items-center justify-center gap-1 transition-all disabled:opacity-50 disabled:cursor-not-allowed"
                            style={{
                              backgroundColor: "rgba(239, 68, 68, 0.15)",
                              border: "1px solid rgba(239, 68, 68, 0.4)",
                              color: "#ef4444",
                            }}
                          >
                            {isProcessing ? (
                              <div className="w-3 h-3 border-2 border-current border-t-transparent rounded-full animate-spin" />
                            ) : (
                              <>
                                <TrendingDown className="w-3 h-3" />
                                Retirar
                              </>
                            )}
                          </button>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
              )
            })}
          </div>
        )}
      </div>
    )
  }

  return (
    <div className="fixed inset-0 flex items-center justify-center px-6 z-50" style={{ backgroundColor: "rgba(0, 0, 0, 0.85)" }}>
      <div className="w-full max-w-2xl">
        <div
          className="rounded-2xl border shadow-2xl"
          style={{
            backgroundColor: "rgba(10, 15, 25, 0.98)",
            borderColor: "rgba(86, 196, 242, 0.25)",
            boxShadow: "0 25px 60px rgba(0, 0, 0, 0.8)",
          }}
        >
          {/* Header */}
          <div className="px-6 py-4 border-b flex items-center justify-between" style={{ borderBottomColor: "rgba(86, 196, 242, 0.15)" }}>
            <div>
              <p className="text-[10px] uppercase text-cyan-400/60 tracking-wider mb-1 font-medium">
                Controle de Estoque
              </p>
              <h3 className="text-xl font-bold text-white">{data?.restaurant?.name || "Restaurante"}</h3>
            </div>
            <div className="flex items-center gap-2">
              <button
                onClick={onClose}
                className="w-8 h-8 rounded-lg flex items-center justify-center transition-all"
                style={{
                  backgroundColor: "rgba(239, 68, 68, 0.1)",
                  border: "1px solid rgba(239, 68, 68, 0.3)",
                }}
              >
                <X className="w-4 h-4 text-red-400" />
              </button>
            </div>
          </div>

          {/* Content */}
          <div className="p-6 max-h-[500px] overflow-y-auto custom-scrollbar">
            {loading ? (
              <div className="flex items-center justify-center py-12">
                <div className="text-center">
                  <div className="w-10 h-10 border-2 border-cyan-400 border-t-transparent rounded-full animate-spin mx-auto mb-4"></div>
                  <p className="text-cyan-400/60 text-sm">Carregando estoque...</p>
                </div>
              </div>
            ) : !data?.products.length ? (
              <div className="flex items-center justify-center py-12">
                <div className="text-center">
                  <Package className="w-14 h-14 text-cyan-400/30 mx-auto mb-4" />
                  <p className="text-cyan-400/60 text-sm">Nenhum produto configurado para este restaurante.</p>
                </div>
              </div>
            ) : (
              <div className="space-y-2.5">
                {data.products.map((product) => {
                  const stockPercentage = getStockPercentage(product.available, product.capacity)
                  const stockColor = getStockColor(stockPercentage)
                  const isProcessing = processingProduct === product.id

                  return (
                    <div
                      key={product.id}
                      className="rounded-lg p-3.5 transition-all duration-200"
                      style={{
                        backgroundColor: "rgba(15, 25, 40, 0.6)",
                        border: "1px solid rgba(86, 196, 242, 0.15)",
                      }}
                    >
                      <div className="flex items-center gap-3.5">
                        {/* Imagem do Produto */}
                        <div className="relative flex-shrink-0">
                          <div
                            className="w-18 h-18 rounded-lg overflow-hidden relative"
                            style={{
                              backgroundColor: "rgba(86, 196, 242, 0.1)",
                              border: "1px solid rgba(86, 196, 242, 0.2)",
                            }}
                          >
                            <img
                              src={getProductImageUrl(product)}
                              alt={product.name}
                              className="w-full h-full object-cover"
                              onError={(e) => {
                                e.currentTarget.style.display = 'none';
                                e.currentTarget.parentElement!.style.backgroundColor = 'rgba(86, 196, 242, 0.15)';
                              }}
                            />
                          </div>
                        </div>

                        {/* Informações do Produto */}
                        <div className="flex-1 min-w-0">
                          <div className="flex items-start justify-between gap-2 mb-2">
                            <h4 className="text-base font-semibold text-white truncate">
                              {product.name}
                            </h4>
                            <ManagerProductPrice product={product} hasStaffOnDuty={data?.hasStaffOnDuty} size="sm" />
                          </div>

                          {/* Barra de progresso linear */}
                          <div className="mb-3">
                            <div className="flex items-center justify-between mb-1.5">
                              <span className="text-xs text-gray-400">
                                Estoque: {product.available} / {product.capacity}
                              </span>
                            </div>
                            <div
                              className="h-2 rounded-full overflow-hidden"
                              style={{
                                backgroundColor: "rgba(86, 196, 242, 0.1)",
                              }}
                            >
                              <div
                                className="h-full rounded-full transition-all duration-300"
                                style={{
                                  width: `${stockPercentage}%`,
                                  backgroundColor: stockColor,
                                }}
                              />
                            </div>
                          </div>

                          {/* Controles de Quantidade e Ações */}
                          <div className="flex items-center gap-2.5">
                            {/* Controle de Quantidade */}
                            <div className="flex items-center gap-1.5">
                              <button
                                onClick={() => handleAmountChange(product.id, -1)}
                                disabled={isProcessing || (amounts[product.id] || 1) <= 1}
                                className="w-7 h-7 rounded flex items-center justify-center transition-colors disabled:opacity-40 disabled:cursor-not-allowed"
                                style={{
                                  backgroundColor: "rgba(0, 0, 0, 0.3)",
                                  border: "1px solid rgba(86, 196, 242, 0.3)",
                                }}
                              >
                                <Minus className="w-3.5 h-3.5 text-cyan-400" />
                              </button>
                              <span className="w-10 text-center text-xs font-medium text-white">
                                {amounts[product.id] || 1}
                              </span>
                              <button
                                onClick={() => handleAmountChange(product.id, 1)}
                                disabled={isProcessing}
                                className="w-7 h-7 rounded flex items-center justify-center transition-colors disabled:opacity-40 disabled:cursor-not-allowed"
                                style={{
                                  backgroundColor: "rgba(0, 0, 0, 0.3)",
                                  border: "1px solid rgba(86, 196, 242, 0.3)",
                                }}
                              >
                                <Plus className="w-3.5 h-3.5 text-cyan-400" />
                              </button>
                            </div>

                            {/* Botões de Ação */}
                            <div className="flex items-center gap-2 flex-1">
                              <button
                                onClick={() => handleAction("deposit", product)}
                                disabled={isProcessing}
                                className="flex-1 h-7 rounded text-xs font-semibold flex items-center justify-center gap-1.5 transition-all disabled:opacity-50 disabled:cursor-not-allowed"
                                style={{
                                  backgroundColor: "rgba(16, 185, 129, 0.15)",
                                  border: "1px solid rgba(16, 185, 129, 0.4)",
                                  color: "#10b981",
                                }}
                              >
                                {isProcessing ? (
                                  <div className="w-3.5 h-3.5 border-2 border-current border-t-transparent rounded-full animate-spin" />
                                ) : (
                                  <>
                                    <TrendingUp className="w-3.5 h-3.5" />
                                    Abastecer
                                  </>
                                )}
                              </button>
                              <button
                                onClick={() => handleAction("withdraw", product)}
                                disabled={isProcessing}
                                className="flex-1 h-7 rounded text-xs font-semibold flex items-center justify-center gap-1.5 transition-all disabled:opacity-50 disabled:cursor-not-allowed"
                                style={{
                                  backgroundColor: "rgba(239, 68, 68, 0.15)",
                                  border: "1px solid rgba(239, 68, 68, 0.4)",
                                  color: "#ef4444",
                                }}
                              >
                                {isProcessing ? (
                                  <div className="w-3.5 h-3.5 border-2 border-current border-t-transparent rounded-full animate-spin" />
                                ) : (
                                  <>
                                    <TrendingDown className="w-3.5 h-3.5" />
                                    Retirar
                                  </>
                                )}
                              </button>
                            </div>
                          </div>
                        </div>
                      </div>
                    </div>
                  )
                })}
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  )
}

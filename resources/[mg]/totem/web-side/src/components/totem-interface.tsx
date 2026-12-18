import { useState, useEffect, useCallback, useMemo } from "react"
import { X, ShoppingBag, Minus, Plus, Shield, Store, ChevronRight } from "lucide-react"
import { nuiRequest } from "@/lib/nui"
import { TotemManager } from "./totem-manager"
import { TotemBank } from "./totem-bank"

interface TotemInterfaceProps {
  context: {
    stationId?: string
    restaurantId: number
    stationLabel?: string
    restaurantName?: string
    restaurantImage?: string
  }
  onClose: () => void
}

interface TotemProduct {
  id: number
  name: string
  description: string
  price: number
  totemPrice?: number
  staffPrice?: number
  image?: string
  available: number
  capacity: number
  category?: string
  index?: number | string
  item?: string
}

interface TotemData {
  restaurant: {
    id: number
    name: string
    image: string
    banner?: string
  }
  products: TotemProduct[]
  hasStaffOnDuty?: boolean
  canManage?: boolean
}

const DEFAULT_IMAGE = 'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iMTAwIiBoZWlnaHQ9IjEwMCIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj48cmVjdCB3aWR0aD0iMTAwJSIgaGVpZ2h0PSIxMDAlIiBmaWxsPSJyZ2JhKDg2LCAxOTYsIDI0MiwgMC4xNSkiLz48cGF0aCBkPSJNMzAgNDBoNDBNNTAgMzB2NDAiIHN0cm9rZT0icmdiYSg4NiwgMTk2LCAyNDIsIDAuNSkiIHN0cm9rZS13aWR0aD0iMiIgZmlsbD0ibm9uZSIvPjwvc3ZnPg=='
const IMAGES_BASE_URL = 'http://images.soulrpgg.com.br/soulimages/newImages'

function formatBRL(n: number) {
  return n.toLocaleString("pt-BR", { minimumFractionDigits: 2 })
}

function ComboPriceBlock({
  product,
  hasStaffOnDuty,
  size = "sm",
}: {
  product: TotemProduct
  hasStaffOnDuty?: boolean
  size?: "sm" | "md"
}) {
  const base = product.totemPrice ?? product.price
  const staff = product.staffPrice
  const isCombo = product.category === "COMBOS"
  const mainCls = size === "md" ? "text-lg font-black text-white" : "text-sm font-black text-white"

  if (!isCombo || staff === undefined) {
    return <div className={mainCls}>R$ {formatBRL(product.price)}</div>
  }

  if (hasStaffOnDuty) {
    return (
      <div className="flex flex-col gap-0.5 min-w-0">
        <span className="text-[8px] font-semibold text-cyan-400/80 uppercase tracking-wide leading-tight">
          Com atendimento
        </span>
        <div className={mainCls}>R$ {formatBRL(product.price)}</div>
        <div className="text-[9px] text-white/40 line-through leading-tight">
          Totem R$ {formatBRL(base)}
        </div>
      </div>
    )
  }

  return (
    <div className="flex flex-col gap-0.5 min-w-0">
      <div className={mainCls}>R$ {formatBRL(product.price)}</div>
      <div className="text-[8px] text-cyan-400/65 leading-tight">
        Com funcionário: R$ {formatBRL(staff)}
      </div>
    </div>
  )
}

const getProductImageUrl = (product: TotemProduct): string => {
  if (product.index !== undefined && product.index !== null && product.index !== '') {
    const indexStr = String(product.index).trim()
    if (indexStr) {
      return `${IMAGES_BASE_URL}/${indexStr}.png`
    }
  }

  if (product.item && product.item.trim() !== '') {
    const itemStr = String(product.item).trim().toLowerCase()
    if (itemStr) {
      return `${IMAGES_BASE_URL}/${itemStr}.png`
    }
  }

  if (product.image && product.image.trim() !== '') {
    return product.image
  }

  return DEFAULT_IMAGE
}

export function TotemInterface({ context, onClose }: TotemInterfaceProps) {
  const [data, setData] = useState<TotemData | null>(null)
  const [loading, setLoading] = useState(true)
  const [selectedProduct, setSelectedProduct] = useState<TotemProduct | null>(null)
  const [quantity, setQuantity] = useState(1)
  const [processing, setProcessing] = useState(false)
  const [canManage, setCanManage] = useState(false)
  const [viewMode, setViewMode] = useState<"shop" | "manage" | "bank" | "stock">("shop")
  const [selectedCategory, setSelectedCategory] = useState("TODOS")

  const fetchStock = useCallback(async (silent = false) => {
    if (!silent) {
      setLoading(true)
    }
    const response = await nuiRequest('getTotemStock', { restaurantId: context.restaurantId })

    if (response?.blocked) {
      setData(null)
      setCanManage(false)
    } else if (response?.success) {
      setData(response.data)
      setCanManage(!!response.data?.canManage)
      setSelectedProduct((prev) => {
        if (!prev || !response.data?.products) return prev
        const next = response.data.products.find((p: TotemProduct) => p.id === prev.id)
        return next ?? prev
      })
    } else {
      setCanManage(false)
    }

    if (!silent) {
      setLoading(false)
    }
  }, [context.restaurantId])

  useEffect(() => {
    fetchStock()
  }, [fetchStock])

  useEffect(() => {
    const interval = window.setInterval(() => {
      fetchStock(true)
    }, 20000)
    const onVisibility = () => {
      if (document.visibilityState === "visible") {
        fetchStock(true)
      }
    }
    document.addEventListener("visibilitychange", onVisibility)
    return () => {
      window.clearInterval(interval)
      document.removeEventListener("visibilitychange", onVisibility)
    }
  }, [fetchStock])

  useEffect(() => {
    setSelectedCategory("TODOS")
  }, [data])

  useEffect(() => {
    if (!canManage && (viewMode === "bank" || viewMode === "stock")) {
      setViewMode("shop")
    }
  }, [canManage, viewMode])

  const openPurchaseModal = (product: TotemProduct) => {
    setSelectedProduct(product)
    setQuantity(1)
  }

  const closePurchaseModal = () => {
    setSelectedProduct(null)
    setQuantity(1)
  }

  const confirmPurchase = async () => {
    if (!selectedProduct) return
    setProcessing(true)
    const response = await nuiRequest('purchaseTotemItem', {
      restaurantId: context.restaurantId,
      productId: selectedProduct.id,
      quantity
    })

    if (response?.success) {
      if (data && response.quantity !== undefined) {
        setData(prevData => {
          if (!prevData) return prevData
          return {
            ...prevData,
            products: prevData.products.map(product => 
              product.id === selectedProduct.id
                ? { ...product, available: response.quantity }
                : product
            )
          }
        })
      }
      closePurchaseModal()
      setTimeout(() => {
        fetchStock(true)
      }, 300)
    }

    setProcessing(false)
  }

  const handleQuantityChange = (value: number) => {
    if (!selectedProduct) return
    const limited = Math.max(1, Math.min(value, selectedProduct.available))
    setQuantity(limited)
  }

  const headerName = data?.restaurant?.name || context.restaurantName || "Totem de Vendas"

  const categories = useMemo(() => {
    if (!data?.products?.length) return ["TODOS"]
    const unique = Array.from(new Set(data.products.map((product) => product.category || "OUTROS")))
    const combos = unique.filter((cat) => cat === "COMBOS")
    const outros = unique.filter((cat) => cat === "OUTROS")
    const others = unique.filter((cat) => cat !== "COMBOS" && cat !== "OUTROS")
    return ["TODOS", ...combos, ...others, ...outros]
  }, [data])

  const categoryOrder = useMemo(() => {
    return categories.reduce<Record<string, number>>((acc, category, index) => {
      acc[category] = index
      return acc
    }, {})
  }, [categories])

  const displayedProducts = useMemo(() => {
    if (!data?.products) return []
    const sorted = [...data.products].sort((a, b) => {
      const aCategory = categoryOrder[a.category || "OUTROS"] ?? 999
      const bCategory = categoryOrder[b.category || "OUTROS"] ?? 999
      return aCategory - bCategory
    })

    if (selectedCategory === "TODOS") return sorted
    return sorted.filter((product) => product.category === selectedCategory)
  }, [data, categoryOrder, selectedCategory])

  return (
    <div className="h-full flex flex-col p-5 gap-4">
      <div className="flex items-center justify-between flex-shrink-0">
        <div className="flex items-center gap-4">
          {(data?.restaurant?.image || context.restaurantImage) && (
            <div
              className="w-14 h-14 rounded-2xl overflow-hidden relative"
              style={{
                border: '2px solid rgba(86, 196, 242, 0.3)',
                boxShadow: '0 0 20px rgba(86, 196, 242, 0.2)',
              }}
            >
              <img
                src={data?.restaurant?.image || context.restaurantImage}
                alt={headerName}
                className="w-full h-full object-cover"
              />
            </div>
          )}
          <div>
            <h2 className="text-white font-bold text-lg tracking-tight">{headerName}</h2>
            <p className="text-cyan-400/70 text-[11px] mt-0.5 font-medium">Sistema de Autoatendimento</p>
          </div>
        </div>

        <div className="flex items-center gap-2">
          {canManage && (
            <>
              {viewMode === "shop" ? (
                <button
                  onClick={() => setViewMode("stock")}
                  className="px-4 py-2 rounded-xl text-xs font-semibold transition-all duration-150"
                  style={{
                    backgroundColor: 'rgba(0, 0, 0, 0.4)',
                    border: '1px solid rgba(86, 196, 242, 0.4)',
                    color: '#ffffff',
                  }}
                >
                  <Shield className="w-3.5 h-3.5 inline mr-1.5 align-middle" />
                  Admin
                </button>
              ) : (
                <div className="flex items-center gap-2">
                  <button
                    onClick={() => setViewMode("shop")}
                    className="px-3 py-2 rounded-xl text-xs font-semibold transition-all duration-150"
                    style={{
                      backgroundColor: 'rgba(0, 0, 0, 0.4)',
                      border: '1px solid rgba(86, 196, 242, 0.4)',
                      color: '#ffffff',
                    }}
                  >
                    <X className="w-3.5 h-3.5 inline mr-1.5 align-middle" />
                    Voltar
                  </button>
                  <button
                    onClick={() => setViewMode("bank")}
                    className="px-3 py-2 rounded-xl text-xs font-semibold transition-all duration-150"
                    style={{
                      backgroundColor: viewMode === "bank" ? 'rgba(86, 196, 242, 0.25)' : 'rgba(0, 0, 0, 0.4)',
                      border: '1px solid rgba(86, 196, 242, 0.4)',
                      color: '#ffffff',
                    }}
                  >
                    Banco
                  </button>
                  <button
                    onClick={() => setViewMode("stock")}
                    className="px-3 py-2 rounded-xl text-xs font-semibold transition-all duration-150"
                    style={{
                      backgroundColor: viewMode === "stock" ? 'rgba(86, 196, 242, 0.25)' : 'rgba(0, 0, 0, 0.4)',
                      border: '1px solid rgba(86, 196, 242, 0.4)',
                      color: '#ffffff',
                    }}
                  >
                    Estoque
                  </button>
                </div>
              )}
            </>
          )}
          <button
            onClick={onClose}
            className="w-9 h-9 rounded-xl flex items-center justify-center transition-all duration-150"
            style={{
              backgroundColor: 'rgba(239, 68, 68, 0.15)',
              border: '1px solid rgba(239, 68, 68, 0.4)',
            }}
          >
            <X className="w-4 h-4 text-red-400" />
          </button>
        </div>
      </div>

      {data?.hasStaffOnDuty && viewMode === "shop" && (
        <div
          className="flex-shrink-0 rounded-xl px-3 py-2 text-[11px] font-medium"
          style={{
            backgroundColor: "rgba(86, 196, 242, 0.12)",
            border: "1px solid rgba(86, 196, 242, 0.35)",
            color: "rgba(255, 255, 255, 0.9)",
          }}
        >
          Há restaurante(s) com funcionários em serviço — combos neste totem usam o preço maior.
        </div>
      )}

      {viewMode === "stock" ? (
        <div className="flex-1 overflow-y-auto custom-scrollbar min-h-0">
          <TotemManager
            restaurantId={context.restaurantId}
            onClose={() => setViewMode("shop")}
            mode="inline"
            onStockUpdated={fetchStock}
          />
        </div>
      ) : viewMode === "bank" ? (
        <div className="flex-1 overflow-y-auto custom-scrollbar min-h-0">
          <TotemBank
            restaurantId={context.restaurantId}
          />
        </div>
      ) : loading ? (
        <div className="flex-1 flex items-center justify-center flex-col text-cyan-400/60">
          <div className="w-12 h-12 border-3 border-cyan-500/30 border-t-cyan-500 rounded-full animate-spin mb-4"></div>
          <p className="text-sm font-medium">Carregando catálogo...</p>
        </div>
      ) : data?.products.length ? (
        <div className="flex-1 flex gap-4 min-h-0 overflow-hidden">
          <div
            className="w-48 flex-shrink-0 rounded-xl p-3 flex flex-col gap-1.5"
            style={{
              backgroundColor: 'rgba(10, 20, 35, 0.6)',
              border: '1px solid rgba(86, 196, 242, 0.2)',
            }}
          >
            <div className="text-xs font-bold text-cyan-400/80 uppercase tracking-wider mb-2 px-2">
              Categorias
            </div>
            <div className="flex-1 overflow-y-auto custom-scrollbar pr-1">
              {categories.map((category) => (
                <button
                  key={category}
                  onClick={() => setSelectedCategory(category)}
                  className="w-full text-left px-3 py-2.5 rounded-lg text-xs font-medium transition-all duration-150 flex items-center justify-between group"
                  style={{
                    backgroundColor: selectedCategory === category
                      ? 'rgba(86, 196, 242, 0.25)'
                      : 'transparent',
                    border: selectedCategory === category
                      ? '1px solid rgba(86, 196, 242, 0.5)'
                      : '1px solid transparent',
                    color: selectedCategory === category ? '#ffffff' : 'rgba(255, 255, 255, 0.6)',
                  }}
                  onMouseEnter={(e) => {
                    if (selectedCategory !== category) {
                      e.currentTarget.style.backgroundColor = 'rgba(86, 196, 242, 0.1)'
                      e.currentTarget.style.color = 'rgba(255, 255, 255, 0.9)'
                    }
                  }}
                  onMouseLeave={(e) => {
                    if (selectedCategory !== category) {
                      e.currentTarget.style.backgroundColor = 'transparent'
                      e.currentTarget.style.color = 'rgba(255, 255, 255, 0.6)'
                    }
                  }}
                >
                  <span>{category}</span>
                  {selectedCategory === category && (
                    <ChevronRight className="w-3.5 h-3.5 text-cyan-400" />
                  )}
                </button>
              ))}
            </div>
          </div>
              
          <div className="flex-1 flex flex-col min-w-0 overflow-hidden">
            <div
              className="mb-3 px-4 py-2.5 rounded-xl flex items-center justify-between"
              style={{
                backgroundColor: 'rgba(20, 30, 50, 0.5)',
                border: '1px solid rgba(86, 196, 242, 0.2)',
              }}
            >
              <div>
                <span className="text-white font-bold text-sm">{selectedCategory}</span>
                <span className="text-cyan-400/60 text-xs ml-2">
                  {displayedProducts.length} {displayedProducts.length === 1 ? 'item' : 'itens'}
                </span>
              </div>
            </div>

            <div className="flex-1 overflow-y-auto custom-scrollbar pr-1">
              <div className="grid grid-cols-3 gap-2.5 pb-2">
                {displayedProducts.map((product) => (
                  <div
                    key={product.id}
                    onClick={() => product.available > 0 && openPurchaseModal(product)}
                    className="rounded-lg overflow-hidden cursor-pointer transition-all duration-200"
                    style={{
                      backgroundColor: "rgba(15, 25, 40, 0.7)",
                      border: "1px solid rgba(86, 196, 242, 0.25)",
                    }}
                    onMouseEnter={(e) => {
                      e.currentTarget.style.borderColor = "rgba(86, 196, 242, 0.5)"
                      e.currentTarget.style.backgroundColor = "rgba(86, 196, 242, 0.1)"
                      e.currentTarget.style.transform = "translateY(-2px)"
                      e.currentTarget.style.boxShadow = "0 8px 24px rgba(86, 196, 242, 0.2)"
                    }}
                    onMouseLeave={(e) => {
                      e.currentTarget.style.borderColor = "rgba(86, 196, 242, 0.25)"
                      e.currentTarget.style.backgroundColor = "rgba(15, 25, 40, 0.7)"
                      e.currentTarget.style.transform = "translateY(0)"
                      e.currentTarget.style.boxShadow = "none"
                    }}
                  >
                    <div className="relative">
                      <div
                        className="w-full h-20 bg-cover bg-center"
                        style={{
                          backgroundImage: `url('${getProductImageUrl(product)}')`,
                          backgroundColor: "rgba(86, 196, 242, 0.15)"
                        }}
                      />
                      {product.available <= 0 && (
                        <div
                          className="absolute inset-0 flex items-center justify-center"
                          style={{ backgroundColor: 'rgba(0, 0, 0, 0.75)' }}
                        >
                          <span className="text-[10px] font-bold text-red-400 uppercase tracking-wider">Esgotado</span>
                        </div>
                      )}
                    </div>
                    <div className="p-2">
                      <h3 className="text-xs font-bold text-white mb-0.5 line-clamp-1">
                        {product.name}
                      </h3>
                      <p className="text-[10px] text-cyan-400/60 mb-2 line-clamp-1 h-4">
                        {product.description}
                      </p>
                      <div className="flex items-center justify-between gap-2">
                        <div className="flex-1 min-w-0">
                          <div className="mb-0.5">
                            <ComboPriceBlock
                              product={product}
                              hasStaffOnDuty={data?.hasStaffOnDuty}
                              size="sm"
                            />
                          </div>
                          <div className="flex items-center gap-1.5">
                            <div
                              className="h-1 flex-1 rounded-full overflow-hidden"
                              style={{
                                backgroundColor: 'rgba(255, 255, 255, 0.1)',
                                maxWidth: '60px',
                              }}
                            >
                              <div
                                className="h-full transition-all duration-300"
                                style={{
                                  width: `${(product.available / product.capacity) * 100}%`,
                                  backgroundColor: product.available > 0
                                    ? product.available / product.capacity > 0.3
                                      ? '#56c4f2'
                                      : '#f59e0b'
                                    : '#ef4444',
                                }}
                              />
                            </div>
                            <span
                              className="text-[9px] font-semibold"
                              style={{
                                color: product.available > 0
                                  ? product.available / product.capacity > 0.3
                                    ? '#56c4f2'
                                    : '#f59e0b'
                                  : '#ef4444',
                              }}
                            >
                              {Math.round((product.available / product.capacity) * 100)}%
                            </span>
                          </div>
                        </div>
                        <div
                          className="w-6 h-6 rounded-lg flex items-center justify-center flex-shrink-0"
                          style={{
                            backgroundColor: product.available > 0
                              ? "rgba(86, 196, 242, 0.3)"
                              : "rgba(108, 117, 125, 0.3)",
                            border: `1px solid ${product.available > 0 ? "rgba(86, 196, 242, 0.5)" : "rgba(108, 117, 125, 0.5)"}`,
                          }}
                        >
                          <ShoppingBag className="w-3 h-3 text-white" />
                        </div>
                      </div>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          </div>
        </div>
      ) : (
        <div
          className="flex-1 flex flex-col items-center justify-center rounded-xl"
          style={{
            backgroundColor: 'rgba(10, 20, 35, 0.5)',
            border: '1px dashed rgba(86, 196, 242, 0.3)',
          }}
        >
          <Store className="w-16 h-16 text-cyan-400/40 mb-4" />
          <p className="text-cyan-400/70 text-sm font-medium">Nenhum produto disponível</p>
          <p className="text-cyan-400/50 text-xs mt-1">Aguarde o abastecimento do estoque</p>
        </div>
      )}

      {selectedProduct && (
          <div
            className="fixed inset-0 flex items-center justify-center z-50 overlay-enter"
            onClick={closePurchaseModal}
          >
            <div
              className="rounded-xl border p-4 w-[520px] relative modal-enter"
              style={{
                borderColor: "rgba(86, 196, 242, 0.3)",
                backgroundColor: "rgba(15, 15, 25, 0.98)",
                boxShadow: "0 20px 50px rgba(0,0,0,0.7)",
              }}
              onClick={(e) => e.stopPropagation()}
            >
              <div className="flex items-center justify-between mb-3">
                <h3 className="text-lg font-bold text-white">Confirmar Pedido</h3>
                <button
                  onClick={closePurchaseModal}
                  className="w-7 h-7 rounded-lg flex items-center justify-center transition-colors hover:bg-red-500/20"
                  style={{
                    backgroundColor: "rgba(239, 68, 68, 0.1)",
                    border: "1px solid rgba(239, 68, 68, 0.3)",
                  }}
                >
                  <X className="w-3.5 h-3.5 text-red-400" />
                </button>
              </div>

              <div className="flex gap-4 mb-4">
                <div
                  className="w-24 h-24 rounded-lg flex-shrink-0 flex items-center justify-center overflow-hidden"
                  style={{
                    backgroundColor: "rgba(86, 196, 242, 0.15)",
                    border: "1px solid rgba(86, 196, 242, 0.2)",
                  }}
                >
                  <img
                    src={getProductImageUrl(selectedProduct)}
                    alt={selectedProduct.name}
                    className="w-full h-full object-contain"
                    onError={(e) => {
                      e.currentTarget.src = DEFAULT_IMAGE
                    }}
                  />
                </div>
                <div className="flex-1 min-w-0">
                  <h4 className="text-base font-bold text-white mb-1 line-clamp-1">{selectedProduct.name}</h4>
                  <p className="text-xs text-cyan-400/60 mb-2 line-clamp-2">{selectedProduct.description}</p>
                  <div className="flex items-center justify-between mb-2 gap-2">
                    <div className="min-w-0">
                      <ComboPriceBlock
                        product={selectedProduct}
                        hasStaffOnDuty={data?.hasStaffOnDuty}
                        size="md"
                      />
                    </div>
                    <span
                      className="text-[10px] font-bold px-2 py-0.5 rounded"
                      style={{
                        color: selectedProduct.available > 0
                          ? selectedProduct.available / selectedProduct.capacity > 0.3
                            ? '#56c4f2'
                            : '#f59e0b'
                          : '#ef4444',
                        backgroundColor: selectedProduct.available > 0
                          ? selectedProduct.available / selectedProduct.capacity > 0.3
                            ? 'rgba(86, 196, 242, 0.15)'
                            : 'rgba(245, 158, 11, 0.15)'
                          : 'rgba(239, 68, 68, 0.15)',
                      }}
                    >
                      {selectedProduct.available} disponíveis
                    </span>
                  </div>
                  <div
                    className="h-1 rounded-full overflow-hidden"
                    style={{ backgroundColor: 'rgba(255, 255, 255, 0.1)' }}
                  >
                    <div
                      className="h-full transition-all duration-300"
                      style={{
                        width: `${(selectedProduct.available / selectedProduct.capacity) * 100}%`,
                        backgroundColor: selectedProduct.available > 0
                          ? selectedProduct.available / selectedProduct.capacity > 0.3
                            ? '#56c4f2'
                            : '#f59e0b'
                          : '#ef4444',
                      }}
                    />
                  </div>
                </div>
              </div>

              <div className="flex items-center justify-between mb-4 p-3 rounded-lg" style={{
                backgroundColor: "rgba(20, 30, 50, 0.5)",
                border: "1px solid rgba(86, 196, 242, 0.2)",
              }}>
                <span className="text-xs font-medium text-cyan-400/80">Quantidade:</span>
                <div className="flex items-center gap-2">
                  <button
                    onClick={() => handleQuantityChange(quantity - 1)}
                    disabled={quantity <= 1}
                    className="w-8 h-8 rounded-lg flex items-center justify-center transition-colors disabled:opacity-30 disabled:cursor-not-allowed"
                    style={{
                      backgroundColor: "rgba(239, 68, 68, 0.15)",
                      border: "1px solid rgba(239, 68, 68, 0.3)",
                    }}
                  >
                    <Minus className="w-3.5 h-3.5 text-red-400" />
                  </button>
                  <div
                    className="w-12 h-8 rounded-lg flex items-center justify-center font-bold text-white text-sm"
                    style={{
                      backgroundColor: "rgba(86, 196, 242, 0.2)",
                      border: "1px solid rgba(86, 196, 242, 0.4)",
                    }}
                  >
                    {quantity}
                  </div>
                  <button
                    onClick={() => handleQuantityChange(quantity + 1)}
                    disabled={quantity >= selectedProduct.available}
                    className="w-8 h-8 rounded-lg flex items-center justify-center transition-colors disabled:opacity-30 disabled:cursor-not-allowed"
                    style={{
                      backgroundColor: "rgba(86, 196, 242, 0.15)",
                      border: "1px solid rgba(86, 196, 242, 0.3)",
                    }}
                  >
                    <Plus className="w-3.5 h-3.5 text-cyan-400" />
                  </button>
                </div>
              </div>

              <div className="flex items-center justify-between mb-4 pb-4 border-b" style={{
                borderColor: "rgba(86, 196, 242, 0.2)",
              }}>
                <span className="text-sm font-semibold text-white">Total:</span>
                <span className="text-xl font-black text-white">
                  R$ {formatBRL(selectedProduct.price * quantity)}
                </span>
              </div>

              <div className="flex gap-2">
                <button
                  onClick={closePurchaseModal}
                  className="flex-1 py-2.5 text-sm font-semibold rounded-lg transition-colors"
                  style={{
                    backgroundColor: "rgba(108, 117, 125, 0.15)",
                    border: "1px solid rgba(108, 117, 125, 0.3)",
                    color: "#ffffff",
                  }}
                >
                  Cancelar
                </button>
                <button
                  disabled={processing || selectedProduct.available <= 0}
                  onClick={confirmPurchase}
                  className="flex-1 py-2.5 text-sm font-bold flex items-center justify-center gap-2 rounded-lg transition-colors disabled:opacity-50 disabled:cursor-not-allowed"
                  style={{
                    backgroundColor: "rgba(86, 196, 242, 0.25)",
                    border: "1px solid rgba(86, 196, 242, 0.5)",
                    color: "#ffffff",
                  }}
                >
                  {processing ? (
                    <div className="w-4 h-4 border-2 border-white border-t-transparent rounded-full animate-spin"></div>
                  ) : (
                    <>
                      <ShoppingBag className="w-4 h-4" />
                      Confirmar
                    </>
                  )}
                </button>
              </div>
            </div>
          </div>
        )}
    </div>
  )
}

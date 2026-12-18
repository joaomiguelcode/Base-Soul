import { useState, useEffect, useCallback } from "react"
import { TrendingUp, TrendingDown, DollarSign, Clock, ArrowUpRight, ArrowDownLeft, History, X } from "lucide-react"
import { nuiRequest } from "@/lib/nui"

interface TotemBankProps {
  restaurantId: number
}

interface BankTransaction {
  id: number
  type: "deposit" | "withdraw" | "sale"
  amount: number
  description: string
  date: string
  user_id?: number
}

interface BankData {
  balance: number
  transactions: BankTransaction[]
  restaurant: {
    id: number
    name: string
  }
}

export function TotemBank({ restaurantId }: TotemBankProps) {
  const [data, setData] = useState<BankData | null>(null)
  const [loading, setLoading] = useState(true)
  const [amount, setAmount] = useState("")
  const [processing, setProcessing] = useState(false)
  const [actionType, setActionType] = useState<"deposit" | "withdraw" | null>(null)
  const [showHistory, setShowHistory] = useState(false)

  const fetchBankData = useCallback(async () => {
    setLoading(true)
    const response = await nuiRequest('getTotemBank', { restaurantId })
    
    if (response?.success) {
      setData(response.data)
    }
    
    setLoading(false)
  }, [restaurantId])

  useEffect(() => {
    fetchBankData()
  }, [fetchBankData])

  const handleAction = async (type: "deposit" | "withdraw") => {
    const value = parseFloat(amount.replace(/[^\d,]/g, "").replace(",", "."))
    
    if (!value || value <= 0) {
      return
    }

    setProcessing(true)
    setActionType(type)

    const response = await nuiRequest('totemBankAction', {
      restaurantId,
      type,
      amount: value
    })

    if (response?.success) {
      setAmount("")
      await fetchBankData()
    }

    setProcessing(false)
    setActionType(null)
  }

  const formatCurrency = (value: number) => {
    return new Intl.NumberFormat("pt-BR", {
      style: "currency",
      currency: "BRL",
      minimumFractionDigits: 2
    }).format(value)
  }

  const formatDate = (dateString: string) => {
    try {
      const date = new Date(dateString)
      return new Intl.DateTimeFormat("pt-BR", {
        day: "2-digit",
        month: "2-digit",
        year: "numeric",
        hour: "2-digit",
        minute: "2-digit"
      }).format(date)
    } catch {
      return dateString
    }
  }

  if (loading) {
    return (
      <div className="flex-1 flex items-center justify-center">
        <div className="text-center">
          <div className="w-10 h-10 border-2 border-cyan-400 border-t-transparent rounded-full animate-spin mx-auto mb-4"></div>
          <p className="text-cyan-400/60 text-sm">Carregando dados do banco...</p>
        </div>
      </div>
    )
  }

  if (!data) {
    return (
      <div className="flex-1 flex items-center justify-center">
        <div className="text-center">
          <DollarSign className="w-12 h-12 text-cyan-400/30 mx-auto mb-3" />
          <p className="text-cyan-400/60 text-sm">Erro ao carregar dados do banco</p>
        </div>
      </div>
    )
  }

  if (showHistory) {
    return (
      <div className="h-full flex flex-col p-4 gap-4">
        {/* Header do Histórico */}
        <div className="flex items-center justify-between">
          <div className="flex items-center gap-3">
            <button
              onClick={() => setShowHistory(false)}
              className="w-8 h-8 rounded-lg flex items-center justify-center transition-all"
              style={{
                backgroundColor: "rgba(86, 196, 242, 0.1)",
                border: "1px solid rgba(86, 196, 242, 0.3)",
              }}
            >
              <X className="w-4 h-4 text-cyan-400" />
            </button>
            <div>
              <h3 className="text-lg font-bold text-white flex items-center gap-2">
                <History className="w-5 h-5 text-cyan-400" />
                Histórico de Transações
              </h3>
              <p className="text-xs text-cyan-400/60 mt-0.5">{data.restaurant.name}</p>
            </div>
          </div>
        </div>

        {/* Lista de Transações */}
        <div className="flex-1 overflow-y-auto custom-scrollbar pr-1">
          {data.transactions.length === 0 ? (
            <div className="flex items-center justify-center py-12">
              <div className="text-center">
                <Clock className="w-14 h-14 text-cyan-400/30 mx-auto mb-4" />
                <p className="text-cyan-400/60 text-sm">Nenhuma transação registrada</p>
              </div>
            </div>
          ) : (
            <div className="space-y-3">
              {data.transactions.map((transaction) => (
                <div
                  key={transaction.id}
                  className="rounded-lg p-4 border"
                  style={{
                    backgroundColor: "rgba(15, 25, 40, 0.6)",
                    borderColor: "rgba(86, 196, 242, 0.2)",
                  }}
                >
                  <div className="flex items-start justify-between gap-3">
                    <div className="flex items-start gap-3 flex-1 min-w-0">
                      <div
                        className="w-10 h-10 rounded-lg flex items-center justify-center flex-shrink-0"
                        style={{
                          backgroundColor:
                            transaction.type === "deposit" || transaction.type === "sale"
                              ? "rgba(16, 185, 129, 0.15)"
                              : "rgba(239, 68, 68, 0.15)",
                        }}
                      >
                        {transaction.type === "deposit" || transaction.type === "sale" ? (
                          <ArrowDownLeft className="w-5 h-5 text-green-400" />
                        ) : (
                          <ArrowUpRight className="w-5 h-5 text-red-400" />
                        )}
                      </div>
                      <div className="flex-1 min-w-0">
                        <p className="text-sm font-medium text-white break-words">
                          {transaction.description}
                        </p>
                        <p className="text-xs text-gray-400 mt-1">{formatDate(transaction.date)}</p>
                      </div>
                    </div>
                    <div className="flex-shrink-0">
                      <p
                        className="text-base font-bold"
                        style={{
                          color:
                            transaction.type === "deposit" || transaction.type === "sale"
                              ? "#10b981"
                              : "#ef4444",
                        }}
                      >
                        {transaction.type === "deposit" || transaction.type === "sale" ? "+" : "-"}
                        {formatCurrency(transaction.amount)}
                      </p>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          )}
        </div>
      </div>
    )
  }

  return (
    <div className="h-full flex flex-col p-4 gap-4">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h3 className="text-lg font-bold text-white">Banco do Totem</h3>
          <p className="text-xs text-cyan-400/60 mt-0.5">{data.restaurant.name}</p>
        </div>
      </div>

      {/* Saldo */}
      <div
        className="rounded-xl p-5 border"
        style={{
          backgroundColor: "rgba(15, 25, 40, 0.6)",
          borderColor: "rgba(86, 196, 242, 0.25)",
        }}
      >
        <div className="flex items-center justify-between mb-2">
          <span className="text-xs text-gray-400 uppercase tracking-wider">Saldo Atual</span>
          <DollarSign className="w-5 h-5 text-cyan-400/60" />
        </div>
        <p className="text-3xl font-bold text-white">{formatCurrency(data.balance)}</p>
      </div>

      {/* Operações */}
      <div className="flex flex-col gap-3">
        <div className="flex items-center gap-2">
          <input
            type="text"
            value={amount}
            onChange={(e) => {
              const value = e.target.value.replace(/[^\d,]/g, "")
              setAmount(value)
            }}
            placeholder="Valor"
            disabled={processing}
            className="flex-1 h-10 px-3 rounded-lg text-sm font-medium text-white placeholder-gray-500"
            style={{
              backgroundColor: "rgba(0, 0, 0, 0.4)",
              border: "1px solid rgba(86, 196, 242, 0.3)",
            }}
          />
        </div>
        <div className="flex items-center gap-2">
          <button
            onClick={() => handleAction("deposit")}
            disabled={processing || !amount || parseFloat(amount.replace(",", ".")) <= 0}
            className="flex-1 h-10 rounded-lg text-sm font-semibold flex items-center justify-center gap-2 transition-all disabled:opacity-50 disabled:cursor-not-allowed"
            style={{
              backgroundColor: "rgba(16, 185, 129, 0.15)",
              border: "1px solid rgba(16, 185, 129, 0.4)",
              color: "#10b981",
            }}
          >
            {processing && actionType === "deposit" ? (
              <div className="w-4 h-4 border-2 border-current border-t-transparent rounded-full animate-spin" />
            ) : (
              <>
                <TrendingUp className="w-4 h-4" />
                Depositar
              </>
            )}
          </button>
          <button
            onClick={() => handleAction("withdraw")}
            disabled={processing || !amount || parseFloat(amount.replace(",", ".")) <= 0 || parseFloat(amount.replace(",", ".")) > data.balance}
            className="flex-1 h-10 rounded-lg text-sm font-semibold flex items-center justify-center gap-2 transition-all disabled:opacity-50 disabled:cursor-not-allowed"
            style={{
              backgroundColor: "rgba(239, 68, 68, 0.15)",
              border: "1px solid rgba(239, 68, 68, 0.4)",
              color: "#ef4444",
            }}
          >
            {processing && actionType === "withdraw" ? (
              <div className="w-4 h-4 border-2 border-current border-t-transparent rounded-full animate-spin" />
            ) : (
              <>
                <TrendingDown className="w-4 h-4" />
                Sacar
              </>
            )}
          </button>
        </div>
      </div>

      {/* Botão Ver Histórico */}
      <button
        onClick={() => setShowHistory(true)}
        className="w-full h-10 rounded-lg text-sm font-semibold flex items-center justify-center gap-2 transition-all"
        style={{
          backgroundColor: "rgba(86, 196, 242, 0.15)",
          border: "1px solid rgba(86, 196, 242, 0.4)",
          color: "#ffffff",
        }}
      >
        <History className="w-4 h-4" />
        Ver Histórico de Transações
        {data.transactions.length > 0 && (
          <span className="text-xs px-2 py-0.5 rounded-full" style={{ backgroundColor: "rgba(86, 196, 242, 0.2)" }}>
            {data.transactions.length}
          </span>
        )}
      </button>
    </div>
  )
}

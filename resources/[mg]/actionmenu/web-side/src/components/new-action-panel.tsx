import type React from "react"
import { useState, useEffect } from "react"
import { motion, AnimatePresence } from "framer-motion"
import { usePoliceStore } from "@/lib/store"
import { fetchNui } from "@/lib/fivem"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Users, Target, Circle, Square, Hexagon } from "lucide-react"

interface NewActionPanelProps {
  onBack: () => void
}

interface ActionTypesBySize {
  Pequena?: string[]
  Media?: string[]
  Grande?: string[]
}

const sizeConfig = {
  Pequena: {
    label: "Pequena",
    icon: Circle,
    color: "rgba(86, 196, 242, 0.9)",
    description: "Ações menores"
  },
  Media: {
    label: "Média",
    icon: Square,
    color: "rgba(86, 196, 242, 0.9)",
    description: "Ações intermediárias"
  },
  Grande: {
    label: "Grande",
    icon: Hexagon,
    color: "rgba(239, 68, 68, 0.9)",
    description: "Ações de grande escala"
  }
}

export function NewActionPanel({ onBack }: NewActionPanelProps) {
  const { createAction, getActionTypes } = usePoliceStore()
  const [formData, setFormData] = useState({
    name: "",
    radio: "",
    memberLimit: 13,
  })
  const [actionTypesBySize, setActionTypesBySize] = useState<ActionTypesBySize>({})
  const [loadingTypes, setLoadingTypes] = useState(false)
  const [selectedSize, setSelectedSize] = useState<string>("")

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()

    if (!formData.name || !formData.radio || !formData.memberLimit) {
      return
    }

    const success = await createAction({
      name: formData.name,
      radio: formData.radio,
      memberLimit: formData.memberLimit,
    })

    if (success) {
      setFormData({ name: "", radio: "", memberLimit: 13 })
      setSelectedSize("")
      const isFiveM = typeof (window as any).GetParentResourceName === 'function'
      if (isFiveM) {
        fetchNui('police:requestDataUpdate').catch(() => {})
      } 
      setTimeout(() => {
        onBack()
      }, 300)
    }
  }

  const handleSizeChange = (size: string) => {
    setSelectedSize(size)
    setFormData((prev) => ({ ...prev, name: "" }))
  }

  const handleChange = (field: string, value: string | number) => {
    setFormData((prev) => ({ ...prev, [field]: value }))
  }

  useEffect(() => {
    setLoadingTypes(true)
    getActionTypes()
      .then((res) => {
        if (res && res.ok && res.types) {
          setActionTypesBySize(res.types as ActionTypesBySize)
        }
        setLoadingTypes(false)
      })
      .catch(() => {
        setLoadingTypes(false)
      })
  }, [getActionTypes])

  const getAvailableActions = () => {
    if (!selectedSize) return []
    return actionTypesBySize[selectedSize as keyof ActionTypesBySize] || []
  }

  const isFormValid = formData.name && formData.radio && formData.memberLimit > 0

  return (
    <div className="h-full flex flex-col">
      {/* Header */}
      <motion.div
        initial={{ opacity: 0, y: -10 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.3 }}
        className="mb-2"
      >
        <h2 className="text-white font-bold text-lg tracking-wide">Nova Ação</h2>
      </motion.div>
      
      <form onSubmit={handleSubmit} className="flex-1 overflow-y-auto custom-scrollbar pr-2">
        <div className="space-y-2">
          {/* Seleção de Tamanho */}
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.3 }}
          >
            <label className="text-gray-400 text-[10px] uppercase tracking-wider block mb-1.5">
              Tamanho da Ação
            </label>
            <div className="grid grid-cols-3 gap-2">
              {Object.entries(sizeConfig).map(([key, config], index) => {
                const Icon = config.icon
                const isSelected = selectedSize === key
                
                return (
                  <motion.button
                    key={key}
                    type="button"
                    onClick={() => handleSizeChange(key)}
                    disabled={loadingTypes}
                    className="p-2 rounded-lg flex flex-col items-center justify-center gap-1 transition-all"
                    style={{
                      background: isSelected 
                        ? 'linear-gradient(135deg, rgba(86, 196, 242, 0.3) 0%, rgba(70, 160, 200, 0.2) 100%)'
                        : 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                      border: `1.5px solid ${isSelected ? 'rgba(86, 196, 242, 0.5)' : 'rgba(86, 196, 242, 0.3)'}`,
                      opacity: loadingTypes ? 0.5 : 1,
                    }}
                    initial={{ opacity: 0, scale: 0.9 }}
                    animate={{ opacity: loadingTypes ? 0.5 : 1, scale: 1 }}
                    transition={{ duration: 0.2, delay: index * 0.05 }}
                    whileTap={{ scale: 0.95 }}
                  >
                    <Icon 
                      className="w-4 h-4" 
                      style={{ color: isSelected ? config.color : 'rgba(255, 255, 255, 0.7)' }} 
                    />
                    <span className="text-white text-[10px] font-semibold text-center">
                      {config.label}
                    </span>
                  </motion.button>
                )
              })}
            </div>
          </motion.div>

          {/* Seleção de Tipo de Ação */}
          <AnimatePresence>
            {selectedSize && getAvailableActions().length > 0 && (
              <motion.div
                initial={{ opacity: 0, height: 0 }}
                animate={{ opacity: 1, height: "auto" }}
                exit={{ opacity: 0, height: 0 }}
                transition={{ duration: 0.2 }}
              >
                <label className="text-gray-400 text-[10px] uppercase tracking-wider block mb-1.5">
                  Tipo de Ação
                </label>
                <div className="grid grid-cols-3 gap-1.5">
                  {getAvailableActions().map((type, index) => {
                    const isSelected = formData.name === type
                    
                    return (
                      <motion.button
                        key={type}
                        type="button"
                        onClick={() => handleChange("name", type)}
                        className="p-2 rounded-lg text-left transition-all"
                        style={{
                          background: isSelected 
                            ? 'linear-gradient(135deg, rgba(86, 196, 242, 0.25) 0%, rgba(70, 160, 200, 0.15) 100%)'
                            : 'linear-gradient(135deg, rgba(20, 35, 55, 0.6) 0%, rgba(15, 25, 40, 0.7) 100%)',
                          border: `1px solid ${isSelected ? 'rgba(86, 196, 242, 0.5)' : 'rgba(86, 196, 242, 0.2)'}`,
                        }}
                        initial={{ opacity: 0, scale: 0.95 }}
                        animate={{ opacity: 1, scale: 1 }}
                        transition={{ duration: 0.15, delay: index * 0.03 }}
                        whileHover={{ scale: 1.02 }}
                        whileTap={{ scale: 0.98 }}
                      >
                        <div className="flex items-center gap-1.5">
                          <Target 
                            className="w-3 h-3 flex-shrink-0" 
                            style={{ color: isSelected ? 'rgba(86, 196, 242, 1)' : 'rgba(255, 255, 255, 0.6)' }} 
                          />
                          <span 
                            className="text-xs font-medium truncate"
                            style={{ color: isSelected ? '#fff' : 'rgba(255, 255, 255, 0.8)' }}
                          >
                            {type}
                          </span>
                        </div>
                      </motion.button>
                    )
                  })}
                </div>
              </motion.div>
            )}
          </AnimatePresence>

          {/* Campo Rádio */}
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.3, delay: 0.1 }}
          >
            <label className="text-gray-400 text-[10px] uppercase tracking-wider block mb-1.5">
              Frequência do Rádio
            </label>
            <Input
              placeholder="Ex: 919, 920, 921..."
              value={formData.radio}
              onChange={(e) => handleChange("radio", e.target.value)}
              required
              className="py-2 text-xs"
            />
          </motion.div>

          {/* Limite de Membros - Slider */}
          <motion.div
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            transition={{ duration: 0.3, delay: 0.2 }}
            className="rounded-lg p-2"
            style={{
              background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
              border: '1.5px solid rgba(86, 196, 242, 0.3)',
            }}
          >
            <div className="flex items-center justify-between mb-1.5">
              <div className="flex items-center gap-1.5">
                <Users className="w-3 h-3" style={{ color: 'rgba(86, 196, 242, 0.9)' }} />
                <p className="text-gray-400 text-[10px] uppercase tracking-wider">Limite de Membros</p>
              </div>
              <p 
                className="text-base font-bold"
                style={{ color: 'rgba(86, 196, 242, 1)' }}
              >
                {formData.memberLimit}
              </p>
            </div>
            <input
              type="range"
              min={1}
              max={50}
              value={formData.memberLimit}
              onChange={(e) => handleChange("memberLimit", Number(e.target.value))}
              className="w-full h-1 rounded-full appearance-none cursor-pointer"
              style={{
                background: `linear-gradient(90deg, rgba(86, 196, 242, 0.6) 0%, rgba(86, 196, 242, 0.6) ${((formData.memberLimit - 1) / 49) * 100}%, rgba(86, 196, 242, 0.1) ${((formData.memberLimit - 1) / 49) * 100}%, rgba(86, 196, 242, 0.1) 100%)`,
              }}
            />
            <div className="flex justify-between text-[9px] text-gray-500 mt-0.5">
              <span>1</span>
              <span>50</span>
            </div>
          </motion.div>
        </div>
        
        {/* Botão de Ação */}
        <motion.div
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.3, delay: 0.3 }}
          className="mt-2 pt-2 border-t"
          style={{ borderColor: 'rgba(86, 196, 242, 0.2)' }}
        >
          <Button
            type="submit"
            className="w-full"
            size="sm"
            disabled={!isFormValid}
            style={{
              opacity: isFormValid ? 1 : 0.5,
              cursor: isFormValid ? 'pointer' : 'not-allowed',
            }}
          >
            Criar Ação
          </Button>
        </motion.div>
      </form>
    </div>
  )
}

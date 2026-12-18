"use client"

import type React from "react"

import { useState } from "react"
import { usePoliceStore } from "@/lib/store"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import { Dialog, DialogContent, DialogHeader, DialogTitle } from "@/components/ui/dialog"
import { Plus } from "lucide-react"

interface NewActionModalProps {
  isOpen: boolean
  onClose: () => void
}

export function NewActionModal({ isOpen, onClose }: NewActionModalProps) {
  const { createAction, currentUser } = usePoliceStore()
  const [formData, setFormData] = useState({
    name: "",
    radio: "",
    memberLimit: "",
  })

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()

    if (!formData.name || !formData.radio || !formData.memberLimit) {
      return
    }

    createAction({
      name: formData.name,
      radio: formData.radio,
      memberLimit: Number.parseInt(formData.memberLimit),
      createdBy: currentUser,
    })

    setFormData({ name: "", radio: "", memberLimit: "" })
    onClose()
  }

  const handleChange = (field: string, value: string) => {
    setFormData((prev) => ({ ...prev, [field]: value }))
  }

  return (
    <Dialog open={isOpen} onOpenChange={onClose}>
      <DialogContent
        className="text-white max-w-sm sm:max-w-md mx-4"
        style={{
          backgroundColor: "rgba(13, 13, 13, 0.95)",
          borderColor: "rgba(0, 188, 125, 0.3)",
        }}
      >
        <DialogHeader>
          <DialogTitle className="text-lg sm:text-xl font-semibold flex items-center gap-2">
            <Plus className="w-5 h-5" style={{ color: "rgba(0, 188, 125, 0.9)" }} />
            Nova Ação Policial
          </DialogTitle>
        </DialogHeader>

        <form onSubmit={handleSubmit} className="space-y-4">
          <div className="space-y-2">
            <Label htmlFor="name" className="text-sm font-medium text-gray-300">
              Nome da Ação
            </Label>
            <Input
              id="name"
              type="text"
              placeholder="Ex: Paleto, Banco Central, Galinheiro.."
              value={formData.name}
              onChange={(e) => handleChange("name", e.target.value)}
              className="text-white placeholder-gray-400 border focus:ring-2 focus:ring-opacity-50 rounded-md"
              style={{
                backgroundColor: "rgba(30, 30, 30, 0.8)",
                borderColor: "rgba(0, 188, 125, 0.5)",
                focusRingColor: "rgba(0, 188, 125, 0.5)",
              }}
              required
            />
          </div>

          <div className="space-y-2">
            <Label htmlFor="radio" className="text-sm font-medium text-gray-300">
              Frequência do Rádio
            </Label>
            <Input
              id="radio"
              type="text"
              placeholder="Ex: 919, 920, 921..."
              value={formData.radio}
              onChange={(e) => handleChange("radio", e.target.value)}
              className="text-white placeholder-gray-400 border focus:ring-2 focus:ring-opacity-50 rounded-md"
              style={{
                backgroundColor: "rgba(30, 30, 30, 0.8)",
                borderColor: "rgba(0, 188, 125, 0.5)",
                focusRingColor: "rgba(0, 188, 125, 0.5)",
              }}
              required
            />
          </div>

          <div className="space-y-2">
            <Label htmlFor="memberLimit" className="text-sm font-medium text-gray-300">
              Limite de Membros
            </Label>
            <Input
              id="memberLimit"
              type="number"
              min="1"
              max="50"
              placeholder="Ex: 13"
              value={formData.memberLimit}
              onChange={(e) => handleChange("memberLimit", e.target.value)}
              className="text-white placeholder-gray-400 border focus:ring-2 focus:ring-opacity-50 rounded-md"
              style={{
                backgroundColor: "rgba(30, 30, 30, 0.8)",
                borderColor: "rgba(0, 188, 125, 0.5)",
                focusRingColor: "rgba(0, 188, 125, 0.5)",
              }}
              required
            />
          </div>

          <div className="flex flex-col sm:flex-row gap-3 pt-4">
            <Button
              type="button"
              variant="outline"
              onClick={onClose}
              className="flex-1 text-gray-300 bg-transparent hover:opacity-80 rounded-md"
              style={{
                borderColor: "rgba(0, 188, 125, 0.4)",
                color: "rgba(0, 188, 125, 0.7)",
              }}
            >
              Cancelar
            </Button>
            <Button
              type="submit"
              className="flex-1 text-white hover:opacity-80 rounded-md"
              style={{ backgroundColor: "rgba(0, 188, 125, 0.9)" }}
            >
              Criar Ação
            </Button>
          </div>
        </form>
      </DialogContent>
    </Dialog>
  )
}

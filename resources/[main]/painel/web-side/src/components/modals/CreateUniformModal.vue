<script setup lang="ts">
import { ref, watch } from 'vue'
import type { CreateUniformPiecePayload } from '../../types'
import { UNIFORM_PIECE_TYPES } from '../../types'

const props = defineProps<{
  show: boolean
}>()

const emit = defineEmits<{
  confirm: [payload: { name: string; pieces: CreateUniformPiecePayload[] }]
  close: []
}>()

interface PieceRow {
  id: string
  type: string
  number: string
  color: string
  numberFemale: string
  colorFemale: string
}

const name = ref('')
const pieces = ref<PieceRow[]>([])
const openPieceDropdown = ref<number | null>(null)
const dropdownRect = ref<{ top: number; left: number; width: number } | null>(null)

watch(() => props.show, (visible) => {
  if (visible) {
    name.value = ''
    pieces.value = []
    openPieceDropdown.value = null
    dropdownRect.value = null
  }
})

function addPiece() {
  pieces.value = [
    ...pieces.value,
    {
      id: `piece_${Date.now()}`,
      type: UNIFORM_PIECE_TYPES[0]?.value ?? '',
      number: '',
      color: '',
      numberFemale: '',
      colorFemale: '',
    },
  ]
}

function removePiece(index: number) {
  pieces.value = pieces.value.filter((_, i) => i !== index)
  if (openPieceDropdown.value === index) {
    openPieceDropdown.value = null
    dropdownRect.value = null
  } else if (openPieceDropdown.value != null && openPieceDropdown.value > index) {
    openPieceDropdown.value--
  }
}

function updatePieceType(index: number, type: string) {
  const next = [...pieces.value]
  next[index] = { ...next[index], type }
  pieces.value = next
  openPieceDropdown.value = null
  dropdownRect.value = null
}

function updatePieceNumber(index: number, value: string) {
  const next = [...pieces.value]
  next[index] = { ...next[index], number: value }
  pieces.value = next
}

function updatePieceColor(index: number, value: string) {
  const next = [...pieces.value]
  next[index] = { ...next[index], color: value }
  pieces.value = next
}

function updatePieceNumberFemale(index: number, value: string) {
  const next = [...pieces.value]
  next[index] = { ...next[index], numberFemale: value }
  pieces.value = next
}

function updatePieceColorFemale(index: number, value: string) {
  const next = [...pieces.value]
  next[index] = { ...next[index], colorFemale: value }
  pieces.value = next
}

function getTypeLabel(value: string) {
  return UNIFORM_PIECE_TYPES.find((o) => o.value === value)?.label ?? 'Selecionar...'
}

function togglePieceDropdown(index: number, e: MouseEvent) {
  if (openPieceDropdown.value === index) {
    openPieceDropdown.value = null
    dropdownRect.value = null
    return
  }
  const el = (e.currentTarget as HTMLElement)?.getBoundingClientRect()
  if (el) {
    dropdownRect.value = { top: el.bottom + 4, left: el.left, width: Math.max(el.width, 140) }
  }
  openPieceDropdown.value = index
}

function onSubmit() {
  const trimmedName = name.value.trim()
  if (!trimmedName) return
  const validPieces: CreateUniformPiecePayload[] = []
  for (const p of pieces.value) {
    if (!p.type) continue
    const number = Math.max(0, parseInt(p.number, 10) || 0)
    const color = Math.max(0, parseInt(p.color, 10) || 0)
    const numberFemale = Math.max(0, parseInt(p.numberFemale, 10) || 0)
    const colorFemale = Math.max(0, parseInt(p.colorFemale, 10) || 0)
    validPieces.push({
      type: p.type,
      number,
      color,
      numberFemale,
      colorFemale,
    })
  }
  emit('confirm', { name: trimmedName, pieces: validPieces })
}
</script>

<template>
  <div
    v-show="show"
    class="fixed inset-0 z-10 flex items-center justify-center rounded-2xl"
    style="background: transparent;"
    @click.self="emit('close')"
  >
    <div
      class="w-full max-w-[380px] rounded-xl border p-4 panel-glass custom-scrollbar max-h-[85vh] overflow-y-auto"
      style="border-color: rgba(20, 129, 165, 0.4);"
      @click="openPieceDropdown = null; dropdownRect = null"
    >
      <h3 class="mb-3 text-sm font-semibold" style="color: #7dd3fc;">Criar uniforme</h3>
      <div class="mb-3">
        <label class="mb-1 block text-[10px] font-medium" style="color: #64748b;">Título do uniforme</label>
        <input
          v-model="name"
          type="text"
          placeholder="Ex: Uniforme 1"
          class="panel-input h-8 w-full rounded-md border px-2.5 text-xs"
          style="border-color: rgba(20, 129, 165, 0.35); background: rgba(10, 12, 18, 0.6); color: #e2e8f0;"
        />
      </div>
      <div class="mb-3">
        <div class="mb-1.5 flex items-center justify-between">
          <label class="text-[10px] font-medium" style="color: #64748b;">Peças</label>
          <button
            type="button"
            class="text-[10px] font-medium transition hover:opacity-90"
            style="color: #1481a5;"
            @click="addPiece"
          >
            + Adicionar peça
          </button>
        </div>
        <div class="space-y-2">
          <div
            v-for="(piece, index) in pieces"
            :key="piece.id"
            class="flex flex-wrap items-center gap-2 rounded-md border px-2 py-2"
            style="border-color: rgba(20, 129, 165, 0.25); background: rgba(10, 12, 18, 0.4);"
          >
            <div class="flex min-w-0 flex-1 flex-wrap items-center gap-2">
              <div class="relative min-w-0 flex-1" style="min-width: 8rem;" @click.stop>
                <label class="mb-0.5 block text-[9px] font-medium" style="color: #64748b;">Tipo</label>
                <button
                  type="button"
                  class="flex w-full cursor-pointer items-center justify-between gap-1.5 rounded-md border px-2.5 py-1.5 text-left text-xs transition"
                  style="border-color: rgba(20, 129, 165, 0.35); background: rgba(10, 12, 18, 0.6); color: #e2e8f0; min-height: 1.75rem;"
                  :style="openPieceDropdown === index ? { borderColor: 'rgba(20, 129, 165, 0.6)', boxShadow: '0 0 0 2px rgba(20, 129, 165, 0.15)' } : {}"
                  @click="togglePieceDropdown(index, $event)"
                >
                  <span class="min-w-0 flex-1 truncate">{{ getTypeLabel(piece.type) }}</span>
                  <svg class="h-3.5 w-3.5 shrink-0 transition-transform" style="color: #94a3b8;" :class="{ 'rotate-180': openPieceDropdown === index }" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <path d="m6 9 6 6 6-6" />
                  </svg>
                </button>
              </div>
              <div class="flex flex-wrap gap-x-3 gap-y-1">
                <div class="shrink-0">
                  <label class="mb-0.5 block text-[9px] font-medium" style="color: #64748b;">M — Num</label>
                  <input
                    :value="piece.number"
                    type="text"
                    inputmode="numeric"
                    placeholder="0"
                    class="panel-input h-7 w-12 rounded-md border px-2 text-xs"
                    style="border-color: rgba(20, 129, 165, 0.35); background: rgba(10, 12, 18, 0.6); color: #e2e8f0;"
                    @input="updatePieceNumber(index, ($event.target as HTMLInputElement).value)"
                  />
                </div>
                <div class="shrink-0">
                  <label class="mb-0.5 block text-[9px] font-medium" style="color: #64748b;">M — Cor</label>
                  <input
                    :value="piece.color"
                    type="text"
                    inputmode="numeric"
                    placeholder="0"
                    class="panel-input h-7 w-12 rounded-md border px-2 text-xs"
                    style="border-color: rgba(20, 129, 165, 0.35); background: rgba(10, 12, 18, 0.6); color: #e2e8f0;"
                    @input="updatePieceColor(index, ($event.target as HTMLInputElement).value)"
                  />
                </div>
                <div class="shrink-0">
                  <label class="mb-0.5 block text-[9px] font-medium" style="color: #64748b;">F — Num</label>
                  <input
                    :value="piece.numberFemale"
                    type="text"
                    inputmode="numeric"
                    placeholder="0"
                    class="panel-input h-7 w-12 rounded-md border px-2 text-xs"
                    style="border-color: rgba(20, 129, 165, 0.35); background: rgba(10, 12, 18, 0.6); color: #e2e8f0;"
                    @input="updatePieceNumberFemale(index, ($event.target as HTMLInputElement).value)"
                  />
                </div>
                <div class="shrink-0">
                  <label class="mb-0.5 block text-[9px] font-medium" style="color: #64748b;">F — Cor</label>
                  <input
                    :value="piece.colorFemale"
                    type="text"
                    inputmode="numeric"
                    placeholder="0"
                    class="panel-input h-7 w-12 rounded-md border px-2 text-xs"
                    style="border-color: rgba(20, 129, 165, 0.35); background: rgba(10, 12, 18, 0.6); color: #e2e8f0;"
                    @input="updatePieceColorFemale(index, ($event.target as HTMLInputElement).value)"
                  />
                </div>
              </div>
            </div>
            <button
              type="button"
              class="h-6 w-6 shrink-0 self-center rounded text-[10px] transition hover:opacity-90"
              style="color: #94a3b8;"
              aria-label="Remover peça"
              @click="removePiece(index)"
            >
              ✕
            </button>
          </div>
        </div>
      </div>
      <Teleport to="body">
        <Transition name="dropdown">
          <div
            v-show="openPieceDropdown !== null && dropdownRect !== null"
            class="custom-scrollbar fixed z-[9999] max-h-40 overflow-auto rounded-md border py-1 shadow-lg"
            style="border-color: rgba(20, 129, 165, 0.5); background: #0f1419; box-shadow: 0 4px 20px rgba(0,0,0,0.5);"
            :style="dropdownRect ? { top: dropdownRect.top + 'px', left: dropdownRect.left + 'px', width: dropdownRect.width + 'px', minWidth: '8rem' } : {}"
          >
            <template v-if="openPieceDropdown !== null && pieces[openPieceDropdown]">
              <button
                v-for="opt in UNIFORM_PIECE_TYPES"
                :key="opt.value"
                type="button"
                class="flex w-full items-center px-3 py-2 text-left text-xs transition-colors hover:bg-[rgba(20,129,165,0.15)]"
                :class="pieces[openPieceDropdown].type === opt.value ? 'font-medium' : ''"
                :style="pieces[openPieceDropdown].type === opt.value ? { background: 'rgba(20, 129, 165, 0.2)', color: '#7dd3fc' } : { color: '#e2e8f0' }"
                @click="updatePieceType(openPieceDropdown, opt.value)"
              >
                {{ opt.label }}
              </button>
            </template>
          </div>
        </Transition>
      </Teleport>
      <div class="flex justify-end gap-1.5">
        <button type="button" class="h-7 rounded-md px-3 text-xs transition hover:opacity-80" style="color: #94a3b8;" @click="emit('close')">Cancelar</button>
        <button type="button" class="panel-btn-primary h-7 rounded-md px-3 text-xs font-medium" style="background: #1481a5; color: #fff;" @click="onSubmit">Criar</button>
      </div>
    </div>
  </div>
</template>

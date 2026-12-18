<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted } from 'vue'

interface UniformPiece {
  id: number | string
  label: string
}

interface Uniform {
  id: number | string
  name: string
  pieces?: UniformPiece[]
}

const props = defineProps<{
  uniforms: Uniform[]
}>()

const emit = defineEmits<{
  openCreateUniform: []
  equipUniform: [uniformId: number | string]
  equipUniformPiece: [uniformId: number | string, pieceId: string]
  removeUniform: [uniformId: number | string]
}>()

const pieceDropdownOpen = ref<number | string | null>(null)
const dropdownAnchor = ref<{ top: number; left: number; right: number; bottom: number } | null>(null)

const openDropdownUniform = computed(() =>
  pieceDropdownOpen.value != null
    ? props.uniforms.find((u) => u.id === pieceDropdownOpen.value) ?? null
    : null
)

function togglePieceDropdown(id: number | string, ev?: Event) {
  if (pieceDropdownOpen.value === id) {
    pieceDropdownOpen.value = null
    dropdownAnchor.value = null
    return
  }
  pieceDropdownOpen.value = id
  const el = ev?.currentTarget as HTMLElement | undefined
  dropdownAnchor.value = el ? el.getBoundingClientRect() : null
}

function closePieceDropdown() {
  pieceDropdownOpen.value = null
  dropdownAnchor.value = null
}

onMounted(() => {
  document.addEventListener('click', closePieceDropdown)
})
onUnmounted(() => {
  document.removeEventListener('click', closePieceDropdown)
})
</script>

<template>
  <div class="flex min-h-0 min-w-0 flex-1 flex-col gap-2 px-3 py-2">
    <!-- Bloco 1: Header (totais + botão Criar) — mesmo padrão de Membros -->
    <div
      class="flex flex-shrink-0 flex-wrap items-center justify-between gap-2 rounded-xl border p-1.5"
      style="border-color: rgba(20, 129, 165, 0.35); background: linear-gradient(135deg, rgba(20, 129, 165, 0.1) 0%, rgba(20, 129, 165, 0.04) 100%);"
    >
      <div
        class="flex min-w-0 flex-1 flex-wrap items-center gap-3 rounded-lg border px-3 py-1.5"
        style="border-color: rgba(20, 129, 165, 0.2); background: rgba(8, 12, 20, 0.6);"
      >
        <div class="flex items-center gap-1.5">
          <span class="text-[9px] font-medium uppercase tracking-wider" style="color: #64748b;">Uniformes cadastrados</span>
          <span class="text-sm font-semibold tracking-tight" style="color: #7dd3fc;">{{ uniforms.length }}</span>
        </div>
      </div>
      <button
        type="button"
        class="h-8 shrink-0 rounded-md px-4 text-xs font-medium"
        style="background: #1481a5; color: #fff;"
        @click="emit('openCreateUniform')"
      >
        Criar uniforme
      </button>
    </div>

    <div
      class="flex min-h-0 min-w-0 flex-1 flex-col overflow-hidden rounded-xl border p-1.5"
      style="border-color: rgba(20, 129, 165, 0.35); background: linear-gradient(135deg, rgba(20, 129, 165, 0.08) 0%, rgba(20, 129, 165, 0.03) 100%);"
    >
      <div
        class="flex min-h-0 flex-1 flex-col overflow-hidden rounded-lg border"
        style="border-color: rgba(20, 129, 165, 0.2); background: rgba(8, 12, 20, 0.6);"
      >
        <div class="flex shrink-0 items-center gap-2 border-b px-3 py-1.5" style="border-color: rgba(20, 129, 165, 0.2);">
          <h3 class="text-xs font-semibold" style="color: #7dd3fc;">Lista de uniformes</h3>
        </div>
        <div class="custom-scrollbar min-h-0 min-w-0 flex-1 overflow-auto">
          <table class="w-full min-w-[500px] text-left text-xs" style="table-layout: fixed;">
            <colgroup>
              <col style="width: 22%;" />
              <col style="width: 48%;" />
              <col style="width: 30%;" />
            </colgroup>
            <thead class="sticky top-0 z-10">
              <tr style="background: linear-gradient(180deg, rgba(20, 129, 165, 0.12) 0%, rgba(20, 129, 165, 0.06) 100%); color: #7dd3fc;">
                <th class="whitespace-nowrap px-2.5 py-1.5 text-left font-medium align-middle">Nome</th>
                <th class="whitespace-nowrap px-2.5 py-1.5 text-left font-medium align-middle">Peças</th>
                <th class="whitespace-nowrap px-2.5 py-1.5 text-right font-medium align-middle" aria-label="Ações"></th>
              </tr>
            </thead>
            <tbody style="color: #cbd5e1;">
              <tr
                v-for="uniform in uniforms"
                :key="uniform.id"
                class="panel-row-zebra border-t border-white/5"
              >
                <td class="whitespace-nowrap px-2.5 py-1.5 font-medium align-middle" style="color: #e2e8f0;">
                  {{ uniform.name }}
                </td>
                <td class="px-2.5 py-1.5 align-middle">
                  <div class="flex flex-wrap gap-1">
                    <span
                      v-for="piece in (uniform.pieces ?? [])"
                      :key="piece.id"
                      class="inline-block rounded-md px-1.5 py-0.5 text-[10px] font-medium"
                      style="background: rgba(20, 129, 165, 0.15); color: #7dd3fc;"
                    >
                      {{ piece.label }}
                    </span>
                  </div>
                </td>
                <td class="whitespace-nowrap px-2.5 py-1.5 text-right align-middle">
                  <div class="flex flex-nowrap items-center justify-end gap-1" @click.stop>
                    <button
                      type="button"
                      class="rounded px-2 py-1 text-[10px] font-medium hover:opacity-90"
                      style="background: rgba(20, 129, 165, 0.25); color: #7dd3fc;"
                      @click="emit('equipUniform', uniform.id)"
                    >
                      Equipar tudo
                    </button>
                    <button
                      type="button"
                      class="flex h-7 w-7 shrink-0 items-center justify-center rounded hover:opacity-100"
                      style="color: #f87171; opacity: 0.9;"
                      title="Remover uniforme"
                      @click="emit('removeUniform', uniform.id)"
                    >
                      <svg class="h-3.5 w-3.5" fill="none" stroke="currentColor" stroke-width="2.2" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M6 18L18 6M6 6l12 12" />
                      </svg>
                    </button>
                    <div v-if="(uniform.pieces ?? []).length > 0" class="inline-block">
                      <button
                        type="button"
                        class="flex items-center gap-1 rounded border px-2 py-1 text-[10px] font-medium hover:opacity-90"
                        style="border-color: rgba(20, 129, 165, 0.4); color: #94a3b8;"
                        @click.stop="togglePieceDropdown(uniform.id, $event)"
                      >
                        Por peça
                        <svg class="h-3 w-3" :class="{ 'rotate-180': pieceDropdownOpen === uniform.id }" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                          <path d="m6 9 6 6 6-6" />
                        </svg>
                      </button>
                    </div>
                  </div>
                </td>
              </tr>
              <tr v-if="uniforms.length === 0">
                <td colspan="3" class="px-2.5 py-8 text-center text-xs" style="color: #64748b;">
                  Nenhum uniforme cadastrado. Clique em &quot;Criar uniforme&quot; para adicionar.
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </div>

    <Teleport to="body">
      <div
        v-show="openDropdownUniform && dropdownAnchor"
        class="fixed z-[9999] min-w-[8rem] rounded-md border py-1"
        style="border-color: rgba(20, 129, 165, 0.5); background: #0f1419;"
        :style="dropdownAnchor ? { top: `${dropdownAnchor.bottom + 4}px`, left: `${Math.max(4, dropdownAnchor.right - 128)}px` } : {}"
        @click.stop
      >
        <button
          v-for="piece in (openDropdownUniform?.pieces ?? [])"
          :key="piece.id"
          type="button"
          class="uniform-dropdown-option flex w-full items-center justify-between gap-2 px-3 py-1.5 text-left text-[10px]"
          style="color: #e2e8f0;"
          @click="openDropdownUniform && (emit('equipUniformPiece', openDropdownUniform.id, String(piece.id)), closePieceDropdown())"
        >
          <span class="truncate">{{ piece.label }}</span>
          <span class="shrink-0 text-[9px]" style="color: #7dd3fc;">Equipar</span>
        </button>
      </div>
    </Teleport>
  </div>
</template>

<style scoped>
.uniform-dropdown-option {
  transition: none;
}
.uniform-dropdown-option:hover {
  background-color: rgba(20, 129, 165, 0.15);
}
</style>


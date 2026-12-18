<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted, watch } from 'vue'
import BaseButton from './ui/BaseButton.vue'
import BaseInput from './ui/BaseInput.vue'
import BaseToggle from './ui/BaseToggle.vue'
import { useNui } from '../composables/useNui'
import { useDebugMode } from '../composables/useDebugMode'

export interface CraftingItem {
  name: string
  coords: { x: number; y: number; z: number }
  perm: string
  level: number
  webhook?: string
  recipeCount?: number
}

const ITEMS_PER_PAGE = 20

const { sendNui } = useNui()
const { isActive: debugActive, toggle: toggleDebug, sync: syncDebug } = useDebugMode('crafting')
const list = ref<CraftingItem[]>([])
const loading = ref(true)
const filterText = ref('')
const displayCount = ref(ITEMS_PER_PAGE)
const editingCrafting = ref<CraftingItem | null>(null)
const editKeepPosition = ref(true)
const editUseCurrentPosition = ref(true)
const editPosX = ref(0)
const editPosY = ref(0)
const editPosZ = ref(0)
const editPerm = ref('')
const editLevel = ref(1)
const editWebhook = ref('')

const filteredList = computed(() => {
  const q = filterText.value.trim().toLowerCase()
  if (!q) return list.value
  return list.value.filter((c) => c.name.toLowerCase().includes(q))
})

const paginatedList = computed(() => {
  return filteredList.value.slice(0, displayCount.value)
})

const hasMore = computed(() => {
  return displayCount.value < filteredList.value.length
})

const totalCount = computed(() => filteredList.value.length)

watch(filterText, () => {
  displayCount.value = ITEMS_PER_PAGE
})

function loadMore() {
  displayCount.value += ITEMS_PER_PAGE
}

function getDebugItems() {
  return list.value.map((item) => ({
    label: item.name,
    perm: item.perm ?? '',
    cx: item.coords?.x ?? 0,
    cy: item.coords?.y ?? 0,
    cz: item.coords?.z ?? 0,
  }))
}

function handleToggleDebug() {
  toggleDebug(getDebugItems())
}

function handleMessage(event: MessageEvent) {
  if (event.data?.action === 'receiveCraftings') {
    list.value = event.data.payload ?? []
    loading.value = false
    displayCount.value = ITEMS_PER_PAGE
    syncDebug(getDebugItems())
  }
  if (event.data?.action === 'craftingDeleted') {
    const name = event.data.payload
    list.value = list.value.filter((c) => c.name !== name)
    if (editingCrafting.value?.name === name) editingCrafting.value = null
    syncDebug(getDebugItems())
  }
  if (event.data?.action === 'craftingUpdated') {
    const data = event.data.payload
    if (data?.name) {
      const idx = list.value.findIndex((c) => c.name === data.name)
      if (idx >= 0) list.value[idx] = { ...list.value[idx], ...data }
    }
    editingCrafting.value = null
    syncDebug(getDebugItems())
  }
}

function requestList() {
  loading.value = true
  sendNui('manager:getCraftings')
}

function deleteCrafting(name: string) {
  sendNui('manager:deleteCrafting', name)
}

function teleportTo(item: CraftingItem) {
  sendNui('manager:teleportTo', { type: 'crafting', name: item.name })
}

function openEdit(item: CraftingItem) {
  editingCrafting.value = item
  editKeepPosition.value = true
  editUseCurrentPosition.value = true
  editPosX.value = item.coords?.x ?? 0
  editPosY.value = item.coords?.y ?? 0
  editPosZ.value = item.coords?.z ?? 0
  editPerm.value = item.perm ?? ''
  editLevel.value = item.level ?? 1
  editWebhook.value = item.webhook ?? ''
}

function closeEdit() {
  editingCrafting.value = null
}

function saveEdit() {
  if (!editingCrafting.value) return
  const payload: Record<string, unknown> = {
    name: editingCrafting.value.name,
    perm: String(editPerm.value).trim(),
    level: Number(editLevel.value) || 1,
    webhook: String(editWebhook.value).trim(),
  }
  if (!editKeepPosition.value) {
    payload.position = editUseCurrentPosition.value ? 'current' : { x: Number(editPosX.value), y: Number(editPosY.value), z: Number(editPosZ.value) }
  }
  sendNui('manager:updateCrafting', payload)
  closeEdit()
}

onMounted(() => {
  window.addEventListener('message', handleMessage)
  requestList()
})

onUnmounted(() => {
  window.removeEventListener('message', handleMessage)
})
</script>

<template>
  <div class="flex h-full min-h-0 flex-col">
    <div class="mb-2 flex items-center justify-between gap-2">
      <h2 class="text-sm font-bold tracking-wide text-white">Gerenciar Craftings</h2>
      <div class="flex items-center gap-2">
        <span class="text-[10px] text-gray-400">{{ totalCount }} itens</span>
        <button
          type="button"
          class="rounded-lg px-2.5 py-1 text-[10px] font-medium transition-all duration-200"
          :style="debugActive
            ? { backgroundColor: 'rgba(251,146,60,0.18)', border: '1px solid rgba(251,146,60,0.45)', color: '#fb923c' }
            : { backgroundColor: 'transparent', border: '1px solid rgba(86,196,242,0.2)', color: 'rgba(255,255,255,0.4)' }"
          :title="debugActive ? 'Debug ativo — clique para desativar' : 'Ativar debug (3D text nos blips)'"
          :disabled="loading"
          @click="handleToggleDebug"
        >
          {{ debugActive ? 'Debug ON' : 'Debug' }}
        </button>
        <BaseButton variant="ghost" size="sm" @click="requestList">Atualizar</BaseButton>
      </div>
    </div>
    <div class="mb-2 flex-shrink-0">
      <BaseInput
        v-model="filterText"
        label="Buscar"
        placeholder="Filtrar por nome..."
        class="w-full"
      />
    </div>
    <div class="manage-list-scroll min-h-0 flex-1 overflow-y-auto pr-1">
      <p v-if="loading" class="text-xs text-gray-400">Carregando...</p>
      <p v-else-if="filteredList.length === 0" class="text-xs text-gray-400">
        {{ filterText.trim() ? 'Nenhum crafting encontrado.' : 'Nenhum crafting cadastrado.' }}
      </p>
      <template v-else>
        <ul class="space-y-1.5">
          <li
            v-for="item in paginatedList"
            :key="item.name"
            class="flex items-center justify-between gap-2 rounded-lg px-2 py-1.5 text-[10px]"
            style="
              background: rgba(86, 196, 242, 0.08);
              border: 1px solid rgba(86, 196, 242, 0.2);
            "
          >
            <div class="min-w-0 flex-1">
              <span class="font-medium text-white">{{ item.name }}</span>
              <span class="ml-2 text-gray-400">{{ item.recipeCount ?? 0 }} receitas</span>
            </div>
            <div class="flex flex-shrink-0 items-center gap-1">
              <button
                type="button"
                class="flex items-center justify-center rounded p-1 text-cyan-400/80 transition-colors hover:bg-cyan-500/20 hover:text-cyan-400"
                title="Ir até o local"
                @click="teleportTo(item)"
              >
                <svg class="h-4 w-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z" />
                </svg>
              </button>
              <BaseButton variant="outline" size="sm" @click="openEdit(item)">Editar</BaseButton>
              <BaseButton variant="danger" size="sm" @click="deleteCrafting(item.name)">Excluir</BaseButton>
            </div>
          </li>
        </ul>
        <div v-if="hasMore" class="mt-3 flex flex-col items-center gap-1">
          <span class="text-[10px] text-gray-400">
            Mostrando {{ paginatedList.length }} de {{ totalCount }}
          </span>
          <BaseButton variant="outline" size="sm" class="w-full" @click="loadMore">
            Carregar mais (+{{ Math.min(ITEMS_PER_PAGE, totalCount - paginatedList.length) }})
          </BaseButton>
        </div>
      </template>
    </div>

    <Teleport to="body">
      <Transition name="modal">
        <div
          v-if="editingCrafting"
          class="fixed inset-0 z-[9999] flex items-center justify-center p-4"
          style="background: rgba(0, 0, 0, 0.7)"
          @click.self="closeEdit"
        >
          <div
            class="max-h-[90vh] w-full max-w-md overflow-y-auto rounded-2xl p-4"
            style="
              background-color: rgba(15, 15, 25, 0.98);
              border: 2px solid rgba(86, 196, 242, 0.35);
              box-shadow: 0 25px 60px rgba(0, 0, 0, 0.6);
            "
            @click.stop
          >
            <div class="mb-3 flex items-center justify-between">
              <h3 class="text-sm font-bold text-white">Editar crafting: {{ editingCrafting?.name }}</h3>
              <button
                type="button"
                class="text-gray-400 hover:text-white"
                aria-label="Fechar"
                @click="closeEdit"
              >
                <svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
                </svg>
              </button>
            </div>
            <div class="grid grid-cols-2 gap-x-3 gap-y-2">
              <BaseInput v-model="editPerm" label="Perm/Grupo" placeholder="Ex: Muni01" class="col-span-2" />
              <BaseInput v-model="editLevel" type="number" label="Nível" :min="1" placeholder="1" class="col-span-1" />
              <div class="col-span-1"></div>
              <BaseInput v-model="editWebhook" label="Webhook (opcional)" placeholder="https://discord.com/api/webhooks/..." class="col-span-2" />
              <div class="col-span-2 flex flex-col gap-2">
                <BaseToggle v-model="editKeepPosition" label="Manter coordenadas atuais" />
                <template v-if="!editKeepPosition">
                  <BaseToggle v-model="editUseCurrentPosition" label="Usar minha posição atual" />
                </template>
              </div>
              <template v-if="!editKeepPosition && !editUseCurrentPosition">
                <BaseInput v-model="editPosX" type="number" label="X" class="col-span-1" />
                <BaseInput v-model="editPosY" type="number" label="Y" class="col-span-1" />
                <BaseInput v-model="editPosZ" type="number" label="Z" class="col-span-2" />
              </template>
            </div>
            <div class="mt-4 flex gap-2 border-t pt-3" :style="{ borderColor: 'rgba(86, 196, 242, 0.2)' }">
              <BaseButton class="flex-1" variant="outline" @click="closeEdit">Cancelar</BaseButton>
              <BaseButton class="flex-1" @click="saveEdit">Salvar</BaseButton>
            </div>
          </div>
        </div>
      </Transition>
    </Teleport>
  </div>
</template>

<style scoped>
.manage-list-scroll {
  scrollbar-width: thin;
  scrollbar-color: rgba(86, 196, 242, 0.5) rgba(15, 20, 30, 0.4);
}
.manage-list-scroll::-webkit-scrollbar {
  width: 6px;
}
.manage-list-scroll::-webkit-scrollbar-track {
  background: rgba(15, 20, 30, 0.4);
  border-radius: 3px;
}
.manage-list-scroll::-webkit-scrollbar-thumb {
  background: rgba(86, 196, 242, 0.5);
  border-radius: 3px;
}
.manage-list-scroll::-webkit-scrollbar-thumb:hover {
  background: rgba(86, 196, 242, 0.7);
}
.modal-enter-active,
.modal-leave-active {
  transition: opacity 0.2s ease;
}
.modal-enter-from,
.modal-leave-to {
  opacity: 0;
}
</style>

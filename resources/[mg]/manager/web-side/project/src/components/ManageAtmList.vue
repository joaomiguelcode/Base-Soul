<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted, watch } from 'vue'
import BaseButton from './ui/BaseButton.vue'
import BaseInput from './ui/BaseInput.vue'
import { useNui } from '../composables/useNui'

export interface AtmItem {
  id: number
  x: number
  y: number
  z: number
  name?: string
}

const ITEMS_PER_PAGE = 30

const { sendNui } = useNui()
const list = ref<AtmItem[]>([])
const loading = ref(true)
const filterText = ref('')
const displayCount = ref(ITEMS_PER_PAGE)
const deletingId = ref<number | null>(null)
const editingId = ref<number | null>(null)
const editName = ref('')

const filteredList = computed(() => {
  const q = filterText.value.trim().toLowerCase()
  if (!q) return list.value
  return list.value.filter(
    (a) =>
      String(a.id).includes(q) ||
      (a.name && a.name.toLowerCase().includes(q)) ||
      String(a.x).includes(q) ||
      String(a.y).includes(q),
  )
})

const paginatedList = computed(() => filteredList.value.slice(0, displayCount.value))
const hasMore = computed(() => displayCount.value < filteredList.value.length)
const totalCount = computed(() => filteredList.value.length)

watch(filterText, () => {
  displayCount.value = ITEMS_PER_PAGE
})

function loadMore() {
  displayCount.value += ITEMS_PER_PAGE
}

function fmt(n: number) {
  return n.toFixed(2)
}

function handleMessage(event: MessageEvent) {
  if (event.data?.action === 'receiveAtms') {
    const raw: AtmItem[] = event.data.payload ?? []
    list.value = raw.slice().sort((a, b) => a.id - b.id)
    loading.value = false
    displayCount.value = ITEMS_PER_PAGE
  }
  if (event.data?.action === 'atmCreated') {
    const atm: AtmItem = event.data.payload
    if (atm?.id != null) {
      list.value = [...list.value, atm].sort((a, b) => a.id - b.id)
    }
  }
  if (event.data?.action === 'atmDeleted') {
    const id = event.data.payload
    list.value = list.value.filter((a) => a.id !== id)
    if (deletingId.value === id) deletingId.value = null
    if (editingId.value === id) editingId.value = null
  }
  if (event.data?.action === 'atmNameUpdated') {
    const data = event.data.payload
    if (data?.id != null) {
      const idx = list.value.findIndex((a) => a.id === data.id)
      if (idx >= 0) list.value[idx] = { ...list.value[idx], name: data.name }
    }
    if (editingId.value === data?.id) editingId.value = null
  }
}

function requestList() {
  loading.value = true
  sendNui('manager:getAtms')
}

function teleportTo(item: AtmItem) {
  sendNui('manager:teleportTo', { type: 'atm', id: item.id })
}

function deleteAtm(item: AtmItem) {
  deletingId.value = item.id
  sendNui('manager:deleteAtm', item.id)
}

function startEditName(item: AtmItem) {
  editingId.value = item.id
  editName.value = item.name ?? ''
}

function cancelEditName() {
  editingId.value = null
  editName.value = ''
}

function confirmEditName() {
  if (editingId.value == null) return
  sendNui('manager:updateAtmName', {
    id: editingId.value,
    name: editName.value.trim().slice(0, 80),
  })
  editingId.value = null
  editName.value = ''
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
      <h2 class="text-sm font-bold tracking-wide text-white">Gerenciar ATMs</h2>
      <div class="flex items-center gap-2">
        <span class="text-[10px] text-gray-400">{{ totalCount }} ATMs</span>
        <BaseButton variant="ghost" size="sm" @click="requestList">Atualizar</BaseButton>
      </div>
    </div>
    <div class="mb-2 flex-shrink-0">
      <BaseInput v-model="filterText" label="Buscar" placeholder="Filtrar por ID, nome ou coordenadas..." class="w-full" />
    </div>
    <div class="manage-list-scroll min-h-0 flex-1 overflow-y-auto pr-1">
      <p v-if="loading" class="text-xs text-gray-400">Carregando...</p>
      <p v-else-if="filteredList.length === 0" class="text-xs text-gray-400">
        {{ filterText.trim() ? 'Nenhum ATM encontrado.' : 'Nenhum ATM cadastrado.' }}
      </p>
      <template v-else>
        <ul class="space-y-1.5">
          <li
            v-for="item in paginatedList"
            :key="item.id"
            class="rounded-lg px-2 py-1.5 text-[10px]"
            style="background: rgba(86,196,242,0.08); border: 1px solid rgba(86,196,242,0.2);"
          >
            <!-- linha principal -->
            <div class="flex items-center justify-between gap-2">
              <div class="min-w-0 flex-1 truncate">
                <span class="font-bold text-cyan-400">#{{ item.id }}</span>
                <span v-if="item.name" class="ml-2 font-medium text-white">{{ item.name }}</span>
                <span class="ml-2 font-mono text-gray-400">
                  {{ fmt(item.x) }}, {{ fmt(item.y) }}, {{ fmt(item.z) }}
                </span>
              </div>
              <div class="flex flex-shrink-0 items-center gap-1">
                <BaseButton variant="outline" size="sm" @click="startEditName(item)">Nome</BaseButton>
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
                <BaseButton
                  variant="danger"
                  size="sm"
                  :disabled="deletingId === item.id"
                  @click="deleteAtm(item)"
                >
                  {{ deletingId === item.id ? '...' : 'Excluir' }}
                </BaseButton>
              </div>
            </div>

            <!-- edição de nome inline -->
            <div v-if="editingId === item.id" class="mt-1.5 flex items-center gap-1">
              <div class="flex-1">
                <BaseInput
                  v-model="editName"
                  placeholder="Nome do ATM (deixe vazio para remover)"
                  @keydown.enter="confirmEditName"
                  @keydown.escape="cancelEditName"
                />
              </div>
              <BaseButton size="sm" @click="confirmEditName">Salvar</BaseButton>
              <BaseButton variant="ghost" size="sm" @click="cancelEditName">✕</BaseButton>
            </div>
          </li>
        </ul>
        <div v-if="hasMore" class="mt-3 flex flex-col items-center gap-1">
          <span class="text-[10px] text-gray-400">Mostrando {{ paginatedList.length }} de {{ totalCount }}</span>
          <BaseButton variant="outline" size="sm" class="w-full" @click="loadMore">
            Carregar mais (+{{ Math.min(ITEMS_PER_PAGE, totalCount - paginatedList.length) }})
          </BaseButton>
        </div>
      </template>
    </div>
  </div>
</template>

<style scoped>
.manage-list-scroll {
  scrollbar-width: thin;
  scrollbar-color: rgba(86, 196, 242, 0.5) rgba(15, 20, 30, 0.4);
}
.manage-list-scroll::-webkit-scrollbar { width: 6px; }
.manage-list-scroll::-webkit-scrollbar-track { background: rgba(15,20,30,0.4); border-radius: 3px; }
.manage-list-scroll::-webkit-scrollbar-thumb { background: rgba(86,196,242,0.5); border-radius: 3px; }
.manage-list-scroll::-webkit-scrollbar-thumb:hover { background: rgba(86,196,242,0.7); }
</style>

<script setup lang="ts">
import { ref, computed, watch, onMounted, onUnmounted } from 'vue'
import BaseButton from './ui/BaseButton.vue'
import BaseInput from './ui/BaseInput.vue'
import { useNui } from '../composables/useNui'

export interface SkinshopItem {
  id: number
  x: number
  y: number
  z: number
  name?: string
}

const ITEMS_PER_PAGE = 20
const { sendNui } = useNui()
const list = ref<SkinshopItem[]>([])
const loading = ref(true)
const filterText = ref('')
const displayCount = ref(ITEMS_PER_PAGE)
const editingId = ref<number | null>(null)
const editName = ref('')

const filteredList = computed(() => {
  const q = filterText.value.trim().toLowerCase()
  if (!q) return list.value
  return list.value.filter((r) =>
    String(r.id).includes(q) || (r.name && r.name.toLowerCase().includes(q))
  )
})
const paginatedList = computed(() => filteredList.value.slice(0, displayCount.value))
const hasMore = computed(() => displayCount.value < filteredList.value.length)
const totalCount = computed(() => filteredList.value.length)

watch(filterText, () => { displayCount.value = ITEMS_PER_PAGE })

function loadMore() { displayCount.value += ITEMS_PER_PAGE }

function handleMessage(event: MessageEvent) {
  if (event.data?.action === 'receiveSkinshops') {
    list.value = event.data.payload ?? []
    loading.value = false
  }
  if (event.data?.action === 'skinshopDeleted') {
    list.value = list.value.filter((r) => r.id !== event.data.payload)
  }
}

function requestList() {
  loading.value = true
  sendNui('manager:getSkinshops')
}

function deleteSkinshop(item: SkinshopItem) {
  sendNui('manager:deleteSkinshop', item.id)
}

function teleportTo(item: SkinshopItem) {
  sendNui('manager:teleportTo', { type: 'skinshop', id: item.id })
}

function startEditName(item: SkinshopItem) {
  editingId.value = item.id
  editName.value = item.name ?? ''
}

function cancelEditName() {
  editingId.value = null
  editName.value = ''
}

function confirmEditName() {
  if (editingId.value == null) return
  sendNui('manager:updateSkinshopName', {
    id: editingId.value,
    name: editName.value.trim().slice(0, 50),
  })
  editingId.value = null
  editName.value = ''
}

onMounted(() => {
  window.addEventListener('message', handleMessage)
  requestList()
})

onUnmounted(() => window.removeEventListener('message', handleMessage))
</script>

<template>
  <div class="flex h-full min-h-0 flex-col">
    <div class="mb-2 flex items-center justify-between gap-2">
      <h2 class="text-sm font-bold tracking-wide text-white">Gerenciar Lojas de Roupas</h2>
      <div class="flex items-center gap-2">
        <span class="text-[10px] text-gray-400">{{ totalCount }} itens</span>
        <BaseButton variant="ghost" size="sm" @click="requestList">Atualizar</BaseButton>
      </div>
    </div>
    <BaseInput v-model="filterText" label="Buscar" placeholder="ID ou nome..." class="mb-2 w-full" />
    <div class="manage-list-scroll min-h-0 flex-1 overflow-y-auto pr-1">
      <p v-if="loading" class="text-xs text-gray-400">Carregando...</p>
      <p v-else-if="filteredList.length === 0" class="text-xs text-gray-400">Nenhuma loja cadastrada.</p>
      <ul v-else class="space-y-1.5">
        <li
          v-for="item in paginatedList"
          :key="item.id"
          class="flex flex-col gap-1.5 rounded-lg px-2 py-1.5 text-[10px]"
          style="background: rgba(86, 196, 242, 0.08); border: 1px solid rgba(86, 196, 242, 0.2)"
        >
          <div class="flex items-center justify-between gap-2">
            <div class="min-w-0">
              <span class="inline-flex items-center rounded bg-cyan-500/10 px-1.5 py-0.5 text-[9px] font-semibold text-cyan-300">
                ID {{ item.id }}
              </span>
              <span class="ml-1 truncate font-medium text-white">{{ item.name || 'Sem nome' }}</span>
            </div>
            <div class="flex flex-shrink-0 items-center gap-1">
              <BaseButton
                v-if="editingId !== item.id"
                variant="outline"
                size="sm"
                @click="startEditName(item)"
              >
                Editar nome
              </BaseButton>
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
              <BaseButton variant="danger" size="sm" @click="deleteSkinshop(item)">Excluir</BaseButton>
            </div>
          </div>
          <div v-if="editingId === item.id" class="flex items-center gap-2">
            <BaseInput v-model="editName" placeholder="Nome do blip" class="min-w-0 flex-1" />
            <BaseButton size="sm" @click="confirmEditName">Ok</BaseButton>
            <BaseButton variant="ghost" size="sm" @click="cancelEditName">Cancelar</BaseButton>
          </div>
        </li>
      </ul>
      <div v-if="hasMore" class="mt-3">
        <BaseButton variant="outline" size="sm" class="w-full" @click="loadMore">Carregar mais</BaseButton>
      </div>
    </div>
  </div>
</template>

<style scoped>
.manage-list-scroll { scrollbar-width: thin; scrollbar-color: rgba(86, 196, 242, 0.5) rgba(15, 20, 30, 0.4); }
.manage-list-scroll::-webkit-scrollbar { width: 6px; }
.manage-list-scroll::-webkit-scrollbar-thumb { background: rgba(86, 196, 242, 0.5); border-radius: 3px; }
</style>

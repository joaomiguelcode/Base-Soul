<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted, watch } from 'vue'
import BaseButton from './ui/BaseButton.vue'
import BaseInput from './ui/BaseInput.vue'
import { useNui } from '../composables/useNui'

export interface RadioItem {
  frequency: number
  name: string
}

const ITEMS_PER_PAGE = 20

const { sendNui } = useNui()
const list = ref<RadioItem[]>([])
const loading = ref(true)
const filterText = ref('')
const displayCount = ref(ITEMS_PER_PAGE)
const editingRadio = ref<RadioItem | null>(null)
const editFrequency = ref<number | string>('')
const editName = ref('')

const filteredList = computed(() => {
  const q = filterText.value.trim().toLowerCase()
  if (!q) return list.value
  return list.value.filter(
    (r) =>
      String(r.frequency).includes(q) ||
      r.name.toLowerCase().includes(q)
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

function handleMessage(event: MessageEvent) {
  if (event.data?.action === 'receiveRadios') {
    list.value = event.data.payload ?? []
    loading.value = false
    displayCount.value = ITEMS_PER_PAGE
  }
  if (event.data?.action === 'radioDeleted') {
    const freq = event.data.payload
    list.value = list.value.filter((r) => r.frequency !== freq)
    if (editingRadio.value?.frequency === freq) editingRadio.value = null
  }
  if (event.data?.action === 'radioUpdated') {
    const data = event.data.payload
    if (data?.frequency != null) {
      const idx = list.value.findIndex((r) => r.frequency === data.frequency)
      if (idx >= 0) list.value[idx] = { ...list.value[idx], ...data }
    }
    editingRadio.value = null
  }
}

function requestList() {
  loading.value = true
  sendNui('manager:getRadios')
}

function deleteRadio(item: RadioItem) {
  sendNui('manager:deleteRadio', { frequency: item.frequency })
}

function openEdit(item: RadioItem) {
  editingRadio.value = item
  editFrequency.value = item.frequency
  editName.value = item.name ?? ''
}

function closeEdit() {
  editingRadio.value = null
}

function saveEdit() {
  if (!editingRadio.value) return
  const oldFreq = editingRadio.value.frequency
  const newFreq = Number(editFrequency.value)
  const name = String(editName.value).trim()
  if (isNaN(newFreq) || newFreq < 1 || !name) return
  sendNui('manager:updateRadio', {
    oldFrequency: oldFreq,
    frequency: newFreq,
    name,
  })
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
      <h2 class="text-sm font-bold tracking-wide text-white">Gerenciar Rádio</h2>
      <div class="flex items-center gap-2">
        <span class="text-[10px] text-gray-400">{{ totalCount }} itens</span>
        <BaseButton variant="ghost" size="sm" @click="requestList">Atualizar</BaseButton>
      </div>
    </div>
    <div class="mb-2 flex-shrink-0">
      <BaseInput v-model="filterText" label="Buscar" placeholder="Filtrar por frequência ou nome..." class="w-full" />
    </div>
    <div class="manage-list-scroll min-h-0 flex-1 overflow-y-auto pr-1">
      <p v-if="loading" class="text-xs text-gray-400">Carregando...</p>
      <p v-else-if="filteredList.length === 0" class="text-xs text-gray-400">
        {{ filterText.trim() ? 'Nenhuma frequência encontrada.' : 'Nenhuma frequência cadastrada.' }}
      </p>
      <template v-else>
        <ul class="space-y-1.5">
          <li
            v-for="item in paginatedList"
            :key="item.frequency"
            class="flex items-center justify-between gap-2 rounded-lg px-2 py-1.5 text-[10px]"
            style="
              background: rgba(86, 196, 242, 0.08);
              border: 1px solid rgba(86, 196, 242, 0.2);
            "
          >
            <div class="min-w-0 truncate">
              <span class="font-medium text-white">[{{ item.frequency }}]</span>
              <span class="ml-2 text-gray-400">{{ item.name }}</span>
            </div>
            <div class="flex flex-shrink-0 items-center gap-1">
              <BaseButton variant="outline" size="sm" @click="openEdit(item)">Editar</BaseButton>
              <BaseButton variant="danger" size="sm" @click="deleteRadio(item)">Excluir</BaseButton>
            </div>
          </li>
        </ul>
        <div v-if="hasMore" class="mt-3 flex flex-col items-center gap-1">
          <span class="text-[10px] text-gray-400"> Mostrando {{ paginatedList.length }} de {{ totalCount }} </span>
          <BaseButton variant="outline" size="sm" class="w-full" @click="loadMore">
            Carregar mais (+{{ Math.min(ITEMS_PER_PAGE, totalCount - paginatedList.length) }})
          </BaseButton>
        </div>
      </template>
    </div>

    <Teleport to="body">
      <Transition name="modal">
        <div
          v-if="editingRadio"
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
              <h3 class="text-sm font-bold text-white">Editar rádio: [{{ editingRadio?.frequency }}]</h3>
              <button type="button" class="text-gray-400 hover:text-white" aria-label="Fechar" @click="closeEdit">
                <svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
                </svg>
              </button>
            </div>
            <div class="grid grid-cols-2 gap-x-3 gap-y-2">
              <BaseInput
                v-model="editFrequency"
                type="number"
                label="Frequência"
                placeholder="Ex: 153"
                :min="1"
                class="col-span-2"
              />
              <BaseInput v-model="editName" label="Nome" placeholder="Ex: Bombeiro, Police" class="col-span-2" />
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

<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted, watch } from 'vue'
import BaseButton from './ui/BaseButton.vue'
import BaseInput from './ui/BaseInput.vue'
import { useNui } from '../composables/useNui'

export interface VagaItem {
  org: string
  value: number
}

const ITEMS_PER_PAGE = 20

const { sendNui } = useNui()
const list = ref<VagaItem[]>([])
const loading = ref(true)
const filterText = ref('')
const displayCount = ref(ITEMS_PER_PAGE)
const savingOrg = ref<string | null>(null)
const editValues = ref<Record<string, number>>({})

const filteredList = computed(() => {
  const q = filterText.value.trim().toLowerCase()
  if (!q) return list.value
  return list.value.filter(
    (v) =>
      v.org.toLowerCase().includes(q) ||
      String(v.value).includes(q)
  )
})

const paginatedList = computed(() => filteredList.value.slice(0, displayCount.value))
const hasMore = computed(() => displayCount.value < filteredList.value.length)
const totalCount = computed(() => filteredList.value.length)

function getEditValue(item: VagaItem): number {
  if (editValues.value[item.org] !== undefined) return editValues.value[item.org]
  return item.value
}

function setEditValue(org: string, value: number) {
  editValues.value = { ...editValues.value, [org]: value }
}

watch(filterText, () => {
  displayCount.value = ITEMS_PER_PAGE
})

watch(list, (newList) => {
  const next: Record<string, number> = {}
  Object.keys(editValues.value).forEach((org) => {
    if (newList.some((v) => v.org === org)) next[org] = editValues.value[org]
  })
  editValues.value = next
}, { deep: true })

function loadMore() {
  displayCount.value += ITEMS_PER_PAGE
}

function handleMessage(event: MessageEvent) {
  if (event.data?.action === 'receiveVagas') {
    list.value = event.data.payload ?? []
    loading.value = false
    displayCount.value = ITEMS_PER_PAGE
    editValues.value = {}
  }
  if (event.data?.action === 'vagaUpdated') {
    const data = event.data.payload
    if (data?.org != null) {
      const idx = list.value.findIndex((v) => v.org === data.org)
      if (idx >= 0) {
        list.value[idx] = { ...list.value[idx], value: data.value ?? list.value[idx].value }
      }
      savingOrg.value = null
      delete editValues.value[data.org]
    }
  }
}

function requestList() {
  loading.value = true
  sendNui('manager:getVagas')
}

function saveVaga(item: VagaItem) {
  const value = getEditValue(item)
  if (value < 0) return
  savingOrg.value = item.org
  sendNui('manager:updateVaga', { org: item.org, value })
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
      <h2 class="text-sm font-bold tracking-wide text-white">Gerenciar Vagas</h2>
      <div class="flex items-center gap-2">
        <span class="text-[10px] text-gray-400">{{ totalCount }} organizações</span>
        <BaseButton variant="ghost" size="sm" @click="requestList">Atualizar</BaseButton>
      </div>
    </div>
    <div class="mb-2 flex-shrink-0">
      <BaseInput v-model="filterText" label="Buscar" placeholder="Filtrar por org ou vagas..." class="w-full" />
    </div>
    <div class="manage-list-scroll min-h-0 flex-1 overflow-y-auto pr-1">
      <p v-if="loading" class="text-xs text-gray-400">Carregando...</p>
      <p v-else-if="filteredList.length === 0" class="text-xs text-gray-400">
        {{ filterText.trim() ? 'Nenhuma organização encontrada.' : 'Nenhuma organização cadastrada.' }}
      </p>
      <template v-else>
        <ul class="space-y-1.5">
          <li
            v-for="item in paginatedList"
            :key="item.org"
            class="flex items-center justify-between gap-2 rounded-lg px-2 py-1.5 text-[10px]"
            style="
              background: rgba(86, 196, 242, 0.08);
              border: 1px solid rgba(86, 196, 242, 0.2);
            "
          >
            <div class="min-w-0 flex-1 truncate font-medium text-white">
              {{ item.org }}
            </div>
            <div class="flex flex-shrink-0 items-center gap-2">
              <div class="w-20">
                <BaseInput
                  :model-value="getEditValue(item)"
                  type="number"
                  :min="0"
                  placeholder="0"
                  class="!mb-0"
                  @update:model-value="setEditValue(item.org, Number($event) || 0)"
                />
              </div>
              <BaseButton
                variant="outline"
                size="sm"
                :disabled="savingOrg === item.org || getEditValue(item) === item.value"
                @click="saveVaga(item)"
              >
                {{ savingOrg === item.org ? '...' : 'Salvar' }}
              </BaseButton>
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
</style>

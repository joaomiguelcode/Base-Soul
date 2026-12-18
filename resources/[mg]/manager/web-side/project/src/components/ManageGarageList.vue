<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted, watch } from 'vue'
import BaseButton from './ui/BaseButton.vue'
import BaseInput from './ui/BaseInput.vue'
import BaseToggle from './ui/BaseToggle.vue'
import { useNui } from '../composables/useNui'
import { useDebugMode } from '../composables/useDebugMode'

export interface GarageItem {
  id: string
  name: string
  coords: { x: number; y: number; z: number }
  spawnCount: number
  perm: string
  level: number
  vehicles?: string[]
}

const ITEMS_PER_PAGE = 20

const { sendNui } = useNui()
const { isActive: debugActive, toggle: toggleDebug, sync: syncDebug } = useDebugMode('garage')
const list = ref<GarageItem[]>([])
const loading = ref(true)
const filterText = ref('')
const displayCount = ref(ITEMS_PER_PAGE)
const editingGarage = ref<GarageItem | null>(null)
const editKeepPosition = ref(true)
const editUseCurrentPosition = ref(true)
const editPosX = ref(0)
const editPosY = ref(0)
const editPosZ = ref(0)
const editName = ref('')
const editPerm = ref('')
const editLevel = ref(1)
const editVehiclesList = ref<string[]>([''])

const filteredList = computed(() => {
  const q = filterText.value.trim().toLowerCase()
  const filtered = q
    ? list.value.filter(
        (g) =>
          g.id.toLowerCase().includes(q) ||
          g.name.toLowerCase().includes(q) ||
          (g.perm && g.perm.toLowerCase().includes(q))
      )
    : list.value
  return [...filtered].sort((a, b) => {
    const na = parseInt(a.id, 10)
    const nb = parseInt(b.id, 10)
    if (!isNaN(na) && !isNaN(nb)) return na - nb
    return String(a.id).localeCompare(String(b.id))
  })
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

function getDebugItems() {
  return list.value.map((item) => ({
    label: item.name || item.id,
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
  if (event.data?.action === 'receiveGarages') {
    list.value = event.data.payload ?? []
    loading.value = false
    displayCount.value = ITEMS_PER_PAGE
    syncDebug(getDebugItems())
  }
  if (event.data?.action === 'garageDeleted') {
    const id = event.data.payload
    list.value = list.value.filter((g) => g.id !== id)
    if (editingGarage.value?.id === id) editingGarage.value = null
    syncDebug(getDebugItems())
  }
  if (event.data?.action === 'garageUpdated') {
    const data = event.data.payload
    if (data?.id) {
      const idx = list.value.findIndex((g) => g.id === data.id)
      if (idx >= 0) list.value[idx] = { ...list.value[idx], ...data }
    }
    editingGarage.value = null
    syncDebug(getDebugItems())
  }
}

function requestList() {
  loading.value = true
  sendNui('manager:getGarages')
}

function deleteGarage(id: string) {
  sendNui('manager:deleteGarage', id)
}

function teleportTo(item: GarageItem) {
  sendNui('manager:teleportTo', { type: 'garage', id: item.id })
}

function openEdit(item: GarageItem) {
  editingGarage.value = item
  editKeepPosition.value = true
  editUseCurrentPosition.value = true
  editPosX.value = item.coords?.x ?? 0
  editPosY.value = item.coords?.y ?? 0
  editPosZ.value = item.coords?.z ?? 0
  editName.value = item.name ?? ''
  editPerm.value = item.perm ?? ''
  editLevel.value = item.level ?? 1
  const v = item.vehicles
  editVehiclesList.value = v && Array.isArray(v) && v.length > 0 ? [...v] : ['']
}

function addEditVehicle() {
  editVehiclesList.value.push('')
}
function removeEditVehicle(index: number) {
  if (editVehiclesList.value.length > 1) editVehiclesList.value.splice(index, 1)
}

function closeEdit() {
  editingGarage.value = null
}

function saveEdit() {
  if (!editingGarage.value) return
  const payload: Record<string, unknown> = {
    id: editingGarage.value.id,
    name: String(editName.value).trim(),
    perm: String(editPerm.value).trim(),
    level: Number(editLevel.value) || 1,
    keepPosition: editKeepPosition.value,
  }
  if (!editKeepPosition.value) {
    payload.coords = editUseCurrentPosition.value
      ? 'current'
      : { x: Number(editPosX.value), y: Number(editPosY.value), z: Number(editPosZ.value) }
  }
  const vehicles = editVehiclesList.value.filter((v) => v.trim()).map((v) => v.trim())
  payload.vehicles = vehicles
  sendNui('manager:updateGarage', payload)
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
      <h2 class="text-sm font-bold tracking-wide text-white">Gerenciar Garagens</h2>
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
      <BaseInput v-model="filterText" label="Buscar" placeholder="Filtrar por id, nome ou perm..." class="w-full" />
    </div>
    <div class="manage-list-scroll min-h-0 flex-1 overflow-y-auto pr-1">
      <p v-if="loading" class="text-xs text-gray-400">Carregando...</p>
      <p v-else-if="filteredList.length === 0" class="text-xs text-gray-400">
        {{ filterText.trim() ? 'Nenhuma garagem encontrada.' : 'Nenhuma garagem cadastrada.' }}
      </p>
      <template v-else>
        <ul class="space-y-1.5">
          <li
            v-for="item in paginatedList"
            :key="item.id"
            class="flex items-center justify-between gap-2 rounded-lg px-2 py-1.5 text-[10px]"
            style="
              background: rgba(86, 196, 242, 0.08);
              border: 1px solid rgba(86, 196, 242, 0.2);
            "
          >
            <div class="min-w-0 truncate">
              <span class="font-medium text-white">{{ item.id }}</span>
              <span class="ml-2 text-gray-400">{{ item.name }}</span>
              <span v-if="item.spawnCount" class="ml-2 text-gray-500">({{ item.spawnCount }} spawns)</span>
            </div>
            <div class="flex flex-shrink-0 items-center gap-1">
              <button
                type="button"
                class="flex items-center justify-center rounded p-1 text-cyan-400/80 transition-colors hover:bg-cyan-500/20 hover:text-cyan-400"
                title="Ir até o local"
                @click="teleportTo(item)"
              >
                <svg class="h-4 w-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path
                    stroke-linecap="round"
                    stroke-linejoin="round"
                    stroke-width="2"
                    d="M15 12a3 3 0 11-6 0 3 3 0 016 0z M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"
                  />
                </svg>
              </button>
              <BaseButton variant="outline" size="sm" @click="openEdit(item)">Editar</BaseButton>
              <BaseButton variant="danger" size="sm" @click="deleteGarage(item.id)">Excluir</BaseButton>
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
          v-if="editingGarage"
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
              <h3 class="text-sm font-bold text-white">Editar garagem: {{ editingGarage?.id }}</h3>
              <button type="button" class="text-gray-400 hover:text-white" aria-label="Fechar" @click="closeEdit">
                <svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
                </svg>
              </button>
            </div>
            <div class="grid grid-cols-2 gap-x-3 gap-y-2">
              <BaseInput v-model="editName" label="Nome" placeholder="Ex: Garage, Boats" class="col-span-2" />
              <BaseInput v-model="editPerm" label="Permissão (opcional)" placeholder="Ex: Police" class="col-span-2" />
              <BaseInput v-model="editLevel" type="number" label="Nível" :min="1" class="col-span-1" />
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
              <div class="col-span-2 flex flex-col gap-1.5">
                <span class="text-[10px] font-medium text-cyan-400/90">Modelos de veículos (garagem de serviço)</span>
                <div v-for="(v, vi) in editVehiclesList" :key="vi" class="flex gap-1.5">
                  <BaseInput v-model="editVehiclesList[vi]" placeholder="Ex: sultan, adder" class="flex-1" />
                  <BaseButton v-if="editVehiclesList.length > 1" variant="danger" size="sm" @click="removeEditVehicle(vi)">−</BaseButton>
                </div>
                <BaseButton variant="outline" size="sm" @click="addEditVehicle">+ Veículo</BaseButton>
              </div>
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

<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted, watch } from 'vue'
import BaseButton from './ui/BaseButton.vue'
import BaseInput from './ui/BaseInput.vue'
import BaseToggle from './ui/BaseToggle.vue'
import { useNui } from '../composables/useNui'
import { useDebugMode } from '../composables/useDebugMode'

const SUB_ROUTE_OPTIONS = [
  { id: 'geral', label: 'Rota Geral' },
  { id: 'sandy', label: 'Rota de Sandy' },
  { id: 'paleto', label: 'Rota de Paleto' },
  { id: 'norte', label: 'Rota do Norte' },
]

export interface RouteItem {
  name: string
  coords: { x: number; y: number; z: number }
  perm: string
  level: number
  collectMin: number
  collectMax: number
  deliveryItem: string
  subRoutes?: string[]
  webhook?: string
  isDrugRoute?: boolean
  drugItems?: string
}

const ITEMS_PER_PAGE = 20

const { sendNui } = useNui()
const { isActive: debugActive, toggle: toggleDebug, sync: syncDebug } = useDebugMode('route')
const list = ref<RouteItem[]>([])
const loading = ref(true)
const filterText = ref('')
const displayCount = ref(ITEMS_PER_PAGE)
const editingRoute = ref<RouteItem | null>(null)
const editKeepPosition = ref(true)
const editUseCurrentPosition = ref(true)
const editPosX = ref(0)
const editPosY = ref(0)
const editPosZ = ref(0)
const editPerm = ref('')
const editLevel = ref(1)
const editCollectMin = ref(25)
const editCollectMax = ref(30)
const editDeliveryItems = ref<string[]>([''])
const editSelectedSubRoutes = ref<string[]>(['geral', 'sandy', 'paleto', 'norte'])
const editWebhook = ref('')
const editDrugItems = ref<string[]>([''])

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

const isEditingDrugRoute = computed(() => editingRoute.value?.isDrugRoute ?? false)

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
  if (event.data?.action === 'receiveRoutes') {
    list.value = event.data.payload ?? []
    loading.value = false
    displayCount.value = ITEMS_PER_PAGE
    syncDebug(getDebugItems())
  }
  if (event.data?.action === 'routeDeleted') {
    const name = event.data.payload
    list.value = list.value.filter((c) => c.name !== name)
    if (editingRoute.value?.name === name) editingRoute.value = null
    syncDebug(getDebugItems())
  }
  if (event.data?.action === 'routeUpdated') {
    const data = event.data.payload
    if (data?.name) {
      const idx = list.value.findIndex((c) => c.name === data.name)
      if (idx >= 0) list.value[idx] = { ...list.value[idx], ...data }
    }
    editingRoute.value = null
    syncDebug(getDebugItems())
  }
}

function requestList() {
  loading.value = true
  sendNui('manager:getRoutes')
}

function deleteRoute(name: string) {
  sendNui('manager:deleteRoute', name)
}

function teleportTo(item: RouteItem) {
  sendNui('manager:teleportTo', { type: 'route', name: item.name })
}

function parseDeliveryItemToArray(item: string | string[]): string[] {
  if (Array.isArray(item)) {
    return item.length > 0 ? item : ['']
  }
  if (typeof item === 'string') {
    try {
      const parsed = JSON.parse(item)
      if (Array.isArray(parsed)) {
        return parsed.length > 0 ? parsed : ['']
      }
      return item.trim() ? [item.trim()] : ['']
    } catch {
      const parts = item.split(',').map(s => s.trim()).filter(s => s)
      return parts.length > 0 ? parts : ['']
    }
  }
  return ['']
}

function addEditDeliveryItem() {
  editDeliveryItems.value.push('')
}

function removeEditDeliveryItem(index: number) {
  if (editDeliveryItems.value.length > 1) {
    editDeliveryItems.value.splice(index, 1)
  }
}

function addEditDrugItem() {
  editDrugItems.value.push('')
}

function removeEditDrugItem(index: number) {
  if (editDrugItems.value.length > 1) {
    editDrugItems.value.splice(index, 1)
  }
}

function openEdit(item: RouteItem) {
  editingRoute.value = item
  editKeepPosition.value = true
  editUseCurrentPosition.value = true
  editPosX.value = item.coords?.x ?? 0
  editPosY.value = item.coords?.y ?? 0
  editPosZ.value = item.coords?.z ?? 0
  editPerm.value = item.perm ?? ''
  editLevel.value = item.level ?? 1
  editCollectMin.value = item.collectMin ?? (item.isDrugRoute ? 1200 : 25)
  editCollectMax.value = item.collectMax ?? (item.isDrugRoute ? 1400 : 30)
  editDeliveryItems.value = parseDeliveryItemToArray(item.deliveryItem)
  editSelectedSubRoutes.value = item.subRoutes && item.subRoutes.length > 0 ? [...item.subRoutes] : ['geral', 'sandy', 'paleto', 'norte']
  editWebhook.value = item.webhook ?? ''
  editDrugItems.value = parseDeliveryItemToArray(item.drugItems ?? '')
}

function toggleEditSubRoute(id: string) {
  const i = editSelectedSubRoutes.value.indexOf(id)
  if (i === -1) editSelectedSubRoutes.value.push(id)
  else editSelectedSubRoutes.value.splice(i, 1)
}

function isEditSubRouteSelected(id: string) {
  return editSelectedSubRoutes.value.includes(id)
}

function closeEdit() {
  editingRoute.value = null
}

function saveEdit() {
  if (!editingRoute.value) return
  
  const items = editDeliveryItems.value.filter(item => item.trim() !== '').map(item => item.trim())
  const drugs = editDrugItems.value.filter(item => item.trim() !== '').map(item => item.trim())
  const isDrug = editingRoute.value.isDrugRoute ?? false
  
  const payload: Record<string, unknown> = {
    name: editingRoute.value.name,
    perm: isDrug ? '' : String(editPerm.value).trim(),
    level: isDrug ? 1 : (Number(editLevel.value) || 1),
    collectMin: Number(editCollectMin.value) || (isDrug ? 1200 : 25),
    collectMax: Number(editCollectMax.value) || (isDrug ? 1400 : 30),
    deliveryItem: isDrug ? [] : items,
    sub_routes: editSelectedSubRoutes.value.length > 0 ? [...editSelectedSubRoutes.value] : ['geral', 'sandy', 'paleto', 'norte'],
    webhook: String(editWebhook.value).trim(),
    drugItems: isDrug ? drugs : [],
  }
  if (!editKeepPosition.value) {
    payload.position = editUseCurrentPosition.value ? 'current' : { x: Number(editPosX.value), y: Number(editPosY.value), z: Number(editPosZ.value) }
  }
  sendNui('manager:updateRoute', payload)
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
      <h2 class="text-sm font-bold tracking-wide text-white">Gerenciar Rotas</h2>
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
        {{ filterText.trim() ? 'Nenhuma rota encontrada.' : 'Nenhuma rota cadastrada.' }}
      </p>
      <template v-else>
        <ul class="space-y-1.5">
          <li
            v-for="item in paginatedList"
            :key="item.name"
            class="flex items-center justify-between gap-2 rounded-lg px-2 py-1.5 text-[10px]"
            :style="
              item.isDrugRoute
                ? { background: 'rgba(59, 130, 246, 0.08)', border: '1px solid rgba(59, 130, 246, 0.25)' }
                : { background: 'rgba(86, 196, 242, 0.08)', border: '1px solid rgba(86, 196, 242, 0.2)' }
            "
          >
            <div class="min-w-0 flex-1">
              <span class="font-medium text-white">{{ item.name }}</span>
              <span v-if="item.isDrugRoute" class="ml-2 rounded px-1 py-0.5 text-[9px] font-bold" style="background: rgba(59, 130, 246, 0.2); color: rgba(59, 130, 246, 0.9);">DROGA</span>
              <span v-else class="ml-2 text-gray-400">{{ item.perm || 'sem perm' }}</span>
            </div>
            <div class="flex flex-shrink-0 items-center gap-1">
              <button
                type="button"
                class="flex items-center justify-center rounded p-1 transition-colors"
                :class="item.isDrugRoute ? 'text-blue-400/80 hover:bg-blue-500/20 hover:text-blue-400' : 'text-cyan-400/80 hover:bg-cyan-500/20 hover:text-cyan-400'"
                title="Ir até o local"
                @click="teleportTo(item)"
              >
                <svg class="h-4 w-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z" />
                </svg>
              </button>
              <BaseButton variant="outline" size="sm" @click="openEdit(item)">Editar</BaseButton>
              <BaseButton variant="danger" size="sm" @click="deleteRoute(item.name)">Excluir</BaseButton>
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
          v-if="editingRoute"
          class="fixed inset-0 z-[9999] flex items-center justify-center p-4"
          style="background: rgba(0, 0, 0, 0.7)"
          @click.self="closeEdit"
        >
          <div
            class="max-h-[90vh] w-full max-w-md overflow-y-auto rounded-2xl p-4"
            :style="
              isEditingDrugRoute
                ? { backgroundColor: 'rgba(15, 20, 30, 0.98)', border: '2px solid rgba(59, 130, 246, 0.4)', boxShadow: '0 25px 60px rgba(0, 0, 0, 0.6)' }
                : { backgroundColor: 'rgba(15, 15, 25, 0.98)', border: '2px solid rgba(86, 196, 242, 0.35)', boxShadow: '0 25px 60px rgba(0, 0, 0, 0.6)' }
            "
            @click.stop
          >
            <div class="mb-3 flex items-center justify-between">
              <div class="flex items-center gap-2">
                <h3 class="text-sm font-bold text-white">Editar rota: {{ editingRoute?.name }}</h3>
                <span
                  v-if="isEditingDrugRoute"
                  class="rounded px-1.5 py-0.5 text-[9px] font-bold"
                  style="background: rgba(59, 130, 246, 0.2); color: rgba(59, 130, 246, 0.9);"
                >DROGA</span>
              </div>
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
            <div class="space-y-3">

              <template v-if="!isEditingDrugRoute">
                <div class="grid grid-cols-2 gap-x-3 gap-y-2">
                  <BaseInput v-model="editPerm" label="Perm/Grupo" placeholder="Ex: Arma01" class="col-span-2" />
                  <BaseInput v-model="editLevel" type="number" label="Nível" :min="1" placeholder="1" class="col-span-1" />
                  <div class="col-span-1"></div>
                </div>

                <div
                  class="rounded-lg p-2"
                  :style="{
                    background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                    border: '2px solid rgba(86, 196, 242, 0.3)',
                  }"
                >
                  <div class="mb-2 text-[10px] font-bold uppercase tracking-wider text-cyan-400/90">Coleta</div>
                  <div class="grid grid-cols-2 gap-2">
                    <BaseInput v-model="editCollectMin" type="number" label="Qtd Mínima" placeholder="25" />
                    <BaseInput v-model="editCollectMax" type="number" label="Qtd Máxima" placeholder="30" />
                  </div>
                </div>

                <div
                  class="rounded-lg p-2"
                  :style="{
                    background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                    border: '2px solid rgba(86, 196, 242, 0.3)',
                  }"
                >
                  <div class="mb-2 text-[10px] font-bold uppercase tracking-wider text-cyan-400/90">Itens de Entrega</div>
                  <p class="mb-2 text-[10px] text-gray-400">Itens que o jogador receberá ao coletar na rota</p>
                  <div v-for="(_, ii) in editDeliveryItems" :key="ii" class="mb-1.5 flex gap-1.5">
                    <BaseInput v-model="editDeliveryItems[ii]" placeholder="Ex: pecaarma" class="flex-1" />
                    <BaseButton v-if="editDeliveryItems.length > 1" variant="danger" size="sm" @click="removeEditDeliveryItem(ii)">−</BaseButton>
                  </div>
                  <BaseButton variant="outline" size="sm" @click="addEditDeliveryItem">+ Item</BaseButton>
                </div>
              </template>

              <template v-else>
                <div
                  class="rounded-lg p-2"
                  :style="{
                    background: 'linear-gradient(135deg, rgba(20, 40, 60, 0.85) 0%, rgba(15, 30, 50, 0.95) 100%)',
                    border: '2px solid rgba(59, 130, 246, 0.4)',
                  }"
                >
                  <div class="mb-2 text-[10px] font-bold uppercase tracking-wider" style="color: rgba(59, 130, 246, 0.9)">Drogas Aceitas</div>
                  <p class="mb-2 text-[10px] text-gray-400">Drogas que o jogador poderá vender nesta rota</p>
                  <div v-for="(_, ii) in editDrugItems" :key="ii" class="mb-1.5 flex gap-1.5">
                    <BaseInput v-model="editDrugItems[ii]" placeholder="Ex: ice" class="flex-1" />
                    <BaseButton v-if="editDrugItems.length > 1" variant="danger" size="sm" @click="removeEditDrugItem(ii)">−</BaseButton>
                  </div>
                  <BaseButton variant="outline" size="sm" @click="addEditDrugItem">+ Droga</BaseButton>
                </div>

                <div
                  class="rounded-lg p-2"
                  :style="{
                    background: 'linear-gradient(135deg, rgba(20, 40, 60, 0.85) 0%, rgba(15, 30, 50, 0.95) 100%)',
                    border: '2px solid rgba(59, 130, 246, 0.4)',
                  }"
                >
                  <div class="mb-2 text-[10px] font-bold uppercase tracking-wider" style="color: rgba(59, 130, 246, 0.9)">Pagamento por Unidade</div>
                  <div class="grid grid-cols-2 gap-2">
                    <BaseInput v-model="editCollectMin" type="number" label="Mínimo ($)" placeholder="1200" />
                    <BaseInput v-model="editCollectMax" type="number" label="Máximo ($)" placeholder="1400" />
                  </div>
                </div>
              </template>
              
              <div
                class="rounded-lg p-2"
                :style="{
                  background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
                  border: isEditingDrugRoute ? '2px solid rgba(59, 130, 246, 0.4)' : '2px solid rgba(86, 196, 242, 0.3)',
                }"
              >
                <div
                  class="mb-2 text-[10px] font-bold uppercase tracking-wider"
                  :style="{ color: isEditingDrugRoute ? 'rgba(59, 130, 246, 0.9)' : 'rgba(86, 196, 242, 0.9)' }"
                >Sub-rotas disponíveis</div>
                <p class="mb-2 text-[10px] text-gray-400">Selecione quais sub-rotas o jogador poderá escolher</p>
                <div class="flex flex-wrap gap-2">
                  <button
                    v-for="opt in SUB_ROUTE_OPTIONS"
                    :key="opt.id"
                    type="button"
                    class="rounded-lg border-2 px-2 py-1.5 text-xs font-medium transition-all"
                    :style="
                      isEditSubRouteSelected(opt.id)
                        ? isEditingDrugRoute
                          ? { backgroundColor: 'rgba(59, 130, 246, 0.2)', borderColor: 'rgba(59, 130, 246, 0.5)', color: '#fff' }
                          : { backgroundColor: 'rgba(86, 196, 242, 0.25)', borderColor: 'rgba(86, 196, 242, 0.5)', color: '#fff' }
                        : { backgroundColor: 'rgba(20, 25, 35, 0.5)', borderColor: 'rgba(86, 196, 242, 0.2)', color: 'rgba(255,255,255,0.7)' }
                    "
                    @click="toggleEditSubRoute(opt.id)"
                  >
                    {{ opt.label }}
                  </button>
                </div>
              </div>
              
              <BaseInput v-model="editWebhook" label="Webhook (opcional)" placeholder="https://discord.com/api/webhooks/..." />
              
              <div class="space-y-2">
                <BaseToggle v-model="editKeepPosition" label="Manter coordenadas atuais" />
                <template v-if="!editKeepPosition">
                  <BaseToggle v-model="editUseCurrentPosition" label="Usar minha posição atual" />
                  <div v-show="!editUseCurrentPosition" class="grid grid-cols-3 gap-2">
                    <BaseInput v-model="editPosX" type="number" label="X" />
                    <BaseInput v-model="editPosY" type="number" label="Y" />
                    <BaseInput v-model="editPosZ" type="number" label="Z" />
                  </div>
                </template>
              </div>
            </div>
            <div
              class="mt-4 flex gap-2 border-t pt-3"
              :style="{ borderColor: isEditingDrugRoute ? 'rgba(59, 130, 246, 0.3)' : 'rgba(86, 196, 242, 0.2)' }"
            >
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

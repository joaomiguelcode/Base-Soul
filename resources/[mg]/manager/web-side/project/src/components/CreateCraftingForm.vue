<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted } from 'vue'
import BaseInput from './ui/BaseInput.vue'
import BaseButton from './ui/BaseButton.vue'
import BaseToggle from './ui/BaseToggle.vue'
import BaseSelect from './ui/BaseSelect.vue'
import { useNui } from '../composables/useNui'

const emit = defineEmits<{
  create: [payload: CreateCraftingPayload]
}>()

export interface CreateCraftingPayload {
  perm: string
  level: number
  position: { x: number; y: number; z: number } | 'current'
  webhook: string
  list: [] 
}

interface StationOption {
  name: string
  service: string
  recipeCount: number
}

const { sendNui } = useNui()

const availableStations = ref<StationOption[]>([])
const loadingStations = ref(true)
const selectedStation = ref('')
const level = ref(1)
const useCurrentPosition = ref(true)
const posX = ref(0)
const posY = ref(0)
const posZ = ref(0)
const webhook = ref('')

const stationOptions = computed(() => {
  return availableStations.value.map(s => ({
    value: s.name,
    label: `${s.name} (${s.recipeCount} receitas)`
  }))
})

const selectedStationInfo = computed(() => {
  return availableStations.value.find(s => s.name === selectedStation.value)
})

const canSubmit = computed(() => {
  return selectedStation.value.trim() !== '' && level.value >= 1
})

function handleMessage(event: MessageEvent) {
  if (event.data?.action === 'receiveAvailableStations') {
    availableStations.value = event.data.payload ?? []
    loadingStations.value = false
  }
}

function requestStations() {
  loadingStations.value = true
  sendNui('manager:getAvailableStations')
}

function handleSubmit() {
  if (!canSubmit.value) return
  
  const payload: CreateCraftingPayload = {
    perm: selectedStation.value.trim(),
    level: Number(level.value) || 1,
    position: useCurrentPosition.value ? 'current' : { x: Number(posX.value), y: Number(posY.value), z: Number(posZ.value) },
    webhook: webhook.value.trim(),
    list: [], 
  }
  emit('create', payload)
}

onMounted(() => {
  window.addEventListener('message', handleMessage)
  requestStations()
})

onUnmounted(() => {
  window.removeEventListener('message', handleMessage)
})
</script>

<template>
  <div class="flex h-full min-h-0 flex-col">
    <h2 class="mb-2 flex-shrink-0 text-sm font-bold tracking-wide text-white">Criar Crafting</h2>
    
    <div class="create-form-scroll min-h-0 flex-1 space-y-3 pr-1 overflow-y-auto">
      <div v-if="loadingStations" class="flex items-center justify-center py-8">
        <span class="text-xs text-gray-400">Carregando estações...</span>
      </div>
      
      <template v-else>
        <div>
          <BaseSelect
            v-model="selectedStation"
            label="Estação (do itens.lua)"
            :options="stationOptions"
            placeholder="Selecione uma estação..."
          />
          <p class="mt-1 text-[10px] text-gray-400">
            As receitas são carregadas automaticamente do itens.lua
          </p>
        </div>

        <div
          v-if="selectedStationInfo"
          class="rounded-lg p-2 text-xs"
          :style="{
            background: 'linear-gradient(135deg, rgba(20, 55, 35, 0.8) 0%, rgba(15, 40, 25, 0.9) 100%)',
            border: '2px solid rgba(86, 242, 140, 0.3)',
          }"
        >
          <div class="flex items-center gap-2 mb-1">
            <span class="text-[10px] font-medium uppercase tracking-wider text-green-400">Estação selecionada</span>
          </div>
          <div class="text-white font-medium">{{ selectedStationInfo.name }}</div>
          <div class="text-gray-300 text-[11px]">
            Service: {{ selectedStationInfo.service }} | {{ selectedStationInfo.recipeCount }} receitas disponíveis
          </div>
        </div>

        <BaseInput v-model="level" type="number" label="Nível necessário" :min="1" placeholder="1" />

        <div class="space-y-2">
          <BaseToggle v-model="useCurrentPosition" label="Usar posição atual do jogador" />
          <div v-show="!useCurrentPosition" class="grid grid-cols-3 gap-2">
            <BaseInput v-model="posX" type="number" label="X" />
            <BaseInput v-model="posY" type="number" label="Y" />
            <BaseInput v-model="posZ" type="number" label="Z" />
          </div>
        </div>

        <BaseInput v-model="webhook" label="Webhook (opcional)" placeholder="https://discord.com/api/webhooks/..." />

        <div class="rounded-lg p-2 text-[10px] text-gray-400" :style="{ background: 'rgba(15, 20, 30, 0.6)' }">
          <strong class="text-cyan-400">Como funciona:</strong>
          <ul class="mt-1 space-y-0.5 list-disc list-inside">
            <li>Selecione uma crafting existente</li>
            <li>As receitas já configuradas serão usadas automaticamente</li>
            <li>A posição define onde a bancada de crafting será criada</li>
            <li>O nível define a permissão mínima para acessar</li>
          </ul>
        </div>
      </template>
    </div>
    
    <div class="mt-2 flex-shrink-0 border-t pt-2" :style="{ borderColor: 'rgba(86, 196, 242, 0.2)' }">
      <BaseButton class="w-full" size="md" :disabled="!canSubmit || loadingStations" @click="handleSubmit">
        Criar Crafting
      </BaseButton>
    </div>
  </div>
</template>

<style scoped>
.create-form-scroll {
  scrollbar-width: thin;
  scrollbar-color: rgba(86, 196, 242, 0.5) rgba(15, 20, 30, 0.4);
}
.create-form-scroll::-webkit-scrollbar {
  width: 6px;
}
.create-form-scroll::-webkit-scrollbar-track {
  background: rgba(15, 20, 30, 0.4);
  border-radius: 3px;
}
.create-form-scroll::-webkit-scrollbar-thumb {
  background: rgba(86, 196, 242, 0.5);
  border-radius: 3px;
}
.create-form-scroll::-webkit-scrollbar-thumb:hover {
  background: rgba(86, 196, 242, 0.7);
}
</style>

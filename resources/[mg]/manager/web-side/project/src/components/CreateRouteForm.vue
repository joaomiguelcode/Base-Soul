<script setup lang="ts">
import { ref, computed } from 'vue'
import BaseInput from './ui/BaseInput.vue'
import BaseButton from './ui/BaseButton.vue'
import BaseToggle from './ui/BaseToggle.vue'
import { useNui } from '../composables/useNui'

const emit = defineEmits<{
  create: [payload: CreateRoutePayload]
}>()

const SUB_ROUTE_OPTIONS = [
  { id: 'geral', label: 'Rota Geral' },
  { id: 'sandy', label: 'Rota de Sandy' },
  { id: 'paleto', label: 'Rota de Paleto' },
  { id: 'norte', label: 'Rota do Norte' },
]

export interface CreateRoutePayload {
  name: string
  perm: string
  level: number
  position: { x: number; y: number; z: number } | 'current'
  collectMin: number
  collectMax: number
  deliveryItem: string[]
  sub_routes: string[]
  webhook: string
  isDrugRoute: boolean
  drugItems: string[]
}

const { sendNui } = useNui()

const name = ref('')
const perm = ref('')
const level = ref(1)
const useCurrentPosition = ref(true)
const posX = ref(0)
const posY = ref(0)
const posZ = ref(0)
const collectMin = ref(25)
const collectMax = ref(30)
const deliveryItems = ref<string[]>([''])
const selectedSubRoutes = ref<string[]>(['geral', 'sandy', 'paleto', 'norte'])
const webhook = ref('')
const isDrugRoute = ref(false)
const drugItems = ref<string[]>([''])

function toggleSubRoute(id: string) {
  const i = selectedSubRoutes.value.indexOf(id)
  if (i === -1) selectedSubRoutes.value.push(id)
  else selectedSubRoutes.value.splice(i, 1)
}

function isSubRouteSelected(id: string) {
  return selectedSubRoutes.value.includes(id)
}

const canSubmit = computed(() => {
  if (name.value.trim() === '') return false
  if (selectedSubRoutes.value.length === 0) return false
  if (isDrugRoute.value) {
    return drugItems.value.some(item => item.trim() !== '')
  }
  return deliveryItems.value.some(item => item.trim() !== '')
})

function addDeliveryItem() {
  deliveryItems.value.push('')
}

function removeDeliveryItem(index: number) {
  if (deliveryItems.value.length > 1) {
    deliveryItems.value.splice(index, 1)
  }
}

function addDrugItem() {
  drugItems.value.push('')
}

function removeDrugItem(index: number) {
  if (drugItems.value.length > 1) {
    drugItems.value.splice(index, 1)
  }
}

function handleSubmit() {
  if (!canSubmit.value) return
  
  const items = deliveryItems.value.filter(item => item.trim() !== '').map(item => item.trim())
  const drugs = drugItems.value.filter(item => item.trim() !== '').map(item => item.trim())
  
  const payload: CreateRoutePayload = {
    name: name.value.trim(),
    perm: isDrugRoute.value ? '' : (perm.value.trim() || name.value.trim()),
    level: isDrugRoute.value ? 1 : (Number(level.value) || 1),
    position: useCurrentPosition.value ? 'current' : { x: Number(posX.value), y: Number(posY.value), z: Number(posZ.value) },
    collectMin: Number(collectMin.value) || (isDrugRoute.value ? 1200 : 25),
    collectMax: Number(collectMax.value) || (isDrugRoute.value ? 1400 : 30),
    deliveryItem: isDrugRoute.value ? [] : items,
    sub_routes: selectedSubRoutes.value.length > 0 ? [...selectedSubRoutes.value] : ['geral', 'sandy', 'paleto', 'norte'],
    webhook: webhook.value.trim(),
    isDrugRoute: isDrugRoute.value,
    drugItems: isDrugRoute.value ? drugs : [],
  }
  emit('create', payload)
}
</script>

<template>
  <div class="flex h-full min-h-0 flex-col">
    <h2 class="mb-2 flex-shrink-0 text-sm font-bold tracking-wide text-white">Criar Rota</h2>
    
    <div class="create-form-scroll min-h-0 flex-1 space-y-3 pr-1 overflow-y-auto">
      <BaseInput v-model="name" label="Nome da Rota" placeholder="Ex: Arma07" />

      <div
        class="rounded-lg p-2"
        :style="{
          background: isDrugRoute
            ? 'linear-gradient(135deg, rgba(20, 40, 60, 0.85) 0%, rgba(15, 30, 50, 0.95) 100%)'
            : 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
          border: isDrugRoute ? '2px solid rgba(59, 130, 246, 0.4)' : '2px solid rgba(86, 196, 242, 0.3)',
          transition: 'all 0.2s ease',
        }"
      >
        <BaseToggle v-model="isDrugRoute" label="Esta é uma rota de droga?" />
        <p v-if="isDrugRoute" class="mt-1.5 text-[10px]" style="color: rgba(59, 130, 246, 0.9)">
          Jogadores precisarão ter drogas no inventário para vender nos pontos da rota. A interface de grupo estará disponível ao iniciar.
        </p>
      </div>

      <template v-if="!isDrugRoute">
        <div class="grid grid-cols-2 gap-2">
          <BaseInput v-model="perm" label="Perm/Grupo" :placeholder="name || 'Ex: Arma07'" />
          <BaseInput v-model="level" type="number" label="Nível necessário" :min="1" placeholder="1" />
        </div>
      </template>
      
      <div class="space-y-2">
        <BaseToggle v-model="useCurrentPosition" label="Usar posição atual do jogador" />
        <div v-show="!useCurrentPosition" class="grid grid-cols-3 gap-2">
          <BaseInput v-model="posX" type="number" label="X" />
          <BaseInput v-model="posY" type="number" label="Y" />
          <BaseInput v-model="posZ" type="number" label="Z" />
        </div>
      </div>

      <template v-if="isDrugRoute">
        <div
          class="rounded-lg p-2"
          :style="{
            background: 'linear-gradient(135deg, rgba(20, 40, 60, 0.85) 0%, rgba(15, 30, 50, 0.95) 100%)',
            border: '2px solid rgba(59, 130, 246, 0.4)',
          }"
        >
          <div class="mb-2 text-[10px] font-bold uppercase tracking-wider" style="color: rgba(59, 130, 246, 0.9)">Drogas Aceitas</div>
          <p class="mb-2 text-[10px] text-gray-400">Defina quais drogas o jogador poderá vender nesta rota</p>
          <div v-for="(_, ii) in drugItems" :key="ii" class="mb-1.5 flex gap-1.5">
            <BaseInput v-model="drugItems[ii]" placeholder="Ex: ice" class="flex-1" />
            <BaseButton v-if="drugItems.length > 1" variant="danger" size="sm" @click="removeDrugItem(ii)">−</BaseButton>
          </div>
          <BaseButton variant="outline" size="sm" @click="addDrugItem">+ Droga</BaseButton>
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
            <BaseInput v-model="collectMin" type="number" label="Mínimo ($)" placeholder="1200" />
            <BaseInput v-model="collectMax" type="number" label="Máximo ($)" placeholder="1400" />
          </div>
        </div>
      </template>

      <template v-if="!isDrugRoute">
        <div
          class="rounded-lg p-2"
          :style="{
            background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
            border: '2px solid rgba(86, 196, 242, 0.3)',
          }"
        >
          <div class="mb-2 text-[10px] font-bold uppercase tracking-wider text-cyan-400/90">Coleta</div>
          <div class="grid grid-cols-2 gap-2">
            <BaseInput v-model="collectMin" type="number" label="Qtd Mínima" placeholder="25" />
            <BaseInput v-model="collectMax" type="number" label="Qtd Máxima" placeholder="30" />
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
          <div v-for="(_, ii) in deliveryItems" :key="ii" class="mb-1.5 flex gap-1.5">
            <BaseInput v-model="deliveryItems[ii]" placeholder="Ex: pecaarma" class="flex-1" />
            <BaseButton v-if="deliveryItems.length > 1" variant="danger" size="sm" @click="removeDeliveryItem(ii)">−</BaseButton>
          </div>
          <BaseButton variant="outline" size="sm" @click="addDeliveryItem">+ Item</BaseButton>
        </div>
      </template>
      
      <div
        class="rounded-lg p-2"
        :style="{
          background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
          border: isDrugRoute ? '2px solid rgba(59, 130, 246, 0.4)' : '2px solid rgba(86, 196, 242, 0.3)',
        }"
      >
        <div
          class="mb-2 text-[10px] font-bold uppercase tracking-wider"
          :style="{ color: isDrugRoute ? 'rgba(59, 130, 246, 0.9)' : 'rgba(86, 196, 242, 0.9)' }"
        >Sub-rotas disponíveis</div>
        <p class="mb-2 text-[10px] text-gray-400">Selecione quais sub-rotas o jogador poderá escolher nesta rota</p>
        <div class="flex flex-wrap gap-2">
          <button
            v-for="opt in SUB_ROUTE_OPTIONS"
            :key="opt.id"
            type="button"
            class="rounded-lg border-2 px-3 py-2 text-xs font-medium transition-all"
            :style="
              isSubRouteSelected(opt.id)
                ? isDrugRoute
                  ? { backgroundColor: 'rgba(59, 130, 246, 0.2)', borderColor: 'rgba(59, 130, 246, 0.5)', color: '#fff' }
                  : { backgroundColor: 'rgba(86, 196, 242, 0.25)', borderColor: 'rgba(86, 196, 242, 0.5)', color: '#fff' }
                : { backgroundColor: 'rgba(20, 25, 35, 0.5)', borderColor: 'rgba(86, 196, 242, 0.2)', color: 'rgba(255,255,255,0.7)' }
            "
            @click="toggleSubRoute(opt.id)"
          >
            {{ opt.label }}
          </button>
        </div>
      </div>
      
      <BaseInput v-model="webhook" label="Webhook (opcional)" placeholder="https://discord.com/api/webhooks/..." />
      
      <div class="rounded-lg p-2 text-[10px] text-gray-400" :style="{ background: 'rgba(15, 20, 30, 0.6)' }">
        <strong :style="{ color: isDrugRoute ? 'rgba(59, 130, 246, 0.9)' : 'rgba(86, 196, 242, 0.9)' }">Como funciona:</strong>
        <ul v-if="!isDrugRoute" class="mt-1 space-y-0.5 list-disc list-inside">
          <li>A posição define onde o jogador inicia/finaliza a rota</li>
          <li>As sub-rotas (geral, sandy, paleto, norte) são compartilhadas entre todas as rotas</li>
          <li>O jogador escolhe qual sub-rota seguir ao iniciar</li>
        </ul>
        <ul v-else class="mt-1 space-y-0.5 list-disc list-inside">
          <li>O jogador precisa ter as drogas configuradas no inventário</li>
          <li>Ao iniciar, pode escolher entre modo individual ou grupo</li>
          <li>Cada ponto da rota é um local de venda</li>
          <li>O pagamento é por unidade vendida</li>
        </ul>
      </div>
    </div>
    
    <div class="mt-2 flex-shrink-0 border-t pt-2" :style="{ borderColor: isDrugRoute ? 'rgba(59, 130, 246, 0.3)' : 'rgba(86, 196, 242, 0.2)' }">
      <BaseButton class="w-full" size="md" :disabled="!canSubmit" @click="handleSubmit">
        Criar Rota{{ isDrugRoute ? ' de Droga' : '' }}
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

<script setup lang="ts">
import { ref, computed } from 'vue'
import BaseInput from './ui/BaseInput.vue'
import BaseButton from './ui/BaseButton.vue'
import BaseToggle from './ui/BaseToggle.vue'
import BaseSelect from './ui/BaseSelect.vue'

const emit = defineEmits<{
  create: [payload: CreateChestPayload]
}>()

export interface CreateChestPayload {
  name: string
  position: { x: number; y: number; z: number } | 'current'
  weight: number
  accessWho: string
  groupLevel: number
  mode: string
  webhook: string
  webhookLider?: string
  accessWhoLider?: string
  groupLevelLider?: number
}

const modeOptions = [
  { value: '2', label: 'Modo 2 - Simples (1 opção)' },
  { value: '4', label: 'Modo 4 - Membro + Líder' },
]

const name = ref('')
const useCurrentPosition = ref(true)
const posX = ref(0)
const posY = ref(0)
const posZ = ref(0)
const weight = ref(50)
const accessWho = ref('')
const groupLevel = ref(1)
const mode = ref('2')
const webhook = ref('')
const webhookLider = ref('')
const accessWhoLider = ref('')
const groupLevelLider = ref(3)

const canSubmit = computed(() => !!name.value.trim())

function handleSubmit() {
  if (!canSubmit.value) return
  const payload: CreateChestPayload = {
    name: name.value.trim(),
    position: useCurrentPosition.value ? 'current' : { x: Number(posX.value), y: Number(posY.value), z: Number(posZ.value) },
    weight: Number(weight.value) || 50,
    accessWho: accessWho.value.trim(),
    groupLevel: Number(groupLevel.value) || 1,
    mode: mode.value || '2',
    webhook: webhook.value.trim(),
    webhookLider: mode.value === '4' ? webhookLider.value.trim() : '',
    accessWhoLider: mode.value === '4' ? accessWhoLider.value.trim() : '',
    groupLevelLider: mode.value === '4' ? (Number(groupLevelLider.value) || 3) : undefined,
  }
  emit('create', payload)
}
</script>

<template>
  <div class="flex h-full min-h-0 flex-col">
    <h2 class="mb-2 text-sm font-bold tracking-wide text-white">Criar Baú</h2>
    <div class="create-form-scroll flex-1 min-h-0 overflow-y-auto pr-1">
      <div class="grid grid-cols-2 gap-x-3 gap-y-2">
        <BaseInput v-model="name" label="Nome do baú" placeholder="Ex: Baú da Base" class="col-span-2" />
        <div class="col-span-2 flex items-center gap-2">
          <BaseToggle v-model="useCurrentPosition" label="Usar posição atual" />
          <div v-show="!useCurrentPosition" class="flex gap-2 flex-1">
            <BaseInput v-model="posX" type="number" label="X" />
            <BaseInput v-model="posY" type="number" label="Y" />
            <BaseInput v-model="posZ" type="number" label="Z" />
          </div>
        </div>
        <BaseInput v-model="weight" type="number" label="Peso" :min="1" placeholder="50" />
        <BaseSelect v-model="mode" label="Modo do baú" :options="modeOptions" class="col-span-2" />
        <template v-if="mode === '4'">
          <p class="col-span-2 text-[10px] font-medium text-cyan-400/90">Acesso Membro</p>
          <BaseInput v-model="groupLevel" type="number" label="Nível do grupo (membro)" :min="1" placeholder="1" />
          <BaseInput v-model="accessWho" label="Quem pode acessar (membro)" placeholder="Ex: policia" class="col-span-2" />
          <p class="col-span-2 text-[10px] font-medium text-cyan-400/90">Acesso Líder</p>
          <BaseInput v-model="groupLevelLider" type="number" label="Nível do grupo (líder)" :min="1" placeholder="3" />
          <BaseInput v-model="accessWhoLider" label="Quem pode acessar (líder)" placeholder="Deixe em branco para usar o mesmo do membro" class="col-span-2" />
        </template>
        <template v-else>
          <BaseInput v-model="groupLevel" type="number" label="Nível do grupo" :min="1" placeholder="1" />
          <BaseInput v-model="accessWho" label="Quem pode acessar" placeholder="Ex: policia" class="col-span-2" />
        </template>
        <BaseInput v-model="webhook" :label="mode === '4' ? 'Webhook Membro (opcional)' : 'Webhook (opcional)'" placeholder="https://discord.com/api/webhooks/..." class="col-span-2" />
        <BaseInput v-if="mode === '4'" v-model="webhookLider" label="Webhook Líder (opcional)" placeholder="https://discord.com/api/webhooks/..." class="col-span-2" />
      </div>
    </div>
    <div class="mt-2 border-t pt-2 flex-shrink-0" :style="{ borderColor: 'rgba(86, 196, 242, 0.2)' }">
      <BaseButton class="w-full" size="md" :disabled="!canSubmit" @click="handleSubmit">Criar</BaseButton>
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

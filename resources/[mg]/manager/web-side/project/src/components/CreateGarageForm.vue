<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted, watch } from 'vue'
import BaseInput from './ui/BaseInput.vue'
import BaseButton from './ui/BaseButton.vue'
import BaseToggle from './ui/BaseToggle.vue'
import { useNui } from '../composables/useNui'
import { useGarageFormRestore } from '../composables/useGarageFormRestore'

const emit = defineEmits<{
  create: [payload: CreateGaragePayload]
}>()

export interface CreateGaragePayload {
  name: string
  isPublic: boolean
  perm?: string
  blipCoords: [number, number, number]
  spawnCoords: [number, number, number, number][]
  vehicles: string[]
}

const { sendNui } = useNui()
const { pendingRestore, consumePendingRestore } = useGarageFormRestore()
const name = ref('')
const isPublic = ref(true)
const perm = ref('')
const useCurrentBlip = ref(true)
const blipX = ref(0)
const blipY = ref(0)
const blipZ = ref(0)
const spawns = ref<{ x: number; y: number; z: number; heading: number }[]>([])
const vehiclesList = ref<string[]>([''])

const canSubmit = computed(() => !!name.value.trim())

const sectionStyle = {
  background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
  border: '2px solid rgba(86, 196, 242, 0.3)',
}

function addVehicle() {
  vehiclesList.value.push('')
}

function removeVehicle(index: number) {
  if (vehiclesList.value.length > 1) vehiclesList.value.splice(index, 1)
}

function applyRestore(data: { spawns: { x: number; y: number; z: number; heading: number }[]; formState?: { name: string; isPublic: boolean; perm: string; useCurrentBlip: boolean; blipX: number; blipY: number; blipZ: number; vehiclesList: string[]; spawns?: { x: number; y: number; z: number; heading: number }[] } }) {
  const spawnsToApply = data.spawns?.length ? data.spawns : (data.formState?.spawns || [])
  spawns.value = spawnsToApply.map((s) => ({
      x: Number(s.x),
    y: Number(s.y),
    z: Number(s.z),
    heading: Number(s.heading ?? 0),
  }))
  if (data.formState && typeof data.formState === 'object') {
    const fs = data.formState
    name.value = fs.name ?? ''
    isPublic.value = fs.isPublic ?? true
    perm.value = fs.perm ?? ''
    useCurrentBlip.value = fs.useCurrentBlip ?? true
    blipX.value = Number(fs.blipX ?? 0)
    blipY.value = Number(fs.blipY ?? 0)
    blipZ.value = Number(fs.blipZ ?? 0)
    vehiclesList.value = Array.isArray(fs.vehiclesList) && fs.vehiclesList.length > 0 ? [...fs.vehiclesList] : ['']
  }
}

function startSpawnPositioning() {
  const formState = {
    name: name.value,
    isPublic: isPublic.value,
    perm: perm.value,
    useCurrentBlip: useCurrentBlip.value,
    blipX: blipX.value,
    blipY: blipY.value,
    blipZ: blipZ.value,
    vehiclesList: [...vehiclesList.value],
    spawns: [...spawns.value],
  }
  sendNui('manager:startSpawnPositioning', { formState })
}

function handleSubmit() {
  if (!canSubmit.value) return
  const blipCoords: [number, number, number] = useCurrentBlip.value
    ? [0, 0, 0]
    : [Number(blipX.value), Number(blipY.value), Number(blipZ.value)]
  const spawnCoords: [number, number, number, number][] =
    spawns.value.length > 0
      ? spawns.value.map((s) => [Number(s.x), Number(s.y), Number(s.z), Number(s.heading)] as [number, number, number, number])
      : [[0, 0, 0, 0]]
  const vehicles = vehiclesList.value.filter((v) => v.trim()).map((v) => v.trim())

  const payload: CreateGaragePayload = {
    name: name.value.trim(),
    isPublic: isPublic.value,
    perm: isPublic.value ? undefined : perm.value.trim() || undefined,
    blipCoords,
    spawnCoords,
    vehicles,
  }
  emit('create', payload)
}

watch(pendingRestore, (data) => {
  if (data) {
    applyRestore(data)
    consumePendingRestore()
  }
}, { immediate: true })

onMounted(() => {
  const data = pendingRestore.value
  if (data) {
    applyRestore(data)
    consumePendingRestore()
  }
})
</script>

<template>
  <div class="flex h-full min-h-0 flex-col">
    <h2 class="mb-2 flex-shrink-0 text-sm font-bold tracking-wide text-white">Criar Garagem</h2>
    <div class="scrollbar-invisible min-h-0 flex-1 space-y-3 pr-1">
      <div class="rounded-lg p-2" :style="sectionStyle">
        <div class="mb-2 text-[10px] font-bold uppercase tracking-wider text-cyan-400/90">Identificação</div>
        <div class="space-y-2">
          <BaseInput v-model="name" label="Nome" placeholder="Ex: Public, BlindadoLavagem04" />
          <BaseToggle v-model="isPublic" label="Garagem pública" />
          <BaseInput v-if="!isPublic" v-model="perm" label="Permissão" placeholder="Ex: BlindadoLavagem04" />
        </div>
      </div>
      <div class="rounded-lg p-2" :style="sectionStyle">
        <div class="mb-2 text-[10px] font-bold uppercase tracking-wider text-cyan-400/90">Coordenada do blip</div>
        <div class="flex items-center gap-2 flex-wrap">
          <BaseToggle v-model="useCurrentBlip" label="Usar posição atual" />
          <div v-show="!useCurrentBlip" class="flex gap-1.5 flex-1 min-w-0">
            <BaseInput v-model="blipX" type="number" label="X" class="flex-1" />
            <BaseInput v-model="blipY" type="number" label="Y" class="flex-1" />
            <BaseInput v-model="blipZ" type="number" label="Z" class="flex-1" />
          </div>
        </div>
      </div>

      <div class="rounded-lg p-2" :style="sectionStyle">
        <div class="mb-2 text-[10px] font-bold uppercase tracking-wider text-cyan-400/90">Coordenadas de spawn</div>
        <div class="space-y-2">
          <p class="text-[10px] text-gray-400">
            Setas/WASD = mover | Segurar ALT = movimento lento | F2 = adicionar spawn | ENTER = finalizar.
          </p>
          <BaseButton variant="outline" size="md" class="w-full" @click="startSpawnPositioning">
            Posicionar spawns
          </BaseButton>
          <p v-if="spawns.length > 0" class="text-[10px] text-cyan-400">{{ spawns.length }} spawn(s) definido(s)</p>
        </div>
      </div>

      <div class="rounded-lg p-2" :style="sectionStyle">
        <div class="mb-2 text-[10px] font-bold uppercase tracking-wider text-cyan-400/90">Veículos desta garagem</div>
        <div class="space-y-1.5">
          <div v-for="(v, vi) in vehiclesList" :key="vi" class="flex gap-1.5">
            <BaseInput v-model="vehiclesList[vi]" placeholder="Ex: sultan, adder" class="flex-1" />
            <BaseButton v-if="vehiclesList.length > 1" variant="danger" size="sm" @click="removeVehicle(vi)">−</BaseButton>
          </div>
          <BaseButton variant="outline" size="sm" @click="addVehicle">+ Veículo</BaseButton>
        </div>
      </div>
    </div>
    <div class="mt-2 flex-shrink-0 border-t pt-2" :style="{ borderColor: 'rgba(86, 196, 242, 0.2)' }">
      <BaseButton class="w-full" size="md" :disabled="!canSubmit" @click="handleSubmit">Criar</BaseButton>
    </div>
  </div>
</template>

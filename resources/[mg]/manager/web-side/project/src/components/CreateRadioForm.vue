<script setup lang="ts">
import { ref, computed } from 'vue'
import BaseInput from './ui/BaseInput.vue'
import BaseButton from './ui/BaseButton.vue'

const emit = defineEmits<{
  create: [payload: CreateRadioPayload]
}>()

export interface CreateRadioPayload {
  frequency: number
  name: string
}

const frequencyInput = ref<number | string>('')
const nameInput = ref('')

const canSubmit = computed(() => {
  const freq = Number(frequencyInput.value)
  return !isNaN(freq) && freq > 0 && nameInput.value.trim().length > 0
})

const sectionStyle = {
  background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
  border: '2px solid rgba(86, 196, 242, 0.3)',
}

function handleSubmit() {
  if (!canSubmit.value) return
  const freq = Number(frequencyInput.value)
  emit('create', {
    frequency: freq,
    name: nameInput.value.trim(),
  })
  frequencyInput.value = ''
  nameInput.value = ''
}
</script>

<template>
  <div class="flex h-full min-h-0 flex-col">
    <h2 class="mb-2 flex-shrink-0 text-sm font-bold tracking-wide text-white">Criar frequência de rádio</h2>
    <div class="scrollbar-invisible min-h-0 flex-1 space-y-3 pr-1">
      <div class="rounded-lg p-2" :style="sectionStyle">
        <div class="mb-2 text-[10px] font-bold uppercase tracking-wider text-cyan-400/90">Frequência</div>
        <div class="space-y-2">
          <BaseInput
            v-model="frequencyInput"
            type="number"
            label="Número da frequência"
            placeholder="Ex: 153, 190, 200"
            :min="1"
          />
          <BaseInput v-model="nameInput" label="Nome" placeholder="Ex: Bombeiro, Police, Paramedic01" />
        </div>
      </div>
    </div>
    <div class="mt-2 flex-shrink-0 border-t pt-2" :style="{ borderColor: 'rgba(86, 196, 242, 0.2)' }">
      <BaseButton class="w-full" size="md" :disabled="!canSubmit" @click="handleSubmit">Adicionar</BaseButton>
    </div>
  </div>
</template>

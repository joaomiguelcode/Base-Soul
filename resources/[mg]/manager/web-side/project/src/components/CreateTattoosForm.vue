<script setup lang="ts">
import { ref } from 'vue'
import BaseButton from './ui/BaseButton.vue'
import BaseInput from './ui/BaseInput.vue'

const emit = defineEmits<{
  create: [payload: CreateTattoosPayload]
}>()

export interface CreateTattoosPayload {
  name?: string
}

const nameInput = ref('')

const sectionStyle = {
  background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.8) 0%, rgba(15, 25, 40, 0.9) 100%)',
  border: '2px solid rgba(86, 196, 242, 0.3)',
}

function handleSubmit() {
  emit('create', {
    name: nameInput.value.trim().slice(0, 50) || undefined,
  })
  nameInput.value = ''
}
</script>

<template>
  <div class="flex h-full min-h-0 flex-col">
    <h2 class="mb-2 flex-shrink-0 text-sm font-bold tracking-wide text-white">Criar Estúdio de Tatuagem</h2>
    <div class="scrollbar-invisible min-h-0 flex-1 space-y-3 pr-1">
      <div class="rounded-lg p-2" :style="sectionStyle">
        <div class="mb-2 text-[10px] font-bold uppercase tracking-wider text-cyan-400/90">Localização</div>
        <p class="text-[10px] text-gray-400 mb-2">
          Usará sua posição e heading atuais. ID gerado automaticamente (próximo após o último).
        </p>
        <BaseInput v-model="nameInput" label="Nome do marker/blip (opcional)" placeholder="Ex: Tattoo Centro" />

      </div>
    </div>
    <div class="mt-2 flex-shrink-0 border-t pt-2" :style="{ borderColor: 'rgba(86, 196, 242, 0.2)' }">
      <BaseButton class="w-full" size="md" @click="handleSubmit">Adicionar</BaseButton>
    </div>
  </div>
</template>

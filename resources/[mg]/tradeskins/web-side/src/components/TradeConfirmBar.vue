<script setup lang="ts">
import { onMounted, onUnmounted, ref } from 'vue'

const props = defineProps<{
  hasSession: boolean
  selfConfirmed: boolean
  otherConfirmed: boolean
  selfLocked: boolean
  expiresAt: number
  loading: boolean
}>()

const emit = defineEmits<{
  confirm: []
  cancel: []
}>()

const nowRef = ref(Math.floor(Date.now() / 1000))
let timer: ReturnType<typeof setInterval> | null = null

onMounted(() => {
  timer = setInterval(() => {
    nowRef.value = Math.floor(Date.now() / 1000)
  }, 1000)
})

onUnmounted(() => {
  if (timer) {
    clearInterval(timer)
    timer = null
  }
})

function remainingSeconds() {
  if (!props.expiresAt) {
    return 0
  }
  const diff = props.expiresAt - nowRef.value
  return diff > 0 ? diff : 0
}
</script>

<template>
  <div class="rounded-lg border p-2" style="border-color: rgba(20, 129, 165, 0.2); background: rgba(8, 12, 20, 0.7);">
    <div v-if="hasSession" class="flex flex-col gap-2">
      <div class="grid grid-cols-3 gap-1.5 text-[11px]">
        <span class="rounded-md px-2 py-1 text-center font-semibold" :style="selfConfirmed ? { background: 'rgba(134,239,172,0.15)', color: '#86efac' } : { background: 'rgba(251,191,36,0.12)', color: '#fbbf24' }">
          Você: {{ selfConfirmed ? 'confirmado' : 'pendente' }}
        </span>
        <span class="rounded-md px-2 py-1 text-center font-semibold" :style="otherConfirmed ? { background: 'rgba(134,239,172,0.15)', color: '#86efac' } : { background: 'rgba(251,191,36,0.12)', color: '#fbbf24' }">
          Outro: {{ otherConfirmed ? 'confirmado' : 'pendente' }}
        </span>
        <span class="rounded-md px-2 py-1 text-center font-semibold" style="background: rgba(20,129,165,0.12); color: #94a3b8;">Tempo: {{ remainingSeconds() }}s</span>
      </div>
      <div class="flex items-center gap-2">
        <button
          type="button"
          class="panel-btn flex-1 rounded-md px-2 py-1 text-[11px] font-semibold"
          style="background: rgba(20, 129, 165, 0.2); color: #7dd3fc;"
          :disabled="loading || selfLocked"
          @click="emit('confirm')"
        >
          {{ selfLocked ? 'Confirmado' : 'Confirmar troca' }}
        </button>
        <button
          type="button"
          class="panel-btn flex-1 rounded-md px-2 py-1 text-[11px] font-semibold"
          style="background: rgba(239, 68, 68, 0.15); color: #fca5a5;"
          :disabled="loading"
          @click="emit('cancel')"
        >
          Cancelar
        </button>
      </div>
    </div>
    <p v-else class="text-[11px]" style="color: #94a3b8;">Sem trade ativa.</p>
  </div>
</template>

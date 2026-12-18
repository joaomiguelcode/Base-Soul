<script setup lang="ts">
import { ref } from 'vue'
import type { InviteData } from '@/types'

defineProps<{
  pendingInvite: InviteData | null
  hasSession: boolean
  loading: boolean
}>()

const emit = defineEmits<{
  invite: [targetPassport: number]
  acceptInvite: []
  declineInvite: []
}>()

const target = ref('')

function submitInvite() {
  const parsed = Number(target.value)
  if (!Number.isInteger(parsed) || parsed <= 0) {
    return
  }
  emit('invite', parsed)
  target.value = ''
}
</script>

<template>
  <div class="rounded-lg border p-2" style="border-color: rgba(20, 129, 165, 0.2); background: rgba(8, 12, 20, 0.7);">
    <template v-if="pendingInvite">
      <div class="flex items-center justify-between gap-2">
        <div>
          <p class="text-[11px] font-semibold" style="color: #7dd3fc;">Convite recebido</p>
          <p class="text-[11px]" style="color: #94a3b8;">{{ pendingInvite.fromName }} (#{{ pendingInvite.fromPassport }}) quer trocar skins.</p>
        </div>
        <div class="flex items-center gap-2">
          <button
            type="button"
            class="panel-btn rounded-md px-2 py-1 text-[11px] font-semibold"
            style="background: rgba(20, 129, 165, 0.2); color: #7dd3fc;"
            :disabled="loading"
            @click="emit('acceptInvite')"
          >
            Aceitar
          </button>
          <button
            type="button"
            class="panel-btn rounded-md px-2 py-1 text-[11px] font-semibold"
            style="background: rgba(239, 68, 68, 0.15); color: #fca5a5;"
            :disabled="loading"
            @click="emit('declineInvite')"
          >
            Recusar
          </button>
        </div>
      </div>
    </template>
    <template v-else-if="!hasSession">
      <div class="flex items-end gap-2">
        <div class="flex-1">
          <p class="mb-1 text-[11px] font-semibold" style="color: #7dd3fc;">Enviar solicitação</p>
          <input
            v-model="target"
            type="number"
            min="1"
            class="panel-input w-full rounded-md border px-2 py-1.5 text-xs"
            style="border-color: rgba(20, 129, 165, 0.25); background: rgba(11, 16, 26, 0.8); color: #e2e8f0;"
            placeholder="Passaporte do player"
            :disabled="loading"
          />
        </div>
        <button
          type="button"
          class="panel-btn rounded-md px-3 py-1.5 text-xs font-semibold"
          style="background: rgba(20, 129, 165, 0.2); color: #7dd3fc;"
          :disabled="loading"
          @click="submitInvite"
        >
          Enviar convite
        </button>
      </div>
    </template>
    <template v-else>
      <p class="text-[11px]" style="color: #94a3b8;">Trade em andamento. Finalize ou cancele para iniciar outra.</p>
    </template>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, onUnmounted } from 'vue'
import BaseButton from './ui/BaseButton.vue'
import BaseInput from './ui/BaseInput.vue'
import { useNui } from '../composables/useNui'

const { sendNui } = useNui()

const checkPhone = ref('')
const checkLoading = ref(false)
const checkResult = ref<{ available: boolean; owner_id?: number; error?: string } | null>(null)

const updatePassport = ref('')
const updatePhone = ref('')
const updateLoading = ref(false)
const updateResult = ref<{ success: boolean; old_phone?: string; new_phone?: string; passport?: number; error?: string } | null>(null)

function handleMessage(event: MessageEvent) {
  if (event.data?.action === 'phoneCheckResult') {
    checkResult.value = event.data.payload
    checkLoading.value = false
  }
  if (event.data?.action === 'phoneUpdateResult') {
    updateResult.value = event.data.payload
    updateLoading.value = false
  }
}

function doCheckPhone() {
  const phone = checkPhone.value.trim()
  if (!phone) return
  checkLoading.value = true
  checkResult.value = null
  sendNui('manager:checkPhone', { phone })
}

function doUpdatePhone() {
  const passport = updatePassport.value.trim()
  const phone = updatePhone.value.trim()
  if (!passport || !phone) return
  updateLoading.value = true
  updateResult.value = null
  sendNui('manager:updatePlayerPhone', { passport, phone })
}

onMounted(() => {
  window.addEventListener('message', handleMessage)
})

onUnmounted(() => {
  window.removeEventListener('message', handleMessage)
})
</script>

<template>
  <div class="flex h-full min-h-0 flex-col gap-3">

    <div
      class="rounded-xl p-3"
      style="background: rgba(86,196,242,0.06); border: 1px solid rgba(86,196,242,0.2);"
    >
      <h2 class="mb-2 text-sm font-bold tracking-wide text-white">Verificar Número</h2>
      <p class="mb-3 text-[10px] text-gray-400">Consulte se um número de telefone está disponível ou em uso.</p>
      <label class="mb-1 block text-[10px] font-medium uppercase tracking-wide text-gray-400">Número de Telefone</label>
      <div class="flex items-center gap-2">
        <div class="flex-1">
          <BaseInput
            v-model="checkPhone"
            placeholder="Ex: 123-456 ou qualquer formato"
            @keydown.enter="doCheckPhone"
          />
        </div>
        <BaseButton
          variant="default"
          size="sm"
          :disabled="checkLoading || !checkPhone.trim()"
          @click="doCheckPhone"
        >
          {{ checkLoading ? 'Verificando...' : 'Verificar' }}
        </BaseButton>
      </div>

      <transition name="fade">
        <div v-if="checkResult" class="mt-1 rounded-lg px-3 py-2 text-[11px] font-medium"
          :style="checkResult.available
            ? 'background: rgba(34,197,94,0.15); border: 1px solid rgba(34,197,94,0.4); color: #86efac;'
            : 'background: rgba(239,68,68,0.12); border: 1px solid rgba(239,68,68,0.35); color: #fca5a5;'"
        >
          <template v-if="checkResult.error">
            Erro: {{ checkResult.error }}
          </template>
          <template v-else-if="checkResult.available">
            Disponível — nenhum personagem usa este número.
          </template>
          <template v-else>
            Em uso pelo personagem ID <span class="font-bold text-white">{{ checkResult.owner_id }}</span>.
          </template>
        </div>
      </transition>
    </div>

    <div
      class="rounded-xl p-3"
      style="background: rgba(86,196,242,0.06); border: 1px solid rgba(86,196,242,0.2);"
    >
      <h2 class="mb-2 text-sm font-bold tracking-wide text-white">Alterar Número do Personagem</h2>
      <p class="mb-3 text-[10px] text-gray-400">Informe o ID (passport) do personagem e o novo número desejado.</p>

      <div class="mb-1 flex gap-2">
        <label class="w-32 flex-shrink-0 text-[10px] font-medium uppercase tracking-wide text-gray-400">Passport / ID</label>
        <label class="flex-1 text-[10px] font-medium uppercase tracking-wide text-gray-400">Novo Número</label>
      </div>
      <div class="flex items-center gap-2">
        <div class="w-32 flex-shrink-0">
          <BaseInput
            v-model="updatePassport"
            placeholder="Ex: 1234"
            type="number"
            :min="1"
          />
        </div>
        <div class="flex-1">
          <BaseInput
            v-model="updatePhone"
            placeholder="Ex: 999-888 ou qualquer valor"
            @keydown.enter="doUpdatePhone"
          />
        </div>
        <BaseButton
          variant="default"
          size="sm"
          :disabled="updateLoading || !updatePassport.trim() || !updatePhone.trim()"
          @click="doUpdatePhone"
        >
          {{ updateLoading ? 'Salvando...' : 'Alterar' }}
        </BaseButton>
      </div>

      <transition name="fade">
        <div v-if="updateResult" class="mt-1 rounded-lg px-3 py-2 text-[11px] font-medium"
          :style="updateResult.success
            ? 'background: rgba(34,197,94,0.15); border: 1px solid rgba(34,197,94,0.4); color: #86efac;'
            : 'background: rgba(239,68,68,0.12); border: 1px solid rgba(239,68,68,0.35); color: #fca5a5;'"
        >
          <template v-if="updateResult.success">
            Número do ID <span class="font-bold text-white">{{ updateResult.passport }}</span> alterado:
            <span class="text-gray-300">{{ updateResult.old_phone }}</span>
            →
            <span class="font-bold text-white">{{ updateResult.new_phone }}</span>
          </template>
          <template v-else>
            Erro: {{ updateResult.error }}
          </template>
        </div>
      </transition>
    </div>

  </div>
</template>

<style scoped>
.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.2s ease, transform 0.2s ease;
}
.fade-enter-from {
  opacity: 0;
  transform: translateY(-4px);
}
.fade-leave-to {
  opacity: 0;
  transform: translateY(-4px);
}
</style>

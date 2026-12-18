<script setup lang="ts">
import { computed, onMounted, onUnmounted, ref } from 'vue'
import TradeLayout from '@/components/TradeLayout.vue'
import { useNui } from '@/composables/useNui'
import type { HistoryItem, NuiEventMessage, ServerResponse, TradeStatePayload } from '@/types'

const { post, close } = useNui()
const isDev = typeof window !== 'undefined' && typeof window.GetParentResourceName !== 'function'

const visible = ref(false)
const previewHintVisible = ref(false)
const tradeSuccessVisible = ref(false)
let tradeSuccessTimer: ReturnType<typeof setTimeout> | null = null
const loading = ref(false)
const historyVisible = ref(false)
const historyLoading = ref(false)
const historyList = ref<HistoryItem[]>([])
const search = ref('')
const inventory = ref<TradeStatePayload['inventory']>([])
const pendingInvite = ref<TradeStatePayload['pendingInvite']>(null)
const session = ref<TradeStatePayload['session']>(null)

const filteredInventory = computed(() => {
  const q = search.value.trim().toLowerCase()
  if (!q) {
    return inventory.value
  }
  return inventory.value.filter((item) => item.name.toLowerCase().includes(q) || item.weaponModel.toLowerCase().includes(q) || item.skinId.toLowerCase().includes(q))
})

function applyState(payload?: TradeStatePayload) {
  if (!payload) {
    return
  }
  inventory.value = Array.isArray(payload.inventory) ? payload.inventory : []
  pendingInvite.value = payload.pendingInvite ?? null
  session.value = payload.session ?? null
}

function notifyResult(res: ServerResponse | null) {
  if (!res || res.ok || !res.message) {
    return
  }
}

async function request<T extends ServerResponse>(action: string, data?: Record<string, unknown>) {
  loading.value = true
  try {
    const res = await post<T>(action, data)
    notifyResult(res)
    if (res?.payload) {
      applyState(res.payload)
    }
    return res
  } finally {
    loading.value = false
  }
}

async function sendInvite(targetPassport: number) {
  await request<ServerResponse>('trade:invite', { targetPassport })
}

async function acceptInvite() {
  await request<ServerResponse>('trade:respondInvite', { accept: true })
}

async function declineInvite() {
  await request<ServerResponse>('trade:respondInvite', { accept: false })
}

async function addSkin(skinId: string) {
  await request<ServerResponse>('trade:addSkin', { skinId })
}

async function removeSkin(skinId: string) {
  await request<ServerResponse>('trade:removeSkin', { skinId })
}

async function previewSkin(skinId: string) {
  await post('trade:previewSkin', { skinId })
  visible.value = false
}

function formatHistoryDate(unixTime: number) {
  const date = new Date((unixTime || 0) * 1000)
  return date.toLocaleString('pt-BR')
}

async function fetchHistory() {
  historyLoading.value = true
  try {
    const res = await post<{ ok: boolean; message: string; history: HistoryItem[] }>('trade:getHistory')
    if (Array.isArray(res?.history)) {
      historyList.value = res.history
      return
    }

    if (res?.history && typeof res.history === 'object') {
      historyList.value = Object.values(res.history as Record<string, HistoryItem>)
      return
    }

    historyList.value = []
  } finally {
    historyLoading.value = false
  }
}

async function openHistory() {
  historyVisible.value = true
  await fetchHistory()
}

function closeHistory() {
  historyVisible.value = false
}

async function confirmTrade() {
  await request<ServerResponse>('trade:confirm')
}

async function cancelTrade() {
  await request<ServerResponse>('trade:cancel')
}

async function closeNui() {
  await close()
  historyVisible.value = false
  visible.value = false
}

function onMessage(event: MessageEvent<NuiEventMessage>) {
  const data = event.data
  if (!data || !data.action) {
    return
  }

  if (data.action === 'open') {
    previewHintVisible.value = false
    visible.value = true
    applyState(data.payload)
  }

  if (data.action === 'state') {
    applyState(data.payload)
    const hasSession = !!data.payload?.session
    const hasPendingInvite = !!data.payload?.pendingInvite
    visible.value = hasSession || hasPendingInvite
  }

  if (data.action === 'close') {
    historyVisible.value = false
    visible.value = false
  }

  if (data.action === 'preview:open') {
    previewHintVisible.value = true
  }

  if (data.action === 'preview:close') {
    previewHintVisible.value = false
  }

  if (data.action === 'trade:success') {
    if (tradeSuccessTimer) {
      clearTimeout(tradeSuccessTimer)
    }
    tradeSuccessVisible.value = true
    tradeSuccessTimer = setTimeout(() => {
      tradeSuccessVisible.value = false
      tradeSuccessTimer = null
    }, 4500)
  }
}

function onKeyDown(event: KeyboardEvent) {
  if (event.key !== 'Escape' || !visible.value) {
    return
  }
  event.preventDefault()
  if (historyVisible.value) {
    closeHistory()
    return
  }
  closeNui()
}

function applyDevMock() {
  visible.value = true
  inventory.value = [
    { skinId: 'CW_W_PI_PISTOLMK2', name: 'Pistol MK2 Blue', weaponModel: 'WEAPON_PISTOL_MK2' },
    { skinId: 'CW_W_AR_CARBINERIFLE', name: 'Carbine Carbon', weaponModel: 'WEAPON_CARBINERIFLE' },
    { skinId: 'CW_W_SG_PUMPSHOTGUN', name: 'Pump Desert', weaponModel: 'WEAPON_PUMPSHOTGUN' }
  ]
  pendingInvite.value = null
  session.value = null
}

onMounted(async () => {
  window.addEventListener('message', onMessage)
  document.addEventListener('keydown', onKeyDown)
  if (isDev) {
    applyDevMock()
    return
  }
  await request<ServerResponse>('trade:refresh')
})

onUnmounted(() => {
  if (tradeSuccessTimer) {
    clearTimeout(tradeSuccessTimer)
    tradeSuccessTimer = null
  }
  window.removeEventListener('message', onMessage)
  document.removeEventListener('keydown', onKeyDown)
})
</script>

<template>
  <Transition name="slide-panel" mode="out-in">
    <div
      v-if="visible"
      class="fixed inset-0 flex items-center justify-center font-geist"
      style="background: transparent;"
    >
      <!-- <div
        class="pointer-events-none absolute left-0 top-0 h-full w-[26rem]"
        style="background: linear-gradient(90deg, rgba(2, 6, 14, 0.7) 0%, rgba(3, 8, 18, 0.38) 52%, rgba(3, 8, 18, 0) 100%);"
      /> -->
      <div style="transform: scale(1.1); transform-origin: center center;">
        <TradeLayout
          :inventory="inventory"
          :filtered-inventory="filteredInventory"
          :pending-invite="pendingInvite"
          :session="session"
          :search="search"
          :loading="loading"
          @close="closeNui"
          @update-search="search = $event"
          @invite="sendInvite"
          @accept-invite="acceptInvite"
          @decline-invite="declineInvite"
          @add-skin="addSkin"
          @remove-skin="removeSkin"
          @preview-skin="previewSkin"
          @open-history="openHistory"
          @confirm="confirmTrade"
          @cancel="cancelTrade"
        />
      </div>
    </div>
  </Transition>
  <Transition name="history-modal">
    <div
      v-if="visible && historyVisible"
      class="fixed inset-0 z-[65] flex items-center justify-center"
      style="background: rgba(3, 6, 12, 0.55);"
    >
      <div
        class="flex h-[30rem] w-[44rem] flex-col rounded-xl border"
        style="border-color: rgba(20, 129, 165, 0.28); background: rgba(8, 12, 20, 0.95);"
      >
        <header class="flex items-center justify-between border-b px-4 py-3" style="border-color: rgba(20, 129, 165, 0.2);">
          <h2 class="text-sm font-semibold" style="color: #7dd3fc;">Histórico de Trades</h2>
          <button
            type="button"
            class="panel-btn rounded-md px-3 py-1.5 text-xs font-semibold"
            style="background: rgba(20, 129, 165, 0.2); color: #94a3b8;"
            @click="closeHistory"
          >
            Fechar
          </button>
        </header>
        <div class="custom-scrollbar flex min-h-0 flex-1 flex-col gap-2 overflow-auto p-3">
          <p v-if="historyLoading" class="text-xs" style="color: #94a3b8;">Carregando histórico...</p>
          <p v-else-if="historyList.length === 0" class="text-xs" style="color: #94a3b8;">Nenhuma trade encontrada.</p>
          <article
            v-for="item in historyList"
            :key="item.id"
            class="rounded-md border p-3"
            style="border-color: rgba(20, 129, 165, 0.16); background: rgba(11, 16, 26, 0.88);"
          >
            <div class="mb-2 flex items-center justify-between">
              <p class="text-[11px] font-semibold" style="color: #7dd3fc;">Trade #{{ item.id }} com #{{ item.otherPassport }}</p>
              <p class="text-[11px]" style="color: #94a3b8;">{{ formatHistoryDate(item.createdAt) }}</p>
            </div>
            <div class="grid grid-cols-2 gap-2">
              <div class="rounded-md border p-2" style="border-color: rgba(20, 129, 165, 0.14);">
                <p class="mb-1 text-[11px] font-semibold" style="color: #7dd3fc;">Você cedeu</p>
                <p v-if="item.selfOffer.length === 0" class="text-[11px]" style="color: #94a3b8;">Nenhuma skin</p>
                <p v-for="skin in item.selfOffer" :key="`self-${item.id}-${skin.skinId}`" class="truncate text-[11px]" style="color: #e2e8f0;">{{ skin.name }}</p>
              </div>
              <div class="rounded-md border p-2" style="border-color: rgba(20, 129, 165, 0.14);">
                <p class="mb-1 text-[11px] font-semibold" style="color: #7dd3fc;">Você recebeu</p>
                <p v-if="item.otherOffer.length === 0" class="text-[11px]" style="color: #94a3b8;">Nenhuma skin</p>
                <p v-for="skin in item.otherOffer" :key="`other-${item.id}-${skin.skinId}`" class="truncate text-[11px]" style="color: #e2e8f0;">{{ skin.name }}</p>
              </div>
            </div>
          </article>
        </div>
      </div>
    </div>
  </Transition>
  <Transition name="trade-success">
    <div
      v-if="tradeSuccessVisible"
      class="pointer-events-none fixed left-1/2 top-1/2 z-[70] flex min-w-[16rem] -translate-x-1/2 -translate-y-1/2 flex-col items-center px-6 py-5"
    >
      <div
        class="mb-3 flex h-12 w-12 items-center justify-center rounded-full border"
        style="border-color: rgba(34, 197, 94, 0.55); background: rgba(34, 197, 94, 0.14);"
      >
        <svg viewBox="0 0 24 24" fill="none" class="h-6 w-6" stroke="#86efac" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
          <path d="M20 6 9 17l-5-5" />
        </svg>
      </div>
      <p class="text-sm font-semibold" style="color: #7dd3fc;">Troca concluída com sucesso</p>
    </div>
  </Transition>
  <Transition name="preview-hint">
    <div
      v-if="previewHintVisible"
      class="pointer-events-none fixed bottom-6 left-1/2 z-50 -translate-x-1/2 rounded-md border px-4 py-2 text-xs font-semibold"
      style="border-color: rgba(20, 129, 165, 0.3); background: rgba(8, 12, 20, 0.88); color: #94a3b8;"
    >
      Visualização aberta. Segure clique do mouse para rotacionar e ESC para sair.
    </div>
  </Transition>
</template>

<style scoped>
.slide-panel-enter-active,
.slide-panel-leave-active {
  transition: transform 0.3s cubic-bezier(0.4, 0, 0.2, 1), opacity 0.25s ease;
}
.slide-panel-enter-from {
  transform: translateX(-100%);
  opacity: 0;
}
.slide-panel-enter-to {
  transform: translateX(0);
  opacity: 1;
}
.slide-panel-leave-from {
  transform: translateX(0);
  opacity: 1;
}
.slide-panel-leave-to {
  transform: translateX(-100%);
  opacity: 0;
}
.history-modal-enter-active,
.history-modal-leave-active {
  transition: opacity 0.2s ease;
}
.history-modal-enter-from,
.history-modal-leave-to {
  opacity: 0;
}
.trade-success-enter-active,
.trade-success-leave-active {
  transition: opacity 0.2s ease, transform 0.2s ease;
}
.trade-success-enter-from,
.trade-success-leave-to {
  opacity: 0;
  transform: translate(-50%, -46%);
}
.preview-hint-enter-active,
.preview-hint-leave-active {
  transition: opacity 0.2s ease, transform 0.2s ease;
}
.preview-hint-enter-from,
.preview-hint-leave-to {
  opacity: 0;
  transform: translate(-50%, 6px);
}
</style>

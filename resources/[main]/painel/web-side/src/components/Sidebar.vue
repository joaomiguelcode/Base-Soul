<script setup lang="ts">
import { computed } from 'vue'
import { SIDEBAR_ITEMS } from '../data/mock'
import type { ViewId } from '../types'

const props = withDefaults(
  defineProps<{
    view: ViewId
    playerName: string
    playerId: number | string
    playerMugshot?: string
    restrictedPanel?: boolean
    showCupulaCategory?: boolean
  }>(),
  { restrictedPanel: false, showCupulaCategory: false }
)

const sidebarItems = computed(() => {
  const base = props.restrictedPanel
    ? SIDEBAR_ITEMS.filter((item) => item.id === 'home' || item.id === 'uniformes')
    : [...SIDEBAR_ITEMS]

  if (props.showCupulaCategory && !props.restrictedPanel) {
    base.push({ id: 'cupula', label: 'Cúpula' })
  }

  return base
})

const emit = defineEmits<{
  selectView: [id: ViewId]
  close: []
}>()
</script>

<template>
  <aside
    class="flex w-[152px] shrink-0 flex-col border-r"
    style="border-color: rgba(20, 129, 165, 0.2); background: rgba(10, 12, 18, 0.5);"
  >
    <div class="flex shrink-0 items-center gap-2 px-2 py-2" style="border-bottom: 1px solid rgba(20, 129, 165, 0.18);">
      <div
        class="h-9 w-9 shrink-0 overflow-hidden rounded-md border"
        style="border-color: rgba(20, 129, 165, 0.3); background: rgba(20, 129, 165, 0.1);"
      >
        <img
          v-if="playerMugshot"
          :src="playerMugshot"
          alt=""
          class="h-full w-full object-cover"
        />
        <div
          v-else
          class="flex h-full w-full items-center justify-center text-[10px] font-semibold"
          style="color: rgba(20, 129, 165, 0.8);"
        >
          {{ playerName ? playerName.charAt(0).toUpperCase() : '?' }}
        </div>
      </div>
      <div class="min-w-0 flex-1 overflow-hidden">
        <p class="truncate text-[10px] font-medium" style="color: #64748b;">Bem-vindo(a)</p>
        <p class="truncate text-[11px] font-semibold leading-tight" style="color: #7dd3fc;" :title="(playerName || '—') + ' #' + (playerId ?? '—')">{{ playerName || '—' }} <span style="color: #94a3b8;">#{{ playerId ?? '—' }}</span></p>
      </div>
    </div>
    <nav class="flex flex-1 flex-col gap-0.5 p-2">
      <button
        v-for="item in sidebarItems"
        :key="item.id"
        type="button"
        class="flex items-center gap-2.5 rounded-lg px-2.5 py-2 text-left text-xs font-medium transition"
        :style="view === item.id ? { background: 'rgba(20, 129, 165, 0.15)', color: '#7dd3fc', boxShadow: 'inset 3px 0 0 0 #1481a5' } : { color: 'rgba(255,255,255,0.55)' }"
        @click="emit('selectView', item.id)"
      >
        <svg v-if="item.id === 'home'" class="h-4 w-4 shrink-0" fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" d="M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6" />
        </svg>
        <svg v-else-if="item.id === 'members'" class="h-4 w-4 shrink-0" fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" d="M12 4.354a4 4 0 110 5.292M15 21H3v-1a6 6 0 0112 0v1zm0 0h6v-1a6 6 0 00-9-5.197M13 7a4 4 0 11-8 0 4 4 0 018 0z" />
        </svg>
        <svg v-else-if="item.id === 'vault'" class="h-4 w-4 shrink-0" fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" d="M3 10h18M7 15h1m4 0h1m-7 4h12a3 3 0 003-3V8a3 3 0 00-3-3H6a3 3 0 00-3 3v8a3 3 0 003 3z" />
        </svg>
        <svg v-else-if="item.id === 'uniformes'" class="h-4 w-4 shrink-0" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" viewBox="0 0 16 14">
          <path d="M10.0202 0.00563188L10.094 0.000187435L10.1812 0.00329852L10.269 0.0165208L10.3569 0.0398543L15.0236 1.59542C15.1639 1.64219 15.2879 1.72797 15.3812 1.84272C15.4745 1.95747 15.5331 2.09643 15.5502 2.24331L15.5556 2.33353V6.22243C15.5556 6.41294 15.4856 6.59681 15.3591 6.73917C15.2325 6.88153 15.058 6.97248 14.8688 6.99477L14.7778 7.00021H13.2223V12.4447C13.2224 12.8371 13.0742 13.2151 12.8073 13.5029C12.5405 13.7907 12.1747 13.9669 11.7834 13.9964L11.6667 14.0002H3.8889C3.49645 14.0004 3.11846 13.8521 2.8307 13.5853C2.54293 13.3184 2.36667 12.9527 2.33723 12.5613L2.33334 12.4447V7.00021H0.777781C0.587276 7.00019 0.403406 6.93025 0.261045 6.80366C0.118684 6.67707 0.0277335 6.50263 0.00544449 6.31343L4.43894e-08 6.22243V2.33353C-4.99131e-05 2.18563 0.0420691 2.04079 0.121418 1.91598C0.200767 1.79117 0.314057 1.69157 0.448002 1.62886L0.532002 1.59542L5.19869 0.0398543C5.31561 0.000910219 5.44012 -0.00969129 5.56195 0.00892376C5.68377 0.0275388 5.79943 0.0748374 5.89939 0.146922C5.99935 0.219006 6.08075 0.313812 6.13689 0.423528C6.19302 0.533243 6.22228 0.654727 6.22225 0.777968C6.22044 1.18162 6.37561 1.57017 6.65499 1.86154C6.93436 2.1529 7.31605 2.32425 7.71943 2.3394C8.1228 2.35454 8.51627 2.21229 8.8167 1.9427C9.11714 1.67311 9.30101 1.29729 9.32948 0.894635L9.33648 0.707968L9.3497 0.620079L9.37848 0.515856L9.4127 0.435745L9.45159 0.364189L9.50448 0.291855L9.55815 0.229633C9.60118 0.188151 9.64656 0.151855 9.69426 0.120743L9.76893 0.0795211L9.84904 0.0452988L9.93304 0.0204098L10.0202 0.00563188Z" />
        </svg>
        <svg v-else-if="item.id === 'permissoes'" class="h-4 w-4 shrink-0" fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z" />
        </svg>
        <svg v-else-if="item.id === 'cupula'" class="h-4 w-4 shrink-0" fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" d="M5 16l2-8 5 4 5-4 2 8M8 8a4 4 0 118 0" />
        </svg>
        <svg v-else class="h-4 w-4 shrink-0" fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24">
          <path stroke-linecap="round" stroke-linejoin="round" d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2m-3 7h3m-3 4h3m-6-4h.01M9 16h.01" />
        </svg>
        <span class="truncate">{{ item.label }}</span>
      </button>
    </nav>
    <div class="shrink-0 border-t p-2" style="border-color: rgba(20, 129, 165, 0.18);">
      <button
        type="button"
        class="flex w-full items-center justify-center rounded-lg py-1.5 text-xs transition panel-btn-primary"
        style="background: rgba(20, 129, 165, 0.2); color: #94a3b8;"
        @click="emit('close')"
      >
        Fechar
      </button>
    </div>
  </aside>
</template>

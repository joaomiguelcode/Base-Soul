<script setup lang="ts">
import { ref } from 'vue'
import IconUser from '../assets/User.svg'
import IconMembro from '../assets/Membro.svg'
import IconBanco from '../assets/Banco.svg'
import type { AvisoItem } from '../../types'

defineProps<{
  totalOnline: number
  totalMembers: number
  max: number
  orgBalance: number
  avisos: AvisoItem[]
  restrictedPanel?: boolean
}>()

const emit = defineEmits<{
  openCreateAviso: []
}>()

const expandedAvisoIndex = ref<number | null>(null)

function toggleAviso(index: number) {
  expandedAvisoIndex.value = expandedAvisoIndex.value === index ? null : index
}
</script>

<template>
  <div class="space-y-4 px-3 py-2">
    <div
      v-if="!restrictedPanel"
      class="flex flex-1 items-stretch rounded-xl border p-1.5"
      style="border-color: rgba(20, 129, 165, 0.35); background: linear-gradient(135deg, rgba(20, 129, 165, 0.1) 0%, rgba(20, 129, 165, 0.04) 100%);"
    >
      <div
        class="flex min-h-0 min-w-0 flex-1 flex-wrap items-stretch rounded-lg border"
        style="border-color: rgba(20, 129, 165, 0.2); background: rgba(8, 12, 20, 0.6);"
      >
        <div
          class="flex flex-1 flex-col justify-center border-r px-4 py-3"
          style="border-color: rgba(20, 129, 165, 0.2); min-width: 0;"
        >
          <p class="mb-2 w-full text-center text-[10px] font-medium uppercase tracking-wider" style="color: #64748b;">Membros online</p>
          <div class="flex w-full items-center gap-3">
            <div class="-mt-6 flex h-10 w-10 flex-shrink-0 items-center justify-center">
              <img :src="IconUser" alt="" class="h-10 w-10 [filter:invert(48%)_sepia(79%)_saturate(500%)_hue-rotate(160deg)_brightness(0.95)]" />
            </div>
            <p class="min-w-0 flex-1 pl-11 text-xl font-semibold tracking-tight" style="color: #7dd3fc;">{{ totalOnline }}</p>
          </div>
        </div>
        <div
          class="flex flex-1 flex-col justify-center border-r px-4 py-3"
          style="border-color: rgba(20, 129, 165, 0.2); min-width: 0;"
        >
          <p class="mb-2 w-full text-center text-[10px] font-medium uppercase tracking-wider" style="color: #64748b;">Total de membros</p>
          <div class="flex w-full items-center gap-3">
            <div class="-mt-6 flex h-10 w-10 flex-shrink-0 items-center justify-center">
              <img :src="IconMembro" alt="" class="h-10 w-10 [filter:invert(48%)_sepia(79%)_saturate(500%)_hue-rotate(160deg)_brightness(0.95)]" />
            </div>
            <p class="min-w-0 flex-1 pl-8 text-xl font-semibold tracking-tight" style="color: #7dd3fc;">{{ totalMembers }}/{{ max }}</p>
          </div>
        </div>
        <!-- Bloco 3: Saldo bancário -->
        <div
          class="flex flex-1 flex-col justify-center px-4 py-3"
          style="min-width: 0;"
        >
          <p class="mb-2 w-full text-center text-[10px] font-medium uppercase tracking-wider" style="color: #64748b;">Saldo bancário</p>
          <div class="flex w-full items-center gap-3">
            <div class="-mt-6 flex h-10 w-10 flex-shrink-0 items-center justify-center">
              <img :src="IconBanco" alt="" class="h-10 w-10 [filter:invert(48%)_sepia(79%)_saturate(500%)_hue-rotate(160deg)_brightness(0.95)]" />
            </div>
            <p class="min-w-0 flex-1 pl-2 text-lg font-semibold tracking-tight" style="color: #a5f3fc;">R$ {{ orgBalance.toLocaleString('pt-BR') }}</p>
          </div>
        </div>
      </div>
    </div>
    <div
      class="rounded-xl border p-1.5"
      style="border-color: rgba(20, 129, 165, 0.35); background: rgba(20, 129, 165, 0.06);"
    >
      <div
        class="rounded-lg border p-3"
        style="border-color: rgba(20, 129, 165, 0.2); background: rgba(8, 12, 20, 0.5);"
      >
        <div class="mb-2 flex items-center justify-between gap-2">
          <h3 class="flex items-center gap-2 text-xs font-semibold" style="color: #7dd3fc;">
            <svg class="h-4 w-4 shrink-0" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 18" fill="none">
              <path d="M9.98627 15.3C10.755 15.3 11.1611 16.2216 10.6483 16.8012C10.315 17.1783 9.90676 17.4801 9.45042 17.6866C8.99409 17.8932 8.49986 18 8.00002 18C7.50017 18 7.00594 17.8932 6.54961 17.6866C6.09327 17.4801 5.68508 17.1783 5.35168 16.8012C4.86112 16.2468 5.21127 15.3801 5.91512 15.3063L6.01288 15.3009L9.98627 15.3ZM8.00002 0C9.20687 0 10.2271 0.8127 10.555 1.9269L10.5959 2.0808L10.603 2.1195C11.5829 2.67904 12.4178 3.46578 13.0394 4.41522C13.661 5.36466 14.0516 6.44977 14.1792 7.5816L14.2041 7.8399L14.2209 8.1V10.7379L14.2396 10.8603C14.3613 11.5234 14.7236 12.1164 15.2554 12.5226L15.4038 12.6279L15.5478 12.717C16.3121 13.1553 16.0454 14.3064 15.2127 14.3946L15.1096 14.4H0.890392C-0.0231948 14.4 -0.342239 13.1724 0.452261 12.717C0.790883 12.5229 1.08346 12.2562 1.30945 11.9354C1.53544 11.6147 1.68937 11.2477 1.76043 10.8603L1.77909 10.7316L1.77998 8.0586C1.83417 6.88309 2.17204 5.73895 2.76403 4.72632C3.35602 3.71369 4.18407 2.86345 5.17572 2.25L5.39612 2.1186L5.405 2.0799C5.53036 1.54155 5.81597 1.05517 6.22319 0.686561C6.6304 0.31795 7.13958 0.0848888 7.68186 0.0188999L7.8436 0.00359995L8.00002 0Z" fill="#7dd3fc"/>
            </svg>
            Avisos importantes
          </h3>
          <button
            type="button"
            class="flex h-6 w-6 shrink-0 items-center justify-center rounded-md text-sm font-medium"
            style="background: rgba(20, 129, 165, 0.3); color: #7dd3fc;"
            @click="emit('openCreateAviso')"
          >
            +
          </button>
        </div>
        <p class="mb-1 text-[10px]" style="color: #64748b;">Avisos válidos por 24h.</p>
        <ul class="custom-scrollbar max-h-[180px] space-y-1.5 overflow-y-auto pr-0.5 text-xs" style="color: #cbd5e1;">
          <li v-for="(aviso, i) in avisos" :key="i" class="flex flex-col gap-0.5 rounded-md px-2 py-1.5" style="background: rgba(20, 129, 165, 0.08);">
            <div class="flex min-w-0 items-center gap-2">
              <span class="mt-0.5 h-1.5 w-1.5 shrink-0 rounded-full" style="background: #1481a5;"></span>
              <span class="min-w-0 flex-1 font-semibold truncate" style="color: #e2e8f0;">{{ aviso.title || 'Aviso' }}</span>
              <button
                type="button"
                class="flex h-6 w-6 shrink-0 items-center justify-center rounded-md hover:opacity-80"
                style="color: #7dd3fc;"
                :aria-label="expandedAvisoIndex === i ? 'Ocultar mensagem' : 'Ver mensagem'"
                @click="toggleAviso(i)"
              >
                <svg class="h-4 w-4" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                  <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z" />
                  <circle cx="12" cy="12" r="3" />
                </svg>
              </button>
            </div>
            <div class="ml-4 flex flex-wrap items-baseline gap-x-1.5 text-[10px]" style="color: #64748b;">
              <span v-if="aviso.createdAt">{{ aviso.createdAt }}</span>
              <span v-if="aviso.createdAt && aviso.author">·</span>
              <span v-if="aviso.author">{{ aviso.author }}</span>
            </div>
            <Transition name="aviso-expand">
              <div v-show="expandedAvisoIndex === i" class="aviso-detail ml-4 mt-1 border-l-2 pl-2" style="border-color: rgba(20, 129, 165, 0.35); color: #cbd5e1;">
                <p class="text-xs">{{ aviso.text }}</p>
              </div>
            </Transition>
          </li>
        </ul>
      </div>
    </div>
  </div>
</template>

<style scoped>
.aviso-expand-enter-active,
.aviso-expand-leave-active {
  transition: opacity 0.18s ease, transform 0.18s ease;
}
.aviso-expand-enter-from,
.aviso-expand-leave-to {
  opacity: 0;
  transform: translateY(-4px);
}
.aviso-expand-enter-to,
.aviso-expand-leave-from {
  opacity: 1;
  transform: translateY(0);
}
</style>

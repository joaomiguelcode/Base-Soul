<script setup lang="ts">
import type { SkinItem } from '@/types'

defineProps<{
  title: string
  subtitle?: string
  skins: SkinItem[]
  emptyText: string
  actionLabel: string
  actionMode: 'add' | 'remove' | 'none'
  disabled: boolean
}>()

const emit = defineEmits<{
  action: [skinId: string]
  preview: [skinId: string]
}>()
</script>

<template>
  <section class="flex min-h-0 flex-1 flex-col rounded-lg border p-3" style="border-color: rgba(20, 129, 165, 0.2); background: rgba(8, 12, 20, 0.7);">
    <header class="mb-2 border-b pb-2" style="border-color: rgba(20, 129, 165, 0.12);">
      <div class="flex items-center justify-between">
        <h3 class="text-sm font-semibold" style="color: #7dd3fc;">{{ title }}</h3>
        <span class="rounded-md px-2 py-0.5 text-[10px] font-semibold" style="background: rgba(20, 129, 165, 0.14); color: #94a3b8;">{{ skins.length }}</span>
      </div>
      <p v-if="subtitle" class="mt-1 text-[11px]" style="color: #94a3b8;">{{ subtitle }}</p>
    </header>
    <div class="custom-scrollbar flex min-h-0 flex-1 flex-col gap-2 overflow-auto pr-1">
      <div
        v-for="skin in skins"
        :key="skin.skinId"
        class="flex items-center justify-between gap-2 rounded-md border px-2 py-2"
        style="border-color: rgba(20, 129, 165, 0.16); background: rgba(11, 16, 26, 0.82);"
      >
        <div class="min-w-0">
          <p class="truncate text-xs font-semibold" style="color: #e2e8f0;">{{ skin.name }}</p>
          <p class="truncate text-[11px]" style="color: #94a3b8;">{{ skin.weaponModel }}</p>
        </div>
        <div class="flex shrink-0 items-center gap-1">
          <button
            type="button"
            class="panel-btn flex h-6 w-6 items-center justify-center rounded-md"
            style="background: rgba(20,129,165,0.16); color: #7dd3fc;"
            @click="emit('preview', skin.skinId)"
          >
            <svg viewBox="0 0 24 24" fill="none" class="h-3.5 w-3.5" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
              <path d="M2 12s3.5-6 10-6 10 6 10 6-3.5 6-10 6-10-6-10-6z" />
              <circle cx="12" cy="12" r="2.5" />
            </svg>
          </button>
          <button
            v-if="actionMode !== 'none'"
            type="button"
            class="panel-btn rounded-md px-2 py-1 text-[11px] font-semibold"
            :style="actionMode === 'add' ? { background: 'rgba(20,129,165,0.2)', color: '#7dd3fc' } : { background: 'rgba(239,68,68,0.15)', color: '#fca5a5' }"
            :disabled="disabled"
            @click="emit('action', skin.skinId)"
          >
            {{ actionLabel }}
          </button>
        </div>
      </div>
      <p v-if="skins.length === 0" class="text-xs" style="color: #94a3b8;">{{ emptyText }}</p>
    </div>
  </section>
</template>

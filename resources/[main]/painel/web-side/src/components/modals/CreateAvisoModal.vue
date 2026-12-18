<script setup lang="ts">
import { AVISO_TITLE_MAX, AVISO_TEXT_MAX } from '../../types'

defineProps<{
  show: boolean
  titleValue: string
  textValue: string
}>()

const emit = defineEmits<{
  'update:titleValue': [value: string]
  'update:textValue': [value: string]
  confirm: []
  close: []
}>()

function onTitleInput(e: Event) {
  const v = (e.target as HTMLInputElement).value
  emit('update:titleValue', v.slice(0, AVISO_TITLE_MAX))
}

function onTextInput(e: Event) {
  const v = (e.target as HTMLTextAreaElement).value
  emit('update:textValue', v.slice(0, AVISO_TEXT_MAX))
}
</script>

<template>
  <div
    v-show="show"
    class="fixed inset-0 z-10 flex items-center justify-center rounded-2xl"
    style="background: transparent;"
    @click.self="emit('close')"
  >
    <div
      class="w-full max-w-[320px] rounded-xl border p-4 panel-glass"
      style="border-color: rgba(20, 129, 165, 0.4);"
    >
      <h3 class="mb-3 text-sm font-semibold" style="color: #7dd3fc;">Novo aviso</h3>
      <div class="mb-2">
        <input
          :value="titleValue"
          type="text"
          :maxlength="AVISO_TITLE_MAX"
          placeholder="Título"
          class="panel-input h-8 w-full rounded-md border px-2.5 text-xs"
          style="border-color: rgba(20, 129, 165, 0.35); background: rgba(10, 12, 18, 0.6); color: #e2e8f0;"
          @input="onTitleInput"
        />
        <p class="mt-0.5 text-right text-[10px]" style="color: #64748b;">{{ titleValue.length }}/{{ AVISO_TITLE_MAX }}</p>
      </div>
      <div class="mb-3">
        <textarea
          :value="textValue"
          :maxlength="AVISO_TEXT_MAX"
          placeholder="Texto do aviso"
          rows="3"
          class="panel-input w-full resize-none rounded-md border px-2.5 py-2 text-xs"
          style="border-color: rgba(20, 129, 165, 0.35); background: rgba(10, 12, 18, 0.6); color: #e2e8f0;"
          @input="onTextInput"
        />
        <p class="mt-0.5 text-right text-[10px]" style="color: #64748b;">{{ textValue.length }}/{{ AVISO_TEXT_MAX }}</p>
      </div>
      <div class="flex justify-end gap-1.5">
        <button type="button" class="h-7 rounded-md px-3 text-xs transition hover:opacity-80" style="color: #94a3b8;" @click="emit('close')">Cancelar</button>
        <button type="button" class="panel-btn-primary h-7 rounded-md px-3 text-xs font-medium" style="background: #1481a5; color: #fff;" @click="emit('confirm')">Publicar</button>
      </div>
    </div>
  </div>
</template>

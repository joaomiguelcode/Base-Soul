<script setup lang="ts">
defineProps<{
  show: boolean
  modelValue: string
}>()

const emit = defineEmits<{
  'update:modelValue': [value: string]
  confirm: []
  close: []
}>()
</script>

<template>
  <div
    v-show="show"
    class="fixed inset-0 z-10 flex items-center justify-center rounded-2xl"
    style="background: transparent;"
    @click.self="emit('close')"
  >
    <div
      class="w-full max-w-[280px] rounded-xl border p-4 panel-glass"
      style="border-color: rgba(20, 129, 165, 0.4);"
    >
      <h3 class="mb-3 text-sm font-semibold" style="color: #7dd3fc;">Depositar no cofre</h3>
      <input
        :value="modelValue"
        type="number"
        placeholder="Valor (R$)"
        min="1"
        class="panel-input mb-3 h-8 w-full rounded-md border px-2.5 text-xs"
        style="border-color: rgba(20, 129, 165, 0.35); background: rgba(10, 12, 18, 0.6); color: #e2e8f0;"
        @input="emit('update:modelValue', ($event.target as HTMLInputElement).value)"
        @keydown.enter="emit('confirm')"
      />
      <div class="flex justify-end gap-1.5">
        <button type="button" class="h-7 rounded-md px-3 text-xs transition hover:opacity-80" style="color: #94a3b8;" @click="emit('close')">Cancelar</button>
        <button type="button" class="panel-btn-primary h-7 rounded-md px-3 text-xs font-medium" style="background: #1481a5; color: #fff;" @click="emit('confirm')">Depositar</button>
      </div>
    </div>
  </div>
</template>

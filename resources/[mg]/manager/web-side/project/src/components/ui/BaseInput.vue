<script setup lang="ts">
defineProps<{
  label?: string
  modelValue?: string | number
  type?: string
  placeholder?: string
  min?: number | string
  max?: number | string
  step?: number | string
  disabled?: boolean
}>()
defineEmits<{
  'update:modelValue': [value: string | number]
}>()
</script>

<template>
  <div class="flex flex-col gap-0.5">
    <label v-if="label" class="text-[10px] font-medium tracking-wide uppercase text-gray-400">
      {{ label }}
    </label>
    <input
      :value="modelValue"
      :type="type ?? 'text'"
      :placeholder="placeholder"
      :min="min"
      :max="max"
      :step="step"
      :disabled="disabled"
      class="w-full rounded-lg border-2 px-3 py-2 text-xs text-white transition-all duration-200 placeholder:text-gray-500 focus:border-[rgba(86,196,242,0.7)] focus:shadow-lg focus:shadow-cyan-500/10 disabled:pointer-events-none disabled:opacity-50"
      :style="{
        background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.6) 0%, rgba(15, 25, 40, 0.7) 100%)',
        borderColor: 'rgba(86, 196, 242, 0.3)',
      }"
      @input="$emit('update:modelValue', ($event.target as HTMLInputElement).value)"
    />
  </div>
</template>

<script setup lang="ts">
export interface SelectOption {
  value: string | number
  label: string
}

defineProps<{
  label?: string
  modelValue?: string | number
  options: SelectOption[]
  placeholder?: string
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
    <select
      :value="modelValue"
      :disabled="disabled"
      class="w-full rounded-lg border-2 px-3 py-2 text-xs text-white transition-all duration-200 focus:border-[rgba(86,196,242,0.7)] focus:shadow-lg focus:shadow-cyan-500/10 disabled:pointer-events-none disabled:opacity-50"
      :style="{
        background: 'linear-gradient(135deg, rgba(20, 35, 55, 0.6) 0%, rgba(15, 25, 40, 0.7) 100%)',
        borderColor: 'rgba(86, 196, 242, 0.3)',
      }"
      @change="$emit('update:modelValue', ($event.target as HTMLSelectElement).value)"
    >
      <option v-if="placeholder" value="" disabled>{{ placeholder }}</option>
      <option
        v-for="opt in options"
        :key="String(opt.value)"
        :value="opt.value"
        class="bg-[rgba(15,25,40,0.98)] text-white"
      >
        {{ opt.label }}
      </option>
    </select>
  </div>
</template>

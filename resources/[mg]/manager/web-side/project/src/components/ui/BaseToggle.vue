<script setup lang="ts">
defineProps<{
  label?: string
  modelValue?: boolean
  disabled?: boolean
}>()
defineEmits<{
  'update:modelValue': [value: boolean]
}>()
</script>

<template>
  <div class="flex flex-col gap-0.5">
    <label v-if="label" class="text-[10px] font-medium tracking-wide uppercase text-gray-400">
      {{ label }}
    </label>
    <button
      type="button"
      role="switch"
      :aria-checked="modelValue"
      :disabled="disabled"
      class="relative inline-flex h-5 w-9 flex-shrink-0 cursor-pointer rounded-full border-2 transition-colors focus:outline-none disabled:cursor-not-allowed disabled:opacity-50"
      :style="
        modelValue
          ? {
              borderColor: 'rgba(86, 196, 242, 0.5)',
              background: 'rgba(86, 196, 242, 0.25)',
            }
          : {
              borderColor: 'rgba(86, 196, 242, 0.2)',
              background: 'rgba(20, 25, 35, 0.5)',
            }
      "
      @click="$emit('update:modelValue', !modelValue)"
    >
      <span
        class="pointer-events-none inline-block h-4 w-4 transform rounded-full transition-transform"
        :style="{
          transform: modelValue ? 'translateX(1rem)' : 'translateX(0.125rem)',
          background: modelValue ? 'rgba(86, 196, 242, 0.9)' : 'rgba(255,255,255,0.5)',
        }"
      />
    </button>
  </div>
</template>

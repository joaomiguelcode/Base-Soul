<script setup lang="ts">
withDefaults(
  defineProps<{
    variant?: 'default' | 'outline' | 'ghost' | 'danger'
    size?: 'sm' | 'md' | 'lg'
    disabled?: boolean
    type?: 'button' | 'submit'
  }>(),
  { variant: 'default', size: 'md', type: 'button' }
)
</script>

<template>
  <button
    :type="type"
    :disabled="disabled"
    class="relative inline-flex items-center justify-center overflow-hidden rounded-xl font-medium transition-all duration-200 disabled:pointer-events-none disabled:opacity-50 group"
    :class="[
      size === 'sm' && 'px-3 py-1.5 text-[10px]',
      size === 'md' && 'px-4 py-2 text-xs',
      size === 'lg' && 'px-5 py-2.5 text-sm',
      variant === 'default' && 'text-white shadow-lg shadow-cyan-500/20 hover:scale-[1.02] hover:shadow-cyan-500/40',
      variant === 'outline' && 'border-2 border-[rgba(86,196,242,0.5)] text-white hover:border-[rgba(86,196,242,0.7)] hover:bg-[rgba(86,196,242,0.15)]',
      variant === 'ghost' && 'text-white hover:bg-white/10',
      variant === 'danger' && 'text-white shadow-lg shadow-red-500/20 hover:scale-[1.02] hover:shadow-red-500/40',
    ]"
    :style="
      variant === 'default'
        ? { background: 'linear-gradient(135deg, rgba(86, 196, 242, 0.9) 0%, rgba(70, 160, 200, 0.9) 100%)' }
        : variant === 'danger'
          ? { background: 'linear-gradient(135deg, rgba(239, 68, 68, 0.9) 0%, rgba(220, 38, 38, 0.9) 100%)' }
          : {}
    "
  >
    <slot />
  </button>
</template>

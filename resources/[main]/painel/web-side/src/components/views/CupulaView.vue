<script setup lang="ts">
import { ref, onMounted, onUnmounted } from 'vue'
import type { CupulaMember } from '../../types'

defineProps<{
  members: CupulaMember[]
  adminHierarchy: string[]
}>()

const emit = defineEmits<{
  setAdminLevel: [payload: { targetPassport: number; newLevel: number }]
}>()

const openDropdownId = ref<number | null>(null)

function toggleDropdown(memberId: number) {
  openDropdownId.value = openDropdownId.value === memberId ? null : memberId
}

function selectLevel(memberId: number, newLevel: number) {
  if (!newLevel || newLevel < 1) return
  emit('setAdminLevel', { targetPassport: memberId, newLevel })
  openDropdownId.value = null
}

function getLevelLabel(level: number, adminHierarchy: string[]) {
  const index = level - 1
  const label = adminHierarchy[index]
  return label ? `${level} - ${label}` : String(level)
}

function closeDropdown() {
  openDropdownId.value = null
}

onMounted(() => {
  document.addEventListener('click', closeDropdown)
})
onUnmounted(() => {
  document.removeEventListener('click', closeDropdown)
})
</script>

<template>
  <div class="flex min-h-0 min-w-0 flex-1 flex-col gap-2 px-3 py-2">
    <div
      class="flex items-center justify-between rounded-lg border p-2"
      style="border-color: rgba(20, 129, 165, 0.35); background: linear-gradient(135deg, rgba(20, 129, 165, 0.1) 0%, rgba(20, 129, 165, 0.04) 100%);"
    >
      <div>
        <p class="text-sm font-semibold" style="color: #7dd3fc;">Categoria Cúpula</p>
        <p class="text-[11px]" style="color: #94a3b8;">Gerencie níveis do grupo Admin para membros Cupula + Admin.</p>
      </div>
      <span class="text-xs font-medium" style="color: #4ade80;">{{ members.length }} membro(s)</span>
    </div>

    <div class="custom-scrollbar min-h-0 min-w-0 flex-1 overflow-auto rounded-xl border" style="border-color: rgba(20, 129, 165, 0.25);">
      <table class="w-full min-w-[520px] text-left text-xs">
        <thead>
          <tr style="background: linear-gradient(180deg, rgba(20, 129, 165, 0.12) 0%, rgba(20, 129, 165, 0.06) 100%); color: #7dd3fc;">
            <th class="px-2 py-2 font-medium">ID</th>
            <th class="px-2 py-2 font-medium">Nome</th>
            <th class="px-2 py-2 font-medium">Telefone</th>
            <th class="px-2 py-2 font-medium">Cargo atual</th>
            <th class="px-2 py-2 font-medium">Nível Admin</th>
          </tr>
        </thead>
        <tbody style="color: #cbd5e1;">
          <tr v-for="member in members" :key="member.id" class="border-t border-white/5">
            <td class="px-2 py-2 text-slate-400">{{ member.id }}</td>
            <td class="px-2 py-2 font-medium">{{ member.name }}</td>
            <td class="px-2 py-2 text-slate-400">{{ member.phone || '-' }}</td>
            <td class="px-2 py-2">
              <span class="rounded-md px-1.5 py-0.5 text-[10px]" style="background: rgba(20, 129, 165, 0.15); color: #7dd3fc;">
                {{ member.adminRole || '-' }}
              </span>
            </td>
            <td class="px-2 py-2" @click.stop>
              <div class="relative w-[11rem] shrink-0">
                <div
                  class="flex cursor-pointer items-center gap-1.5 rounded-md border px-2.5 py-1.5"
                  style="border-color: rgba(20, 129, 165, 0.3); background: rgba(10, 12, 18, 0.5);"
                  @click="toggleDropdown(member.id)"
                >
                  <span class="min-w-0 flex-1 truncate text-[10px]" style="color: #e2e8f0;">
                    {{ getLevelLabel(member.adminLevel, adminHierarchy) }}
                  </span>
                  <svg
                    class="h-3 w-3 shrink-0 transition-transform"
                    style="color: #94a3b8;"
                    :class="{ 'rotate-180': openDropdownId === member.id }"
                    xmlns="http://www.w3.org/2000/svg"
                    viewBox="0 0 24 24"
                    fill="none"
                    stroke="currentColor"
                    stroke-width="2"
                  >
                    <path d="m6 9 6 6 6-6" />
                  </svg>
                </div>
                <Transition name="dropdown">
                  <div
                    v-show="openDropdownId === member.id"
                    class="absolute left-0 top-full z-50 mt-1 w-full min-w-0 rounded-md border py-1"
                    style="border-color: rgba(20, 129, 165, 0.35); background: rgba(8, 12, 20, 0.98);"
                  >
                    <button
                      v-for="(label, index) in adminHierarchy"
                      :key="index"
                      type="button"
                      class="flex w-full items-center px-3 py-1.5 text-left text-[10px] transition hover:bg-[rgba(20,129,165,0.15)]"
                      :class="member.adminLevel === index + 1 ? 'font-medium' : ''"
                      :style="member.adminLevel === index + 1 ? { background: 'rgba(20, 129, 165, 0.2)', color: '#7dd3fc' } : { color: '#e2e8f0' }"
                      @click="selectLevel(member.id, index + 1)"
                    >
                      {{ index + 1 }} - {{ label }}
                    </button>
                  </div>
                </Transition>
              </div>
            </td>
          </tr>
          <tr v-if="members.length === 0">
            <td colspan="5" class="px-2 py-6 text-center text-xs" style="color: #64748b;">
              Nenhum membro com Cupula + Admin encontrado.
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

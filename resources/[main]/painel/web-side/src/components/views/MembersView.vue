<script setup lang="ts">
import { ref, onMounted, onUnmounted } from 'vue'
import type { Member } from '../../types'

defineProps<{
  filteredMembers: Member[]
  memberFilter: string
  memberStatusFilter: 'all' | 'online' | 'offline'
  memberSort: 'none' | 'id_asc' | 'id_desc' | 'role_asc' | 'role_desc'
  totalMembers: number
  totalOnline: number
  max: number
  hasService: boolean
}>()

const emit = defineEmits<{
  'update:memberFilter': [value: string]
  'update:memberStatusFilter': [value: 'all' | 'online' | 'offline']
  'update:memberSort': [value: 'none' | 'id_asc' | 'id_desc' | 'role_asc' | 'role_desc']
  openInvite: []
  promote: [member: Member]
  demote: [member: Member]
  dismiss: [member: Member]
}>()

type SortValue = 'none' | 'id_asc' | 'id_desc' | 'role_asc' | 'role_desc'
const sortOptions: { value: SortValue; label: string }[] = [
  { value: 'none', label: '—' },
  { value: 'id_asc', label: 'ID ↑' },
  { value: 'id_desc', label: 'ID ↓' },
  { value: 'role_asc', label: 'Hierarquia (topo → base)' },
  { value: 'role_desc', label: 'Hierarquia (base → topo)' },
]

const sortDropdownOpen = ref(false)

function getSortLabel(value: SortValue) {
  return sortOptions.find((o) => o.value === value)?.label ?? '—'
}

function closeSortDropdown() {
  sortDropdownOpen.value = false
}

function onSortSelect(value: SortValue) {
  emit('update:memberSort', value)
  sortDropdownOpen.value = false
}

onMounted(() => {
  document.addEventListener('click', closeSortDropdown)
})
onUnmounted(() => {
  document.removeEventListener('click', closeSortDropdown)
})
</script>

<template>
  <div class="flex min-h-0 min-w-0 flex-1 flex-col gap-2 px-3 py-2">
    <!-- Retângulo: totais + botão Convidar -->
    <div
      class="flex flex-wrap items-center justify-between gap-2 rounded-lg border p-1.5"
      style="border-color: rgba(20, 129, 165, 0.35); background: linear-gradient(135deg, rgba(20, 129, 165, 0.1) 0%, rgba(20, 129, 165, 0.04) 100%);"
    >
      <div
        class="flex min-w-0 flex-1 flex-wrap items-center gap-3 rounded-md border px-3 py-1.5"
        style="border-color: rgba(20, 129, 165, 0.2); background: rgba(8, 12, 20, 0.6);"
      >
        <div class="flex items-center gap-1.5">
          <span class="text-[9px] font-medium uppercase tracking-wider" style="color: #64748b;">Membros totais</span>
          <span class="text-sm font-semibold tracking-tight" style="color: #7dd3fc;">{{ totalMembers }}/{{ max }}</span>
        </div>
        <div class="flex items-center gap-1.5">
          <span class="text-[9px] font-medium uppercase tracking-wider" style="color: #64748b;">Membros online</span>
          <span class="text-sm font-semibold tracking-tight" style="color: #4ade80;">{{ totalOnline }}</span>
        </div>
      </div>
      <button
        type="button"
        class="h-7 shrink-0 rounded-md px-3 text-xs font-medium"
        style="background: #1481a5; color: #fff;"
        @click="emit('openInvite')"
      >
        Convidar
      </button>
    </div>
    <div class="flex flex-wrap items-center gap-2">
      <div class="flex rounded-md border" style="border-color: rgba(20, 129, 165, 0.3); background: rgba(10, 12, 18, 0.5);">
        <button
          type="button"
          class="rounded-l-md px-2.5 py-1.5 text-[10px] font-medium first:rounded-l-md last:rounded-r-md"
          :class="memberStatusFilter === 'all' ? 'opacity-100' : 'opacity-70 hover:opacity-90'"
          :style="memberStatusFilter === 'all' ? { background: 'rgba(20, 129, 165, 0.25)', color: '#7dd3fc' } : { color: '#94a3b8' }"
          @click="emit('update:memberStatusFilter', 'all')"
        >
          Todos
        </button>
        <button
          type="button"
          class="px-2.5 py-1.5 text-[10px] font-medium transition first:rounded-l-md last:rounded-r-md"
          :class="memberStatusFilter === 'online' ? 'opacity-100' : 'opacity-70 hover:opacity-90'"
          :style="memberStatusFilter === 'online' ? { background: 'rgba(34, 197, 94, 0.2)', color: '#4ade80' } : { color: '#94a3b8' }"
          @click="emit('update:memberStatusFilter', 'online')"
        >
          Online
        </button>
        <button
          type="button"
          class="rounded-r-md px-2.5 py-1.5 text-[10px] font-medium first:rounded-l-md last:rounded-r-md"
          :class="memberStatusFilter === 'offline' ? 'opacity-100' : 'opacity-70 hover:opacity-90'"
          :style="memberStatusFilter === 'offline' ? { background: 'rgba(100, 116, 139, 0.25)', color: '#94a3b8' } : { color: '#94a3b8' }"
          @click="emit('update:memberStatusFilter', 'offline')"
        >
          Offline
        </button>
      </div>
      <div class="relative w-[8rem] shrink-0" @click.stop>
        <div
          class="flex cursor-pointer items-center gap-1.5 rounded-md border px-2.5 py-1.5"
          style="border-color: rgba(20, 129, 165, 0.3); background: rgba(10, 12, 18, 0.5);"
          @click="sortDropdownOpen = !sortDropdownOpen"
        >
          <span class="text-[10px] font-medium shrink-0" style="color: #64748b;">Ordenar</span>
          <span class="min-w-0 flex-1 truncate text-[10px]" style="color: #e2e8f0;">{{ getSortLabel(memberSort) }}</span>
          <svg class="h-3 w-3 shrink-0" style="color: #94a3b8;" :class="{ 'rotate-180': sortDropdownOpen }" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
            <path d="m6 9 6 6 6-6" />
          </svg>
        </div>
        <div
          v-show="sortDropdownOpen"
          class="absolute left-0 top-full z-50 mt-1 w-full min-w-0 rounded-md border py-1"
          style="border-color: rgba(20, 129, 165, 0.35); background: rgba(8, 12, 20, 0.98);"
        >
          <button
            v-for="opt in sortOptions"
            :key="opt.value"
            type="button"
            class="flex w-full items-center px-3 py-1.5 text-left text-[10px] hover:bg-[rgba(20,129,165,0.15)]"
            :class="memberSort === opt.value ? 'font-medium' : ''"
            :style="memberSort === opt.value ? { background: 'rgba(20, 129, 165, 0.2)', color: '#7dd3fc' } : { color: '#e2e8f0' }"
            @click="onSortSelect(opt.value)"
          >
            {{ opt.label }}
          </button>
        </div>
      </div>
      <input
        :value="memberFilter"
        type="text"
        placeholder="Pesquisar por nome, ID, cargo..."
        class="panel-input shrink-0 rounded-md border px-2.5 py-1.5 text-[10px]"
        style="border-color: rgba(20, 129, 165, 0.3); background: rgba(10, 12, 18, 0.5); color: #e2e8f0; width: 8rem;"
        @input="emit('update:memberFilter', ($event.target as HTMLInputElement).value)"
      />
    </div>
    <div class="custom-scrollbar min-h-0 min-w-0 flex-1 overflow-auto rounded-xl border" style="border-color: rgba(20, 129, 165, 0.25);">
      <table class="w-full min-w-[600px] text-left text-xs">
        <colgroup>
          <col style="width: 3rem;" />
          <col />
          <col />
          <col />
          <col />
          <col />
          <col v-if="hasService" />
          <col style="width: 5rem;" />
        </colgroup>
        <thead>
          <tr style="background: linear-gradient(180deg, rgba(20, 129, 165, 0.12) 0%, rgba(20, 129, 165, 0.06) 100%); color: #7dd3fc;">
            <th class="whitespace-nowrap px-2 py-1.5 font-medium">ID</th>
            <th class="whitespace-nowrap px-2 py-1.5 font-medium">Nome</th>
            <th class="whitespace-nowrap px-2 py-1.5 font-medium">Telefone</th>
            <th class="whitespace-nowrap px-2 py-1.5 font-medium">Status</th>
            <th class="whitespace-nowrap px-2 py-1.5 font-medium">Login</th>
            <th class="whitespace-nowrap px-2 py-1.5 font-medium">Cargo</th>
            <th v-if="hasService" class="whitespace-nowrap px-2 py-1.5 font-medium">Serviço</th>
            <th class="whitespace-nowrap px-2 py-1.5 text-right font-medium">Ações</th>
          </tr>
        </thead>
        <tbody style="color: #cbd5e1;">
          <tr v-for="m in filteredMembers" :key="m.id" class="panel-row-zebra border-t border-white/5">
            <td class="whitespace-nowrap px-2 py-1.5 text-slate-400">{{ m.id }}</td>
            <td class="whitespace-nowrap px-2 py-1.5 font-medium">{{ m.name }}</td>
            <td class="whitespace-nowrap px-2 py-1.5 text-slate-400">{{ m.phone ?? '-' }}</td>
            <td class="whitespace-nowrap px-2 py-1.5">
              <span
                class="inline-flex items-center gap-1 rounded-md px-1.5 py-0.5 text-[10px] font-medium"
                :style="m.status ? { background: 'rgba(34, 197, 94, 0.18)', color: '#4ade80' } : { background: 'rgba(100, 116, 139, 0.2)', color: '#94a3b8' }"
              >
                <span class="h-1 w-1 shrink-0 rounded-full" :style="m.status ? { background: '#4ade80' } : { background: '#64748b' }"></span>
                {{ m.status ? 'Online' : 'Offline' }}
              </span>
            </td>
            <td class="whitespace-nowrap px-2 py-1.5 text-slate-400">{{ m.login ?? '-' }}</td>
            <td class="whitespace-nowrap px-2 py-1.5">
              <span class="rounded-md px-1.5 py-0.5 text-[10px]" style="background: rgba(20, 129, 165, 0.15); color: #7dd3fc;">{{ m.role ?? '-' }}</span>
            </td>
            <td v-if="hasService" class="whitespace-nowrap px-2 py-1.5">
              <span
                class="inline-flex items-center gap-1 rounded-md px-1.5 py-0.5 text-[10px] font-medium"
                :style="m.inService ? { background: 'rgba(34, 197, 94, 0.18)', color: '#4ade80' } : { background: 'rgba(100, 116, 139, 0.2)', color: '#94a3b8' }"
              >
                <span class="h-1 w-1 shrink-0 rounded-full" :style="m.inService ? { background: '#4ade80' } : { background: '#64748b' }"></span>
                {{ m.inService ? 'Em serviço' : 'Fora de serviço' }}
              </span>
            </td>
            <td class="whitespace-nowrap px-2 py-1.5 text-right">
              <div class="flex justify-end gap-1">
                <button type="button" class="rounded px-1.5 py-0.5 text-[10px] font-medium hover:opacity-90 shrink-0" style="background: rgba(20, 129, 165, 0.25); color: #7dd3fc;" @click="emit('promote', m)">↑</button>
                <button type="button" class="rounded px-1.5 py-0.5 text-[10px] font-medium hover:opacity-90 shrink-0" style="background: rgba(234, 179, 8, 0.2); color: #facc15;" @click="emit('demote', m)">↓</button>
                <button type="button" class="rounded px-1.5 py-0.5 text-[10px] font-medium hover:opacity-90 shrink-0" style="background: rgba(239, 68, 68, 0.2); color: #f87171;" @click="emit('dismiss', m)">✕</button>
              </div>
            </td>
          </tr>
          <tr v-if="filteredMembers.length === 0">
            <td :colspan="hasService ? 8 : 7" class="px-2 py-6 text-center text-xs" style="color: #64748b;">Nenhum membro encontrado.</td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

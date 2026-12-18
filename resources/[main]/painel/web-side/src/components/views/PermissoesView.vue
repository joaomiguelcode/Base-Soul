<script setup lang="ts">
import { ref } from 'vue'
import AddPermissaoModal from '../modals/AddPermissaoModal.vue'
import type { PermissionType, PermissionGrant, PermissionsState } from '../../types'

const PERMISSION_LABELS: Record<PermissionType, string> = {
  bau: 'Baú',
  craft: 'Craft',
  rota: 'Rota',
}

const props = defineProps<{
  permissoes: PermissionsState
  roles: string[]
}>()

const emit = defineEmits<{
  addPermissao: [permission: PermissionType, grant: PermissionGrant]
  removePermissao: [permission: PermissionType, grant: PermissionGrant]
}>()

const addModalFor = ref<PermissionType | null>(null)

function openAdd(permission: PermissionType) {
  addModalFor.value = permission
}

function onAddConfirm(grant: PermissionGrant) {
  if (addModalFor.value) {
    emit('addPermissao', addModalFor.value, grant)
    addModalFor.value = null
  }
}

function grantLabel(g: PermissionGrant) {
  if (g.type === 'id') return `#${g.value}`
  const level = parseInt(String(g.value), 10)
  const roleList = props.roles ?? []
  if (!isNaN(level) && level >= 1 && roleList[level - 1]) return roleList[level - 1]
  return g.value
}

function grantSubtitle(g: PermissionGrant) {
  return g.type === 'role' ? 'Cargo' : 'ID'
}
</script>

<template>
  <div class="flex min-h-0 min-w-0 flex-1 flex-col gap-3 px-3 py-2">
    <!-- Cabeçalho -->
    <div
      class="flex flex-shrink-0 flex-col gap-0.5 rounded-xl border p-1.5"
      style="border-color: rgba(20, 129, 165, 0.35); background: linear-gradient(135deg, rgba(20, 129, 165, 0.1) 0%, rgba(20, 129, 165, 0.04) 100%);"
    >
      <div
        class="flex min-w-0 flex-1 flex-col rounded-lg border px-4 py-3"
        style="border-color: rgba(20, 129, 165, 0.2); background: rgba(8, 12, 20, 0.6);"
      >
        <h2 class="text-sm font-semibold tracking-tight" style="color: #7dd3fc;">Permissões</h2>
        <p class="mt-0.5 text-[11px]" style="color: #64748b;">
          Atribua permissões de Baú, Craft e Rota por cargo (hierarquia) ou por ID específico. Use &quot;Atribuir&quot; para adicionar e &quot;Remover&quot; para revogar.
        </p>
      </div>
    </div>

    <!-- Tabela de permissões -->
    <div
      class="flex min-h-0 flex-1 flex-col overflow-hidden rounded-xl border p-1.5"
      style="border-color: rgba(20, 129, 165, 0.35); background: linear-gradient(135deg, rgba(20, 129, 165, 0.08) 0%, rgba(20, 129, 165, 0.03) 100%);"
    >
      <div
        class="flex min-h-0 flex-1 flex-col overflow-hidden rounded-lg border"
        style="border-color: rgba(20, 129, 165, 0.2); background: rgba(8, 12, 20, 0.6);"
      >
        <div class="custom-scrollbar min-h-0 flex-1 overflow-auto">
          <table class="w-full min-w-[420px] text-xs">
            <colgroup>
              <col style="width: 18%;" />
              <col />
              <col style="width: 100px;" />
            </colgroup>
            <thead class="sticky top-0 z-10">
              <tr style="background: linear-gradient(180deg, rgba(20, 129, 165, 0.12) 0%, rgba(20, 129, 165, 0.06) 100%); color: #7dd3fc;">
                <th class="whitespace-nowrap px-3 py-2.5 text-left font-medium">Permissão</th>
                <th class="whitespace-nowrap px-3 py-2.5 text-left font-medium">Atribuído a</th>
                <th class="whitespace-nowrap px-3 py-2.5 text-right font-medium">Ação</th>
              </tr>
            </thead>
            <tbody style="color: #cbd5e1;">
              <tr
                v-for="(permKey, rowIndex) in (['bau', 'craft', 'rota'] as PermissionType[])"
                :key="permKey"
                class="border-t border-white/5"
                :class="{ 'panel-row-zebra': rowIndex % 2 === 1 }"
              >
                <td class="px-3 py-2.5 align-top">
                  <span class="inline-flex items-center rounded-md px-2 py-1 text-[11px] font-semibold" style="background: rgba(20, 129, 165, 0.15); color: #7dd3fc;">
                    {{ PERMISSION_LABELS[permKey] }}
                  </span>
                </td>
                <td class="px-3 py-2.5 align-top">
                  <div class="flex flex-wrap gap-1.5">
                    <template v-for="(g, i) in permissoes[permKey]" :key="`${permKey}-${g.type}-${g.value}-${i}`">
                      <span
                        class="inline-flex items-center gap-1 rounded-md border px-2 py-1"
                        style="border-color: rgba(20, 129, 165, 0.25); background: rgba(20, 129, 165, 0.08);"
                      >
                        <span class="text-[10px] font-medium" style="color: #94a3b8;">{{ grantSubtitle(g) }}</span>
                        <span class="font-medium" style="color: #e2e8f0;">{{ grantLabel(g) }}</span>
                        <button
                          type="button"
                          class="ml-0.5 flex h-4 w-4 shrink-0 items-center justify-center rounded hover:opacity-100"
                          style="color: #f87171; opacity: 0.85;"
                          title="Remover"
                          @click="emit('removePermissao', permKey, g)"
                        >
                          <svg class="h-3 w-3" fill="none" stroke="currentColor" stroke-width="2.2" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" d="M6 18L18 6M6 6l12 12" />
                          </svg>
                        </button>
                      </span>
                    </template>
                    <span
                      v-if="permissoes[permKey].length === 0"
                      class="text-[11px] italic"
                      style="color: #64748b;"
                    >
                      Nenhuma atribuição
                    </span>
                  </div>
                </td>
                <td class="px-3 py-2.5 text-right align-top">
                  <button
                    type="button"
                    class="inline-flex h-7 shrink-0 items-center gap-1 rounded-md px-2.5 text-[11px] font-medium"
                    style="background: #1481a5; color: #fff;"
                    @click="openAdd(permKey)"
                  >
                    Atribuir
                  </button>
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </div>

    <AddPermissaoModal
      :show="addModalFor !== null"
      :permission-type="addModalFor ?? 'bau'"
      :permission-label="addModalFor ? PERMISSION_LABELS[addModalFor] : ''"
      :roles="roles"
      @confirm="onAddConfirm"
      @close="addModalFor = null"
    />
  </div>
</template>


<script setup lang="ts">
import { ref, watch } from 'vue'
import type { PermissionType, PermissionGrant } from '../../types'

const props = defineProps<{
  show: boolean
  permissionType: PermissionType
  permissionLabel: string
  roles: string[]
}>()

const emit = defineEmits<{
  confirm: [grant: PermissionGrant]
  close: []
}>()

const addBy = ref<'role' | 'id'>('role')
const selectedRole = ref('')
const idValue = ref('')

watch(
  () => [props.show, props.roles] as const,
  ([visible, roles]) => {
    if (visible) {
      addBy.value = 'role'
      selectedRole.value = roles?.[0] ?? ''
      idValue.value = ''
    }
  }
)

function submit() {
  if (addBy.value === 'role') {
    if (!selectedRole.value.trim()) return
    emit('confirm', { type: 'role', value: selectedRole.value.trim() })
  } else {
    const id = idValue.value.trim()
    if (!id) return
    emit('confirm', { type: 'id', value: id })
  }
  emit('close')
}
</script>

<template>
  <Teleport to="body">
    <Transition name="modal">
      <div
        v-show="show"
        class="fixed inset-0 z-20 flex items-center justify-center p-4"
        style="background: transparent;"
        @click.self="emit('close')"
      >
        <div
          class="w-full max-w-[340px] rounded-xl border panel-glass shadow-xl"
          style="border-color: rgba(20, 129, 165, 0.4);"
          @click.stop
        >
          <!-- Cabeçalho do modal -->
          <div
            class="flex items-center gap-2 border-b px-4 py-3"
            style="border-color: rgba(20, 129, 165, 0.25);"
          >
            <div
              class="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg"
              style="background: rgba(20, 129, 165, 0.2);"
            >
              <svg class="h-4 w-4" fill="none" stroke="currentColor" stroke-width="1.8" viewBox="0 0 24 24" style="color: #7dd3fc;">
                <path stroke-linecap="round" stroke-linejoin="round" d="M9 12l2 2 4-4m5.618-4.016A11.955 11.955 0 0112 2.944a11.955 11.955 0 01-8.618 3.04A12.02 12.02 0 003 9c0 5.591 3.824 10.29 9 11.622 5.176-1.332 9-6.03 9-11.622 0-1.042-.133-2.052-.382-3.016z" />
              </svg>
            </div>
            <div class="min-w-0 flex-1">
              <h3 class="text-sm font-semibold" style="color: #e2e8f0;">Atribuir permissão</h3>
              <p class="truncate text-[11px]" style="color: #7dd3fc;">{{ permissionLabel }}</p>
            </div>
          </div>

          <!-- Conteúdo -->
          <div class="px-4 py-3">
            <p class="mb-3 text-[11px]" style="color: #64748b;">
              Escolha se a permissão será por cargo (todos com esse cargo) ou por um ID específico.
            </p>

            <!-- Tipo: Cargo ou ID -->
            <div class="mb-3">
              <span class="mb-1.5 block text-[10px] font-medium uppercase tracking-wider" style="color: #64748b;">Tipo de atribuição</span>
              <div class="flex gap-4">
                <label
                  class="flex cursor-pointer items-center gap-2 rounded-lg border px-3 py-2 transition"
                  :style="addBy === 'role' ? { borderColor: 'rgba(20, 129, 165, 0.5)', background: 'rgba(20, 129, 165, 0.12)' } : { borderColor: 'rgba(20, 129, 165, 0.2)', background: 'transparent' }"
                >
                  <input v-model="addBy" type="radio" value="role" class="rounded-full border-2" style="accent-color: #1481a5;" />
                  <span class="text-xs font-medium" style="color: #e2e8f0;">Por cargo</span>
                </label>
                <label
                  class="flex cursor-pointer items-center gap-2 rounded-lg border px-3 py-2 transition"
                  :style="addBy === 'id' ? { borderColor: 'rgba(20, 129, 165, 0.5)', background: 'rgba(20, 129, 165, 0.12)' } : { borderColor: 'rgba(20, 129, 165, 0.2)', background: 'transparent' }"
                >
                  <input v-model="addBy" type="radio" value="id" class="rounded-full border-2" style="accent-color: #1481a5;" />
                  <span class="text-xs font-medium" style="color: #e2e8f0;">Por ID</span>
                </label>
              </div>
            </div>

            <!-- Campo dinâmico -->
            <div v-if="addBy === 'role'" class="mb-4">
              <label class="mb-1.5 block text-[10px] font-medium uppercase tracking-wider" style="color: #64748b;">Cargo</label>
              <select
                v-model="selectedRole"
                class="panel-select h-9 w-full rounded-lg border px-3 text-xs"
                style="border-color: rgba(20, 129, 165, 0.35); background: rgba(10, 12, 18, 0.6); color: #e2e8f0;"
              >
                <option v-for="r in roles" :key="r" :value="r">{{ r }}</option>
              </select>
            </div>
            <div v-else class="mb-4">
              <label class="mb-1.5 block text-[10px] font-medium uppercase tracking-wider" style="color: #64748b;">ID (passaporte)</label>
              <input
                v-model="idValue"
                type="text"
                inputmode="numeric"
                placeholder="Ex: 1002"
                class="panel-input h-9 w-full rounded-lg border px-3 text-xs"
                style="border-color: rgba(20, 129, 165, 0.35); background: rgba(10, 12, 18, 0.6); color: #e2e8f0;"
              />
            </div>

            <!-- Botões -->
            <div class="flex justify-end gap-2">
              <button
                type="button"
                class="h-8 rounded-lg border px-3 text-xs font-medium transition hover:opacity-90"
                style="border-color: rgba(20, 129, 165, 0.3); color: #94a3b8;"
                @click="emit('close')"
              >
                Cancelar
              </button>
              <button
                type="button"
                class="panel-btn-primary h-8 rounded-lg px-4 text-xs font-medium"
                style="background: #1481a5; color: #fff;"
                @click="submit"
              >
                Atribuir
              </button>
            </div>
          </div>
        </div>
      </div>
    </Transition>
  </Teleport>
</template>

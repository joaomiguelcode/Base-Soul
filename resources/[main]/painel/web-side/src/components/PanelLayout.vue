<script setup lang="ts">
import { watch } from 'vue'
import Sidebar from './Sidebar.vue'
import HomeView from './views/HomeView.vue'
import MembersView from './views/MembersView.vue'
import VaultView from './views/VaultView.vue'
import UniformsView from './views/UniformsView.vue'
import PermissoesView from './views/PermissoesView.vue'
import CupulaView from './views/CupulaView.vue'
import InviteModal from './modals/InviteModal.vue'
import DepositModal from './modals/DepositModal.vue'
import WithdrawModal from './modals/WithdrawModal.vue'
import CreateAvisoModal from './modals/CreateAvisoModal.vue'
import CreateUniformModal from './modals/CreateUniformModal.vue'
import type { Member, ExtractItem, ViewId, AvisoItem, Uniform, PermissionsState, PermissionType, PermissionGrant, CreateUniformPiecePayload, CupulaMember } from '../types'

const props = defineProps<{
  orgName: string
  playerName: string
  playerId: number | string
  playerMugshot?: string
  restrictedPanel?: boolean
  view: ViewId
  totalOnline: number
  totalMembers: number
  max: number
  hasService: boolean
  orgBalance: number
  playerBalance: number
  filteredMembers: Member[]
  memberFilter: string
  memberStatusFilter: 'all' | 'online' | 'offline'
  memberSort: 'none' | 'id_asc' | 'id_desc' | 'role_asc' | 'role_desc'
  extracts: ExtractItem[]
  avisos: AvisoItem[]
  inviteModal: boolean
  invitePassport: string
  depositModal: boolean
  withdrawModal: boolean
  depositAmount: string
  withdrawAmount: string
  vaultAmount: string
  createAvisoModal: boolean
  createAvisoTitle: string
  createAvisoText: string
  uniforms: Uniform[]
  createUniformModal: boolean
  permissoes: PermissionsState
  roles: string[]
  showCupulaCategory?: boolean
  cupulaMembers?: CupulaMember[]
  adminHierarchy?: string[]
}>()

const emit = defineEmits<{
  'update:view': [id: ViewId]
  'update:memberFilter': [value: string]
  'update:memberStatusFilter': [value: 'all' | 'online' | 'offline']
  'update:memberSort': [value: 'none' | 'id_asc' | 'id_desc' | 'role_asc' | 'role_desc']
  'update:invitePassport': [value: string]
  'update:depositAmount': [value: string]
  'update:withdrawAmount': [value: string]
  'update:vaultAmount': [value: string]
  close: []
  openInvite: []
  inviteConfirm: []
  promoteMember: [member: Member]
  demoteMember: [member: Member]
  dismissMember: [member: Member]
  openDeposit: []
  openWithdraw: []
  depositConfirm: [amount?: number]
  withdrawConfirm: [amount?: number]
  closeInvite: []
  closeDeposit: []
  closeWithdraw: []
  openCreateAviso: []
  addAviso: []
  closeCreateAviso: []
  'update:createAvisoTitle': [value: string]
  'update:createAvisoText': [value: string]
  openCreateUniform: []
  createUniform: [payload: { name: string; pieces: CreateUniformPiecePayload[] }]
  equipUniform: [uniformId: number | string]
  equipUniformPiece: [uniformId: number | string, pieceId: string]
  removeUniform: [uniformId: number | string]
  closeCreateUniform: []
  addPermissao: [permission: PermissionType, grant: PermissionGrant]
  removePermissao: [permission: PermissionType, grant: PermissionGrant]
  setCupulaAdminLevel: [payload: { targetPassport: number; newLevel: number }]
}>()

const RESTRICTED_VIEWS: ViewId[] = ['home', 'uniformes']
watch(
  () => [props.restrictedPanel, props.view] as const,
  ([restricted, view]) => {
    if (restricted && view && !RESTRICTED_VIEWS.includes(view)) {
      emit('update:view', 'home')
    }
  },
  { immediate: true }
)
</script>

<template>
  <!-- Retângulo externo -->
  <div
    class="flex overflow-hidden rounded-2xl border custom-scrollbar panel-glass"
    style="width: 960px; height: 540px; border-color: rgba(20, 129, 165, 0.35); padding: 10px;"
  >
    <!-- Retângulo interno (cor/opacidade diferente) -->
    <div
      class="flex min-h-0 min-w-0 flex-1 overflow-hidden rounded-xl"
      style="background: rgba(8, 12, 20, 0.85); border: 1px solid rgba(20, 129, 165, 0.15);"
    >
    <Sidebar
      :view="view"
      :player-name="playerName"
      :player-id="playerId"
      :player-mugshot="playerMugshot"
      :restricted-panel="restrictedPanel"
      :show-cupula-category="showCupulaCategory"
      @select-view="emit('update:view', $event)"
      @close="emit('close')"
    />
    <div class="flex min-w-0 flex-1 flex-col">
      <div class="relative flex min-h-0 flex-1 flex-col overflow-hidden p-3">
        <Transition name="view" mode="out-in">
          <div
            :key="view"
            class="absolute inset-0 flex min-h-0 min-w-0 flex-col overflow-hidden"
          >
            <HomeView
              v-show="view === 'home'"
              class="absolute inset-0 overflow-auto"
              :total-online="totalOnline"
              :total-members="totalMembers"
              :max="max"
              :org-balance="orgBalance"
              :avisos="avisos"
              :restricted-panel="restrictedPanel"
              @open-create-aviso="emit('openCreateAviso')"
            />
            <MembersView
              v-show="view === 'members'"
              class="absolute inset-0"
              :filtered-members="filteredMembers"
              :member-filter="memberFilter"
              :member-status-filter="memberStatusFilter"
              :member-sort="memberSort"
              :total-members="totalMembers"
              :total-online="totalOnline"
              :max="max"
              :has-service="hasService"
              @update:member-filter="emit('update:memberFilter', $event)"
              @update:member-status-filter="emit('update:memberStatusFilter', $event)"
              @update:member-sort="emit('update:memberSort', $event)"
              @open-invite="emit('openInvite')"
              @promote="emit('promoteMember', $event)"
              @demote="emit('demoteMember', $event)"
              @dismiss="emit('dismissMember', $event)"
            />
            <VaultView
              v-show="view === 'vault' || view === 'extracts'"
              class="absolute inset-0 overflow-auto"
              :org-balance="orgBalance"
              :player-balance="playerBalance"
              :extracts="extracts"
              :vault-amount="vaultAmount"
              @update:vault-amount="emit('update:vaultAmount', $event)"
              @deposit-confirm="(amount) => emit('depositConfirm', amount)"
              @withdraw-confirm="(amount) => emit('withdrawConfirm', amount)"
            />
            <UniformsView
              v-show="view === 'uniformes'"
              class="absolute inset-0 overflow-auto"
              :uniforms="uniforms"
              @open-create-uniform="emit('openCreateUniform')"
              @equip-uniform="(id) => emit('equipUniform', id)"
              @equip-uniform-piece="(uniformId, pieceId) => emit('equipUniformPiece', uniformId, pieceId)"
              @remove-uniform="(id) => emit('removeUniform', id)"
            />
            <PermissoesView
              v-show="view === 'permissoes'"
              class="absolute inset-0 overflow-auto"
              :permissoes="permissoes"
              :roles="roles"
              @add-permissao="(p, g) => emit('addPermissao', p, g)"
              @remove-permissao="(p, g) => emit('removePermissao', p, g)"
            />
            <CupulaView
              v-show="view === 'cupula'"
              class="absolute inset-0 overflow-auto"
              :members="cupulaMembers || []"
              :admin-hierarchy="adminHierarchy || []"
              @set-admin-level="(payload) => emit('setCupulaAdminLevel', payload)"
            />
          </div>
        </Transition>
      </div>
    </div>
    </div>
    <Transition name="modal">
      <InviteModal
        v-if="inviteModal"
        :show="inviteModal"
        :model-value="invitePassport"
        @update:model-value="emit('update:invitePassport', $event)"
        @confirm="emit('inviteConfirm')"
        @close="emit('closeInvite')"
      />
    </Transition>
    <Transition name="modal">
      <DepositModal
        v-if="depositModal"
        :show="depositModal"
        :model-value="depositAmount"
        @update:model-value="emit('update:depositAmount', $event)"
        @confirm="emit('depositConfirm')"
        @close="emit('closeDeposit')"
      />
    </Transition>
    <Transition name="modal">
      <WithdrawModal
        v-if="withdrawModal"
        :show="withdrawModal"
        :model-value="withdrawAmount"
        @update:model-value="emit('update:withdrawAmount', $event)"
        @confirm="emit('withdrawConfirm')"
        @close="emit('closeWithdraw')"
      />
    </Transition>
    <Transition name="modal">
<CreateAvisoModal
      v-if="createAvisoModal"
      :show="createAvisoModal"
      :title-value="createAvisoTitle"
      :text-value="createAvisoText"
      @update:title-value="emit('update:createAvisoTitle', $event)"
      @update:text-value="emit('update:createAvisoText', $event)"
      @confirm="emit('addAviso')"
      @close="emit('closeCreateAviso')"
    />
    </Transition>
    <Transition name="modal">
      <CreateUniformModal
        v-if="createUniformModal"
        :show="createUniformModal"
        @confirm="(payload) => emit('createUniform', payload)"
        @close="emit('closeCreateUniform')"
      />
    </Transition>
  </div>
</template>

<style scoped>
/* Transição leve entre categorias (abrir/trocar de view) — CSS puro, ~200ms */
.view-enter-active,
.view-leave-active {
  transition: opacity 0.2s ease, transform 0.2s ease;
}
.view-enter-from {
  opacity: 0;
  transform: translateY(6px);
}
.view-enter-to {
  opacity: 1;
  transform: translateY(0);
}
.view-leave-from {
  opacity: 1;
  transform: translateY(0);
}
.view-leave-to {
  opacity: 0;
  transform: translateY(-4px);
}
</style>

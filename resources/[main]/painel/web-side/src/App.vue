<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useNui } from './composables/useNui'
import PanelLayout from './components/PanelLayout.vue'
import type { Member, ExtractItem, NuiMessage, ViewId, AvisoItem, Uniform, PermissionsState, PermissionType, PermissionGrant, CreateUniformPiecePayload, CupulaMember } from './types'
import { AVISO_LIST_MAX } from './types'
import { MOCK_MEMBERS, MOCK_EXTRACTS, MOCK_ORG_BALANCE, MOCK_PLAYER_BALANCE, MOCK_AVISOS, MOCK_UNIFORMES, MOCK_ROLES, MOCK_PERMISSOES } from './data/mock'

function roleHierarchyIndex(hierarchy: string[], role: string | undefined): number {
  if (!role || !hierarchy.length) return Number.MAX_SAFE_INTEGER
  const i = hierarchy.indexOf(role)
  return i >= 0 ? i : Number.MAX_SAFE_INTEGER
}

function compareMembersByRole(a: Member, b: Member, hierarchy: string[], desc: boolean): number {
  const ia = roleHierarchyIndex(hierarchy, a.role)
  const ib = roleHierarchyIndex(hierarchy, b.role)
  if (ia !== ib) return desc ? ib - ia : ia - ib
  return (a.role ?? '').localeCompare(b.role ?? '', 'pt-BR')
}

const { post, closeNUI } = useNui()
const isDev = typeof window !== 'undefined' && typeof window.GetParentResourceName !== 'function'

const visible = ref(false)
const view = ref<ViewId>('home')
const orgName = ref('')
const playerName = ref('')
const playerId = ref<number | string>('')
const playerMugshot = ref('')
const memberList = ref<Member[]>([])
const max = ref(0)
const totalOnline = ref(0)
const hasService = ref(false)
const playerBalance = ref(0)
const orgBalance = ref(0)
const extracts = ref<ExtractItem[]>([])
const mockAvisos = ref<AvisoItem[]>([...MOCK_AVISOS])

const inviteModal = ref(false)
const invitePassport = ref('')
const depositModal = ref(false)
const withdrawModal = ref(false)
const depositAmount = ref('')
const withdrawAmount = ref('')
const vaultAmount = ref('')
const createAvisoModal = ref(false)
const createAvisoTitle = ref('')
const createAvisoText = ref('')
const uniforms = ref<Uniform[]>([])
const createUniformModal = ref(false)
const permissoes = ref<PermissionsState>({ bau: [], craft: [], rota: [] })
const roles = ref<string[]>([])
const restrictedPanel = ref(false)
const showCupulaCategory = ref(false)
const cupulaMembers = ref<CupulaMember[]>([])
const adminHierarchy = ref<string[]>([])
/** Índice 0 = cargo mais alto (ex.: Chefe), igual ao retorno do vRP.Hierarchy na NUI */
const memberRoleHierarchy = ref<string[]>([])
const memberFilter = ref('')
const memberStatusFilter = ref<'all' | 'online' | 'offline'>('all')
const memberSort = ref<'none' | 'id_asc' | 'id_desc' | 'role_asc' | 'role_desc'>('none')

const filteredMembers = computed(() => {
  let list = memberList.value
  if (memberStatusFilter.value === 'online') list = list.filter((m) => m.status)
  else if (memberStatusFilter.value === 'offline') list = list.filter((m) => !m.status)
  const q = memberFilter.value.trim().toLowerCase()
  if (q) {
    list = list.filter(
      (m) =>
        m.name?.toLowerCase().includes(q) ||
        String(m.id).includes(q) ||
        m.phone?.includes(q) ||
        m.role?.toLowerCase().includes(q)
    )
  }
  const sort = memberSort.value
  if (sort === 'none') return list
  const sorted = [...list]
  const rh = memberRoleHierarchy.value
  if (sort === 'id_asc') sorted.sort((a, b) => a.id - b.id)
  else if (sort === 'id_desc') sorted.sort((a, b) => b.id - a.id)
  else if (sort === 'role_asc') {
    if (rh.length) sorted.sort((a, b) => compareMembersByRole(a, b, rh, false))
    else sorted.sort((a, b) => (a.role ?? '').localeCompare(b.role ?? '', 'pt-BR'))
  } else if (sort === 'role_desc') {
    if (rh.length) sorted.sort((a, b) => compareMembersByRole(a, b, rh, true))
    else sorted.sort((a, b) => (b.role ?? '').localeCompare(a.role ?? '', 'pt-BR'))
  }
  return sorted
})

function handleNuiMessage(event: MessageEvent) {
  const msg = event.data as NuiMessage
  if (!msg?.action) return
  if (msg.action === 'showUi') {
    const payload = msg as {
      orgName: string
      memberList: Member[]
      max: number
      totalOnline: number
      hasService?: boolean
      playerName?: string
      playerId?: number
      playerMugshot?: string
      restrictedPanel?: boolean
      showCupulaCategory?: boolean
      cupulaMembers?: CupulaMember[]
      adminHierarchy?: string[]
      roleHierarchy?: string[]
    }
    visible.value = true
    orgName.value = payload.orgName ?? ''
    playerName.value = payload.playerName ?? ''
    playerId.value = payload.playerId ?? ''
    playerMugshot.value = payload.playerMugshot ?? ''
    memberList.value = Array.isArray(payload.memberList) ? payload.memberList : []
    max.value = payload.max ?? 0
    totalOnline.value = payload.totalOnline ?? 0
    hasService.value = payload.hasService ?? false
    restrictedPanel.value = payload.restrictedPanel === true
    showCupulaCategory.value = payload.showCupulaCategory === true
    cupulaMembers.value = Array.isArray(payload.cupulaMembers) ? payload.cupulaMembers : []
    adminHierarchy.value = Array.isArray(payload.adminHierarchy) ? payload.adminHierarchy : []
    memberRoleHierarchy.value = Array.isArray(payload.roleHierarchy) ? payload.roleHierarchy : []
    view.value = 'home'
    refreshBalances()
    refreshExtracts()
    refreshAvisos()
  } else if (msg.action === 'closeUi') {
    visible.value = false
    showCupulaCategory.value = false
    cupulaMembers.value = []
    adminHierarchy.value = []
    memberRoleHierarchy.value = []
  } else if (msg.action === 'forceUpdate') {
    refreshData()
  }
  if ((msg as { action?: string }).action === 'updateMembers') {
    const payload = msg as { memberList: Member[]; totalOnline: number; hasService?: boolean; roleHierarchy?: string[] }
    memberList.value = Array.isArray(payload.memberList) ? payload.memberList : []
    totalOnline.value = payload.totalOnline ?? totalOnline.value
    if (payload.hasService !== undefined) hasService.value = payload.hasService
    if (Array.isArray(payload.roleHierarchy)) memberRoleHierarchy.value = payload.roleHierarchy
  }
  if ((msg as { action?: string }).action === 'updateCupulaMembers') {
    const payload = msg as { cupulaMembers: CupulaMember[]; adminHierarchy?: string[] }
    cupulaMembers.value = Array.isArray(payload.cupulaMembers) ? payload.cupulaMembers : []
    if (Array.isArray(payload.adminHierarchy)) adminHierarchy.value = payload.adminHierarchy
  }
}

async function refreshData() {
  const data = await post<{
    orgName: string
    memberList: Member[]
    max: number
    totalOnline: number
    hasService?: boolean
    roleHierarchy?: string[]
  }>('updateData')
  if (data) {
    orgName.value = data.orgName ?? orgName.value
    memberList.value = Array.isArray(data.memberList) ? data.memberList : []
    max.value = data.max ?? max.value
    totalOnline.value = data.totalOnline ?? totalOnline.value
    if (data.hasService !== undefined) hasService.value = data.hasService
    if (Array.isArray(data.roleHierarchy)) memberRoleHierarchy.value = data.roleHierarchy
  }
  await refreshBalances()
  await refreshExtracts()
}

async function refreshBalances() {
  const p = await post<number>('getBalance')
  const o = await post<number>('getOrgBalance')
  if (p != null) playerBalance.value = p
  if (o != null) orgBalance.value = o
}

async function refreshExtracts() {
  const list = await post<ExtractItem[]>('updateExtracts')
  if (Array.isArray(list)) extracts.value = list
}

async function refreshAvisos() {
  const list = await post<AvisoItem[]>('getAvisos')
  if (Array.isArray(list)) mockAvisos.value = list.slice(0, AVISO_LIST_MAX)
}

async function refreshUniforms() {
  const list = await post<Uniform[]>('getUniforms')
  if (Array.isArray(list)) uniforms.value = list
}

async function refreshPermissoes() {
  const data = await post<PermissionsState>('getPermissoes')
  if (data && typeof data === 'object') permissoes.value = { bau: data.bau ?? [], craft: data.craft ?? [], rota: data.rota ?? [] }
  const rolesList = await post<string[]>('getPermissaoRoles')
  if (Array.isArray(rolesList)) roles.value = rolesList
}

async function closePanel() {
  await closeNUI()
  visible.value = false
}

function onKeyDown(e: KeyboardEvent) {
  if (e.key !== 'Escape' || !visible.value) return
  e.preventDefault()
  e.stopPropagation()
  if (inviteModal.value) {
    inviteModal.value = false
    invitePassport.value = ''
    return
  }
  if (depositModal.value) {
    depositModal.value = false
    depositAmount.value = ''
    return
  }
  if (withdrawModal.value) {
    withdrawModal.value = false
    withdrawAmount.value = ''
    return
  }
  if (createAvisoModal.value) {
    createAvisoModal.value = false
    createAvisoTitle.value = ''
    createAvisoText.value = ''
    return
  }
  if (createUniformModal.value) {
    createUniformModal.value = false
    return
  }
  closePanel()
}

function onViewChange(id: ViewId) {
  view.value = id
  if (id === 'vault') refreshBalances()
  if (id === 'extracts') refreshExtracts()
  if (id === 'uniformes') refreshUniforms()
  if (id === 'permissoes') refreshPermissoes()
}

async function inviteMember() {
  const id = parseInt(invitePassport.value, 10)
  if (isNaN(id) || id <= 0) return
  await post('inviteMember', id)
  inviteModal.value = false
  invitePassport.value = ''
  await refreshData()
}

async function promoteMember(member: Member) {
  await post('promoteMember', member.id)
  await refreshData()
}

async function demoteMember(member: Member) {
  await post('demoteMember', member.id)
  await refreshData()
}

async function dismissMember(member: Member) {
  await post('dismissMember', member.id)
  await refreshData()
}

async function deposit(amountFromVault?: number) {
  const amount = amountFromVault != null
    ? amountFromVault
    : parseInt(depositAmount.value, 10)
  if (isNaN(amount) || amount <= 0) return
  await post('deposit', { amount })
  if (amountFromVault != null) {
    vaultAmount.value = ''
  } else {
    depositModal.value = false
    depositAmount.value = ''
  }
  await refreshData()
}

async function withdraw(amountFromVault?: number) {
  const amount = amountFromVault != null
    ? amountFromVault
    : parseInt(withdrawAmount.value, 10)
  if (isNaN(amount) || amount <= 0) return
  await post('withdraw', { amount })
  if (amountFromVault != null) {
    vaultAmount.value = ''
  } else {
    withdrawModal.value = false
    withdrawAmount.value = ''
  }
  await refreshData()
}

async function addAviso(title: string, text: string) {
  if (!text.trim()) return
  const res = await post<{ ok?: boolean }>('createAviso', { title: title.trim(), text: text.trim() })
  if (res?.ok) {
    await refreshAvisos()
  }
  createAvisoModal.value = false
  createAvisoTitle.value = ''
  createAvisoText.value = ''
}

async function createUniform(payload: { name: string; pieces: CreateUniformPiecePayload[] }) {
  await post('createUniform', payload)
  createUniformModal.value = false
  await refreshUniforms()
}

async function equipUniform(uniformId: number | string) {
  await post('equipUniform', { id: uniformId })
}

async function equipUniformPiece(uniformId: number | string, pieceId: string) {
  await post('equipUniformPiece', { uniformId, pieceId })
}

async function removeUniform(uniformId: number | string) {
  await post('removeUniform', { id: uniformId })
  await refreshUniforms()
}

async function addPermissao(permission: PermissionType, grant: PermissionGrant) {
  await post('addPermissao', { permission, type: grant.type, value: grant.value })
  await refreshPermissoes()
}

async function removePermissao(permission: PermissionType, grant: PermissionGrant) {
  await post('removePermissao', { permission, type: grant.type, value: grant.value })
  await refreshPermissoes()
}

async function setCupulaAdminLevel(payload: { targetPassport: number; newLevel: number }) {
  if (!payload?.targetPassport || !payload?.newLevel) return
  const result = await post<{ success?: boolean }>('setCupulaAdminLevel', payload)
  if (!result?.success) return
  const updated = await post<{ members?: CupulaMember[]; adminHierarchy?: string[] }>('getCupulaMembers')
  if (updated) {
    cupulaMembers.value = Array.isArray(updated.members) ? updated.members : cupulaMembers.value
    if (Array.isArray(updated.adminHierarchy)) adminHierarchy.value = updated.adminHierarchy
  }
}

function showMockData() {
  visible.value = true
  orgName.value = 'Paramedic01'
  playerName.value = 'Miguel Dev'
  playerId.value = 1001
  playerMugshot.value = ''
  memberList.value = MOCK_MEMBERS
  max.value = 50
  totalOnline.value = 3
  playerBalance.value = MOCK_PLAYER_BALANCE
  orgBalance.value = MOCK_ORG_BALANCE
  extracts.value = MOCK_EXTRACTS
  mockAvisos.value = [...MOCK_AVISOS]
  uniforms.value = [...MOCK_UNIFORMES]
  permissoes.value = { ...MOCK_PERMISSOES }
  roles.value = [...MOCK_ROLES]
  memberRoleHierarchy.value = [...MOCK_ROLES]
  view.value = 'home'
}

onMounted(() => {
  window.addEventListener('message', handleNuiMessage)
  document.addEventListener('keydown', onKeyDown)
  if (isDev) showMockData()
})

onUnmounted(() => {
  window.removeEventListener('message', handleNuiMessage)
  document.removeEventListener('keydown', onKeyDown)
})
</script>

<template>
  <Transition name="slide-panel" mode="out-in">
    <div
      v-if="visible"
      key="panel"
      class="fixed inset-0 flex items-center justify-center font-geist"
      style="background: transparent;"
    >
      <div
        class="flex h-full w-full items-center justify-center"
        style="transform: scale(1.2); transform-origin: center center;"
      >
        <PanelLayout
      :org-name="orgName"
      :player-name="playerName"
      :player-id="playerId"
      :player-mugshot="playerMugshot"
      :restricted-panel="restrictedPanel"
      :view="view"
      :total-online="totalOnline"
      :total-members="memberList.length"
      :max="max"
      :has-service="hasService"
      :org-balance="orgBalance"
      :player-balance="playerBalance"
      :filtered-members="filteredMembers"
      :member-filter="memberFilter"
      :member-status-filter="memberStatusFilter"
      :member-sort="memberSort"
      :extracts="extracts"
      :avisos="mockAvisos"
      :invite-modal="inviteModal"
      :invite-passport="invitePassport"
      :deposit-modal="depositModal"
      :withdraw-modal="withdrawModal"
      :deposit-amount="depositAmount"
      :withdraw-amount="withdrawAmount"
      :vault-amount="vaultAmount"
      :create-aviso-modal="createAvisoModal"
      :create-aviso-title="createAvisoTitle"
      :create-aviso-text="createAvisoText"
      :uniforms="uniforms"
      :create-uniform-modal="createUniformModal"
      :permissoes="permissoes"
      :roles="roles"
      :show-cupula-category="showCupulaCategory"
      :cupula-members="cupulaMembers"
      :admin-hierarchy="adminHierarchy"
      @update:view="onViewChange"
      @update:create-aviso-title="createAvisoTitle = $event"
      @update:create-aviso-text="createAvisoText = $event"
      @open-create-aviso="createAvisoModal = true"
      @add-aviso="addAviso(createAvisoTitle, createAvisoText)"
      @close-create-aviso="createAvisoModal = false; createAvisoTitle = ''; createAvisoText = ''"
      @update:member-filter="memberFilter = $event"
      @update:member-status-filter="memberStatusFilter = $event"
      @update:member-sort="memberSort = $event"
      @update:invite-passport="invitePassport = $event"
      @update:deposit-amount="depositAmount = $event"
      @update:withdraw-amount="withdrawAmount = $event"
      @update:vault-amount="vaultAmount = $event"
      @close="closePanel"
      @open-invite="inviteModal = true"
      @invite-confirm="inviteMember"
      @promote-member="promoteMember"
      @demote-member="demoteMember"
      @dismiss-member="dismissMember"
      @open-deposit="depositModal = true"
      @open-withdraw="withdrawModal = true"
      @deposit-confirm="(amount?) => deposit(amount)"
      @withdraw-confirm="(amount?) => withdraw(amount)"
      @close-invite="inviteModal = false; invitePassport = ''"
      @close-deposit="depositModal = false; depositAmount = ''"
      @close-withdraw="withdrawModal = false; withdrawAmount = ''"
      @open-create-uniform="createUniformModal = true"
      @create-uniform="createUniform"
      @equip-uniform="equipUniform"
      @equip-uniform-piece="equipUniformPiece"
      @remove-uniform="removeUniform"
      @close-create-uniform="createUniformModal = false"
      @add-permissao="addPermissao"
      @remove-permissao="removePermissao"
      @set-cupula-admin-level="setCupulaAdminLevel"
      />
      </div>
    </div>
  </Transition>
</template>

<style scoped>
.slide-panel-enter-active,
.slide-panel-leave-active {
  transition: transform 0.3s cubic-bezier(0.4, 0, 0.2, 1);
}
.slide-panel-enter-from {
  transform: translateX(-100%);
}
.slide-panel-enter-to {
  transform: translateX(0);
}
.slide-panel-leave-from {
  transform: translateX(0);
}
.slide-panel-leave-to {
  transform: translateX(-100%);
}

.fade-enter-active,
.fade-leave-active {
  transition: opacity 0.2s ease, transform 0.2s ease;
}
.fade-enter-from {
  opacity: 0;
  transform: scale(0.98);
}
.fade-leave-to {
  opacity: 0;
  transform: scale(0.98);
}
</style>

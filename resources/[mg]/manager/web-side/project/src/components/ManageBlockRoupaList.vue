<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted } from 'vue'
import BaseButton from './ui/BaseButton.vue'
import BaseInput from './ui/BaseInput.vue'
import BaseSelect from './ui/BaseSelect.vue'
import BaseToggle from './ui/BaseToggle.vue'
import { useNui } from '../composables/useNui'

export interface BlockRoupaRow {
  id: number
  gender: string
  slot: string
  drawable: number
  /** Rótulo opcional só para o Manager (coluna display_name no MySQL). */
  display_name?: string | null
  permission?: string | null
  ids?: unknown
  enabled?: number | boolean
}

const { sendNui } = useNui()

/** Só fora do jogo (ex.: `npm run dev` no browser) — para visualizar layout sem SQL. */
function previewMock(): boolean {
  return typeof (window as unknown as { GetParentResourceName?: () => string }).GetParentResourceName !== 'function'
}

/** Registros fictícios para preview da lista e chips de passport. */
const MOCK_BLOCKROUPA_ROWS: BlockRoupaRow[] = [
  {
    id: 99001,
    gender: 'both',
    slot: 'calca',
    drawable: 32,
    display_name: 'Calça exclusiva evento',
    permission: 'VipRoupas',
    ids: [1001, 1897, 2050],
    enabled: 1,
  },
  {
    id: 99002,
    gender: 'male',
    slot: 'jaqueta',
    drawable: 2,
    permission: null,
    ids: [1001],
    enabled: 1,
  },
  {
    id: 99003,
    gender: 'female',
    slot: 'blusa',
    drawable: 128,
    permission: 'Staff',
    ids: [],
    enabled: 1,
  },
  {
    id: 99004,
    gender: 'both',
    slot: 'oculos',
    drawable: 7,
    permission: 'Streamer',
    ids: [3022],
    enabled: 0,
  },
]

function seedCreateFormMock() {
  createGender.value = 'both'
  createSlot.value = 'calca'
  createDrawable.value = '48'
  createDisplayName.value = ''
  createPermission.value = 'MeuGrupoExemplo'
  createPassportList.value = [1001, 1897]
  createIdDraft.value = ''
  createEnabled.value = true
}

function applyPreviewMocks() {
  list.value = MOCK_BLOCKROUPA_ROWS.slice().sort((a, b) => b.id - a.id)
  loading.value = false
  deletingId.value = null
  editingId.value = null
  seedCreateFormMock()
}

const list = ref<BlockRoupaRow[]>([])
const loading = ref(true)
const filterText = ref('')
/** Lista: só masculino / só feminino (regras "both" aparecem nos dois). */
const listGenderFilter = ref<'all' | 'male' | 'female'>('all')
const deletingId = ref<number | null>(null)

const listGenderFilterOptions = [
  { value: 'all', label: 'Todos' },
  { value: 'male', label: 'Masculino' },
  { value: 'female', label: 'Feminino' },
]

const genderOptions = [
  { value: 'male', label: 'Masculino' },
  { value: 'female', label: 'Feminino' },
  { value: 'both', label: 'Ambos' },
]

const slotOptions = [
  { value: 'mascara', label: 'Máscara (1)' },
  { value: 'cabelo', label: 'Cabelo (componente 2)' },
  { value: 'maos', label: 'Mãos (3)' },
  { value: 'calca', label: 'Calça (4)' },
  { value: 'mochila', label: 'Mochila (5)' },
  { value: 'sapatos', label: 'Sapatos (6)' },
  { value: 'acessorios', label: 'Acessórios (7)' },
  { value: 'blusa', label: 'Blusa (8)' },
  { value: 'colete', label: 'Colete (9)' },
  { value: 'adesivo', label: 'Adesivo (10)' },
  { value: 'jaqueta', label: 'Jaqueta (11)' },
  { value: 'maquiagem', label: 'Maquiagem (head overlay 4)' },
  { value: 'pelo_corporal', label: 'Pelo corporal / peito (overlay 10)' },
  { value: 'chapeu', label: 'Chapéu (prop 0)' },
  { value: 'oculos', label: 'Óculos (prop 1)' },
]

const createGender = ref<string>('both')
const createSlot = ref<string>('calca')
const createDrawable = ref<string>('')
const createDisplayName = ref<string>('')
const createPermission = ref<string>('')
const createPassportList = ref<number[]>([])
const createIdDraft = ref<string>('')
const createEnabled = ref(true)
const createBusy = ref(false)

const editingId = ref<number | null>(null)
const editGender = ref<string>('both')
const editSlot = ref<string>('calca')
const editDrawable = ref<string>('')
const editDisplayName = ref<string>('')
const editPermission = ref<string>('')
const editPassportList = ref<number[]>([])
const editIdDraft = ref<string>('')
const editEnabled = ref(true)

/** MySQL JSON / Lua→NUI costuma mandar ids como string `"[1,2]"`; normaliza antes de parsear. */
function normalizeIdsRaw(ids: unknown): unknown {
  if (ids == null || ids === '') return null
  if (typeof ids === 'string') {
    const s = ids.trim()
    if (!s) return null
    if (s.startsWith('[') || s.startsWith('{')) {
      try {
        return JSON.parse(s) as unknown
      } catch {
        return s
      }
    }
    return s
  }
  return ids
}

function parseIdsToArray(ids: unknown): number[] {
  const seen = new Set<number>()
  const out: number[] = []
  const push = (n: number) => {
    if (Number.isFinite(n) && n > 0 && !seen.has(n)) {
      seen.add(n)
      out.push(n)
    }
  }
  const raw = normalizeIdsRaw(ids)
  if (raw == null || raw === '') return out.sort((a, b) => a - b)
  if (typeof raw === 'number') {
    push(raw)
    return out.sort((a, b) => a - b)
  }
  if (Array.isArray(raw)) {
    for (const id of raw) {
      const n = typeof id === 'number' ? id : parseInt(String(id).trim(), 10)
      push(n)
    }
    return out.sort((a, b) => a - b)
  }
  if (typeof raw === 'object') {
    for (const v of Object.values(raw as Record<string, unknown>)) {
      const n = typeof v === 'number' ? v : parseInt(String(v).trim(), 10)
      push(n)
    }
    return out.sort((a, b) => a - b)
  }
  for (const part of String(raw).split(',')) {
    const n = parseInt(part.replace(/^\[|\]$/g, '').trim(), 10)
    push(n)
  }
  return out.sort((a, b) => a - b)
}

function formatIdsField(ids: unknown): string {
  const raw = normalizeIdsRaw(ids)
  if (raw == null || raw === '') return ''
  if (Array.isArray(raw)) return raw.join(', ')
  if (typeof raw === 'object') {
    return Object.values(raw as Record<string, unknown>)
      .filter((v) => v != null)
      .join(', ')
  }
  return String(raw)
}

function rowDisplayLabel(row: BlockRoupaRow): string {
  const raw = row.display_name
  if (raw == null || typeof raw !== 'string') return ''
  const s = raw.trim()
  return s
}

function rowMatchesListGenderFilter(r: BlockRoupaRow): boolean {
  const f = listGenderFilter.value
  if (f === 'all') return true
  const g = String(r.gender ?? '').trim().toLowerCase()
  if (f === 'male') return g === 'male' || g === 'both'
  if (f === 'female') return g === 'female' || g === 'both'
  return true
}

const filteredList = computed(() => {
  let rows = list.value.filter(rowMatchesListGenderFilter)
  const q = filterText.value.trim().toLowerCase()
  if (!q) return rows
  return rows.filter((r) => {
    const idStr = String(r.id)
    const perm = (r.permission ?? '').toLowerCase()
    const idsStr = formatIdsField(r.ids).toLowerCase()
    const label = rowDisplayLabel(r).toLowerCase()
    return (
      idStr.includes(q) ||
      label.includes(q) ||
      r.gender.toLowerCase().includes(q) ||
      r.slot.toLowerCase().includes(q) ||
      String(r.drawable).includes(q) ||
      perm.includes(q) ||
      idsStr.includes(q)
    )
  })
})

const listFiltersActive = computed(
  () => filterText.value.trim().length > 0 || listGenderFilter.value !== 'all',
)

function handleMessage(event: MessageEvent) {
  if (event.data?.action === 'receiveBlockRoupas') {
    const raw: BlockRoupaRow[] = event.data.payload ?? []
    list.value = raw.slice().sort((a, b) => b.id - a.id)
    loading.value = false
    deletingId.value = null
    if (editingId.value != null && !list.value.some((x) => x.id === editingId.value)) {
      cancelEdit()
    }
  }
}

function requestList() {
  if (previewMock()) {
    applyPreviewMocks()
    return
  }
  loading.value = true
  sendNui('manager:getBlockRoupas')
}

function rowEnabled(row: BlockRoupaRow): boolean {
  return !(row.enabled === 0 || row.enabled === false)
}

function startEdit(row: BlockRoupaRow) {
  editingId.value = row.id
  editGender.value = String(row.gender ?? '').trim() || 'both'
  editSlot.value = String(row.slot ?? '').trim() || 'calca'
  editDrawable.value = String(row.drawable ?? '')
  const dn = row.display_name
  editDisplayName.value =
    dn != null && typeof dn === 'string' ? dn.trim() : dn != null ? String(dn).trim() : ''
  const perm = row.permission
  editPermission.value =
    perm != null && typeof perm === 'string' ? perm.trim() : perm != null ? String(perm).trim() : ''
  editPassportList.value = parseIdsToArray(row.ids)
  editIdDraft.value = ''
  editEnabled.value = rowEnabled(row)
}

function cancelEdit() {
  editingId.value = null
}

function addCreatePassport() {
  const n = parseInt(createIdDraft.value.trim(), 10)
  if (Number.isNaN(n) || n <= 0) return
  if (!createPassportList.value.includes(n)) {
    createPassportList.value = [...createPassportList.value, n].sort((a, b) => a - b)
  }
  createIdDraft.value = ''
}

function removeCreatePassport(pid: number) {
  createPassportList.value = createPassportList.value.filter((x) => x !== pid)
}

function addEditPassport() {
  const n = parseInt(editIdDraft.value.trim(), 10)
  if (Number.isNaN(n) || n <= 0) return
  if (!editPassportList.value.includes(n)) {
    editPassportList.value = [...editPassportList.value, n].sort((a, b) => a - b)
  }
  editIdDraft.value = ''
}

function removeEditPassport(pid: number) {
  editPassportList.value = editPassportList.value.filter((x) => x !== pid)
}

function doCreate() {
  const drawable = parseInt(String(createDrawable.value).trim(), 10)
  if (Number.isNaN(drawable) || drawable < 0) return
  createBusy.value = true
  sendNui('manager:createBlockRoupa', {
    gender: createGender.value,
    slot: createSlot.value,
    drawable,
    display_name: createDisplayName.value.trim() || undefined,
    permission: createPermission.value.trim() || undefined,
    ids: createPassportList.value.length > 0 ? createPassportList.value : undefined,
    enabled: createEnabled.value ? 1 : 0,
  })
  createBusy.value = false
  createDrawable.value = ''
  createDisplayName.value = ''
  createPermission.value = ''
  createPassportList.value = []
  createIdDraft.value = ''
}

function doSaveEdit() {
  if (editingId.value == null) return
  const drawable = parseInt(String(editDrawable.value).trim(), 10)
  if (Number.isNaN(drawable) || drawable < 0) return
  sendNui('manager:updateBlockRoupa', {
    id: editingId.value,
    gender: editGender.value,
    slot: editSlot.value,
    drawable,
    display_name: editDisplayName.value.trim() || undefined,
    permission: editPermission.value.trim() || undefined,
    ids: editPassportList.value.length > 0 ? editPassportList.value : undefined,
    enabled: editEnabled.value ? 1 : 0,
  })
  cancelEdit()
}

function deleteRule(row: BlockRoupaRow) {
  if (previewMock()) {
    list.value = list.value.filter((r) => r.id !== row.id)
    return
  }
  deletingId.value = row.id
  sendNui('manager:deleteBlockRoupa', row.id)
}

onMounted(() => {
  window.addEventListener('message', handleMessage)
  if (previewMock()) {
    applyPreviewMocks()
    return
  }
  requestList()
})

onUnmounted(() => {
  window.removeEventListener('message', handleMessage)
})
</script>

<template>
  <div class="flex flex-col gap-3 pb-1">
    <div
      v-if="previewMock()"
      class="rounded-lg px-2 py-1.5 text-[10px] leading-snug text-amber-100"
      style="background: rgba(251, 191, 36, 0.1); border: 1px solid rgba(251, 191, 36, 0.35);"
    >
      <span class="font-semibold text-amber-200">Preview mock</span>
      — dados de exemplo só no navegador (dev). No FiveM a lista vem do banco; use
      <span class="font-mono text-cyan-200">Atualizar</span>
      para recarregar este preview.
    </div>

    <div class="mb-1 flex items-center justify-between gap-2">
      <h2 class="text-sm font-bold tracking-wide text-white">Block Roupa (blacklist)</h2>
      <div class="flex items-center gap-2">
        <span class="text-[10px] text-gray-400">{{ filteredList.length }} regras</span>
        <BaseButton variant="ghost" size="sm" @click="requestList">Atualizar</BaseButton>
      </div>
    </div>

    <div
      class="rounded-xl p-3 flex-shrink-0"
      style="background: rgba(86,196,242,0.06); border: 1px solid rgba(86,196,242,0.2);"
    >
      <h3 class="mb-2 text-xs font-bold text-white">Nova regra</h3>
      <p class="mb-2 text-[10px] text-gray-400">
        Define um drawable bloqueado naquele slot/gênero. Sem grupo e sem passports na lista =
        <span class="text-amber-200/90">ninguém pode usar</span>
        aquele drawable; adicione grupo ou IDs para liberar quem se encaixar. O número é o
        <span class="font-mono text-cyan-300">drawable</span> da loja/GTA (componente de roupa ou
        <span class="font-mono text-cyan-300">índice do head overlay</span> para maquiagem / pelo corporal —
        como na nation_barbershop).
      </p>
      <div class="grid grid-cols-2 gap-2">
        <BaseSelect v-model="createGender" label="Gênero" :options="genderOptions" />
        <BaseSelect v-model="createSlot" label="Slot" :options="slotOptions" />
        <BaseInput
          v-model="createDisplayName"
          label="Nome na lista (opcional)"
          placeholder="Ex.: Jaqueta VIP — evento"
          class="col-span-2"
        />
        <BaseInput v-model="createDrawable" label="Drawable (número GTA)" type="number" :min="0" placeholder="Ex: 32" />
        <BaseInput
          v-model="createPermission"
          label="Grupo / permissão (opcional)"
          placeholder="Ex: Vovozona"
        />
      </div>
      <div class="mt-2 flex flex-col gap-0.5">
        <label class="text-[10px] font-medium uppercase tracking-wide text-gray-400">
          Passports permitidos (opcional)
        </label>
        <div class="flex flex-wrap items-stretch gap-2">
          <div class="min-w-0 flex-1">
            <BaseInput
              v-model="createIdDraft"
              placeholder="Digite o passport e adicione à lista"
              @keydown.enter.prevent="addCreatePassport"
            />
          </div>
          <BaseButton variant="outline" size="sm" class="flex-shrink-0 self-end" @click="addCreatePassport">
            Adicionar
          </BaseButton>
        </div>
        <div
          v-if="createPassportList.length === 0"
          class="mt-1 rounded-lg px-2 py-1.5 text-[10px] text-gray-500"
          style="background: rgba(0,0,0,0.25); border: 1px dashed rgba(86,196,242,0.2);"
        >
          Nenhum passport — bloqueio vale para todos até você adicionar IDs ou grupo acima.
        </div>
        <div v-else class="mt-1.5 flex flex-wrap gap-1.5">
          <span
            v-for="pid in createPassportList"
            :key="'c-' + pid"
            class="inline-flex items-center gap-1 rounded-md px-2 py-0.5 font-mono text-[10px] font-medium text-white"
            style="background: rgba(86,196,242,0.2); border: 1px solid rgba(86,196,242,0.35);"
          >
            {{ pid }}
            <button
              type="button"
              class="flex h-4 w-4 items-center justify-center rounded text-red-300 transition-colors hover:bg-red-500/25 hover:text-red-200"
              title="Remover"
              aria-label="Remover passport"
              @click="removeCreatePassport(pid)"
            >
              ×
            </button>
          </span>
        </div>
      </div>
      <div class="mt-2 flex flex-wrap items-center justify-between gap-2">
        <BaseToggle v-model="createEnabled" label="Ativo" />
        <BaseButton
          variant="default"
          size="sm"
          :disabled="createBusy || !createDrawable.trim()"
          @click="doCreate"
        >
          Salvar regra
        </BaseButton>
      </div>
    </div>

    <div class="flex-shrink-0 flex flex-wrap items-end gap-2">
      <BaseSelect
        v-model="listGenderFilter"
        label="Gênero na lista"
        :options="listGenderFilterOptions"
        class="w-[148px] flex-shrink-0"
      />
      <BaseInput
        v-model="filterText"
        label="Buscar"
        placeholder="ID, nome, slot, drawable, grupo..."
        class="min-w-0 flex-1"
      />
    </div>

    <div class="flex-shrink-0 border-t border-cyan-500/20 pt-2">
      <h3 class="mb-2 text-[10px] font-bold uppercase tracking-wide text-gray-400">Regras cadastradas</h3>
      <div class="manage-list-scroll pr-1">
      <p v-if="loading" class="text-xs text-gray-400">Carregando...</p>
      <div
        v-else-if="filteredList.length === 0"
        class="rounded-lg border border-dashed px-3 py-4 text-center text-xs leading-relaxed text-gray-400"
        style="border-color: rgba(86, 196, 242, 0.22); background: rgba(0, 0, 0, 0.22);"
      >
        <template v-if="listFiltersActive">Nenhuma regra encontrada para os filtros ativos.</template>
        <template v-else>
          Nenhuma regra no banco ainda. Crie uma acima ou rode o SQL
          <span class="font-mono text-cyan-300/90">manager_blockroupa_rules</span>
          se a tabela não existir.
        </template>
      </div>
      <ul v-else class="space-y-1.5">
        <li
          v-for="row in filteredList"
          :key="row.id"
          class="rounded-lg px-2 py-1.5 text-[10px]"
          style="background: rgba(86,196,242,0.08); border: 1px solid rgba(86,196,242,0.2);"
        >
          <template v-if="editingId !== row.id">
            <div class="flex flex-wrap items-center justify-between gap-2">
              <div class="min-w-0 flex-1">
                <div class="flex flex-wrap items-baseline gap-x-2 gap-y-0.5">
                  <span class="font-bold text-cyan-400">#{{ row.id }}</span>
                  <span v-if="rowDisplayLabel(row)" class="font-semibold text-cyan-50">{{ rowDisplayLabel(row) }}</span>
                  <span class="font-medium text-white">{{ row.gender }} · {{ row.slot }}</span>
                  <span class="font-mono text-gray-300">draw {{ row.drawable }}</span>
                  <span
                    class="rounded px-1 py-0.5 text-[9px]"
                    :style="
                      rowEnabled(row)
                        ? 'background: rgba(34,197,94,0.15); color: #86efac;'
                        : 'background: rgba(239,68,68,0.12); color: #fca5a5;'
                    "
                  >
                    {{ rowEnabled(row) ? 'ativo' : 'off' }}
                  </span>
                </div>
                <div class="mt-0.5 font-mono text-[9px] text-gray-400">
                  <template v-if="row.permission">grp: {{ row.permission }}</template>
                  <template v-if="formatIdsField(row.ids)">
                    <template v-if="row.permission"> · </template>
                    ids: {{ formatIdsField(row.ids) }}
                  </template>
                </div>
              </div>
              <div class="flex flex-shrink-0 items-center gap-1">
                <BaseButton variant="outline" size="sm" @click="startEdit(row)">Editar</BaseButton>
                <BaseButton
                  variant="danger"
                  size="sm"
                  :disabled="deletingId === row.id"
                  @click="deleteRule(row)"
                >
                  {{ deletingId === row.id ? '...' : 'Excluir' }}
                </BaseButton>
              </div>
            </div>
          </template>
          <template v-else>
            <div class="text-[10px] font-bold text-white">Editar #{{ row.id }}</div>
            <div class="mt-2 grid grid-cols-2 gap-2">
              <BaseSelect v-model="editGender" label="Gênero" :options="genderOptions" />
              <BaseSelect v-model="editSlot" label="Slot" :options="slotOptions" />
              <BaseInput
                v-model="editDisplayName"
                label="Nome na lista (opcional)"
                placeholder="Opcional"
                class="col-span-2"
              />
              <BaseInput v-model="editDrawable" label="Drawable" type="number" :min="0" />
              <BaseInput v-model="editPermission" label="Grupo" placeholder="Opcional" />
            </div>
            <div class="mt-2 flex flex-col gap-0.5">
              <label class="text-[10px] font-medium uppercase tracking-wide text-gray-400">Passports permitidos</label>
              <div class="flex flex-wrap items-stretch gap-2">
                <div class="min-w-0 flex-1">
                  <BaseInput
                    v-model="editIdDraft"
                    placeholder="Passport para adicionar"
                    @keydown.enter.prevent="addEditPassport"
                  />
                </div>
                <BaseButton variant="outline" size="sm" class="flex-shrink-0 self-end" @click="addEditPassport">
                  Adicionar
                </BaseButton>
              </div>
              <div
                v-if="editPassportList.length === 0"
                class="mt-1 rounded-lg px-2 py-1.5 text-[10px] text-gray-500"
                style="background: rgba(0,0,0,0.25); border: 1px dashed rgba(86,196,242,0.2);"
              >
                Lista vazia — sem passports; use só grupo ou adicione IDs para exceções.
              </div>
              <div v-else class="mt-1.5 flex flex-wrap gap-1.5">
                <span
                  v-for="pid in editPassportList"
                  :key="'e-' + pid"
                  class="inline-flex items-center gap-1 rounded-md px-2 py-0.5 font-mono text-[10px] font-medium text-white"
                  style="background: rgba(86,196,242,0.2); border: 1px solid rgba(86,196,242,0.35);"
                >
                  {{ pid }}
                  <button
                    type="button"
                    class="flex h-4 w-4 items-center justify-center rounded text-red-300 transition-colors hover:bg-red-500/25 hover:text-red-200"
                    title="Remover"
                    aria-label="Remover passport"
                    @click="removeEditPassport(pid)"
                  >
                    ×
                  </button>
                </span>
              </div>
            </div>
            <div class="mt-2 flex flex-wrap items-center justify-between gap-2">
              <BaseToggle v-model="editEnabled" label="Ativo" />
              <div class="flex gap-1">
                <BaseButton variant="ghost" size="sm" @click="cancelEdit">Cancelar</BaseButton>
                <BaseButton variant="default" size="sm" @click="doSaveEdit">Salvar</BaseButton>
              </div>
            </div>
          </template>
        </li>
      </ul>
      </div>
    </div>
  </div>
</template>

<style scoped>
.manage-list-scroll {
  scrollbar-width: thin;
  scrollbar-color: rgba(86, 196, 242, 0.5) rgba(15, 20, 30, 0.4);
}
.manage-list-scroll::-webkit-scrollbar {
  width: 6px;
}
.manage-list-scroll::-webkit-scrollbar-track {
  background: rgba(15, 20, 30, 0.4);
  border-radius: 3px;
}
.manage-list-scroll::-webkit-scrollbar-thumb {
  background: rgba(86, 196, 242, 0.5);
  border-radius: 3px;
}
.manage-list-scroll::-webkit-scrollbar-thumb:hover {
  background: rgba(86, 196, 242, 0.7);
}
</style>

<script setup lang="ts">
import { ref, computed, watch, onMounted, onUnmounted } from 'vue'
import { useNui } from './composables/useNui'

interface RecipeItem {
  index: string
  imageIndex?: string
  name: string
  amount: number
}

interface Recipe {
  id: number
  key: string
  index: string
  name: string
  description?: string
  time: number
  weight: number
  type: string
  recipeItems?: RecipeItem[]
}

interface InventoryItem {
  index: string
  amount: number
}

interface ReadyItem {
  key: string
  index: string
  name: string
  amount: number
}

interface ActiveCraft {
  slot: number
  key: string
  name: string
  index: string
  amount: number
  totalTime: number
  timeRemaining: number
}

interface SlotState {
  slot: number
  key: string
  name: string
  index: string
  amount: number
  totalTime: number
  timeRemaining: number
  progressPercent: number
  interval: ReturnType<typeof setInterval> | null
}

const DRUG_BENCH_MODES = [
  'Droga01', 'Droga02', 'Droga03', 'Droga04', 'Droga05', 'Droga06',
  'Droga07', 'Droga08', 'Droga09', 'Droga10', 'Hpi01', 'Hpi02', 'BancadaDrogas'
]

const IMG_BASE = 'http://images.soulrpgg.com.br/soulimages/newImages/'
const { post, closeNUI } = useNui()

const isBrowserPreview = typeof window !== 'undefined' && typeof window.GetParentResourceName !== 'function'
const MOCK_RECIPES: Recipe[] = [
  {
    id: 1,
    key: 'mock_1',
    index: 'bread',
    name: 'Pão',
    description: 'Pão fresco.',
    time: 5,
    weight: 0.2,
    type: 'comida',
    recipeItems: [
      { index: 'wheat', name: 'Trigo', amount: 2 },
      { index: 'water', name: 'Água', amount: 1 },
    ],
  },
  {
    id: 2,
    key: 'mock_2',
    index: 'bandage',
    name: 'Bandagem',
    description: 'Cura ferimentos leves.',
    time: 10,
    weight: 0.1,
    type: 'medicamento',
    recipeItems: [
      { index: 'cloth', name: 'Tecido', amount: 1 },
      { index: 'alcohol', name: 'Álcool', amount: 1 },
    ],
  },
  {
    id: 3,
    key: 'mock_3',
    index: 'lockpick',
    name: 'Lockpick',
    description: 'Item de lockpick.',
    time: 15,
    weight: 0.05,
    type: 'ferramenta',
  },
]

const visible = ref(false)
const displayVisible = ref(false)
const panelLeaving = ref(false)
const panelEntered = ref(false)
const currentRecipes = ref<Recipe[]>([])
const currentMode = ref<string | null>(null)
const playerInventory = ref<InventoryItem[]>([])
const currentItem = ref<Recipe | null>(null)
const amount = ref(1)
const readyItems = ref<ReadyItem[]>([])
const showCollectModal = ref(false)
const collectItem = ref<ReadyItem | null>(null)
const modalAmount = ref(1)

const activeSlots = ref<SlotState[]>([])
const maxSlots = ref(1)
const maxSlotsLimit = ref(5)
const showBuySlotModal = ref(false)
const slotCost = ref(5000000)
const productionSlotsEnabled = ref(true)

const timeUpgradeLevel = ref(0)
const timeUpgradeCost = ref(10000000)
const maxTimeUpgrades = ref(3)
const timeReductionPer = ref(2)
const timeUpgradeEnabled = ref(true)
const showBuyTimeUpgradeModal = ref(false)

const isDrugBench = computed(() => currentMode.value && DRUG_BENCH_MODES.includes(currentMode.value))
const amountMax = computed(() => (isDrugBench.value ? 300 : 999))
const slideClass = computed(() =>
  panelLeaving.value ? 'slide-panel-leave-to' : panelEntered.value ? 'slide-panel-enter-to' : 'slide-panel-enter-from'
)

const hasAllIngredients = computed(() => {
  const item = currentItem.value
  if (!item?.recipeItems?.length) return true
  const need = amount.value
  for (const ing of item.recipeItems) {
    const idx = ing.index.toLowerCase()
    const owned = playerInventory.value.find((i) => i.index === idx)
    const have = owned ? owned.amount : 0
    if (have < ing.amount * need) return false
  }
  return true
})

const slotsAreFull = computed(() => {
  if (!productionSlotsEnabled.value) return activeSlots.value.length > 0
  return activeSlots.value.length >= maxSlots.value
})
const canCraft = computed(
  () => currentItem.value && hasAllIngredients.value && !slotsAreFull.value
)

// Redução total de tempo por item com base nos upgrades comprados
const currentTimeReduction = computed(() =>
  timeUpgradeEnabled.value ? timeUpgradeLevel.value * timeReductionPer.value : 0
)

function effectiveItemTime(baseTime: number): number {
  return Math.max(baseTime - currentTimeReduction.value, 0.01)
}

const estimatedTime = computed(() => {
  const item = currentItem.value
  if (!item) return '00:00'
  return formatTime(effectiveItemTime(item.time) * amount.value)
})

function formatTime(seconds: number): string {
  const m = Math.floor(seconds / 60)
  const s = Math.floor(seconds % 60)
  return `${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`
}

function imgUrl(index: string | undefined) {
  const id = (index && String(index).trim()) || ''
  return id ? `${IMG_BASE}${id}.png` : 'https://via.placeholder.com/48'
}

async function loadOwned() {
  const inv = await post<InventoryItem[]>('Owned')
  playerInventory.value = inv ?? []
}

async function loadReadyItems() {
  if (!currentMode.value) return
  const items = await post<ReadyItem[]>('GetTableItems', { mode: currentMode.value })
  readyItems.value = items ?? []
}

function ownedForIndex(index: string): number {
  const idx = index.toLowerCase()
  const o = playerInventory.value.find((i) => i.index === idx)
  return o ? o.amount : 0
}

function selectItem(recipe: Recipe) {
  if (currentItem.value?.key === recipe.key) return
  currentItem.value = recipe
  amount.value = 1
}

function setAmount(v: number) {
  const n = Math.max(1, Math.min(amountMax.value, v))
  amount.value = n
}

function clearAllSlotIntervals() {
  for (const s of activeSlots.value) {
    if (s.interval) clearInterval(s.interval)
  }
}

function startSlotProgress(slotIndex: number, key: string, name: string, index: string, amount: number, durationSeconds: number) {
  activeSlots.value = activeSlots.value.filter((s) => s.slot !== slotIndex)
  const slotState: SlotState = {
    slot: slotIndex, key, name, index, amount,
    totalTime: durationSeconds, timeRemaining: durationSeconds,
    progressPercent: 0, interval: null
  }
  activeSlots.value.push(slotState)
  activeSlots.value.sort((a, b) => a.slot - b.slot)

  const slot = activeSlots.value.find((s) => s.slot === slotIndex)!
  let elapsed = 0
  slot.interval = setInterval(() => {
    elapsed += 1
    slot.timeRemaining = Math.max(0, durationSeconds - elapsed)
    slot.progressPercent = (elapsed / durationSeconds) * 100
    if (elapsed >= durationSeconds) {
      clearInterval(slot.interval!)
      slot.interval = null
      slot.progressPercent = 100
      loadOwned()
      loadReadyItems()
    }
  }, 1000)
}

function restoreSlot(active: ActiveCraft) {
  const total = active.totalTime
  const remaining = active.timeRemaining
  const elapsed = total - remaining
  activeSlots.value = activeSlots.value.filter((s) => s.slot !== active.slot)
  const slotState: SlotState = {
    slot: active.slot, key: active.key, name: active.name, index: active.index,
    amount: active.amount, totalTime: total, timeRemaining: remaining,
    progressPercent: (elapsed / total) * 100, interval: null
  }
  activeSlots.value.push(slotState)
  activeSlots.value.sort((a, b) => a.slot - b.slot)

  const slot = activeSlots.value.find((s) => s.slot === active.slot)!
  slot.interval = setInterval(() => {
    slot.timeRemaining -= 1
    slot.progressPercent = 100 - (slot.timeRemaining / total) * 100
    if (slot.timeRemaining <= 0) {
      clearInterval(slot.interval!)
      slot.interval = null
      slot.progressPercent = 100
      loadOwned()
      loadReadyItems()
    }
  }, 1000)
}

function removeSlot(slotIndex: number) {
  const slot = activeSlots.value.find((s) => s.slot === slotIndex)
  if (slot?.interval) clearInterval(slot.interval)
  activeSlots.value = activeSlots.value.filter((s) => s.slot !== slotIndex)
}

async function doCraft() {
  const item = currentItem.value
  if (!item || !canCraft.value) return
  let craftAmount = amount.value
  if (isDrugBench.value && craftAmount > 300) {
    await post('ShowNotification', {
      type: 'negado',
      message: 'Você não pode produzir mais de 300 itens por vez na bancada de drogas.',
      time: 5000,
    })
    craftAmount = 300
    amount.value = 300
    return
  }
  const totalTime = effectiveItemTime(item.time) * craftAmount
  const usedSlots = new Set(activeSlots.value.map((s) => s.slot))
  let nextSlot = 1
  for (let i = 1; i <= maxSlots.value; i++) {
    if (!usedSlots.has(i)) { nextSlot = i; break }
  }
  await post('Crafting', {
    id: item.id,
    key: item.key,
    amount: craftAmount,
    time: item.time,
  })
  startSlotProgress(nextSlot, item.key, item.name, item.index ?? item.key, craftAmount, totalTime)
}

async function doBuySlot() {
  if (!currentMode.value || !productionSlotsEnabled.value) return
  const ok = await post<boolean>('BuyProductionSlot', { mode: currentMode.value })
  if (ok) {
    maxSlots.value += 1
  }
  showBuySlotModal.value = false
}

async function doBuyTimeUpgrade() {
  if (!currentMode.value || !timeUpgradeEnabled.value) return
  const ok = await post<boolean>('BuyTimeUpgrade', { mode: currentMode.value })
  if (ok) {
    timeUpgradeLevel.value += 1
    const info = await post<{ upgradeLevel: number; maxUpgrades: number; cost: number; reductionPer: number; enabled: boolean }>('GetOrgTimeUpgrades', { mode: currentMode.value })
    if (info) {
      timeUpgradeLevel.value = info.upgradeLevel ?? timeUpgradeLevel.value
      timeUpgradeCost.value  = info.cost ?? timeUpgradeCost.value
      maxTimeUpgrades.value  = info.maxUpgrades ?? maxTimeUpgrades.value
      timeReductionPer.value = info.reductionPer ?? 2
    }
  }
  showBuyTimeUpgradeModal.value = false
}

function openCollectModal(item: ReadyItem) {
  collectItem.value = item
  modalAmount.value = 1
  showCollectModal.value = true
}

function closeCollectModal() {
  showCollectModal.value = false
  collectItem.value = null
}

function setModalAmount(v: number) {
  const max = collectItem.value?.amount ?? 1
  modalAmount.value = Math.max(1, Math.min(max, v))
}

async function confirmCollect() {
  const item = collectItem.value
  if (!item) return
  const amt = Math.max(1, Math.min(item.amount, modalAmount.value))
  const ok = await post<boolean>('CollectItem', {
    mode: currentMode.value,
    itemKey: item.key,
    amount: amt,
  })
  if (ok) {
    closeCollectModal()
    await loadReadyItems()
    await loadOwned()
  } else {
    await post('ShowNotification', { type: 'negado', message: 'Quantidade inválida.', time: 3000 })
  }
}

function handleClose() {
  visible.value = false
  closeNUI()
}

function onKeyDown(e: KeyboardEvent) {
  if (e.key !== 'Escape') return
  if (showCollectModal.value) {
    closeCollectModal()
  } else if (visible.value) {
    handleClose()
  }
}

watch(visible, (v) => {
  if (v) {
    displayVisible.value = true
    panelLeaving.value = false
    requestAnimationFrame(() => {
      panelEntered.value = true
    })
  } else {
    panelLeaving.value = true
    setTimeout(() => {
      displayVisible.value = false
      panelEntered.value = false
    }, 300)
  }
})

onMounted(() => {
  window.addEventListener('message', (event: MessageEvent) => {
    const { action, data, mode, activeCraftData, slot } = event.data ?? {}
    if (action === 'OpenCraft') {
      visible.value = true
      currentRecipes.value = data ?? []
      currentMode.value = mode ?? null
      currentItem.value = null
      amount.value = 1
      productionSlotsEnabled.value = event.data?.productionSlotsEnabled !== false
      clearAllSlotIntervals()
      activeSlots.value = []
      loadOwned().then(() => {})
      loadReadyItems().then(() => {})
      if (activeCraftData) {
        maxSlots.value = activeCraftData.maxSlots ?? 1
        const slots: ActiveCraft[] = activeCraftData.slots ?? []
        if (slots.length > 0) {
          setTimeout(() => {
            for (const ac of slots) {
              if (ac.timeRemaining > 0) restoreSlot(ac)
            }
          }, 50)
        }
      }
      post<{ maxSlots: number; cost: number; slotsEnabled?: boolean; maxSlotsLimit?: number }>('GetOrgSlots', { mode }).then((info) => {
        if (info) {
          maxSlots.value = info.maxSlots ?? 1
          slotCost.value = info.cost ?? 5000000
          maxSlotsLimit.value = info.maxSlotsLimit ?? 5
          if (typeof info.slotsEnabled === 'boolean') productionSlotsEnabled.value = info.slotsEnabled
        }
      })
      post<{ upgradeLevel: number; maxUpgrades: number; cost: number; reductionPer: number; enabled: boolean }>('GetOrgTimeUpgrades', { mode }).then((info) => {
        if (info) {
          timeUpgradeLevel.value = info.upgradeLevel ?? 0
          maxTimeUpgrades.value  = info.maxUpgrades ?? 3
          timeUpgradeCost.value  = info.cost ?? 10000000
          timeReductionPer.value = info.reductionPer ?? 2
          timeUpgradeEnabled.value = info.enabled !== false
        }
      })
    } else if (action === 'UpdateTable') {
      loadReadyItems()
    } else if (action === 'SlotFinished') {
      removeSlot(slot)
      loadReadyItems()
      loadOwned()
    } else if (action === 'ForceClosed') {
      visible.value = false
      clearAllSlotIntervals()
      activeSlots.value = []
    }
  })
  document.addEventListener('keydown', onKeyDown)

  if (isBrowserPreview) {
    document.body.style.background =
      'radial-gradient(ellipse at 85% 100%, rgba(20, 129, 165, 0.25) 0%, transparent 60%), linear-gradient(90deg, rgba(0, 0, 0, 0.88) 0%, rgba(0, 0, 0, 0.88) 100%)'
    setTimeout(() => {
      window.dispatchEvent(
        new MessageEvent('message', {
          data: {
            action: 'OpenCraft',
            data: MOCK_RECIPES,
            mode: 'crafting',
          },
        })
      )
    }, 100)
  }
})

onUnmounted(() => {
  document.removeEventListener('keydown', onKeyDown)
  clearAllSlotIntervals()
})
</script>

<template>
  <div
    v-if="displayVisible"
    :class="['slide-panel font-geist flex min-h-screen items-center justify-center', slideClass]"
    style="background: transparent"
  >
      <div
        class="relative flex h-[650px] w-[900px] flex-col overflow-hidden rounded-[32px] p-6 font-geist"
        style="
          background: radial-gradient(ellipse at 85% 100%, rgba(20, 129, 165, 0.25) 0%, transparent 60%), linear-gradient(90deg, rgba(0, 0, 0, 0.88) 0%, rgba(0, 0, 0, 0.88) 100%);
          border: 2px solid #1481a5;
          box-shadow: 0 25px 60px rgba(0, 0, 0, 0.6), inset 0 1px 2px rgba(20, 129, 165, 0.15);
        "
      >
        <div
          class="absolute left-0 top-0 h-32 w-32 opacity-20"
          style="background: radial-gradient(circle at top left, rgba(20, 129, 165, 0.4) 0%, transparent 70%)"
        />
        <div
          class="absolute bottom-0 right-0 h-32 w-32 opacity-20"
          style="background: radial-gradient(circle at bottom right, rgba(20, 129, 165, 0.4) 0%, transparent 70%)"
        />

        <div class="relative z-10 mb-4 flex items-center justify-between gap-3">
          <h2
            class="shrink-0 text-sm font-semibold tracking-wide text-white"
            style="border-bottom: 1px solid rgba(20, 129, 165, 0.2); padding-bottom: 8px"
          >
            Itens disponíveis
          </h2>
          <div class="flex flex-1 items-center justify-center gap-3 flex-wrap">
            <!-- Slots de produção paralela -->
            <div v-if="productionSlotsEnabled" class="flex items-center gap-1.5">
              <span class="text-[10px] text-gray-500 shrink-0">Slots:</span>
              <div
                v-for="i in maxSlotsLimit"
                :key="i"
                class="h-6 w-6 rounded border flex-shrink-0 flex items-center justify-center text-[10px]"
                :style="{
                  background: i === 1
                    ? 'rgba(255,255,255,0.07)'
                    : i <= maxSlots
                      ? 'rgba(20,129,165,0.5)'
                      : 'rgba(255,255,255,0.05)',
                  borderColor: i === 1
                    ? 'rgba(255,255,255,0.25)'
                    : i <= maxSlots
                      ? '#1481a5'
                      : 'rgba(255,255,255,0.15)',
                  color: i === 1
                    ? 'rgba(255,255,255,0.45)'
                    : i <= maxSlots
                      ? '#7dd3fc'
                      : 'rgba(255,255,255,0.2)'
                }"
                :title="i === 1 ? 'Slot padrão (gratuito)' : i <= maxSlots ? (activeSlots.some(s => s.slot === i) ? `Slot ${i} em uso` : `Slot ${i} disponível`) : `Slot ${i} não comprado`"
              >📦</div>
              <button
                v-if="maxSlots < maxSlotsLimit"
                type="button"
                class="ml-1 flex h-5 w-5 flex-shrink-0 items-center justify-center rounded border border-[#1481a5]/40 text-[#1481a5] hover:bg-[#1481a5]/20 text-xs font-bold"
                :title="`Comprar slot ${maxSlots + 1} de produção (R$ ${slotCost.toLocaleString('pt-BR')})`"
                @click="showBuySlotModal = true"
              >+</button>
              <span v-else class="text-[10px] text-[#1481a5]/60 ml-0.5">MAX</span>
            </div>

            <!-- Upgrades de velocidade -->
            <div v-if="timeUpgradeEnabled" class="flex items-center gap-1.5">
              <span class="text-[10px] text-gray-500 shrink-0">Vel:</span>
              <div
                v-for="i in maxTimeUpgrades"
                :key="i"
                class="h-6 w-6 rounded border flex-shrink-0 flex items-center justify-center text-[10px]"
                :style="{
                  background: i <= timeUpgradeLevel ? 'rgba(20,129,165,0.5)' : 'rgba(255,255,255,0.05)',
                  borderColor: i <= timeUpgradeLevel ? '#1481a5' : 'rgba(255,255,255,0.15)',
                  color: i <= timeUpgradeLevel ? '#7dd3fc' : 'rgba(255,255,255,0.2)'
                }"
                :title="i <= timeUpgradeLevel ? `Upgrade ${i} ativo (-${(i * timeReductionPer).toFixed(2)}s/item)` : `Upgrade ${i} não comprado`"
              >⚡</div>
              <button
                v-if="timeUpgradeLevel < maxTimeUpgrades"
                type="button"
                class="ml-1 flex h-5 w-5 flex-shrink-0 items-center justify-center rounded border border-[#1481a5]/40 text-[#1481a5] hover:bg-[#1481a5]/20 text-[10px] font-bold"
                :title="`Comprar upgrade de velocidade ${timeUpgradeLevel + 1} (R$ ${timeUpgradeCost.toLocaleString('pt-BR')})`"
                @click="showBuyTimeUpgradeModal = true"
              >⚡</button>
              <span v-else class="text-[10px] text-[#1481a5]/60 ml-0.5">MAX</span>
            </div>
          </div>
          <div class="shrink-0 text-[10px] text-gray-500">
            <kbd
              class="rounded-lg border border-[#1481a5]/50 bg-black/30 px-2 py-0.5 font-mono text-[#1481a5]"
            >ESC</kbd>
            <span class="ml-2">Fechar</span>
          </div>
        </div>

        <div class="relative z-10 flex flex-1 min-h-0 gap-5">
          <div class="flex w-[42%] flex-col border-r border-white/10 px-1 pr-3 py-0.5">
            <div
              :class="['scrollbar-invisible grid flex-1 grid-cols-2 content-start gap-x-1.5 gap-y-1.5 overflow-y-auto overflow-x-visible', { 'pointer-events-none opacity-60': slotsAreFull }]"
            >
              <button
                v-for="recipe in currentRecipes"
                :key="recipe.key"
                type="button"
                class="flex min-w-0 aspect-[3/4] w-full flex-shrink-0 flex-col items-center justify-center rounded-lg border px-2.5 py-2.5 transition-all duration-200 border-[rgba(20,129,165,0.4)]"
                :class="currentItem?.key === recipe.key ? 'bg-[rgba(20,129,165,0.2)]' : 'bg-white/[0.04] hover:bg-[rgba(20,129,165,0.1)]'"
                @click="selectItem(recipe)"
              >
                <div class="mb-2 flex h-16 w-16 flex-shrink-0 items-center justify-center overflow-hidden">
                  <img
                    :src="imgUrl(recipe.index ?? recipe.key)"
                    :alt="recipe.name"
                    class="h-14 w-14 object-contain"
                    @error="($event.target as HTMLImageElement).src = 'https://via.placeholder.com/48'"
                  />
                </div>
                <span class="line-clamp-2 min-h-[2.25em] w-full overflow-hidden text-ellipsis text-center text-xs leading-tight text-gray-300">
                  {{ recipe.name }}
                </span>
                <span class="mt-1 shrink-0 text-xs text-[#1481a5]/90">{{ formatTime(effectiveItemTime(recipe.time)) }}</span>
              </button>
            </div>
          </div>

          <div class="flex min-w-0 flex-1 flex-col overflow-hidden pl-8">
            <div v-if="activeSlots.length > 0" class="mb-2 flex shrink-0 flex-col gap-1.5">
              <div class="flex items-center gap-2 border-b border-[#1481a5]/20 pb-1">
                <span class="text-[10px] font-semibold uppercase tracking-wider text-[#1481a5]/90">Em produção</span>
                <span class="h-px flex-1" style="background: linear-gradient(90deg, rgba(20, 129, 165, 0.2), transparent)"></span>
              </div>
              <div
                v-for="s in activeSlots"
                :key="s.slot"
                class="flex flex-col gap-0.5 rounded-lg px-2 py-1.5"
                style="background: rgba(20, 129, 165, 0.08); border: 1px solid rgba(20, 129, 165, 0.2)"
              >
                <div class="flex items-center gap-2">
                  <img
                    :src="imgUrl(s.index)"
                    class="h-5 w-5 object-contain flex-shrink-0"
                    @error="($event.target as HTMLImageElement).src = 'https://via.placeholder.com/20'"
                  />
                  <span class="text-[10px] text-[#1481a5] font-semibold flex-1 truncate">
                    <template v-if="productionSlotsEnabled">Slot {{ s.slot }} — </template>{{ s.name }} ×{{ s.amount }}
                  </span>
                  <span class="text-[10px] text-gray-400 flex-shrink-0">{{ formatTime(s.timeRemaining) }}</span>
                </div>
                <div class="h-1 w-full overflow-hidden rounded-full" style="background: rgba(255,255,255,0.08)">
                  <div
                    class="h-full rounded-full bg-[#1481a5] transition-all duration-300"
                    :style="{ width: `${s.progressPercent}%` }"
                  />
                </div>
              </div>
              <p v-if="productionSlotsEnabled && slotsAreFull" class="text-center text-[10px] text-amber-400/80">
                Todos os slots em uso. Aguarde ou compre mais slots.
              </p>
            </div>

            <Transition name="view-fade" mode="out-in">
              <div v-if="currentItem" key="detail" class="flex min-h-0 flex-1 flex-col overflow-hidden pt-2">
                <!-- Área rolável: só cabeçalho + requisitos -->
                <div class="min-h-0 flex-1 overflow-y-auto overflow-x-hidden scrollbar-invisible pr-1">
                  <div class="flex flex-col gap-4">
                    <div
                      class="flex items-center gap-4 border-b border-white/10 pb-4"
                    >
                      <img
                        :src="imgUrl(currentItem.index ?? currentItem.key)"
                        :alt="currentItem.name"
                        class="h-24 w-24 flex-shrink-0 object-contain"
                        @error="($event.target as HTMLImageElement).src = 'https://via.placeholder.com/100'"
                      />
                      <div class="min-w-0 flex-1">
                        <h3 class="text-lg font-bold text-[#1481a5]">{{ currentItem.name }}</h3>
                        <p class="mt-1 text-xs text-gray-400">{{ currentItem.description || 'Item fabricável.' }}</p>
                        <p class="mt-1 text-[10px] text-gray-500">
                          Peso: {{ currentItem.weight.toFixed(2) }} | Tipo: {{ currentItem.type }}
                        </p>
                        <p class="mt-1 text-[10px] text-[#1481a5]">
                          Tempo estimado: {{ estimatedTime }}
                        </p>
                      </div>
                    </div>

                    <div class="flex flex-col gap-2">
                      <div class="flex items-center gap-2 border-b border-[#1481a5]/20 pb-1.5">
                        <span class="text-[10px] font-semibold uppercase tracking-wider text-[#1481a5]/90">Requisitos</span>
                        <span class="h-px flex-1" style="background: linear-gradient(90deg, rgba(20, 129, 165, 0.2), transparent)"></span>
                      </div>
                      <div
                        v-if="currentItem.recipeItems?.length"
                        class="scrollbar-invisible flex max-h-[200px] min-h-[80px] flex-col gap-0 overflow-y-auto overflow-x-visible rounded-lg pr-1"
                        style="background: rgba(0, 0, 0, 0.25); border: 1px solid rgba(20, 129, 165, 0.12)"
                      >
                        <div
                          v-for="(ing, i) in currentItem.recipeItems"
                          :key="i"
                          class="flex items-center gap-3 border-b border-white/5 px-3 py-2 last:border-b-0"
                          :class="ownedForIndex(ing.index) >= ing.amount * amount ? '' : 'bg-red-500/5'"
                        >
                          <div
                            class="flex h-9 w-9 flex-shrink-0 items-center justify-center overflow-hidden rounded-md"
                            style="background: rgba(20, 30, 50, 0.6); border: 1px solid rgba(20, 129, 165, 0.2)"
                          >
                            <img
                              :src="imgUrl(ing.imageIndex ?? ing.index)"
                              :alt="ing.name"
                              class="h-6 w-6 object-contain"
                              @error="($event.target as HTMLImageElement).src = 'https://via.placeholder.com/24'"
                            />
                          </div>
                          <div class="min-w-0 flex-1">
                            <div class="truncate text-xs font-medium text-white">{{ ing.name }}</div>
                            <div class="flex items-baseline gap-1.5 text-[10px]">
                              <span class="text-[#1481a5]/80">{{ ing.amount * amount }}x necessário</span>
                              <span class="text-white/40">·</span>
                              <span
                                :class="ownedForIndex(ing.index) >= ing.amount * amount ? 'text-emerald-400/90' : 'text-red-400/90'"
                              >
                                {{ ownedForIndex(ing.index) }} no inventário
                              </span>
                            </div>
                          </div>
                          <div
                            class="flex h-6 w-6 flex-shrink-0 items-center justify-center rounded-full text-[10px] font-bold"
                            :style="{
                              backgroundColor: ownedForIndex(ing.index) >= ing.amount * amount ? 'rgba(16, 185, 129, 0.25)' : 'rgba(239, 68, 68, 0.25)',
                              border: ownedForIndex(ing.index) >= ing.amount * amount ? '1px solid rgba(16, 185, 129, 0.5)' : '1px solid rgba(239, 68, 68, 0.5)',
                              color: ownedForIndex(ing.index) >= ing.amount * amount ? '#34d399' : '#f87171',
                            }"
                          >
                            {{ ownedForIndex(ing.index) >= ing.amount * amount ? '✓' : '✕' }}
                          </div>
                        </div>
                      </div>
                      <p v-else class="rounded-lg py-3 text-center text-[11px] text-gray-500" style="background: rgba(0, 0, 0, 0.2)">
                        Nenhum ingrediente necessário
                      </p>
                    </div>
                  </div>
                </div>

                <!-- Controles: sempre visíveis, sem scroll -->
                <div class="flex shrink-0 flex-col gap-3 pt-4 pb-2">
                  <div class="flex w-full items-center justify-center gap-2">
                    <div
                      class="flex min-w-[7.5rem] shrink-0 items-center rounded-lg"
                      style="background: rgba(20, 28, 40, 0.6); box-shadow: inset 0 0 0 1px rgba(20, 129, 165, 0.15)"
                    >
                      <button
                        type="button"
                        :disabled="slotsAreFull || amount <= 1"
                        class="flex h-9 w-9 flex-shrink-0 items-center justify-center text-base text-[#1481a5] transition-all hover:bg-[#1481a5]/20 disabled:opacity-40 disabled:hover:bg-transparent"
                        @click="setAmount(amount - 1)"
                      >
                        <span class="leading-none">−</span>
                      </button>
                    <input
                      v-model.number="amount"
                      type="number"
                      :min="1"
                      :max="amountMax"
                      class="w-11 flex-shrink-0 bg-transparent py-1.5 text-center text-sm font-semibold text-white outline-none [appearance:textfield] [&::-webkit-inner-spin-button]:appearance-none [&::-webkit-outer-spin-button]:appearance-none"
                      @keydown="(e: KeyboardEvent) => {
                        if ([8, 9, 27, 13, 46, 37, 38, 39, 40].includes(e.keyCode) ||
                            (e.keyCode === 65 && e.ctrlKey) ||
                            (e.keyCode === 67 && e.ctrlKey) ||
                            (e.keyCode === 86 && e.ctrlKey) ||
                            (e.keyCode === 88 && e.ctrlKey) ||
                            (e.keyCode >= 48 && e.keyCode <= 57) ||
                            (e.keyCode >= 96 && e.keyCode <= 105)) {
                          return
                        }
                        e.preventDefault()
                      }"
                      @blur="setAmount(amount)"
                    />
                      <button
                        type="button"
                        :disabled="slotsAreFull || amount >= amountMax"
                        class="flex h-9 w-9 flex-shrink-0 items-center justify-center text-base text-[#1481a5] transition-all hover:bg-[#1481a5]/20 disabled:opacity-40 disabled:hover:bg-transparent"
                        @click="setAmount(amount + 1)"
                      >
                        <span class="leading-none">+</span>
                      </button>
                    </div>
                    <button
                      type="button"
                      :disabled="!canCraft"
                      class="flex h-9 w-9 flex-shrink-0 items-center justify-center rounded-lg border text-white transition-all disabled:cursor-not-allowed disabled:opacity-50"
                      :class="canCraft ? 'border-[rgba(20,129,165,0.4)] bg-[#1481a5]/40 hover:bg-[#1481a5]/55 shadow-[0_0_20px_rgba(20,129,165,0.25)]' : 'border-white/10 bg-white/5'"
                      title="Criar"
                      @click="doCraft"
                    >
                      <svg class="h-4 w-4" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">
                        <path d="M8 5v14l11-7L8 5z" />
                      </svg>
                    </button>
                  </div>
                </div>
              </div>
              <div v-else key="empty" class="flex flex-1 items-center justify-center text-sm text-gray-500">
                Selecione um item para fabricar
              </div>
            </Transition>
          </div>

          <div
            v-if="readyItems.length > 0"
            class="flex w-[20%] min-w-[180px] flex-shrink-0 flex-col border-l border-white/10 pl-4"
          >
            <h2
              class="mb-2 text-xs font-semibold uppercase tracking-wide text-[#1481a5]"
              style="border-bottom: 1px solid rgba(20, 129, 165, 0.2); padding-bottom: 8px"
            >
              Itens prontos
            </h2>
            <p class="mb-2 text-center text-[10px] text-gray-500">Colete os itens fabricados</p>
            <div class="custom-scrollbar flex flex-1 flex-col gap-2 overflow-y-auto">
              <div
                v-for="item in readyItems"
                :key="item.key"
                class="flex items-center gap-2 rounded-lg px-2 py-1.5"
                style="
                  backgroundColor: rgba(76, 175, 80, 0.15);
                  border: 1px solid rgba(76, 175, 80, 0.3);
                "
              >
                <img
                  :src="imgUrl(item.index ?? item.key)"
                  :alt="item.name"
                  class="h-9 w-9 flex-shrink-0 object-contain"
                  @error="($event.target as HTMLImageElement).src = 'https://via.placeholder.com/36'"
                />
                <div class="min-w-0 flex-1">
                  <div class="truncate text-xs font-medium text-green-400">{{ item.name }}</div>
                  <div class="text-[10px] text-gray-400">{{ item.amount }}x</div>
                </div>
                <button
                  type="button"
                  class="flex-shrink-0 rounded px-2 py-1 text-[10px] font-bold text-white transition-colors hover:opacity-90"
                  style="backgroundColor: #4caf50"
                  @click="openCollectModal(item)"
                >
                  COLETAR
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>
  </div>

  <Teleport to="body">
    <Transition name="modal">
      <div
        v-if="showCollectModal && collectItem"
        class="fixed inset-0 z-50 flex items-center justify-center font-geist"
        style="background: rgba(0, 0, 0, 0.75)"
        @click.self="closeCollectModal"
      >
        <div
          class="relative flex w-full max-w-md flex-col gap-4 overflow-hidden rounded-[32px] p-6"
          style="
            background: radial-gradient(ellipse at 85% 100%, rgba(20, 129, 165, 0.25) 0%, transparent 60%), linear-gradient(90deg, rgba(0, 0, 0, 0.88) 0%, rgba(0, 0, 0, 0.88) 100%);
            border: 2px solid #1481a5;
            box-shadow: 0 25px 60px rgba(0, 0, 0, 0.6), inset 0 1px 2px rgba(20, 129, 165, 0.15);
          "
          @click.stop
        >
          <div
            class="absolute left-0 top-0 h-24 w-24 opacity-20"
            style="background: radial-gradient(circle at top left, rgba(20, 129, 165, 0.4) 0%, transparent 70%)"
          />
          <div
            class="absolute bottom-0 right-0 h-24 w-24 opacity-20"
            style="background: radial-gradient(circle at bottom right, rgba(20, 129, 165, 0.4) 0%, transparent 70%)"
          />
          <h3
            class="relative z-10 border-b border-white/10 pb-3 text-center text-base font-bold text-[#1481a5]"
            style="border-bottom-color: rgba(20, 129, 165, 0.2)"
          >
            Selecionar quantidade
          </h3>
          <div
            class="relative z-10 flex items-center gap-3 rounded-xl px-3 py-2.5"
            style="background: rgba(255, 255, 255, 0.05); border: 1px solid rgba(20, 129, 165, 0.12)"
          >
            <img
              :src="imgUrl(collectItem.index ?? collectItem.key)"
              :alt="collectItem.name"
              class="h-14 w-14 flex-shrink-0 object-contain"
              @error="($event.target as HTMLImageElement).src = 'https://via.placeholder.com/56'"
            />
            <div class="min-w-0 flex-1">
              <div class="font-medium text-[#1481a5]">{{ collectItem.name }}</div>
              <div class="text-xs text-gray-400">Disponível: <span class="font-bold text-[#1481a5]">{{ collectItem.amount }}</span></div>
            </div>
          </div>
          <div class="relative z-10 flex items-center justify-center gap-3">
            <button
              type="button"
              :disabled="modalAmount <= 1"
              class="flex h-10 w-10 flex-shrink-0 items-center justify-center rounded-lg text-xl font-bold text-white transition-colors hover:opacity-90 disabled:opacity-50"
              style="background: rgba(239, 68, 68, 0.2); border: 1px solid rgba(239, 68, 68, 0.4)"
              @click="setModalAmount(modalAmount - 1)"
            >
              −
            </button>
            <input
              v-model.number="modalAmount"
              type="number"
              :min="1"
              :max="collectItem.amount"
              class="w-20 border-b-2 border-[#1481a5] bg-transparent text-center text-lg font-bold text-white outline-none"
              style="border-bottom-color: #1481a5"
              @keydown="(e: KeyboardEvent) => {
                if ([8, 9, 27, 13, 46, 37, 38, 39, 40].includes(e.keyCode) ||
                    (e.keyCode === 65 && e.ctrlKey) ||
                    (e.keyCode === 67 && e.ctrlKey) ||
                    (e.keyCode === 86 && e.ctrlKey) ||
                    (e.keyCode === 88 && e.ctrlKey) ||
                    (e.keyCode >= 48 && e.keyCode <= 57) ||
                    (e.keyCode >= 96 && e.keyCode <= 105)) {
                  return
                }
                e.preventDefault()
              }"
              @blur="setModalAmount(modalAmount)"
            />
            <button
              type="button"
              :disabled="modalAmount >= collectItem.amount"
              class="flex h-10 w-10 flex-shrink-0 items-center justify-center rounded-lg text-xl font-bold text-[#1481a5] transition-colors hover:bg-[#1481a5]/20 disabled:opacity-50"
              style="border: 1px solid rgba(20, 129, 165, 0.4)"
              @click="setModalAmount(modalAmount + 1)"
            >
              +
            </button>
          </div>
          <div class="relative z-10 flex gap-2">
            <button
              type="button"
              class="flex-1 rounded-xl py-2.5 text-sm font-semibold text-white transition-colors hover:opacity-90"
              style="background: rgba(255, 255, 255, 0.08); border: 1px solid rgba(255, 255, 255, 0.1)"
              @click="closeCollectModal"
            >
              Cancelar
            </button>
            <button
              type="button"
              class="flex-1 rounded-xl py-2.5 text-sm font-bold text-white transition-colors hover:opacity-90"
              style="background: rgba(20, 129, 165, 0.5); border: 1px solid #1481a5; box-shadow: 0 0 16px rgba(20, 129, 165, 0.25)"
              @click="confirmCollect"
            >
              Confirmar
            </button>
          </div>
        </div>
      </div>
    </Transition>

    <!-- Buy Slot Modal -->
    <Transition name="modal">
      <div
        v-if="showBuySlotModal && productionSlotsEnabled"
        class="fixed inset-0 z-50 flex items-center justify-center font-geist"
        style="background: rgba(0, 0, 0, 0.75)"
        @click.self="showBuySlotModal = false"
      >
        <div
          class="relative flex w-full max-w-sm flex-col gap-4 overflow-hidden rounded-[32px] p-6"
          style="
            background: radial-gradient(ellipse at 85% 100%, rgba(20, 129, 165, 0.25) 0%, transparent 60%), linear-gradient(90deg, rgba(0, 0, 0, 0.88) 0%, rgba(0, 0, 0, 0.88) 100%);
            border: 2px solid #1481a5;
            box-shadow: 0 25px 60px rgba(0, 0, 0, 0.6);
          "
          @click.stop
        >
          <h3 class="relative z-10 border-b border-white/10 pb-3 text-center text-base font-bold text-[#1481a5]" style="border-bottom-color: rgba(20,129,165,0.2)">
            📦 Slot de Produção
          </h3>
          <div class="relative z-10 flex flex-col items-center gap-3">
            <div class="flex gap-2">
              <div
                v-for="i in maxSlotsLimit"
                :key="i"
                class="flex h-8 w-8 items-center justify-center rounded-lg border text-sm"
                :style="{
                  background: i === 1
                    ? 'rgba(255,255,255,0.07)'
                    : i <= maxSlots
                      ? 'rgba(20,129,165,0.5)'
                      : i === maxSlots + 1
                        ? 'rgba(20,129,165,0.15)'
                        : 'rgba(255,255,255,0.04)',
                  borderColor: i === 1
                    ? 'rgba(255,255,255,0.25)'
                    : i <= maxSlots
                      ? '#1481a5'
                      : i === maxSlots + 1
                        ? 'rgba(20,129,165,0.4)'
                        : 'rgba(255,255,255,0.1)',
                  color: i === 1
                    ? 'rgba(255,255,255,0.45)'
                    : i <= maxSlots
                      ? '#7dd3fc'
                      : i === maxSlots + 1
                        ? 'rgba(20,129,165,0.7)'
                        : 'rgba(255,255,255,0.15)'
                }"
              >📦</div>
            </div>
            <div class="text-center">
              <p class="text-sm text-white mb-1">Slots atuais: <span class="font-bold text-[#1481a5]">{{ maxSlots }}/{{ maxSlotsLimit }}</span></p>
              <p class="text-xs text-gray-400 mb-3">Libera um novo slot para toda a organização.<br>Cada slot permite produzir um item simultaneamente.</p>
              <p class="text-lg font-bold text-[#1481a5]">R$ {{ slotCost.toLocaleString('pt-BR') }}</p>
            </div>
          </div>
          <div class="relative z-10 flex gap-2">
            <button
              type="button"
              class="flex-1 rounded-xl py-2.5 text-sm font-semibold text-white transition-colors hover:opacity-90"
              style="background: rgba(255, 255, 255, 0.08); border: 1px solid rgba(255, 255, 255, 0.1)"
              @click="showBuySlotModal = false"
            >
              Cancelar
            </button>
            <button
              type="button"
              class="flex-1 rounded-xl py-2.5 text-sm font-bold text-white transition-colors hover:opacity-90"
              style="background: rgba(20, 129, 165, 0.5); border: 1px solid #1481a5; box-shadow: 0 0 16px rgba(20, 129, 165, 0.25)"
              @click="doBuySlot"
            >
              Confirmar
            </button>
          </div>
        </div>
      </div>
    </Transition>
    <!-- Buy Time Upgrade Modal -->
    <Transition name="modal">
      <div
        v-if="showBuyTimeUpgradeModal && timeUpgradeEnabled && timeUpgradeLevel < maxTimeUpgrades"
        class="fixed inset-0 z-50 flex items-center justify-center font-geist"
        style="background: rgba(0, 0, 0, 0.75)"
        @click.self="showBuyTimeUpgradeModal = false"
      >
        <div
          class="relative flex w-full max-w-sm flex-col gap-4 overflow-hidden rounded-[32px] p-6"
          style="
            background: radial-gradient(ellipse at 85% 100%, rgba(20,129,165,0.25) 0%, transparent 60%), linear-gradient(90deg, rgba(0,0,0,0.88) 0%, rgba(0,0,0,0.88) 100%);
            border: 2px solid #1481a5;
            box-shadow: 0 25px 60px rgba(0,0,0,0.6);
          "
          @click.stop
        >
          <div
            class="absolute left-0 top-0 h-24 w-24 opacity-20"
            style="background: radial-gradient(circle at top left, rgba(20,129,165,0.4) 0%, transparent 70%)"
          />
          <div
            class="absolute bottom-0 right-0 h-24 w-24 opacity-20"
            style="background: radial-gradient(circle at bottom right, rgba(20,129,165,0.4) 0%, transparent 70%)"
          />

          <h3 class="relative z-10 border-b border-white/10 pb-3 text-center text-base font-bold text-[#1481a5]" style="border-bottom-color: rgba(20,129,165,0.2)">
            ⚡ Upgrade de Velocidade
          </h3>

          <div class="relative z-10 flex flex-col items-center gap-3">
            <!-- indicadores dos upgrades -->
            <div class="flex gap-2">
              <div
                v-for="i in maxTimeUpgrades"
                :key="i"
                class="flex h-8 w-8 items-center justify-center rounded-lg border text-sm"
                :style="{
                  background: i <= timeUpgradeLevel ? 'rgba(20,129,165,0.5)' : i === timeUpgradeLevel + 1 ? 'rgba(20,129,165,0.15)' : 'rgba(255,255,255,0.04)',
                  borderColor: i <= timeUpgradeLevel ? '#1481a5' : i === timeUpgradeLevel + 1 ? 'rgba(20,129,165,0.4)' : 'rgba(255,255,255,0.1)',
                  color: i <= timeUpgradeLevel ? '#7dd3fc' : i === timeUpgradeLevel + 1 ? 'rgba(20,129,165,0.7)' : 'rgba(255,255,255,0.15)'
                }"
              >⚡</div>
            </div>

            <div class="text-center">
              <p class="text-sm text-white mb-1">
                Upgrade atual: <span class="font-bold text-[#1481a5]">{{ timeUpgradeLevel }}/{{ maxTimeUpgrades }}</span>
              </p>
              <p class="text-xs text-gray-400 mb-1">
                Redução atual: <span class="text-[#1481a5]">-{{ (timeUpgradeLevel * timeReductionPer).toFixed(2) }}s/item</span>
              </p>
              <p class="text-xs text-gray-400 mb-3">
                Após upgrade: <span class="text-[#1481a5]">-{{ ((timeUpgradeLevel + 1) * timeReductionPer).toFixed(2) }}s/item</span>
              </p>
              <p class="text-lg font-bold text-[#1481a5]">R$ {{ timeUpgradeCost.toLocaleString('pt-BR') }}</p>
            </div>
          </div>

          <div class="relative z-10 flex gap-2">
            <button
              type="button"
              class="flex-1 rounded-xl py-2.5 text-sm font-semibold text-white transition-colors hover:opacity-90"
              style="background: rgba(255,255,255,0.08); border: 1px solid rgba(255,255,255,0.1)"
              @click="showBuyTimeUpgradeModal = false"
            >
              Cancelar
            </button>
            <button
              type="button"
              class="flex-1 rounded-xl py-2.5 text-sm font-bold text-white transition-colors hover:opacity-90"
              style="background: rgba(20,129,165,0.5); border: 1px solid #1481a5; box-shadow: 0 0 16px rgba(20,129,165,0.25)"
              @click="doBuyTimeUpgrade"
            >
              Confirmar
            </button>
          </div>
        </div>
      </div>
    </Transition>
  </Teleport>
</template>

<script setup lang="ts">
import { ref, computed, watch, onMounted, onUnmounted } from 'vue'
import CreateChestForm from './components/CreateChestForm.vue'
import CreateCraftingForm from './components/CreateCraftingForm.vue'
import CreateRouteForm from './components/CreateRouteForm.vue'
import CreateGarageForm from './components/CreateGarageForm.vue'
import CreateRadioForm from './components/CreateRadioForm.vue'
import CreateBarbershopForm from './components/CreateBarbershopForm.vue'
import CreateSkinshopForm from './components/CreateSkinshopForm.vue'
import CreateTattoosForm from './components/CreateTattoosForm.vue'
import ManageChestList from './components/ManageChestList.vue'
import ManageCraftingList from './components/ManageCraftingList.vue'
import ManageRouteList from './components/ManageRouteList.vue'
import ManageGarageList from './components/ManageGarageList.vue'
import ManageRadioList from './components/ManageRadioList.vue'
import ManageBarbershopList from './components/ManageBarbershopList.vue'
import ManageSkinshopList from './components/ManageSkinshopList.vue'
import ManageTattoosList from './components/ManageTattoosList.vue'
import ManageVagasList from './components/ManageVagasList.vue'
import ManagePhoneList from './components/ManagePhoneList.vue'
import ManageBlockRoupaList from './components/ManageBlockRoupaList.vue'
import CreateAtmForm from './components/CreateAtmForm.vue'
import type { CreateAtmPayload } from './components/CreateAtmForm.vue'
import ManageAtmList from './components/ManageAtmList.vue'
import { useNui } from './composables/useNui'
import { useGarageFormRestore } from './composables/useGarageFormRestore'
import type { CreateChestPayload } from './components/CreateChestForm.vue'
import type { CreateCraftingPayload } from './components/CreateCraftingForm.vue'
import type { CreateRoutePayload } from './components/CreateRouteForm.vue'
import type { CreateGaragePayload } from './components/CreateGarageForm.vue'
import type { CreateRadioPayload } from './components/CreateRadioForm.vue'
import type { CreateBarbershopPayload } from './components/CreateBarbershopForm.vue'
import type { CreateSkinshopPayload } from './components/CreateSkinshopForm.vue'
import type { CreateTattoosPayload } from './components/CreateTattoosForm.vue'

type SectionMode = 'create' | 'manage' | 'players'
type TabId = 'chest' | 'crafting' | 'route' | 'garage' | 'radio' | 'vagas' | 'barbershop' | 'skinshop' | 'tattooshop' | 'phone' | 'atm' | 'blockroupa'

const visible = ref(false)
const sectionMode = ref<SectionMode>('create')
const activeTab = ref<TabId>('chest')
const { sendNui, closeNUI } = useNui()
const { setPendingRestore, pendingRestore } = useGarageFormRestore()

const createTabs: { id: TabId; label: string }[] = [
  { id: 'chest', label: 'Baús' },
  { id: 'crafting', label: 'Craftings' },
  { id: 'route', label: 'Rotas' },
  { id: 'garage', label: 'Garagens' },
  { id: 'radio', label: 'Rádio' },
  { id: 'vagas', label: 'Vagas' },
  { id: 'barbershop', label: 'Barbearia' },
  { id: 'skinshop', label: 'Roupas' },
  { id: 'tattooshop', label: 'Tattoo' },
  { id: 'atm', label: 'Atm' },
]

const manageTabs: { id: TabId; label: string }[] = [
  { id: 'chest', label: 'Baús' },
  { id: 'crafting', label: 'Craftings' },
  { id: 'route', label: 'Rotas' },
  { id: 'garage', label: 'Garagens' },
  { id: 'radio', label: 'Rádio' },
  { id: 'vagas', label: 'Vagas' },
  { id: 'barbershop', label: 'Barbearia' },
  { id: 'skinshop', label: 'Roupas' },
  { id: 'tattooshop', label: 'Tattoo' },
  { id: 'atm', label: 'Atm' },
]

const playersTabs: { id: TabId; label: string }[] = [
  { id: 'phone', label: 'Telefone' },
  { id: 'blockroupa', label: 'Block Roupa' },
]

const tabs = computed(() => {
  if (sectionMode.value === 'create') return createTabs
  if (sectionMode.value === 'manage') return manageTabs
  return playersTabs
})

function handleClose() {
  visible.value = false
  closeNUI()
}

function handleCreateChest(payload: CreateChestPayload) {
  sendNui('manager:createChest', payload)
}

function handleCreateCrafting(payload: CreateCraftingPayload) {
  sendNui('manager:createCrafting', payload)
}

function handleCreateRoute(payload: CreateRoutePayload) {
  sendNui('manager:createRoute', payload)
}

function handleCreateGarage(payload: CreateGaragePayload) {
  sendNui('manager:createGarage', payload)
}

function handleCreateRadio(payload: CreateRadioPayload) {
  sendNui('manager:createRadio', payload)
}

function handleCreateBarbershop(payload: CreateBarbershopPayload) {
  sendNui('manager:createBarbershop', payload)
}

function handleCreateSkinshop(payload: CreateSkinshopPayload) {
  sendNui('manager:createSkinshop', payload)
}

function handleCreateTattooShop(payload: CreateTattoosPayload) {
  sendNui('manager:createTattooShop', payload)
}

function handleCreateAtm(payload: CreateAtmPayload) {
  sendNui('manager:createAtm', payload)
}

function onKeyDown(e: KeyboardEvent) {
  if (e.key === 'Escape' && visible.value) {
    e.preventDefault()
    e.stopPropagation()
    handleClose()
  }
}

watch(pendingRestore, (data) => {
  if (data) {
    if (data.sectionMode) sectionMode.value = data.sectionMode
    if (data.activeTab) activeTab.value = data.activeTab
  }
}, { immediate: true })

watch(visible, (isVisible) => {
  if (isVisible) {
    document.body.style.overflow = 'hidden'
    document.documentElement.style.overflow = 'hidden'
  } else {
    document.body.style.overflow = ''
    document.documentElement.style.overflow = ''
  }
})

onMounted(() => {
  window.addEventListener('message', (event: MessageEvent) => {
    if (event.data?.action === 'setVisible') {
      visible.value = !!event.data.payload
    }
    if (event.data?.action === 'spawnsCollected' && event.data.payload) {
      setPendingRestore(event.data.payload)
    }
  })
  document.addEventListener('keydown', onKeyDown)
  if (typeof GetParentResourceName === 'undefined') {
    visible.value = true
  }
})

onUnmounted(() => {
  document.removeEventListener('keydown', onKeyDown)
  document.body.style.overflow = ''
  document.documentElement.style.overflow = ''
})
</script>

<template>
  <transition name="slide-panel" mode="out-in">
    <div
      v-if="visible"
      key="manager-panel"
      class="font-rubik flex min-h-screen items-center justify-center"
      style="background: transparent"
    >
      <div class="relative font-rubik">
        <div
          class="relative flex h-[520px] w-[900px] min-h-0 flex-col overflow-hidden rounded-2xl p-4 font-rubik"
        style="
          background-color: rgba(15, 15, 25, 0.96);
          border: 2px solid rgba(86, 196, 242, 0.25);
          box-shadow: 0 25px 60px rgba(0, 0, 0, 0.6), inset 0 1px 2px rgba(86, 196, 242, 0.15);
        "
      >
        <div
          class="absolute left-0 top-0 h-32 w-32 opacity-20"
          style="background: radial-gradient(circle at top left, rgba(86, 196, 242, 0.4) 0%, transparent 70%)"
        />
        <div
          class="absolute bottom-0 right-0 h-32 w-32 opacity-20"
          style="background: radial-gradient(circle at bottom right, rgba(86, 196, 242, 0.4) 0%, transparent 70%)"
        />

        <div class="relative z-10 mb-2 flex items-center justify-between">
          <div class="flex items-center gap-2">
            <div
              class="relative flex h-8 w-8 items-center justify-center overflow-hidden rounded-lg"
              style="
                background: linear-gradient(135deg, rgba(86, 196, 242, 0.3) 0%, rgba(86, 196, 242, 0.1) 100%);
                border: 1px solid rgba(86, 196, 242, 0.4);
              "
            >
              <svg class="relative z-10 h-4 w-4 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2H6a2 2 0 01-2-2V6zM14 6a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2h-2a2 2 0 01-2-2V6zM4 16a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2H6a2 2 0 01-2-2v-2zM14 16a2 2 0 012-2h2a2 2 0 012 2v2a2 2 0 01-2 2h-2a2 2 0 01-2-2v-2z" />
              </svg>
            </div>
            <span class="text-xs font-bold tracking-wide text-white">Manager</span>
          </div>
        </div>

        <div
          v-if="sectionMode === 'create' || sectionMode === 'manage' || sectionMode === 'players'"
          class="relative z-10 flex min-h-0 flex-1 gap-2 overflow-hidden"
        >
          <aside
            class="custom-scrollbar flex min-h-0 w-[168px] flex-shrink-0 flex-col overflow-y-auto overflow-x-hidden rounded-xl p-1.5"
            style="
              background-color: rgba(0, 0, 0, 0.28);
              border: 1px solid rgba(86, 196, 242, 0.15);
            "
            aria-label="Categorias"
          >
            <nav class="flex flex-col gap-0.5">
              <button
                v-for="tab in tabs"
                :key="tab.id"
                type="button"
                class="w-full rounded-lg px-2.5 py-2 text-left text-[11px] font-medium leading-snug text-white transition-all duration-200 hover:bg-white/5"
                :style="
                  activeTab === tab.id
                    ? {
                        backgroundColor: 'rgba(86, 196, 242, 0.22)',
                        border: '1px solid rgba(86, 196, 242, 0.45)',
                        boxShadow: 'inset 3px 0 0 0 rgba(86, 196, 242, 0.85)',
                      }
                    : { border: '1px solid transparent' }
                "
                @click="activeTab = tab.id"
              >
                {{ tab.label }}
              </button>
            </nav>
          </aside>

          <div
            class="relative flex min-h-0 min-w-0 flex-1 flex-col overflow-hidden rounded-xl"
            style="
              background: linear-gradient(180deg, rgba(20, 30, 50, 0.5) 0%, rgba(10, 20, 35, 0.5) 100%);
              border: 1px solid rgba(86, 196, 242, 0.15);
              box-shadow: inset 0 2px 10px rgba(0, 0, 0, 0.3);
            "
          >
            <div
              class="flex flex-shrink-0 flex-wrap gap-1 rounded-t-xl p-2"
              style="
                background-color: rgba(0, 0, 0, 0.22);
                border-bottom: 1px solid rgba(86, 196, 242, 0.12);
              "
            >
              <button
                type="button"
                class="flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-[10px] font-medium text-white transition-all duration-200"
                :style="
                  sectionMode === 'create'
                    ? { backgroundColor: 'rgba(86, 196, 242, 0.25)', border: '1px solid rgba(86, 196, 242, 0.4)' }
                    : { border: '1px solid transparent' }
                "
                @click="sectionMode = 'create'; activeTab = 'chest'"
              >
                Criar
              </button>
              <button
                type="button"
                class="flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-[10px] font-medium text-white transition-all duration-200"
                :style="
                  sectionMode === 'manage'
                    ? { backgroundColor: 'rgba(86, 196, 242, 0.25)', border: '1px solid rgba(86, 196, 242, 0.4)' }
                    : { border: '1px solid transparent' }
                "
                @click="sectionMode = 'manage'; activeTab = 'chest'"
              >
                Gerenciar
              </button>
              <button
                type="button"
                class="flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-[10px] font-medium text-white transition-all duration-200"
                :style="
                  sectionMode === 'players'
                    ? { backgroundColor: 'rgba(86, 196, 242, 0.25)', border: '1px solid rgba(86, 196, 242, 0.4)' }
                    : { border: '1px solid transparent' }
                "
                @click="sectionMode = 'players'; activeTab = 'phone'"
              >
                Jogadores
              </button>
            </div>
            <div class="scrollbar-invisible flex min-h-0 flex-1 flex-col overflow-x-hidden overflow-y-auto p-3">
            <transition name="fade" mode="out-in">
              <template v-if="sectionMode === 'create'">
                <CreateChestForm v-if="activeTab === 'chest'" key="chest" @create="handleCreateChest" />
                <CreateCraftingForm v-else-if="activeTab === 'crafting'" key="crafting" @create="handleCreateCrafting" />
                <CreateRouteForm v-else-if="activeTab === 'route'" key="route" @create="handleCreateRoute" />
                <CreateGarageForm v-else-if="activeTab === 'garage'" key="garage" @create="handleCreateGarage" />
                <CreateRadioForm v-else-if="activeTab === 'radio'" key="radio" @create="handleCreateRadio" />
                <ManageVagasList v-else-if="activeTab === 'vagas'" key="vagas-create" />
                <CreateBarbershopForm v-else-if="activeTab === 'barbershop'" key="barbershop" @create="handleCreateBarbershop" />
                <CreateSkinshopForm v-else-if="activeTab === 'skinshop'" key="skinshop" @create="handleCreateSkinshop" />
                <CreateTattoosForm v-else-if="activeTab === 'tattooshop'" key="tattooshop" @create="handleCreateTattooShop" />
                <CreateAtmForm v-else-if="activeTab === 'atm'" key="atm-create" @create="handleCreateAtm" />
              </template>
              <template v-else-if="sectionMode === 'manage'">
                <ManageChestList v-if="activeTab === 'chest'" key="manage-chest" />
                <ManageCraftingList v-else-if="activeTab === 'crafting'" key="manage-crafting" />
                <ManageRouteList v-else-if="activeTab === 'route'" key="manage-route" />
                <ManageGarageList v-else-if="activeTab === 'garage'" key="manage-garage" />
                <ManageRadioList v-else-if="activeTab === 'radio'" key="manage-radio" />
                <ManageVagasList v-else-if="activeTab === 'vagas'" key="manage-vagas" />
                <ManageBarbershopList v-else-if="activeTab === 'barbershop'" key="manage-barbershop" />
                <ManageSkinshopList v-else-if="activeTab === 'skinshop'" key="manage-skinshop" />
                <ManageTattoosList v-else-if="activeTab === 'tattooshop'" key="manage-tattooshop" />
                <ManageAtmList v-else-if="activeTab === 'atm'" key="manage-atm" />
              </template>
              <template v-else-if="sectionMode === 'players'">
                <ManagePhoneList v-if="activeTab === 'phone'" key="players-phone" />
                <ManageBlockRoupaList v-else-if="activeTab === 'blockroupa'" key="players-blockroupa" />
              </template>
            </transition>
            </div>
          </div>
        </div>

        <div class="relative z-10 mt-2 flex flex-shrink-0 items-center justify-end">
          <div class="text-[9px] text-gray-500">
            <kbd class="rounded-lg border border-cyan-500/30 bg-black/30 px-2 py-0.5 font-mono text-cyan-400">ESC</kbd>
            <span class="ml-2">Fechar</span>
          </div>
        </div>
      </div>
    </div>
  </div>
  </transition>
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

<script setup lang="ts">
import { toRefs } from 'vue'
import type { InviteData, SkinItem, TradeSessionData } from '@/types'
import TradeInvitePanel from './TradeInvitePanel.vue'
import TradeOfferPanel from './TradeOfferPanel.vue'
import TradeConfirmBar from './TradeConfirmBar.vue'

const panelAccent = '#7dd3fc'
const panelAccentRgba = 'rgba(20, 129, 165, 0.25)'

const props = defineProps<{
  inventory: SkinItem[]
  filteredInventory: SkinItem[]
  session: TradeSessionData | null
  pendingInvite: InviteData | null
  search: string
  loading: boolean
}>()
const { inventory, filteredInventory, session, pendingInvite, search, loading } = toRefs(props)

const emit = defineEmits<{
  close: []
  openHistory: []
  updateSearch: [value: string]
  invite: [targetPassport: number]
  acceptInvite: []
  declineInvite: []
  addSkin: [skinId: string]
  removeSkin: [skinId: string]
  previewSkin: [skinId: string]
  confirm: []
  cancel: []
}>()
</script>

<template>
  <div class="flex h-[38rem] w-[70rem] flex-col overflow-hidden rounded-2xl border panel-glass" style="border-color: rgba(20, 129, 165, 0.35);">
    <header class="flex items-center justify-between border-b px-4 py-3" style="border-color: rgba(20, 129, 165, 0.2);">
      <div class="flex items-center gap-2.5">
        <svg width="28" height="28" viewBox="0 0 55 55" fill="none" xmlns="http://www.w3.org/2000/svg" class="shrink-0" aria-hidden="true">
          <path d="M23.75 2.74219C26.0705 1.40252 28.9295 1.40252 31.25 2.74219L47.0654 11.874C49.3859 13.2138 50.8154 15.6896 50.8154 18.3691V36.6309C50.8154 39.3104 49.3859 41.7862 47.0654 43.126L31.25 52.2578C28.9295 53.5975 26.0705 53.5975 23.75 52.2578L7.93457 43.126C5.61406 41.7862 4.18457 39.3104 4.18457 36.6309V18.3691C4.18457 15.6896 5.61406 13.2138 7.93457 11.874L23.75 2.74219Z" :fill="panelAccentRgba"/>
          <path d="M23.75 2.74219C26.0705 1.40252 28.9295 1.40252 31.25 2.74219L47.0654 11.874C49.3859 13.2138 50.8154 15.6896 50.8154 18.3691V36.6309C50.8154 39.3104 49.3859 41.7862 47.0654 43.126L31.25 52.2578C28.9295 53.5975 26.0705 53.5975 23.75 52.2578L7.93457 43.126C5.61406 41.7862 4.18457 39.3104 4.18457 36.6309V18.3691C4.18457 15.6896 5.61406 13.2138 7.93457 11.874L23.75 2.74219Z" :fill="'url(#trade-icon-gradient)'"/>
          <path d="M23.75 2.74219C26.0705 1.40252 28.9295 1.40252 31.25 2.74219L47.0654 11.874C49.3859 13.2138 50.8154 15.6896 50.8154 18.3691V36.6309C50.8154 39.3104 49.3859 41.7862 47.0654 43.126L31.25 52.2578C28.9295 53.5975 26.0705 53.5975 23.75 52.2578L7.93457 43.126C5.61406 41.7862 4.18457 39.3104 4.18457 36.6309V18.3691C4.18457 15.6896 5.61406 13.2138 7.93457 11.874L23.75 2.74219Z" :stroke="panelAccent"/>
          <path d="M27.5 20.3571C29.2143 20.3571 30.7902 20.9598 32.0223 21.9688L30.567 23.4241C30.3616 23.6295 30.3036 23.9375 30.4107 24.2009C30.5179 24.4643 30.7812 24.6429 31.0714 24.6429H36.0714C36.4643 24.6429 36.7857 24.3214 36.7857 23.9286V18.9286C36.7857 18.6384 36.6116 18.3795 36.3438 18.2679C36.0759 18.1563 35.7679 18.2188 35.567 18.4241L34.0491 19.942C32.2946 18.4196 30.0045 17.5 27.5 17.5C27.0134 17.5 26.5402 17.5357 26.0714 17.6027V20.5C26.5312 20.4062 27.0089 20.3571 27.5 20.3571ZM21.9688 22.9777L23.4241 24.433C23.6295 24.6384 23.9375 24.6964 24.2009 24.5893C24.4643 24.4821 24.6429 24.2188 24.6429 23.9286V18.9286C24.6429 18.5357 24.3214 18.2143 23.9286 18.2143H18.9286C18.6384 18.2143 18.3795 18.3884 18.2679 18.6563C18.1563 18.9241 18.2188 19.2321 18.4241 19.433L19.942 20.9509C18.4196 22.7054 17.5 24.9955 17.5 27.5C17.5 27.9866 17.5357 28.4598 17.6027 28.9286H20.5C20.4062 28.4688 20.3571 27.9911 20.3571 27.5C20.3571 25.7857 20.9598 24.2098 21.9688 22.9777ZM37.3973 26.0714H34.5C34.5938 26.5312 34.6429 27.0089 34.6429 27.5C34.6429 29.2143 34.0402 30.7902 33.0312 32.0223L31.5759 30.567C31.3705 30.3616 31.0625 30.3036 30.7991 30.4107C30.5357 30.5179 30.3571 30.7812 30.3571 31.0714V36.0714C30.3571 36.4643 30.6786 36.7857 31.0714 36.7857H36.0714C36.3616 36.7857 36.6205 36.6116 36.7321 36.3438C36.8438 36.0759 36.7812 35.7679 36.5759 35.567L35.058 34.0491C36.5804 32.2946 37.5 30.0045 37.5 27.5C37.5 27.0134 37.4643 26.5402 37.3973 26.0714ZM27.5 34.6429C25.7857 34.6429 24.2098 34.0402 22.9777 33.0312L24.433 31.5759C24.6384 31.3705 24.6964 31.0625 24.5893 30.7991C24.4821 30.5357 24.2188 30.3571 23.9286 30.3571H18.9286C18.5357 30.3571 18.2143 30.6786 18.2143 31.0714V36.0714C18.2143 36.3616 18.3884 36.6205 18.6563 36.7321C18.9241 36.8438 19.2321 36.7812 19.433 36.5759L20.9509 35.058C22.7054 36.5804 24.9955 37.5 27.5 37.5C27.9866 37.5 28.4598 37.4643 28.9286 37.3973V34.5C28.4688 34.5938 27.9911 34.6429 27.5 34.6429Z" :fill="panelAccent"/>
          <defs>
            <linearGradient id="trade-icon-gradient" x1="27.5" y1="0" x2="19.25" y2="55" gradientUnits="userSpaceOnUse">
              <stop :stop-color="panelAccent" stop-opacity="0"/>
              <stop offset="1" :stop-color="panelAccent" stop-opacity="0.2"/>
            </linearGradient>
          </defs>
        </svg>
        <h1 class="text-base font-semibold" style="color: #7dd3fc;">Trade de Skins</h1>
      </div>
      <div class="flex items-center gap-2">
        <button
          type="button"
          class="panel-btn rounded-md px-3 py-1.5 text-xs font-semibold"
          style="background: rgba(20, 129, 165, 0.2); color: #7dd3fc;"
          @click="emit('openHistory')"
        >
          Histórico
        </button>
        <span
          v-if="session"
          class="rounded-md px-2 py-1 text-[10px] font-semibold"
          style="background: rgba(20,129,165,0.15); color: #7dd3fc;"
        >
          {{ `Trade #${session.id}` }}
        </span>
        <button
          type="button"
          class="panel-btn rounded-md px-3 py-1.5 text-xs font-semibold"
          style="background: rgba(20, 129, 165, 0.2); color: #94a3b8;"
          @click="emit('close')"
        >
          Fechar
        </button>
      </div>
    </header>

    <div class="grid grid-cols-4 gap-2 border-b px-3 py-2" style="border-color: rgba(20, 129, 165, 0.14);">
      <div class="rounded-md border px-2 py-1.5" style="border-color: rgba(20, 129, 165, 0.18); background: rgba(8, 12, 20, 0.45);">
        <p class="text-[10px]" style="color: #94a3b8;">Inventário</p>
        <p class="text-xs font-semibold" style="color: #e2e8f0;">{{ inventory.length }} skins</p>
      </div>
      <div class="rounded-md border px-2 py-1.5" style="border-color: rgba(20, 129, 165, 0.18); background: rgba(8, 12, 20, 0.45);">
        <p class="text-[10px]" style="color: #94a3b8;">Sua oferta</p>
        <p class="text-xs font-semibold" style="color: #e2e8f0;">{{ session?.selfOffer.length ?? 0 }} skins</p>
      </div>
      <div class="rounded-md border px-2 py-1.5" style="border-color: rgba(20, 129, 165, 0.18); background: rgba(8, 12, 20, 0.45);">
        <p class="text-[10px]" style="color: #94a3b8;">Oferta oposta</p>
        <p class="text-xs font-semibold" style="color: #e2e8f0;">{{ session?.otherOffer.length ?? 0 }} skins</p>
      </div>
      <div class="rounded-md border px-2 py-1.5" style="border-color: rgba(20, 129, 165, 0.18); background: rgba(8, 12, 20, 0.45);">
        <p class="text-[10px]" style="color: #94a3b8;">Parceiro</p>
        <p class="text-xs font-semibold" style="color: #e2e8f0;">{{ session ? `#${session.otherPassport}` : '---' }}</p>
      </div>
    </div>

    <div class="flex min-h-0 flex-1 gap-3 p-3">
      <aside class="flex w-[14rem] shrink-0 flex-col gap-2">
        <TradeInvitePanel
          :pending-invite="pendingInvite"
          :has-session="session != null"
          :loading="loading"
          @invite="emit('invite', $event)"
          @accept-invite="emit('acceptInvite')"
          @decline-invite="emit('declineInvite')"
        />
        <TradeConfirmBar
          :has-session="session != null"
          :self-confirmed="session?.selfConfirmed ?? false"
          :other-confirmed="session?.otherConfirmed ?? false"
          :self-locked="session?.selfLocked ?? false"
          :expires-at="session?.expiresAt ?? 0"
          :loading="loading"
          @confirm="emit('confirm')"
          @cancel="emit('cancel')"
        />
      </aside>

      <section class="flex min-h-0 flex-1 flex-col gap-2">
        <div class="grid min-h-0 flex-1 gap-3" style="grid-template-columns: minmax(0, 1.22fr) minmax(0, 1.14fr) minmax(0, 1.14fr);">
          <div class="flex min-h-0 flex-col gap-2">
            <input
              :value="search"
              type="text"
              class="panel-input rounded-md border px-3 py-2 text-sm"
              style="border-color: rgba(20, 129, 165, 0.25); background: rgba(11, 16, 26, 0.8); color: #e2e8f0;"
              placeholder="Buscar skin no inventário"
              @input="emit('updateSearch', ($event.target as HTMLInputElement).value)"
            />
            <TradeOfferPanel
              title="Seu inventário"
              subtitle="Selecione as skins que deseja ofertar."
              :skins="filteredInventory"
              empty-text="Nenhuma skin encontrada."
              action-label="Adicionar"
              :action-mode="(session?.canAddSkins ?? false) ? 'add' : 'none'"
              :disabled="loading || (session?.selfLocked ?? false) || session == null || !(session?.canAddSkins ?? false)"
              @action="emit('addSkin', $event)"
              @preview="emit('previewSkin', $event)"
            />
          </div>

          <TradeOfferPanel
            title="Sua oferta"
            subtitle="Depois de confirmar, esta coluna fica bloqueada."
            :skins="session?.selfOffer ?? []"
            empty-text="Você ainda não adicionou skins."
            action-label="Remover"
            action-mode="remove"
            :disabled="loading || (session?.selfLocked ?? false)"
            @action="emit('removeSkin', $event)"
            @preview="emit('previewSkin', $event)"
          />

          <TradeOfferPanel
            title="Oferta do outro player"
            subtitle="Acompanhe o que o outro lado adicionou."
            :skins="session?.otherOffer ?? []"
            empty-text="O outro player ainda não adicionou skins."
            action-label=""
            action-mode="none"
            :disabled="true"
            @preview="emit('previewSkin', $event)"
          />
        </div>
      </section>
    </div>
  </div>
</template>

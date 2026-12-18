<script setup lang="ts">
import IconBanco from '../assets/Banco.svg'
import type { ExtractItem } from '../../types'

const props = defineProps<{
  orgBalance: number
  playerBalance: number
  extracts: ExtractItem[]
  vaultAmount: string
}>()

const emit = defineEmits<{
  'update:vaultAmount': [value: string]
  depositConfirm: [amount: number]
  withdrawConfirm: [amount: number]
}>()

function submitDeposit() {
  const n = parseInt(props.vaultAmount, 10)
  if (!isNaN(n) && n > 0) emit('depositConfirm', n)
}

function submitWithdraw() {
  const n = parseInt(props.vaultAmount, 10)
  if (!isNaN(n) && n > 0) emit('withdrawConfirm', n)
}
</script>

<template>
  <div class="flex min-h-0 min-w-0 flex-1 flex-col gap-2 px-3 py-2">
    <!-- Bloco 1: Saldos (retângulo externo + interno) -->
    <div
      class="flex flex-shrink-0 items-stretch rounded-xl border p-1.5"
      style="border-color: rgba(20, 129, 165, 0.35); background: linear-gradient(135deg, rgba(20, 129, 165, 0.1) 0%, rgba(20, 129, 165, 0.04) 100%);"
    >
      <div
        class="flex min-h-0 min-w-0 flex-1 flex-wrap items-stretch rounded-lg border"
        style="border-color: rgba(20, 129, 165, 0.2); background: rgba(8, 12, 20, 0.6);"
      >
        <div
          class="flex flex-1 flex-col justify-center border-r px-4 py-3"
          style="border-color: rgba(20, 129, 165, 0.2); min-width: 0;"
        >
          <p class="mb-2 w-full text-center text-[10px] font-medium uppercase tracking-wider" style="color: #64748b;">Saldo da organização</p>
          <div class="flex w-full items-center gap-3">
            <div class="-mt-5 flex h-10 w-10 flex-shrink-0 items-center justify-center">
              <img :src="IconBanco" alt="" class="h-10 w-10 [filter:invert(48%)_sepia(79%)_saturate(500%)_hue-rotate(160deg)_brightness(0.95)]" />
            </div>
            <p class="min-w-0 flex-1 pr-12 text-center text-lg font-semibold tracking-tight" style="color: #7dd3fc;">R$ {{ orgBalance.toLocaleString('pt-BR') }}</p>
          </div>
        </div>
        <div
          class="flex flex-1 flex-col justify-center px-4 py-3"
          style="min-width: 0;"
        >
          <p class="mb-2 w-full text-center text-[10px] font-medium uppercase tracking-wider" style="color: #64748b;">Seu saldo</p>
          <div class="flex w-full items-center gap-3">
            <div class="-mt-5 flex h-10 w-10 flex-shrink-0 items-center justify-center">
              <img :src="IconBanco" alt="" class="h-10 w-10 [filter:invert(48%)_sepia(79%)_saturate(500%)_hue-rotate(160deg)_brightness(0.95)]" />
            </div>
            <p class="min-w-0 flex-1 pr-12 text-center text-lg font-semibold tracking-tight" style="color: #a5f3fc;">R$ {{ playerBalance.toLocaleString('pt-BR') }}</p>
          </div>
        </div>
      </div>
    </div>

    <!-- Bloco 2: Ações (valor + Depositar / Sacar) -->
    <div
      class="flex flex-shrink-0 flex-wrap items-center justify-between gap-2 rounded-xl border p-1.5"
      style="border-color: rgba(20, 129, 165, 0.35); background: linear-gradient(135deg, rgba(20, 129, 165, 0.08) 0%, rgba(20, 129, 165, 0.03) 100%);"
    >
      <div
        class="flex flex-1 flex-wrap items-center gap-3 rounded-lg border px-3 py-1.5"
        style="border-color: rgba(20, 129, 165, 0.2); background: rgba(8, 12, 20, 0.6);"
      >
        <label class="flex items-center gap-2">
          <span class="text-[10px] font-medium shrink-0" style="color: #64748b;">Valor (R$)</span>
          <input
            :value="vaultAmount"
            type="text"
            inputmode="numeric"
            placeholder="0"
            class="panel-input h-8 w-24 rounded-md border px-2.5 text-xs"
            style="border-color: rgba(20, 129, 165, 0.3); background: rgba(10, 12, 18, 0.5); color: #e2e8f0;"
            @input="emit('update:vaultAmount', ($event.target as HTMLInputElement).value)"
          />
        </label>
        <button
          type="button"
          class="h-8 shrink-0 rounded-md px-4 text-xs font-medium"
          style="background: #1481a5; color: #fff;"
          @click="submitDeposit"
        >
          Depositar
        </button>
        <button
          type="button"
          class="h-8 shrink-0 rounded-md border px-4 text-xs font-medium hover:opacity-90"
          style="border-color: rgba(20, 129, 165, 0.4); color: #7dd3fc;"
          @click="submitWithdraw"
        >
          Sacar
        </button>
      </div>
    </div>

    <!-- Bloco 3: Extrato (retângulo externo + interno + tabela com scroll) -->
    <div
      class="flex min-h-0 flex-1 flex-col rounded-xl border p-1.5"
      style="border-color: rgba(20, 129, 165, 0.35); background: linear-gradient(135deg, rgba(20, 129, 165, 0.08) 0%, rgba(20, 129, 165, 0.03) 100%);"
    >
      <div
        class="flex min-h-0 flex-1 flex-col overflow-hidden rounded-lg border"
        style="border-color: rgba(20, 129, 165, 0.2); background: rgba(8, 12, 20, 0.6);"
      >
        <div class="flex shrink-0 items-center gap-2 border-b px-3 py-1.5" style="border-color: rgba(20, 129, 165, 0.2);">
          <h3 class="text-xs font-semibold" style="color: #7dd3fc;">Extrato</h3>
        </div>
        <div class="custom-scrollbar min-h-0 flex-1 overflow-auto">
          <table class="w-full min-w-[400px] text-xs">
            <colgroup>
              <col style="width: 22%;" />
              <col />
              <col style="width: 22%;" />
              <col style="width: 28%;" />
            </colgroup>
            <thead class="sticky top-0 z-10">
              <tr style="background: linear-gradient(180deg, rgba(20, 129, 165, 0.12) 0%, rgba(20, 129, 165, 0.06) 100%); color: #7dd3fc;">
                <th class="whitespace-nowrap px-2.5 py-1.5 text-center font-medium">Ação</th>
                <th class="whitespace-nowrap px-2.5 py-1.5 text-center font-medium">Nome</th>
                <th class="whitespace-nowrap px-2.5 py-1.5 text-center font-medium">Valor</th>
                <th class="whitespace-nowrap px-2.5 py-1.5 text-center font-medium">Data</th>
              </tr>
            </thead>
            <tbody style="color: #cbd5e1;">
              <tr v-for="(e, i) in extracts" :key="i" class="panel-row-zebra border-t border-white/5">
                <td class="whitespace-nowrap px-2.5 py-1.5 text-center">
                  <span class="inline-block rounded-md px-1.5 py-0.5 text-[10px] font-medium" :style="e.action === 'deposit' ? { background: 'rgba(34, 197, 94, 0.18)', color: '#4ade80' } : { background: 'rgba(239, 68, 68, 0.15)', color: '#f87171' }">
                    {{ e.action === 'deposit' ? 'Depósito' : e.action === 'withdraw' ? 'Saque' : e.action }}
                  </span>
                </td>
                <td class="whitespace-nowrap px-2.5 py-1.5 text-center text-slate-400">{{ e.name ?? '-' }}</td>
                <td class="whitespace-nowrap px-2.5 py-1.5 text-center font-medium" :style="e.action === 'withdraw' ? { color: '#f87171' } : { color: '#4ade80' }">
                  {{ e.action === 'withdraw' ? '−' : '+' }} R$ {{ Number(e.amount).toLocaleString('pt-BR') }}
                </td>
                <td class="whitespace-nowrap px-2.5 py-1.5 text-center text-slate-400">{{ e.date ?? '-' }}</td>
              </tr>
              <tr v-if="extracts.length === 0">
                <td colspan="4" class="px-2.5 py-6 text-center text-xs" style="color: #64748b;">Nenhum extrato.</td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </div>
  </div>
</template>

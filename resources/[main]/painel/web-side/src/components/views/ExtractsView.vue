<script setup lang="ts">
import type { ExtractItem } from '../../types'

defineProps<{
  extracts: ExtractItem[]
}>()
</script>

<template>
  <div class="space-y-0">
    <div class="rounded-xl border overflow-hidden custom-scrollbar" style="border-color: rgba(20, 129, 165, 0.25); max-height: 360px;">
      <table class="w-full text-left text-xs">
        <thead>
          <tr style="background: linear-gradient(180deg, rgba(20, 129, 165, 0.1) 0%, rgba(20, 129, 165, 0.04) 100%); color: #7dd3fc;">
            <th class="whitespace-nowrap px-2.5 py-1.5 font-medium">Ação</th>
            <th class="whitespace-nowrap px-2.5 py-1.5 font-medium">Nome</th>
            <th class="whitespace-nowrap px-2.5 py-1.5 font-medium">Valor</th>
            <th class="whitespace-nowrap px-2.5 py-1.5 font-medium">Data</th>
          </tr>
        </thead>
        <tbody style="color: #cbd5e1;">
          <tr v-for="(e, i) in extracts" :key="i" class="panel-row-zebra border-t border-white/5">
            <td class="whitespace-nowrap px-2.5 py-1.5">
              <span class="rounded-md px-1.5 py-0.5 text-[10px] font-medium" :style="e.action === 'deposit' ? { background: 'rgba(34, 197, 94, 0.18)', color: '#4ade80' } : { background: 'rgba(239, 68, 68, 0.15)', color: '#f87171' }">
                {{ e.action === 'deposit' ? 'Depósito' : e.action === 'withdraw' ? 'Saque' : e.action }}
              </span>
            </td>
            <td class="whitespace-nowrap px-2.5 py-1.5 text-slate-400">{{ e.name ?? '-' }}</td>
            <td class="whitespace-nowrap px-2.5 py-1.5 font-medium" :style="e.action === 'withdraw' ? { color: '#f87171' } : { color: '#4ade80' }">
              {{ e.action === 'withdraw' ? '−' : '+' }} R$ {{ Number(e.amount).toLocaleString('pt-BR') }}
            </td>
            <td class="whitespace-nowrap px-2.5 py-1.5 text-slate-400">{{ e.date ?? '-' }}</td>
          </tr>
          <tr v-if="extracts.length === 0">
            <td colspan="4" class="px-2.5 py-6 text-center text-xs" style="color: #64748b;">Nenhum extrato.</td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
</template>

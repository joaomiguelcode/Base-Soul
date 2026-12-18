<script setup lang="ts">
import { computed, ref } from 'vue'
import { usePainelNui, type CupulaMember } from '../composables/usePainelNui'

const { cupulaMembers, adminHierarchy, setCupulaAdminLevel } = usePainelNui()
const updating = ref<number | null>(null)
const error = ref('')

const levels = computed(() => adminHierarchy.value)

async function changeLevel(member: CupulaMember, newLevel: number) {
  if (newLevel === member.adminLevel) return
  updating.value = member.id
  error.value = ''
  const res = await setCupulaAdminLevel(member.id, newLevel)
  updating.value = null
  if (!res?.success) {
    error.value = 'Não foi possível alterar o nível.'
  }
}
</script>

<template>
  <div class="cupula-category">
    <h3 class="cupula-title">Cúpula — Níveis Admin</h3>
    <p class="cupula-desc">Membros com set Cupula e Admin. Altere o nível Admin (1–5) abaixo.</p>

    <p v-if="error" class="cupula-error">{{ error }}</p>

    <div class="cupula-list">
      <div
        v-for="member in cupulaMembers"
        :key="member.id"
        class="cupula-row"
      >
        <div class="cupula-member-info">
          <span class="cupula-name">{{ member.name }}</span>
          <span class="cupula-role">{{ member.adminRole }} (nível {{ member.adminLevel }})</span>
        </div>
        <div class="cupula-level-select">
          <select
            :value="member.adminLevel"
            :disabled="updating === member.id"
            @change="changeLevel(member, Number(($event.target as HTMLSelectElement).value))"
          >
            <option
              v-for="(label, idx) in levels"
              :key="idx"
              :value="idx + 1"
            >
              {{ label || `Nível ${idx + 1}` }}
            </option>
          </select>
          <span v-if="updating === member.id" class="cupula-loading">...</span>
        </div>
      </div>
    </div>

    <p v-if="cupulaMembers.length === 0" class="cupula-empty">Nenhum membro com Cupula + Admin.</p>
  </div>
</template>

<style scoped>
.cupula-category {
  padding: 0.75rem;
}
.cupula-title {
  font-size: 0.95rem;
  font-weight: 600;
  margin: 0 0 0.25rem 0;
  color: rgba(255, 255, 255, 0.95);
}
.cupula-desc {
  font-size: 0.75rem;
  color: rgba(255, 255, 255, 0.6);
  margin: 0 0 0.75rem 0;
}
.cupula-error {
  font-size: 0.75rem;
  color: #f87171;
  margin-bottom: 0.5rem;
}
.cupula-list {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}
.cupula-row {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 0.75rem;
  padding: 0.5rem 0.6rem;
  background: rgba(0, 0, 0, 0.2);
  border: 1px solid rgba(255, 255, 255, 0.08);
  border-radius: 0.5rem;
}
.cupula-member-info {
  display: flex;
  flex-direction: column;
  min-width: 0;
}
.cupula-name {
  font-size: 0.8rem;
  font-weight: 500;
  color: rgba(255, 255, 255, 0.9);
}
.cupula-role {
  font-size: 0.7rem;
  color: rgba(255, 255, 255, 0.5);
}
.cupula-level-select {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  flex-shrink: 0;
}
.cupula-level-select select {
  padding: 0.35rem 0.5rem;
  font-size: 0.75rem;
  background: rgba(0, 0, 0, 0.35);
  border: 1px solid rgba(255, 255, 255, 0.15);
  border-radius: 0.35rem;
  color: #fff;
  cursor: pointer;
}
.cupula-loading {
  font-size: 0.75rem;
  color: rgba(255, 255, 255, 0.6);
}
.cupula-empty {
  font-size: 0.8rem;
  color: rgba(255, 255, 255, 0.5);
  margin: 0.5rem 0 0 0;
}
</style>

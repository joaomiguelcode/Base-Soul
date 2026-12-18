import { ref } from 'vue'
import { useNui } from './useNui'

export type DebugType = 'chest' | 'garage' | 'crafting' | 'route'

export interface DebugItem {
  label: string
  perm: string
  cx: number
  cy: number
  cz: number
}

const _states: Record<DebugType, ReturnType<typeof ref<boolean>>> = {
  chest:    ref(false),
  garage:   ref(false),
  crafting: ref(false),
  route:    ref(false),
}

export function useDebugMode(type: DebugType) {
  const { sendNui } = useNui()
  const isActive = _states[type]

  function toggle(items: DebugItem[]) {
    isActive.value = !isActive.value
    sendNui('manager:setDebugMode', {
      type,
      active: isActive.value,
      items: isActive.value ? items : [],
    })
  }

  function sync(items: DebugItem[]) {
    if (!isActive.value) return
    sendNui('manager:setDebugMode', { type, active: true, items })
  }

  return { isActive, toggle, sync }
}

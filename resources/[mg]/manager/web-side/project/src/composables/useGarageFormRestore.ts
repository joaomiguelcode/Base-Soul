import { ref } from 'vue'

export interface GarageFormState {
  name: string
  isPublic: boolean
  perm: string
  useCurrentBlip: boolean
  blipX: number
  blipY: number
  blipZ: number
  vehiclesList: string[]
  spawns?: { x: number; y: number; z: number; heading: number }[]
}

export interface GarageFormRestorePayload {
  spawns: { x: number; y: number; z: number; heading: number }[]
  formState: GarageFormState
  activeTab?: 'chest' | 'crafting' | 'route' | 'garage'
  sectionMode?: 'create' | 'manage'
}

const pendingRestore = ref<GarageFormRestorePayload | null>(null)

export function useGarageFormRestore() {
  function setPendingRestore(data: GarageFormRestorePayload | null) {
    pendingRestore.value = data
  }

  function consumePendingRestore(): GarageFormRestorePayload | null {
    const data = pendingRestore.value
    pendingRestore.value = null
    return data
  }

  return { pendingRestore, setPendingRestore, consumePendingRestore }
}

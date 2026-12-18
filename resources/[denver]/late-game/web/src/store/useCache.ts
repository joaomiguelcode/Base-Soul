import { create } from 'zustand'

interface CacheState {
  set: (
    partial:
      | CacheState
      | Partial<CacheState>
      | ((state: CacheState) => CacheState | Partial<CacheState>),
    replace?: boolean | undefined,
  ) => void
}

export const useCache = create<CacheState>((set) => ({
  set: (partial) => set(partial),
}))

import { create } from "zustand";

interface CacheState {
  set: (
    partial:
      | CacheState
      | Partial<CacheState>
      | ((state: CacheState) => CacheState | Partial<CacheState>),
    replace?: boolean | undefined
  ) => void;
  playerCode: string;
  hasIndicated: boolean;
}

export const useCache = create<CacheState>((set) => ({
  set: set,
  playerCode: "CODE25",
  hasIndicated: false,
}));

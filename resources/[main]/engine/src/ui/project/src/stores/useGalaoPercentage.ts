import { create } from "zustand";

interface GalaoPercentageStore {
  current: number;
  set: (v: number) => void;
}

export const useGalaoPercentage = create<GalaoPercentageStore>((set) => ({
  current: 0,
  set: (current) => set({ current }),
}));

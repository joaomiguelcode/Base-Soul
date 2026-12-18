import { create } from "zustand";

interface NuiFrame {
  current: number;
  set: (current: number) => void;
}

export const usePercentage = create<NuiFrame>((set: any) => ({
  current: 0,
  set: (current: number) => set({ current }),
}));

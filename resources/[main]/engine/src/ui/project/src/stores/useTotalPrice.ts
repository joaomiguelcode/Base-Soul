import { create } from "zustand";

interface TotalPriceFrame {
  current: number;
  set: (current: number) => void;
}

export const useTotalPrice = create<TotalPriceFrame>((set: any) => ({
  current: 0,
  set: (current: number) => set({ current }),
}));




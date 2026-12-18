import { create } from "zustand";

type Data = {
  description: string;
  pricePerLitro: number;
  galao?: boolean;
  nozzleOnVehicle?: boolean;
};

interface NuiFrame {
  current: Data;
  set: (current: Data) => void;
}

export const useNui = create<NuiFrame>((set: any) => ({
  current: {} as Data,
  set: (current: Data) => set({ current }),
}));

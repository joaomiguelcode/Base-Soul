import { create } from "zustand";

export type PumpMenuPayload = {
  open: boolean;
  precoCan: number;
  precoAmmo: number;
  precoKit: number;
  qtdAmmo: number;
  primaryMode: "abastecer" | "guardar";
  canDiscard: boolean;
};

const closed: PumpMenuPayload = {
  open: false,
  precoCan: 0,
  precoAmmo: 0,
  precoKit: 0,
  qtdAmmo: 0,
  primaryMode: "abastecer",
  canDiscard: false,
};

interface PumpMenuStore {
  data: PumpMenuPayload;
  setFromNui: (data: PumpMenuPayload) => void;
}

export const usePumpMenu = create<PumpMenuStore>((set) => ({
  data: closed,
  setFromNui: (incoming) =>
    set({
      data: incoming.open
        ? {
            open: true,
            precoCan: incoming.precoCan ?? 0,
            precoAmmo: incoming.precoAmmo ?? 0,
            precoKit: incoming.precoKit ?? 0,
            qtdAmmo: incoming.qtdAmmo ?? 0,
            primaryMode: incoming.primaryMode ?? "abastecer",
            canDiscard: incoming.canDiscard ?? false,
          }
        : closed,
    }),
}));

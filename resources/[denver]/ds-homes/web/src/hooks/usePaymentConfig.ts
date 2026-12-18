import { emit } from "@/utils/emit";

interface PaymentConfig {
  enabled: boolean;
  label?: string;
}

export function usePaymentConfig() {
  const { data } = emit<PaymentConfig>(
    "homes:getPaymentConfig",
    undefined,
    { enabled: true, label: "Coins" },
    { staleTime: 60000 }
  );

  return data || { enabled: false };
}

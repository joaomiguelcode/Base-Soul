import { Post } from "@/hooks/post";
import { Icons } from "@/components/Icons";
import { usePumpMenu } from "@/stores/usePumpMenu";
import { useCallback, useEffect, useRef, useState } from "react";

function fmtMoney(n: number) {
  return n.toLocaleString("pt-BR", {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  });
}

/** pt-BR usa ponto como milhar: 2004 → "2.004". Para quantidade usamos só dígitos. */
function fmtQty(n: number) {
  return Math.floor(Math.max(0, n)).toString();
}

const PURCHASE_COOLDOWN_MS = 3000;

export default function PumpMenu() {
  const data = usePumpMenu((s) => s.data);
  const [buying, setBuying] = useState(false);
  const [activeBuyEvent, setActiveBuyEvent] = useState<string | null>(null);
  const buyingRef = useRef(false);
  const cooldownTimerRef = useRef<ReturnType<typeof setTimeout> | null>(null);

  const resetBuyState = useCallback(() => {
    if (cooldownTimerRef.current) {
      clearTimeout(cooldownTimerRef.current);
      cooldownTimerRef.current = null;
    }
    buyingRef.current = false;
    setBuying(false);
    setActiveBuyEvent(null);
  }, []);

  const buy = useCallback((event: string) => {
    if (buyingRef.current) return;
    buyingRef.current = true;
    setBuying(true);
    setActiveBuyEvent(event);
    const releaseAt = Date.now() + PURCHASE_COOLDOWN_MS;

    Post.create<{ ok: boolean }>(event, {}, { ok: false }).finally(() => {
      const wait = Math.max(0, releaseAt - Date.now());
      cooldownTimerRef.current = setTimeout(() => {
        cooldownTimerRef.current = null;
        buyingRef.current = false;
        setBuying(false);
        setActiveBuyEvent(null);
      }, wait);
    });
  }, []);

  const buyLabel = (event: string, defaultLabel: string) =>
    buying && activeBuyEvent === event ? "Comprando..." : defaultLabel;

  const onClose = useCallback(() => {
    Post.create("PumpMenuClose", {}, { ok: true });
  }, []);

  useEffect(() => {
    if (!data.open) {
      resetBuyState();
    }
  }, [data.open, resetBuyState]);

  useEffect(() => {
    return () => {
      if (cooldownTimerRef.current) {
        clearTimeout(cooldownTimerRef.current);
      }
    };
  }, []);

  useEffect(() => {
    if (!data.open) return;
    const onKey = (e: KeyboardEvent) => {
      if (e.code === "Escape") {
        e.preventDefault();
        onClose();
      }
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [data.open, onClose]);

  if (!data.open) return null;

  const primaryLabel =
    data.primaryMode === "guardar" ? "Guardar bomba" : "Pegar bomba";

  return (
    <div className="pointer-events-none fixed inset-0 z-[100] flex items-center justify-center p-[clamp(0.5rem,2vmin,1rem)]">
      <div
        className="pointer-events-auto w-[min(34rem,calc(100vw-1.25rem))] overflow-hidden rounded-[1rem] border border-primary/25 bg-[#0D1018]/95"
        style={{
          boxShadow:
            "0 8px 32px rgba(0,0,0,0.7), inset 0 1px 0 rgba(255,255,255,0.05)",
        }}
      >
        <div className="h-[2px] w-full bg-gradient-to-r from-transparent via-primary/50 to-transparent" />
        <div className="flex flex-col gap-[0.875rem] p-[1.125rem]">
          <header className="flex items-start justify-between gap-[0.625rem]">
            <div className="flex min-w-0 flex-col gap-[0.25rem]">
              <h1 className="text-[0.75rem] font-black uppercase tracking-[0.12em] text-white/90">
                Posto de gasolina
              </h1>
              <p className="text-[0.5625rem] font-semibold uppercase tracking-[0.08em] text-primary/60">
                Escolha uma ação
              </p>
            </div>
            <button
              type="button"
              aria-label="Fechar"
              onClick={onClose}
              className="flex h-[1.75rem] w-[1.75rem] shrink-0 items-center justify-center rounded-full border border-white/10 bg-white/[0.06] text-white/50 transition-colors hover:text-white/80"
            >
              <Icons.ArrowBack />
            </button>
          </header>

          <div className="flex flex-col gap-[0.625rem]">
            <button
              type="button"
              onClick={() =>
                Post.create("PumpMenuRefuel", {}, { ok: true }).catch(() => {})
              }
              className="flex h-[2.75rem] w-full items-center justify-center rounded-[0.75rem] text-[0.75rem] font-black uppercase tracking-[0.06em] text-[#04080d]"
              style={{
                background:
                  "linear-gradient(135deg, rgb(0,229,255) 0%, rgb(0,195,225) 100%)",
                boxShadow:
                  "0 4px 18px rgba(0,229,255,0.2), inset 0 1px 0 rgba(255,255,255,0.18)",
              }}
            >
              {primaryLabel}
            </button>

            <div className="grid grid-cols-1 gap-[0.5rem] sm:grid-cols-2 sm:gap-[0.625rem]">
              <div className="flex min-h-[8.5rem] flex-col rounded-[0.75rem] border border-white/[0.08] bg-white/[0.03] p-[0.75rem]">
                <div className="flex flex-1 flex-col gap-[0.25rem]">
                  <span className="text-[0.5625rem] font-semibold uppercase tracking-[0.08em] text-white/40">
                    Galão (vazio)
                  </span>
                  <span className="text-[1rem] font-black tabular-nums text-white">
                    R$ {fmtMoney(data.precoCan)}
                  </span>
                </div>
                <button
                  type="button"
                  disabled={buying}
                  onClick={() => buy("PumpMenuBuyPetrolCan")}
                  className="mt-[0.625rem] flex h-[2.25rem] w-full shrink-0 items-center justify-center rounded-[0.5rem] border border-primary/35 text-[0.6875rem] font-bold uppercase tracking-[0.05em] text-primary transition-colors hover:bg-primary/10 disabled:cursor-not-allowed disabled:opacity-50"
                >
                  {buyLabel("PumpMenuBuyPetrolCan", "Comprar galão")}
                </button>
              </div>

              <div className="flex min-h-[8.5rem] flex-col rounded-[0.75rem] border border-white/[0.08] bg-white/[0.03] p-[0.75rem]">
                <div className="flex flex-1 flex-col gap-[0.125rem]">
                  <span className="text-[0.5625rem] font-semibold uppercase tracking-[0.08em] text-white/40">
                    Combustível (galão)
                  </span>
                  <span className="text-[1rem] font-black tabular-nums text-white">
                    R$ {fmtMoney(data.precoAmmo)}
                  </span>
                  <p className="text-[0.5rem] font-medium leading-snug text-white/35">
                    Quantidade: {fmtQty(data.qtdAmmo)} unidades
                  </p>
                </div>
                <button
                  type="button"
                  disabled={buying}
                  onClick={() => buy("PumpMenuBuyPetrolCanAmmo")}
                  className="mt-[0.625rem] flex h-[2.25rem] w-full shrink-0 items-center justify-center rounded-[0.5rem] border border-primary/35 text-[0.6875rem] font-bold uppercase tracking-[0.05em] text-primary transition-colors hover:bg-primary/10 disabled:cursor-not-allowed disabled:opacity-50"
                >
                  {buyLabel("PumpMenuBuyPetrolCanAmmo", "Comprar combustível")}
                </button>
              </div>
            </div>

            <div className="rounded-[0.75rem] border border-primary/30 bg-gradient-to-br from-primary/[0.08] to-transparent p-[0.875rem]">
              <div className="flex flex-wrap items-end justify-between gap-x-[0.75rem] gap-y-[0.25rem]">
                <div className="flex min-w-0 flex-col gap-[0.125rem]">
                  <span className="text-[0.625rem] font-black uppercase tracking-[0.1em] text-primary/90">
                    Kit completo
                  </span>
                  <span className="text-[0.5rem] font-medium uppercase tracking-[0.06em] text-white/40">
                    Galão vazio + {fmtQty(data.qtdAmmo)} un. combustível
                  </span>
                </div>
                <span className="text-[1.125rem] font-black tabular-nums text-white">
                  R$ {fmtMoney(data.precoKit)}
                </span>
              </div>
              <button
                type="button"
                disabled={buying}
                onClick={() => buy("PumpMenuBuyPetrolCanKit")}
                className="mt-[0.625rem] flex h-[2.5rem] w-full items-center justify-center rounded-[0.625rem] text-[0.75rem] font-black uppercase tracking-[0.06em] text-[#04080d] disabled:cursor-not-allowed disabled:opacity-50"
                style={{
                  background:
                    "linear-gradient(135deg, rgb(0,229,255) 0%, rgb(0,195,225) 100%)",
                  boxShadow:
                    "0 4px 16px rgba(0,229,255,0.25), inset 0 1px 0 rgba(255,255,255,0.2)",
                }}
              >
                {buyLabel("PumpMenuBuyPetrolCanKit", "Comprar kit completo")}
              </button>
            </div>

            <button
              type="button"
              disabled={!data.canDiscard}
              onClick={() =>
                Post.create("PumpMenuDiscard", {}, { ok: true }).catch(() => {})
              }
              className="flex h-[2.25rem] w-full items-center justify-center rounded-[0.75rem] border border-white/10 text-[0.6875rem] font-bold uppercase tracking-[0.05em] text-white/55 transition-colors enabled:hover:border-red-400/40 enabled:hover:text-red-300/90 disabled:cursor-not-allowed disabled:opacity-35"
            >
              Descartar galão
            </button>
          </div>
        </div>
        <div className="h-[1px] w-full bg-gradient-to-r from-transparent via-primary/15 to-transparent" />
      </div>
    </div>
  );
}

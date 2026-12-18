import { useNui } from "@/stores/useNui";
import { Icons } from "./Icons";
import { usePercentage } from "@/stores/usePercentage";
import { useTotalPrice } from "@/stores/useTotalPrice";
import { useGalaoPercentage } from "@/stores/useGalaoPercentage";
import { Post } from "@/hooks/post";
import { useState, useContext, useEffect } from "react";
import { VisibilityContext } from "@/providers/Visibility";
import { observe } from "@/hooks/observe";

const VIEWBOX_W = 168;
const VIEWBOX_H = 136;
const GAUGE_CX = 84;
const GAUGE_CY = 82;
const RADIUS = 62;
const CIRC = 2 * Math.PI * RADIUS;
const ARC_LEN = (240 / 360) * CIRC;
const STROKE = 8;

function ArcGauge({ pct }: { pct: number }) {
  const clamped = Math.max(0, Math.min(100, pct));
  const fillLen = (clamped / 100) * ARC_LEN;

  return (
    <div className="relative w-full max-w-[min(11rem,calc(100vw-2rem))]">
      <div className="relative aspect-[168/136] w-full">
        <svg
          viewBox={`0 0 ${VIEWBOX_W} ${VIEWBOX_H}`}
          className="absolute inset-0 h-full w-full"
          preserveAspectRatio="xMidYMid meet"
          style={{ overflow: "visible" }}
          aria-hidden
        >
        <defs>
          <linearGradient id="arcGaugeTrack" x1="0%" y1="0%" x2="100%" y2="0%">
            <stop offset="0%" stopColor="rgba(255,255,255,0.06)" />
            <stop offset="50%" stopColor="rgba(120,170,185,0.12)" />
            <stop offset="100%" stopColor="rgba(255,255,255,0.05)" />
          </linearGradient>
        </defs>
        {/* Track */}
        <circle
          cx={GAUGE_CX}
          cy={GAUGE_CY}
          r={RADIUS}
          fill="none"
          stroke="url(#arcGaugeTrack)"
          strokeWidth={STROKE}
          strokeLinecap="round"
          strokeDasharray={`${ARC_LEN} ${CIRC - ARC_LEN}`}
          transform={`rotate(150 ${GAUGE_CX} ${GAUGE_CY})`}
        />
        {/* Fill */}
        <circle
          cx={GAUGE_CX}
          cy={GAUGE_CY}
          r={RADIUS}
          fill="none"
          stroke="rgb(var(--main-color))"
          strokeWidth={STROKE}
          strokeLinecap="round"
          strokeDasharray={`${fillLen} ${CIRC - fillLen}`}
          transform={`rotate(150 ${GAUGE_CX} ${GAUGE_CY})`}
          style={{
            transition: "stroke-dasharray 0.45s cubic-bezier(0.33, 1, 0.68, 1)",
            filter:
              "drop-shadow(0 0 8px rgba(0, 229, 255, 0.85)) drop-shadow(0 0 14px rgba(0, 229, 255, 0.35))",
          }}
        />
        </svg>

        {/* Percent at circle center (arc interior); icon below, larger */}
        <div className="pointer-events-none absolute inset-0">
          <div
            className="absolute left-[52%] -translate-x-1/2 -translate-y-[1.5rem] text-center leading-none"
            style={{ top: `${(GAUGE_CY / VIEWBOX_H) * 100}%` }}
          >
            <span className="text-[1.875rem] font-black tabular-nums tracking-tight text-white drop-shadow-[0_2px_12px_rgba(0,0,0,0.45)]">
              {clamped}
              <span className="text-[1.25rem] font-bold text-white/45">%</span>
            </span>
          </div>
          <div
            className="absolute left-1/2 flex -translate-x-1/2 justify-center text-primary drop-shadow-[0_0_12px_rgba(0,229,255,0.5)] [&_svg]:h-[2rem] [&_svg]:w-[1.75rem]"
            style={{ top: `calc(${(GAUGE_CY / VIEWBOX_H) * 100}% + 1.6rem)` }}
          >
          </div>
        </div>
      </div>
    </div>
  );
}

export default function Interface() {
  const [isRunning, setIsRunning] = useState<boolean>(false);
  const { current: percentage } = usePercentage();
  const { current: nui } = useNui();
  const { current: totalPrice } = useTotalPrice();
  const { current: galaoPercentage } = useGalaoPercentage();
  const visibilityContext = useContext(VisibilityContext);

  useEffect(() => {
    if (visibilityContext?.visible) setIsRunning(false);
  }, [visibilityContext?.visible]);

  observe<boolean>('ui:running', setIsRunning);

  const clampedPercentage = Math.max(0, Math.min(100, percentage));

  const priceLitroFmt = (nui.pricePerLitro ?? 0).toLocaleString("pt-BR", {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2,
  });

  const totalFmt =
    totalPrice.toLocaleString("pt-BR", {
      minimumFractionDigits: 2,
      maximumFractionDigits: 2,
    }) || "0,00";

  const handleBack = () => {
    if (nui.galao) {
      Post.create("CloseGalaoUi", {}, { ok: true });
      visibilityContext?.setVisible(false);
    } else {
      setIsRunning(false);
      Post.create("Cancel", {}, { success: true });
      visibilityContext?.setVisible(false);
    }
  };

  const togglePump = () => {
    const next = !isRunning;
    setIsRunning(next);
    Post.create(next ? "Start" : "Cancel", {}, { success: true }).then(
      (res: { success: boolean }) => {
        if (!res?.success) setIsRunning(!next);
      }
    );
  };

  return (
    <main className="pointer-events-none fixed inset-y-0 left-0 z-10 flex max-h-screen items-center justify-end py-[clamp(0.5rem,2vmin,1.25rem)] pl-[clamp(0.5rem,2vmin,1rem)] pr-[clamp(0.75rem,3vmin,3.125rem)]">
      <div
        className="pointer-events-auto w-[min(21rem,calc(100vw-1.25rem))] max-h-[min(100svh-1rem,52rem)] overflow-x-hidden overflow-y-auto overscroll-contain rounded-[1rem] border border-primary/20"
        style={{
          boxShadow: isRunning
            ? undefined
            : "0 8px 32px rgba(0,0,0,0.65), inset 0 1px 0 rgba(255,255,255,0.04)",
          animation: isRunning ? "pulse-glow 2.5s ease-in-out infinite" : "none",
        }}
      >
        {/* Top accent line */}
        <div className="h-[2px] w-full bg-gradient-to-r from-transparent via-primary/55 to-transparent" />

        <div className="flex flex-col gap-[1rem] p-[1.125rem] bg-[#0D1018]/90">

          {/* Header */}
          <header className="flex items-start justify-between gap-[0.625rem]">
            <div className="flex min-w-0 flex-1 flex-col gap-[0.2rem]">
              <div className="flex items-center gap-[0.5rem]">
                <div className="flex h-[1.625rem] w-[1.625rem] shrink-0 items-center justify-center rounded-full bg-primary/12 text-primary">
                  <svg width="0.75rem" height="0.75rem" viewBox="0 0 12 12" fill="currentColor">
                    <rect x="1" y="3" width="6" height="8" rx="0.5" opacity="0.9" />
                    <rect x="7.5" y="5" width="3" height="5" rx="0.5" opacity="0.7" />
                    <rect x="2.5" y="1" width="3" height="3" rx="0.5" />
                  </svg>
                </div>
                <h1 className="text-[0.6875rem] font-black uppercase tracking-[0.14em] text-white/85">
                  Posto de gasolina
                </h1>
              </div>
              {nui.description ? (
                <p className="pl-[2.125rem] text-[0.5625rem] font-semibold uppercase tracking-[0.1em] text-primary/65">
                  {nui.description}
                </p>
              ) : null}
            </div>

            <button
              type="button"
              aria-label="Fechar"
              onClick={handleBack}
              className="flex h-[1.75rem] w-[1.75rem] shrink-0 items-center justify-center rounded-full border border-white/10 bg-white/[0.05] text-white/45"
              style={{ transition: "all 0.18s ease" }}
            >
              <Icons.ArrowBack />
            </button>
          </header>

          {/* Arc gauge */}
          <div className="flex flex-col items-center py-[0.125rem]">
            <ArcGauge pct={clampedPercentage} />
          </div>

          {/* Stat chips */}
          <div className="flex min-h-0 gap-[0.5rem]">
            <div className="flex min-h-[3.25rem] min-w-0 flex-1 flex-col justify-center rounded-[0.75rem] border border-white/[0.065] bg-white/[0.03] px-[0.875rem] py-[0.375rem]">
              <div className="flex w-full items-center justify-between">
                <div className="text-primary/70">
                  <Icons.CarTank />
                </div>
                <span className="truncate text-[0.9375rem] font-black tabular-nums text-white">
                  {clampedPercentage}%
                </span>
              </div>
              <p className="mt-[0.1875rem] text-right text-[0.5rem] font-semibold uppercase tracking-[0.1em] text-white/30">
                No tanque
              </p>
            </div>

            {nui.galao ? (
              <div className="flex min-h-[3.25rem] min-w-0 flex-1 flex-col justify-center rounded-[0.75rem] border border-white/[0.065] bg-white/[0.03] px-[0.875rem] py-[0.375rem]">
                <div className="flex w-full items-center justify-between">
                  <div className="text-primary/70">
                    <Icons.Money />
                  </div>
                  <span className="truncate text-[0.9375rem] font-black tabular-nums text-white">
                    {galaoPercentage}%
                  </span>
                </div>
                <p className="mt-[0.1875rem] text-right text-[0.5rem] font-semibold uppercase tracking-[0.1em] text-white/30">
                  No galão
                </p>
              </div>
            ) : (
              <div className="flex min-h-[3.25rem] min-w-0 flex-1 flex-col justify-center rounded-[0.75rem] border border-white/[0.065] bg-white/[0.03] px-[0.875rem] py-[0.375rem]">
                <div className="flex w-full items-center justify-between">
                  <div className="text-primary/70">
                    <Icons.Money />
                  </div>
                  <span className="truncate text-[0.9375rem] font-black tabular-nums text-white">
                    R$ {priceLitroFmt}
                  </span>
                </div>
                <p className="mt-[0.1875rem] text-right text-[0.5rem] font-semibold uppercase tracking-[0.1em] text-white/30">
                  Por litro
                </p>
              </div>
            )}
          </div>

          {/* Divider */}
          <div className="border-t border-white/[0.06]" />

          {/* Footer */}
          <div className="flex flex-col gap-[0.75rem]">
            {!nui.galao && (
              <div className="flex items-center justify-between">
                <span className="text-[0.5625rem] font-semibold uppercase tracking-[0.12em] text-white/35">
                  Total a pagar
                </span>
                <span className="text-[1.25rem] font-black tabular-nums text-white">
                  R$ {totalFmt}
                </span>
              </div>
            )}

            <button
              type="button"
              onClick={togglePump}
              className="flex h-[2.875rem] w-full items-center justify-center rounded-[0.75rem] text-[0.8125rem] font-black uppercase tracking-[0.08em]"
              style={{
                background: isRunning
                  ? "transparent"
                  : "linear-gradient(135deg, rgb(0,229,255) 0%, rgb(0,195,225) 100%)",
                border: isRunning ? "1.5px solid rgba(0,229,255,0.5)" : "none",
                color: isRunning ? "rgb(0,229,255)" : "#04080d",
                boxShadow: isRunning
                  ? "none"
                  : "0 4px 20px rgba(0,229,255,0.22), inset 0 1px 0 rgba(255,255,255,0.18)",
                transition: "all 0.2s ease",
              }}
            >
              {isRunning ? "Cancelar abastecimento" : "Iniciar abastecimento"}
            </button>

            {nui.nozzleOnVehicle && (
              <button
                type="button"
                onClick={() => Post.create("RemoveNozzle", {}, { ok: true })}
                className="flex h-[2.625rem] w-full items-center justify-center rounded-[0.75rem] text-[0.75rem] font-black uppercase tracking-[0.08em]"
                style={{
                  background: "transparent",
                  border: "1.5px solid rgba(255,80,80,0.45)",
                  color: "rgba(255,100,100,0.9)",
                  transition: "all 0.2s ease",
                }}
              >
                Retirar bomba
              </button>
            )}
          </div>
        </div>

        {/* Bottom accent */}
        <div className="h-[1px] w-full bg-gradient-to-r from-transparent via-primary/18 to-transparent" />
      </div>
    </main>
  );
}

import clsx from "clsx";
import { useEffect, useState } from "react";
import { isEnvBrowser } from "../utils/misc";

const FALLBACK_BACKGROUND =
  "linear-gradient(0deg, rgba(33, 202, 255, 0.25) 0%, rgba(33, 202, 255, 0.25) 100%), rgba(0, 0, 0, 0.55)";
const FALLBACK_STROKE = "#00A3FF";
const FALLBACK_ICON = "important.svg";

function sanitizeNotifyIconFile(name: unknown): string {
  if (typeof name !== "string") return FALLBACK_ICON;
  const trimmed = name.trim();
  if (!trimmed) return FALLBACK_ICON;
  const leaf = trimmed.replace(/^.*[/\\]/, "");
  if (!leaf || leaf.includes("..")) return FALLBACK_ICON;
  if (/[/\\]/.test(leaf)) return FALLBACK_ICON;
  if (!/^[\w.-]+$/.test(leaf)) return FALLBACK_ICON;
  return leaf;
}

export interface NotifyProps {
  title: string;
  description: string;
  type: string;
  time: number;
  background?: string;
  stroke?: string;
  icon?: string;
  iconLarge?: boolean;
  onExpire?: () => void;
}

export default function Notify({
  description,
  title,
  time,
  onExpire,
  background,
  stroke,
  icon,
  iconLarge,
}: NotifyProps) {
  const [visible, setVisible] = useState(isEnvBrowser());

  const bg = background?.trim() ? background : FALLBACK_BACKGROUND;
  const ring = stroke?.trim() ? stroke : FALLBACK_STROKE;
  const iconFile = sanitizeNotifyIconFile(icon);
  const iconSrc = `./assets/notify/${iconFile}`;
  const largeIcon = iconLarge === true;

  useEffect(() => {
    setVisible(true);
    const timer = setTimeout(() => {
      setVisible(false);
      onExpire?.();
    }, time * 1000);
    return () => clearTimeout(timer);
  }, []);

  if (!visible) return <></>;

  return (
    <div
      className={clsx(
        "max-w-[19rem] animate-fade-left py-[1.2188rem] px-3 min-h-[4.44rem] items-start flex gap-2 rounded "
      )}
      style={{ background: bg }}
    >
      <div className="w-[2rem] h-[2rem] relative">
        <svg className="tt" fill="none" xmlns="http://www.w3.org/2000/svg">
          <path
            style={{ animation: `progressNotify ${time}s ease` }}
            d="M16 0.7C18.0092 0.7 19.9988 1.09575 21.8551 1.86464C23.7113 2.63354 25.398 3.76053 26.8187 5.18127C28.2395 6.602 29.3665 8.28866 30.1354 10.1449C30.9043 12.0012 31.3 13.9908 31.3 16C31.3 18.0092 30.9043 19.9988 30.1354 21.8551C29.3665 23.7113 28.2395 25.398 26.8187 26.8187C25.398 28.2395 23.7113 29.3665 21.8551 30.1354C19.9988 30.9043 18.0092 31.3 16 31.3C13.9908 31.3 12.0012 30.9043 10.1449 30.1354C8.28866 29.3665 6.602 28.2395 5.18126 26.8187C3.76053 25.398 2.63354 23.7113 1.86464 21.8551C1.09574 19.9988 0.699999 18.0092 0.7 16C0.700001 13.9908 1.09575 12.0012 1.86465 10.1449C2.63354 8.28865 3.76054 6.602 5.18127 5.18126C6.60201 3.76052 8.28867 2.63354 10.145 1.86464C12.0012 1.09574 13.9908 0.699999 16 0.7L16 0.7Z"
            stroke={ring}
            pathLength={100.01}
            strokeDasharray={100.01}
            strokeWidth="1.4"
          />
        </svg>
        <img
          className={clsx(
            "absolute top-1/2 left-1/2 -translate-x-1/2 -translate-y-1/2 transform",
            largeIcon ? "w-10" : "w-5"
          )}
          src={iconSrc}
          alt=""
        />
      </div>
      <div className="">
        <h1 className="text-sm font-semibold text-white">{title}</h1>
        <p className="text-xs text-white" dangerouslySetInnerHTML={{ __html: description }} />
      </div>
    </div>
  );
}

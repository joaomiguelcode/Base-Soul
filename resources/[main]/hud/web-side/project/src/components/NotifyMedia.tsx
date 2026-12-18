import { useEffect, useState } from "react";
import { isEnvBrowser } from "../utils/misc";

export type NotifyMediaSize = 'small' | 'medium' | 'large';

const imageSizeMap: Record<NotifyMediaSize, { height: string; width: string }> = {
  small:  { height: '8rem',  width: '19rem' },
  medium: { height: '14rem', width: '19rem' },
  large:  { height: '22rem', width: '26rem' },
};

export interface NotifyMediaProps {
  title: string;
  description: string;
  image: string;
  bgColor: string;
  time: number;
  size?: NotifyMediaSize;
  preview?: boolean;
}

function hexToRgba(hex: string, alpha: number): string {
  const clean = hex.replace('#', '');
  const r = parseInt(clean.substring(0, 2), 16);
  const g = parseInt(clean.substring(2, 4), 16);
  const b = parseInt(clean.substring(4, 6), 16);
  if (isNaN(r) || isNaN(g) || isNaN(b)) return `rgba(33, 202, 255, ${alpha})`;
  return `rgba(${r}, ${g}, ${b}, ${alpha})`;
}

export default function NotifyMedia({ title, description, image, bgColor, time, size = 'medium', preview }: NotifyMediaProps) {
  const [visible, setVisible] = useState(preview || isEnvBrowser());

  useEffect(() => {
    if (preview) return;
    setVisible(true);
    const t = setTimeout(() => setVisible(false), time * 1000);
    return () => clearTimeout(t);
  }, []);

  if (!visible) return <></>;

  const rgba = hexToRgba(bgColor, 0.25);
  const bg = `linear-gradient(0deg, ${rgba} 0%, ${rgba} 100%), rgba(0, 0, 0, 0.55)`;

  return (
    <div
      className="animate-fade-left rounded overflow-hidden"
      style={{ background: bg, width: imageSizeMap[size].width }}
>
      <div className="flex gap-2 py-[1.2188rem] px-3 items-start">
        <div className="w-[2rem] h-[2rem] relative shrink-0">
          <svg className="tt" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path
              style={{ animation: preview ? 'none' : `progressNotify ${time}s ease` }}
              d="M16 0.7C18.0092 0.7 19.9988 1.09575 21.8551 1.86464C23.7113 2.63354 25.398 3.76053 26.8187 5.18127C28.2395 6.602 29.3665 8.28866 30.1354 10.1449C30.9043 12.0012 31.3 13.9908 31.3 16C31.3 18.0092 30.9043 19.9988 30.1354 21.8551C29.3665 23.7113 28.2395 25.398 26.8187 26.8187C25.398 28.2395 23.7113 29.3665 21.8551 30.1354C19.9988 30.9043 18.0092 31.3 16 31.3C13.9908 31.3 12.0012 30.9043 10.1449 30.1354C8.28866 29.3665 6.602 28.2395 5.18126 26.8187C3.76053 25.398 2.63354 23.7113 1.86464 21.8551C1.09574 19.9988 0.699999 18.0092 0.7 16C0.700001 13.9908 1.09575 12.0012 1.86465 10.1449C2.63354 8.28865 3.76054 6.602 5.18127 5.18126C6.60201 3.76052 8.28867 2.63354 10.145 1.86464C12.0012 1.09574 13.9908 0.699999 16 0.7L16 0.7Z"
              stroke={bgColor}
              pathLength={100.01}
              strokeDasharray={100.01}
              strokeWidth="1.4"
            />
          </svg>
          <svg
            className="w-4 h-4 absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2"
            fill="none"
            viewBox="0 0 24 24"
            stroke={bgColor}
            strokeWidth="1.8"
          >
            <path strokeLinecap="round" strokeLinejoin="round" d="M14.857 17.082a23.848 23.848 0 005.454-1.31A8.967 8.967 0 0118 9.75v-.7V9A6 6 0 006 9v.75a8.967 8.967 0 01-2.312 6.022c1.733.64 3.56 1.085 5.455 1.31m5.714 0a24.255 24.255 0 01-5.714 0m5.714 0a3 3 0 11-5.714 0" />
          </svg>
        </div>
        <div className="flex-1 min-w-0">
          <h1 className="text-sm text-white font-semibold">{title}</h1>
          <p className="text-white text-xs break-words" dangerouslySetInnerHTML={{ __html: description }} />
        </div>
      </div>
      {image && (
        <div className="px-3 pb-3">
          <img
            src={image}
            alt=""
            className="w-full object-cover rounded"
            style={{
              height: imageSizeMap[size].height,
              border: `1px solid ${hexToRgba(bgColor, 0.3)}`,
            }}
          />
        </div>
      )}
    </div>
  );
}

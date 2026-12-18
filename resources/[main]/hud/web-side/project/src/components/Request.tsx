import { useState, useEffect } from "react";
import { isEnvBrowser } from "../utils/misc";
import { useNuiEvent } from "../hooks/useNuiEvent";
import { fetchNui } from "../utils/fetchNui";

export default function Request() {
  const [message, setMessage] = useState("Mensagem");
  const [title, setTitle] = useState("Titulo");
  const [visible, setVisible] = useState(isEnvBrowser());
  const [duration, setDuration] = useState(15);
  const [requestTick, setRequestTick] = useState(0);

  useNuiEvent("show:Request", (data) => {
    setVisible(true);
    setMessage(data.message);
    setTitle(data.title);
    const raw = data.duration;
    const n = typeof raw === "number" ? raw : Number(raw);
    setDuration(Number.isFinite(n) && n > 0 ? Math.min(600, Math.max(3, n)) : 15);
    setRequestTick(typeof data.tick === "number" ? data.tick : Date.now());
  });

  useNuiEvent("hide:Request", () => {
    setVisible(false);
  });

  useEffect(() => {
    if (!visible) return;

    const handleKeyDown = (e: KeyboardEvent) => {
      const key = e.key.toLowerCase();
      if (key === "y") {
        fetchNui("RequestAccept");
      } else if (key === "u") {
        fetchNui("RequestDecline");
      }
    };

    window.addEventListener("keydown", handleKeyDown);
    return () => window.removeEventListener("keydown", handleKeyDown);
  }, [visible]);

  if (!visible) return <></>;

  return (
    <div className="w-[30.31rem] min-h-[9.81rem] rounded bg-black/30 animate-fade flex flex-col justify-center px-6 absolute top-[90%] left-1/2 transform -translate-x-1/2 -translate-y-1/2">
      <div className="w-full flex items-center justify-between">
        <p className="text-white font-semibold">{title}</p>
      </div>
      <p className="h-[2.81rem] text-white text-xs mt-2" dangerouslySetInnerHTML={{ __html: message }}></p>
      <div className="flex items-center justify-between mt-2">
        <div className="flex gap-2">
          <span
            onClick={() => fetchNui("RequestAccept")}
            className="text-[0.65rem] text-green-400 font-semibold bg-green-400/10 px-2 py-0.5 rounded cursor-pointer hover:bg-green-400/20 transition-colors"
          >
            Y - ACEITAR
          </span>
          <span
            onClick={() => fetchNui("RequestDecline")}
            className="text-[0.65rem] text-red-400 font-semibold bg-red-400/10 px-2 py-0.5 rounded cursor-pointer hover:bg-red-400/20 transition-colors"
          >
            U - RECUSAR
          </span>
        </div>
      </div>
      <div className="mt-3 w-full h-[.375rem] bg-white/10 rounded">
        <div
          key={requestTick}
          style={{ animation: `progress ${duration}s linear forwards` }}
          className="h-full rounded bg-primary"
        />
      </div>
    </div>
  );
}

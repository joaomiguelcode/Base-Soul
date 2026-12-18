import clsx from "clsx";
import { useEffect, useState } from "react";
import { isEnvBrowser } from "../utils/misc";

export interface NotifyItemsProps {
  index: string;
  amount: number;
  name: string;
  type: "received" | "removed";
  time: number;
  onExpire?: () => void;
}

export default function NotifyItens({
  amount,
  index,
  name,
  type,
  time,
  onExpire,
}: NotifyItemsProps) {
  const [visible, setVisible] = useState(isEnvBrowser());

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
    <div className="w-24 h-24 rounded animate-fade-right relative flex flex-col items-center justify-center bg-black/30">
      <div
        className={clsx(
          "h-[1.63rem] w-[4.8rem] bg-green-500 rounded bg-opacity-75 absolute left-2 -top-2 grid place-items-center",
          { "!bg-red-500": type === "removed" },
        )}
      >
        <p className="text-xs text-white font-semibold">
          {type === "received" ? "RECEBIDO" : "REMOVIDO"}
        </p>
      </div>
      <img
        className=" h-[2.52rem] mt-3"
        src={`http://images.soulrpgg.com.br/soulimages/newImages/${index}.png`}
        alt=""
      />
      <div className="flex w-full justify-between items-center px-1 mt-2">
        <p className="text-xs text-white font-semibold">{name}</p>
        <p className="text-xs text-white">{amount}</p>
      </div>
    </div>
  );
}

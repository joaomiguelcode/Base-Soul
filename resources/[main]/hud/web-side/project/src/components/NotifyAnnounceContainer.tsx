import { useState } from "react";
import NotifyAnnounce, { NotifyAnnounceProps } from "./NotifyAnnounce";
import { useNuiEvent } from "../hooks/useNuiEvent";

export default function NotifyAnnounceContainer() {
  const [cards, setCards] = useState<NotifyAnnounceProps[]>([]);

  useNuiEvent("create:announce", (data) => {
    setCards((prev) => [...prev, data]);
  });

  return (
    <div className="w-screen h-screen">
      <div className="absolute right-[2.875rem] flex flex-col gap-[10px] top-[20.9375rem]">
        {cards?.map((data, index) => (
          <NotifyAnnounce key={index} {...data} />
        ))}
      </div>
    </div>
  );
}

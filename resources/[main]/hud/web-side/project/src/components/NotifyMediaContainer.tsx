import { useState } from "react";
import NotifyMedia, { NotifyMediaProps } from "./NotifyMedia";
import { useNuiEvent } from "../hooks/useNuiEvent";

export default function NotifyMediaContainer() {
  const [cards, setCards] = useState<NotifyMediaProps[]>([]);

  useNuiEvent<NotifyMediaProps>("create:notifyMedia", (data) => {
    setCards(prev => [...prev, data]);
  });

  return (
    <div className="w-screen h-screen">
      <div className="absolute right-[2.875rem] flex flex-col gap-3 top-[20.9375rem]">
        {cards.map((data, index) => (
          <NotifyMedia key={index} {...data} />
        ))}
      </div>
    </div>
  );
}

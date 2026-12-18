import { useState } from "react";
import Notify, { NotifyProps } from "./Notify";
import { useNuiEvent } from "../hooks/useNuiEvent";

type NotifyCard = NotifyProps & { id: number };

export default function NotifyContainer() {
  const [cards, setCards] = useState<NotifyCard[]>([]);

  useNuiEvent("create:notify", (data: NotifyProps) => {
    setCards(prev => [...prev, { ...data, id: Date.now() + Math.random() }]);
  });

  const removeCard = (id: number) => {
    setCards(prev => prev.filter(card => card.id !== id));
  };

  return (
    <div className="w-screen h-screen">
      <div className="absolute right-[2.875rem] flex flex-col gap-3 top-[20.9375rem]">
        {cards.map((data) => (
          <Notify key={data.id} {...data} onExpire={() => removeCard(data.id)} />
        ))}
      </div>
    </div>
  );
}

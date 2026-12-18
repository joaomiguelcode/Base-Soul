import { useState } from "react";
import NotifyItens, { NotifyItemsProps } from "./NotifyItens";
import { useNuiEvent } from "../hooks/useNuiEvent";

type NotifyItemCard = NotifyItemsProps & { id: number };

export default function NotifyItensContainer () {
  const [cards, setCards] = useState<NotifyItemCard[]>([])

  useNuiEvent('create:notifyItem', (data: NotifyItemsProps) => {
    setCards(prev => [...prev, { ...data, id: Date.now() + Math.random() }])
  })

  const removeCard = (id: number) => {
    setCards(prev => prev.filter(card => card.id !== id))
  }

  return (
    <div className="h-screen  w-screen ">
      <div className="absolute bottom-[2.875rem] right-[24rem] flex flex-col gap-6">
        { cards.map((data) => <NotifyItens key={data.id} {...data} onExpire={() => removeCard(data.id)}/>) }
      </div>
    </div>
  )
}
import { useState } from "react";
import Notify, { NotifyProps } from "./Notify";
import { useNuiEvent } from "../hooks/useNuiEvent";
import { debugData } from "../utils/debugData";
import NotifyEvent, { NotifyEventProps } from "./NotifyEvent";



debugData([
  {
    action: 'create:notifyEvent',
    data: {
      title: 'Teste',
      description: 'Jorem ipsum dolor sit amet, consectetur adipiscing elit. Nunc vulputate libero et velit interdum, ac aliquet odio mattis. Class aptent taciti sociosqu ad litora torquent per conubia nostra, per inceptos himenaeos.',
      time: 25,
      coords: { x: 2, z: 3, y: 10 },
      keybind: 'aperte F3 e click no PIN para marcar no seu mapa.'
    },
  }
])




export default function NotifyEventContainer () {
  const [cards, setCards] = useState<NotifyEventProps[]>([])


  useNuiEvent('create:notifyEvent', (data) => {
    setCards([...cards, data])
  })

  return (
    <div className="w-screen h-screen">
      <div className="absolute right-[2.875rem] flex flex-col gap-3 top-[20.9375rem]">
        { cards?.map((data, index) => <NotifyEvent key={index} {...data}/>) }
      </div>
    </div>
  )
}
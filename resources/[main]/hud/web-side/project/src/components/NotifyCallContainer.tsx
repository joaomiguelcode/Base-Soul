import { useState } from "react";
import NotifyCall, { NotifyCallProps } from "./NotifyCall";
import { useNuiEvent } from "../hooks/useNuiEvent";
import { debugData } from "../utils/debugData";

debugData([
  {
    action: 'create:notifyCall',
    data: {
      title: 'Teste',
      description: 'tsdgsdgsg',
      type: 'alert',
      time: 5,
    }
  }
])

export default function NotifyCallContainer () {
  const [cards, setCards] = useState<NotifyCallProps[]>([])

  useNuiEvent('create:notifyCall', (data) => {
    setCards([...cards, data])
  })

  return (
    <div className="w-screen h-screen">
      <div className="absolute right-[2.9737rem] top-[13.625rem]">
        { cards?.map((data, index) => <NotifyCall key={index} {...data}/>) }
      </div>
    </div>
  )
}
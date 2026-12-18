import { useState } from "react"
import { useNuiEvent } from "../hooks/useNuiEvent"

interface Props {
  street: string;
  neighboorhood: string;
}

export default function Location () {
  const [location, setLocation] = useState({ neighboorhood: "Sandy Shores", street: "Em algum lugar por ai." } as Props)

  useNuiEvent('edit:location', setLocation)

  return (
    <div className="flex items-center absolute bottom-[16.88rem] left-[3.12rem] gap-4 animate-fade-right px-3">
      <div className="flex items-start px-3 flex-col rounded h-[3rem] justify-center bg-black/30">
        <h6 className="text-sm text-white font-semibold">{location.neighboorhood}</h6>
        <p className="text-xs text-white">{location.street}</p>
      </div>
    </div>
  )
}
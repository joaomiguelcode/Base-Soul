import { useState } from "react"
import { isEnvBrowser } from "../utils/misc"
import { useNuiEvent } from "../hooks/useNuiEvent"
import { debugData } from "../utils/debugData"

/* debugData([{
  action: 'hoverfy', 
  data: {
    message: 'Pressione para abrir o banco',
    hoverfy: true
  }
}]) */

export default function Hoverfy () {
  const [visible, setVisible] = useState(false)
  const [text, setText] = useState('')


  useNuiEvent('hoverfy', (data) => {
    setVisible(data.hoverfy)
    setText(data.message)
  })

  if (!visible) return <></>


  return (
    <div className="absolute top-[90%] left-1/2 transform -translate-x-1/2 -translate-y-1/2 rounded flex items-center gap-4 p-[.375rem] p-2 bg-black/30">
      <div className="w-[3.125rem] h-[3.125rem] bg-white/10 grid place-items-center">
        <p className="text-white font-semibold text-2xl">E</p>
      </div>
      <p className="text-white font-semibold text-sm">{text}</p>
    </div>
  )
}
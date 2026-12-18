import { useState } from "react"
import { useNuiEvent } from "../hooks/useNuiEvent"
import { isEnvBrowser } from "../utils/misc";

export default function Coupom () {
  const [visible, setVisible] = useState(isEnvBrowser());
  const [coupom, setCoupom] = useState('https://cdn.discordapp.com/attachments/1029991889933447199/1203803662980223027/image.png?ex=65d26c86&is=65bff786&hm=826c87f376eb45999dffb2471c9034ddd0345dd0e7eb1696202649e9b6e3cb5f&')

  
  useNuiEvent('show:coupom', () => setVisible(true));
  useNuiEvent('hide:coupom', () => setVisible(false));

  useNuiEvent('edit:coupom', setCoupom);



  if (!visible) return <></>

  return (
    <div className="flex animate-fade items-center flex-col left-0 absolute bottom-[30.8125rem]">
      <img src={coupom} alt="" />
      <p className="mt-4 text-white/40 text-[.63rem]">/cupom para desativar.</p>
    </div>
  )
}
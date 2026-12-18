import clsx from "clsx";
import { useEffect, useState } from "react";
import { isEnvBrowser } from "../utils/misc";
import { fetchNui } from "../utils/fetchNui";

export interface NotifyEventProps {
  title: string;
  description: string;
  time: number;
  coords: {
    x: number,
    z: number,
    y: number,
  },
  keybind: string
}

export default function NotifyEvent({ description, title, time, coords, keybind }: NotifyEventProps) {
  const [visible, setVisible] = useState(isEnvBrowser())


  useEffect(() => {
    setVisible(true)
    setTimeout(() => {
      setVisible(false)
    }, time * 1000)
  }, [])

  if (!visible) return <></>

  return (
    <div className="flex flex-col gap-3 items-center">
      <div className={clsx('max-w-[19rem] animate-fade-left py-[1.2188rem] px-3 min-h-[4.44rem] items-center flex gap-4 rounded ')} style={{ background: 'linear-gradient(90deg, rgba(255, 0, 104, 0.35) 0%, rgba(0, 148, 255, 0.35) 54%, rgba(196, 62, 243, 0.35) 100%), linear-gradient(0deg, rgba(0, 0, 0, 0.45) 0%, rgba(0, 0, 0, 0.45) 100%), rgba(255, 0, 104, 0.35)' }}>
        <div className="w-[2rem] h-[2rem] relative">
          <svg className="tt w-fit h-fit" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path style={{ animation: `progressNotify ${time}s ease` }} d="M16 0.7C18.0092 0.7 19.9988 1.09575 21.8551 1.86464C23.7113 2.63354 25.398 3.76053 26.8187 5.18127C28.2395 6.602 29.3665 8.28866 30.1354 10.1449C30.9043 12.0012 31.3 13.9908 31.3 16C31.3 18.0092 30.9043 19.9988 30.1354 21.8551C29.3665 23.7113 28.2395 25.398 26.8187 26.8187C25.398 28.2395 23.7113 29.3665 21.8551 30.1354C19.9988 30.9043 18.0092 31.3 16 31.3C13.9908 31.3 12.0012 30.9043 10.1449 30.1354C8.28866 29.3665 6.602 28.2395 5.18126 26.8187C3.76053 25.398 2.63354 23.7113 1.86464 21.8551C1.09574 19.9988 0.699999 18.0092 0.7 16C0.700001 13.9908 1.09575 12.0012 1.86465 10.1449C2.63354 8.28865 3.76054 6.602 5.18127 5.18126C6.60201 3.76052 8.28867 2.63354 10.145 1.86464C12.0012 1.09574 13.9908 0.699999 16 0.7L16 0.7Z" stroke={'#FF00C7'} pathLength={100.01} strokeDasharray={100.01} strokeWidth="1.4" />
          </svg>
          <img className="w-4 absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2" src="./assets/icons/party.svg" alt="" />
        </div>
        <div className="">
          <h1 className="text-sm text-white font-semibold leading-2">{title}</h1>
          <div className="flex items-center gap-6">
            <p className="text-white text-xs" dangerouslySetInnerHTML={{ __html: description }} />
            <img className="cursor-pointer w-8 h-8 relative z-20" onClick={() => { fetchNui('selectEvent', { coords }), setVisible(false) }} src="./assets/icons/event.svg" alt="" />
          </div>
          <p className="uppercase text-white text-[.6rem] mt-4 font-semibold text-center">{keybind}</p>
        </div>
      </div>
    </div>
  )
}
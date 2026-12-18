import { useState } from "react"
import Speedometer from "./Speedometer"
import { TbGasStation } from "react-icons/tb";
import { IoSettingsOutline } from "react-icons/io5";
import { PiHeadlights } from "react-icons/pi";
import clsx from "clsx";
import { useNuiEvent } from "../hooks/useNuiEvent";
import { UnlockIcon } from "lucide-react";
import { isEnvBrowser } from "../utils/misc";


export default function Vehicle () {
  const [vehicleRPM, setVehicleRPM] = useState(50)
  const [seatBealt, setSeatBelt] = useState(true)
  const [locked, setLocked] = useState(false)
  const [engine ,setEngine] = useState(false)
  const [kmh, setKmh] = useState(100)
  const [visible, setVisible] = useState(isEnvBrowser())
  const [fuel, setFuel] = useState(30)
  const [nitro, setNitro] = useState(isEnvBrowser() ? 65 : 0)

  useNuiEvent('show:vehicleHud', (data) => {
    setVehicleRPM(data.rpm)
    setKmh(data.kmh)
    setEngine(data.engine)
    setSeatBelt(data.seatbelt)
    setLocked(data.locked)
    setFuel(data.fuel)
    setNitro(data.nitro || 0)
    setVisible(true)
  })

  useNuiEvent('hide:vehicleHud', () => setVisible(false))

  if (!visible) return <></>


  return (
    <div className="absolute right-[2.875rem] bottom-[88px] animate-fade">
      <div className="relative">
        <img className="absolute top-[1.8rem] left-[1.7rem]" src="./assets/icons/Pointers.png" alt="" />
        <Speedometer rpm={vehicleRPM}/>
        <div className="absolute top-[5.3rem] left-[4.4rem] flex flex-col items-center">
          <div className="w-[6.6rem] text-center">
            <p className="text-[3.45rem] text-white font-bold leading-10"><span className="text-white/20">{kmh < 9 ? '00' : (kmh > 9 && kmh < 100 ? '0' : '')}</span>{kmh}</p>
          </div>
          <p className="text-white/50 font-bold mt-2">KM/H</p>
        </div>
        <div style={{ zoom: '.9' }} className="flex items-center gap-3 absolute bottom-[1.3rem] left-[5.5rem]">
          <svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path fillRule="evenodd" clipRule="evenodd" d="M15.7752 1.27907C15.6502 1.15403 15.4806 1.08378 15.3038 1.08377C15.127 1.08376 14.9574 1.15399 14.8324 1.27902L12.7822 3.32905C12.778 3.33298 12.7739 3.33698 12.7699 3.34104C12.7658 3.34513 12.7618 3.34927 12.7578 3.35344L10.724 5.38711C10.7182 5.39247 10.7125 5.39796 10.7069 5.40357C10.7013 5.40919 10.6958 5.41489 10.6904 5.42066L9.1014 7.00958C8.84924 6.83038 8.54591 6.73227 8.23247 6.73227C7.83472 6.73227 7.45326 6.89025 7.17197 7.17145L7.1719 7.17152L5.99311 8.35032L3.63658 10.7068L3.63648 10.7069C3.49717 10.8462 3.38666 11.0116 3.31126 11.1936C3.23584 11.3756 3.19702 11.5707 3.19702 11.7677C3.19702 11.9648 3.23584 12.1599 3.31126 12.3419C3.35448 12.4462 3.40923 12.545 3.47432 12.6366L1.279 14.832C1.01865 15.0923 1.01865 15.5144 1.279 15.7748L4.22525 18.721C4.4856 18.9814 4.90771 18.9814 5.16806 18.721L7.36335 16.5257C7.61555 16.705 7.91895 16.8032 8.23247 16.8032C8.63022 16.8032 9.01168 16.6452 9.29297 16.364L9.29304 16.3639L11.6362 14.0208L11.6506 14.0068L11.6645 13.9925L12.8284 12.8286L12.8285 12.8285C12.9678 12.6892 13.0783 12.5239 13.1537 12.3419C13.2291 12.1599 13.2679 11.9648 13.2679 11.7677C13.2679 11.5707 13.2291 11.3756 13.1537 11.1936C13.1105 11.0893 13.0557 10.9904 12.9906 10.8988L18.721 5.16808C18.9813 4.90774 18.9813 4.48567 18.721 4.22532L15.7752 1.27907ZM11.5773 11.3414C11.5818 11.3462 11.5864 11.3509 11.5911 11.3556C11.5958 11.3603 11.6005 11.3649 11.6053 11.3694L11.8856 11.6497L11.8857 11.6498C11.9012 11.6653 11.9135 11.6837 11.9219 11.7039C11.9303 11.7242 11.9346 11.7458 11.9346 11.7677C11.9346 11.7896 11.9303 11.8113 11.9219 11.8315C11.9135 11.8517 11.9012 11.8701 11.8857 11.8856L11.8856 11.8857L11.1789 12.5925L9.7646 11.1784L10.5895 10.3536L11.5773 11.3414ZM12.0627 9.94116L13.1819 8.82182L11.1785 6.81813L10.0591 7.93754L11.0605 8.93896L11.061 8.93947L11.0614 8.93992L12.0627 9.94116ZM12.1214 5.87535L14.1247 7.87897L15.2444 6.75921L13.2413 4.75552L12.1214 5.87535ZM14.1841 3.81275L16.1872 5.81637L17.3068 4.69667L15.3037 2.69326L14.1841 3.81275ZM6.40572 15.5977L4.40228 13.5943L2.69322 15.3034L4.69666 17.3068L6.40572 15.5977ZM8.64482 8.40891L8.3503 8.1144L8.35023 8.11433C8.31898 8.08313 8.27663 8.06561 8.23247 8.06561C8.18831 8.06561 8.14595 8.08313 8.11471 8.11433L8.11464 8.1144L7.4074 8.82164L8.82171 10.2357L9.64671 9.41081L8.64482 8.40891ZM8.82173 12.1212L10.2361 13.5353L8.3503 15.421C8.31905 15.4523 8.27666 15.4698 8.23247 15.4698C8.18828 15.4698 8.14589 15.4523 8.11464 15.421L4.57929 11.8857L4.57919 11.8856C4.56371 11.8701 4.55143 11.8517 4.54305 11.8315C4.53467 11.8113 4.53035 11.7896 4.53035 11.7677C4.53035 11.7458 4.53467 11.7241 4.54305 11.7039C4.55143 11.6837 4.56371 11.6653 4.57919 11.6498L4.57929 11.6497L6.46459 9.76444L7.87883 11.1784L7.17193 11.8852C6.91156 12.1456 6.91153 12.5677 7.17186 12.828C7.4322 13.0884 7.85431 13.0884 8.11467 12.8281L8.82173 12.1212Z" fill={seatBealt ? '#28C76F' : '#DF6B6B'} fillOpacity={seatBealt ? '1' : "0.45"}/>
          </svg>
          <svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path d="M5.83337 3.33334V5.00001H8.33337V6.66668H5.83337L4.16671 8.33334V10.8333H2.50004V8.33334H0.833374V15H2.50004V12.5H4.16671V15H6.66671L8.33337 16.6667H15V13.3333H16.6667V15.8333H19.1667V7.50001H16.6667V10H15V6.66668H10V5.00001H12.5V3.33334H5.83337Z" fill="white" fillOpacity={engine ? '1' : "0.45"}/>
          </svg>
          <svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
           <path d="M15.8333 11.6667H13.3333V13.3333H15.8333V11.6667ZM18.3333 17.5H2.5V9.16667L9.16667 2.5H17.5C17.721 2.5 17.933 2.5878 18.0893 2.74408C18.2455 2.90036 18.3333 3.11232 18.3333 3.33333V17.5ZM9.85833 4.16667L4.85833 9.16667H16.6667V4.16667H9.85833Z" fill="white" fillOpacity={locked ? '1' : "0.45"}/>
          </svg>
        </div>
        <img style={{ zoom: '1.07' }} className="absolute rotate-[-2deg] w-[2.99306rem] left-[11.3rem] bottom-[.3rem]" src="./assets/icons/redLine.svg" alt="" />
      </div>
      <svg className="absolute bottom-[-0.5rem] left-[-1.8rem]" width="46" height="167" viewBox="0 0 46 167" fill="none" xmlns="http://www.w3.org/2000/svg">
        <path d="M42 163C22.5386 142.546 9.77032 116.118 5.54106 87.5362C1.3118 58.9541 5.84067 29.6989 18.473 4" stroke="black" strokeOpacity={.4} strokeWidth="7" strokeLinecap="round" strokeLinejoin="round"/>
        <path style={{ transition: 'all .25s ease', strokeDashoffset: (100 - fuel) }} d="M42 163C22.5386 142.546 9.77032 116.118 5.54106 87.5362C1.3118 58.9541 5.84067 29.6989 18.473 4" stroke="url(#paint0_linear_288_6)" pathLength="100.01" strokeDasharray="100.01" strokeWidth="7" strokeLinecap="round" strokeLinejoin="round"/>
        <defs>
          <linearGradient id="paint0_linear_288_6" x1="144" y1="43.5" x2="144" y2="199" gradientUnits="userSpaceOnUse">
          <stop stopColor="#F0C016"/>
          <stop offset="1" stopColor="#F01616" stopOpacity="0"/>
          </linearGradient>
        </defs>
      </svg>
      <svg className="absolute bottom-[11rem] left-[-.7rem]" width="22" height="22" viewBox="0 0 22 22" fill="none" xmlns="http://www.w3.org/2000/svg">
        <path d="M20.7109 5.98641L19.0489 4.32609C18.9199 4.19709 18.7449 4.12462 18.5625 4.12462C18.3801 4.12462 18.2051 4.19709 18.0761 4.32609C17.9471 4.4551 17.8746 4.63006 17.8746 4.8125C17.8746 4.99494 17.9471 5.1699 18.0761 5.29891L19.7364 6.96094C19.8647 7.08935 19.937 7.26327 19.9375 7.44477V14.4375C19.9375 14.6198 19.8651 14.7947 19.7361 14.9236C19.6072 15.0526 19.4323 15.125 19.25 15.125C19.0677 15.125 18.8928 15.0526 18.7639 14.9236C18.6349 14.7947 18.5625 14.6198 18.5625 14.4375V11C18.5625 10.453 18.3452 9.92839 17.9584 9.54159C17.5716 9.1548 17.047 8.9375 16.5 8.9375H15.125V4.8125C15.125 4.26549 14.9077 3.74089 14.5209 3.35409C14.1341 2.9673 13.6095 2.75 13.0625 2.75H6.1875C5.64049 2.75 5.11589 2.9673 4.72909 3.35409C4.3423 3.74089 4.125 4.26549 4.125 4.8125V17.875H2.75C2.56766 17.875 2.3928 17.9474 2.26386 18.0764C2.13493 18.2053 2.0625 18.3802 2.0625 18.5625C2.0625 18.7448 2.13493 18.9197 2.26386 19.0486C2.3928 19.1776 2.56766 19.25 2.75 19.25H16.5C16.6823 19.25 16.8572 19.1776 16.9861 19.0486C17.1151 18.9197 17.1875 18.7448 17.1875 18.5625C17.1875 18.3802 17.1151 18.2053 16.9861 18.0764C16.8572 17.9474 16.6823 17.875 16.5 17.875H15.125V10.3125H16.5C16.6823 10.3125 16.8572 10.3849 16.9861 10.5139C17.1151 10.6428 17.1875 10.8177 17.1875 11V14.4375C17.1875 14.9845 17.4048 15.5091 17.7916 15.8959C18.1784 16.2827 18.703 16.5 19.25 16.5C19.797 16.5 20.3216 16.2827 20.7084 15.8959C21.0952 15.5091 21.3125 14.9845 21.3125 14.4375V7.44477C21.3135 7.174 21.2609 6.9057 21.1576 6.65539C21.0544 6.40508 20.9026 6.17771 20.7109 5.98641ZM5.5 17.875V4.8125C5.5 4.63016 5.57243 4.4553 5.70136 4.32636C5.8303 4.19743 6.00516 4.125 6.1875 4.125H13.0625C13.2448 4.125 13.4197 4.19743 13.5486 4.32636C13.6776 4.4553 13.75 4.63016 13.75 4.8125V17.875H5.5ZM12.375 9.625C12.375 9.80734 12.3026 9.9822 12.1736 10.1111C12.0447 10.2401 11.8698 10.3125 11.6875 10.3125H7.5625C7.38016 10.3125 7.2053 10.2401 7.07636 10.1111C6.94743 9.9822 6.875 9.80734 6.875 9.625C6.875 9.44266 6.94743 9.2678 7.07636 9.13886C7.2053 9.00993 7.38016 8.9375 7.5625 8.9375H11.6875C11.8698 8.9375 12.0447 9.00993 12.1736 9.13886C12.3026 9.2678 12.375 9.44266 12.375 9.625Z" fill="white"/>
      </svg>
      {nitro > 0 && (
        <>
          <svg className="absolute bottom-[-0.5rem] right-[-1.8rem]" width="46" height="167" viewBox="0 0 46 167" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path d="M4 163C23.4614 142.546 36.2297 116.118 40.4589 87.5362C44.6882 58.9541 40.1593 29.6989 27.527 4" stroke="black" strokeOpacity={.4} strokeWidth="7" strokeLinecap="round" strokeLinejoin="round"/>
            <path style={{ transition: 'all .25s ease', strokeDashoffset: (100 - nitro) }} d="M4 163C23.4614 142.546 36.2297 116.118 40.4589 87.5362C44.6882 58.9541 40.1593 29.6989 27.527 4" stroke="url(#paint0_linear_nitro)" pathLength="100.01" strokeDasharray="100.01" strokeWidth="7" strokeLinecap="round" strokeLinejoin="round"/>
            <defs>
              <linearGradient id="paint0_linear_nitro" x1="144" y1="43.5" x2="144" y2="199" gradientUnits="userSpaceOnUse">
                <stop stopColor="#16B0F0"/>
                <stop offset="1" stopColor="#1616F0" stopOpacity="0"/>
              </linearGradient>
            </defs>
          </svg>
          <svg className="absolute bottom-[11rem] right-[-.7rem]" width="22" height="22" viewBox="0 0 22 22" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path d="M13.75 2.75L6.1875 12.375H11L8.25 19.25L15.8125 9.625H11L13.75 2.75Z" fill="white"/>
          </svg>
        </>
      )}
    </div>
  )
}

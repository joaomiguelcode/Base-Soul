import clsx from "clsx";
import { useState } from "react";
import { useNuiEvent } from "../hooks/useNuiEvent";
import { isEnvBrowser } from "../utils/misc";
import ShapePlayer from "./ShapePlayer";
import { debugData } from "../utils/debugData";

interface Props {
  health: number;
  shield: number;
  thirst: number;
  hunger: number;
  energy: number;
}

debugData([{
  action: 'edit:player',
  data: {
    health: 20,
    shield: 100,
    thirst: 100,
    hunger: 100,
    energy: 100,
  }
}])

export default function Player () {
  const [inVehicle, setInVehicle] = useState(isEnvBrowser())
  const [player, setPlayer] = useState({} as Props)

  useNuiEvent('show:vehicleHud',  () => setInVehicle(true))
  useNuiEvent('hide:vehicleHud',  () => setInVehicle(false))

  useNuiEvent('edit:player', setPlayer)


  return (
    <div className="flex items-center gap-2 absolute bottom-[1.475rem] transition-all right-[2.875rem]">
      <div className="flex w-fit justify-center items-center relative">
        <ShapePlayer color="#F01647" percentage={player.health}/>
        <svg className="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2 z-20" width="16" height="14" viewBox="0 0 16 14" fill="none" xmlns="http://www.w3.org/2000/svg">
          <path d="M16 4.5219C16 9.62727 8.58643 13.7597 8.27071 13.9304C8.1875 13.9761 8.09449 14 8 14C7.90551 14 7.8125 13.9761 7.72929 13.9304C7.41357 13.7597 0 9.62727 0 4.5219C0.00132338 3.32303 0.468329 2.17365 1.29856 1.32593C2.12879 0.478198 3.25445 0.00135127 4.42857 0C5.90357 0 7.195 0.647653 8 1.74239C8.805 0.647653 10.0964 0 11.5714 0C12.7456 0.00135127 13.8712 0.478198 14.7014 1.32593C15.5317 2.17365 15.9987 3.32303 16 4.5219Z" fill="white"/>
        </svg>
      </div>
      <div className="flex w-fit justify-center items-center relative">
        <ShapePlayer color="#7877D1" percentage={player.shield}/>
        <svg className="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2 z-20" width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
          <g clipPath="url(#clip0_32_32)">
          <path d="M14.5781 2.61564L8.57812 0.115639C8.39536 0.0398201 8.19943 0.000793457 8.00156 0.000793457C7.80369 0.000793457 7.60777 0.0398201 7.425 0.115639L1.425 2.61564C0.865625 2.84689 0.5 3.39376 0.5 4.00001C0.5 10.2031 4.07812 14.4906 7.42188 15.8844C7.79063 16.0375 8.20625 16.0375 8.575 15.8844C11.2531 14.7688 15.5 10.9156 15.5 4.00001C15.5 3.39376 15.1344 2.84689 14.5781 2.61564ZM8.00313 13.9469L8 2.04064L13.4969 4.33126C13.3938 9.06251 10.9312 12.4906 8.00313 13.9469Z" fill="white"/>
          <path d="M14.5 4L8 1.5V15L13 11L14.5 4Z" fill="white"/>
          </g>
          <defs>
          <clipPath id="clip0_32_32">
          <rect width="16" height="16" fill="white"/>
          </clipPath>
          </defs>
        </svg>
      </div>
      <div className="flex w-fit justify-center items-center relative">
        <ShapePlayer color="#E08552" percentage={player.hunger}/>
        <svg className="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2" width="14" height="14" viewBox="0 0 14 14" fill="none" xmlns="http://www.w3.org/2000/svg">
          <path className="transition-all ease-in" d="M12.7126 7.51101C13.178 7.04635 13.533 6.48303 13.7513 5.86271C13.9696 5.24239 14.0456 4.58095 13.9737 3.9273C13.9018 3.27366 13.6838 2.64453 13.3359 2.08646C12.988 1.52839 12.5191 1.05565 11.9637 0.70321C10.557 -0.227354 8.67437 -0.23435 7.25364 0.68222C6.02188 1.47285 5.34301 2.70427 5.22403 3.97767C5.13305 4.90124 4.78311 5.76184 4.13924 6.40553L4.11824 6.42652C3.3064 7.23814 3.3064 8.47656 4.06925 9.23221L4.76212 9.92488C5.1288 10.2912 5.62597 10.497 6.14435 10.497C6.66274 10.497 7.15991 10.2912 7.52659 9.92488C8.20546 9.2462 9.10129 8.87537 10.0741 8.77042C11.0329 8.66547 11.9707 8.24567 12.7126 7.51101ZM2.98446 12.4997C3.17342 12.8915 3.11044 13.3673 2.7815 13.6891C2.63904 13.8337 2.45746 13.9335 2.25905 13.9764C2.06064 14.0193 1.85402 14.0034 1.66454 13.9306C1.47505 13.8578 1.31094 13.7313 1.19234 13.5666C1.07373 13.4019 1.00579 13.2062 0.99684 13.0034C0.79404 12.9945 0.598261 12.9266 0.433518 12.808C0.268775 12.6894 0.142231 12.5254 0.0694092 12.3359C-0.00341267 12.1465 -0.019346 11.9399 0.0235636 11.7416C0.0664732 11.5432 0.16636 11.3617 0.310971 11.2193C0.632909 10.8974 1.11582 10.8275 1.50074 11.0164L3.23641 9.31617C3.33439 9.44911 3.44637 9.60303 3.57235 9.72897L4.26521 10.4216C4.41219 10.5616 4.55216 10.6805 4.73412 10.7855L2.98446 12.4997Z" fill="white"/>
        </svg>
      </div>
      <div className="flex w-fit justify-center items-center relative">
        <ShapePlayer color="#349AC1" percentage={player.thirst}/>
        <svg  className="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2" width="12" height="16" viewBox="0 0 12 16" fill="none" xmlns="http://www.w3.org/2000/svg">
          <path d="M9.13636 2.83915C8.29417 1.82017 7.34628 0.902601 6.31023 0.103412C6.21851 0.0361051 6.10925 0 5.99727 0C5.8853 0 5.77603 0.0361051 5.68432 0.103412C4.65017 0.902934 3.70413 1.82049 2.86364 2.83915C0.989318 5.09418 0 7.47134 0 9.71422C0 11.3813 0.632141 12.9801 1.75736 14.1589C2.88258 15.3378 4.4087 16 6 16C7.5913 16 9.11742 15.3378 10.2426 14.1589C11.3679 12.9801 12 11.3813 12 9.71422C12 7.47134 11.0107 5.09418 9.13636 2.83915ZM9.80795 10.3814C9.66652 11.209 9.28642 11.9714 8.71885 12.5659C8.15127 13.1604 7.42347 13.5584 6.63341 13.7064C6.60432 13.7113 6.57492 13.7139 6.54545 13.7143C6.40863 13.7142 6.27682 13.6603 6.17616 13.5632C6.0755 13.4662 6.01334 13.333 6.00201 13.1901C5.99069 13.0473 6.03102 12.9052 6.11501 12.792C6.199 12.6789 6.32051 12.6029 6.45545 12.5793C7.58523 12.38 8.54386 11.3757 8.73545 10.1899C8.75969 10.0405 8.8396 9.90721 8.95762 9.81947C9.07564 9.73173 9.2221 9.6967 9.36477 9.72208C9.50745 9.74747 9.63465 9.83119 9.7184 9.95483C9.80216 10.0785 9.83559 10.2319 9.81136 10.3814H9.80795Z" fill="white"/>
        </svg>
      </div>
      <div className="flex w-fit justify-center items-center relative">
        <ShapePlayer color="#ECC560" percentage={player.energy}/>
        <svg className="absolute top-1/2 left-1/2 transform -translate-x-1/2 -translate-y-1/2" width="12" height="16" viewBox="0 0 12 16" fill="none" xmlns="http://www.w3.org/2000/svg">
          <path d="M11.8553 7.83235L4.21803 15.8314C4.13709 15.9158 4.03026 15.9722 3.91365 15.9921C3.79705 16.0119 3.67699 15.9942 3.5716 15.9415C3.46622 15.8889 3.38122 15.8041 3.32943 15.7001C3.27764 15.596 3.26187 15.4783 3.28451 15.3647L4.28417 10.4767L0.354396 9.0342C0.269999 9.00334 0.194736 8.95253 0.135332 8.88629C0.0759273 8.82006 0.0342318 8.74048 0.01397 8.65465C-0.0062917 8.56882 -0.00448844 8.47942 0.0192185 8.39444C0.0429255 8.30945 0.0877977 8.23154 0.149827 8.16765L7.78708 0.168641C7.86801 0.0842083 7.97484 0.0277992 8.09144 0.00792545C8.20805 -0.0119483 8.32811 0.00579185 8.4335 0.0584688C8.53888 0.111146 8.62388 0.195901 8.67567 0.299946C8.72746 0.40399 8.74323 0.521678 8.72059 0.635249L7.7182 5.52864L11.648 6.96913C11.7318 7.0002 11.8064 7.05096 11.8654 7.11693C11.9243 7.1829 11.9657 7.26204 11.9859 7.34737C12.0061 7.4327 12.0046 7.52159 11.9813 7.60617C11.958 7.69076 11.9138 7.76844 11.8525 7.83235H11.8553Z" fill="white"/>
        </svg>
      </div>
    </div>
  )
}
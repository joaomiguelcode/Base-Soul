import { useState } from "react";
import { CiClock2 } from "react-icons/ci";
import { useNuiEvent } from "../hooks/useNuiEvent";
import { isEnvBrowser } from "../utils/misc";
import { debugData } from "../utils/debugData";
import clsx from "clsx";

debugData([
  {
    action: 'progressBar',
    data: {
      time: 10,
    }
  }
])

/* setTimeout(() => {
  debugData([
    {
      action: 'cancel:progress', // cancel progress bar
      data: {}
    }
  ])
}, 5000)
 */
export default function Progress() {
  const [time, setTime] = useState(0)
  const [visible, setVisible] = useState(false)
  let timeout: any;

  useNuiEvent('progressBar', (data) => {
    setVisible(true);
    setTime(data.time);

    timeout = setTimeout(() => {
      console.log('Progress bar initialized - ', data.time);
      setVisible(false);
    }, data.time * 1000); // Use data.time aqui
  });


  useNuiEvent('cancel:progress', () => {
    setVisible(false);
  });



  if (!visible) return <></>

  return (
    <div className={clsx('absolute animate-fade top-[90%] left-[52.4%] transform -translate-x-1/2 -translate-y-1/2 scale-[0.7]', { 'hidden': !visible })}>
      <div className="relative flex flex-col items-center">
        <svg className="px-14" fill="none" xmlns="http://www.w3.org/2000/svg">
          <path style={{ transition: 'all .25s ease', animation: `progressNotify ${time}s ease` }} d="M30.3736 1.00241C38.0481 1.10129 45.3704 4.23844 50.736 9.72639C56.1016 15.2143 59.0728 22.6055 58.9986 30.2802C58.9245 37.955 55.8109 45.2873 50.3403 50.6706C44.8697 56.0538 37.4881 59.0488 29.8132 58.9994C22.1382 58.95 14.7959 55.86 9.39506 50.4068C3.99424 44.9535 0.975428 37.5816 1.00015 29.9066C1.02487 22.2315 4.09111 14.8793 9.52696 9.4609C14.9628 4.04254 22.3249 1 30 1" stroke="#3eb2ff" pathLength={100.01} strokeDasharray={100.01} strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" />
          <circle cx="30.5" cy="30" r="30" fill="#0099ff" fillOpacity="0.25" />
          <circle cx="30.5" cy="30" r="30" fill="black" fillOpacity="0.2" />
        </svg>
        <CiClock2 size={30} className="text-primary absolute left-[4.5rem] top-[.85rem]" />
      </div>
    </div>
  )
}


import { useEffect, useState } from "react";
import { isEnvBrowser } from "../utils/misc";

export interface NotifyCallProps {
  title: string;
  code: string;
  officer?: string;
  description: string;
}

export default function NotifyCall ({ code,description,title,officer } : NotifyCallProps) {
  const [visible, setVisible] = useState(isEnvBrowser())

  useEffect(() => {
    setVisible(true)
    setTimeout(() => {
      setVisible(false)
    }, 3500)
  }, [])

  if (!visible) return <></>
  

  return (
    <div
      className='w-[18.25rem] animate-fade-left relative p-[.75rem] min-h-[7.5rem] rounded'
      style={{
        background:
          'linear-gradient(90.00deg, rgba(255, 255, 255, 0.2),rgba(255, 255, 255, 0) 100%)',
      }}
    >
      <div className='flex gap-3 w-full items-center'>
        <div
          className='w-[2.56rem] h-[1.69rem] rounded grid place-items-center'
          style={{
            background:
              'linear-gradient(225.00deg, rgb(131, 216, 248) 0%,rgba(131, 216, 248, 0) 100%)',
          }}
        >
          <p className='text-white font-bold text-xs'>{code}</p>
        </div>
        <p className='text-white text-sm font-semibold'>{title}</p>
      </div>
      {officer && (
        <div className='flex items-center gap-3 mt-3'>
          <img src='./assets/icons/user.svg' alt='' />
          <p className='text-xs text-white'>{officer}</p>
        </div>
      )}
      <div className='flex items-center gap-3 mt-3'>
        <img src='./assets/icons/desc.svg' alt='' />
        <p className='text-xs text-white w-[8.75rem] '>
          {description}
        </p>
      </div>
      <img className='absolute bottom-3 right-6' src='./assets/icons/loc.svg' alt='' />
    </div>
  );
}
import { useState } from "react";
import { useNuiEvent } from "../hooks/useNuiEvent";
import { isEnvBrowser } from "../utils/misc";
import { IoRadioOutline } from "react-icons/io5";
import clsx from "clsx";
import { debugData } from "../utils/debugData";

interface TopInfosData {
  clock: string;
  passport: number;
}

interface TopInfosProps {
  inAction: boolean;
  radio: number;
  micLevel: string;
}

interface WeaponProps {
  index: string;
  ammo: number;
  inClip: number;
}

debugData([
  {
    action: 'show:weaponHud',
    data: {
      index: 'pistol',
      ammo: 100,
      inClip: 100,
    }
  }
])

setTimeout(() => {
  debugData([
    {
      action: 'hide:weaponHud',
      data: {}
    }
  ])
}, 5000);

const CACHE_KEY = 'hud:topInfos'

function loadCache(): TopInfosData {
  try {
    const raw = localStorage.getItem(CACHE_KEY)
    if (raw) return JSON.parse(raw)
  } catch {}
  return { clock: "00:00", passport: 0 }
}

function saveCache(data: TopInfosData) {
  try {
    localStorage.setItem(CACHE_KEY, JSON.stringify(data))
  } catch {}
}

export default function TopInfos({ inAction, radio, micLevel }: TopInfosProps) {
  const [topInfos, setTopinfos] = useState<TopInfosData>(loadCache)
  const [isTalking, setIsTalking] = useState(false)
  const [weaponInfos, setWeaponInfos] = useState({} as WeaponProps)
  const [visible, setVisible] = useState(isEnvBrowser())

  useNuiEvent('show:weaponHud', (data) => {
    setWeaponInfos(data)
    setVisible(true)
  })

  useNuiEvent('edit:talking', setIsTalking)



  useNuiEvent('edit:topInfos', (data) => {
    setTopinfos(prev => {
      const next: TopInfosData = {
        clock: data.clock,
        passport: data.passport > 0 ? data.passport : prev.passport
      }
      saveCache(next)
      return next
    })
  })


  useNuiEvent('hide:weaponHud', () => setWeaponInfos({} as WeaponProps))

  return (
    <div className='flex flex-col items-end gap-4  absolute top-[3.3788rem] right-[2.9737rem] animate-fade-left'>
      <div className='flex gap-4 items-center'>
        <div className='flex items-center gap-2'>
          {inAction && (
            <>
              <div className='min-w-[4.25rem] h-[2.06rem] px-4 bg-black/30 rounded grid place-items-center'>
                <p className='text-[.88rem] text-white font-semibold'>
                  EM AÇÃO
                </p>
              </div>
              <svg
                width='20'
                height='21'
                viewBox='0 0 20 21'
                fill='none'
                xmlns='http://www.w3.org/2000/svg'
              >
                <path
                  d='M10 1.75L2.5 5.0625V10.5C2.5 14.9688 5.71875 19.125 10 20.25C14.2812 19.125 17.5 14.9688 17.5 10.5V5.0625L10 1.75Z'
                  fill='white'
                />
              </svg>
            </>
          )}
          <div className='w-[4.25rem] h-[2.06rem] bg-black/30 rounded grid place-items-center'>
            <p className='text-[.88rem] text-white font-semibold'>
              {topInfos.clock}
            </p>
          </div>
          <svg
            width='20'
            height='21'
            viewBox='0 0 20 21'
            fill='none'
            xmlns='http://www.w3.org/2000/svg'
          >
            <path
              d='M10 2.0625C8.33122 2.0625 6.69992 2.55735 5.31238 3.48448C3.92484 4.4116 2.84338 5.72936 2.20477 7.27111C1.56616 8.81286 1.39907 10.5094 1.72463 12.1461C2.05019 13.7828 2.85379 15.2862 4.03379 16.4662C5.2138 17.6462 6.71721 18.4498 8.35393 18.7754C9.99064 19.1009 11.6871 18.9338 13.2289 18.2952C14.7706 17.6566 16.0884 16.5752 17.0155 15.1876C17.9427 13.8001 18.4375 12.1688 18.4375 10.5C18.435 8.263 17.5453 6.11833 15.9635 4.53653C14.3817 2.95473 12.237 2.06498 10 2.0625ZM10 17.0625C8.70206 17.0625 7.43327 16.6776 6.35407 15.9565C5.27488 15.2354 4.43374 14.2105 3.93704 13.0114C3.44034 11.8122 3.31038 10.4927 3.5636 9.21972C3.81682 7.94672 4.44183 6.77739 5.35962 5.85961C6.2774 4.94183 7.44672 4.31681 8.71972 4.0636C9.99272 3.81038 11.3122 3.94034 12.5114 4.43704C13.7105 4.93374 14.7354 5.77487 15.4565 6.85407C16.1776 7.93327 16.5625 9.20206 16.5625 10.5C16.5606 12.2399 15.8686 13.908 14.6383 15.1383C13.408 16.3686 11.7399 17.0606 10 17.0625ZM15.3125 10.5C15.3125 10.7486 15.2137 10.9871 15.0379 11.1629C14.8621 11.3387 14.6236 11.4375 14.375 11.4375H10C9.75136 11.4375 9.51291 11.3387 9.33709 11.1629C9.16128 10.9871 9.0625 10.7486 9.0625 10.5V6.125C9.0625 5.87636 9.16128 5.6379 9.33709 5.46209C9.51291 5.28627 9.75136 5.1875 10 5.1875C10.2486 5.1875 10.4871 5.28627 10.6629 5.46209C10.8387 5.6379 10.9375 5.87636 10.9375 6.125V9.5625H14.375C14.6236 9.5625 14.8621 9.66127 15.0379 9.83709C15.2137 10.0129 15.3125 10.2514 15.3125 10.5Z'
              fill='white'
            />
          </svg>
        </div>
        <div className='flex items-center gap-2'>
          <div className='min-w-[4.25rem] h-[2.06rem] px-4 bg-black/30 rounded grid place-items-center'>
            <p className={clsx('text-[.88rem] text-white font-semibold', { '!text-primary': isTalking })}>
              {micLevel}
            </p>
          </div>
          <svg
            width='20'
            height='21'
            viewBox='0 0 20 21'
            fill='none'
            xmlns='http://www.w3.org/2000/svg'
          >
            <path
              d='M6.25 10.5V5.5C6.25 4.50544 6.64509 3.55161 7.34835 2.84835C8.05161 2.14509 9.00544 1.75 10 1.75C10.9946 1.75 11.9484 2.14509 12.6517 2.84835C13.3549 3.55161 13.75 4.50544 13.75 5.5V10.5C13.75 11.4946 13.3549 12.4484 12.6517 13.1517C11.9484 13.8549 10.9946 14.25 10 14.25C9.00544 14.25 8.05161 13.8549 7.34835 13.1517C6.64509 12.4484 6.25 11.4946 6.25 10.5ZM16.25 10.5C16.25 10.3342 16.1842 10.1753 16.0669 10.0581C15.9497 9.94085 15.7908 9.875 15.625 9.875C15.4592 9.875 15.3003 9.94085 15.1831 10.0581C15.0658 10.1753 15 10.3342 15 10.5C15 11.8261 14.4732 13.0979 13.5355 14.0355C12.5979 14.9732 11.3261 15.5 10 15.5C8.67392 15.5 7.40215 14.9732 6.46447 14.0355C5.52678 13.0979 5 11.8261 5 10.5C5 10.3342 4.93415 10.1753 4.81694 10.0581C4.69973 9.94085 4.54076 9.875 4.375 9.875C4.20924 9.875 4.05027 9.94085 3.93306 10.0581C3.81585 10.1753 3.75 10.3342 3.75 10.5C3.7519 12.0489 4.32806 13.542 5.36707 14.6907C6.40607 15.8393 7.8341 16.562 9.375 16.7188V18.625C9.375 18.7908 9.44085 18.9497 9.55806 19.0669C9.67527 19.1842 9.83424 19.25 10 19.25C10.1658 19.25 10.3247 19.1842 10.4419 19.0669C10.5592 18.9497 10.625 18.7908 10.625 18.625V16.7188C12.1659 16.562 13.5939 15.8393 14.6329 14.6907C15.6719 13.542 16.2481 12.0489 16.25 10.5Z'
              fill={isTalking ? 'var(--primary-color)' : 'white'}
            />
          </svg>
        </div>
        {radio > 0 && (
          <div className='flex items-center gap-2'>
            <div className='min-w-[4.25rem] h-[2.06rem] px-4 bg-black/30 rounded grid place-items-center'>
              <p className='text-[.88rem] text-white font-semibold'>
                {radio} MHZ
              </p>
            </div>
            <IoRadioOutline size={24} className='text-white' />
          </div>
        )}
        <div className='flex items-center gap-2'>
          <div className='min-w-[4.25rem] h-[2.06rem] px-4 bg-black/30 rounded grid place-items-center'>
            <p className='text-[.88rem] text-white font-semibold'>
              {topInfos.passport}
            </p>
          </div>
          <svg
            width='20'
            height='21'
            viewBox='0 0 20 21'
            fill='none'
            xmlns='http://www.w3.org/2000/svg'
          >
            <path
              d='M18.3109 16.9062C17.2398 15.0263 15.5672 13.5615 13.5624 12.7477C14.5594 11.9999 15.2958 10.9575 15.6674 9.76802C16.0389 8.57853 16.0268 7.30228 15.6327 6.12005C15.2387 4.93782 14.4826 3.90955 13.4717 3.1809C12.4607 2.45225 11.2461 2.06015 9.99994 2.06015C8.75377 2.06015 7.53918 2.45225 6.52823 3.1809C5.51727 3.90955 4.76121 4.93782 4.36714 6.12005C3.97306 7.30228 3.96095 8.57853 4.33252 9.76802C4.70409 10.9575 5.4405 11.9999 6.43744 12.7477C4.43269 13.5615 2.76013 15.0263 1.68901 16.9062C1.62263 17.013 1.5784 17.1319 1.55893 17.2561C1.53946 17.3803 1.54515 17.5071 1.57566 17.629C1.60618 17.7509 1.66089 17.8654 1.73656 17.9658C1.81222 18.0661 1.90729 18.1502 2.01611 18.2131C2.12493 18.276 2.24528 18.3163 2.37 18.3318C2.49473 18.3472 2.62128 18.3374 2.74215 18.3029C2.86301 18.2685 2.9757 18.2101 3.07354 18.1312C3.17138 18.0523 3.25236 17.9545 3.31166 17.8437C4.72729 15.3969 7.22729 13.9375 9.99994 13.9375C12.7726 13.9375 15.2726 15.3976 16.6882 17.8437C16.8168 18.0504 17.0206 18.199 17.2567 18.2581C17.4928 18.3172 17.7426 18.2821 17.9533 18.1604C18.1641 18.0386 18.3192 17.8397 18.3859 17.6057C18.4526 17.3716 18.4257 17.1208 18.3109 16.9062ZM5.93744 7.99999C5.93744 7.19651 6.1757 6.41106 6.6221 5.74299C7.06849 5.07492 7.70297 4.55421 8.44529 4.24673C9.18762 3.93925 10.0044 3.8588 10.7925 4.01555C11.5805 4.17231 12.3044 4.55922 12.8726 5.12737C13.4407 5.69552 13.8276 6.41939 13.9844 7.20744C14.1411 7.99549 14.0607 8.81232 13.7532 9.55465C13.4457 10.297 12.925 10.9314 12.2569 11.3778C11.5889 11.8242 10.8034 12.0625 9.99994 12.0625C8.92288 12.0613 7.89029 11.6328 7.12869 10.8712C6.36709 10.1096 5.93868 9.07705 5.93744 7.99999Z'
              fill='white'
            />
          </svg>
        </div>
      </div>
      {weaponInfos.index && <div className='flex items-center gap-2'>
        <div className='min-w-[4.25rem] min-h-[2.06rem] px-4 bg-black/30 rounded flex items-center gap-4 p-3 py-1'>
          <div className='flex flex-col items-end'>
            <p className='text-white font-bold'>
              <span className='text-white/30'>
                {weaponInfos.ammo < 9
                  ? '00'
                  : weaponInfos.ammo > 9 && weaponInfos.ammo < 100
                    ? '0'
                    : ''}
              </span>
              {weaponInfos.ammo}
            </p>
            <p className='text-sm text-white/30'>{weaponInfos.inClip}</p>
          </div>
          <div className='w-[0.06rem] h-4 bg-white/30' />
          <img className='' src={`./assets/weapons/${weaponInfos.index}.png`} alt='' />
        </div>
      </div>}
    </div>
  );
}
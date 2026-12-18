import { IRewards } from "../interface";
import Item from "./Item";
import Car from "./Car";
import { useState } from "react";
import { ChevronDown } from "lucide-react";
import { fetchNui } from "../utils/fetchNui";
import giftSvg from "../assets/gift.svg";

interface RewardsProps extends IRewards {
  imagesURL?: string;
}

export default function Rewards(props: RewardsProps) {
  const [isExpanded, setIsExpanded] = useState(false);

  const handleReedem = () => {
    if (!props.Progress.isRewarded && props.Progress.progress >= 100) {
      fetchNui('reedemItems', { hours: props.Progress.hours });
    }
  };

  return (
    <div
      className="rounded-lg p-2.5 flex flex-col overflow-hidden relative animate-fade-in"
      style={{
        backgroundColor: 'rgba(18, 22, 30, 0.7)',
        border: `1px solid rgba(20, 129, 165, 0.25)`,
      }}
    >
      <div
        className="absolute inset-0 opacity-[0.05]"
        style={{
          background: 'rgba(20, 129, 165, 1)',
          maskImage: `url(${giftSvg})`,
          WebkitMaskImage: `url(${giftSvg})`,
          maskSize: 'contain',
          WebkitMaskSize: 'contain',
          maskRepeat: 'no-repeat',
          WebkitMaskRepeat: 'no-repeat',
          maskPosition: 'center',
          WebkitMaskPosition: 'center',
          transform: 'rotate(-15deg) scale(0.6)',
          pointerEvents: 'none',
        }}
      />
      <div className="flex items-center justify-between gap-2 overflow-hidden relative z-10">
        <div className="flex items-center gap-2 flex-1 min-w-0 overflow-hidden">
          <span className="text-white font-bold text-xs whitespace-nowrap flex-shrink-0">{props.Progress.hours}h</span>
          <div className="flex-1 h-1 rounded-full min-w-0 overflow-hidden" style={{ backgroundColor: 'rgba(20, 129, 165, 0.1)' }}>
            <div
              className="h-1 rounded-full"
              style={{
                backgroundColor: 'rgba(20, 129, 165, 0.8)',
                width: `${Math.min(props.Progress.progress, 100)}%`,
                transition: 'width 0.5s ease-out',
              }}
            />
          </div>
          {props.Progress.progress >= 100 && (
            <span
              className="text-[9px] px-1.5 py-0.5 rounded whitespace-nowrap flex-shrink-0"
              style={{
                background: 'rgba(20, 129, 165, 0.2)',
                color: '#7dd3fc',
                border: '1px solid rgba(20, 129, 165, 0.4)',
              }}
            >
              {props.Progress.isRewarded ? 'RESGATADO' : 'DISPONÍVEL'}
            </span>
          )}
        </div>

        {props.Progress.progress >= 100 && !props.Progress.isRewarded ? (
          <button
            onClick={handleReedem}
            className="px-2.5 py-1 rounded-lg text-[10px] font-medium whitespace-nowrap flex-shrink-0 transition-all duration-150 hover:brightness-110 active:scale-[0.98]"
            style={{
              backgroundColor: 'rgba(20, 129, 165, 0.25)',
              border: '1px solid rgba(20, 129, 165, 0.5)',
              color: '#fff',
            }}
          >
            RESGATAR
          </button>
        ) : (
          <button
            onClick={() => setIsExpanded(!isExpanded)}
            className="px-2.5 py-1 rounded-lg flex items-center gap-1.5 text-[10px] font-medium whitespace-nowrap flex-shrink-0 transition-all duration-150 hover:brightness-110 active:scale-[0.98]"
            style={{
              backgroundColor: 'rgba(20, 129, 165, 0.15)',
              border: '1px solid rgba(20, 129, 165, 0.3)',
              color: '#fff',
            }}
          >
            <span>Ver itens</span>
            <ChevronDown
              className="w-3 h-3 flex-shrink-0 transition-transform duration-200"
              style={{ transform: isExpanded ? 'rotate(180deg)' : 'rotate(0deg)' }}
            />
          </button>
        )}
      </div>

      {/* Accordion CSS puro com grid-template-rows */}
      <div className={`collapsible relative z-10${isExpanded ? ' open' : ''}`}>
        <div className="collapsible-inner">
          <div className="mt-2.5 pt-2.5 border-t" style={{ borderColor: 'rgba(20, 129, 165, 0.2)' }}>
            <div className="grid grid-cols-6 gap-1.5">
              {props.Items.map((data, index) => (
                <Item key={index} amount={data.amount} index={data.index} name={data.name} imagesURL={props.imagesURL} />
              ))}
              {props.car_list && props.car_list.map((car, index) => (
                <Car key={`car-${index}`} spawn_car={car.spawn_car} name={car.name} imagesURL={props.imagesURL} />
              ))}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

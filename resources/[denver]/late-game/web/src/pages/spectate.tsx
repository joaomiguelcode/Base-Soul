import { useState, useEffect } from "react";
import { observe } from "@/hooks/observe";
import { getAssetUrl } from "@/utils/getAssetUrl";
import { trigger } from "@/utils/emit";
import NotifyKill from "@/components/notify-kill";

interface ISpectate {
  user: {
    org: string;
    name: string;
    userId: number;
    kills: number;
    ping: number;
  };
}

export default function Spectate() {
  const [spectate, setSpectate] = useState<ISpectate>();
  const [switching, setSwitching] = useState(false);

  useEffect(() => {
    trigger<ISpectate>("game:getSpectateData").then((data) => {
      if (data && data.user) {
        setSpectate(data);
      }
    });
  }, []);

  observe("spectate:update", (data: ISpectate) => {
    if (data && data.user) {
      setSpectate(data);
    }
  });

  observe("spectate:updateKills", (data: { kills: number }) => {
    setSpectate((prev) => prev ? { ...prev, user: { ...prev.user, kills: data.kills } } : prev);
  });

  const handleSwitch = async (direction: number) => {
    if (switching || !spectate?.user?.userId) return;
    setSwitching(true);
    await trigger("game:spectateNext", {
      currentUserId: spectate.user.userId,
      direction,
    });
    setSwitching(false);
  };

  return (
    <>
    <NotifyKill />
    <div className="flex flex-col gap-3 absolute left-1/2 -translate-x-1/2 bottom bottom-14">
      <div
        className="py-3 px-4 flex items-center gap-5"
        style={{
          background:
            "linear-gradient(90deg, rgba(0, 0, 0, 0.00) 0%, rgba(0, 0, 0, 0.50) 50%, rgba(0, 0, 0, 0.00) 100%)",
        }}
      >
        <button
          onClick={() => handleSwitch(-1)}
          disabled={switching}
          className="flex items-center justify-center size-8 rounded-md border border-white/20 hover:bg-white/10 transition-colors disabled:opacity-30"
        >
          <svg width="10" height="10" viewBox="0 0 10 10" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path d="M6.5 1.5L3.5 5L6.5 8.5" stroke="white" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/>
          </svg>
        </button>
        <div className="size-12 rounded-md">
          <img
            src={getAssetUrl("./default/user.png")}
            className="w-full h-full"
            alt=""
          />
        </div>
        <div className="">
          <div className="flex items-center gap-2">
            <p className="h-[1rem] px-1.5 bg-primary text-xs rounded text-white">
              {spectate?.user.org}
            </p>
            <p className="text-white text-xs font-light">
              {spectate?.user.name} <span className="text-white/50">#{spectate?.user.userId}</span>
            </p>
          </div>
          <div className="flex items-center gap-2 mt-2">
            <svg
              width=".8125rem"
              height=".75rem"
              viewBox="0 0 13 12"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
            >
              <path
                d="M12.5747 5.49107H10.9381C10.7064 3.53036 9.15153 1.97545 7.19081 1.74375V0.107143C7.19081 0.0482143 7.1426 0 7.08367 0H6.2801C6.22117 0 6.17296 0.0482143 6.17296 0.107143V1.74375C4.21224 1.97545 2.65733 3.53036 2.42563 5.49107H0.789028C0.730099 5.49107 0.681885 5.53929 0.681885 5.59821V6.40179C0.681885 6.46071 0.730099 6.50893 0.789028 6.50893H2.42563C2.65733 8.46964 4.21224 10.0246 6.17296 10.2563V11.8929C6.17296 11.9518 6.22117 12 6.2801 12H7.08367C7.1426 12 7.19081 11.9518 7.19081 11.8929V10.2563C9.15153 10.0246 10.7064 8.46964 10.9381 6.50893H12.5747C12.6337 6.50893 12.6819 6.46071 12.6819 6.40179V5.59821C12.6819 5.53929 12.6337 5.49107 12.5747 5.49107ZM6.68188 9.26786C4.87653 9.26786 3.41403 7.80536 3.41403 6C3.41403 4.19464 4.87653 2.73214 6.68188 2.73214C8.48724 2.73214 9.94974 4.19464 9.94974 6C9.94974 7.80536 8.48724 9.26786 6.68188 9.26786Z"
                fill="white"
                fillOpacity="0.6"
              />
              <path
                d="M6.68188 4.39286C6.25197 4.39286 5.85019 4.55893 5.54617 4.86429C5.24215 5.1683 5.07474 5.57009 5.07474 6C5.07474 6.42991 5.24215 6.8317 5.54617 7.13571C5.85019 7.43839 6.25331 7.60714 6.68188 7.60714C7.11046 7.60714 7.51358 7.43973 7.8176 7.13571C8.12028 6.8317 8.28903 6.42857 8.28903 6C8.28903 5.57143 8.12162 5.1683 7.8176 4.86429C7.51358 4.55893 7.1118 4.39286 6.68188 4.39286Z"
                fill="white"
                fillOpacity="0.6"
              />
            </svg>
            <p className="text-xs text-white">{spectate?.user.kills}</p>
            <span className="text-white/30 mx-1">|</span>
            <svg width="12" height="12" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
              <path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm0 18c-4.41 0-8-3.59-8-8s3.59-8 8-8 8 3.59 8 8-3.59 8-8 8zm.5-13H11v6l5.25 3.15.75-1.23-4.5-2.67V7z" fill="white" fillOpacity="0.6"/>
            </svg>
            <p className="text-xs text-white">{spectate?.user.ping ?? 0}ms</p>
          </div>
        </div>
        <button
          onClick={() => handleSwitch(1)}
          disabled={switching}
          className="flex items-center justify-center size-8 rounded-md border border-white/20 hover:bg-white/10 transition-colors disabled:opacity-30"
        >
          <svg width="10" height="10" viewBox="0 0 10 10" fill="none" xmlns="http://www.w3.org/2000/svg">
            <path d="M3.5 1.5L6.5 5L3.5 8.5" stroke="white" strokeWidth="1.5" strokeLinecap="round" strokeLinejoin="round"/>
          </svg>
        </button>
      </div>
      <div className="flex flex-col gap-3">
        <button onClick={() => trigger('game:kickPlayer', { player: spectate?.user })} className="flex items-center h-8 gap-3 justify-center w-full bg-red-500 rounded-md">
          <p className="text-xs text-white">Expulsar</p>
          <svg
            width=".75rem"
            height=".75rem"
            viewBox="0 0 12 12"
            fill="none"
            xmlns="http://www.w3.org/2000/svg"
          >
            <path
              d="M11.8825 0.117121C11.8075 0.0421285 11.7058 0 11.5997 0C11.4936 0 11.3919 0.0421285 11.3169 0.117121L9.66091 1.77321C8.56492 0.973968 6.96494 1.09878 5.94895 2.11563L5.84496 2.22044C5.75207 2.3133 5.67839 2.42356 5.62812 2.54491C5.57785 2.66626 5.55197 2.79632 5.55197 2.92768C5.55197 3.05903 5.57785 3.18909 5.62812 3.31044C5.67839 3.43179 5.75207 3.54205 5.84496 3.63492L8.38973 6.18066C8.58412 6.37587 8.84012 6.47347 9.09692 6.47347C9.35371 6.47347 9.60971 6.37587 9.80411 6.18066L9.98011 6.00465C10.2464 5.74032 10.4564 5.42474 10.5973 5.07698C10.7383 4.72923 10.8072 4.3565 10.8001 3.98133C10.793 3.38541 10.5938 2.80768 10.2321 2.33404L11.8825 0.683552C11.9197 0.646394 11.9493 0.602251 11.9695 0.553652C11.9896 0.505053 12 0.452953 12 0.400337C12 0.34772 11.9896 0.29562 11.9695 0.247021C11.9493 0.198423 11.9197 0.15428 11.8825 0.117121ZM6.11615 6.9175L5.41216 7.62154L4.37777 6.58708L5.08176 5.88304C5.15463 5.80759 5.19494 5.70655 5.19403 5.60166C5.19312 5.49678 5.15105 5.39645 5.07689 5.32228C5.00273 5.24811 4.90241 5.20604 4.79753 5.20513C4.69265 5.20422 4.59161 5.24454 4.51617 5.31741L3.81218 6.02145L3.60978 5.81904C3.42182 5.63212 3.16749 5.52727 2.90242 5.52742C2.63736 5.52757 2.38314 5.63271 2.1954 5.81984L2.0194 5.99585C1.75308 6.26017 1.54312 6.57575 1.40218 6.92351C1.26124 7.27127 1.19226 7.64399 1.19941 8.01916C1.20901 8.62399 1.40741 9.19522 1.7674 9.66645L0.117021 11.3169C0.0420189 11.3921 -7.49136e-05 11.4939 1.00087e-07 11.6C7.51138e-05 11.7062 0.0423127 11.808 0.117421 11.883C0.19253 11.958 0.294356 12.0001 0.400501 12C0.506645 11.9999 0.608412 11.9577 0.683415 11.8826L2.3394 10.2265C2.8134 10.5684 3.38372 10.7511 3.96818 10.7481C4.71857 10.7481 5.47856 10.4577 6.05135 9.88406L6.15615 9.77925C6.24904 9.68639 6.32272 9.57613 6.37299 9.45478C6.42326 9.33343 6.44913 9.20337 6.44913 9.07201C6.44913 8.94066 6.42326 8.8106 6.37299 8.68925C6.32272 8.5679 6.24904 8.45764 6.15615 8.36478L5.97855 8.18717L6.68255 7.48313C6.75541 7.40768 6.79573 7.30664 6.79481 7.20175C6.7939 7.09687 6.75184 6.99654 6.67767 6.92237C6.60351 6.8482 6.50319 6.80613 6.39831 6.80522C6.29343 6.80431 6.19239 6.84463 6.11695 6.9175"
              fill="white"
            />
          </svg>
        </button>
        <button onClick={() => trigger('game:cancelSpectate', {})} className="flex items-center h-8 gap-3 justify-center w-full border border-white/20 rounded-md">
          <p className="text-xs text-white/60">Sair</p>
        </button>
      </div>
    </div>
    </>
  );
}

import { useEffect, useState } from "react";
import { IInfos } from "../interface";
import { fetchNui } from "../utils/fetchNui";
import { useNuiEvent } from "../hooks/useNuiEvent";
import trophySvg from "../assets/trophy.svg";

export default function UserI() {
  const [infos, setInfos] = useState<IInfos | null>(null);

  const loadInfos = async () => {
    const data = await fetchNui('getInfos');
    if (data) {
      setInfos(data);
    }
  };

  useEffect(() => {
    loadInfos();
  }, []);

  useNuiEvent("updateData", () => {
    loadInfos();
  });

  return (
    <div className="w-full">
      <div
        className="rounded-xl p-3 flex flex-col gap-4 relative overflow-hidden animate-fade-in"
        style={{
          backgroundColor: 'rgba(18, 22, 30, 0.7)',
          border: '1px solid rgba(20, 129, 165, 0.25)',
          height: '506px',
        }}
      >
        <div
          className="absolute inset-0 opacity-[0.05]"
          style={{
            background: 'rgba(20, 129, 165, 1)',
            maskImage: `url(${trophySvg})`,
            WebkitMaskImage: `url(${trophySvg})`,
            maskSize: 'cover',
            WebkitMaskSize: 'cover',
            maskRepeat: 'no-repeat',
            WebkitMaskRepeat: 'no-repeat',
            maskPosition: 'center',
            WebkitMaskPosition: 'center',
            transform: 'rotate(-15deg) scale(1.5)',
            pointerEvents: 'none',
          }}
        />
        <div className="flex items-center justify-between relative z-10">
          <div>
            <h3 className="text-white font-bold text-base">{infos?.name || "Carregando..."}</h3>
            <p className="text-gray-400 text-xs mt-0.5">ID: #{infos?.user_id || "---"}</p>
          </div>
          <div
            className="px-3 py-1.5 rounded-lg transition-transform duration-200 hover:scale-105"
            style={{
              backgroundColor: 'rgba(20, 129, 165, 0.2)',
              border: '1px solid rgba(20, 129, 165, 0.4)',
            }}
          >
            <p className="text-gray-300 text-[10px] font-medium mb-0.5">RANKING</p>
            <h6 className="text-white text-lg font-bold">#{infos?.pos || "---"}</h6>
          </div>
        </div>

        <div className="w-full h-px relative z-10" style={{ backgroundColor: 'rgba(20, 129, 165, 0.2)' }}></div>

        <div className="relative z-10">
          <h4 className="text-white font-bold text-xs mb-3 text-center">Tempo Total Jogado</h4>
          <div className="grid grid-cols-3 gap-3">
            <div className="flex flex-col items-center">
              <span className="text-gray-400 text-[10px] font-medium mb-1">Horas</span>
              <span className="text-white text-xl font-bold">{String(infos?.hours || 0).padStart(2, '0')}</span>
            </div>
            <div className="flex flex-col items-center">
              <span className="text-gray-400 text-[10px] font-medium mb-1">Minutos</span>
              <span className="text-white text-xl font-bold">{String(infos?.minutes || 0).padStart(2, '0')}</span>
            </div>
            <div className="flex flex-col items-center">
              <span className="text-gray-400 text-[10px] font-medium mb-1">Segundos</span>
              <span className="text-white text-xl font-bold">{String(infos?.seconds || 0).padStart(2, '0')}</span>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}

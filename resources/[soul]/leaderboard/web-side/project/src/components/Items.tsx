import Rewards from "./Reward";
import { useEffect, useState } from "react";
import { IRewards } from "../interface";
import { fetchNui } from "../utils/fetchNui";
import { useNuiEvent } from "../hooks/useNuiEvent";

export default function Items() {
  const [rewards, setRewards] = useState<IRewards | null>(null);
  const [imagesURL, setImagesURL] = useState("http://45.40.99.227/streetimages/");
  const [isLoading, setIsLoading] = useState(true);

  const loadRewards = () => {
    setIsLoading(true);
    Promise.all([
      fetchNui('setRewards'),
      fetchNui('getImagesURL')
    ]).then(([rewardsData, imagesData]: any) => {
      if (rewardsData) setRewards(rewardsData);
      if (imagesData?.url) setImagesURL(imagesData.url);
      setIsLoading(false);
    }).catch((error) => {
      console.error("Erro ao carregar dados:", error);
      setIsLoading(false);
    });
  };

  useEffect(() => {
    loadRewards();
  }, []);

  useNuiEvent("updateData", () => {
    loadRewards();
  });

  return (
    <div className="h-full p-5 overflow-y-auto custom-scrollbar flex flex-col animate-fade-in">
      <div className="flex items-center justify-between mb-4 flex-shrink-0">
        <div>
          <h2 className="text-white font-bold text-base tracking-wide">Recompensas</h2>
          <p className="text-gray-400 text-[10px] mt-0.5">Progresso e itens disponíveis</p>
        </div>
      </div>

      <div
        className="w-full h-px mb-4 flex-shrink-0"
        style={{ background: 'linear-gradient(90deg, transparent 0%, rgba(20, 129, 165, 0.3) 50%, transparent 100%)' }}
      />

      <div
        className="flex-1 rounded-xl overflow-y-auto custom-scrollbar p-3 min-h-0"
        style={{
          backgroundColor: 'rgba(12, 15, 22, 0.5)',
          border: '1px solid rgba(20, 129, 165, 0.12)',
        }}
      >
        {isLoading ? (
          <div className="flex items-center justify-center py-8 animate-fade-in">
            <p className="text-gray-400 text-sm">Carregando recompensas...</p>
          </div>
        ) : (
          <section className="flex w-full flex-col gap-2">
            {
              //@ts-ignore
              rewards?.map((reward, index) => (
                <div
                  key={index}
                  className="animate-fade-in"
                  style={{ animationDelay: `${index * 0.03}s`, opacity: 0, animationFillMode: 'forwards' }}
                >
                  <Rewards
                    Items={reward.Items}
                    car_list={reward.car_list}
                    Progress={reward.Progress}
                    imagesURL={imagesURL}
                  />
                </div>
              ))
            }
          </section>
        )}
      </div>
    </div>
  );
}

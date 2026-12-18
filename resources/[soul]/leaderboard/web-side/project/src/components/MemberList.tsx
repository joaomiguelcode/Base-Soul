import { useEffect, useState } from "react";
import Player from "./Player";
import { fetchNui } from "../utils/fetchNui";
import { IPlayer } from "../interface";
import { useNuiEvent } from "../hooks/useNuiEvent";

export default function MemberList() {
  const [players, setPlayers] = useState<IPlayer[]>([]);

  const loadPlayers = () => {
    fetchNui("getList").then((data) => setPlayers(data));
  };

  useEffect(() => {
    loadPlayers();
  }, []);

  useNuiEvent("updateData", () => {
    loadPlayers();
  });

  return (
    <div className="w-full h-full flex flex-col gap-4 min-h-0">
      <div
        className="rounded-xl p-3 flex-shrink-0 animate-fade-in"
        style={{
          backgroundColor: 'rgba(18, 22, 30, 0.7)',
          border: '1px solid rgba(20, 129, 165, 0.25)',
        }}
      >
        <h3 className="text-white font-bold text-base mb-1">Classificação</h3>
        <p className="text-gray-400 text-xs">Top jogadores por tempo de jogo</p>
      </div>

      <div
        className="flex-1 rounded-xl p-3 overflow-y-auto custom-scrollbar flex flex-col gap-2 min-h-0 animate-fade-in"
        style={{
          backgroundColor: 'rgba(15, 18, 25, 0.5)',
          border: '1px solid rgba(20, 129, 165, 0.15)',
          maxHeight: '419px',
        }}
      >
        {players.length === 0 ? (
          <div className="flex items-center justify-center py-12 animate-fade-in">
            <p className="text-gray-400 text-sm">Carregando ranking...</p>
          </div>
        ) : (
          players.map((player, index) => (
            <div
              key={index}
              className="animate-fade-in"
              style={{ animationDelay: `${index * 0.02}s`, opacity: 0, animationFillMode: 'forwards' }}
            >
              <Player
                avatar={player.avatar}
                isOnline={player.isOnline}
                isTheBest={player.isTheBest}
                name={player.name}
                time={player.time}
                user_id={player.user_id}
                position={index + 1}
              />
            </div>
          ))
        )}
      </div>
    </div>
  );
}

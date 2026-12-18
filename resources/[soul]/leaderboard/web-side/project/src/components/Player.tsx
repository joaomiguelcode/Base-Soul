import { IPlayer } from "../interface";
import { Trophy as TrophyIcon } from "lucide-react";
import { primaryColors, statusColors } from "../config/colors";

interface PlayerProps extends IPlayer {
  position?: number;
}

export default function Player(props: PlayerProps) {
  const position = props.position || 0;

  return (
    <div
      className="w-full p-3 rounded-lg relative overflow-hidden transition-transform duration-200 hover:scale-[1.01] hover:translate-x-1"
      style={{
        backgroundColor: position <= 3
          ? 'rgba(20, 129, 165, 0.1)'
          : 'rgba(18, 22, 30, 0.5)',
        border: position <= 3
          ? `1px solid rgba(20, 129, 165, 0.4)`
          : `1px solid rgba(20, 129, 165, 0.15)`,
      }}
    >
      <div className="flex items-center gap-3">
        {/* Posição */}
        <div className="flex items-center justify-center min-w-[40px]">
          {position <= 3 ? (
            <div
              className="w-8 h-8 rounded-lg flex items-center justify-center"
              style={{
                backgroundColor: 'rgba(20, 129, 165, 0.25)',
                border: '1px solid rgba(20, 129, 165, 0.5)',
              }}
            >
              <TrophyIcon className="w-4 h-4" style={{ color: primaryColors['90'] }} />
            </div>
          ) : (
            <span className="text-gray-500 text-sm font-bold">#{position}</span>
          )}
        </div>

        {/* Nome e ID */}
        <div className="flex-1 min-w-0">
          <p className="text-white font-semibold text-sm truncate">{props.name}</p>
          <p className="text-gray-400 text-xs">ID: #{props.user_id}</p>
        </div>

        {/* Tempo */}
        <div className="flex items-center gap-2">
          <div className="text-right">
            <p className="text-gray-400 text-xs">Tempo</p>
            <p className="text-white font-bold text-sm">{props.time}</p>
          </div>
          {!props.isOnline && (
            <div className="w-2 h-2 rounded-full" style={{ backgroundColor: statusColors.error }}></div>
          )}
        </div>
      </div>
    </div>
  );
}

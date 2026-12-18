import { AnimatePresence, motion } from "framer-motion";
import { X } from "lucide-react";

interface IPlayer {
  name: string;
  userId: number;
}

interface PlayerListProps {
  players: IPlayer[];
  onRemovePlayer: (player: IPlayer) => void;
}

export function PlayerList({ players, onRemovePlayer }: PlayerListProps) {
  return (
    <div className="w-[24.5rem] h-[25.625rem] overflow-y-auto border border-white/10 rounded-md mt-4 p-3">
      <div className="flex gap-2 flex-wrap content-start">
        <AnimatePresence initial={false}>
          {players?.map((player) => (
            <motion.div
              key={player.userId}
              layout
              initial={{ opacity: 0, scale: 0.98, y: 6 }}
              animate={{ opacity: 1, scale: 1, y: 0 }}
              exit={{ opacity: 0, scale: 0.98, y: 6 }}
              transition={{ duration: 0.25 }}
              className="h-6 px-2 flex items-center gap-2 border border-white/10 rounded"
            >
              <p className="text-xs text-white">
                {player.name} - <span className="text-white/50">#</span>{" "}
                {player.userId}
              </p>
              <X
                className="size-3 text-red-500 cursor-pointer"
                onClick={() => onRemovePlayer(player)}
              />
            </motion.div>
          ))}
        </AnimatePresence>
      </div>
    </div>
  );
}
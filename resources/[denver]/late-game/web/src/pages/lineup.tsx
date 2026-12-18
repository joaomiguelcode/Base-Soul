import { motion } from "framer-motion";
import { useEffect, useState } from "react";
import InviteModal from "@/components/invite-modal";
import { LineupHeader } from "@/components/lineup/header";
import { PlayerCounter } from "@/components/lineup/player-counter";
import { PlayerList } from "@/components/lineup/player-list";
import { emit, trigger } from "@/utils/emit";

interface IPlayer {
  name: string;
  userId: number;
}

interface ILineUp {
  maxPlayers: number;
  players: IPlayer[];
}

export default function LineUp() {
  const [modalOpened, setModalOpened] = useState(false);
  const { data: lineUp } = emit<ILineUp>(
    "game:lineUp",
    {},
    {
      maxPlayers: 15,
      players: [
        { name: "Jogador 1", userId: 1 },
        { name: "Jogador 2", userId: 2 },
        { name: "Jogador 3", userId: 3 },
        { name: "Jogador 4", userId: 4 },
        { name: "Jogador 5", userId: 5 },
        { name: "Jogador 6", userId: 6 },
      ],
    },
  );

  function handleRemovePlayer(player: IPlayer) {
    trigger("game:lineUp:removePlayer", { player });
  }

  useEffect(() => {
    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.key === "Escape") {
        trigger('close');
        setModalOpened(false);
      }
    };

    window.addEventListener("keydown", handleKeyDown);

    return () => {
      window.removeEventListener("keydown", handleKeyDown);
    };
  }, []);

  return (
    <motion.div
      initial={{ opacity: 0, y: 12 }}
      animate={{ opacity: 1, y: 0 }}
      exit={{ opacity: 0, y: 8 }}
      transition={{ duration: 0.35, ease: "easeOut" }}
      className="w-[27.5rem] p-6 h-[37.5rem] rounded-md"
      style={{
        background:
          "linear-gradient(107deg, rgba(16, 16, 16, 0.98) -3.41%, rgba(15, 15, 15, 0.98) 102.21%)",
      }}
    >
      <LineupHeader
        title="Escalação"
        description={`Escolha ${lineUp?.maxPlayers || 0} jogadores da sua facção para serem escalados na dominação.`}
      />

      <PlayerCounter
        current={lineUp?.players.length || 0}
        max={lineUp?.maxPlayers || 0}
        onAddClick={() => setModalOpened(true)}
      />

      <PlayerList
        players={lineUp?.players || []}
        onRemovePlayer={handleRemovePlayer}
      />

      {modalOpened && <InviteModal setModalOpened={setModalOpened} />}
    </motion.div>
  );
}

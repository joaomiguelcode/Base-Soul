interface PlayerCounterProps {
  current: number;
  max: number;
  onAddClick: () => void;
}

export function PlayerCounter({ current, max, onAddClick }: PlayerCounterProps) {
  return (
    <div className="mt-5 flex items-center justify-between">
      <div className="flex items-center gap-3">
        <p className="text-xs text-white">Participantes</p>
        <span className="text-xs text-white/50">{current}/{max}</span>
      </div>
      <button
        onClick={onAddClick}
        className="px-3 py-1 rounded bg-primary text-xs text-white h-[2.25rem]"
      >
        Adicionar
      </button>
    </div>
  );
}
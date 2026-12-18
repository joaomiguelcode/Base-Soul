import { useNavigate } from "react-router-dom";
import { Trophy } from "lucide-react";
import { useCallback } from "react";

export default function Header() {
  const navigate = useNavigate();

  const handleNavigate = useCallback(() => {
    navigate('/items');
  }, [navigate]);

  return (
    <div className="w-full flex-shrink-0 animate-slide-up">
      <div
        className="rounded-xl p-4 flex flex-col gap-3"
        style={{
          backgroundColor: 'rgba(18, 22, 30, 0.7)',
          border: '1px solid rgba(20, 129, 165, 0.25)',
        }}
      >
        <div>
          <h2 className="text-white font-bold text-lg tracking-wide mb-1">Ranking Global</h2>
          <p className="text-gray-400 text-xs">Melhores jogadores do servidor</p>
        </div>
        <button
          onClick={handleNavigate}
          className="w-full py-3 rounded-lg flex items-center justify-center gap-2 transition-all duration-150 hover:scale-[1.02] active:scale-[0.98]"
          style={{
            background: 'linear-gradient(135deg, rgba(20, 129, 165, 0.2) 0%, rgba(20, 129, 165, 0.1) 100%)',
            border: '1px solid rgba(20, 129, 165, 0.35)',
          }}
        >
          <Trophy className="w-5 h-5 text-white" />
          <span className="text-sm text-white font-medium">Ver Recompensas</span>
        </button>
      </div>
    </div>
  );
}

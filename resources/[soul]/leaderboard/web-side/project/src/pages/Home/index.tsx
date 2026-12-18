import { useState } from "react";
import Main from "../../components/Main";
import Items from "../../components/Items";
import { Trophy, Gift } from "lucide-react";
import logoSvg from "../../assets/logo2.svg";

export default function Home() {
  const [currentView, setCurrentView] = useState<'ranking' | 'rewards'>('ranking');

  return (
    <div className="min-h-screen flex items-center justify-center" style={{ background: 'transparent' }}>
      <div className="relative">
        <div
          className="w-[900px] h-[650px] p-6 relative overflow-hidden flex flex-col"
          style={{
            background: "linear-gradient(165deg, rgba(18, 22, 30, 0.97) 0%, rgba(12, 15, 22, 0.98) 100%)",
            border: "1px solid rgba(20, 129, 165, 0.2)",
            borderRadius: "16px",
            boxShadow: "0 0 0 1px rgba(20, 129, 165, 0.1), 0 25px 50px -12px rgba(0, 0, 0, 0.6), inset 0 1px 0 rgba(255, 255, 255, 0.03)",
          }}
        >
          <img
            src={logoSvg}
            alt=""
            className="absolute top-4 right-4 w-16 h-[55px] opacity-80"
            style={{ pointerEvents: 'none', zIndex: 20 }}
          />
          <div className="absolute top-0 left-0 w-32 h-32 opacity-15" style={{
            background: 'radial-gradient(circle at top left, rgba(20, 129, 165, 0.4) 0%, transparent 70%)'
          }} />
          <div className="absolute bottom-0 right-0 w-32 h-32 opacity-15" style={{
            background: 'radial-gradient(circle at bottom right, rgba(20, 129, 165, 0.4) 0%, transparent 70%)'
          }} />

          <div className="relative z-10 mb-4">
            <div className="flex gap-2">
              <button
                type="button"
                onClick={() => setCurrentView('ranking')}
                className="flex items-center gap-2 px-4 py-2 rounded-lg relative overflow-hidden transition-transform duration-200 hover:scale-[1.02] active:scale-[0.98]"
                style={{
                  backgroundColor: currentView === 'ranking'
                    ? 'rgba(20, 129, 165, 0.2)'
                    : 'rgba(18, 22, 30, 0.5)',
                  border: currentView === 'ranking'
                    ? '1px solid rgba(20, 129, 165, 0.5)'
                    : '1px solid rgba(20, 129, 165, 0.15)',
                }}
              >
                <Trophy className="w-4 h-4" style={{ color: currentView === 'ranking' ? '#7dd3fc' : 'rgba(255, 255, 255, 0.6)' }} />
                <span className="text-sm font-medium" style={{ color: currentView === 'ranking' ? '#ffffff' : 'rgba(255, 255, 255, 0.7)' }}>
                  Ranking
                </span>
              </button>

              <button
                type="button"
                onClick={() => setCurrentView('rewards')}
                className="flex items-center gap-2 px-4 py-2 rounded-lg relative overflow-hidden transition-transform duration-200 hover:scale-[1.02] active:scale-[0.98]"
                style={{
                  backgroundColor: currentView === 'rewards'
                    ? 'rgba(20, 129, 165, 0.2)'
                    : 'rgba(18, 22, 30, 0.5)',
                  border: currentView === 'rewards'
                    ? '1px solid rgba(20, 129, 165, 0.5)'
                    : '1px solid rgba(20, 129, 165, 0.15)',
                }}
              >
                <Gift className="w-4 h-4" style={{ color: currentView === 'rewards' ? '#7dd3fc' : 'rgba(255, 255, 255, 0.6)' }} />
                <span className="text-sm font-medium" style={{ color: currentView === 'rewards' ? '#ffffff' : 'rgba(255, 255, 255, 0.7)' }}>
                  Recompensas
                </span>
              </button>
            </div>
          </div>

          <div
            className="relative z-10 flex-1 rounded-xl overflow-hidden min-h-0"
            style={{
              background: 'linear-gradient(180deg, rgba(18, 22, 30, 0.5) 0%, rgba(12, 15, 22, 0.5) 100%)',
              border: '1px solid rgba(20, 129, 165, 0.12)',
              boxShadow: 'inset 0 2px 10px rgba(0, 0, 0, 0.3)',
            }}
          >
            <div key={currentView} className="h-full view-transition-enter">
              {currentView === 'ranking' ? <Main /> : <Items />}
            </div>
          </div>

        </div>
      </div>
    </div>
  );
}

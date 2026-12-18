import { IProgress } from "../interface";
import { fetchNui } from "../utils/fetchNui";

export default function Progress(props: IProgress) {

  function handleReedem() {
    if (!props.isRewarded) {
      fetchNui('reedemItems', { hours: props.hours });
    }
  }

  if (props.progress >= 100) {
    return (
      <button
        onClick={handleReedem}
        className="w-full rounded-lg py-2.5 flex items-center justify-center transition-all duration-150 hover:scale-[1.02] active:scale-[0.98]"
        style={{
          backgroundColor: props.isRewarded
            ? 'rgba(20, 129, 165, 0.15)'
            : 'rgba(20, 129, 165, 0.25)',
          border: props.isRewarded
            ? `1px solid rgba(20, 129, 165, 0.3)`
            : `1px solid rgba(20, 129, 165, 0.5)`,
        }}
      >
        <p className="text-white font-bold text-sm">{props.isRewarded ? 'RESGATADO' : 'RESGATAR'}</p>
      </button>
    );
  }

  return (
    <div
      className="w-full rounded-xl p-3 animate-fade-in"
      style={{
        backgroundColor: 'rgba(12, 15, 22, 0.5)',
        border: `1px solid rgba(20, 129, 165, 0.15)`,
      }}
    >
      <div className="flex w-full justify-between items-center mb-2">
        <h6 className="text-white font-bold text-xs">Progresso - {props.hours}h</h6>
        <p className="text-xs font-bold" style={{ color: '#7dd3fc' }}>{props.progress}%</p>
      </div>
      <div
        className="w-full h-1.5 rounded-full"
        style={{ backgroundColor: 'rgba(20, 129, 165, 0.1)' }}
      >
        <div
          className="h-1.5 rounded-full"
          style={{
            backgroundColor: 'rgba(20, 129, 165, 0.8)',
            width: `${props.progress}%`,
            transition: 'width 0.5s ease-out',
          }}
        />
      </div>
    </div>
  );
}

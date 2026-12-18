import { useState, useCallback, useRef, CSSProperties } from "react";
import { useNuiEvent } from "../hooks/useNuiEvent";
import { fetchNui } from "../utils/fetchNui";
import NotifyMedia, { NotifyMediaSize } from "./NotifyMedia";

const PRESET_COLORS = [
  '#21CAFF',
  '#6EBF4F',
  '#FFCE21',
  '#E85758',
  '#D4AF37',
  '#F875E2',
  '#DF68F7',
  '#F13A3A',
  '#10ECA9',
  '#FF6B35',
  '#FF8C00',
  '#7B61FF',
];

const s: Record<string, CSSProperties> = {
  overlay: {
    position: 'fixed',
    inset: 0,
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    zIndex: 50,
  },
  wrap: {
    display: 'flex',
    gap: '16px',
    alignItems: 'flex-start',
  },
  panel: {
    width: '340px',
    background: 'rgba(6,6,10,0.96)',
    border: '1px solid rgba(20,129,165,0.3)',
    borderRadius: '10px',
    padding: '20px',
    fontFamily: '"Geist Sans", "Montserrat", sans-serif',
    boxShadow: '0 0 40px rgba(0,0,0,0.6), 0 0 0 1px rgba(20,129,165,0.08)',
  },
  header: {
    display: 'flex',
    alignItems: 'center',
    gap: '12px',
    marginBottom: '16px',
  },
  headerIcon: {
    width: '38px',
    height: '38px',
    background: 'rgba(20,129,165,0.12)',
    border: '1px solid rgba(20,129,165,0.25)',
    borderRadius: '8px',
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    flexShrink: 0,
  },
  headerLabel: {
    fontSize: '10px',
    color: 'rgba(255,255,255,0.35)',
    textTransform: 'uppercase',
    letterSpacing: '0.08em',
    display: 'block',
  },
  headerTitle: {
    fontSize: '14px',
    fontWeight: 600,
    color: '#fff',
    display: 'block',
  },
  divider: {
    height: '1px',
    background: 'rgba(255,255,255,0.06)',
    marginBottom: '16px',
  },
  section: {
    marginBottom: '14px',
  },
  label: {
    fontSize: '10px',
    color: 'rgba(255,255,255,0.4)',
    textTransform: 'uppercase',
    letterSpacing: '0.07em',
    display: 'block',
    marginBottom: '6px',
  },
  input: {
    width: '100%',
    background: 'rgba(255,255,255,0.04)',
    border: '1px solid rgba(255,255,255,0.09)',
    borderRadius: '6px',
    padding: '8px 10px',
    color: '#fff',
    fontSize: '13px',
    outline: 'none',
    boxSizing: 'border-box' as const,
    transition: 'border-color 0.15s',
    fontFamily: 'inherit',
  },
  textarea: {
    width: '100%',
    background: 'rgba(255,255,255,0.04)',
    border: '1px solid rgba(255,255,255,0.09)',
    borderRadius: '6px',
    padding: '8px 10px',
    color: '#fff',
    fontSize: '13px',
    outline: 'none',
    boxSizing: 'border-box' as const,
    resize: 'none' as const,
    fontFamily: 'inherit',
    lineHeight: '1.5',
  },
  presetRow: {
    display: 'flex',
    flexWrap: 'wrap' as const,
    gap: '6px',
    marginBottom: '8px',
  },
  colorRow: {
    display: 'flex',
    alignItems: 'center',
    gap: '8px',
  },
  colorHex: {
    fontSize: '11px',
    color: 'rgba(255,255,255,0.45)',
    fontFamily: 'monospace',
  },
  footer: {
    display: 'flex',
    gap: '8px',
    marginTop: '18px',
  },
  btnCancel: {
    flex: 1,
    padding: '9px',
    background: 'rgba(255,255,255,0.04)',
    border: '1px solid rgba(255,255,255,0.1)',
    borderRadius: '6px',
    color: 'rgba(255,255,255,0.55)',
    fontSize: '13px',
    cursor: 'pointer',
    fontFamily: 'inherit',
  },
  btnPreview: {
    flex: 1,
    padding: '9px',
    background: 'rgba(20,129,165,0.12)',
    border: '1px solid rgba(20,129,165,0.3)',
    borderRadius: '6px',
    color: '#4db8d4',
    fontSize: '13px',
    cursor: 'pointer',
    fontFamily: 'inherit',
  },
  btnSend: {
    flex: 1,
    padding: '9px',
    background: 'linear-gradient(135deg, rgba(20,129,165,0.9) 0%, rgba(0,163,255,0.75) 100%)',
    border: '1px solid rgba(20,129,165,0.6)',
    borderRadius: '6px',
    color: '#fff',
    fontSize: '13px',
    cursor: 'pointer',
    fontFamily: 'inherit',
    fontWeight: 600,
    display: 'flex',
    alignItems: 'center',
    justifyContent: 'center',
    gap: '5px',
  },
};

export default function NotifyCreator() {
  const [visible, setVisible] = useState(false);
  const [title, setTitle] = useState('');
  const [description, setDescription] = useState('');
  const [image, setImage] = useState('');
  const [bgColor, setBgColor] = useState('#21CAFF');
  const [time, setTime] = useState(10);
  const [size, setSize] = useState<NotifyMediaSize>('medium');
  const sizeRef = useRef<NotifyMediaSize>('medium');
  const [previewKey, setPreviewKey] = useState(0);
  const [showPreview, setShowPreview] = useState(false);

  useNuiEvent("open:notifyCreator", () => {
    setTitle('');
    setDescription('');
    setImage('');
    setBgColor('#21CAFF');
    setTime(10);
    setSize('medium');
    setShowPreview(false);
    setVisible(true);
  });

  const handleClose = useCallback(() => {
    setVisible(false);
    fetchNui('closeNotifyCreator', {});
  }, []);

  const handleSend = useCallback(() => {
    if (!title.trim()) return;
    fetchNui('sendNotifyMedia', { title, description, image, bgColor, time, size: sizeRef.current });
    setVisible(false);
  }, [title, description, image, bgColor, time]);

  const handlePreview = useCallback(() => {
    setPreviewKey(k => k + 1);
    setShowPreview(true);
  }, []);

  if (!visible) return <></>;

  return (
    <>
    <div style={s.overlay}>
      <div style={s.wrap}>
        <div style={s.panel}>
          <div style={s.header}>
            <div style={s.headerIcon}>
              <svg width="18" height="18" fill="none" viewBox="0 0 24 24" stroke="#1481a5" strokeWidth="1.5">
                <path strokeLinecap="round" strokeLinejoin="round" d="M14.857 17.082a23.848 23.848 0 005.454-1.31A8.967 8.967 0 0118 9.75v-.7V9A6 6 0 006 9v.75a8.967 8.967 0 01-2.312 6.022c1.733.64 3.56 1.085 5.455 1.31m5.714 0a24.255 24.255 0 01-5.714 0m5.714 0a3 3 0 11-5.714 0" />
              </svg>
            </div>
            <div>
              <span style={s.headerLabel}>Administração</span>
              <span style={s.headerTitle}>Notify Media</span>
            </div>
          </div>

          <div style={s.divider} />

          <div style={s.section}>
            <label style={s.label}>Título</label>
            <input
              type="text"
              value={title}
              onChange={e => setTitle(e.target.value)}
              placeholder="Título da notificação"
              style={s.input}
            />
          </div>

          <div style={s.section}>
            <label style={s.label}>Mensagem</label>
            <textarea
              value={description}
              onChange={e => setDescription(e.target.value)}
              placeholder="Descrição da notificação"
              rows={3}
              style={s.textarea}
            />
          </div>

          <div style={s.section}>
            <label style={s.label}>URL da Imagem</label>
            <input
              type="text"
              value={image}
              onChange={e => setImage(e.target.value)}
              placeholder="https://..."
              style={s.input}
            />
          </div>

          <div style={s.section}>
            <label style={s.label}>Duração (segundos)</label>
            <input
              type="number"
              value={time}
              onChange={e => setTime(Math.max(1, Math.min(60, Number(e.target.value))))}
              min={1}
              max={60}
              style={s.input}
            />
          </div>

          <div style={s.section}>
            <label style={s.label}>Tamanho da imagem</label>
            <div style={{ display: 'flex', gap: '8px' }}>
              {(['small', 'medium', 'large'] as NotifyMediaSize[]).map(opt => (
                <button
                  key={opt}
                  onClick={() => { setSize(opt); sizeRef.current = opt; }}
                  style={{
                    flex: 1,
                    padding: '7px',
                    borderRadius: '6px',
                    fontSize: '12px',
                    cursor: 'pointer',
                    fontFamily: 'inherit',
                    background: size === opt ? 'rgba(20,129,165,0.25)' : 'rgba(255,255,255,0.04)',
                    border: size === opt ? '1px solid rgba(20,129,165,0.6)' : '1px solid rgba(255,255,255,0.09)',
                    color: size === opt ? '#4db8d4' : 'rgba(255,255,255,0.45)',
                    transition: 'all 0.15s',
                  }}
                >
                  {opt === 'small' ? 'Pequeno' : opt === 'medium' ? 'Médio' : 'Grande'}
                </button>
              ))}
            </div>
          </div>

          <div style={s.section}>
            <label style={s.label}>Cor do fundo</label>
            <div style={s.presetRow}>
              {PRESET_COLORS.map(color => (
                <button
                  key={color}
                  onClick={() => setBgColor(color)}
                  title={color}
                  style={{
                    width: '22px',
                    height: '22px',
                    borderRadius: '50%',
                    background: color,
                    border: bgColor === color ? '2.5px solid #fff' : '2px solid rgba(255,255,255,0.1)',
                    cursor: 'pointer',
                    padding: 0,
                    outline: 'none',
                    boxShadow: bgColor === color ? `0 0 6px ${color}80` : 'none',
                    transition: 'transform 0.1s',
                  }}
                />
              ))}
            </div>
            <div style={s.colorRow}>
              <input
                type="color"
                value={bgColor}
                onChange={e => setBgColor(e.target.value)}
                style={{
                  width: '34px',
                  height: '28px',
                  padding: '1px 2px',
                  background: 'rgba(255,255,255,0.04)',
                  border: '1px solid rgba(255,255,255,0.12)',
                  borderRadius: '5px',
                  cursor: 'pointer',
                }}
              />
              <span style={s.colorHex}>{bgColor}</span>
              <div style={{
                flex: 1,
                height: '8px',
                borderRadius: '4px',
                background: `linear-gradient(90deg, ${bgColor}40 0%, ${bgColor} 100%)`,
                border: '1px solid rgba(255,255,255,0.06)',
              }} />
            </div>
          </div>

          <div style={s.footer}>
            <button onClick={handleClose} style={s.btnCancel}>Cancelar</button>
            <button onClick={handlePreview} style={s.btnPreview}>
              <svg width="13" height="13" fill="none" viewBox="0 0 24 24" stroke="currentColor" strokeWidth="1.8" style={{ display: 'inline', marginRight: '4px' }}>
                <path strokeLinecap="round" strokeLinejoin="round" d="M2.036 12.322a1.012 1.012 0 010-.639C3.423 7.51 7.36 4.5 12 4.5c4.638 0 8.573 3.007 9.963 7.178.07.207.07.431 0 .639C20.577 16.49 16.64 19.5 12 19.5c-4.638 0-8.573-3.007-9.964-7.178z" />
                <path strokeLinecap="round" strokeLinejoin="round" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z" />
              </svg>
              Prévia
            </button>
            <button onClick={handleSend} style={s.btnSend}>
              <svg width="13" height="13" fill="none" viewBox="0 0 24 24" stroke="currentColor" strokeWidth="2">
                <path strokeLinecap="round" strokeLinejoin="round" d="M6 12L3.269 3.126A59.768 59.768 0 0121.485 12 59.77 59.77 0 013.269 20.876L5.999 12zm0 0h7.5" />
              </svg>
              Enviar
            </button>
          </div>
        </div>

      </div>
    </div>

    {showPreview && (
      <div className="absolute right-[2.875rem] flex flex-col gap-3 top-[20.9375rem]">
        <NotifyMedia
          key={previewKey}
          title={title || 'Título da notificação'}
          description={description || 'Mensagem da notificação...'}
          image={image}
          bgColor={bgColor}
          time={time}
          size={size}
          preview
        />
      </div>
    )}
    </>
  );
}

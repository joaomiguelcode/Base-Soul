import React, {
  Context,
  createContext,
  useContext,
  useEffect,
  useState,
} from "react";
import { useNuiEvent } from "../hooks/useNuiEvent";
import { fetchNui } from "../utils/fetchNui";
import { isEnvBrowser } from "../utils/misc";
import { useNavigate } from "react-router-dom";

const VisibilityContext = createContext<VisibilityProviderValue | null>(null);

interface VisibilityProviderValue {
  setVisible: (visible: boolean) => void;
  visible: boolean;
}

export const VisibilityProvider: React.FC<{ children: React.ReactNode }> = ({
  children,
}) => {
  const [visible, setVisible] = useState(false);
  const [displayVisible, setDisplayVisible] = useState(false);
  const [panelLeaving, setPanelLeaving] = useState(false);
  const [panelEntered, setPanelEntered] = useState(false);
  const navigate = useNavigate();

  useNuiEvent("setVisible", (payload: boolean) => {
    setVisible(!!payload);
  });

  useEffect(() => {
    if (visible) {
      setDisplayVisible(true);
      setPanelLeaving(false);
      let raf2: number;
      const raf = requestAnimationFrame(() => {
        raf2 = requestAnimationFrame(() => setPanelEntered(true));
      });
      return () => {
        cancelAnimationFrame(raf);
        cancelAnimationFrame(raf2);
      };
    } else {
      setPanelLeaving(true);
      const t = setTimeout(() => {
        setDisplayVisible(false);
        setPanelEntered(false);
      }, 300);
      return () => clearTimeout(t);
    }
  }, [visible]);

  useEffect(() => {
    if (!visible) return;

    const keyHandler = (e: KeyboardEvent) => {
      if (["Escape"].includes(e.code)) {
        setTimeout(() => navigate("/"), 100);
        fetchNui("hideFrame");
        setVisible(false);
      }
    };

    window.addEventListener("keydown", keyHandler);
    return () => window.removeEventListener("keydown", keyHandler);
  }, [visible, navigate]);

  useEffect(() => {
    if (isEnvBrowser()) setVisible(true);
  }, []);

  const slidePanelClass = [
    "slide-panel",
    panelLeaving ? "slide-panel-leave" : panelEntered ? "slide-panel-enter-to" : "slide-panel-enter-from",
  ].join(" ");

  return (
    <VisibilityContext.Provider value={{ visible, setVisible }}>
      {displayVisible && <div className={slidePanelClass}>{children}</div>}
    </VisibilityContext.Provider>
  );
};

export const useVisibility = () =>
  useContext<VisibilityProviderValue>(
    VisibilityContext as Context<VisibilityProviderValue>
  );

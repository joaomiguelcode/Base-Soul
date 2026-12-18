import React, { createContext, useEffect, useRef, useState } from "react";
import { cn, isEnvBrowser } from "@/utils/misc";

import { AnimationProvider } from "./Animation";
import { NuiVisibilityFrame } from "@/types";
import { Post } from "@/hooks/post";
import { listen } from "@/hooks/listen";
import { observe } from "@/hooks/observe";
import Blur from "../../public/Blur.png";


export const VisibilityContext = createContext<NuiVisibilityFrame | null>(null);

export const VisibilityProvider = ({
  children,
}: {
  children: React.ReactNode;
}) => {
  const [visible, setVisible] = useState(false);
  const prevVisibleRef = useRef(false);
  observe<boolean>("ui:visibility", setVisible);
  observe<string | number[]>("ui:color", (data) => {
    const value = Array.isArray(data) ? data.join(", ") : data;
    document.documentElement.style.setProperty("--main-color", value);
  });
  listen<KeyboardEvent>("keydown", (e) => {
    if (visible && ["Escape"].includes(e.code)) {
      // Cancela o abastecimento ao pressionar ESC
      Post.create("Cancel", {}, { success: true });
      setVisible(false);
    }
  });
  useEffect(() => {
    // Só remove foco ao *fechar* a UI de abastecimento (true → false). Se rodar com visible=false no mount,
    // derruba o foco do menu do posto (que não usa ui:visibility).
    if (prevVisibleRef.current && !visible && !isEnvBrowser()) {
      Post.create("removeFocus");
    }
    prevVisibleRef.current = visible;
  }, [visible]);
  return (
    <VisibilityContext.Provider
      value={{
        visible,
        setVisible,
      }}
    >
      <AnimationProvider show={visible}>
        <div
          className={cn("h-screen", {
            "bg-[#0b1016]": isEnvBrowser(),
          })}
        >
          <img
            src={Blur}
            draggable={false}
            className="pointer-events-none absolute inset-0 h-full w-full object-cover opacity-[0.22]"
            alt=""
          />
          {children}
        </div>
      </AnimationProvider>
    </VisibilityContext.Provider>
  );
};

import { useState } from "react";
import Player from "../components/Player";
import TopInfos from "../components/TopInfos";
import Vehicle from "../components/Vehicle";
import { useNuiEvent } from "../hooks/useNuiEvent";
import { isEnvBrowser } from "../utils/misc";
import Coupom from "../components/Coupom";
import Request from "../components/Request";
import NotifyItensContainer from "../components/NotifyItensContainer";
import NotifyCallContainer from "../components/NotifyCallContainer";
import NotifyContainer from "../components/NotifyContainer";
import clsx from "clsx";
import Progress from "../components/Progress";
import Hoverfy from "../components/Hoverfy";
import NotifyEventContainer from "../components/NotifyEventContainer";
import NotifyMediaContainer from "../components/NotifyMediaContainer";
import NotifyCreator from "../components/NotifyCreator";
type HudMode = "full" | "hidden" | "notifiesOnly";

export default function Home() {
  const [hudMode, setHudMode] = useState<HudMode>(
    isEnvBrowser() ? "full" : "hidden"
  );
  const [logo, setLogo] = useState('./assets/logo/logo.gif');
  const [hood, setHood] = useState(false);
  const [inAction, setInAction] = useState(false);
  const [radio, setRadio] = useState(0);
  const [micLevel, setMicLevel] = useState('NORMAL');

  useNuiEvent("show:hud", () => setHudMode("full"));
  useNuiEvent("hide:hud", () => setHudMode("hidden"));
  useNuiEvent("hide:hudMain", () => setHudMode("notifiesOnly"));
  useNuiEvent("edit:hood", setHood);
  useNuiEvent("edit:logo", setLogo);
  useNuiEvent("edit:actionMode", setInAction);
  useNuiEvent("edit:radio", setRadio);
  useNuiEvent("edit:micLevel", setMicLevel);

  if (hood) return <div className="w-screen h-screen bg-black"></div>;

  return (
    <div className="relative w-screen h-screen">
      {hudMode !== "hidden" && (
        <div id="responsive" className={clsx("w-screen h-screen animate-fade")}>
          <NotifyItensContainer />
          <NotifyCallContainer />
          <NotifyContainer />
          <NotifyEventContainer />
          <NotifyMediaContainer />
          {hudMode === "full" && (
            <>
              <Progress />
              <Player />
              <TopInfos inAction={inAction} radio={radio} micLevel={micLevel} />
              <Vehicle />
              <Coupom />
              <Hoverfy />
              <img
                className="h-[8.5rem] animate-fade absolute top-[7%] left-1/2 transform -translate-x-1/2 -translate-y-1/2"
                src={logo}
                alt=""
              />
            </>
          )}
        </div>
      )}
      <Request />
      <NotifyCreator />
    </div>
  );
}

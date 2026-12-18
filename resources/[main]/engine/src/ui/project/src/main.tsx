import "@/style/global.css";

import { Debugger } from "@/utils/debugger";
import Interface from "@/components/Interface";
import PumpMenu from "@/components/PumpMenu";
import React from "react";
import ReactDOM from "react-dom/client";
import { VisibilityProvider } from "@/providers/Visibility";
import { Listners } from "./Listners";

new Debugger([
  {
    action: "ui:color",
    data: "0, 229, 255",
  },
  {
    action: "ui:visibility",
    data: true,
  },
  {
    action: 'ui:set.nui',
    data: {
      description: 'Clinton Avenue',
      pricePerLitro: 50
    }
  },
  {
    action: 'ui:percentage',
    data: 10
  },
]);

ReactDOM.createRoot(document.getElementById("root")!).render(
  <React.StrictMode>
    <Listners />
    {/* Menu do posto: fora do VisibilityProvider para não depender de ui:visibility (senão monta Interface de abastecimento junto) */}
    <PumpMenu />
    <VisibilityProvider>
      <Interface />
    </VisibilityProvider>
  </React.StrictMode>,
);

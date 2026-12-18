import { Route, Routes, useNavigate } from "react-router-dom";
import { useNuiEvent } from "./hooks/useNuiEvent";
import { VisibilityProvider, useVisibility } from "./providers/visibility";
import Home from "./pages/Home";
import ItemsPage from "./pages/ItemsPage";

export default function App() {

  return (
    <VisibilityProvider>
      <Routes>
        <Route path="*" element={<Home />} />
        <Route path="/items" element={<ItemsPage />} />
      </Routes>
    </VisibilityProvider>
  );
}

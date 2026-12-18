import { Navigate, Route, Routes } from "react-router-dom";
import Home from "./pages/home";
import LineUp from "./pages/lineup";
import MatchManager from "./pages/match-manager";
import PlayersMatch from "./pages/players-match";
import Spectate from "./pages/spectate";

export default function App() {
  return (
    <Routes>
      <Route path="*" element={<Home />} />
      <Route path="/spectate" element={<Spectate />} />
      <Route path="/lineup" element={<LineUp />} />
      <Route path="/match-manager" element={<MatchManager />} />
      <Route path="/players-match" element={<PlayersMatch />} />
    </Routes>
  );
}

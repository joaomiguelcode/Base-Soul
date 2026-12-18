import MemberList from "./MemberList";
import UserI from "./UserI";

export default function Main() {
  return (
    <div className="h-full p-5 grid grid-cols-[1fr_400px] gap-4 min-h-0">
      {/* Coluna Esquerda - Ranking */}
      <div className="flex flex-col min-h-0 min-w-0">
        <MemberList />
      </div>

      {/* Coluna Direita - Info do Usuário */}
      <div className="flex flex-col gap-4">
        <UserI />
      </div>
    </div>
  );
}

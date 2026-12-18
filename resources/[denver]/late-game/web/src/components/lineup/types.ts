export interface IPlayer {
  name: string;
  userId: number;
}

export interface ILineUp {
  maxPlayers: number;
  players: IPlayer[];
}

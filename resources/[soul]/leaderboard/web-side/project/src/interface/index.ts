export interface IPlayer {
  name: string;
  user_id: number;
  time: string;
  isOnline: boolean;
  isTheBest: boolean;
  avatar: string;
}

export interface IInfos {
  pos: number;
  hours: number;
  minutes: number;
  seconds: number;
  name: string;
  avatar: string;
  user_id: number;
}

export interface IProgress {
  hours: number;
  progress: number;
  isRewarded?: boolean;
}

export interface IItem {
  name: string;
  amount?: number;
  index: string;
}

export interface ICar {
  spawn_car: string;
  name?: string;
}

export interface IRewards {
  Items: IItem[];
  car_list?: ICar[];
  Progress: IProgress;
}
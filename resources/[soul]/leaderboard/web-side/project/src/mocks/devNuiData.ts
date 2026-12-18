import type { IInfos, IPlayer, IRewards } from '../interface';

const placeholderAvatar =
  'data:image/svg+xml,' +
  encodeURIComponent(
    '<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64"><rect fill="%2314181e" width="64" height="64"/><text x="50%" y="54%" dominant-baseline="middle" text-anchor="middle" fill="%231481a5" font-size="22" font-family="sans-serif">?</text></svg>',
  );

export const mockPlayersList: IPlayer[] = [
  {
    name: 'Ana Souza',
    user_id: 1001,
    time: '142:30',
    isOnline: true,
    isTheBest: true,
    avatar: placeholderAvatar,
  },
  {
    name: 'Bruno Lima',
    user_id: 1002,
    time: '118:12',
    isOnline: false,
    isTheBest: false,
    avatar: placeholderAvatar,
  },
  {
    name: 'Carla Mendes',
    user_id: 1003,
    time: '96:45',
    isOnline: true,
    isTheBest: false,
    avatar: placeholderAvatar,
  },
  {
    name: 'Diego Rocha',
    user_id: 1004,
    time: '72:00',
    isOnline: false,
    isTheBest: false,
    avatar: placeholderAvatar,
  },
  {
    name: 'Elena Prado',
    user_id: 1005,
    time: '54:18',
    isOnline: true,
    isTheBest: false,
    avatar: placeholderAvatar,
  },
];

export const mockUserInfos: IInfos = {
  pos: 4,
  hours: 72,
  minutes: 15,
  seconds: 42,
  name: 'Dev Preview',
  avatar: placeholderAvatar,
  user_id: 9999,
};

export const mockRewardsList: IRewards[] = [
  {
    Items: [
      { index: 'backpack', amount: 1, name: 'Mochila' },
      { index: 'water', amount: 2, name: 'Água' },
    ],
    car_list: [],
    Progress: { hours: 6, progress: 100, isRewarded: false },
  },
  {
    Items: [
      { index: 'radio', amount: 1, name: 'Rádio' },
      { index: 'cellphone', amount: 1, name: 'Celular' },
    ],
    car_list: [],
    Progress: { hours: 24, progress: 62, isRewarded: false },
  },
  {
    Items: [
      { index: 'medkit', amount: 1, name: 'Kit Médico' },
    ],
    car_list: [{ spawn_car: 'exemplar', name: 'Exemplar' }],
    Progress: { hours: 120, progress: 100, isRewarded: true },
  },
];

export const mockImagesUrl = {
  url: 'http://images.soulrpgg.com.br/soulimages/newImages',
};

type DevNuiMockKey =
  | 'getList'
  | 'getInfos'
  | 'setRewards'
  | 'getImagesURL'
  | 'hideFrame'
  | 'reedemItems';

export const devNuiMocks: Record<DevNuiMockKey, unknown> = {
  getList: mockPlayersList,
  getInfos: mockUserInfos,
  setRewards: mockRewardsList,
  getImagesURL: mockImagesUrl,
  hideFrame: {},
  reedemItems: 'ok',
};

export function getDevNuiMock<T>(eventName: string): T | undefined {
  if (eventName in devNuiMocks) {
    return devNuiMocks[eventName as DevNuiMockKey] as T;
  }
  return undefined;
}

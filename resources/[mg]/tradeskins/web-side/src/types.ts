export type SkinItem = {
  skinId: string
  name: string
  weaponModel: string
  imageURL?: string
}

export type InviteData = {
  fromPassport: number
  fromName: string
  expiresAt: number
}

export type TradeSessionData = {
  id: number
  status: string
  expiresAt: number
  selfPassport: number
  otherPassport: number
  selfOffer: SkinItem[]
  otherOffer: SkinItem[]
  selfConfirmed: boolean
  otherConfirmed: boolean
  selfLocked: boolean
  otherLocked: boolean
  canAddSkins: boolean
}

export type TradeStatePayload = {
  inventory: SkinItem[]
  session: TradeSessionData | null
  pendingInvite: InviteData | null
}

export type HistoryItem = {
  id: number
  selfPassport: number
  otherPassport: number
  selfOffer: Array<{ skinId: string; name: string; weaponModel: string }>
  otherOffer: Array<{ skinId: string; name: string; weaponModel: string }>
  createdAt: number
}

export type ServerResponse = {
  ok: boolean
  message: string
  payload: TradeStatePayload
}

export type NuiEventMessage = {
  action: 'open' | 'state' | 'close' | 'preview:open' | 'preview:close' | 'trade:success'
  payload?: TradeStatePayload
}

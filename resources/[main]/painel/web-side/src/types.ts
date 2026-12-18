export interface Member {
  name: string
  phone: string
  status: boolean
  login: string
  id: number
  role: string
  inService?: boolean
}

export interface ExtractItem {
  org: string
  name: string
  passport: number
  action: string
  amount: number
  date: string
}

export interface ShowUiPayload {
  action: 'showUi'
  resourceName?: string
  orgName: string
  memberList: Member[]
  max: number
  totalOnline: number
  hasService?: boolean
  playerName?: string
  playerId?: number
  playerMugshot?: string
  restrictedPanel?: boolean
  showCupulaCategory?: boolean
  cupulaMembers?: CupulaMember[]
  adminHierarchy?: string[]
  roleHierarchy?: string[]
}

export interface CupulaMember {
  id: number
  name: string
  phone: string
  adminLevel: number
  adminRole: string
}

export type NuiMessage =
  | ShowUiPayload
  | { action: 'closeUi' }
  | { action: 'forceUpdate' }
  | { action: 'updateMembers'; memberList: Member[]; totalOnline: number; hasService?: boolean; roleHierarchy?: string[] }
  | { action: 'updateCupulaMembers'; cupulaMembers: CupulaMember[]; adminHierarchy?: string[] }

export type ViewId = 'home' | 'members' | 'vault' | 'extracts' | 'uniformes' | 'permissoes' | 'cupula'

export type PermissionType = 'bau' | 'craft' | 'rota'

export interface PermissionGrant {
  type: 'role' | 'id'
  value: string
}

export type PermissionsState = Record<PermissionType, PermissionGrant[]>

export interface SidebarItem {
  id: ViewId
  label: string
}

export interface AvisoItem {
  title: string
  text: string
  createdAt: string
  author: string
}

export const AVISO_TITLE_MAX = 50
export const AVISO_TEXT_MAX = 300
export const AVISO_LIST_MAX = 4
export const AVISO_DURATION_HOURS = 24

export interface UniformPiece {
  id: string
  label: string
}

export interface Uniform {
  id: number | string
  name: string
  pieces: UniformPiece[]
}

export interface CreateUniformPiecePayload {
  type: string
  number: number
  color: number
  numberFemale: number
  colorFemale: number
}

export interface UniformPieceTypeOption {
  value: string
  label: string
}

export const UNIFORM_PIECE_TYPES: UniformPieceTypeOption[] = [
  { value: 'hat', label: 'Chapéu' },
  { value: 'mask', label: 'Máscara' },
  { value: 'torso', label: 'Blusa' },
  { value: 'jaqueta', label: 'Jaqueta' },
  { value: 'colete', label: 'Colete' },
  { value: 'legs', label: 'Calça' },
  { value: 'bag', label: 'Mochila' },
  { value: 'feet', label: 'Sapatos' },
  { value: 'accessory', label: 'Acessório' },
]

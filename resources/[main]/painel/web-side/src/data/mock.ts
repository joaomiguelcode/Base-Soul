import type { Member, ExtractItem, SidebarItem, AvisoItem, Uniform, PermissionsState } from '../types'

export const MOCK_MEMBERS: Member[] = [
  { name: 'Miguel Dev', phone: '333-333', status: true, login: '24/02/2025 14:30', id: 1001, role: 'Líder' },
  { name: 'Miguel Dev', phone: '444-111', status: true, login: '24/02/2025 14:28', id: 1002, role: 'Sub-líder' },
  { name: 'Miguel Dev', phone: '555-222', status: false, login: '23/02/2025 18:00', id: 1003, role: 'Membro' },
  { name: 'Miguel Dev', phone: '666-333', status: true, login: '24/02/2025 14:15', id: 1004, role: 'Membro' },
  { name: 'Miguel Dev', phone: '777-444', status: false, login: '22/02/2025 09:45', id: 1005, role: 'Novato' },
  { name: 'Miguel Dev', phone: '888-555', status: true, login: '24/02/2025 12:00', id: 1006, role: 'Membro' },
  { name: 'Miguel Dev', phone: '999-666', status: false, login: '23/02/2025 20:15', id: 1007, role: 'Membro' },
  { name: 'Miguel Dev', phone: '111-777', status: true, login: '24/02/2025 10:30', id: 1008, role: 'Sub-líder' },
  { name: 'Miguel Dev', phone: '222-888', status: false, login: '21/02/2025 16:45', id: 1009, role: 'Novato' },
  { name: 'Miguel Dev', phone: '333-999', status: true, login: '24/02/2025 09:00', id: 1010, role: 'Membro' },
]

export const MOCK_EXTRACTS: ExtractItem[] = [
  { org: 'Paramedic01', name: 'Miguel Dev', passport: 1001, action: 'deposit', amount: 5000, date: '24/02/2025 14:20:00' },
  { org: 'Paramedic01', name: 'Miguel Dev', passport: 1002, action: 'withdraw', amount: 2000, date: '24/02/2025 13:50:00' },
  { org: 'Paramedic01', name: 'Miguel Dev', passport: 1001, action: 'deposit', amount: 10000, date: '23/02/2025 18:30:00' },
  { org: 'Paramedic01', name: 'Miguel Dev', passport: 1004, action: 'withdraw', amount: 1500, date: '23/02/2025 16:00:00' },
]

export const MOCK_ORG_BALANCE = 125000
export const MOCK_PLAYER_BALANCE = 45000

export const MOCK_AVISOS: AvisoItem[] = [
  { title: '', text: 'Reunião geral na sexta às 20h.', createdAt: '24/02/2025 14:00', author: 'Miguel Dev' },
  { title: '', text: 'Novo procedimento de atendimento em vigor.', createdAt: '23/02/2025 18:30', author: 'Miguel Dev' },
  { title: '', text: 'Manutenção do sistema em 01/03.', createdAt: '22/02/2025 09:00', author: 'Miguel Dev' },
]

export const SIDEBAR_ITEMS: SidebarItem[] = [
  { id: 'home', label: 'Início' },
  { id: 'members', label: 'Membros' },
  { id: 'vault', label: 'Cofre' },
  { id: 'uniformes', label: 'Uniformes' },
  { id: 'permissoes', label: 'Permissões' },
]

/** Cargos da hierarquia para dropdown (o back pode expor outra lista) */
export const MOCK_ROLES = ['Líder', 'Sub-líder', 'Membro', 'Novato']

export const MOCK_PERMISSOES: PermissionsState = {
  bau: [
    { type: 'role', value: 'Líder' },
    { type: 'id', value: '1002' },
  ],
  craft: [{ type: 'role', value: 'Sub-líder' }],
  rota: [{ type: 'role', value: 'Membro' }, { type: 'id', value: '1005' }],
}

export const MOCK_UNIFORMES: Uniform[] = [
  {
    id: 1,
    name: 'Uniforme 1',
    pieces: [
      { id: 'hat', label: 'Chapéu' },
      { id: 'torso', label: 'Blusa' },
      { id: 'legs', label: 'Calça' },
      { id: 'feet', label: 'Sapatos' },
    ],
  },
  {
    id: 2,
    name: 'Uniforme 2',
    pieces: [
      { id: 'torso', label: 'Camisa' },
      { id: 'legs', label: 'Calça' },
      { id: 'feet', label: 'Sapatos' },
    ],
  },
]

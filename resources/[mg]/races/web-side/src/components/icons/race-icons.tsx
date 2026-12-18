import { SVGProps } from 'react'

export function ExplosiveIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M12 22C8 22 5 19 5 15C5 11 8 8 10 6C11 5 11.5 3 12 2C12.5 3 13 5 14 6C16 8 19 11 19 15C19 19 16 22 12 22Z" fill="currentColor" opacity="0.3"/>
      <path d="M12 21C9 21 7 18.5 7 15.5C7 12.5 9 10 11 8.5C11.5 8 12 6.5 12 5C12 6.5 12.5 8 13 8.5C15 10 17 12.5 17 15.5C17 18.5 15 21 12 21Z" fill="currentColor" opacity="0.6"/>
      <path d="M12 18C10.5 18 9.5 16.8 9.5 15.2C9.5 13.6 10.5 12 11.5 11C11.8 10.7 12 9.8 12 9C12 9.8 12.2 10.7 12.5 11C13.5 12 14.5 13.6 14.5 15.2C14.5 16.8 13.5 18 12 18Z" fill="currentColor" opacity="0.9"/>
      <ellipse cx="10.5" cy="14" rx="1" ry="1.5" fill="currentColor" opacity="0.4"/>
      <ellipse cx="13.5" cy="13.5" rx="0.8" ry="1.2" fill="currentColor" opacity="0.4"/>
    </svg>
  )
}

export function GhostIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M12 3C7.5 3 4 6.5 4 11V18C4 18 4.5 17 5.5 17C6.5 17 7 18 8 18C9 18 9.5 17 10.5 17C11.5 17 12 18 12 18C12 18 12.5 17 13.5 17C14.5 17 15 18 16 18C17 18 17.5 17 18.5 17C19.5 17 20 18 20 18V11C20 6.5 16.5 3 12 3Z" fill="currentColor" opacity="0.8"/>
      <circle cx="9" cy="10" r="1.5" fill="currentColor"/>
      <circle cx="15" cy="10" r="1.5" fill="currentColor"/>
      <path d="M8 13C8 13 10 14 12 14C14 14 16 13 16 13" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" opacity="0.6"/>
    </svg>
  )
}

export function TrainingIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <circle cx="12" cy="12" r="9" stroke="currentColor" strokeWidth="2" opacity="0.3"/>
      <circle cx="12" cy="12" r="6" stroke="currentColor" strokeWidth="2" opacity="0.5"/>
      <circle cx="12" cy="12" r="3" fill="currentColor" opacity="0.8"/>
      <path d="M12 3V5M12 19V21M3 12H5M19 12H21" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
      <circle cx="12" cy="12" r="1" fill="currentColor"/>
    </svg>
  )
}

export function DriftIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M3 15C3 15 5 13 8 13C11 13 12 15 15 15C18 15 20 13 20 13" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" opacity="0.8"/>
      <path d="M4 11C4 11 6 9 9 9C12 9 13 11 16 11C19 11 21 9 21 9" stroke="currentColor" strokeWidth="2" strokeLinecap="round" opacity="0.6"/>
      <path d="M5 19C5 19 7 17 10 17C13 17 14 19 17 19C19.5 19 21 17.5 21 17.5" stroke="currentColor" strokeWidth="2" strokeLinecap="round" opacity="0.5"/>
      <path d="M2 7C2 7 4 5 7 5C10 5 11 7 14 7C17 7 19 5 19 5" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" opacity="0.3"/>
    </svg>
  )
}

export function BetIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <rect x="3" y="6" width="14" height="10" rx="1.5" stroke="currentColor" strokeWidth="2" fill="currentColor" opacity="0.3"/>
      <rect x="5" y="9" width="10" height="4" rx="1" fill="currentColor" opacity="0.5"/>
      <circle cx="10" cy="11" r="1.5" fill="currentColor" opacity="0.8"/>
      <rect x="7" y="8" width="14" height="10" rx="1.5" stroke="currentColor" strokeWidth="2" fill="currentColor" opacity="0.2"/>
      <rect x="9" y="11" width="10" height="4" rx="1" fill="currentColor" opacity="0.4"/>
      <circle cx="14" cy="13" r="1.5" fill="currentColor" opacity="0.7"/>
      <path d="M14 10V16M12.5 11.5H15C15.5 11.5 16 12 16 12.5C16 13 15.5 13.5 15 13.5H13C12.5 13.5 12 14 12 14.5C12 15 12.5 15.5 13 15.5H15.5" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round"/>
    </svg>
  )
}

export function CheckpointIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M5 4H19V20H5L8 12L5 4Z" fill="currentColor" opacity="0.3"/>
      <rect x="5" y="4" width="7" height="4" fill="currentColor"/>
      <rect x="12" y="8" width="7" height="4" fill="currentColor"/>
      <rect x="5" y="12" width="7" height="4" fill="currentColor"/>
      <rect x="12" y="16" width="7" height="4" fill="currentColor"/>
      <path d="M5 4V20H19V4H5Z" stroke="currentColor" strokeWidth="2"/>
    </svg>
  )
}

export function TimeAttackIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <circle cx="12" cy="13" r="8" stroke="currentColor" strokeWidth="2" opacity="0.8"/>
      <path d="M12 9V13L15 15" stroke="currentColor" strokeWidth="2" strokeLinecap="round" opacity="0.9"/>
      <path d="M10 3H14M12 3V5" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
      <path d="M19 6L20.5 4.5M4.5 4.5L6 6" stroke="currentColor" strokeWidth="2" strokeLinecap="round" opacity="0.6"/>
      <circle cx="12" cy="13" r="1" fill="currentColor"/>
    </svg>
  )
}

export function EliminationIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M12 3L14.5 8.5L20 9.5L16 14L17 19.5L12 17L7 19.5L8 14L4 9.5L9.5 8.5L12 3Z" fill="currentColor" opacity="0.8"/>
      <path d="M12 3L14.5 8.5L20 9.5L16 14L17 19.5L12 17L7 19.5L8 14L4 9.5L9.5 8.5L12 3Z" stroke="currentColor" strokeWidth="1.5"/>
      <path d="M8 8L16 16M16 8L8 16" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round"/>
    </svg>
  )
}

export function OffroadIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M3 18L5 16L7 17L9 15L11 16L13 14L15 15L17 13L19 14L21 12" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
      <circle cx="8" cy="19" r="2.5" stroke="currentColor" strokeWidth="2" fill="currentColor" opacity="0.3"/>
      <circle cx="16" cy="19" r="2.5" stroke="currentColor" strokeWidth="2" fill="currentColor" opacity="0.3"/>
      <path d="M6 17H18C19 17 19 16 19 15V10C19 9 18 8 17 8H13L11 5H8C7 5 6 6 6 7V17Z" stroke="currentColor" strokeWidth="2" fill="currentColor" opacity="0.2"/>
      <path d="M6 12H10M13 12H19" stroke="currentColor" strokeWidth="1.5" opacity="0.6"/>
    </svg>
  )
}
  
export function HomeIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M3 12L5 10M21 12L19 10M19 10L12 3L5 10M19 10V20C19 20.5523 18.5523 21 18 21H15M5 10V20C5 20.5523 5.44772 21 6 21H9M9 21V16C9 15.4477 9.44772 15 10 15H14C14.5523 15 15 15.4477 15 16V21M9 21H15" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
    </svg>
  )
}

export function PlusIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M12 5V19M5 12H19" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round"/>
    </svg>
  )
}

export function HistoryIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M3 12C3 7.02944 7.02944 3 12 3C16.9706 3 21 7.02944 21 12C21 16.9706 16.9706 21 12 21C9.5 21 7.25 19.9 5.75 18.25" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
      <path d="M12 7V12L15 15" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
      <path d="M1 18L5.75 18.25L6 13.5" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
    </svg>
  )
}

export function TrophyIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M6 4H18V8C18 11.3137 15.3137 14 12 14C8.68629 14 6 11.3137 6 8V4Z" fill="currentColor" opacity="0.3"/>
      <path d="M6 4H18V8C18 11.3137 15.3137 14 12 14C8.68629 14 6 11.3137 6 8V4Z" stroke="currentColor" strokeWidth="2"/>
      <path d="M18 6H20C21.1046 6 22 6.89543 22 8C22 9.10457 21.1046 10 20 10H18M6 6H4C2.89543 6 2 6.89543 2 8C2 9.10457 2.89543 10 4 10H6" stroke="currentColor" strokeWidth="2"/>
      <path d="M12 14V17M9 20H15M10 17H14V20H10V17Z" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
    </svg>
  )
}

export function UserIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <circle cx="12" cy="8" r="4" fill="currentColor" opacity="0.3"/>
      <circle cx="12" cy="8" r="4" stroke="currentColor" strokeWidth="2"/>
      <path d="M6 21C6 17.134 8.68629 14 12 14C15.3137 14 18 17.134 18 21" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
    </svg>
  )
}

export function ArrowLeftIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M19 12H5M5 12L12 19M5 12L12 5" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round"/>
    </svg>
  )
}

export function RaceIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M3 17H21M3 12H21M3 7H21" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
      <circle cx="7" cy="7" r="2" fill="currentColor"/>
      <circle cx="17" cy="12" r="2" fill="currentColor"/>
      <circle cx="12" cy="17" r="2" fill="currentColor"/>
    </svg>
  )
}

export function TargetIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <circle cx="12" cy="12" r="9" stroke="currentColor" strokeWidth="2"/>
      <circle cx="12" cy="12" r="6" stroke="currentColor" strokeWidth="2"/>
      <circle cx="12" cy="12" r="3" fill="currentColor"/>
      <circle cx="12" cy="12" r="1.5" fill="currentColor" opacity="0.5"/>
    </svg>
  )
}

export function UsersIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <circle cx="9" cy="7" r="3" stroke="currentColor" strokeWidth="2"/>
      <path d="M3 21C3 17.134 5.68629 14 9 14C12.3137 14 15 17.134 15 21" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
      <circle cx="17" cy="7" r="3" stroke="currentColor" strokeWidth="2" opacity="0.6"/>
      <path d="M21 21C21 18.5 19.5 16.5 17 16" stroke="currentColor" strokeWidth="2" strokeLinecap="round" opacity="0.6"/>
    </svg>
  )
}

export function CarIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M6 17H18C19 17 19 16 19 15V10C19 9 18 8 17 8H13L11 5H8C7 5 6 6 6 7V17Z" stroke="currentColor" strokeWidth="2" fill="currentColor" opacity="0.2"/>
      <circle cx="8" cy="17" r="2" stroke="currentColor" strokeWidth="2" fill="currentColor" opacity="0.3"/>
      <circle cx="16" cy="17" r="2" stroke="currentColor" strokeWidth="2" fill="currentColor" opacity="0.3"/>
      <path d="M6 12H10M13 12H19" stroke="currentColor" strokeWidth="1.5"/>
    </svg>
  )
}

export function DollarIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M12 2V22M17 5H9.5C8.57174 5 7.6815 5.36875 7.02513 6.02513C6.36875 6.6815 6 7.57174 6 8.5C6 9.42826 6.36875 10.3185 7.02513 10.9749C7.6815 11.6313 8.57174 12 9.5 12H14.5C15.4283 12 16.3185 12.3687 16.9749 13.0251C17.6313 13.6815 18 14.5717 18 15.5C18 16.4283 17.6313 17.3185 16.9749 17.9749C16.3185 18.6313 15.4283 19 14.5 19H6" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
    </svg>
  )
}

export function MapPinIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M12 22C12 22 20 16 20 10C20 5.58172 16.4183 2 12 2C7.58172 2 4 5.58172 4 10C4 16 12 22 12 22Z" stroke="currentColor" strokeWidth="2" fill="currentColor" opacity="0.2"/>
      <circle cx="12" cy="10" r="3" stroke="currentColor" strokeWidth="2" fill="currentColor" opacity="0.4"/>
    </svg>
  )
}

export function AwardIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <circle cx="12" cy="9" r="6" stroke="currentColor" strokeWidth="2" fill="currentColor" opacity="0.2"/>
      <path d="M9 15L7 21L12 18L17 21L15 15" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" fill="currentColor" opacity="0.2"/>
      <circle cx="12" cy="9" r="3" fill="currentColor" opacity="0.5"/>
    </svg>
  )
}

export function TrendingUpIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M3 17L9 11L13 15L21 7M21 7H15M21 7V13" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
    </svg>
  )
}

export function TimerIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <circle cx="12" cy="13" r="8" stroke="currentColor" strokeWidth="2"/>
      <path d="M12 9V13L15 15" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
      <path d="M10 3H14M12 3V5" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
    </svg>
  )
}

export function CrownIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M3 18H21L19 8L14 12L12 6L10 12L5 8L3 18Z" fill="currentColor" opacity="0.3"/>
      <path d="M3 18H21L19 8L14 12L12 6L10 12L5 8L3 18Z" stroke="currentColor" strokeWidth="2" strokeLinejoin="round"/>
      <path d="M3 18H21V20H3V18Z" fill="currentColor"/>
      <circle cx="5" cy="8" r="1.5" fill="currentColor"/>
      <circle cx="12" cy="6" r="1.5" fill="currentColor"/>
      <circle cx="19" cy="8" r="1.5" fill="currentColor"/>
    </svg>
  )
}

export function CalendarIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <rect x="3" y="6" width="18" height="15" rx="2" stroke="currentColor" strokeWidth="2" fill="currentColor" opacity="0.1"/>
      <path d="M3 10H21" stroke="currentColor" strokeWidth="2"/>
      <path d="M7 3V7M17 3V7" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
    </svg>
  )
}

export function EyeIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M12 5C7 5 2.73 8.11 1 12.5C2.73 16.89 7 20 12 20C17 20 21.27 16.89 23 12.5C21.27 8.11 17 5 12 5Z" stroke="currentColor" strokeWidth="2" fill="currentColor" opacity="0.1"/>
      <circle cx="12" cy="12.5" r="3.5" stroke="currentColor" strokeWidth="2" fill="currentColor" opacity="0.3"/>
      <circle cx="12" cy="12.5" r="1.5" fill="currentColor"/>
    </svg>
  )
}

export function ZoomInIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <circle cx="11" cy="11" r="7" stroke="currentColor" strokeWidth="2"/>
      <path d="M11 8V14M8 11H14" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
      <path d="M16 16L21 21" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
    </svg>
  )
}

export function ZoomOutIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <circle cx="11" cy="11" r="7" stroke="currentColor" strokeWidth="2"/>
      <path d="M8 11H14" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
      <path d="M16 16L21 21" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
    </svg>
  )
}

export function XIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M18 6L6 18M6 6L18 18" stroke="currentColor" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round"/>
    </svg>
  )
}

export function SettingsIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M11 4H4C3.44772 4 3 4.44772 3 5V20C3 20.5523 3.44772 21 4 21H19C19.5523 21 20 20.5523 20 20V13" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
      <path d="M18.5 2.5C18.8978 2.10218 19.4374 1.87868 20 1.87868C20.5626 1.87868 21.1022 2.10218 21.5 2.5C21.8978 2.89782 22.1213 3.43739 22.1213 4C22.1213 4.56261 21.8978 5.10218 21.5 5.5L12 15L8 16L9 12L18.5 2.5Z" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" fill="currentColor" opacity="0.2"/>
    </svg>
  )
}

export function StoreIcon(props: SVGProps<SVGSVGElement>) {
  return (
    <svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg" {...props}>
      <path d="M3 9L5 3H19L21 9M3 9V20H21V9M3 9H21" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round"/>
      <path d="M9 14V20M15 14V20M12 14V20" stroke="currentColor" strokeWidth="2" strokeLinecap="round"/>
      <path d="M4 9C4 9 6 11 12 11C18 11 20 9 20 9" stroke="currentColor" strokeWidth="1.5" strokeLinecap="round" opacity="0.7"/>
    </svg>
  )
}


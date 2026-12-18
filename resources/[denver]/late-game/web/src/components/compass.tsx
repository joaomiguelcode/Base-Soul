import { useEffect, useState } from 'react'
import styles from './compass.module.css'
import { observe } from '@/hooks/observe'

interface CompassProps {
  isVisible?: boolean
}


export default function Compass({ isVisible = true }: CompassProps) {
  const [heading, setHeading] = useState(0)
  const [viewBoxOffset, setViewBoxOffset] = useState(0)
  if (!isVisible) return null

  useEffect(() => {
    setViewBoxOffset(heading - 90)
  }, [heading])

  observe('game:heading', setHeading)

  return (
    <div className={styles.compassui}>
      <div className={styles['compass-bar']}>
        {/* Compass Scale SVG */}
        <svg
          id="compass1"
          className={styles.compass1}
          viewBox={`${viewBoxOffset} 0 180 5`}
        >
          {/* Major marks (every 90 degrees) */}
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="6" x="-90" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="6" x="0" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="6" x="90" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="6" x="180" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="6" x="270" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="6" x="360" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="6" x="450" />

          {/* Medium marks (every 45 degrees) */}
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="4" x="-45" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="4" x="45" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="4" x="135" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="4" x="225" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="4" x="315" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="4" x="405" />

          {/* Minor marks (every 9 degrees) */}
          {/* <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="-81" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="-72" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="-63" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="-54" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="-36" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="-27" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="-18" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="-9" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="9" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="18" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="27" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="36" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="54" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="63" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="72" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="81" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="99" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="108" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="117" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="126" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="144" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="153" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="162" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="171" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="189" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="198" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="207" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="216" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="234" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="243" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="252" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="261" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="279" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="288" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="297" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="306" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="324" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="333" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="342" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="351" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="369" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="378" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="387" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="396" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="414" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="423" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="432" />
          <rect width="1" stroke="rgba(255,255,255, .25)" fill="rgba(255,255,255, .25)" strokeWidth="0.3" strokeOpacity="0.8" height="2" x="441" /> */}
        </svg>

        {/* Direction Labels SVG */}
        <svg
          id="compass2"
          className={styles.compass2}
          viewBox={`${viewBoxOffset} 0 180 1.5`}
        >
          <text x="0" y="1.5" fill="rgba(255,255,255, .65)" strokeWidth="0.4" strokeOpacity="0.8" textAnchor="middle">N</text>
          <text x="360" y="1.5" fill="rgba(255,255,255, .65)" strokeWidth="0.4" strokeOpacity="0.8" textAnchor="middle">N</text>
          <text x="315" y="1.5" fill="rgba(255,255,255, .65)" strokeWidth="0.4" strokeOpacity="0.8" textAnchor="middle">NW</text>
          <text x="-45" y="1.5" fill="rgba(255,255,255, .65)" strokeWidth="0.4" strokeOpacity="0.8" textAnchor="middle">NW</text>
          <text x="45" y="1.5" fill="rgba(255,255,255, .65)" strokeWidth="0.4" strokeOpacity="0.8" textAnchor="middle">NE</text>
          <text x="405" y="1.5" fill="rgba(255,255,255, .65)" strokeWidth="0.4" strokeOpacity="0.8" textAnchor="middle">NE</text>
          <text x="90" y="1.5" fill="rgba(255,255,255, .65)" strokeWidth="0.4" strokeOpacity="0.8" textAnchor="middle">E</text>
          <text x="135" y="1.5" fill="rgba(255,255,255, .65)" strokeWidth="0.4" strokeOpacity="0.8" textAnchor="middle">SE</text>
          <text x="180" y="1.5" fill="rgba(255,255,255, .65)" strokeWidth="0.4" strokeOpacity="0.8" textAnchor="middle">SE</text>
          <text x="225" y="1.5" fill="rgba(255,255,255, .65)" strokeWidth="0.4" strokeOpacity="0.8" textAnchor="middle">SW</text>
          <text x="270" y="1.5" fill="rgba(255,255,255, .65)" strokeOpacity="0.8" textAnchor="middle">W</text>
        </svg>
      </div>

      {/* Compass Line and Heading */}
      <div className={styles['compas-line']}>
        <div className={styles['compass-bar']}>|</div>
        <div className={styles.compass}>{Math.round(heading)}</div>
      </div>
    </div>
  )
}

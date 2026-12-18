interface BlackbarsProps {
  show: boolean
}

export function Blackbars({ show }: BlackbarsProps) {
  return (
    <>
      {show && (
        <>
          <div className="fixed top-0 left-0 right-0 h-24 bg-black z-[9998] pointer-events-none animate-css-bar-top" />
          <div className="fixed bottom-0 left-0 right-0 h-24 bg-black z-[9998] pointer-events-none animate-css-bar-bottom" />
        </>
      )}
    </>
  )
}


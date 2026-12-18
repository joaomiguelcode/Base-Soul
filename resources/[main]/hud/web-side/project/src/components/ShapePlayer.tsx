interface Props {
  color: string;
  percentage: number;
}

export default function ShapePlayer ({ color, percentage } : Props) {
  return (

    <div className="w-[2.625rem] h-[2.625rem] rounded-full overflow-hidden border-[1.4px] relative" style={{ borderColor: color }}>
      <div className="h-full w-full bg-black/50"/>
      <div className="h-full w-full opacity-20" style={{ background: color }}/>
      <div className="w-full absolute left-0 bottom-0 transition-all duration-300" style={{ background: color, height: `${percentage}%` }}/>
      <div/>
    </div>
  )
}
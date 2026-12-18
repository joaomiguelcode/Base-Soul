import { ICar } from "../interface";
import { primaryColors, backgroundColors } from "../config/colors";

interface CarProps extends ICar {
  imagesURL?: string;
}

export default function Car(props: CarProps) {
  const imagesURL = props.imagesURL || "http://45.40.99.227/streetimages/";
  const carName = props.name || props.spawn_car;

  return (
    <div
      className="w-full aspect-square rounded-md relative flex flex-col items-center justify-center p-1"
      style={{
        backgroundColor: 'rgba(12, 15, 22, 0.5)',
        border: `1px solid rgba(20, 129, 165, 0.15)`,
      }}
    >
      <img
        className="w-7 h-7 object-contain mb-0.5"
        src={`${imagesURL}/${props.spawn_car}.png`}
        alt={carName}
        onError={(e) => {
          (e.target as HTMLImageElement).style.display = 'none';
        }}
      />
      <h6 className="text-[8px] text-gray-400 font-medium text-center px-0.5 truncate w-full">
        {carName}
      </h6>
    </div>
  );
}

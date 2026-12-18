import { IItem } from "../interface";
import { primaryColors, backgroundColors } from "../config/colors";
import { useState } from "react";
import { Package } from "lucide-react";

interface ItemProps extends IItem {
  imagesURL?: string;
}

export default function Item(props: ItemProps) {
  const imagesURL = props.imagesURL || "http://images.soulrpgg.com.br/soulimages/newImages";
  const [imageError, setImageError] = useState(false);
  const baseURL = imagesURL.endsWith('/') ? imagesURL : `${imagesURL}/`;
  const imageUrl = `${baseURL}${props.index}.png`;

  const handleImageError = (e: React.SyntheticEvent<HTMLImageElement, Event>) => {
    setImageError(true);
    (e.target as HTMLImageElement).style.display = 'none';
  };

  return (
    <div
      className="w-full aspect-square rounded-md relative flex flex-col items-center justify-center p-1"
      style={{
        backgroundColor: 'rgba(12, 15, 22, 0.5)',
        border: `1px solid rgba(20, 129, 165, 0.15)`,
      }}
    >
      <div
        className="absolute top-0.5 right-0.5 px-0.5 py-0 rounded"
        style={{
          background: 'rgba(20, 129, 165, 0.2)',
          border: '1px solid rgba(20, 129, 165, 0.35)',
        }}
      >
        <p className="text-[8px] font-bold" style={{ color: '#7dd3fc' }}>{props.amount}x</p>
      </div>
      {!imageError ? (
        <img
          className="w-7 h-7 object-contain mb-0.5"
          src={imageUrl}
          alt={props.name}
          onError={handleImageError}
        />
      ) : (
        <div className="w-7 h-7 flex items-center justify-center mb-0.5" style={{ color: 'rgba(20, 129, 165, 0.5)' }}>
          <Package className="w-5 h-5" />
        </div>
      )}
      <h6 className="text-[8px] text-gray-400 font-medium text-center px-0.5 truncate w-full">
        {props.name}
      </h6>
    </div>
  );
}

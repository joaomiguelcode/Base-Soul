import { Clock, User } from "lucide-react";
import { useNavigate } from "react-router-dom";

interface FurnitureCardProps {
  id: number;
  name: string;
  image: string;
  price: number;
  seller: string;
  sellerAvatar: string;
  postedDate: string;
  category: string;
}

export default function FurnitureCard({
  id,
  name,
  image,
  price,
  seller,
  sellerAvatar,
  postedDate,
  category,
}: FurnitureCardProps) {
  const formatPrice = (value: number): string => {
    if (value >= 1000000) {
      return `$${(value / 1000000).toFixed(1)}M`;
    } else if (value >= 1000) {
      return `$${(value / 1000).toFixed(0)}MIL`;
    }
    return `$${value}`;
  };
  const navigate = useNavigate();

  return (
    <div
      onClick={() => navigate(`/listing/${id}`)}
      className="group cursor-pointer"
    >
      <div className="relative aspect-square rounded-xl overflow-hidden bg-muted/30 mb-2">
        <img
          src={image}
          alt={name}
          className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300"
        />

        <div className="absolute top-2 left-2 bg-background/80 backdrop-blur-sm text-xs font-medium px-2 py-1 rounded-full">
          {category}
        </div>
      </div>

      <div className="space-y-1">
        <h3 className="font-semibold text-sm line-clamp-1 group-hover:text-primary transition-colors">
          {name}
        </h3>

        <p className="text-base font-bold text-primary">{formatPrice(price)}</p>

        <div className="flex items-center gap-1.5 text-xs text-muted-foreground">
          <div className="w-4 h-4 rounded-full overflow-hidden bg-muted">
            <img
              src={sellerAvatar}
              alt={seller}
              className="w-full h-full object-cover"
            />
          </div>
          <span className="line-clamp-1">{seller}</span>
        </div>

        <div className="flex items-center gap-1 text-xs text-muted-foreground">
          <Clock className="w-3 h-3" />
          <span>{postedDate}</span>
        </div>
      </div>
    </div>
  );
}

import { Heart, Diamond } from "lucide-react";
import { useNavigate } from "react-router-dom";
import { useState, useEffect, useRef } from "react";
import { useLocale } from "../providers/LocaleProvider";

interface PropertyCardProps {
  id: number;
  slogan: string;
  name: string;
  price: number;
  bedrooms: number;
  bathrooms: number;
  storage: number;
  image: string;
  rating?: number;
  isFavorite?: boolean;
  paymentMethods?: string;
  coinsPrice?: number;
}

export default function PropertyCard({
  id,
  slogan,
  name,
  price,
  bedrooms,
  bathrooms,
  storage,
  image,
  rating = 4.9,
  isFavorite = false,
  paymentMethods,
  coinsPrice,
}: PropertyCardProps) {
  const navigate = useNavigate();
  const { t } = useLocale();
  const [isVisible, setIsVisible] = useState(false);
  const cardRef = useRef<HTMLDivElement>(null);

  const formatPrice = (value: number): string => {
    if (value >= 1000000) {
      return `$${(value / 1000000).toFixed(1)}M`;
    } else if (value >= 1000) {
      return `$${(value / 1000).toFixed(0)}MIL`;
    }
    return `$${value}`;
  };

  useEffect(() => {
    const observer = new IntersectionObserver(
      ([entry]) => {
        if (entry.isIntersecting) {
          setIsVisible(true);
          observer.disconnect();
        }
      },
      { threshold: 0.1 }
    );

    if (cardRef.current) {
      observer.observe(cardRef.current);
    }

    return () => observer.disconnect();
  }, []);

  const handleClick = () => {
    const propertyNameUrl = encodeURIComponent(name.toLowerCase().replace(/\s+/g, '-'));
    navigate(`/property/${propertyNameUrl}`);
  };

  return (
    <div
      ref={cardRef}
      onClick={handleClick}
      className={`group cursor-pointer transition-all duration-500 ${isVisible ? "opacity-100 translate-y-0" : "opacity-0 translate-y-4"
        }`}
    >
      <div className="relative aspect-square rounded-xl overflow-hidden mb-3">
        <img
          src={image}
          alt={slogan}
          className="w-full h-full object-cover transition-transform duration-300 group-hover:scale-105"
        />

        {isFavorite && (
          <div className="absolute top-2 right-2 z-10">
            <Heart className="w-4 h-4 fill-red-500 text-red-500" />
          </div>
        )}

        <div className="absolute bottom-3 left-3 px-2.5 py-1 rounded-full bg-black/40 backdrop-blur-md border border-white/10">
          <div className="flex items-center gap-2 text-white text-[.6rem] font-medium">
            <span>{bedrooms}Q</span>
            <span className="w-0.5 h-0.5 rounded-full bg-white/50" />
            <span>{bathrooms}B</span>
            <span className="w-0.5 h-0.5 rounded-full bg-white/50" />
            <span>{storage}KG</span>
          </div>
        </div>
      </div>

      <div className="space-y-1">
        <div className="flex items-center justify-between">
          <h3 className="font-semibold text-sm line-clamp-1">{name}</h3>
        </div>

        <p className="text-xs text-muted-foreground line-clamp-1">{slogan}</p>

        <div className="pt-1 flex items-center gap-2">
          {paymentMethods === "coins" ? (
            <div className="flex items-center gap-1 text-primary">
              <Diamond className="w-3.5 h-3.5" />
              <span className="font-semibold text-sm">{formatPrice(coinsPrice || price)}</span>
              <span className="text-xs text-muted-foreground ml-0.5">{t('ui_total_suffix')}</span>
            </div>
          ) : (
            <div>
              <span className="font-semibold text-sm">{formatPrice(price)}</span>
              <span className="text-xs text-muted-foreground ml-1">{t('ui_total_suffix')}</span>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}

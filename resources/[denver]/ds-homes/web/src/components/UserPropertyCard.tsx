import { MapPin, Bed, Bath, Package, AlertCircle, ChevronRight, Phone, Key, CreditCard } from "lucide-react";
import PropertyDetailsDialog from "@/components/dialogs/PropertyDetailsDialog";
import { useLocale } from "../providers/LocaleProvider";

interface UserPropertyCardProps {
  id: number;
  slogan: string;
  name: string;
  price: number;
  bedrooms: number;
  bathrooms: number;
  storage: number;
  image: string;
  purchaseDate: string;
  iptuValue?: number;
  iptuExpiration?: number;
  needsIptu?: boolean;
  isOwner?: boolean;
  type?: string;
  intercomNumber?: number;
  hasGarage?: boolean;
  garageEnabled?: boolean;
  garagePrice?: number;
  is_rented?: boolean;
  is_financed?: boolean;
  onUpdate?: () => void;
}

export default function UserPropertyCard(props: UserPropertyCardProps) {
  const { t } = useLocale();
  const {
    slogan,
    name,
    price,
    bedrooms,
    bathrooms,
    storage,
    image,
    iptuExpiration,
    needsIptu,
    type,
    intercomNumber,
    is_rented,
    is_financed,
  } = props;

  const formatPrice = (value: number): string => {
    if (value >= 1000000) {
      return `$${(value / 1000000).toFixed(1)}M`;
    } else if (value >= 1000) {
      return `$${(value / 1000).toFixed(0)}MIL`;
    }
    return `$${value}`;
  };

  const isIptuOverdue = (): boolean => {
    if (!iptuExpiration) return false;
    return iptuExpiration < Math.floor(Date.now() / 1000);
  };

  return (
    <PropertyDetailsDialog property={props} onUpdate={props.onUpdate}>
      <div className="flex gap-3 p-3 bg-muted/20 rounded-xl hover:bg-muted/30 transition-all cursor-pointer active:scale-[0.98] relative group">
        {needsIptu && isIptuOverdue() && (
          <div className="absolute -top-1 -right-1 w-6 h-6 bg-red-500 rounded-full flex items-center justify-center z-10 animate-pulse">
            <AlertCircle className="w-3.5 h-3.5 text-white" />
          </div>
        )}

        <div className="w-20 h-20 rounded-lg overflow-hidden flex-shrink-0 relative">
          <img
            src={image}
            alt={slogan}
            className="w-full h-full object-cover"
          />
          <div className="absolute inset-0 bg-gradient-to-t from-black/40 to-transparent" />
        </div>

        <div className="flex-1 min-w-0 flex flex-col justify-between">
          <div>
            <h3 className="font-semibold text-sm line-clamp-1 mb-0.5">{slogan}</h3>
            <div className="flex items-center gap-1 text-xs text-muted-foreground mb-1">
              <MapPin className="w-3 h-3 flex-shrink-0" />
              <span className="line-clamp-1">{name}</span>
            </div>
            {type === 'apartment' && intercomNumber && (
              <div className="flex items-center gap-1 text-xs text-primary/80 font-medium">
                <Phone className="w-3 h-3 flex-shrink-0" />
                <span>{t('ui_intercom_label')} {intercomNumber}</span>
              </div>
            )}
            {(is_rented || is_financed) && (
              <div className="flex items-center gap-1.5 mt-1">
                {is_rented && (
                  <span className="flex items-center gap-1 text-[10px] font-medium px-1.5 py-0.5 rounded-full bg-blue-500/10 text-blue-500">
                    <Key className="w-2.5 h-2.5" />
                    {t('ui_badge_rented')}
                  </span>
                )}
                {is_financed && (
                  <span className="flex items-center gap-1 text-[10px] font-medium px-1.5 py-0.5 rounded-full bg-purple-500/10 text-purple-500">
                    <CreditCard className="w-2.5 h-2.5" />
                    {t('ui_badge_financed')}
                  </span>
                )}
              </div>
            )}
          </div>

          <div className="flex items-center gap-3">
            <div className="flex items-center gap-1 text-xs text-muted-foreground">
              <Bed className="w-3 h-3" />
              <span>{bedrooms}</span>
            </div>
            <div className="flex items-center gap-1 text-xs text-muted-foreground">
              <Bath className="w-3 h-3" />
              <span>{bathrooms}</span>
            </div>
            <div className="flex items-center gap-1 text-xs text-muted-foreground">
              <Package className="w-3 h-3" />
              <span>{storage}</span>
            </div>
          </div>
        </div>

        <div className="flex flex-col items-end justify-between">
          <span className="font-bold text-sm text-primary">{formatPrice(price)}</span>
          <ChevronRight className="w-5 h-5 text-muted-foreground group-hover:text-primary transition-colors" />
        </div>
      </div>
    </PropertyDetailsDialog>
  );
}

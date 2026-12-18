import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";
import { useState, useEffect } from "react";
import { useNavigate, useParams } from "react-router-dom";
import { useLocale } from "../providers/LocaleProvider";
import {
  MorphingDialog,
  MorphingDialogTrigger,
  MorphingDialogContent,
  MorphingDialogImage,
  MorphingDialogClose,
  MorphingDialogDescription,
} from "@/components/ui/morphing-dialog";
import { Bed, Bath, Package, Heart, ChevronLeft, ChevronRight, Landmark, Diamond } from "lucide-react";
import PurchaseDialog from "@/components/dialogs/PurchaseDialog";
import FinancingDialog from "@/components/dialogs/FinancingDialog";
import VisitDialog from "@/components/dialogs/VisitDialog";
import { emit, trigger } from "@/utils/emit";

interface PropertyData {
  id: number;
  slogan: string;
  name: string;
  price: number;
  bedrooms: number;
  bathrooms: number;
  storage: number;
  iptu: number;
  description: string;
  images: string[];
  paymentMethods?: "money" | "coins" | "both";
  coinsPrice?: number;
}

export default function Home() {
  const { id } = useParams<{ id: string }>();
  const [currentImage, setCurrentImage] = useState(0);
  const [isFavorite, setIsFavorite] = useState(false);
  const navigate = useNavigate();
  const { t } = useLocale();

  const { data: favoritesData } = emit<{ favorites: string[] }>(
    "homes:getUserFavorites",
    undefined,
    { favorites: [] }
  );

  useEffect(() => {
    if (favoritesData?.favorites && id) {
      const decodedName = id.replace(/-/g, " ").replace(/\b\w/g, c => c.toUpperCase());
      setIsFavorite(favoritesData.favorites.some(f => f.toLowerCase() === decodedName.toLowerCase()));
    }
  }, [favoritesData, id]);

  const { data: property, isLoading } = emit<PropertyData>(
    "homes:getPropertyDetails",
    { propertyName: id },
    {
      id: 1,
      slogan: "Mansão Praia",
      name: "Long Beach, California",
      price: 2800000,
      bedrooms: 4,
      bathrooms: 3,
      storage: 500,
      iptu: 12500,
      description: "Magnífica mansão frente ao mar com vista panorâmica do oceano. Design contemporâneo com acabamentos de luxo, amplos espaços de convivência e acesso privativo à praia. Perfeita para quem busca exclusividade e conforto.",
      images: [
        "/public/background.png",
        "https://github.com/ruanjkz.png",
        "/public/background.png"
      ],
      paymentMethods: "both"
    }
  );

  const formatPrice = (value: number): string => {
    if (value >= 1000000) {
      return `$${(value / 1000000).toFixed(1)}M`;
    } else if (value >= 1000) {
      return `$${(value / 1000).toFixed(0)}MIL`;
    }
    return `$${value}`;
  };

  if (isLoading || !property) {
    return <div className="flex items-center justify-center h-full">{t('ui_loading')}</div>;
  }

  const images = property.images || [];

  const nextImage = () => {
    setCurrentImage((prev) => (prev + 1) % images.length);
  };

  const prevImage = () => {
    setCurrentImage((prev) => (prev - 1 + images.length) % images.length);
  };

  const handlePurchase = (paymentMethod?: string) => {
    trigger('homes:purchaseProperty', { property, paymentMethod });
  };

  const handleVisit = () => {
    trigger('homes:visitProperty', { property });
  };
  return (
    <>
      <MorphingDialog
        containerId="ios-phone-container"
        transition={{
          type: "spring",
          bounce: 0.05,
          duration: 0.25,
        }}
      >
        <div className="relative h-[280px] overflow-hidden flex-shrink-0">
          <MorphingDialogTrigger className="relative w-full h-full cursor-pointer">
            <div className="relative w-full h-full">
              {images.map((image, index) => (
                <img
                  key={index}
                  src={image}
                  alt={`House View ${index + 1}`}
                  className={`absolute top-0 left-0 w-full h-full object-cover transition-opacity duration-500 ${index === currentImage ? "opacity-100" : "opacity-0"
                    }`}
                />
              ))}
              <div className="absolute inset-0 bg-gradient-to-b from-black/20 via-transparent to-black/40" />
            </div>

            <div className="absolute top-3 left-0 right-0 flex justify-between items-center px-4 z-10">
              <button onClick={() => navigate('/')} className="w-9 h-9 backdrop-blur-xl bg-black/20 border border-white/20 rounded-full flex items-center justify-center">
                <ChevronLeft className="w-5 h-5 text-white" />
              </button>
              <button
                onClick={async (e) => {
                  e.stopPropagation();
                  const result = await trigger("homes:toggleFavorite", { homeName: property.name });
                  if (result?.success) {
                    setIsFavorite(result.isFavorite);
                  }
                }}
                className="w-9 h-9 backdrop-blur-xl bg-black/20 border border-white/20 rounded-full flex items-center justify-center"
              >
                <Heart className={`w-5 h-5 ${isFavorite ? 'fill-red-500 text-red-500' : 'text-white'}`} />
              </button>
            </div>
          </MorphingDialogTrigger>

          <button
            onClick={prevImage}
            className="absolute top-1/2 left-3 -translate-y-1/2 w-8 h-8 backdrop-blur-xl bg-black/20 border border-white/20 rounded-full flex items-center justify-center z-20 opacity-0 hover:opacity-100 transition-opacity"
          >
            <ChevronLeft className="w-5 h-5 text-white" />
          </button>
          <button
            onClick={nextImage}
            className="absolute top-1/2 right-3 -translate-y-1/2 w-8 h-8 backdrop-blur-xl bg-black/20 border border-white/20 rounded-full flex items-center justify-center z-20 opacity-0 hover:opacity-100 transition-opacity"
          >
            <ChevronRight className="w-5 h-5 text-white" />
          </button>

          <div className="absolute bottom-3 left-0 right-0 flex justify-center gap-1.5 z-20">
            {images.map((_, index) => (
              <button
                key={index}
                onClick={() => setCurrentImage(index)}
                className={`h-1.5 rounded-full transition-all duration-300 ${index === currentImage
                  ? "bg-white w-6"
                  : "bg-white/50 w-1.5"
                  }`}
              />
            ))}
          </div>
        </div>

        <MorphingDialogContent className="relative w-full h-full max-h-[calc(100%-2rem)] overflow-hidden bg-background">
          <MorphingDialogImage
            src={images[currentImage]}
            alt={`House View ${currentImage + 1}`}
            className="w-full h-full object-contain"
          />

          <MorphingDialogClose
            className="absolute top-2 right-2 w-8 h-8 bg-white/80 dark:bg-black/80 rounded-full flex items-center justify-center hover:bg-white dark:hover:bg-black transition-colors z-50"
            variants={{
              initial: { opacity: 0 },
              animate: { opacity: 1 },
              exit: { opacity: 0, transition: { duration: 0.1 } },
            }}
          />

          <MorphingDialogDescription
            disableLayoutAnimation
            variants={{
              initial: { opacity: 0, y: 20 },
              animate: { opacity: 1, y: 0 },
              exit: { opacity: 0, y: 20 },
            }}
            className="absolute bottom-2 left-0 right-0 flex justify-center space-x-2 z-50"
          >
            <button
              onClick={prevImage}
              className="w-10 h-10 bg-white/80 dark:bg-black/80 rounded-full flex items-center justify-center hover:bg-white dark:hover:bg-black transition-colors"
            >
              <span className="text-gray-700 dark:text-gray-300 text-lg">←</span>
            </button>
            <button
              onClick={nextImage}
              className="w-10 h-10 bg-white/80 dark:bg-black/80 rounded-full flex items-center justify-center hover:bg-white dark:hover:bg-black transition-colors"
            >
              <span className="text-gray-700 dark:text-gray-300 text-lg">→</span>
            </button>
          </MorphingDialogDescription>
        </MorphingDialogContent>
      </MorphingDialog>

      <div className="px-5 pt-5 pb-3">
        <div className="flex items-start justify-between mb-2">
          <div className="flex-1">
            <h1 className="text-2xl font-bold tracking-tight mb-1">{property.slogan}</h1>
            <div className="flex items-center gap-1 text-sm text-muted-foreground">
              <span>{property.name}</span>
            </div>
          </div>
          <div className="text-right">
            <div className="text-2xl font-bold text-primary flex items-center gap-1.5">
              {property.paymentMethods === "coins" && <Diamond className="w-5 h-5" />}
              {property.paymentMethods === "coins" ? formatPrice(property.coinsPrice || property.price) : formatPrice(property.price)}
            </div>
            <div className="text-xs text-muted-foreground">{t('ui_total_price')}</div>
          </div>
        </div>
      </div>

      <div className="px-5 pb-4">
        <div className="flex items-center gap-4">
          <div className="flex items-center gap-1.5">
            <div className="w-8 h-8 rounded-full bg-primary/10 flex items-center justify-center">
              <Bed className="w-4 h-4 text-primary" />
            </div>
            <div>
              <div className="text-sm font-semibold">{property.bedrooms}</div>
              <div className="text-xs text-muted-foreground">{t('ui_bedrooms')}</div>
            </div>
          </div>
          <div className="flex items-center gap-1.5">
            <div className="w-8 h-8 rounded-full bg-primary/10 flex items-center justify-center">
              <Bath className="w-4 h-4 text-primary" />
            </div>
            <div>
              <div className="text-sm font-semibold">{property.bathrooms}</div>
              <div className="text-xs text-muted-foreground">{t('ui_bathrooms')}</div>
            </div>
          </div>
          <div className="flex items-center gap-1.5">
            <div className="w-8 h-8 rounded-full bg-primary/10 flex items-center justify-center">
              <Package className="w-4 h-4 text-primary" />
            </div>
            <div>
              <div className="text-sm font-semibold">{property.storage}</div>
              <div className="text-xs text-muted-foreground">{t('ui_chest_label')}</div>
            </div>
          </div>
        </div>
      </div>

      <div className="h-2 bg-muted/30" />

      <div className="px-5 py-4">
        <h2 className="text-base font-semibold mb-3">{t('ui_about_property')}</h2>
        <p className="text-sm text-muted-foreground leading-relaxed">
          {property.description}
        </p>
      </div>

      <div className="h-2 bg-muted/30" />

      <div className="px-5 py-4">
        <h2 className="text-base font-semibold mb-3">{t('ui_costs')}</h2>
        <div className="flex items-center gap-2 p-3 bg-muted/30 rounded-xl">
          <Landmark className="w-5 h-5 text-primary" />
          <div className="flex-1">
            <div className="text-sm font-medium">{t('ui_biweekly_iptu')}</div>
            <div className="text-xs text-muted-foreground">{formatPrice(property.iptu)}</div>
          </div>
        </div>
      </div>

      <div className="p-5 pb-6">
        <div className="flex gap-3">
          <VisitDialog onConfirm={handleVisit} />
          <PurchaseDialog
            property={{
              name: property.name,
              location: property.slogan,
              price: formatPrice(property.price),
              bedrooms: property.bedrooms,
              bathrooms: property.bathrooms,
              storage: property.storage,
              iptu: formatPrice(property.iptu || 0),
              coinsPrice: property.coinsPrice ? formatPrice(property.coinsPrice) : undefined
            }}
            paymentMethods={property.paymentMethods}
            onConfirm={handlePurchase}
          />
        </div>
        <div className="mt-3">
          <FinancingDialog
            propertyName={property.name}
            propertyPrice={property.price}
            formatPrice={formatPrice}
          />
        </div>
      </div>
    </>
  );
}
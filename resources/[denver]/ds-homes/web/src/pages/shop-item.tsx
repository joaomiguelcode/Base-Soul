import { useState } from "react";
import { useParams, useNavigate } from "react-router-dom";
import {
  ChevronLeft,
  Store,
  ShoppingCart,
  CheckCircle2,
  Package,
  Tag,
} from "lucide-react";
import { Button } from "@/components/ui/button";
import {
  MorphingDialog,
  MorphingDialogTrigger,
  MorphingDialogContent,
  MorphingDialogClose,
  MorphingDialogDescription,
} from "@/components/ui/morphing-dialog";
import { toast } from "sonner";
import { emit, trigger } from "@/utils/emit";
import { useLocale } from "../providers/LocaleProvider";

interface FurnitureItem {
  id: number;
  name: string;
  image: string;
  price: number;
  priceValue: number;
  category: string;
  description: string;
  stock: number;
  unlimited_stock: boolean;
  features: string[];
}

export default function ShopItem() {
  const { id } = useParams();
  const navigate = useNavigate();
  const { t } = useLocale();

  const { data: item, isLoading } = emit<FurnitureItem>(
    "homes:getFurnitureDetails",
    { furnitureId: id },
    {
      id: 1,
      name: "Sofá Moderno 3 Lugares",
      image: "/public/background.png",
      price: 1200,
      priceValue: 1200,
      category: "Sofá",
      unlimited_stock: true,
      description:
        "Sofá moderno e elegante, perfeito para sua sala de estar. Estrutura reforçada em madeira maciça, revestimento em tecido premium de alta durabilidade. Design contemporâneo que se adapta a qualquer decoração. Assentos confortáveis com espuma de alta densidade. Dimensões: 2.20m x 0.95m x 0.88m.",
      stock: 15,
      features: [
        "Estrutura em madeira maciça",
        "Revestimento premium",
        "Espuma de alta densidade",
        "Design moderno",
      ],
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

  const handlePurchase = () => {
    trigger("homes:purchaseFurniture", { furnitureId: item?.id });

    setTimeout(() => {
      navigate("/shop");
    }, 100);
  };

  if (isLoading || !item) {
    return (
      <div className="flex-1 flex items-center justify-center">
        <p>{t('ui_loading')}</p>
      </div>
    );
  }

  return (
    <div className="flex-1 flex flex-col bg-background">
      <div className="relative h-[280px] overflow-hidden">
        <img
          src={item.image}
          alt={item.name}
          className="w-full h-full object-cover"
        />

        <div className="absolute inset-0 bg-gradient-to-b from-black/20 via-transparent to-black/40" />

        <div className="absolute top-3 left-0 right-0 flex justify-between items-center px-4 z-10">
          <button
            onClick={() => navigate("/shop")}
            className="w-9 h-9 backdrop-blur-xl bg-black/20 border border-white/20 rounded-full flex items-center justify-center"
          >
            <ChevronLeft className="w-5 h-5 text-white" />
          </button>
          <div className="backdrop-blur-xl bg-black/20 border border-white/20 px-3 py-1.5 rounded-full">
            <span className="text-white text-xs font-medium flex items-center gap-1.5">
              <Store className="w-3.5 h-3.5" />
              {t('ui_official_store')}
            </span>
          </div>
        </div>

        {!item.unlimited_stock && (
          <div className="absolute bottom-3 right-4 z-10">
            <div className="backdrop-blur-xl bg-black/40 border border-white/20 px-3 py-1.5 rounded-full">
              <span className="text-white text-xs font-medium flex items-center gap-1.5">
                <Package className="w-3.5 h-3.5" />
                {item.stock > 0 ? `${item.stock} ${t('ui_available_count')}` : t('ui_sold_out')}
              </span>
            </div>
          </div>
        )}
      </div>

      <div className="flex-1 flex flex-col overflow-y-auto scrollbar-hide">
        <div className="px-5 pt-5 pb-4">
          <div className="flex items-start justify-between mb-3">
            <div className="flex-1">
              <h1 className="text-2xl font-bold tracking-tight mb-1">
                {item.name}
              </h1>
              <div className="flex items-center gap-1.5 text-xs text-muted-foreground">
                <Tag className="w-3.5 h-3.5" />
                <span>{item.category}</span>
              </div>
            </div>
            <div className="text-right">
              <div className="text-2xl font-bold text-primary">
                {formatPrice(item.price)}
              </div>
              <div className="text-xs text-muted-foreground">{t('ui_unit_price')}</div>
            </div>
          </div>
        </div>

        <div className="h-2 bg-muted/30" />

        <div className="px-5 py-4">
          <h2 className="text-sm font-semibold mb-3">{t('ui_description')}</h2>
          <p className="text-sm text-muted-foreground leading-relaxed">
            {item.description}
          </p>
        </div>

        <div className="h-2 bg-muted/30" />

        <div className="px-5 py-4">
          <h2 className="text-sm font-semibold mb-3">{t('ui_features')}</h2>
          <div className="space-y-2">
            {item.features.map((feature, index) => (
              <div
                key={index}
                className="flex items-center gap-2 text-sm text-muted-foreground"
              >
                <CheckCircle2 className="w-4 h-4 text-primary flex-shrink-0" />
                <span>{feature}</span>
              </div>
            ))}
          </div>
        </div>

        <div className="h-24" />
      </div>

      <MorphingDialog
        containerId="ios-phone-container"
        transition={{
          type: "spring",
          bounce: 0.1,
          duration: 0.3,
        }}
      >
        <div className="sticky bottom-0 mt-auto p-5 bg-background border-t border-border">
          {!item.unlimited_stock && item.stock <= 0 ? (
            <Button disabled className="w-full h-12 rounded-xl font-semibold gap-2">
              <Package className="w-5 h-5" />
              {t('ui_sold_out')}
            </Button>
          ) : (
            <MorphingDialogTrigger className="w-full">
              <Button className="w-full h-12 rounded-xl font-semibold gap-2">
                <ShoppingCart className="w-5 h-5" />
                {t('ui_buy_for')} {formatPrice(item.price)}
              </Button>
            </MorphingDialogTrigger>
          )}
        </div>

        <MorphingDialogContent className="relative w-[92%] max-h-[85%] overflow-hidden bg-background rounded-3xl shadow-2xl">
          <div className="flex flex-col flex-1 min-h-0">
            <div className="relative px-5 pt-5 pb-4 border-b border-border">
              <MorphingDialogClose
                className="absolute top-4 right-4 w-8 h-8 bg-muted/50 hover:bg-muted rounded-full flex items-center justify-center transition-colors"
                variants={{
                  initial: { opacity: 0 },
                  animate: { opacity: 1 },
                  exit: { opacity: 0 },
                }}
              />
              <div className="flex items-center gap-3 pr-8">
                <div>
                  <h2 className="text-lg font-bold">{t('dialog_confirm_purchase')}</h2>
                  <p className="text-[11px] text-muted-foreground">
                    {t('dialog_review_details')}
                  </p>
                </div>
              </div>
            </div>

            <MorphingDialogDescription
              disableLayoutAnimation
              variants={{
                initial: { opacity: 0, y: 20 },
                animate: { opacity: 1, y: 0 },
                exit: { opacity: 0, y: 20 },
              }}
              className="flex-1 overflow-y-auto min-h-0 px-5 py-5 space-y-5 scrollbar-hide"
            >
              <div className="space-y-2.5">
                <h3 className="text-[11px] font-semibold text-muted-foreground uppercase tracking-wide">
                  {t('dialog_item_section')}
                </h3>
                <div className="bg-muted/30 rounded-xl p-4 space-y-3">
                  <div className="flex gap-3">
                    <div className="w-16 h-16 rounded-lg overflow-hidden bg-muted flex-shrink-0">
                      <img
                        src={item.image}
                        alt={item.name}
                        className="w-full h-full object-cover"
                      />
                    </div>
                    <div className="flex-1 min-w-0">
                      <div className="font-bold text-base line-clamp-2">
                        {item.name}
                      </div>
                      <div className="flex items-center gap-1 text-xs text-muted-foreground mt-1.5">
                        <Tag className="w-3 h-3" />
                        <span>{item.category}</span>
                      </div>
                    </div>
                  </div>
                </div>
              </div>

              <div className="space-y-2.5">
                <h3 className="text-[11px] font-semibold text-muted-foreground uppercase tracking-wide">
                  {t('dialog_value_section')}
                </h3>
                <div className="bg-muted/30 rounded-xl p-4 space-y-3">
                  <div className="flex items-center justify-between">
                    <span className="text-xs">{t('ui_item_price')}</span>
                    <span className="font-semibold text-sm">{formatPrice(item.price)}</span>
                  </div>
                  <div className="pt-2.5 mt-2.5 border-t border-border/50">
                    <div className="flex items-center justify-between">
                      <span className="text-xs font-medium">{t('ui_total')}</span>
                      <span className="text-lg font-bold text-primary">
                        {formatPrice(item.price)}
                      </span>
                    </div>
                  </div>
                </div>
              </div>

              <div className="bg-primary/5 border border-primary/20 rounded-xl p-3.5">
                <div className="flex gap-2.5">
                  <CheckCircle2 className="w-4 h-4 text-primary flex-shrink-0 mt-0.5" />
                  <div className="text-[10px] text-muted-foreground leading-relaxed">
                    {t('ui_purchase_info')}
                  </div>
                </div>
              </div>
            </MorphingDialogDescription>

            <div className="px-5 pb-5 pt-4 border-t border-border bg-muted/20">
              <div className="flex gap-3">
                <MorphingDialogClose asChild>
                  <Button
                    variant="outline"
                    className="flex-1 h-11 rounded-xl font-semibold border-2 text-sm"
                  >
                    {t('ui_cancel')}
                  </Button>
                </MorphingDialogClose>
                <Button
                  onClick={handlePurchase}
                  className="flex-1 h-11 rounded-xl font-semibold bg-primary text-sm"
                >
                  {t('ui_confirm')}
                </Button>
              </div>
            </div>
          </div>
        </MorphingDialogContent>
      </MorphingDialog>
    </div>
  );
}

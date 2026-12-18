import { Button } from "@/components/ui/button";
import {
  MorphingDialog,
  MorphingDialogTrigger,
  MorphingDialogContent,
  MorphingDialogClose,
  MorphingDialogDescription,
} from "@/components/ui/morphing-dialog";
import { MapPin, Bed, Bath, Package, DollarSign, Landmark, CheckCircle2, Diamond } from "lucide-react";
import { useLocale } from "../../providers/LocaleProvider";
import { usePaymentConfig } from "@/hooks/usePaymentConfig";
import { useState } from "react";

interface PropertyData {
  name: string;
  location: string;
  price: string;
  coinsPrice?: string;
  bedrooms: number;
  bathrooms: number;
  storage: number;
  iptu: string;
}

interface PurchaseDialogProps {
  property: PropertyData;
  paymentMethods?: "money" | "coins" | "both";
  onConfirm: (paymentMethod?: string) => void;
}

export default function PurchaseDialog({ property, paymentMethods = "money", onConfirm }: PurchaseDialogProps) {
  const { t } = useLocale();
  const coinsConfig = usePaymentConfig();
  const defaultMethod = paymentMethods === "coins" ? "coins" : "money";
  const [paymentMethod, setPaymentMethod] = useState<"money" | "coins">(defaultMethod);
  const showToggle = coinsConfig.enabled && paymentMethods === "both";

  return (
    <MorphingDialog
      containerId="ios-phone-container"
      transition={{
        type: "spring",
        bounce: 0.1,
        duration: 0.3,
      }}
    >
      <MorphingDialogTrigger className="flex flex-1">
        <Button className="flex-1 h-12 rounded-xl font-semibold bg-primary">
          {t('dialog_buy_button')}
        </Button>
      </MorphingDialogTrigger>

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
                <p className="text-[11px] text-muted-foreground">{t('dialog_review_details')}</p>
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
              <h3 className="text-[11px] font-semibold text-muted-foreground uppercase tracking-wide">{t('dialog_property_section')}</h3>
              <div className="bg-muted/30 rounded-xl p-4 space-y-3">
                <div>
                  <div className="font-bold text-base">{property.name}</div>
                  <div className="flex items-center gap-1 text-xs text-muted-foreground mt-1.5">
                    <MapPin className="w-3 h-3" />
                    <span>{property.location}</span>
                  </div>
                </div>

                <div className="flex items-center gap-4 pt-2.5 border-t border-border/50">
                  <div className="flex items-center gap-1.5 text-[11px]">
                    <Bed className="w-3.5 h-3.5 text-primary" />
                    <span>{property.bedrooms}</span>
                  </div>
                  <div className="flex items-center gap-1.5 text-[11px]">
                    <Bath className="w-3.5 h-3.5 text-primary" />
                    <span>{property.bathrooms}</span>
                  </div>
                  <div className="flex items-center gap-1.5 text-[11px]">
                    <Package className="w-3.5 h-3.5 text-primary" />
                    <span>{property.storage} KG</span>
                  </div>
                </div>
              </div>
            </div>

            <div className="space-y-2.5">
              <h3 className="text-[11px] font-semibold text-muted-foreground uppercase tracking-wide">{t('dialog_costs_section')}</h3>
              <div className="bg-muted/30 rounded-xl p-4 space-y-3">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-2">
                    {paymentMethod === "coins" ? (
                      <Diamond className="w-4 h-4 text-primary" />
                    ) : (
                      <DollarSign className="w-4 h-4 text-primary" />
                    )}
                    <span className="text-xs">{t('dialog_property_value_label')}</span>
                  </div>
                  <span className="font-semibold text-sm">
                    {paymentMethod === "coins" && property.coinsPrice ? property.coinsPrice : property.price}
                  </span>
                </div>
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-2">
                    <Landmark className="w-4 h-4 text-primary" />
                    <span className="text-xs">{t('dialog_biweekly_iptu')}</span>
                  </div>
                  <span className="font-semibold text-sm">{property.iptu}</span>
                </div>
                <div className="pt-2.5 mt-2.5 border-t border-border/50">
                  <div className="flex items-center justify-between">
                    <span className="text-xs font-medium">{t('dialog_total_purchase')}</span>
                    <span className="text-lg font-bold text-primary">
                      {paymentMethod === "coins" && property.coinsPrice ? property.coinsPrice : property.price}
                    </span>
                  </div>
                </div>
              </div>
            </div>

            {showToggle && (
              <div className="space-y-2.5">
                <h3 className="text-[11px] font-semibold text-muted-foreground uppercase tracking-wide">Forma de Pagamento</h3>
                <div className="grid grid-cols-2 gap-2">
                  <button
                    onClick={() => setPaymentMethod("money")}
                    className={`flex items-center gap-2 p-3 rounded-xl border-2 transition-colors ${
                      paymentMethod === "money"
                        ? "border-primary bg-primary/10"
                        : "border-border bg-muted/20"
                    }`}
                  >
                    <DollarSign className={`w-4 h-4 ${paymentMethod === "money" ? "text-primary" : "text-muted-foreground"}`} />
                    <span className={`text-xs font-medium ${paymentMethod === "money" ? "text-primary" : "text-muted-foreground"}`}>Dinheiro</span>
                  </button>
                  <button
                    onClick={() => setPaymentMethod("coins")}
                    className={`flex items-center gap-2 p-3 rounded-xl border-2 transition-colors ${
                      paymentMethod === "coins"
                        ? "border-primary bg-primary/10"
                        : "border-border bg-muted/20"
                    }`}
                  >
                    <Diamond className={`w-4 h-4 ${paymentMethod === "coins" ? "text-primary" : "text-muted-foreground"}`} />
                    <span className={`text-xs font-medium ${paymentMethod === "coins" ? "text-primary" : "text-muted-foreground"}`}>{coinsConfig.label}</span>
                  </button>
                </div>
              </div>
            )}

            <div className="bg-primary/5 border border-primary/20 rounded-xl p-3.5">
              <div className="flex gap-2.5">
                <CheckCircle2 className="w-4 h-4 text-primary flex-shrink-0 mt-0.5" />
                <div className="text-[10px] text-muted-foreground leading-relaxed">
                  {t('dialog_purchase_terms')}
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
                onClick={() => onConfirm(paymentMethod)}
                className="flex-1 h-11 rounded-xl font-semibold bg-primary text-sm"
              >
                {t('ui_confirm')}
              </Button>
            </div>
          </div>
        </div>
      </MorphingDialogContent>
    </MorphingDialog>
  );
}

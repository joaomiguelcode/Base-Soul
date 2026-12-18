import { Button } from "@/components/ui/button";
import {
  MorphingDialog,
  MorphingDialogTrigger,
  MorphingDialogContent,
  MorphingDialogClose,
} from "@/components/ui/morphing-dialog";
import { Landmark } from "lucide-react";
import { trigger } from "@/utils/emit";
import { useLocale } from "../../providers/LocaleProvider";

interface SellToGovDialogProps {
  property: {
    id: number;
    name: string;
    price: string;
    originalPrice: number;
  };
  onConfirm: () => void;
}

export default function SellToGovDialog({
  property,
  onConfirm,
}: SellToGovDialogProps) {
  const { t } = useLocale();
  const handleConfirm = () => {
    trigger("homes:sellToGovernment", {
      propertyName: property.name,
    });
    onConfirm();
  };

  const sellPercentage = 70;
  const sellValue = Math.floor(property.originalPrice * (sellPercentage / 100));
  const formatPrice = (value: number): string => {
    if (value >= 1000000) {
      return `$${(value / 1000000).toFixed(1)}M`;
    } else if (value >= 1000) {
      return `$${(value / 1000).toFixed(0)}MIL`;
    }
    return `$${value}`;
  };

  return (
    <MorphingDialog
      containerId="ios-phone-container"
      transition={{
        type: "spring",
        bounce: 0.1,
        duration: 0.3,
      }}
    >
      <MorphingDialogTrigger>
        <Button
          variant="outline"
          className="w-full h-11 rounded-xl font-semibold text-sm gap-2"
        >
          <Landmark className="w-4 h-4" />
          {t('dialog_sell_to_gov_button')}
        </Button>
      </MorphingDialogTrigger>
      <MorphingDialogContent className="relative w-[92%] max-h-[85%] overflow-hidden bg-background rounded-3xl shadow-2xl">
        <div className="flex flex-col">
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
              <div className="w-10 h-10 rounded-full bg-primary/10 flex items-center justify-center flex-shrink-0">
                <Landmark className="w-5 h-5 text-primary" />
              </div>
              <div>
                <h2 className="text-lg font-bold">{t('dialog_sell_to_gov_button')}</h2>
                <p className="text-[.6875rem] text-muted-foreground">
                  {t('dialog_confirm_sale')}
                </p>
              </div>
            </div>
          </div>

          <div className="px-5 py-4 space-y-4">
            <div className="space-y-2">
              <div className="flex items-center justify-between py-2">
                <span className="text-sm text-muted-foreground">{t('dialog_property_label')}</span>
                <span className="text-sm font-semibold">{property.name}</span>
              </div>
              <div className="flex items-center justify-between py-2">
                <span className="text-sm text-muted-foreground">{t('dialog_original_value')}</span>
                <span className="text-sm font-semibold">{property.price}</span>
              </div>
              <div className="flex items-center justify-between py-2 border-t border-border pt-2">
                <span className="text-sm text-muted-foreground">{t('dialog_sale_value')} ({sellPercentage}%)</span>
                <span className="text-lg font-bold text-primary">{formatPrice(sellValue)}</span>
              </div>
            </div>

            <div className="p-3 bg-yellow-500/10 border border-yellow-500/20 rounded-xl">
              <p className="text-xs text-yellow-700 dark:text-yellow-500">
                {t('dialog_sell_warning')}
              </p>
            </div>
          </div>

          <div className="px-5 pb-5 pt-3 border-t border-border bg-muted/20">
            <div className="flex gap-2">
              <MorphingDialogClose asChild>
                <Button
                  variant="outline"
                  className="flex-1 h-9 rounded-xl font-semibold text-xs"
                >
                  {t('ui_cancel')}
                </Button>
              </MorphingDialogClose>
              <Button
                onClick={handleConfirm}
                className="flex-1 h-9 rounded-xl font-semibold bg-primary text-xs"
              >
                {t('dialog_confirm_sell')}
              </Button>
            </div>
          </div>
        </div>
      </MorphingDialogContent>
    </MorphingDialog>
  );
}

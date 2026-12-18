import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import {
  MorphingDialog,
  MorphingDialogContent,
  MorphingDialogClose,
} from "@/components/ui/morphing-dialog";
import { X, Package, AlertTriangle } from "lucide-react";
import { useState } from "react";
import { trigger } from "@/utils/emit";
import { toast } from "sonner";
import { useLocale } from "../../providers/LocaleProvider";

interface InventoryItem {
  item: string;
  itemName: string;
  quantity: number;
  weight: number;
  image: string;
}

interface ConfirmAddItemDialogProps {
  item: InventoryItem;
  onClose: () => void;
  onSuccess?: () => void;
}

export default function ConfirmAddItemDialog({
  item,
  onClose,
  onSuccess,
}: ConfirmAddItemDialogProps) {
  const { t } = useLocale();
  const [quantity, setQuantity] = useState("");
  const [isSubmitting, setIsSubmitting] = useState(false);

  const handleClose = () => {
    onClose();
  };

  const handleAddItem = async () => {
    const qty = parseInt(quantity);
    if (!qty || qty <= 0) {
      toast.error(t('dialog_invalid_quantity'));
      return;
    }

    if (qty > item.quantity) {
      toast.error(t('dialog_only_have_quantity', item.quantity, item.itemName));
      return;
    }

    setIsSubmitting(true);

    const result = await trigger("homes:addItemToChest", {
      item: item.item,
      quantity: qty,
    });

    setIsSubmitting(false);

    if (result?.success) {
      toast.success(result.message || t('dialog_item_added_chest'));
      setQuantity("");
      handleClose();
      if (onSuccess) onSuccess();
    } else {
      toast.error(result?.message || t('dialog_error_add_item'));
    }
  };

  const formatWeight = (weight: number): string => {
    return weight.toFixed(1);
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
      <MorphingDialogContent className="relative w-[92%] overflow-hidden bg-background rounded-3xl shadow-2xl">
        <div className="flex flex-col">
          <div className="relative px-5 pt-5 pb-4 border-b border-border">
            <button
              onClick={handleClose}
              className="absolute top-4 right-4 w-8 h-8 bg-muted/50 hover:bg-muted rounded-full flex items-center justify-center transition-colors"
            >
              <X className="w-4 h-4" />
            </button>

            <h2 className="text-xl font-bold">{t('dialog_save_item_title')}</h2>
            <p className="text-sm text-muted-foreground mt-1">
              {t('dialog_store_in_chest')}
            </p>
          </div>

          <div className="px-5 py-6 space-y-4">
            <div className="flex items-center gap-3 p-4 bg-muted/20 rounded-xl">
              <div className="w-14 h-14 rounded-lg bg-muted flex items-center justify-center overflow-hidden flex-shrink-0">
                {item.image ? (
                  <img
                    src={item.image}
                    alt={item.itemName}
                    className="w-full h-full object-cover"
                  />
                ) : (
                  <Package className="w-6 h-6 text-muted-foreground" />
                )}
              </div>
              <div className="flex-1 text-left min-w-0">
                <p className="text-sm font-semibold truncate">
                  {item.itemName}
                </p>
                <p className="text-xs text-muted-foreground">
                  {t('ui_available_label')} {item.quantity}x
                </p>
                <p className="text-xs text-muted-foreground">
                  {t('ui_weight_label')} {formatWeight(item.weight)}KG/un
                </p>
              </div>
            </div>

            <div className="space-y-2">
              <label className="text-sm font-medium">
                {t('dialog_quantity_to_store')}
              </label>
              <Input
                type="number"
                placeholder={`${t('ui_max_placeholder')} ${item.quantity}`}
                value={quantity}
                onChange={(e) => setQuantity(e.target.value)}
                className="h-12 text-base"
                disabled={isSubmitting}
                min="1"
                max={item.quantity}
              />
              <p className="text-xs text-muted-foreground">
                {t('dialog_store_hint')}
              </p>
            </div>

            <div className="bg-primary/10 border border-primary/20 rounded-xl p-3">
              <div className="flex gap-2.5">
                <AlertTriangle className="w-4 h-4 text-primary flex-shrink-0 mt-0.5" />
                <div className="text-xs text-muted-foreground leading-relaxed">
                  {t('dialog_store_warning')}
                </div>
              </div>
            </div>

            <div className="flex gap-2 pt-2">
              <Button
                variant="outline"
                className="flex-1 h-11 rounded-xl"
                disabled={isSubmitting}
                onClick={handleClose}
              >
                {t('ui_cancel')}
              </Button>
              <Button
                onClick={handleAddItem}
                className="flex-1 h-11 rounded-xl"
                disabled={isSubmitting || !quantity}
              >
                {isSubmitting ? t('dialog_storing') : t('dialog_store_button')}
              </Button>
            </div>
          </div>
        </div>
      </MorphingDialogContent>
    </MorphingDialog>
  );
}

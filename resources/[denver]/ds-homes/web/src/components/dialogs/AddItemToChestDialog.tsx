import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import {
  MorphingDialog,
  MorphingDialogTrigger,
  MorphingDialogContent,
  MorphingDialogClose,
} from "@/components/ui/morphing-dialog";
import { Plus, X, Package, AlertTriangle, ChevronLeft } from "lucide-react";
import { useState } from "react";
import { trigger, emit } from "@/utils/emit";
import { toast } from "sonner";
import { useLocale } from "../../providers/LocaleProvider";

interface InventoryItem {
  item: string;
  itemName: string;
  quantity: number;
  weight: number;
  image: string;
}

interface AddItemToChestDialogProps {
  onSuccess?: () => void;
}

function AddItemToChestDialogContent({ onSuccess }: AddItemToChestDialogProps) {
  const { t } = useLocale();
  const [selectedItem, setSelectedItem] = useState<InventoryItem | null>(null);
  const [quantity, setQuantity] = useState("");
  const [isSubmitting, setIsSubmitting] = useState(false);

  const { data: inventoryData, isLoading } = emit<{ items: InventoryItem[] }>(
    "homes:getPlayerInventory",
    undefined,
    { items: [] }
  );

  const items = inventoryData?.items || [];

  const formatWeight = (weight: number): string => {
    return weight.toFixed(1);
  };

  const handleAddItem = async () => {
    if (!selectedItem) return;

    const qty = parseInt(quantity);
    if (!qty || qty <= 0) {
      toast.error(t('dialog_invalid_quantity'));
      return;
    }

    if (qty > selectedItem.quantity) {
      toast.error(t('dialog_only_have_quantity', selectedItem.quantity, selectedItem.itemName));
      return;
    }

    setIsSubmitting(true);

    const result = await trigger("homes:addItemToChest", {
      item: selectedItem.item,
      quantity: qty,
    });

    setIsSubmitting(false);
    setQuantity("");
    setSelectedItem(null);
    if (onSuccess) onSuccess();
  };

  return (
    <MorphingDialogContent className="relative w-[92%] max-h-[85%] overflow-hidden bg-background rounded-3xl shadow-2xl">
      <div className="flex flex-col flex-1 min-h-0">
        <div className="relative px-5 pt-5 pb-4 border-b border-border">
          {selectedItem && (
            <button
              onClick={() => {
                setSelectedItem(null);
                setQuantity("");
              }}
              className="absolute top-4 left-4 w-8 h-8 bg-muted/50 hover:bg-muted rounded-full flex items-center justify-center transition-colors"
            >
              <ChevronLeft className="w-4 h-4" />
            </button>
          )}

          <MorphingDialogClose
            className="absolute top-4 right-4 w-8 h-8 bg-muted/50 hover:bg-muted rounded-full flex items-center justify-center transition-colors"
            variants={{
              initial: { opacity: 0 },
              animate: { opacity: 1 },
              exit: { opacity: 0 },
            }}
          >
            <X className="w-4 h-4" />
          </MorphingDialogClose>

          <h2 className="text-xl font-bold">
            {selectedItem ? t('dialog_save_item_title') : t('dialog_add_item_title')}
          </h2>
          <p className="text-sm text-muted-foreground mt-1">
            {selectedItem ? t('dialog_store_in_chest') : t('dialog_select_item')}
          </p>
        </div>

        {selectedItem ? (
          <div className="flex-1 overflow-y-auto min-h-0 scrollbar-hide px-5 py-6">
            <div className="space-y-4">
              <div className="flex items-center gap-3 p-4 bg-muted/20 rounded-xl">
                <div className="w-14 h-14 rounded-lg bg-muted flex items-center justify-center overflow-hidden flex-shrink-0">
                  {selectedItem.image ? (
                    <img
                      src={selectedItem.image}
                      alt={selectedItem.itemName}
                      className="w-full h-full object-cover"
                    />
                  ) : (
                    <Package className="w-6 h-6 text-muted-foreground" />
                  )}
                </div>
                <div className="flex-1 text-left min-w-0">
                  <p className="text-sm font-semibold truncate">
                    {selectedItem.itemName}
                  </p>
                  <p className="text-xs text-muted-foreground">
                    {t('ui_available_label')} {selectedItem.quantity}x
                  </p>
                  <p className="text-xs text-muted-foreground">
                    {t('ui_weight_label')} {formatWeight(selectedItem.weight)}KG/un
                  </p>
                </div>
              </div>

              <div className="space-y-2">
                <label className="text-sm font-medium">
                  {t('dialog_quantity_to_store')}
                </label>
                <Input
                  type="number"
                  placeholder={`${t('ui_max_placeholder')} ${selectedItem.quantity}`}
                  value={quantity}
                  onChange={(e) => setQuantity(e.target.value)}
                  className="h-12 text-base"
                  disabled={isSubmitting}
                  min="1"
                  max={selectedItem.quantity}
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
                  onClick={() => {
                    setSelectedItem(null);
                    setQuantity("");
                  }}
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
        ) : (
          <div className="flex-1 overflow-y-auto min-h-0 scrollbar-hide px-5 py-5">
            {isLoading ? (
              <div className="flex items-center justify-center py-12">
                <p className="text-sm text-muted-foreground">{t('ui_loading_inventory')}</p>
              </div>
            ) : items.length > 0 ? (
              <div className="space-y-2">
                {items.map((item, index) => (
                  <button
                    key={index}
                    onClick={() => setSelectedItem(item)}
                    className="w-full flex items-center gap-3 p-4 bg-muted/20 rounded-xl hover:bg-muted/30 transition-colors"
                  >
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
                        {item.quantity}x • {formatWeight(item.weight * item.quantity)}KG
                      </p>
                    </div>
                    <div className="text-right">
                      <div className="text-xs font-medium text-primary">
                        {item.quantity}x
                      </div>
                      <div className="text-[10px] text-muted-foreground">
                        {formatWeight(item.weight)}KG/un
                      </div>
                    </div>
                  </button>
                ))}
              </div>
            ) : (
              <div className="flex flex-col items-center justify-center py-16 text-center">
                <div className="w-16 h-16 rounded-full bg-muted/30 flex items-center justify-center mb-3">
                  <Package className="w-7 h-7 text-muted-foreground" />
                </div>
                <h3 className="font-semibold text-base mb-1">{t('dialog_inventory_empty')}</h3>
                <p className="text-sm text-muted-foreground max-w-[200px]">
                  {t('dialog_inventory_empty_hint')}
                </p>
              </div>
            )}
          </div>
        )}
      </div>
    </MorphingDialogContent>
  );
}

export default function AddItemToChestDialog({ onSuccess }: AddItemToChestDialogProps) {
  const { t } = useLocale();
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
        <Button className="w-full h-12 rounded-xl text-sm font-semibold gap-2">
          <Plus className="w-4 h-4" />
          {t('dialog_add_item_to_chest_button')}
        </Button>
      </MorphingDialogTrigger>

      <AddItemToChestDialogContent onSuccess={onSuccess} />
    </MorphingDialog>
  );
}

import { ArrowLeft, Package, Plus } from "lucide-react";
import { useNavigate } from "react-router-dom";
import { Button } from "@/components/ui/button";
import { emit, trigger } from "@/utils/emit";
import AddItemToChestDialog from "@/components/dialogs/AddItemToChestDialog";
import { useState } from "react";
import { Input } from "@/components/ui/input";
import {
  MorphingDialog,
  MorphingDialogTrigger,
  MorphingDialogContent,
  MorphingDialogClose,
} from "@/components/ui/morphing-dialog";
import { X, AlertTriangle } from "lucide-react";
import { toast } from "sonner";
import { useLocale } from "../providers/LocaleProvider";

interface ChestItem {
  item: string;
  itemName: string;
  quantity: number;
  weight: number;
  image: string;
}

interface ChestData {
  items: ChestItem[];
  currentWeight: number;
  maxWeight: number;
}

const MOCK_CHEST: ChestData = {
  items: [
    {
      item: "agua",
      itemName: "Água",
      quantity: 10,
      weight: 0.5,
      image: "https://github.com/ruanjkz.png",
    },
    {
      item: "pao",
      itemName: "Pão",
      quantity: 5,
      weight: 0.3,
      image: "https://github.com/ruanjkz.png",
    },
  ],
  currentWeight: 6.5,
  maxWeight: 500,
};

export default function Chest() {
  const navigate = useNavigate();
  const { t } = useLocale();
  const [selectedItem, setSelectedItem] = useState<ChestItem | null>(null);
  const [removeQuantity, setRemoveQuantity] = useState("");
  const [isRemoving, setIsRemoving] = useState(false);

  const {
    data: chestData,
    isLoading,
    refetch,
  } = emit<ChestData>("homes:getChestItems", undefined, MOCK_CHEST);

  const currentWeight = chestData?.currentWeight || 0;
  const maxWeight = chestData?.maxWeight || 500;
  const items = chestData?.items || [];

  const weightPercentage = (currentWeight / maxWeight) * 100;

  const formatWeight = (weight: number): string => {
    return weight.toFixed(1);
  };

  const handleRemoveItem = async () => {
    if (!selectedItem) return;

    const qty = parseInt(removeQuantity);
    if (!qty || qty <= 0) {
      toast.error(t('ui_invalid_quantity'));
      return;
    }

    if (qty > selectedItem.quantity) {
      toast.error(
        t('ui_only_have_quantity', selectedItem.quantity, selectedItem.itemName),
      );
      return;
    }

    setIsRemoving(true);

    const result = await trigger("homes:removeItemFromChest", {
      item: selectedItem.item,
      quantity: qty,
    });

    setIsRemoving(false);

    if (result?.success) {
      toast.success(result.message || t('ui_item_removed_chest'));
      setRemoveQuantity("");
      setSelectedItem(null);
      refetch();
    } else {
      toast.error(result?.message || t('ui_error_remove_item'));
    }
  };

  if (isLoading || !chestData) {
    return (
      <div className="flex-1 flex items-center justify-center">
        <p>{t('ui_loading_chest')}</p>
      </div>
    );
  }

  return (
    <div className="flex-1 flex flex-col bg-background">
      <div className="sticky top-0 z-10 bg-background/95 backdrop-blur-sm border-b border-border">
        <div className="px-4 h-14 flex items-center gap-3">
          <Button
            variant="ghost"
            size="icon"
            className="h-9 w-9"
            onClick={() => navigate(-1)}
          >
            <ArrowLeft className="w-5 h-5" />
          </Button>
          <div className="flex-1">
            <h1 className="text-lg font-semibold">{t('ui_chest_title')}</h1>
            <p className="text-xs text-muted-foreground">
              {t('ui_chest_subtitle')}
            </p>
          </div>
        </div>
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-hide">
        <div className="p-4 space-y-4">
          <div className="bg-gradient-to-br from-primary/10 to-primary/5 rounded-xl border border-primary/20 p-4 space-y-3">
            <div className="flex items-center justify-between">
              <span className="text-sm font-medium text-muted-foreground">
                {t('ui_chest_weight')}
              </span>
              <span className="text-sm font-bold">
                {formatWeight(currentWeight)}KG / {formatWeight(maxWeight)}KG
              </span>
            </div>
            <div className="w-full h-2 bg-muted/30 rounded-full overflow-hidden">
              <div
                className={`h-full transition-all rounded-full ${
                  weightPercentage > 90
                    ? "bg-red-500"
                    : weightPercentage > 70
                      ? "bg-yellow-500"
                      : "bg-primary"
                }`}
                style={{ width: `${Math.min(weightPercentage, 100)}%` }}
              />
            </div>
            <div className="flex items-center justify-between text-xs text-muted-foreground">
              <span>{items.length} {t('ui_items_stored')}</span>
              <span>
                {formatWeight(maxWeight - currentWeight)}KG {t('ui_available')}
              </span>
            </div>
          </div>

          <AddItemToChestDialog onSuccess={() => refetch()} />

          <div className="space-y-3">
            <h2 className="text-sm font-semibold text-muted-foreground">
              {t('ui_chest_items_title')}
            </h2>

            {items.length > 0 ? (
              <div className="space-y-2">
                {items.map((item, index) => (
                  <MorphingDialog
                    key={index}
                    containerId="ios-phone-container"
                    transition={{
                      type: "spring",
                      bounce: 0.1,
                      duration: 0.3,
                    }}
                  >
                    <MorphingDialogTrigger className="w-full">
                      <button
                        onClick={() => {
                          setSelectedItem(item);
                          setRemoveQuantity("");
                        }}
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
                            {item.quantity}x •{" "}
                            {formatWeight(item.weight * item.quantity)}KG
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
                    </MorphingDialogTrigger>

                    {selectedItem?.item === item.item && (
                      <MorphingDialogContent className="relative w-[92%] overflow-hidden bg-background rounded-3xl shadow-2xl">
                        <div className="flex flex-col">
                          <div className="relative px-5 pt-5 pb-4 border-b border-border">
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

                            <h2 className="text-xl font-bold">{t('dialog_remove_item_title')}</h2>
                            <p className="text-sm text-muted-foreground mt-1">
                              {t('dialog_remove_item_subtitle')}
                            </p>
                          </div>

                          <div className="px-5 py-6 space-y-4">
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
                                {t('ui_quantity_to_remove')}
                              </label>
                              <Input
                                type="number"
                                placeholder={`${t('ui_max_placeholder')} ${selectedItem.quantity}`}
                                value={removeQuantity}
                                onChange={(e) => {
                                  const val = parseInt(e.target.value);
                                  if (val > selectedItem.quantity) {
                                    setRemoveQuantity(String(selectedItem.quantity));
                                  } else {
                                    setRemoveQuantity(e.target.value);
                                  }
                                }}
                                className="h-12 text-base"
                                disabled={isRemoving}
                                min="1"
                                max={selectedItem.quantity}
                              />
                              <p className="text-xs text-muted-foreground">
                                {t('ui_remove_hint')}
                              </p>
                            </div>

                            <div className="bg-yellow-500/10 border border-yellow-500/20 rounded-xl p-3">
                              <div className="flex gap-2.5">
                                <AlertTriangle className="w-4 h-4 text-yellow-500 flex-shrink-0 mt-0.5" />
                                <div className="text-xs text-muted-foreground leading-relaxed">
                                  {t('ui_remove_warning')}
                                </div>
                              </div>
                            </div>

                            <div className="flex gap-2 pt-2">
                              <MorphingDialogClose className="flex-1">
                                <Button
                                  variant="outline"
                                  className="w-full h-11 rounded-xl"
                                  disabled={isRemoving}
                                >
                                  {t('ui_cancel')}
                                </Button>
                              </MorphingDialogClose>
                              <Button
                                onClick={handleRemoveItem}
                                variant="destructive"
                                className="flex-1 h-11 rounded-xl"
                                disabled={isRemoving || !removeQuantity}
                              >
                                {isRemoving ? t('ui_removing') : t('ui_remove')}
                              </Button>
                            </div>
                          </div>
                        </div>
                      </MorphingDialogContent>
                    )}
                  </MorphingDialog>
                ))}
              </div>
            ) : (
              <div className="flex flex-col items-center justify-center py-16 text-center">
                <div className="w-16 h-16 rounded-full bg-muted/30 flex items-center justify-center mb-3">
                  <Package className="w-7 h-7 text-muted-foreground" />
                </div>
                <h3 className="font-semibold text-base mb-1">{t('ui_chest_empty')}</h3>
                <p className="text-sm text-muted-foreground max-w-[200px]">
                  {t('ui_chest_empty_hint')}
                </p>
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}

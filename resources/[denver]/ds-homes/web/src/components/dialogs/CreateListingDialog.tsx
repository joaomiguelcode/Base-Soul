import { useState } from "react";
import { Plus, CheckCircle2, DollarSign } from "lucide-react";
import {
  MorphingDialog,
  MorphingDialogTrigger,
  MorphingDialogContent,
  MorphingDialogClose,
  MorphingDialogDescription,
} from "@/components/ui/morphing-dialog";
import { Button } from "@/components/ui/button";
import { Label } from "@/components/ui/label";
import { emit } from "@/utils/emit";
import { useLocale } from "../../providers/LocaleProvider";

interface UserFurniture {
  prop: string;
  name: string;
  image: string;
  category: string;
}

interface CreateListingDialogProps {
  onConfirm: (listing: ListingData) => void;
}

export interface ListingData {
  furnitureProp: string;
  name: string;
  price: number;
  category: string;
  image: string;
}

export default function CreateListingDialog({
  onConfirm,
}: CreateListingDialogProps) {
  const { t } = useLocale();
  const [selectedFurniture, setSelectedFurniture] =
    useState<UserFurniture | null>(null);
  const [price, setPrice] = useState<number>(0);

  const { data: userFurniture, isLoading } = emit<UserFurniture[]>(
    "homes:getUserFurniture",
    undefined,
    []
  );

  const handleConfirm = () => {
    if (selectedFurniture && price > 0) {
      const dialog = document.querySelector('[data-state="open"]');
      if (dialog) {
        const closeButton = dialog.querySelector('[aria-label="Close"]');
        if (closeButton) {
          (closeButton as HTMLButtonElement).click();
        }
      }

      onConfirm({
        furnitureProp: selectedFurniture.prop,
        name: selectedFurniture.name,
        price: price,
        category: selectedFurniture.category,
        image: selectedFurniture.image,
      });
      setSelectedFurniture(null);
      setPrice(0);
    }
  };

  const isValid = selectedFurniture !== null && price > 0;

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
        <Button className="w-full rounded-full h-12 gap-2 font-semibold">
          <Plus className="w-5 h-5" />
          {t('dialog_create_listing_button')}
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
                <h2 className="text-lg font-bold">{t('dialog_create_listing_button')}</h2>
                <p className="text-[11px] text-muted-foreground">
                  {t('dialog_create_listing_subtitle')}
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
                {t('dialog_select_furniture')}
              </h3>
              {isLoading ? (
                <p className="text-xs text-muted-foreground text-center py-4">
                  {t('dialog_loading_furniture')}
                </p>
              ) : userFurniture && userFurniture.length > 0 ? (
                <div className="grid grid-cols-2 gap-3">
                  {userFurniture.map((furniture) => (
                    <button
                      key={furniture.prop}
                      onClick={() => setSelectedFurniture(furniture)}
                      className={`relative p-2 rounded-xl border-2 transition-all ${selectedFurniture?.prop === furniture.prop
                          ? "border-primary bg-primary/5"
                          : "border-border bg-muted/30 hover:border-muted"
                        }`}
                    >
                      <div className="aspect-square rounded-lg overflow-hidden bg-muted mb-2">
                        <img
                          src={furniture.image}
                          alt={furniture.name}
                          className="w-full h-full object-cover"
                        />
                      </div>
                      <div className="text-xs font-medium line-clamp-1">
                        {furniture.name}
                      </div>
                      <div className="text-[10px] text-muted-foreground">
                        {furniture.category}
                      </div>
                      {selectedFurniture?.prop === furniture.prop && (
                        <div className="absolute top-3 right-3 w-5 h-5 bg-primary rounded-full flex items-center justify-center">
                          <CheckCircle2 className="w-3.5 h-3.5 text-primary-foreground" />
                        </div>
                      )}
                    </button>
                  ))}
                </div>
              ) : (
                <div className="bg-muted/30 rounded-xl p-4 text-center">
                  <p className="text-xs text-muted-foreground">
                    {t('dialog_no_furniture_inventory')}
                  </p>
                </div>
              )}
            </div>

            {selectedFurniture && (
              <div className="space-y-2.5">
                <h3 className="text-[11px] font-semibold text-muted-foreground uppercase tracking-wide">
                  {t('dialog_set_price')}
                </h3>
                <div className="bg-muted/30 rounded-xl p-4">
                  <Label htmlFor="price" className="text-xs mb-2 block">
                    {t('dialog_sell_price')}
                  </Label>
                  <div className="relative">
                    <DollarSign className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
                    <input
                      id="price"
                      type="number"
                      placeholder="0"
                      value={price || ""}
                      onChange={(e) => setPrice(Number(e.target.value))}
                      className="w-full h-11 pl-9 pr-4 bg-background border border-border rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-primary/20"
                      min="1"
                    />
                  </div>
                </div>
              </div>
            )}

            {selectedFurniture && price > 0 && (
              <div className="space-y-2.5">
                <h3 className="text-[11px] font-semibold text-muted-foreground uppercase tracking-wide">
                  {t('dialog_listing_preview')}
                </h3>
                <div className="bg-primary/5 border border-primary/20 rounded-xl p-4">
                  <div className="flex gap-3">
                    <div className="w-16 h-16 rounded-lg overflow-hidden bg-muted flex-shrink-0">
                      <img
                        src={selectedFurniture.image}
                        alt={selectedFurniture.name}
                        className="w-full h-full object-cover"
                      />
                    </div>
                    <div className="flex-1 min-w-0">
                      <div className="font-bold text-sm line-clamp-2">
                        {selectedFurniture.name}
                      </div>
                      <div className="text-xs text-muted-foreground mt-0.5">
                        {selectedFurniture.category}
                      </div>
                      <div className="text-base font-bold text-primary mt-1">
                        ${price.toLocaleString()}
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            )}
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
                onClick={handleConfirm}
                disabled={!isValid}
                className="flex-1 h-11 rounded-xl font-semibold bg-primary text-sm"
              >
                {t('dialog_publish')}
              </Button>
            </div>
          </div>
        </div>
      </MorphingDialogContent>
    </MorphingDialog>
  );
}

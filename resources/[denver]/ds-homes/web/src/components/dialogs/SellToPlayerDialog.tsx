import { Button } from "@/components/ui/button";
import {
  MorphingDialog,
  MorphingDialogTrigger,
  MorphingDialogContent,
  MorphingDialogClose,
} from "@/components/ui/morphing-dialog";
import { User, DollarSign } from "lucide-react";
import { useState } from "react";
import { trigger } from "@/utils/emit";
import { useLocale } from "../../providers/LocaleProvider";

interface SellToPlayerDialogProps {
  property: {
    id: number;
    name: string;
    price: string;
  };
  onConfirm: (playerId: string, sellPrice: string) => void;
}

export default function SellToPlayerDialog({
  property,
  onConfirm,
}: SellToPlayerDialogProps) {
  const { t } = useLocale();
  const [playerId, setPlayerId] = useState("");
  const [sellPrice, setSellPrice] = useState("");

  const handleConfirm = () => {
    if (playerId.trim() && sellPrice.trim()) {
      trigger("homes:sellToPlayer", {
        propertyName: property.name,
        playerId,
        sellPrice,
      });
      onConfirm(playerId, sellPrice);
    }
  };

  const isValid = playerId.trim() !== "" && sellPrice.trim() !== "";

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
          <User className="w-4 h-4" />
          {t('dialog_sell_to_player_button')}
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
                <User className="w-5 h-5 text-primary" />
              </div>
              <div>
                <h2 className="text-lg font-bold">{t('dialog_sell_to_player_button')}</h2>
                <p className="text-[.6875rem] text-muted-foreground">
                  {property.name}
                </p>
              </div>
            </div>
          </div>

          <div className="px-5 py-4 space-y-4">
            <div>
              <label className="text-xs font-medium text-muted-foreground mb-1.5 block">
                {t('dialog_buyer_id_label')}
              </label>
              <div className="relative">
                <User className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
                <input
                  type="text"
                  placeholder={t('dialog_buyer_id_placeholder')}
                  value={playerId}
                  onChange={(e) => setPlayerId(e.target.value)}
                  className="w-full h-11 pl-10 pr-4 bg-muted/30 border border-border rounded-xl text-sm placeholder:text-muted-foreground focus:outline-none focus:ring-2 focus:ring-primary/20 focus:border-primary/50 transition-all"
                />
              </div>
            </div>

            <div>
              <label className="text-xs font-medium text-muted-foreground mb-1.5 block">
                {t('dialog_sell_value_label')}
              </label>
              <div className="relative">
                <DollarSign className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
                <input
                  type="text"
                  placeholder={t('dialog_sell_value_placeholder')}
                  value={sellPrice}
                  onChange={(e) => setSellPrice(e.target.value)}
                  className="w-full h-11 pl-10 pr-4 bg-muted/30 border border-border rounded-xl text-sm placeholder:text-muted-foreground focus:outline-none focus:ring-2 focus:ring-primary/20 focus:border-primary/50 transition-all"
                />
              </div>
              <p className="text-[.6875rem] text-muted-foreground mt-1.5">
                {t('dialog_original_value_hint')} {property.price}
              </p>
            </div>

            <div className="p-3 bg-primary/5 border border-primary/10 rounded-xl">
              <p className="text-xs text-muted-foreground">
                {t('dialog_sell_to_player_info')}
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
                disabled={!isValid}
                className="flex-1 h-9 rounded-xl font-semibold bg-primary text-xs disabled:opacity-50"
              >
                {t('dialog_send_proposal')}
              </Button>
            </div>
          </div>
        </div>
      </MorphingDialogContent>
    </MorphingDialog>
  );
}

import { Button } from "@/components/ui/button";
import {
  Dialog,
  DialogContent,
  DialogHeader,
  DialogTitle,
  DialogDescription,
} from "@/components/ui/dialog";
import { Home, X, ChevronLeft, ChevronRight, DollarSign, Diamond } from "lucide-react";
import { useState } from "react";
import { trigger } from "@/utils/emit";
import { toast } from "sonner";
import { useLocale } from "../../providers/LocaleProvider";
import { usePaymentConfig } from "@/hooks/usePaymentConfig";

interface Interior {
  id: string;
  title: string;
  price: number;
  images: string[];
  bedrooms: number;
  bathrooms: number;
  storage: number;
}

interface UpgradeInteriorDialogProps {
  currentInterior?: string;
  onConfirm: () => void;
}

export default function UpgradeInteriorDialog({
  currentInterior,
  onConfirm,
}: UpgradeInteriorDialogProps) {
  const { t } = useLocale();
  const coinsConfig = usePaymentConfig();
  const [selectedInterior, setSelectedInterior] = useState<Interior | null>(null);
  const [imageIndex, setImageIndex] = useState(0);
  const [isLoading, setIsLoading] = useState(false);
  const [availableInteriors, setAvailableInteriors] = useState<Interior[]>([]);
  const [dialogOpen, setDialogOpen] = useState(false);
  const [paymentMethod, setPaymentMethod] = useState<"money" | "coins">("money");

  const formatPrice = (value: number): string => {
    if (value >= 1000000) {
      return `$${(value / 1000000).toFixed(1)}M`;
    } else if (value >= 1000) {
      return `$${(value / 1000).toFixed(0)}MIL`;
    }
    return `$${value}`;
  };

  const loadInteriors = async () => {
    setIsLoading(true);
    try {
      const result = await trigger<{ success: boolean; interiors: Interior[]; message?: string }>(
        "homes:getAvailableInteriors",
        {},
        {
          success: true,
          interiors: [
            { id: "shell_apartment1", title: "Apartamento Downtown", price: 50000, bedrooms: 2, bathrooms: 1, storage: 300, images: ["https://cdn.discordapp.com/attachments/1242229775918174288/1433824778246029356/image.png"] },
            { id: "shell_michael", title: "Casa Moderna", price: 150000, bedrooms: 3, bathrooms: 2, storage: 500, images: ["https://cdn.discordapp.com/attachments/1242229775918174288/1433824778246029356/image.png"] },
            { id: "creative_mansion", title: "Cobertura Luxo", price: 300000, bedrooms: 4, bathrooms: 3, storage: 800, images: ["https://cdn.discordapp.com/attachments/1242229775918174288/1433824778246029356/image.png"] },
          ]
        }
      );
      if (result?.success && result.interiors) {
        setAvailableInteriors(result.interiors);
      } else {
        toast.error(result?.message || t('dialog_error_load_interiors'));
      }
    } catch (error) {
      toast.error(t('dialog_error_load_interiors'));
    } finally {
      setIsLoading(false);
    }
  };

  const handleOpenDialog = () => {
    setDialogOpen(true);
    setSelectedInterior(null);
    setImageIndex(0);
    setAvailableInteriors([]);
    loadInteriors();
  };

  const handleConfirm = async () => {
    if (!selectedInterior) return;

    setIsLoading(true);
    try {
      const result = await trigger<{ success: boolean; message: string }>(
        "homes:upgradeInterior",
        { interiorId: selectedInterior.id, paymentMethod }
      );

      if (result?.success) {
        toast.success(result.message || t('dialog_interior_updated'));
        setDialogOpen(false);
        setSelectedInterior(null);
        setAvailableInteriors([]);
        onConfirm();
      } else {
        toast.error(result?.message || t('dialog_error_update_interior'));
      }
    } catch (error) {
      toast.error(t('dialog_error_update_interior'));
    } finally {
      setIsLoading(false);
    }
  };

  const nextImage = () => {
    if (selectedInterior) {
      setImageIndex((prev) => (prev + 1) % selectedInterior.images.length);
    }
  };

  const prevImage = () => {
    if (selectedInterior) {
      setImageIndex((prev) =>
        prev === 0 ? selectedInterior.images.length - 1 : prev - 1
      );
    }
  };

  return (
    <>
      <Button
        variant="outline"
        className="w-full h-11 rounded-xl font-semibold text-sm gap-2"
        onClick={handleOpenDialog}
      >
        <Home className="w-4 h-4" />
        {t('dialog_change_interior_button')}
      </Button>

      <Dialog open={dialogOpen} onOpenChange={(open) => {
        setDialogOpen(open);
        if (!open) {
          setSelectedInterior(null);
          setAvailableInteriors([]);
          setImageIndex(0);
        }
      }}>
        <DialogContent className="w-[92%] max-w-[92%] max-h-[85vh] overflow-hidden p-0 rounded-3xl">
          <div className="flex flex-col flex-1 min-h-0">
            <div className="relative px-5 pt-5 pb-4 border-b border-border flex-shrink-0">
              <DialogHeader className="text-left">
                <div className="flex items-center gap-3 pr-8">
                  <div className="w-10 h-10 rounded-full bg-primary/10 flex items-center justify-center flex-shrink-0">
                    <Home className="w-5 h-5 text-primary" />
                  </div>
                  <div>
                    <DialogTitle className="text-lg font-bold">{t('dialog_change_interior_button')}</DialogTitle>
                    <DialogDescription className="text-[.6875rem] text-muted-foreground">
                      {t('dialog_change_interior_subtitle')}
                    </DialogDescription>
                  </div>
                </div>
              </DialogHeader>
            </div>

            {!selectedInterior ? (
              <div className="flex-1 overflow-y-auto scrollbar-hide px-5 py-4 min-h-0 max-h-[60vh]">
                {isLoading ? (
                  <div className="flex items-center justify-center h-64">
                    <div className="w-8 h-8 border-4 border-primary border-t-transparent rounded-full animate-spin" />
                  </div>
                ) : (
                  <div className="grid grid-cols-1 gap-3 pb-4">
                    {availableInteriors.map((interior) => (
                      <div
                        key={interior.id}
                        onClick={() => {
                          setSelectedInterior(interior);
                          setImageIndex(0);
                        }}
                        className="flex gap-3 p-3 bg-muted/20 rounded-xl hover:bg-muted/30 transition-all cursor-pointer active:scale-[0.98]"
                      >
                        <div className="w-20 h-20 rounded-lg overflow-hidden flex-shrink-0 bg-muted">
                          <img
                            src={interior.images[0]}
                            alt={interior.title}
                            className="w-full h-full object-cover"
                            onError={(e) => {
                              (e.target as HTMLImageElement).style.display = 'none';
                            }}
                          />
                        </div>
                        <div className="flex-1 flex flex-col justify-between">
                          <div>
                            <h3 className="font-semibold text-sm mb-1">
                              {interior.title}
                            </h3>
                            <p className="text-xs text-muted-foreground">
                              {interior.bedrooms} {t('dialog_bedrooms_label')} • {interior.bathrooms} {t('dialog_bathrooms_label')}
                            </p>
                          </div>
                          <div className="flex items-center justify-between">
                            <div className="flex items-center gap-2">
                              <span className="font-bold text-sm text-primary">
                                {formatPrice(interior.price)}
                              </span>
                              {coinsConfig.enabled && (
                                <span className="flex items-center gap-0.5 text-xs text-primary/70">
                                  <Diamond className="w-3 h-3" />
                                  {formatPrice(interior.price)}
                                </span>
                              )}
                            </div>
                            {currentInterior === interior.id && (
                              <span className="text-xs bg-primary/10 text-primary px-2 py-1 rounded-full font-medium">
                                {t('dialog_current_tag')}
                              </span>
                            )}
                          </div>
                        </div>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            ) : (
              <div className="flex-1 overflow-y-auto scrollbar-hide min-h-0 max-h-[60vh]">
                <div className="relative h-64 flex-shrink-0">
                  <img
                    src={selectedInterior.images[imageIndex]}
                    alt={selectedInterior.title}
                    className="w-full h-full object-cover"
                    onError={(e) => {
                      (e.target as HTMLImageElement).style.display = 'none';
                    }}
                  />
                  {selectedInterior.images.length > 1 && (
                    <>
                      <button
                        onClick={prevImage}
                        className="absolute left-3 top-1/2 -translate-y-1/2 w-8 h-8 bg-black/50 backdrop-blur-sm hover:bg-black/70 rounded-full flex items-center justify-center transition-colors"
                      >
                        <ChevronLeft className="w-5 h-5 text-white" />
                      </button>
                      <button
                        onClick={nextImage}
                        className="absolute right-3 top-1/2 -translate-y-1/2 w-8 h-8 bg-black/50 backdrop-blur-sm hover:bg-black/70 rounded-full flex items-center justify-center transition-colors"
                      >
                        <ChevronRight className="w-5 h-5 text-white" />
                      </button>
                      <div className="absolute bottom-3 left-1/2 -translate-x-1/2 flex gap-1.5">
                        {selectedInterior.images.map((_, idx) => (
                          <div
                            key={idx}
                            className={`w-1.5 h-1.5 rounded-full transition-all ${
                              idx === imageIndex ? "bg-white w-4" : "bg-white/50"
                            }`}
                          />
                        ))}
                      </div>
                    </>
                  )}
                </div>

                <div className="px-5 py-4 space-y-4 pb-20">
                  <div>
                    <h3 className="text-xl font-bold mb-1">
                      {selectedInterior.title}
                    </h3>
                    <p className="text-sm text-muted-foreground">
                      {selectedInterior.bedrooms} {t('dialog_bedrooms_label')} • {selectedInterior.bathrooms}{" "}
                      {t('dialog_bathrooms_label')} • {selectedInterior.storage}kg {t('dialog_storage_label')}
                    </p>
                  </div>

                  <div className="p-4 bg-primary/5 border border-primary/10 rounded-xl">
                    <div className="flex items-center justify-between">
                      <span className="text-sm text-muted-foreground">{t('dialog_upgrade_price')}</span>
                      <span className="text-2xl font-bold text-primary">
                        {formatPrice(selectedInterior.price)}
                      </span>
                    </div>
                  </div>

                  {coinsConfig.enabled && (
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
                  )}

                  <div className="p-3 bg-yellow-500/10 border border-yellow-500/20 rounded-xl">
                    <p className="text-xs text-yellow-700 dark:text-yellow-500">
                      {t('dialog_interior_change_warning')}
                    </p>
                  </div>
                </div>
              </div>
            )}

            <div className="px-5 pb-5 pt-3 border-t border-border bg-muted/20 flex-shrink-0">
              <div className="flex gap-2">
                {selectedInterior ? (
                  <>
                    <Button
                      variant="outline"
                      className="flex-1 h-9 rounded-xl font-semibold text-xs"
                      onClick={() => {
                        setSelectedInterior(null);
                        setImageIndex(0);
                      }}
                    >
                      {t('ui_back')}
                    </Button>
                    <Button
                      onClick={handleConfirm}
                      disabled={isLoading || currentInterior === selectedInterior.id}
                      className="flex-1 h-9 rounded-xl font-semibold bg-primary text-xs disabled:opacity-50"
                    >
                      {isLoading ? t('dialog_processing') : currentInterior === selectedInterior.id ? t('dialog_current_interior') : t('dialog_buy_interior')}
                    </Button>
                  </>
                ) : (
                  <Button
                    variant="outline"
                    className="w-full h-9 rounded-xl font-semibold text-xs"
                    onClick={() => setDialogOpen(false)}
                  >
                    {t('ui_close')}
                  </Button>
                )}
              </div>
            </div>
          </div>
        </DialogContent>
      </Dialog>
    </>
  );
}

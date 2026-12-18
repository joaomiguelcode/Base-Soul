import { useState } from "react";
import {
  Package,
  Edit2,
  Trash2,
  DollarSign,
  CheckCircle2,
  AlertCircle,
  Clock,
  Tag,
} from "lucide-react";
import {
  MorphingDialog,
  MorphingDialogTrigger,
  MorphingDialogContent,
  MorphingDialogClose,
  MorphingDialogDescription,
} from "@/components/ui/morphing-dialog";
import { Button } from "@/components/ui/button";
import { Label } from "@/components/ui/label";
import { useLocale } from "../../providers/LocaleProvider";

interface Listing {
  id: number;
  name: string;
  image: string;
  price: number;
  category: string;
  postedDate: string;
}

interface ManageListingsDialogProps {
  listings: Listing[];
  onEdit: (id: number, newPrice: number) => void;
  onDelete: (id: number) => void;
}

export default function ManageListingsDialog({
  listings,
  onEdit,
  onDelete,
}: ManageListingsDialogProps) {
  const { t } = useLocale();
  const [editingId, setEditingId] = useState<number | null>(null);
  const [editPrice, setEditPrice] = useState<number>(0);
  const [deletingId, setDeletingId] = useState<number | null>(null);

  const formatPrice = (value: number): string => {
    if (value >= 1000000) {
      return `$${(value / 1000000).toFixed(1)}M`;
    } else if (value >= 1000) {
      return `$${(value / 1000).toFixed(0)}MIL`;
    }
    return `$${value}`;
  };

  const handleStartEdit = (listing: Listing) => {
    setEditingId(listing.id);
    setEditPrice(listing.price);
  };

  const handleSaveEdit = () => {
    if (editingId !== null && editPrice > 0) {
      onEdit(editingId, editPrice);
      setEditingId(null);
      setEditPrice(0);
    }
  };

  const handleCancelEdit = () => {
    setEditingId(null);
    setEditPrice(0);
  };

  const handleConfirmDelete = (id: number) => {
    const dialog = document.querySelector('[data-state="open"]');
    if (dialog) {
      const closeButton = dialog.querySelector('[aria-label="Close"]');
      if (closeButton) {
        (closeButton as HTMLButtonElement).click();
      }
    }

    onDelete(id);
    setDeletingId(null);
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
      <MorphingDialogTrigger className="flex flex-1">
        <Button
          variant="outline"
          className="w-full rounded-full h-12 gap-2 font-semibold"
        >
          <Package className="w-5 h-5" />
          {t('dialog_my_listings_button')} ({listings.length})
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
                <h2 className="text-lg font-bold">{t('dialog_my_listings_button')}</h2>
                <p className="text-[11px] text-muted-foreground">
                  {listings.length}{" "}
                  {listings.length === 1 ? t('dialog_listing_active_singular') : t('dialog_listing_active_plural')}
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
            className="flex-1 overflow-y-auto min-h-0 px-5 py-5 space-y-4 scrollbar-hide"
          >
            {listings.length > 0 ? (
              listings.map((listing) => (
                <div
                  key={listing.id}
                  className="bg-muted/30 rounded-xl border border-border overflow-hidden"
                >
                  <div className="p-3">
                    <div className="flex gap-2.5 mb-2.5">
                      <div className="w-16 h-16 rounded-lg overflow-hidden bg-muted flex-shrink-0">
                        <img
                          src={listing.image}
                          alt={listing.name}
                          className="w-full h-full object-cover"
                        />
                      </div>

                      <div className="flex-1 min-w-0">
                        <h4 className="font-bold text-xs line-clamp-2 mb-1">
                          {listing.name}
                        </h4>
                        <div className="flex items-center gap-1 text-[10px] text-muted-foreground mb-1.5">
                          <Tag className="w-2.5 h-2.5" />
                          <span>{listing.category}</span>
                        </div>

                        {editingId === listing.id ? (
                          <div className="space-y-1.5">
                            <Label className="text-[10px]">{t('dialog_new_price')}</Label>
                            <div className="relative">
                              <DollarSign className="absolute left-2 top-1/2 -translate-y-1/2 w-3 h-3 text-muted-foreground" />
                              <input
                                type="number"
                                value={editPrice || ""}
                                onChange={(e) =>
                                  setEditPrice(Number(e.target.value))
                                }
                                className="w-full h-8 pl-7 pr-2 text-xs bg-background border border-border rounded-lg focus:outline-none focus:ring-2 focus:ring-primary/20"
                                autoFocus
                                min="1"
                              />
                            </div>
                          </div>
                        ) : (
                          <div className="text-sm font-bold text-primary">
                            {formatPrice(listing.price)}
                          </div>
                        )}
                      </div>
                    </div>

                    <div className="flex items-center gap-1 text-[10px] text-muted-foreground px-0.5">
                      <Clock className="w-2.5 h-2.5" />
                      <span>{t('dialog_published')} {listing.postedDate}</span>
                    </div>
                  </div>

                  <div className="border-t border-border/50 bg-muted/20 p-2.5">
                    {editingId === listing.id ? (
                      <div className="flex gap-2">
                        <Button
                          size="sm"
                          onClick={handleSaveEdit}
                          disabled={editPrice <= 0}
                          className="flex-1 h-8 text-[10px] font-semibold"
                        >
                          <CheckCircle2 className="w-3 h-3 mr-1" />
                          {t('ui_save')}
                        </Button>
                        <Button
                          size="sm"
                          variant="outline"
                          onClick={handleCancelEdit}
                          className="flex-1 h-8 text-[10px] font-semibold"
                        >
                          {t('ui_cancel')}
                        </Button>
                      </div>
                    ) : deletingId === listing.id ? (
                      <div className="space-y-2">
                        <div className="bg-destructive/10 border border-destructive/20 rounded-lg p-2 flex items-start gap-1.5">
                          <AlertCircle className="w-3 h-3 text-destructive flex-shrink-0 mt-0.5" />
                          <div className="text-[9px] text-destructive leading-tight">
                            {t('dialog_confirm_delete')}
                          </div>
                        </div>
                        <div className="flex gap-2">
                          <Button
                            size="sm"
                            variant="outline"
                            onClick={() => setDeletingId(null)}
                            className="flex-1 h-8 text-[10px] font-semibold"
                          >
                            {t('dialog_no_button')}
                          </Button>
                          <Button
                            size="sm"
                            variant="destructive"
                            onClick={() => handleConfirmDelete(listing.id)}
                            className="flex-1 h-8 text-[10px] font-semibold"
                          >
                            {t('dialog_yes_cancel')}
                          </Button>
                        </div>
                      </div>
                    ) : (
                      <div className="flex gap-2">
                        <Button
                          size="sm"
                          variant="outline"
                          onClick={() => handleStartEdit(listing)}
                          className="flex-1 h-8 gap-1 text-[10px] font-semibold"
                        >
                          <Edit2 className="w-3 h-3" />
                          {t('dialog_edit')}
                        </Button>
                        <Button
                          size="sm"
                          variant="outline"
                          onClick={() => setDeletingId(listing.id)}
                          className="flex-1 h-8 gap-1 text-[10px] font-semibold text-destructive hover:text-destructive hover:bg-destructive/10"
                        >
                          <Trash2 className="w-3 h-3" />
                          {t('ui_cancel')}
                        </Button>
                      </div>
                    )}
                  </div>
                </div>
              ))
            ) : (
              <div className="flex flex-col items-center justify-center py-16 text-center">
                <div className="w-16 h-16 rounded-full bg-muted/30 flex items-center justify-center mb-4">
                  <Package className="w-8 h-8 text-muted-foreground" />
                </div>
                <h3 className="font-bold text-base mb-2">
                  {t('dialog_no_active_listings')}
                </h3>
                <p className="text-sm text-muted-foreground max-w-[240px] leading-relaxed">
                  {t('dialog_no_listings_hint')}
                </p>
              </div>
            )}
          </MorphingDialogDescription>
        </div>
      </MorphingDialogContent>
    </MorphingDialog>
  );
}

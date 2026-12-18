import { useState } from "react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Home, DollarSign, Calendar, TrendingUp } from "lucide-react";
import { trigger } from "@/utils/emit";
import { toast } from "sonner";
import { useLocale } from "../../providers/LocaleProvider";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from "@/components/ui/dialog";

interface RentPropertyDialogProps {
  propertyName: string;
  onSuccess?: () => void;
}

export default function RentPropertyDialog({ propertyName, onSuccess }: RentPropertyDialogProps) {
  const { t } = useLocale();
  const [open, setOpen] = useState(false);
  const [rentPrice, setRentPrice] = useState("");
  const [duration, setDuration] = useState("");

  const price = parseInt(rentPrice) || 0;
  const days = parseInt(duration) || 0;
  const tax = price * 0.05;
  const netEarnings = price - tax;

  const handleSubmit = async () => {
    if (price <= 0 || days <= 0) return;

    const result = await trigger("homes:listForRent", {
      propertyName,
      rentPrice: price,
      durationDays: days,
    });

    if (result?.success) {
      toast.success(result.message);
      setOpen(false);
      setRentPrice("");
      setDuration("");
      onSuccess?.();
    } else {
      toast.error(result?.message);
    }
  };

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      <DialogTrigger asChild>
        <Button variant="outline" className="w-full h-11 rounded-xl">
          <Home className="w-4 h-4 mr-2" />
          {t("dialog_rent_property")}
        </Button>
      </DialogTrigger>
      <DialogContent className="sm:max-w-[425px]">
        <DialogHeader>
          <DialogTitle className="text-foreground">{t("dialog_rent_property")}</DialogTitle>
          <DialogDescription>{t("dialog_rent_subtitle")}</DialogDescription>
        </DialogHeader>

        <div className="grid gap-4 py-4">
          <div className="grid gap-2">
            <label className="text-sm font-medium text-foreground">{t("dialog_rent_price")}</label>
            <div className="relative">
              <DollarSign className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
              <Input
                type="number"
                className="pl-9 text-foreground"
                placeholder={t("dialog_rent_price_placeholder")}
                value={rentPrice}
                onChange={(e) => setRentPrice(e.target.value)}
                min="1"
              />
            </div>
          </div>

          <div className="grid gap-2">
            <label className="text-sm font-medium text-foreground">{t("dialog_rent_duration")}</label>
            <div className="relative">
              <Calendar className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
              <Input
                type="number"
                className="pl-9 text-foreground"
                placeholder={t("dialog_rent_duration_placeholder")}
                value={duration}
                onChange={(e) => setDuration(e.target.value)}
                min="1"
              />
            </div>
          </div>

          {price > 0 && (
            <div className="p-3 bg-primary/5 border border-primary/10 rounded-xl space-y-2">
              <div className="flex items-center justify-between text-sm">
                <span className="text-muted-foreground">{t("dialog_owner_tax")} (5%)</span>
                <span className="text-red-500">-${tax.toLocaleString()}</span>
              </div>
              <div className="flex items-center justify-between text-sm font-medium">
                <div className="flex items-center gap-1.5">
                  <TrendingUp className="w-3.5 h-3.5 text-green-500" />
                  <span>{t("dialog_net_earnings")}</span>
                </div>
                <span className="text-green-500">${netEarnings.toLocaleString()}</span>
              </div>
            </div>
          )}
        </div>

        <DialogFooter>
          <Button variant="outline" className="text-muted-foreground" onClick={() => setOpen(false)}>
            {t("ui_cancel")}
          </Button>
          <Button onClick={handleSubmit} disabled={price <= 0 || days <= 0}>
            {t("dialog_list_for_rent")}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}

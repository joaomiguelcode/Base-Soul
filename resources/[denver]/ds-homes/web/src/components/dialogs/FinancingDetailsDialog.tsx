import { useState, useEffect } from "react";
import { Button } from "@/components/ui/button";
import { CreditCard, DollarSign, Calendar, CheckCircle, Clock, TrendingDown } from "lucide-react";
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

interface FinancingData {
  financing_id: number;
  total_price: number;
  down_payment: number;
  financed_amount: number;
  interest_rate: number;
  total_installments: number;
  paid_installments: number;
  installment_value: number;
  next_payment_due: number;
  missed_payments: number;
  status: string;
  remaining_amount: number;
  early_payoff_amount?: number;
  early_payoff_discount?: number;
}

interface FinancingDetailsDialogProps {
  propertyName: string;
  onUpdate?: () => void;
}

export default function FinancingDetailsDialog({ propertyName, onUpdate }: FinancingDetailsDialogProps) {
  const { t } = useLocale();
  const [open, setOpen] = useState(false);
  const [data, setData] = useState<FinancingData | null>(null);
  const [loading, setLoading] = useState(false);

  const formatPrice = (value: number): string => {
    if (value >= 1000000) return `$${(value / 1000000).toFixed(1)}M`;
    if (value >= 1000) return `$${(value / 1000).toFixed(0)}MIL`;
    return `$${value}`;
  };

  const formatDate = (timestamp: number): string => {
    const date = new Date(timestamp * 1000);
    return date.toLocaleDateString("pt-BR", { day: "2-digit", month: "short", year: "numeric" });
  };

  const isOverdue = (timestamp: number): boolean => {
    return timestamp < Math.floor(Date.now() / 1000);
  };

  useEffect(() => {
    if (!open) return;
    setLoading(true);
    trigger<FinancingData>("homes:getFinancingDetails", { propertyName })
      .then((result) => {
        if (result && result.financing_id) {
          setData(result);
        }
      })
      .finally(() => setLoading(false));
  }, [open, propertyName]);

  const handlePayInstallment = async () => {
    if (!data) return;
    const result = await trigger("homes:payInstallment", { financingId: data.financing_id });
    if (result?.success) {
      toast.success(result.message);
      const updated = await trigger<FinancingData>("homes:getFinancingDetails", { propertyName });
      if (updated && updated.financing_id) setData(updated);
      onUpdate?.();
    } else {
      toast.error(result?.message);
    }
  };

  const handlePayOff = async () => {
    if (!data) return;
    const result = await trigger("homes:payOffFinancing", { financingId: data.financing_id });
    if (result?.success) {
      toast.success(result.message);
      setOpen(false);
      onUpdate?.();
    } else {
      toast.error(result?.message);
    }
  };

  const progress = data ? (data.paid_installments / data.total_installments) * 100 : 0;

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      <DialogTrigger asChild>
        <Button variant="outline" className="w-full h-11 rounded-xl">
          <CreditCard className="w-4 h-4 mr-2" />
          {t("dialog_financing_details")}
        </Button>
      </DialogTrigger>
      <DialogContent className="sm:max-w-[425px]">
        <DialogHeader>
          <DialogTitle className="text-foreground">{t("dialog_financing_details")}</DialogTitle>
          <DialogDescription>{propertyName}</DialogDescription>
        </DialogHeader>

        {loading ? (
          <div className="flex items-center justify-center h-32">
            <p className="text-sm text-muted-foreground">{t("ui_loading")}</p>
          </div>
        ) : data ? (
          <div className="space-y-4 py-2">
            <div className="space-y-2">
              <div className="flex items-center justify-between text-xs text-muted-foreground">
                <span>{t("dialog_installments_paid")}</span>
                <span className="font-medium text-foreground">
                  {data.paid_installments}/{data.total_installments}
                </span>
              </div>
              <div className="w-full h-2 bg-muted/30 rounded-full overflow-hidden">
                <div
                  className="h-full bg-primary rounded-full transition-all"
                  style={{ width: `${progress}%` }}
                />
              </div>
            </div>

            <div className="grid grid-cols-2 gap-3">
              <div className="p-3 bg-muted/20 rounded-xl">
                <div className="flex items-center gap-1.5 mb-1">
                  <DollarSign className="w-3.5 h-3.5 text-primary" />
                  <span className="text-[10px] text-muted-foreground">{t("dialog_installment_value")}</span>
                </div>
                <span className="text-sm font-semibold">{formatPrice(data.installment_value)}</span>
              </div>
              <div className="p-3 bg-muted/20 rounded-xl">
                <div className="flex items-center gap-1.5 mb-1">
                  <TrendingDown className="w-3.5 h-3.5 text-primary" />
                  <span className="text-[10px] text-muted-foreground">{t("dialog_remaining_amount")}</span>
                </div>
                <span className="text-sm font-semibold">{formatPrice(data.remaining_amount)}</span>
              </div>
            </div>

            {data.next_payment_due && data.status === "active" && (
              <div
                className={`flex items-center gap-2 p-3 rounded-xl ${
                  isOverdue(data.next_payment_due)
                    ? "bg-red-500/10 border border-red-500/20"
                    : "bg-muted/20"
                }`}
              >
                <Clock
                  className={`w-4 h-4 ${isOverdue(data.next_payment_due) ? "text-red-500" : "text-primary"}`}
                />
                <div className="flex-1">
                  <span className="text-[10px] text-muted-foreground block">{t("dialog_next_due")}</span>
                  <span
                    className={`text-sm font-semibold ${
                      isOverdue(data.next_payment_due) ? "text-red-500" : ""
                    }`}
                  >
                    {formatDate(data.next_payment_due)}
                  </span>
                </div>
              </div>
            )}

            <div className="flex gap-2">
              {data.status === "active" && (
                <Button
                  onClick={handlePayInstallment}
                  className="flex-1 h-10 rounded-xl text-xs"
                  variant={data.next_payment_due && isOverdue(data.next_payment_due) ? "destructive" : "default"}
                >
                  <CreditCard className="w-3.5 h-3.5 mr-1.5" />
                  {t("dialog_pay_installment")}
                </Button>
              )}
              {data.status === "active" && data.paid_installments < data.total_installments && (
                <Button
                  onClick={handlePayOff}
                  className="flex-1 h-10 rounded-xl text-xs"
                  variant="outline"
                >
                  <CheckCircle className="w-3.5 h-3.5 mr-1.5" />
                  {t("dialog_pay_off_early")}
                </Button>
              )}
            </div>

            {data.early_payoff_discount && data.early_payoff_discount > 0 && (
              <p className="text-[10px] text-center text-green-500">
                {t("dialog_early_discount")}: {formatPrice(data.early_payoff_discount)}
              </p>
            )}
          </div>
        ) : null}

        <DialogFooter>
          <Button variant="outline" className="w-full text-muted-foreground" onClick={() => setOpen(false)}>
            {t("ui_close")}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}

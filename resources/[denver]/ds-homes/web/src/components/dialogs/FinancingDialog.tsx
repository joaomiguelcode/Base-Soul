import { useState, useEffect } from "react";
import { Button } from "@/components/ui/button";
import { CreditCard, DollarSign, Percent, Calculator, CheckCircle2 } from "lucide-react";
import { trigger } from "@/utils/emit";
import { toast } from "sonner";
import { useLocale } from "../../providers/LocaleProvider";
import {
  MorphingDialog,
  MorphingDialogTrigger,
  MorphingDialogContent,
  MorphingDialogClose,
  MorphingDialogDescription,
} from "@/components/ui/morphing-dialog";

interface SimulationData {
  downPayment: number;
  financedAmount: number;
  installmentValue: number;
  totalWithInterest: number;
  interestRate: number;
  totalInstallments: number;
}

interface FinancingDialogProps {
  propertyName: string;
  propertyPrice: number;
  formatPrice: (value: number) => string;
}

export default function FinancingDialog({ propertyName, propertyPrice, formatPrice }: FinancingDialogProps) {
  const { t } = useLocale();
  const [installments, setInstallments] = useState(6);
  const [simulation, setSimulation] = useState<SimulationData | null>(null);
  const [loading, setLoading] = useState(false);

  const installmentOptions = [3, 4, 5, 6, 7, 8, 9, 10, 11, 12];

  useEffect(() => {
    const fetchSimulation = async () => {
      setLoading(true);
      const result = await trigger<SimulationData>("homes:getFinancingSimulation", {
        propertyName,
        installments,
      });
      if (result && result.downPayment !== undefined) {
        setSimulation(result);
      }
      setLoading(false);
    };

    fetchSimulation();
  }, [installments, propertyName]);

  const handleConfirm = async () => {
    const result = await trigger("homes:purchaseWithFinancing", {
      propertyName,
      installments,
    });

    if (result?.success) {
      toast.success(result.message);
    } else {
      toast.error(result?.message);
    }
  };

  return (
    <MorphingDialog
      containerId="ios-phone-container"
      transition={{ type: "spring", bounce: 0.1, duration: 0.3 }}
    >
      <MorphingDialogTrigger className="flex flex-1">
        <Button variant="outline" className="flex-1 h-12 rounded-xl font-semibold border-2">
          <CreditCard className="w-4 h-4 mr-2" />
          {t("dialog_financing_title")}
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
            <div className="pr-8">
              <h2 className="text-lg font-bold">{t("dialog_financing_title")}</h2>
              <p className="text-[11px] text-muted-foreground">{t("dialog_financing_subtitle")}</p>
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
                {t("dialog_installments")}
              </h3>
              <div className="grid grid-cols-5 gap-2">
                {installmentOptions.map((opt) => (
                  <button
                    key={opt}
                    onClick={() => setInstallments(opt)}
                    className={`py-2 text-xs font-medium rounded-lg transition-all ${
                      installments === opt
                        ? "bg-primary text-primary-foreground shadow-sm"
                        : "bg-muted/30 text-muted-foreground hover:bg-muted/50"
                    }`}
                  >
                    {opt}x
                  </button>
                ))}
              </div>
            </div>

            {loading ? (
              <div className="flex items-center justify-center h-32">
                <p className="text-sm text-muted-foreground">{t("dialog_simulating")}</p>
              </div>
            ) : simulation ? (
              <div className="space-y-2.5">
                <h3 className="text-[11px] font-semibold text-muted-foreground uppercase tracking-wide">
                  {t("dialog_costs_section")}
                </h3>
                <div className="bg-muted/30 rounded-xl p-4 space-y-3">
                  <div className="flex items-center justify-between">
                    <div className="flex items-center gap-2">
                      <DollarSign className="w-4 h-4 text-primary" />
                      <span className="text-xs">{t("dialog_down_payment")}</span>
                    </div>
                    <span className="font-semibold text-sm">{formatPrice(simulation.downPayment)}</span>
                  </div>
                  <div className="flex items-center justify-between">
                    <div className="flex items-center gap-2">
                      <Calculator className="w-4 h-4 text-primary" />
                      <span className="text-xs">{t("dialog_installment_value")}</span>
                    </div>
                    <span className="font-semibold text-sm">
                      {installments}x {formatPrice(simulation.installmentValue)}
                    </span>
                  </div>
                  <div className="flex items-center justify-between">
                    <div className="flex items-center gap-2">
                      <Percent className="w-4 h-4 text-primary" />
                      <span className="text-xs">{t("dialog_interest_rate")}</span>
                    </div>
                    <span className="font-semibold text-sm">{(simulation.interestRate * 100).toFixed(0)}%</span>
                  </div>
                  <div className="pt-2.5 mt-2.5 border-t border-border/50">
                    <div className="flex items-center justify-between">
                      <span className="text-xs font-medium">{t("dialog_total_with_interest")}</span>
                      <span className="text-lg font-bold text-primary">
                        {formatPrice(simulation.totalWithInterest)}
                      </span>
                    </div>
                  </div>
                </div>
              </div>
            ) : null}

            <div className="bg-primary/5 border border-primary/20 rounded-xl p-3.5">
              <div className="flex gap-2.5">
                <CheckCircle2 className="w-4 h-4 text-primary flex-shrink-0 mt-0.5" />
                <div className="text-[10px] text-muted-foreground leading-relaxed">
                  {t("dialog_financing_terms")}
                </div>
              </div>
            </div>
          </MorphingDialogDescription>

          <div className="px-5 pb-5 pt-4 border-t border-border bg-muted/20">
            <div className="flex gap-3">
              <MorphingDialogClose asChild>
                <Button variant="outline" className="flex-1 h-11 rounded-xl font-semibold border-2 text-sm">
                  {t("ui_cancel")}
                </Button>
              </MorphingDialogClose>
              <Button
                onClick={handleConfirm}
                className="flex-1 h-11 rounded-xl font-semibold bg-primary text-sm"
                disabled={!simulation}
              >
                <CheckCircle2 className="w-5 h-5" />
              </Button>
            </div>
          </div>
        </div>
      </MorphingDialogContent>
    </MorphingDialog>
  );
}

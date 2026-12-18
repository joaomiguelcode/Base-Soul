import { Button } from "@/components/ui/button";
import {
  MorphingDialog,
  MorphingDialogTrigger,
  MorphingDialogContent,
  MorphingDialogClose,
} from "@/components/ui/morphing-dialog";
import { Eye } from "lucide-react";
import { useLocale } from "../../providers/LocaleProvider";

interface VisitDialogProps {
  onConfirm: () => void;
}

export default function VisitDialog({ onConfirm }: VisitDialogProps) {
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
        <Button
          variant="outline"
          className="flex-1 h-12 rounded-xl font-semibold border-2"
        >
          {t('dialog_visit_button')}
        </Button>
      </MorphingDialogTrigger>

      <MorphingDialogContent className="relative w-[99%] overflow-hidden bg-background rounded-3xl shadow-2xl">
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
              <div>
                <h2 className="text-lg font-bold">{t('dialog_visit_title')}</h2>
                <p className="text-[.6875rem] text-muted-foreground">{t('dialog_visit_subtitle')}</p>
              </div>
            </div>
          </div>

          <div className="px-1 pb-5 pt-4 bg-muted/20">
            <div className="flex gap-3 px-1">
              <MorphingDialogClose asChild>
                <Button
                  variant="outline"
                  className="flex-1 h-11 rounded-xl font-semibold border-2 text-sm"
                >
                  {t('ui_cancel')}
                </Button>
              </MorphingDialogClose>
              <Button
                onClick={onConfirm}
                className="flex-1 h-11 rounded-xl font-semibold bg-primary text-sm"
              >
                {t('dialog_confirm_visit')}
              </Button>
            </div>
          </div>
        </div>
      </MorphingDialogContent>
    </MorphingDialog>
  );
}

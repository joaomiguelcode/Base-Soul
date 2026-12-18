import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import {
  MorphingDialog,
  MorphingDialogTrigger,
  MorphingDialogContent,
  MorphingDialogClose,
} from "@/components/ui/morphing-dialog";
import { UserPlus, X } from "lucide-react";
import { useState } from "react";
import { trigger } from "@/utils/emit";
import { toast } from "sonner";
import { useLocale } from "../../providers/LocaleProvider";

interface AddResidentDialogProps {
  propertyName?: string;
  onSuccess?: () => void;
}

function AddResidentDialogContent({ propertyName, onSuccess }: AddResidentDialogProps) {
  const { t } = useLocale();
  const [residentId, setResidentId] = useState("");
  const [isSubmitting, setIsSubmitting] = useState(false);

  const handleAddResident = async () => {
    if (!residentId || residentId.trim() === "") {
      toast.error(t('dialog_invalid_id'));
      return;
    }

    setIsSubmitting(true);

    const result = await trigger("homes:addResident", { residentId: parseInt(residentId), propertyName }, { success: true, message: t('dialog_resident_added') });

    setIsSubmitting(false);

    if (result?.success) {
      toast.success(result.message || t('dialog_resident_added'));
      setResidentId("");
      if (onSuccess) onSuccess();
    } else {
      toast.error(result?.message || t('dialog_error_add_resident'));
    }
  };

  return (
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

          <h2 className="text-xl font-bold">{t('dialog_add_resident_title')}</h2>
          <p className="text-sm text-muted-foreground mt-1">
            {t('dialog_add_resident_subtitle')}
          </p>
        </div>

        <div className="px-5 py-6 space-y-4">
          <div className="space-y-2">
            <label className="text-sm font-medium">{t('dialog_player_id_label')}</label>
            <Input
              type="number"
              placeholder={t('dialog_player_id_placeholder')}
              value={residentId}
              onChange={(e) => setResidentId(e.target.value)}
              className="h-12 text-base"
              disabled={isSubmitting}
            />
            <p className="text-xs text-muted-foreground">
              {t('dialog_player_online_hint')}
            </p>
          </div>

          <div className="flex gap-2 pt-2">
            <MorphingDialogClose className="flex-1">
              <Button
                variant="outline"
                className="w-full h-11 rounded-xl"
                disabled={isSubmitting}
              >
                {t('ui_cancel')}
              </Button>
            </MorphingDialogClose>
            <Button
              onClick={handleAddResident}
              className="flex-1 h-11 rounded-xl"
              disabled={isSubmitting || !residentId}
            >
              {isSubmitting ? t('dialog_adding_resident') : t('dialog_add_resident_button')}
            </Button>
          </div>
        </div>
      </div>
    </MorphingDialogContent>
  );
}

export default function AddResidentDialog({ propertyName, onSuccess }: AddResidentDialogProps) {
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
          <UserPlus className="w-4 h-4" />
          {t('dialog_add_resident_title')}
        </Button>
      </MorphingDialogTrigger>

      <AddResidentDialogContent propertyName={propertyName} onSuccess={onSuccess} />
    </MorphingDialog>
  );
}

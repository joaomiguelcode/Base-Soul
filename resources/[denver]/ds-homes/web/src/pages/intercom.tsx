import { useState } from "react";
import { useNavigate, useLocation } from "react-router-dom";
import { Phone, X, ArrowLeft } from "lucide-react";
import { Button } from "@/components/ui/button";
import { trigger } from "@/utils/emit";
import { toast } from "sonner";
import { TextMorph } from "@/components/ui/text-morph";
import { useLocale } from "../providers/LocaleProvider";

export default function Intercom() {
  const { t } = useLocale();
  const [intercomNumber, setIntercomNumber] = useState("");
  const [isRequesting, setIsRequesting] = useState(false);
  const navigate = useNavigate();
  const location = useLocation();
  const buildingName = (location.state as any)?.buildingName || "";

  const handleNumberClick = (num: string) => {
    if (intercomNumber.length < 3) {
      setIntercomNumber(intercomNumber + num);
    }
  };

  const handleBackspace = () => {
    setIntercomNumber(intercomNumber.slice(0, -1));
  };

  const handleCall = async () => {
    if (intercomNumber.length === 0) {
      toast.error(t('ui_enter_intercom_number'));
      return;
    }

    setIsRequesting(true);

    trigger("homes:requestApartmentEntry", {
      intercomNumber: parseInt(intercomNumber),
      buildingName: buildingName,
    });

    setIsRequesting(false);
  };

  const handleClose = () => {
    trigger("close", undefined);
  };

  const numberButtons = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"];

  return (
    <div className="flex-1 flex flex-col bg-background">
      <div className="px-5 pt-6 pb-4 border-b border-border">
        <div className="flex items-center justify-between mb-4">
          <Button
            variant="ghost"
            size="icon"
            onClick={handleClose}
            className="w-9 h-9"
          >
            <ArrowLeft className="w-5 h-5" />
          </Button>
          <h1 className="text-xl font-semibold">{t('ui_intercom_title')}</h1>
          <div className="w-9" />
        </div>
      </div>

      <div className="flex-1 flex flex-col justify-between p-6 overflow-y-auto scrollbar-hide">
        <div className="space-y-6">
          <div className="flex flex-col items-center space-y-4">
            <div className="w-full h-20 bg-muted/30 border-2 border-border rounded-xl flex items-center justify-center">
              {intercomNumber || "000"}
            </div>
            <p className="text-xs text-muted-foreground text-center">
              {t('ui_enter_apartment_number')}
            </p>
          </div>

          <div className="grid grid-cols-3 gap-3">
            {numberButtons.map((num) => (
              <Button
                key={num}
                onClick={() => handleNumberClick(num)}
                variant="outline"
                className="h-8 text-xl font-semibold hover:bg-primary/10 transition-colors"
              >
                {num}
              </Button>
            ))}
            <Button
              onClick={handleBackspace}
              variant="outline"
              className="h-8 text-lg font-semibold hover:bg-destructive/10 transition-colors col-start-3"
            >
              <X className="w-6 h-6" />
            </Button>
          </div>
        </div>

        <div className="space-y-3 mt-6">
          <Button
            onClick={handleCall}
            disabled={isRequesting || intercomNumber.length === 0}
            className="w-full h-12 rounded-xl font-semibold bg-primary text-base"
          >
            <Phone className="w-5 h-5 mr-2" />
            {isRequesting ? t('ui_calling') : t('ui_call')}
          </Button>
        </div>
      </div>
    </div>
  );
}

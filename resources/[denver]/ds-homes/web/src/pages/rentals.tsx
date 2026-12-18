import { useState } from "react";
import { Home, ChevronLeft, Key, Calendar, DollarSign, Clock, User, Hash, MapPin } from "lucide-react";
import { Button } from "@/components/ui/button";
import { emit, trigger } from "@/utils/emit";
import { toast } from "sonner";
import { useNavigate } from "react-router-dom";
import { useLocale } from "../providers/LocaleProvider";
import { motion } from "framer-motion";
import { useQueryClient } from "@tanstack/react-query";
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
} from "@/components/ui/dialog";

interface AvailableRentalItem {
  id: number;
  homeName: string;
  buildingName?: string;
  ownerId: number;
  ownerName: string;
  rentPrice: number;
  durationDays: number;
  image?: string;
}

interface AvailableRentalsResponse {
  items: AvailableRentalItem[];
  total: number;
  page: number;
  pages: number;
}

interface MyRentalItem {
  rentalId: number;
  homeName: string;
  rentPrice: number;
  durationDays: number;
  nextPaymentDue: number | null;
  status: string;
  role: "owner" | "tenant";
  tenantId?: number;
  tenantName?: string;
  ownerId?: number;
  ownerName?: string;
  missedPayments: number;
}

interface MyRentalsResponse {
  asOwner: MyRentalItem[];
  asTenant: MyRentalItem[];
}

export default function Rentals() {
  const { t } = useLocale();
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const [tab, setTab] = useState<"available" | "my">("available");
  const [confirmDialog, setConfirmDialog] = useState<{ open: boolean; rental: AvailableRentalItem | null }>({
    open: false,
    rental: null,
  });

  const { data: rentalsData, isLoading: loadingAvailable } = emit<AvailableRentalsResponse>(
    "homes:getAvailableRentals",
    { page: 1, limit: 50 },
    { items: [], total: 0, page: 1, pages: 0 },
    { enabled: tab === "available" }
  );

  const { data: myRentalsData, isLoading: loadingMy } = emit<MyRentalsResponse>(
    "homes:getMyRentals",
    undefined,
    { asOwner: [], asTenant: [] },
    { enabled: tab === "my" }
  );

  const availableItems = rentalsData?.items || [];
  const myItems = [...(myRentalsData?.asOwner || []), ...(myRentalsData?.asTenant || [])];

  const formatPrice = (value: number): string => {
    if (value >= 1000000) return `$${(value / 1000000).toFixed(1)}M`;
    if (value >= 1000) return `$${(value / 1000).toFixed(0)}MIL`;
    return `$${value}`;
  };

  const formatDate = (timestamp: number): string => {
    const date = new Date(timestamp * 1000);
    return date.toLocaleDateString("pt-BR", { day: "2-digit", month: "short" });
  };

  const isOverdue = (timestamp: number | null): boolean => {
    if (!timestamp) return false;
    return timestamp < Math.floor(Date.now() / 1000);
  };

  const handleRent = async () => {
    if (!confirmDialog.rental) return;
    const result = await trigger("homes:rentProperty", { rentalId: confirmDialog.rental.id });
    if (result?.success) {
      toast.success(result.message);
      queryClient.invalidateQueries({ queryKey: ["homes:getAvailableRentals"] });
      queryClient.invalidateQueries({ queryKey: ["homes:getMyRentals"] });
    } else {
      toast.error(result?.message);
    }
    setConfirmDialog({ open: false, rental: null });
  };

  const handlePayRent = async (rentalId: number) => {
    const result = await trigger("homes:payRent", { rentalId });
    if (result?.success) {
      toast.success(result.message);
      queryClient.invalidateQueries({ queryKey: ["homes:getMyRentals"] });
    } else {
      toast.error(result?.message);
    }
  };

  const handleCancelListing = async (rentalId: number) => {
    const result = await trigger("homes:cancelRentalListing", { rentalId });
    if (result?.success) {
      toast.success(result.message);
      queryClient.invalidateQueries({ queryKey: ["homes:getMyRentals"] });
      queryClient.invalidateQueries({ queryKey: ["homes:getAvailableRentals"] });
    } else {
      toast.error(result?.message);
    }
  };

  const handleEndContract = async (propertyName: string) => {
    const result = await trigger("homes:endRental", { propertyName });
    if (result?.success) {
      toast.success(result.message);
      queryClient.invalidateQueries({ queryKey: ["homes:getMyRentals"] });
    } else {
      toast.error(result?.message);
    }
  };

  const isLoading = tab === "available" ? loadingAvailable : loadingMy;

  return (
    <div className="flex-1 flex flex-col bg-background">
      <div className="px-5 pt-6 pb-4">
        <div className="flex items-center gap-3 mb-4">
          <button
            onClick={() => navigate("/")}
            className="w-8 h-8 rounded-full bg-muted/50 flex items-center justify-center"
          >
            <ChevronLeft className="w-4 h-4" />
          </button>
          <div>
            <h1 className="text-xl font-semibold tracking-tight">{t("ui_rentals_title")}</h1>
            <p className="text-xs text-muted-foreground">{t("ui_rentals_subtitle")}</p>
          </div>
        </div>

        <div className="flex bg-muted/30 rounded-xl p-1 gap-1">
          <button
            onClick={() => setTab("available")}
            className={`flex-1 py-2 text-xs font-medium rounded-lg transition-all ${
              tab === "available" ? "bg-background shadow-sm text-foreground" : "text-muted-foreground"
            }`}
          >
            {t("ui_tab_available")}
          </button>
          <button
            onClick={() => setTab("my")}
            className={`flex-1 py-2 text-xs font-medium rounded-lg transition-all ${
              tab === "my" ? "bg-background shadow-sm text-foreground" : "text-muted-foreground"
            }`}
          >
            {t("ui_tab_my_rentals")}
          </button>
        </div>
      </div>

      <div className="h-px bg-border" />

      <div className="flex-1 overflow-y-auto scrollbar-hide px-5 py-4">
        {isLoading ? (
          <div className="flex items-center justify-center h-40">
            <p className="text-sm text-muted-foreground">{t("ui_loading_rentals")}</p>
          </div>
        ) : tab === "available" ? (
          availableItems.length > 0 ? (
            <div className="space-y-3">
              {availableItems.map((rental, index) => (
                <motion.div
                  key={rental.id}
                  initial={{ opacity: 0, y: 10 }}
                  animate={{ opacity: 1, y: 0 }}
                  transition={{ delay: index * 0.05 }}
                  className="p-4 bg-muted/20 rounded-xl hover:bg-muted/30 transition-all"
                >
                  <div className="flex items-start justify-between mb-2">
                    <div className="flex-1 min-w-0">
                      <h3 className="font-semibold text-sm line-clamp-1">{rental.homeName}</h3>
                      {rental.buildingName && (
                        <div className="flex items-center gap-1 text-xs text-muted-foreground mt-0.5">
                          <MapPin className="w-3 h-3 flex-shrink-0" />
                          <span className="line-clamp-1">{rental.buildingName}</span>
                        </div>
                      )}
                    </div>
                    <div className="text-right ml-3 flex-shrink-0">
                      <span className="text-sm font-bold text-primary">{formatPrice(rental.rentPrice)}</span>
                      <span className="text-[10px] text-muted-foreground block">{t("ui_rent_per_period")}</span>
                    </div>
                  </div>

                  <div className="p-2.5 bg-muted/20 rounded-lg mb-3">
                    <div className="flex items-center justify-between">
                      <div className="flex items-center gap-2">
                        <div className="w-7 h-7 rounded-full bg-primary/10 flex items-center justify-center">
                          <User className="w-3.5 h-3.5 text-primary" />
                        </div>
                        <div>
                          <p className="text-xs font-medium leading-tight">{rental.ownerName}</p>
                          <div className="flex items-center gap-1 text-[10px] text-muted-foreground">
                            <Hash className="w-2.5 h-2.5" />
                            <span>{rental.ownerId}</span>
                          </div>
                        </div>
                      </div>
                      <div className="flex items-center gap-1 text-xs text-muted-foreground">
                        <Calendar className="w-3 h-3" />
                        <span>{rental.durationDays} {t("ui_days_label")}</span>
                      </div>
                    </div>
                  </div>

                  <Button
                    onClick={() => setConfirmDialog({ open: true, rental })}
                    className="w-full h-9 rounded-xl text-xs"
                    size="sm"
                  >
                    <Key className="w-3.5 h-3.5 mr-1.5" />
                    {t("ui_rent_button")}
                  </Button>
                </motion.div>
              ))}
            </div>
          ) : (
            <div className="flex flex-col items-center justify-center h-64 text-center">
              <div className="w-16 h-16 rounded-full bg-muted/30 flex items-center justify-center mb-3">
                <Home className="w-7 h-7 text-muted-foreground" />
              </div>
              <h3 className="font-semibold text-base mb-1">{t("ui_no_rentals")}</h3>
              <p className="text-sm text-muted-foreground max-w-[200px]">{t("ui_no_rentals_hint")}</p>
            </div>
          )
        ) : myItems.length > 0 ? (
          <div className="space-y-3">
            {myItems.map((rental, index) => (
              <motion.div
                key={`${rental.role}-${rental.rentalId}`}
                initial={{ opacity: 0, y: 10 }}
                animate={{ opacity: 1, y: 0 }}
                transition={{ delay: index * 0.05 }}
                className="p-4 bg-muted/20 rounded-xl"
              >
                <div className="flex items-start justify-between mb-2">
                  <div className="flex-1 min-w-0">
                    <h3 className="font-semibold text-sm line-clamp-1">{rental.homeName}</h3>
                    <div className="flex items-center gap-2 mt-1">
                      <span
                        className={`text-[10px] font-medium px-2 py-0.5 rounded-full ${
                          rental.role === "owner"
                            ? "bg-blue-500/10 text-blue-500"
                            : "bg-green-500/10 text-green-500"
                        }`}
                      >
                        {rental.role === "owner" ? t("ui_as_owner") : t("ui_as_tenant")}
                      </span>
                      <span
                        className={`text-[10px] font-medium px-2 py-0.5 rounded-full ${
                          rental.status === "active"
                            ? "bg-green-500/10 text-green-500"
                            : "bg-yellow-500/10 text-yellow-500"
                        }`}
                      >
                        {rental.status === "active" ? t("ui_rent_status_active") : t("ui_rent_status_available")}
                      </span>
                    </div>
                  </div>
                  <span className="text-sm font-bold text-primary">{formatPrice(rental.rentPrice)}</span>
                </div>

                {rental.nextPaymentDue && rental.status === "active" && (
                  <div
                    className={`flex items-center gap-1.5 text-xs mb-3 ${
                      isOverdue(rental.nextPaymentDue) ? "text-red-500" : "text-muted-foreground"
                    }`}
                  >
                    <Clock className="w-3 h-3" />
                    <span>
                      {t("ui_next_payment")}: {formatDate(rental.nextPaymentDue)}
                      {isOverdue(rental.nextPaymentDue) && ` - ${t("ui_overdue_label")}`}
                    </span>
                  </div>
                )}

                {rental.tenantName && rental.role === "owner" && (
                  <div className="flex items-center gap-2 text-xs text-muted-foreground mb-3 p-2 bg-muted/20 rounded-lg">
                    <User className="w-3 h-3" />
                    <span>{t("ui_as_tenant")}: {rental.tenantName}</span>
                    {rental.tenantId && (
                      <>
                        <Hash className="w-2.5 h-2.5 ml-1" />
                        <span>{rental.tenantId}</span>
                      </>
                    )}
                  </div>
                )}

                {rental.ownerName && rental.role === "tenant" && (
                  <div className="flex items-center gap-2 text-xs text-muted-foreground mb-3 p-2 bg-muted/20 rounded-lg">
                    <User className="w-3 h-3" />
                    <span>{t("ui_as_owner")}: {rental.ownerName}</span>
                    {rental.ownerId && (
                      <>
                        <Hash className="w-2.5 h-2.5 ml-1" />
                        <span>{rental.ownerId}</span>
                      </>
                    )}
                  </div>
                )}

                <div className="flex gap-2">
                  {rental.role === "tenant" && rental.status === "active" && (
                    <Button
                      onClick={() => handlePayRent(rental.rentalId)}
                      className="flex-1 h-9 rounded-xl text-xs"
                      size="sm"
                      variant={isOverdue(rental.nextPaymentDue) ? "destructive" : "default"}
                    >
                      <DollarSign className="w-3.5 h-3.5 mr-1" />
                      {t("ui_pay_rent")}
                    </Button>
                  )}
                  {rental.role === "owner" && rental.status === "available" && (
                    <Button
                      onClick={() => handleCancelListing(rental.rentalId)}
                      className="flex-1 h-9 rounded-xl text-xs"
                      size="sm"
                      variant="outline"
                    >
                      {t("ui_cancel_listing")}
                    </Button>
                  )}
                  {rental.role === "owner" && rental.status === "active" && (
                    <Button
                      onClick={() => handleEndContract(rental.homeName)}
                      className="flex-1 h-9 rounded-xl text-xs"
                      size="sm"
                      variant="destructive"
                    >
                      {t("ui_end_contract")}
                    </Button>
                  )}
                </div>
              </motion.div>
            ))}
          </div>
        ) : (
          <div className="flex flex-col items-center justify-center h-64 text-center">
            <div className="w-16 h-16 rounded-full bg-muted/30 flex items-center justify-center mb-3">
              <Key className="w-7 h-7 text-muted-foreground" />
            </div>
            <h3 className="font-semibold text-base mb-1">{t("ui_no_my_rentals")}</h3>
            <p className="text-sm text-muted-foreground max-w-[200px]">{t("ui_no_my_rentals_hint")}</p>
          </div>
        )}
      </div>

      <Dialog open={confirmDialog.open} onOpenChange={(open) => setConfirmDialog({ open, rental: open ? confirmDialog.rental : null })}>
        <DialogContent className="sm:max-w-[425px]">
          <DialogHeader>
            <DialogTitle className="text-foreground">{t("ui_confirm_rent")}</DialogTitle>
            <DialogDescription>{t("ui_confirm_rent_desc")}</DialogDescription>
          </DialogHeader>
          {confirmDialog.rental && (
            <div className="py-4 space-y-3">
              <div className="p-3 bg-muted/20 rounded-xl space-y-2.5">
                <div className="flex justify-between text-sm">
                  <span className="text-muted-foreground">{confirmDialog.rental.homeName}</span>
                  <span className="font-semibold text-primary">{formatPrice(confirmDialog.rental.rentPrice)}</span>
                </div>
                <div className="flex justify-between text-sm">
                  <span className="text-muted-foreground">{t("ui_duration_label")}</span>
                  <span>{confirmDialog.rental.durationDays} {t("ui_days_label")}</span>
                </div>
              </div>
              <div className="flex items-center gap-2 p-3 bg-muted/10 rounded-xl">
                <User className="w-4 h-4 text-primary" />
                <div>
                  <p className="text-xs font-medium">{confirmDialog.rental.ownerName}</p>
                  <p className="text-[10px] text-muted-foreground flex items-center gap-0.5">
                    <Hash className="w-2.5 h-2.5" />
                    {confirmDialog.rental.ownerId}
                  </p>
                </div>
              </div>
            </div>
          )}
          <DialogFooter>
            <Button variant="outline" className="text-muted-foreground" onClick={() => setConfirmDialog({ open: false, rental: null })}>
              {t("ui_cancel")}
            </Button>
            <Button onClick={handleRent}>{t("ui_confirm")}</Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}

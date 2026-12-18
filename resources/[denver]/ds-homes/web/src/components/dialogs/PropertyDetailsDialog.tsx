import { Button } from "@/components/ui/button";
import {
  MorphingDialog,
  MorphingDialogTrigger,
  MorphingDialogContent,
  MorphingDialogClose,
} from "@/components/ui/morphing-dialog";
import { MapPin, Bed, Bath, Package, Calendar, CreditCard, X, Users, TrendingUp, Car, Home as HomeIcon, Key } from "lucide-react";
import SellToPlayerDialog from "./SellToPlayerDialog";
import SellToGovDialog from "./SellToGovDialog";
import UpgradeInteriorDialog from "./UpgradeInteriorDialog";
import RentPropertyDialog from "./RentPropertyDialog";
import FinancingDetailsDialog from "./FinancingDetailsDialog";
import { trigger } from "@/utils/emit";
import { toast } from "sonner";
import { useNavigate } from "react-router-dom";
import { useState, useEffect } from "react";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { useLocale } from "../../providers/LocaleProvider";

interface PropertyDetailsDialogProps {
  property: {
    id: number;
    slogan: string;
    name: string;
    price: number;
    bedrooms: number;
    bathrooms: number;
    storage: number;
    image: string;
    purchaseDate: string;
    iptuValue?: number;
    iptuExpiration?: number;
    needsIptu?: boolean;
    isOwner?: boolean;
    realName?: string;
    hasGarage?: boolean;
    garageEnabled?: boolean;
    garagePrice?: number;
    currentInterior?: string;
    is_rented?: boolean;
    is_financed?: boolean;
  };
  onUpdate?: () => void;
  children: React.ReactNode;
}

export default function PropertyDetailsDialog({
  property,
  onUpdate,
  children,
}: PropertyDetailsDialogProps) {
  const navigate = useNavigate();
  const { t } = useLocale();
  const [upgradeDialogOpen, setUpgradeDialogOpen] = useState(false);
  const [upgradeAmount, setUpgradeAmount] = useState("");
  const [upgradeInfo, setUpgradeInfo] = useState<{
    currentUpgrade: number;
    upgradePrice: number;
    maxUpgrade: number;
    minUpgrade: number;
  }>({ currentUpgrade: 0, upgradePrice: 1500, maxUpgrade: 500, minUpgrade: 10 });

  useEffect(() => {
    trigger<any>("homes:getChestUpgradeInfo", {})
      .then((data) => {
        if (data && data.success) {
          setUpgradeInfo({
            currentUpgrade: data.currentUpgrade || 0,
            upgradePrice: data.upgradePrice || 1500,
            maxUpgrade: data.maxUpgrade || 500,
            minUpgrade: data.minUpgrade || 10,
          });
        }
      })
      .catch(() => { });
  }, []);

  const formatPrice = (value: number): string => {
    if (value >= 1000000) {
      return `$${(value / 1000000).toFixed(1)}M`;
    } else if (value >= 1000) {
      return `$${(value / 1000).toFixed(0)}MIL`;
    }
    return `$${value}`;
  };

  const formatDate = (timestamp: number): string => {
    const date = new Date(timestamp * 1000);
    return date.toLocaleDateString('pt-BR', { day: '2-digit', month: 'short', year: 'numeric' });
  };

  const isIptuOverdue = (): boolean => {
    if (!property.iptuExpiration) return false;
    return property.iptuExpiration < Math.floor(Date.now() / 1000);
  };

  const handlePayIptu = async () => {
    const result = await trigger("homes:payIptu", { propertyName: property.name });

    if (result?.success) {
      toast.success(result.message || t('dialog_iptu_paid'));
      if (onUpdate) onUpdate();
    } else {
      toast.error(result?.message || t('dialog_error_pay_iptu'));
    }
  };

  const handleSellToPlayer = (playerId: string, sellPrice: string) => {
    console.log("Vendendo para jogador:", { playerId, sellPrice, propertyId: property.id });
  };

  const handleSellToGov = () => {
    console.log("Vendendo para prefeitura:", { propertyId: property.id });
  };

  const handleUpgradeChest = async () => {
    const amount = parseInt(upgradeAmount);
    if (isNaN(amount) || amount <= 0) {
      toast.error(t('dialog_quantity_invalid'));
      return;
    }

    try {
      const result = await trigger<any>("homes:upgradeChestStorage", {
        upgradeAmount: amount,
      });
      if (result && result.success) {
        toast.success(result.message);
        setUpgradeDialogOpen(false);
        setUpgradeAmount("");
        const updatedInfo = await trigger<any>("homes:getChestUpgradeInfo", {});
        if (updatedInfo && updatedInfo.success) {
          setUpgradeInfo({
            currentUpgrade: updatedInfo.currentUpgrade || 0,
            upgradePrice: updatedInfo.upgradePrice || 1500,
            maxUpgrade: updatedInfo.maxUpgrade || 500,
            minUpgrade: updatedInfo.minUpgrade || 10,
          });
        }
        if (onUpdate) onUpdate();
      } else {
        toast.error(result?.message || t('dialog_error_upgrade'));
      }
    } catch (error) {
      toast.error(t('dialog_error_upgrade'));
    }
  };

  const handlePurchaseGarage = async () => {
    const result = await trigger("homes:purchaseGarage", { propertyId: property.id });

    if (result?.success) {
      toast.success(result.message || t('dialog_garage_purchased'));
      if (onUpdate) onUpdate();
    } else {
      toast.error(result?.message || t('dialog_error_buy_garage'));
    }
  };

  const handleEditGarage = async () => {
    const result = await trigger("homes:editGaragePosition", { propertyId: property.id });

    if (result?.success) {
      toast.success(result.message || t('dialog_edit_garage_position'));
    } else {
      toast.error(result?.message || t('dialog_error_edit_garage'));
    }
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
      <MorphingDialogTrigger>
        {children}
      </MorphingDialogTrigger>

      <MorphingDialogContent className="relative w-[92%] overflow-hidden bg-background rounded-3xl shadow-2xl">
        <div className="flex flex-col h-[550px]">
          <div className="relative h-44 overflow-hidden flex-shrink-0">
            <img
              src={property.image}
              alt={property.slogan}
              className="w-full h-full object-cover"
            />
            <div className="absolute inset-0 bg-gradient-to-b from-black/20 via-transparent to-black/60" />

            <MorphingDialogClose
              className="absolute top-3 right-3 w-8 h-8 bg-black/50 backdrop-blur-sm hover:bg-black/70 rounded-full flex items-center justify-center transition-colors"
              variants={{
                initial: { opacity: 0 },
                animate: { opacity: 1 },
                exit: { opacity: 0 },
              }}
            >
              <X className="w-4 h-4 text-white" />
            </MorphingDialogClose>

            <div className="absolute bottom-4 left-4 right-4">
              <h2 className="text-xl font-bold text-white mb-1">{property.slogan}</h2>
              <div className="flex items-center gap-1 text-sm text-white/90">
                <MapPin className="w-3.5 h-3.5" />
                <span>{property.slogan}</span>
              </div>
            </div>
          </div>

          <div className="flex-1 overflow-y-auto scrollbar-hide">
            <div className="px-5 py-4 border-b border-border">
              <div className="grid grid-cols-3 gap-4">
                <div className="flex flex-col items-center p-3 bg-muted/30 rounded-xl">
                  <Bed className="w-5 h-5 text-primary mb-1" />
                  <span className="text-xs font-semibold">{property.bedrooms}</span>
                </div>
                <div className="flex flex-col items-center p-3 bg-muted/30 rounded-xl">
                  <Bath className="w-5 h-5 text-primary mb-1" />
                  <span className="text-xs font-semibold">{property.bathrooms}</span>
                </div>
                <div className="flex flex-col items-center p-3 bg-muted/30 rounded-xl">
                  <Package className="w-5 h-5 text-primary mb-1" />
                  <span className="text-xs font-semibold">{property.storage + upgradeInfo.currentUpgrade}KG</span>
                  {upgradeInfo.currentUpgrade > 0 && (
                    <span className="text-[10px] text-green-500 font-medium">+{upgradeInfo.currentUpgrade}kg</span>
                  )}
                </div>
              </div>
            </div>

            {property.isOwner !== false && (
              <div className="px-5 py-4 border-b border-border">
                <h3 className="text-sm font-semibold mb-3">{t('dialog_expand_chest')}</h3>
                <div className="p-4 bg-primary/5 border border-primary/10 rounded-xl">
                  <div className="flex items-center justify-between mb-3">
                    <div>
                      <span className="text-xs text-muted-foreground block">{t('dialog_current_capacity')}</span>
                      <span className="text-lg font-bold text-primary">{property.storage + upgradeInfo.currentUpgrade}KG</span>
                      <span className="text-xs text-muted-foreground block mt-0.5">
                        {t('dialog_base_label')} {property.storage}kg | {t('dialog_upgrade_label')} +{upgradeInfo.currentUpgrade}kg
                      </span>
                    </div>
                    <div className="text-right">
                      <span className="text-xs text-muted-foreground block">{t('dialog_price_per_kg')}</span>
                      <span className="text-sm font-bold">{formatPrice(upgradeInfo.upgradePrice)}</span>
                    </div>
                  </div>
                  <Button
                    onClick={() => setUpgradeDialogOpen(true)}
                    className="w-full h-10 rounded-xl"
                    variant="default"
                  >
                    <TrendingUp className="w-4 h-4 mr-2" />
                    {t('dialog_expand_capacity')}
                  </Button>
                </div>
              </div>
            )}

            <div className="px-5 py-4 border-b border-border">
              <div className="flex items-center justify-between">
                <div>
                  <span className="text-xs text-muted-foreground block mb-1">{t('dialog_property_value')}</span>
                  <span className="text-2xl font-bold text-primary">{formatPrice(property.price)}</span>
                </div>
                <div className="text-right">
                  <span className="text-xs text-muted-foreground block mb-1">{t('dialog_purchased_on')}</span>
                  <span className="text-sm font-medium">{property.purchaseDate}</span>
                </div>
              </div>
            </div>

            {property.needsIptu && property.iptuExpiration && (
              <div className="px-5 py-4 border-b border-border">
                <h3 className="text-sm font-semibold mb-3">{t('dialog_iptu_title')}</h3>
                <div className={`p-4 rounded-xl ${isIptuOverdue() ? 'bg-red-500/10 border border-red-500/20' : 'bg-primary/5 border border-primary/10'}`}>
                  <div className="flex items-center justify-between mb-3">
                    <div className="flex items-center gap-2">
                      <Calendar className={`w-4 h-4 ${isIptuOverdue() ? 'text-red-500' : 'text-primary'}`} />
                      <div>
                        <span className="text-xs text-muted-foreground block">{t('dialog_expiration')}</span>
                        <span className={`text-sm font-semibold ${isIptuOverdue() ? 'text-red-500' : 'text-primary'}`}>
                          {isIptuOverdue() ? t('dialog_overdue') : formatDate(property.iptuExpiration)}
                        </span>
                      </div>
                    </div>
                    <div className="text-right">
                      <span className="text-xs text-muted-foreground block">Valor</span>
                      <span className="text-lg font-bold">{formatPrice(property.iptuValue || 0)}</span>
                    </div>
                  </div>
                  <Button
                    onClick={handlePayIptu}
                    className="w-full h-10 rounded-xl"
                    variant={isIptuOverdue() ? 'destructive' : 'default'}
                  >
                    <CreditCard className="w-4 h-4 mr-2" />
                    {t('dialog_pay_iptu')} {formatPrice(property.iptuValue || 0)}
                  </Button>
                </div>
              </div>
            )}

            {property.isOwner !== false && (
              <div className="px-5 py-4 border-b border-border">
                <h3 className="text-sm font-semibold mb-3">{t('dialog_residents')}</h3>
                <Button
                  variant="outline"
                  className="w-full h-11 rounded-xl"
                  onClick={() => navigate(`/manage-residents?property=${encodeURIComponent(property.name)}`)}
                >
                  <Users className="w-4 h-4 mr-2" />
                  {t('dialog_manage_residents')}
                </Button>
              </div>
            )}

            {property.isOwner !== false && property.garageEnabled !== false && (
              <div className="px-5 py-4 border-b border-border">
                <h3 className="text-sm font-semibold mb-3">{t('dialog_garage')}</h3>
                {!property.hasGarage ? (
                  <div className="p-4 bg-primary/5 border border-primary/10 rounded-xl">
                    <div className="flex items-center justify-between mb-3">
                      <div>
                        <span className="text-xs text-muted-foreground block">{t('dialog_add_garage')}</span>
                        <span className="text-lg font-bold text-primary">{formatPrice(property.garagePrice || 50000)}</span>
                      </div>
                      <Car className="w-8 h-8 text-primary/50" />
                    </div>
                    <Button
                      onClick={handlePurchaseGarage}
                      className="w-full h-10 rounded-xl"
                      variant="default"
                    >
                      <Car className="w-4 h-4 mr-2" />
                      {t('dialog_buy_garage')}
                    </Button>
                  </div>
                ) : (
                  <Button
                    variant="outline"
                    className="w-full h-11 rounded-xl"
                    onClick={handleEditGarage}
                  >
                    <Car className="w-4 h-4 mr-2" />
                    {t('dialog_edit_garage')}
                  </Button>
                )}
              </div>
            )}

            {property.isOwner !== false && !property.is_rented && !property.is_financed && (
              <div className="px-5 py-4 border-b border-border">
                <h3 className="text-sm font-semibold mb-3 flex items-center gap-2">
                  <Key className="w-4 h-4 text-primary" />
                  {t('dialog_rent_property')}
                </h3>
                <RentPropertyDialog propertyName={property.name} onSuccess={onUpdate} />
              </div>
            )}

            {property.isOwner !== false && property.is_financed && (
              <div className="px-5 py-4 border-b border-border">
                <h3 className="text-sm font-semibold mb-3 flex items-center gap-2">
                  <CreditCard className="w-4 h-4 text-primary" />
                  {t('dialog_financing_details')}
                </h3>
                <FinancingDetailsDialog propertyName={property.name} onUpdate={onUpdate} />
              </div>
            )}

            {property.isOwner !== false && (
              <div className="px-5 py-4 border-b border-border">
                <h3 className="text-sm font-semibold mb-3">{t('dialog_interior')}</h3>
                <UpgradeInteriorDialog
                  currentInterior={property.currentInterior}
                  onConfirm={() => {
                    if (onUpdate) onUpdate();
                  }}
                />
              </div>
            )}

            {property.isOwner !== false && (
              <div className="px-5 py-4">
                <h3 className="text-sm font-semibold mb-3">{t('dialog_sell_property')}</h3>
                <div className="space-y-2.5 pb-2">
                  <SellToPlayerDialog
                    property={{ id: property.id, name: property.name, price: formatPrice(property.price) }}
                    onConfirm={handleSellToPlayer}
                  />
                  <SellToGovDialog
                    property={{ id: property.id, name: property.name, price: formatPrice(property.price), originalPrice: property.price }}
                    onConfirm={handleSellToGov}
                  />
                </div>
              </div>
            )}
          </div>
        </div>
      </MorphingDialogContent>

      <Dialog open={upgradeDialogOpen} onOpenChange={setUpgradeDialogOpen}>
        <DialogContent className="sm:max-w-[425px]">
          <DialogHeader>
            <DialogTitle className="text-foreground">{t('dialog_expand_chest')}</DialogTitle>
            <DialogDescription>
              {t('dialog_expand_chest_desc')} {property.storage + upgradeInfo.currentUpgrade}kg
              {upgradeInfo.maxUpgrade > 0 && (
                <span className="block mt-1 text-xs">
                  {t('dialog_max_upgrade')}: {upgradeInfo.maxUpgrade}kg | {t('dialog_remaining_upgrade')}: {Math.max(0, upgradeInfo.maxUpgrade - upgradeInfo.currentUpgrade)}kg
                </span>
              )}
            </DialogDescription>
          </DialogHeader>
          <div className="grid gap-4 py-4">
            <div className="grid gap-2">
              <label htmlFor="upgradeAmount" className="text-sm font-medium text-foreground">
                {t('dialog_quantity_kg')} ({t('dialog_min_label')}: {upgradeInfo.minUpgrade}kg)
              </label>
              <Input
                id="upgradeAmount"
                type="number"
                className="text-foreground"
                placeholder={t('dialog_quantity_kg_placeholder')}
                value={upgradeAmount}
                onChange={(e) => {
                  const val = parseInt(e.target.value);
                  const remaining = upgradeInfo.maxUpgrade - upgradeInfo.currentUpgrade;
                  if (!isNaN(val) && val > remaining) {
                    setUpgradeAmount(String(remaining));
                  } else {
                    setUpgradeAmount(e.target.value);
                  }
                }}
                min={upgradeInfo.minUpgrade}
                max={upgradeInfo.maxUpgrade - upgradeInfo.currentUpgrade}
              />
              {upgradeAmount && parseInt(upgradeAmount) > 0 && (
                <div className="space-y-1">
                  <p className="text-sm text-muted-foreground">
                    {t('dialog_total_price_label')} {formatPrice(parseInt(upgradeAmount) * upgradeInfo.upgradePrice)}
                  </p>
                  <p className="text-sm font-medium text-primary">
                    {t('dialog_new_capacity')} {property.storage + upgradeInfo.currentUpgrade + parseInt(upgradeAmount)}kg
                  </p>
                </div>
              )}
            </div>
          </div>
          <DialogFooter>
            <Button
              className="text-muted-foreground"
              variant="outline"
              onClick={() => {
                setUpgradeDialogOpen(false);
                setUpgradeAmount("");
              }}
            >
              {t('ui_cancel')}
            </Button>
            <Button
              onClick={handleUpgradeChest}
              disabled={upgradeInfo.currentUpgrade >= upgradeInfo.maxUpgrade}
            >
              {t('dialog_confirm_upgrade')}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </MorphingDialog>
  );
}

import { ArrowLeft, User, Trash2, Sofa, Package } from "lucide-react";
import { useNavigate, useSearchParams } from "react-router-dom";
import { useState } from "react";
import { Button } from "@/components/ui/button";
import { emit, trigger } from "@/utils/emit";
import { toast } from "sonner";
import AddResidentDialog from "@/components/dialogs/AddResidentDialog";
import { useLocale } from "../providers/LocaleProvider";

interface Resident {
  id: number;
  name: string;
  avatar: string;
  canFurnish: boolean;
  canAccessChest: boolean;
}

const mockResidents: { residents: Resident[] } = {
  residents: [
    { id: 101, name: "Carlos Silva", avatar: "", canFurnish: true, canAccessChest: true },
    { id: 202, name: "Maria Oliveira", avatar: "", canFurnish: false, canAccessChest: true },
    { id: 303, name: "João Santos", avatar: "", canFurnish: false, canAccessChest: false },
  ],
};

export default function ManageResidents() {
  const navigate = useNavigate();
  const { t } = useLocale();
  const [searchParams] = useSearchParams();
  const propertyName = searchParams.get("property") || "Casa de Teste";
  const [togglingIds, setTogglingIds] = useState<string[]>([]);

  const { data: residentsData, refetch } = emit<{ residents: Resident[] }>(
    "homes:getResidents",
    propertyName,
    mockResidents
  );

  const handleRemoveResident = async (id: number, name: string) => {
    const result = await trigger("homes:removeResident", { residentId: id, propertyName }, { success: true, message: t('ui_resident_removed') });

    if (result?.success) {
      toast.success(result.message || t('ui_resident_removed'));
      refetch();
    } else {
      toast.error(result?.message || t('ui_error_remove_resident'));
    }
  };

  const handleTogglePermission = async (id: number, permission: "canFurnish" | "canAccessChest", currentValue: boolean) => {
    const key = `${id}-${permission}`;
    setTogglingIds((prev) => [...prev, key]);
    const result = await trigger("homes:updateResidentPermission", {
      residentId: id,
      propertyName,
      permission,
      value: !currentValue,
    }, { success: true, message: t('ui_permission_updated') });
    setTogglingIds((prev) => prev.filter((i) => i !== key));

    if (result?.success) {
      refetch();
    } else {
      toast.error(result?.message || t('ui_error_update_permission'));
    }
  };

  const residents = residentsData?.residents || [];

  return (
    <div className="flex-1 flex flex-col bg-background">
      <div className="sticky top-0 z-10 bg-background/95 backdrop-blur-sm border-b border-border">
        <div className="px-4 h-14 flex items-center gap-3">
          <Button
            variant="ghost"
            size="icon"
            className="h-9 w-9"
            onClick={() => navigate(-1)}
          >
            <ArrowLeft className="w-5 h-5" />
          </Button>
          <div className="flex-1">
            <h1 className="text-lg font-semibold">{t('ui_manage_residents_title')}</h1>
            <p className="text-xs text-muted-foreground line-clamp-1">
              {propertyName}
            </p>
          </div>
        </div>
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-hide">
        <div className="p-4 space-y-4">
          <AddResidentDialog propertyName={propertyName} onSuccess={() => refetch()} />

          <div className="space-y-3">
            <div className="flex items-center justify-between">
              <h2 className="text-sm font-semibold text-muted-foreground">
                {t('ui_residents_count')} ({residents.length})
              </h2>
            </div>

            {residents.length > 0 ? (
              <div className="space-y-2">
                {residents.map((resident) => (
                  <div
                    key={resident.id}
                    className="flex items-center gap-3 p-4 bg-muted/20 rounded-xl"
                  >
                    <div className="w-12 h-12 rounded-full bg-primary/10 flex items-center justify-center overflow-hidden shrink-0">
                      {resident.avatar ? (
                        <img
                          src={resident.avatar}
                          alt={resident.name}
                          className="w-full h-full object-cover"
                        />
                      ) : (
                        <User className="w-6 h-6 text-primary" />
                      )}
                    </div>
                    <div className="flex-1 min-w-0">
                      <p className="text-sm font-semibold truncate">
                        {resident.name}
                      </p>
                      <p className="text-xs text-muted-foreground">
                        ID: {resident.id}
                      </p>
                    </div>
                    <div className="flex items-center gap-1.5">
                      <button
                        onClick={() => handleTogglePermission(resident.id, "canFurnish", resident.canFurnish)}
                        disabled={togglingIds.includes(`${resident.id}-canFurnish`)}
                        className={`h-8 w-8 rounded-lg flex items-center justify-center transition-colors ${
                          resident.canFurnish
                            ? "bg-primary/20 text-primary"
                            : "bg-muted/40 text-muted-foreground"
                        }`}
                        title={resident.canFurnish ? t('ui_can_furnish_active') : t('ui_cannot_furnish')}
                      >
                        <Sofa className="w-3.5 h-3.5" />
                      </button>
                      <button
                        onClick={() => handleTogglePermission(resident.id, "canAccessChest", resident.canAccessChest)}
                        disabled={togglingIds.includes(`${resident.id}-canAccessChest`)}
                        className={`h-8 w-8 rounded-lg flex items-center justify-center transition-colors ${
                          resident.canAccessChest
                            ? "bg-primary/20 text-primary"
                            : "bg-muted/40 text-muted-foreground"
                        }`}
                        title={resident.canAccessChest ? t('ui_can_access_chest_active') : t('ui_cannot_access_chest')}
                      >
                        <Package className="w-3.5 h-3.5" />
                      </button>
                      <Button
                        onClick={() => handleRemoveResident(resident.id, resident.name)}
                        variant="ghost"
                        size="icon"
                        className="h-8 w-8 text-red-500 hover:text-red-600 hover:bg-red-500/10"
                      >
                        <Trash2 className="w-3.5 h-3.5" />
                      </Button>
                    </div>
                  </div>
                ))}
              </div>
            ) : (
              <div className="flex flex-col items-center justify-center py-16 text-center">
                <div className="w-16 h-16 rounded-full bg-muted/30 flex items-center justify-center mb-3">
                  <User className="w-7 h-7 text-muted-foreground" />
                </div>
                <h3 className="font-semibold text-base mb-1">
                  {t('ui_no_residents')}
                </h3>
                <p className="text-sm text-muted-foreground max-w-[200px]">
                  {t('ui_no_residents_hint')}
                </p>
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}

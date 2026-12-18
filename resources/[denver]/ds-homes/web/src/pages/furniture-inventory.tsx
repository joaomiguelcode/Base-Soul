import { Package, Home as HomeIcon, Grid3x3, Trash2, Sofa, Search } from "lucide-react";
import { emit, trigger } from "@/utils/emit";
import { Button } from "@/components/ui/button";
import { toast } from "sonner";
import { useMemo, useState } from "react";
import { useLocale } from "../providers/LocaleProvider";

interface FurnitureItem {
  id: string;
  name: string;
  prop: string;
  image?: string;
}

interface PlacedFurniture {
  prop: string;
  offset: {
    x: number;
    y: number;
    z: number;
    h: number;
  };
}

export default function FurnitureInventory() {
  const { t } = useLocale();
  const [activeTab, setActiveTab] = useState<"inventory" | "placed">("inventory");
  const [search, setSearch] = useState("");

  const { data: furnitureList, isLoading, refetch: mutateFurnitureList } = emit<FurnitureItem[]>(
    "homes:getUserFurniture",
    undefined,
    []
  );

  const filteredFurnitureList = useMemo(() => {
    if (!furnitureList) return [];
    const q = search.toLowerCase().trim();
    if (!q) return furnitureList;
    return furnitureList.filter((item) =>
      item.name.toLowerCase().includes(q) || item.prop.toLowerCase().includes(q)
    );
  }, [furnitureList, search]);

  const { data: placedFurnitureList, refetch: mutatePlacedList } = emit<PlacedFurniture[]>(
    "homes:getPlacedFurniture",
    undefined,
    []
  );

  const handlePlaceFurniture = async (furniture: FurnitureItem) => {
    const result = await trigger("homes:placeFurniture", { prop: furniture.prop });

    if (result?.success) {
      toast.success(result.message || t('ui_furniture_placed_success'));
      mutateFurnitureList();
      mutatePlacedList();
    } else {
      toast.error(result?.message || t('ui_error_place_furniture'));
    }
  };

  const handleRemoveFurniture = async () => {
    setActiveTab("inventory");
    const result = await trigger("homes:removeFurniture", {});

    if (result?.success) {
      toast.success(result.message || t('ui_furniture_removed_success'));
      mutateFurnitureList();
      mutatePlacedList();
    } else {
      if (result?.message && result.message !== t('ui_removal_cancelled')) {
        toast.error(result.message);
      }
    }
  };

  if (isLoading) {
    return (
      <div className="flex-1 flex items-center justify-center">
        <p>{t('ui_loading_inventory')}</p>
      </div>
    );
  }

  const getFurnitureConfig = (prop: string) => {
    return {
      name: prop.replace(/_/g, ' ').replace(/\b\w/g, (l) => l.toUpperCase()),
      prop: prop
    };
  };

  return (
    <div className="flex-1 flex flex-col bg-background">
      <div className="px-5 pt-6 pb-4 border-b border-border">
        <div className="flex items-center gap-3 mb-2">
          <div className="w-10 h-10 rounded-full bg-primary/10 flex items-center justify-center">
            <Package className="w-5 h-5 text-primary" />
          </div>
          <div>
            <h1 className="text-xl font-bold">{t('ui_furniture_inventory_title')}</h1>
            <p className="text-xs text-muted-foreground">
              {activeTab === "inventory"
                ? `${furnitureList?.length || 0} ${furnitureList?.length === 1 ? t('ui_item_in_inventory') : t('ui_items_in_inventory')}`
                : `${placedFurnitureList?.length || 0} ${placedFurnitureList?.length === 1 ? t('ui_furniture_placed_singular') : t('ui_furniture_placed_plural')}`
              }
            </p>
          </div>
        </div>

        <div className="flex gap-2 mt-4">
          <button
            onClick={() => setActiveTab("inventory")}
            className={`flex-1 px-4 py-2 rounded-lg text-sm font-medium transition-colors ${activeTab === "inventory"
                ? "bg-primary text-primary-foreground"
                : "bg-muted/30 text-muted-foreground hover:bg-muted/50"
              }`}
          >
            <Package className="w-4 h-4 inline-block mr-2" />
            {t('ui_tab_inventory')}
          </button>
          <button
            onClick={() => setActiveTab("placed")}
            className={`flex-1 px-4 py-2 rounded-lg text-sm font-medium transition-colors ${activeTab === "placed"
                ? "bg-primary text-primary-foreground"
                : "bg-muted/30 text-muted-foreground hover:bg-muted/50"
              }`}
          >
            <Sofa className="w-4 h-4 inline-block mr-2" />
            {t('ui_tab_placed')}
          </button>
        </div>
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-hide px-5 py-5">
        {activeTab === "inventory" ? (
          furnitureList && furnitureList.length > 0 ? (
            <>
              <div className="relative mb-3">
                <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
                <input
                  type="text"
                  value={search}
                  onChange={(e) => setSearch(e.target.value)}
                  placeholder="Buscar por nome ou prop..."
                  className="w-full h-10 bg-muted/30 rounded-xl pl-9 pr-4 text-sm outline-none border border-border focus:border-primary transition-colors"
                />
                {search && (
                  <span className="absolute right-3 top-1/2 -translate-y-1/2 text-xs text-muted-foreground">
                    {filteredFurnitureList.length}
                  </span>
                )}
              </div>
              {filteredFurnitureList.length > 0 ? (
                <div className="grid grid-cols-2 gap-3 pb-4">
                  {filteredFurnitureList.map((item, index) => (
                    <div
                      key={`${item.prop}-${index}`}
                      className="flex flex-col bg-muted/20 rounded-xl overflow-hidden hover:bg-muted/30 transition-colors"
                    >
                      <div className="relative h-24 bg-muted/40 flex items-center justify-center">
                        {item.image ? (
                          <img
                            src={item.image}
                            alt={item.name}
                            className="w-full h-full object-cover"
                          />
                        ) : (
                          <HomeIcon className="w-10 h-10 text-muted-foreground/50" />
                        )}
                        <div className="absolute inset-0 bg-gradient-to-t from-black/40 to-transparent" />
                      </div>

                      <div className="p-3 flex flex-col gap-2">
                        <div>
                          <h3 className="font-semibold text-sm line-clamp-1">{item.name}</h3>
                          <p className="text-[10px] text-muted-foreground line-clamp-1">{item.prop}</p>
                        </div>

                        <Button
                          onClick={() => handlePlaceFurniture(item)}
                          size="sm"
                          className="w-full h-8 rounded-lg text-xs gap-1.5"
                        >
                          <Grid3x3 className="w-3.5 h-3.5" />
                          {t('ui_position_furniture')}
                        </Button>
                      </div>
                    </div>
                  ))}
                </div>
              ) : (
                <div className="flex flex-col items-center justify-center h-48 text-center">
                  <div className="w-14 h-14 rounded-full bg-muted/30 flex items-center justify-center mb-3">
                    <Search className="w-6 h-6 text-muted-foreground" />
                  </div>
                  <p className="text-sm text-muted-foreground">Nenhum item encontrado</p>
                </div>
              )}
            </>
          ) : (
            <div className="flex flex-col items-center justify-center h-64 text-center">
              <div className="w-16 h-16 rounded-full bg-muted/30 flex items-center justify-center mb-3">
                <Package className="w-7 h-7 text-muted-foreground" />
              </div>
              <h3 className="font-semibold text-base mb-1">{t('ui_no_furniture')}</h3>
              <p className="text-sm text-muted-foreground max-w-[200px]">
                {t('ui_no_furniture_hint')}
              </p>
            </div>
          )
        ) : (
          <div className="flex flex-col items-center justify-center h-full text-center px-4">
            <div className="w-20 h-20 rounded-full bg-destructive/10 flex items-center justify-center mb-4">
              <Trash2 className="w-10 h-10 text-destructive" />
            </div>

            <h3 className="font-bold text-lg mb-2">{t('ui_removal_mode_title')}</h3>
            <p className="text-sm text-muted-foreground mb-6 max-w-[280px]">
              {t('ui_removal_mode_desc')}
            </p>

            <div className="bg-muted/30 rounded-xl p-4 mb-6 max-w-[300px]">
              <p className="text-xs text-muted-foreground mb-3">
                <strong>{t('ui_total_placed_furniture')}</strong>
              </p>
              <p className="text-3xl font-bold text-primary">
                {placedFurnitureList?.length || 0}
              </p>
            </div>

            <Button
              onClick={handleRemoveFurniture}
              variant="destructive"
              className="w-full max-w-[300px] h-12 rounded-xl text-sm font-semibold gap-2"
            >
              <Trash2 className="w-5 h-5" />
              {t('ui_start_removal_mode')}
            </Button>

            <div className="mt-6 bg-muted/20 rounded-xl p-4 max-w-[300px]">
              <p className="text-xs text-muted-foreground text-left">
                <strong className="text-destructive">E</strong> - {t('ui_remove_selected')}<br />
                <strong className="text-yellow-500">F</strong> - {t('ui_cancel_removal')}
              </p>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}

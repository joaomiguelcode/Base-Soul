import { ArrowLeft, Home, Search, Trash2, Sofa, Package, Users, UserX, ArrowRightLeft, ShieldAlert, Building, DollarSign, Key, CreditCard, Car, ChevronDown, Plus, Pencil, RotateCcw, ChevronsUpDown } from "lucide-react";
import { useNavigate } from "react-router-dom";
import { useState, useEffect, useMemo } from "react";
import { Button } from "@/components/ui/button";
import { trigger } from "@/utils/emit";
import { toast } from "sonner";
import { useLocale } from "../providers/LocaleProvider";
import { FurnitureDialog, type FurnitureItem } from "@/components/admin/FurnitureDialog";
import { observe } from "@/hooks/observe";

interface ConfigHome {
  index: number;
  name: string;
  type: string;
  price: number;
  maxApartments?: number;
  occupiedCount: number;
  owners: number[];
  image: string;
  slogan: string;
}

interface PlayerHome {
  id: number;
  name: string;
  buildingName: string;
  apartmentNumber?: number;
  residentsCount: number;
  furnitureCount: number;
  chestItemsCount: number;
  hasGarage: boolean;
  interior: string;
  isRented: boolean;
  isFinanced: boolean;
  playersInside: number;
  image: string;
  slogan: string;
  price: number;
  maxResidents: number;
}

const ITEMS_PER_PAGE = 20;

const formatPrice = (value: number): string => {
  if (value >= 1000000) return `$${(value / 1000000).toFixed(1)}M`;
  if (value >= 1000) return `$${(value / 1000).toFixed(0)}MIL`;
  return `$${value}`;
};

export default function Admin() {
  const navigate = useNavigate();
  const { t } = useLocale();
  const [tab, setTab] = useState<"config" | "player" | "furniture">("config");
  const [hasPermission, setHasPermission] = useState<boolean | null>(null);
  const [configHomes, setConfigHomes] = useState<ConfigHome[]>([]);
  const [playerHomes, setPlayerHomes] = useState<PlayerHome[]>([]);
  const [playerName, setPlayerName] = useState("");
  const [playerId, setPlayerId] = useState("");
  const [searchingPlayer, setSearchingPlayer] = useState(false);
  const [loadingConfig, setLoadingConfig] = useState(false);
  const [actionLoading, setActionLoading] = useState<string | null>(null);
  const [transferTarget, setTransferTarget] = useState<{ homeName: string; targetId: number } | null>(null);
  const [transferInput, setTransferInput] = useState("");
  const [confirmDelete, setConfirmDelete] = useState<string | null>(null);
  const [configSearch, setConfigSearch] = useState("");
  const [visibleCount, setVisibleCount] = useState(ITEMS_PER_PAGE);
  const [maxResidentsEdit, setMaxResidentsEdit] = useState<{ homeName: string; value: string } | null>(null);
  const [furnitureItems, setFurnitureItems] = useState<FurnitureItem[]>([]);
  const [furnitureDisabled, setFurnitureDisabled] = useState<Array<{ id: number; name: string; prop: string; category: string; image: string; disabledAt: number }>>([]);
  const [furnitureLoading, setFurnitureLoading] = useState(false);
  const [furnitureSearch, setFurnitureSearch] = useState("");
  const [furnitureCategoryFilter, setFurnitureCategoryFilter] = useState("");
  const [furnitureVisibleCount, setFurnitureVisibleCount] = useState(ITEMS_PER_PAGE);
  const [furnitureDialogOpen, setFurnitureDialogOpen] = useState(false);
  const [furnitureDialogMode, setFurnitureDialogMode] = useState<"create" | "edit">("create");
  const [furnitureDialogItem, setFurnitureDialogItem] = useState<FurnitureItem | undefined>(undefined);
  const [stockEdit, setStockEdit] = useState<{ id: number; value: string } | null>(null);
  const [showDisabled, setShowDisabled] = useState(false);

  useEffect(() => {
    checkPermission();
  }, []);

  useEffect(() => {
    setVisibleCount(ITEMS_PER_PAGE);
  }, [configSearch]);

  useEffect(() => {
    if (tab === "furniture" && hasPermission) {
      loadFurnitureAdmin();
    }
  }, [tab, hasPermission]);

  useEffect(() => {
    setFurnitureVisibleCount(ITEMS_PER_PAGE);
  }, [furnitureSearch, furnitureCategoryFilter]);

  observe("furnitureConfigChanged", () => {
    if (tab === "furniture") {
      loadFurnitureAdmin();
    }
  });

  const checkPermission = async () => {
    const result = await trigger("homes:admin:checkPermission", {}, { allowed: true });
    if (result?.allowed) {
      setHasPermission(true);
      loadConfigHomes();
    } else {
      setHasPermission(false);
    }
  };

  const loadConfigHomes = async () => {
    setLoadingConfig(true);
    const result = await trigger<{ success: boolean; homes: ConfigHome[] }>(
      "homes:admin:getConfigHomes", {}, { success: true, homes: [] }
    );
    if (result?.success) {
      setConfigHomes(result.homes);
    }
    setLoadingConfig(false);
  };

  const loadFurnitureAdmin = async () => {
    setFurnitureLoading(true);
    const result = await trigger<{ success: boolean; items: FurnitureItem[]; disabled: typeof furnitureDisabled }>(
      "homes:admin:getFurnitureList", {}, { success: true, items: [], disabled: [] }
    );
    if (result?.success) {
      setFurnitureItems(result.items);
      setFurnitureDisabled(result.disabled);
    }
    setFurnitureLoading(false);
  };

  const furnitureCategories = useMemo(() => {
    const set = new Set<string>();
    furnitureItems.forEach((it) => {
      if (it.category) set.add(it.category);
    });
    return Array.from(set).sort();
  }, [furnitureItems]);

  const filteredFurniture = useMemo(() => {
    const q = furnitureSearch.toLowerCase().trim();
    return furnitureItems.filter((it) => {
      if (furnitureCategoryFilter && it.category !== furnitureCategoryFilter) return false;
      if (!q) return true;
      return it.name.toLowerCase().includes(q) || it.prop.toLowerCase().includes(q);
    });
  }, [furnitureItems, furnitureSearch, furnitureCategoryFilter]);

  const visibleFurniture = useMemo(
    () => filteredFurniture.slice(0, furnitureVisibleCount),
    [filteredFurniture, furnitureVisibleCount]
  );

  const hasMoreFurniture = furnitureVisibleCount < filteredFurniture.length;

  const handleCreateFurniture = () => {
    setFurnitureDialogMode("create");
    setFurnitureDialogItem(undefined);
    setFurnitureDialogOpen(true);
  };

  const handleEditFurniture = (item: FurnitureItem) => {
    setFurnitureDialogMode("edit");
    setFurnitureDialogItem(item);
    setFurnitureDialogOpen(true);
  };

  const handleDeleteFurniture = async (item: FurnitureItem) => {
    if (confirmDelete !== `fur-${item.id}`) {
      setConfirmDelete(`fur-${item.id}`);
      return;
    }
    setConfirmDelete(null);
    setActionLoading(`delete-fur-${item.id}`);
    const result = await trigger<{ success: boolean; message?: string }>(
      "homes:admin:deleteFurnitureItem",
      { furnitureId: item.id },
      { success: true, message: "Item removido" }
    );
    setActionLoading(null);
    if (result?.success) {
      toast.success(result.message || "Item removido");
      loadFurnitureAdmin();
    } else {
      toast.error(result?.message || "Erro");
    }
  };

  const handleReactivateFurniture = async (id: number) => {
    setActionLoading(`reactivate-${id}`);
    const result = await trigger<{ success: boolean; message?: string }>(
      "homes:admin:reactivateFurnitureItem",
      { furnitureId: id },
      { success: true, message: "Item reativado" }
    );
    setActionLoading(null);
    if (result?.success) {
      toast.success(result.message || "Item reativado");
      loadFurnitureAdmin();
    } else {
      toast.error(result?.message || "Erro");
    }
  };

  const handleSubmitStock = async (id: number) => {
    if (!stockEdit || stockEdit.id !== id) return;
    const n = Number(stockEdit.value);
    if (Number.isNaN(n) || n < 0 || n > 999999) {
      toast.error("Valor inválido (0-999999)");
      return;
    }
    setActionLoading(`stock-${id}`);
    const result = await trigger<{ success: boolean; message?: string }>(
      "homes:admin:updateFurnitureStock",
      { furnitureId: id, currentStock: n },
      { success: true }
    );
    setActionLoading(null);
    if (result?.success) {
      toast.success("Estoque atualizado");
      setStockEdit(null);
      loadFurnitureAdmin();
    } else {
      toast.error(result?.message || "Erro");
    }
  };

  const filteredConfigHomes = useMemo(() => {
    if (!configSearch.trim()) return configHomes;
    const q = configSearch.toLowerCase();
    return configHomes.filter(h =>
      h.name.toLowerCase().includes(q) ||
      h.slogan.toLowerCase().includes(q) ||
      h.type.toLowerCase().includes(q)
    );
  }, [configHomes, configSearch]);

  const visibleConfigHomes = useMemo(() => {
    return filteredConfigHomes.slice(0, visibleCount);
  }, [filteredConfigHomes, visibleCount]);

  const hasMore = visibleCount < filteredConfigHomes.length;

  const searchPlayer = async () => {
    const id = parseInt(playerId);
    if (!id || id <= 0) return;
    setSearchingPlayer(true);
    const result = await trigger<{ success: boolean; playerName: string; homes: PlayerHome[]; message?: string }>(
      "homes:admin:getPlayerHomes", { targetId: id }, { success: true, playerName: "Carlos Silva", homes: [] }
    );
    if (result?.success) {
      setPlayerHomes(result.homes);
      setPlayerName(result.playerName);
    } else {
      toast.error(result?.message || t('admin_player_not_found'));
      setPlayerHomes([]);
      setPlayerName("");
    }
    setSearchingPlayer(false);
  };

  const handleDeleteConfigHome = async (homeName: string) => {
    if (confirmDelete !== homeName) {
      setConfirmDelete(homeName);
      return;
    }
    setConfirmDelete(null);
    setActionLoading(`delete-config-${homeName}`);
    const result = await trigger("homes:admin:deleteConfigHome", { homeName }, { success: true, message: t('admin_home_deleted', homeName) });
    setActionLoading(null);
    if (result?.success) {
      toast.success(result.message);
      loadConfigHomes();
    } else {
      toast.error(result?.message);
    }
  };

  const handleDeletePlayerHome = async (home: PlayerHome) => {
    if (confirmDelete !== home.name) {
      setConfirmDelete(home.name);
      return;
    }
    setConfirmDelete(null);
    setActionLoading(`delete-${home.name}`);
    const result = await trigger("homes:admin:deletePlayerHome", { targetId: parseInt(playerId), homeName: home.name }, { success: true, message: t('admin_player_home_deleted', home.name) });
    setActionLoading(null);
    if (result?.success) {
      toast.success(result.message);
      searchPlayer();
    } else {
      toast.error(result?.message);
    }
  };

  const handleClearFurniture = async (home: PlayerHome) => {
    setActionLoading(`furniture-${home.name}`);
    const result = await trigger("homes:admin:clearFurniture", { targetId: parseInt(playerId), homeName: home.name }, { success: true, message: t('admin_furniture_cleared') });
    setActionLoading(null);
    if (result?.success) {
      toast.success(result.message);
      searchPlayer();
    } else {
      toast.error(result?.message);
    }
  };

  const handleClearChest = async (home: PlayerHome) => {
    setActionLoading(`chest-${home.name}`);
    const result = await trigger("homes:admin:clearChest", { targetId: parseInt(playerId), homeName: home.name }, { success: true, message: t('admin_chest_cleared') });
    setActionLoading(null);
    if (result?.success) {
      toast.success(result.message);
      searchPlayer();
    } else {
      toast.error(result?.message);
    }
  };

  const handleClearResidents = async (home: PlayerHome) => {
    setActionLoading(`residents-${home.name}`);
    const result = await trigger("homes:admin:clearResidents", { targetId: parseInt(playerId), homeName: home.name }, { success: true, message: t('admin_residents_cleared') });
    setActionLoading(null);
    if (result?.success) {
      toast.success(result.message);
      searchPlayer();
    } else {
      toast.error(result?.message);
    }
  };

  const handleEvict = async (home: PlayerHome) => {
    setActionLoading(`evict-${home.name}`);
    const result = await trigger("homes:admin:evictPlayers", { homeName: home.name }, { success: true, message: t('admin_players_evicted', home.playersInside) });
    setActionLoading(null);
    if (result?.success) {
      toast.success(result.message);
      searchPlayer();
    } else {
      toast.error(result?.message);
    }
  };

  const handleTransfer = async () => {
    if (!transferTarget || !transferInput) return;
    const newOwnerId = parseInt(transferInput);
    if (!newOwnerId || newOwnerId <= 0) return;
    setActionLoading(`transfer-${transferTarget.homeName}`);
    const result = await trigger("homes:admin:transferHome", {
      targetId: parseInt(playerId),
      homeName: transferTarget.homeName,
      newOwnerId,
    }, { success: true, message: t('admin_home_transferred', transferTarget.homeName, newOwnerId) });
    setActionLoading(null);
    if (result?.success) {
      toast.success(result.message);
      setTransferTarget(null);
      setTransferInput("");
      searchPlayer();
    } else {
      toast.error(result?.message);
    }
  };

  const handleSetMaxResidents = async (home: PlayerHome) => {
    if (!maxResidentsEdit || maxResidentsEdit.homeName !== home.name) return;
    const value = parseInt(maxResidentsEdit.value);
    if (!value || value < 0 || value > 100) {
      toast.error("Valor inválido (0-100)");
      return;
    }
    setActionLoading(`maxres-${home.name}`);
    const result = await trigger("homes:admin:setMaxResidents", {
      targetId: parseInt(playerId),
      homeName: home.name,
      maxResidents: value,
    }, { success: true, message: `Máximo de moradores alterado para ${value}` });
    setActionLoading(null);
    if (result?.success) {
      toast.success(result.message);
      setMaxResidentsEdit(null);
      searchPlayer();
    } else {
      toast.error(result?.message);
    }
  };

  if (hasPermission === null) {
    return (
      <div className="flex-1 flex items-center justify-center">
        <p className="text-muted-foreground">{t('ui_loading')}</p>
      </div>
    );
  }

  if (!hasPermission) {
    return (
      <div className="flex-1 flex flex-col items-center justify-center gap-3 p-4">
        <ShieldAlert className="w-12 h-12 text-red-500" />
        <p className="text-lg font-semibold">{t('admin_no_permission')}</p>
        <Button variant="ghost" onClick={() => navigate(-1)}>
          {t('ui_back')}
        </Button>
      </div>
    );
  }

  return (
    <div className="flex-1 flex flex-col bg-background">
      <div className="sticky top-0 z-10 bg-background/95 backdrop-blur-sm border-b border-border">
        <div className="px-4 h-14 flex items-center gap-3">
          <Button variant="ghost" size="icon" className="h-9 w-9" onClick={() => navigate(-1)}>
            <ArrowLeft className="w-5 h-5" />
          </Button>
          <div className="flex-1">
            <h1 className="text-lg font-semibold">{t('admin_title')}</h1>
            <p className="text-xs text-muted-foreground">{t('admin_subtitle')}</p>
          </div>
        </div>
        <div className="flex px-4 pb-2 gap-2">
          <button
            onClick={() => setTab("config")}
            className={`flex-1 py-2 rounded-xl text-sm font-medium transition-colors ${
              tab === "config" ? "bg-primary text-primary-foreground" : "bg-muted/30 text-muted-foreground"
            }`}
          >
            {t('admin_tab_config')}
          </button>
          <button
            onClick={() => setTab("player")}
            className={`flex-1 py-2 rounded-xl text-sm font-medium transition-colors ${
              tab === "player" ? "bg-primary text-primary-foreground" : "bg-muted/30 text-muted-foreground"
            }`}
          >
            {t('admin_tab_player')}
          </button>
          <button
            onClick={() => setTab("furniture")}
            className={`flex-1 py-2 rounded-xl text-sm font-medium transition-colors ${
              tab === "furniture" ? "bg-primary text-primary-foreground" : "bg-muted/30 text-muted-foreground"
            }`}
          >
            Mobília
          </button>
        </div>
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-hide">
        <div className="p-4 space-y-3">
          {tab === "config" && (
            <>
              <div className="relative">
                <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
                <input
                  type="text"
                  value={configSearch}
                  onChange={(e) => setConfigSearch(e.target.value)}
                  placeholder="Buscar casa por nome..."
                  className="w-full h-10 bg-muted/30 rounded-xl pl-9 pr-4 text-sm outline-none border border-border focus:border-primary transition-colors"
                />
                {configSearch && (
                  <span className="absolute right-3 top-1/2 -translate-y-1/2 text-xs text-muted-foreground">
                    {filteredConfigHomes.length}
                  </span>
                )}
              </div>

              {loadingConfig ? (
                <div className="space-y-3">
                  {[1, 2, 3].map((i) => (
                    <div key={i} className="rounded-xl overflow-hidden animate-pulse">
                      <div className="h-24 bg-muted/30" />
                      <div className="p-3 space-y-2">
                        <div className="h-4 bg-muted/30 rounded w-3/4" />
                        <div className="h-3 bg-muted/30 rounded w-1/2" />
                      </div>
                    </div>
                  ))}
                </div>
              ) : visibleConfigHomes.length > 0 ? (
                <>
                  {visibleConfigHomes.map((home) => (
                    <div key={home.name} className="rounded-xl overflow-hidden bg-muted/20">
                      <div className="flex gap-3 p-3">
                        <div className="w-16 h-16 rounded-lg overflow-hidden shrink-0 bg-muted/30">
                          <img
                            src={home.image}
                            alt={home.name}
                            className="w-full h-full object-cover"
                            loading="lazy"
                          />
                        </div>
                        <div className="flex-1 min-w-0 flex flex-col justify-between">
                          <div>
                            <div className="flex items-center gap-1.5">
                              <p className="text-sm font-semibold line-clamp-1">{home.name}</p>
                              <span className="px-1.5 py-0.5 rounded-full bg-muted/40 text-[10px] font-medium capitalize shrink-0">
                                {home.type}
                              </span>
                            </div>
                            <p className="text-xs text-muted-foreground line-clamp-1">{home.slogan}</p>
                          </div>
                          <div className="flex items-center justify-between mt-1">
                            <div className="flex items-center gap-2 text-xs text-muted-foreground">
                              <Users className="w-3 h-3" />
                              <span>{home.occupiedCount} {t('admin_occupied')}</span>
                              {home.maxApartments && (
                                <span className="text-muted-foreground/60">/ {home.maxApartments}</span>
                              )}
                            </div>
                            <span className="text-xs font-bold text-primary">{formatPrice(home.price)}</span>
                          </div>
                        </div>
                        <Button
                          size="icon"
                          variant={confirmDelete === home.name ? "destructive" : "ghost"}
                          className="h-8 w-8 shrink-0 self-center"
                          disabled={actionLoading === `delete-config-${home.name}`}
                          onClick={() => handleDeleteConfigHome(home.name)}
                        >
                          <Trash2 className="w-3.5 h-3.5" />
                        </Button>
                      </div>
                    </div>
                  ))}
                  {hasMore && (
                    <button
                      onClick={() => setVisibleCount((prev) => prev + ITEMS_PER_PAGE)}
                      className="w-full py-3 rounded-xl bg-muted/20 hover:bg-muted/30 transition-colors flex items-center justify-center gap-2 text-sm text-muted-foreground"
                    >
                      <ChevronDown className="w-4 h-4" />
                      Carregar mais ({filteredConfigHomes.length - visibleCount} restantes)
                    </button>
                  )}
                </>
              ) : (
                <div className="flex flex-col items-center justify-center py-16 text-center">
                  <div className="w-16 h-16 rounded-full bg-muted/30 flex items-center justify-center mb-3">
                    <Home className="w-7 h-7 text-muted-foreground" />
                  </div>
                  <p className="text-muted-foreground text-sm">
                    {configSearch ? "Nenhuma casa encontrada" : t('admin_no_config_homes')}
                  </p>
                </div>
              )}
            </>
          )}

          {tab === "player" && (
            <>
              <div className="flex gap-2">
                <input
                  type="number"
                  value={playerId}
                  onChange={(e) => setPlayerId(e.target.value)}
                  onKeyDown={(e) => e.key === "Enter" && searchPlayer()}
                  placeholder={t('admin_player_id_placeholder')}
                  className="flex-1 h-10 bg-muted/30 rounded-xl px-4 text-sm outline-none border border-border focus:border-primary transition-colors"
                />
                <Button
                  onClick={searchPlayer}
                  disabled={searchingPlayer || !playerId}
                  className="h-10 px-4 rounded-xl"
                >
                  <Search className="w-4 h-4" />
                </Button>
              </div>

              {playerName && (
                <div className="px-3 py-2 bg-primary/10 rounded-xl border border-primary/20">
                  <p className="text-sm font-medium text-primary">{playerName}</p>
                  <p className="text-xs text-muted-foreground">ID: {playerId} - {playerHomes.length} {t('admin_properties')}</p>
                </div>
              )}

              {playerHomes.length > 0 ? (
                playerHomes.map((home) => (
                  <div key={home.id} className="rounded-xl overflow-hidden bg-muted/20">
                    <div className="flex gap-3 p-3">
                      <div className="w-20 h-20 rounded-lg overflow-hidden shrink-0 relative">
                        <img
                          src={home.image}
                          alt={home.name}
                          className="w-full h-full object-cover"
                          loading="lazy"
                        />
                        <div className="absolute inset-0 bg-gradient-to-t from-black/40 to-transparent" />
                        {home.playersInside > 0 && (
                          <div className="absolute top-1 right-1 w-5 h-5 bg-green-500 rounded-full flex items-center justify-center">
                            <span className="text-[9px] text-white font-bold">{home.playersInside}</span>
                          </div>
                        )}
                      </div>

                      <div className="flex-1 min-w-0 flex flex-col justify-between">
                        <div>
                          <div className="flex items-center justify-between">
                            <p className="text-sm font-semibold line-clamp-1">{home.name}</p>
                            <span className="text-xs font-bold text-primary ml-2 shrink-0">{formatPrice(home.price)}</span>
                          </div>
                          <p className="text-xs text-muted-foreground line-clamp-1">{home.slogan}</p>
                        </div>
                        <div className="flex items-center gap-1.5 mt-1.5 flex-wrap">
                          {home.isRented && (
                            <span className="flex items-center gap-1 text-[10px] font-medium px-1.5 py-0.5 rounded-full bg-blue-500/10 text-blue-500">
                              <Key className="w-2.5 h-2.5" />
                              {t('ui_badge_rented')}
                            </span>
                          )}
                          {home.isFinanced && (
                            <span className="flex items-center gap-1 text-[10px] font-medium px-1.5 py-0.5 rounded-full bg-purple-500/10 text-purple-500">
                              <CreditCard className="w-2.5 h-2.5" />
                              {t('ui_badge_financed')}
                            </span>
                          )}
                          {home.hasGarage && (
                            <span className="flex items-center gap-1 text-[10px] font-medium px-1.5 py-0.5 rounded-full bg-emerald-500/10 text-emerald-500">
                              <Car className="w-2.5 h-2.5" />
                              {t('admin_has_garage')}
                            </span>
                          )}
                        </div>
                      </div>
                    </div>

                    <div className="grid grid-cols-4 gap-px mx-3 rounded-lg overflow-hidden">
                      <div className="bg-muted/30 py-1.5 text-center">
                        <Sofa className="w-3 h-3 mx-auto text-muted-foreground mb-0.5" />
                        <p className="text-xs font-semibold">{home.furnitureCount}</p>
                      </div>
                      <div className="bg-muted/30 py-1.5 text-center">
                        <Package className="w-3 h-3 mx-auto text-muted-foreground mb-0.5" />
                        <p className="text-xs font-semibold">{home.chestItemsCount}</p>
                      </div>
                      <div className="bg-muted/30 py-1.5 text-center">
                        <Users className="w-3 h-3 mx-auto text-muted-foreground mb-0.5" />
                        <p className="text-xs font-semibold">{home.residentsCount}</p>
                      </div>
                      <button
                        onClick={() => setMaxResidentsEdit(
                          maxResidentsEdit?.homeName === home.name
                            ? null
                            : { homeName: home.name, value: String(home.maxResidents) }
                        )}
                        className="bg-muted/30 hover:bg-muted/50 transition-colors py-1.5 text-center"
                      >
                        <p className="text-[10px] text-muted-foreground">máx</p>
                        <p className="text-xs font-semibold">{home.maxResidents}</p>
                      </button>
                    </div>

                    {maxResidentsEdit?.homeName === home.name && (
                      <div className="mx-3 mt-2 flex gap-2">
                        <input
                          type="number"
                          value={maxResidentsEdit.value}
                          onChange={(e) => setMaxResidentsEdit({ ...maxResidentsEdit, value: e.target.value })}
                          onKeyDown={(e) => e.key === "Enter" && handleSetMaxResidents(home)}
                          placeholder="Máx moradores"
                          className="flex-1 h-8 bg-muted/30 rounded-lg px-3 text-xs outline-none border border-border"
                          min={0}
                          max={100}
                        />
                        <Button
                          size="sm"
                          className="h-8 text-xs"
                          onClick={() => handleSetMaxResidents(home)}
                          disabled={actionLoading === `maxres-${home.name}`}
                        >
                          Salvar
                        </Button>
                        <Button
                          size="sm"
                          variant="ghost"
                          className="h-8 text-xs"
                          onClick={() => setMaxResidentsEdit(null)}
                        >
                          {t('ui_cancel')}
                        </Button>
                      </div>
                    )}

                    <div className="p-3 pt-2.5">
                      {transferTarget?.homeName === home.name ? (
                        <div className="flex gap-2">
                          <input
                            type="number"
                            value={transferInput}
                            onChange={(e) => setTransferInput(e.target.value)}
                            onKeyDown={(e) => e.key === "Enter" && handleTransfer()}
                            placeholder={t('admin_new_owner_id')}
                            className="flex-1 h-8 bg-muted/30 rounded-lg px-3 text-xs outline-none border border-border"
                          />
                          <Button size="sm" className="h-8 text-xs" onClick={handleTransfer} disabled={!transferInput || actionLoading === `transfer-${home.name}`}>
                            {t('ui_confirm')}
                          </Button>
                          <Button size="sm" variant="ghost" className="h-8 text-xs" onClick={() => { setTransferTarget(null); setTransferInput(""); }}>
                            {t('ui_cancel')}
                          </Button>
                        </div>
                      ) : (
                        <div className="grid grid-cols-3 gap-1.5">
                          <button
                            onClick={() => handleClearFurniture(home)}
                            disabled={actionLoading === `furniture-${home.name}`}
                            className="flex flex-col items-center gap-1 py-2 rounded-lg bg-muted/30 hover:bg-muted/50 transition-colors text-muted-foreground hover:text-foreground"
                          >
                            <Sofa className="w-3.5 h-3.5" />
                            <span className="text-[10px]">{t('admin_clear_furniture')}</span>
                          </button>
                          <button
                            onClick={() => handleClearChest(home)}
                            disabled={actionLoading === `chest-${home.name}`}
                            className="flex flex-col items-center gap-1 py-2 rounded-lg bg-muted/30 hover:bg-muted/50 transition-colors text-muted-foreground hover:text-foreground"
                          >
                            <Package className="w-3.5 h-3.5" />
                            <span className="text-[10px]">{t('admin_clear_chest')}</span>
                          </button>
                          <button
                            onClick={() => handleClearResidents(home)}
                            disabled={actionLoading === `residents-${home.name}`}
                            className="flex flex-col items-center gap-1 py-2 rounded-lg bg-muted/30 hover:bg-muted/50 transition-colors text-muted-foreground hover:text-foreground"
                          >
                            <Users className="w-3.5 h-3.5" />
                            <span className="text-[10px]">{t('admin_clear_residents')}</span>
                          </button>
                          <button
                            onClick={() => setTransferTarget({ homeName: home.name, targetId: parseInt(playerId) })}
                            className="flex flex-col items-center gap-1 py-2 rounded-lg bg-muted/30 hover:bg-muted/50 transition-colors text-muted-foreground hover:text-foreground"
                          >
                            <ArrowRightLeft className="w-3.5 h-3.5" />
                            <span className="text-[10px]">{t('admin_transfer')}</span>
                          </button>
                          {home.playersInside > 0 && (
                            <button
                              onClick={() => handleEvict(home)}
                              disabled={actionLoading === `evict-${home.name}`}
                              className="flex flex-col items-center gap-1 py-2 rounded-lg bg-red-500/10 hover:bg-red-500/20 transition-colors text-red-500"
                            >
                              <UserX className="w-3.5 h-3.5" />
                              <span className="text-[10px]">{t('admin_evict')}</span>
                            </button>
                          )}
                          <button
                            onClick={() => handleDeletePlayerHome(home)}
                            disabled={actionLoading === `delete-${home.name}`}
                            className={`flex flex-col items-center gap-1 py-2 rounded-lg transition-colors ${
                              confirmDelete === home.name
                                ? "bg-red-500 text-white"
                                : "bg-red-500/10 hover:bg-red-500/20 text-red-500"
                            }`}
                          >
                            <Trash2 className="w-3.5 h-3.5" />
                            <span className="text-[10px]">{confirmDelete === home.name ? t('admin_confirm_delete') : t('admin_delete')}</span>
                          </button>
                        </div>
                      )}
                    </div>
                  </div>
                ))
              ) : playerName ? (
                <div className="flex flex-col items-center justify-center py-16 text-center">
                  <div className="w-16 h-16 rounded-full bg-muted/30 flex items-center justify-center mb-3">
                    <Home className="w-7 h-7 text-muted-foreground" />
                  </div>
                  <p className="text-muted-foreground text-sm">{t('admin_no_player_homes')}</p>
                </div>
              ) : null}
            </>
          )}

          {tab === "furniture" && (
            <>
              <div className="flex gap-2">
                <div className="relative flex-1">
                  <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
                  <input
                    type="text"
                    value={furnitureSearch}
                    onChange={(e) => setFurnitureSearch(e.target.value)}
                    placeholder="Buscar por nome ou prop..."
                    className="w-full h-10 bg-muted/30 rounded-xl pl-9 pr-4 text-sm outline-none border border-border focus:border-primary transition-colors"
                  />
                </div>
                <Button onClick={handleCreateFurniture} className="h-10 px-3 rounded-xl">
                  <Plus className="w-4 h-4 mr-1" /> Novo
                </Button>
              </div>

              <select
                value={furnitureCategoryFilter}
                onChange={(e) => setFurnitureCategoryFilter(e.target.value)}
                className="w-full h-9 bg-muted/30 rounded-xl px-3 text-sm outline-none border border-border focus:border-primary"
              >
                <option value="">Todas categorias</option>
                {furnitureCategories.map((c) => (
                  <option key={c} value={c}>{c}</option>
                ))}
              </select>

              {furnitureLoading ? (
                <div className="space-y-3">
                  {[1, 2, 3].map((i) => (
                    <div key={i} className="rounded-xl overflow-hidden animate-pulse">
                      <div className="h-20 bg-muted/30" />
                    </div>
                  ))}
                </div>
              ) : visibleFurniture.length > 0 ? (
                <>
                  {visibleFurniture.map((item) => (
                    <div key={item.id} className="rounded-xl overflow-hidden bg-muted/20 p-3">
                      <div className="flex gap-3">
                        <div className="w-16 h-16 rounded-lg overflow-hidden shrink-0 bg-muted/30">
                          {item.image && (
                            <img src={item.image} alt={item.name} className="w-full h-full object-cover" loading="lazy" />
                          )}
                        </div>
                        <div className="flex-1 min-w-0">
                          <div className="flex items-center gap-1.5 flex-wrap">
                            <p className="text-sm font-semibold line-clamp-1">{item.name}</p>
                            {item.source === "custom" && (
                              <span className="px-1.5 py-0.5 rounded-full bg-emerald-500/20 text-emerald-500 text-[9px] font-bold">CUSTOM</span>
                            )}
                            {item.isOverridden && (
                              <span className="px-1.5 py-0.5 rounded-full bg-amber-500/20 text-amber-500 text-[9px] font-bold">EDITADO</span>
                            )}
                          </div>
                          <p className="text-xs text-muted-foreground line-clamp-1">
                            #{item.id} · {item.category} · {item.prop}
                          </p>
                          <p className="text-xs font-bold text-primary mt-0.5">${item.price}</p>
                        </div>
                      </div>

                      <div className="mt-2 flex items-center gap-2">
                        {item.unlimited_stock ? (
                          <span className="flex-1 px-3 py-1.5 rounded-lg bg-blue-500/10 text-blue-500 text-xs text-center font-medium">
                            Ilimitado
                          </span>
                        ) : stockEdit?.id === item.id ? (
                          <>
                            <input
                              type="number"
                              value={stockEdit.value}
                              onChange={(e) => setStockEdit({ id: item.id, value: e.target.value })}
                              onKeyDown={(e) => e.key === "Enter" && handleSubmitStock(item.id)}
                              className="flex-1 h-8 bg-muted/30 rounded-lg px-3 text-xs outline-none border border-border"
                              min={0}
                              max={999999}
                            />
                            <Button size="sm" className="h-8 text-xs" onClick={() => handleSubmitStock(item.id)} disabled={actionLoading === `stock-${item.id}`}>
                              OK
                            </Button>
                            <Button size="sm" variant="ghost" className="h-8 text-xs" onClick={() => setStockEdit(null)}>
                              ×
                            </Button>
                          </>
                        ) : (
                          <button
                            onClick={() => setStockEdit({ id: item.id, value: String(item.currentStock) })}
                            className="flex-1 h-8 bg-muted/30 hover:bg-muted/50 rounded-lg text-xs px-3 transition-colors"
                          >
                            Estoque: <strong>{item.currentStock}</strong>
                          </button>
                        )}
                      </div>

                      <div className="mt-2 grid grid-cols-2 gap-1.5">
                        <button
                          onClick={() => handleEditFurniture(item)}
                          className="flex items-center justify-center gap-1 py-2 rounded-lg bg-muted/30 hover:bg-muted/50 transition-colors text-xs"
                        >
                          <Pencil className="w-3 h-3" /> Editar
                        </button>
                        <button
                          onClick={() => handleDeleteFurniture(item)}
                          disabled={actionLoading === `delete-fur-${item.id}`}
                          className={`flex items-center justify-center gap-1 py-2 rounded-lg transition-colors text-xs ${
                            confirmDelete === `fur-${item.id}` ? "bg-red-500 text-white" : "bg-red-500/10 hover:bg-red-500/20 text-red-500"
                          }`}
                        >
                          <Trash2 className="w-3 h-3" /> {confirmDelete === `fur-${item.id}` ? "Confirmar" : "Deletar"}
                        </button>
                      </div>
                    </div>
                  ))}

                  {hasMoreFurniture && (
                    <button
                      onClick={() => setFurnitureVisibleCount((prev) => prev + ITEMS_PER_PAGE)}
                      className="w-full py-3 rounded-xl bg-muted/20 hover:bg-muted/30 transition-colors flex items-center justify-center gap-2 text-sm text-muted-foreground"
                    >
                      <ChevronDown className="w-4 h-4" />
                      Carregar mais ({filteredFurniture.length - furnitureVisibleCount} restantes)
                    </button>
                  )}
                </>
              ) : (
                <div className="flex flex-col items-center justify-center py-10 text-center">
                  <Sofa className="w-10 h-10 text-muted-foreground mb-2" />
                  <p className="text-sm text-muted-foreground">Nenhum item</p>
                </div>
              )}

              {furnitureDisabled.length > 0 && (
                <div className="mt-4">
                  <button
                    onClick={() => setShowDisabled((s) => !s)}
                    className="w-full flex items-center justify-between px-3 py-2 rounded-lg bg-muted/20 hover:bg-muted/30 text-sm transition-colors"
                  >
                    <span>Itens desativados ({furnitureDisabled.length})</span>
                    <ChevronsUpDown className="w-4 h-4" />
                  </button>

                  {showDisabled && (
                    <div className="space-y-2 mt-2">
                      {furnitureDisabled.map((d) => (
                        <div key={d.id} className="flex items-center gap-3 p-2 rounded-lg bg-muted/10">
                          <div className="w-10 h-10 rounded-lg bg-muted/30 overflow-hidden shrink-0">
                            {d.image && <img src={d.image} alt={d.name} className="w-full h-full object-cover opacity-60" loading="lazy" />}
                          </div>
                          <div className="flex-1 min-w-0">
                            <p className="text-xs font-medium line-clamp-1">{d.name}</p>
                            <p className="text-[10px] text-muted-foreground line-clamp-1">#{d.id} · {d.prop}</p>
                          </div>
                          <Button
                            size="sm"
                            variant="ghost"
                            className="h-7 text-xs"
                            onClick={() => handleReactivateFurniture(d.id)}
                            disabled={actionLoading === `reactivate-${d.id}`}
                          >
                            <RotateCcw className="w-3 h-3 mr-1" /> Reativar
                          </Button>
                        </div>
                      ))}
                    </div>
                  )}
                </div>
              )}

              <FurnitureDialog
                mode={furnitureDialogMode}
                open={furnitureDialogOpen}
                item={furnitureDialogItem}
                onClose={() => setFurnitureDialogOpen(false)}
                onSaved={loadFurnitureAdmin}
              />
            </>
          )}
        </div>
      </div>
    </div>
  );
}

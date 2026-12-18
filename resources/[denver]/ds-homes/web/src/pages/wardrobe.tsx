import { ArrowLeft, Shirt, Plus, Pencil, Trash2, Check, X, RefreshCw, Sparkles, DollarSign, Diamond } from "lucide-react";
import { useNavigate } from "react-router-dom";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { emit, trigger } from "@/utils/emit";
import { useState } from "react";
import { toast } from "sonner";
import { usePaymentConfig } from "@/hooks/usePaymentConfig";

interface Outfit {
  id: number;
  name: string;
  created_at: number;
}

interface OutfitsData {
  outfits: Outfit[];
  currentSlots: number;
  maxSlots: number;
  pricePerSlot: number;
}

const MOCK_OUTFITS: OutfitsData = {
  outfits: [
    { id: 1, name: "Casual", created_at: 1710000000 },
    { id: 2, name: "Trabalho", created_at: 1710100000 },
    { id: 3, name: "Festa", created_at: 1710200000 },
  ],
  currentSlots: 5,
  maxSlots: 30,
  pricePerSlot: 2000,
};

const formatPrice = (value: number): string => {
  if (value >= 1000000) return `$${(value / 1000000).toFixed(1)}M`;
  if (value >= 1000) return `$${(value / 1000).toFixed(0)}MIL`;
  return `$${value}`;
};

export default function Wardrobe() {
  const navigate = useNavigate();
  const coinsConfig = usePaymentConfig();
  const [newName, setNewName] = useState("");
  const [editingId, setEditingId] = useState<number | null>(null);
  const [editName, setEditName] = useState("");
  const [confirmDeleteId, setConfirmDeleteId] = useState<number | null>(null);
  const [loading, setLoading] = useState<string | null>(null);
  const [showUpgrade, setShowUpgrade] = useState(false);
  const [upgradeAmount, setUpgradeAmount] = useState("1");
  const [upgradeMethod, setUpgradeMethod] = useState<"money" | "coins">("money");

  const { data: outfitsData, isLoading, refetch } = emit<OutfitsData>(
    "homes:getOutfits",
    undefined,
    MOCK_OUTFITS
  );

  const outfits = outfitsData?.outfits || [];
  const currentSlots = outfitsData?.currentSlots || 5;
  const maxSlots = outfitsData?.maxSlots || 30;
  const pricePerSlot = outfitsData?.pricePerSlot || 2000;
  const slotsUsed = outfits.length;
  const slotsFull = slotsUsed >= currentSlots;
  const canUpgrade = currentSlots < maxSlots;
  const upgradeTotal = (parseInt(upgradeAmount) || 1) * pricePerSlot;

  const handleSave = async () => {
    if (!newName.trim()) {
      toast.error("Digite um nome para o outfit");
      return;
    }
    setLoading("save");
    const result = await trigger("homes:saveOutfit", { name: newName.trim() });
    setLoading(null);
    if (result?.success) {
      setNewName("");
      refetch();
    }
  };

  const handleRename = async (id: number) => {
    if (!editName.trim()) return;
    setLoading(`rename-${id}`);
    const result = await trigger("homes:renameOutfit", { outfitId: id, name: editName.trim() });
    setLoading(null);
    if (result?.success) {
      setEditingId(null);
      setEditName("");
      refetch();
    }
  };

  const handleDelete = async (id: number) => {
    if (confirmDeleteId !== id) {
      setConfirmDeleteId(id);
      return;
    }
    setLoading(`delete-${id}`);
    const result = await trigger("homes:deleteOutfit", { outfitId: id });
    setLoading(null);
    setConfirmDeleteId(null);
    if (result?.success) refetch();
  };

  const handleApply = async (id: number) => {
    setLoading(`apply-${id}`);
    await trigger("homes:applyOutfit", { outfitId: id });
    setLoading(null);
  };

  const handleUpdate = async (id: number) => {
    setLoading(`update-${id}`);
    const result = await trigger("homes:updateOutfit", { outfitId: id });
    setLoading(null);
    if (result?.success) refetch();
  };

  const handleUpgrade = async () => {
    const amt = parseInt(upgradeAmount);
    if (!amt || amt <= 0) return;
    setLoading("upgrade");
    const result = await trigger("homes:upgradeWardrobeSlots", { amount: amt, paymentMethod: upgradeMethod });
    setLoading(null);
    if (result?.success) {
      setUpgradeAmount("1");
      setShowUpgrade(false);
      refetch();
    }
  };

  const formatDate = (timestamp: number) => {
    const date = new Date(timestamp * 1000);
    return date.toLocaleDateString("pt-BR", { day: "2-digit", month: "2-digit", year: "2-digit" });
  };

  if (isLoading) {
    return (
      <div className="flex-1 flex items-center justify-center">
        <p className="text-muted-foreground">Carregando...</p>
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
            <h1 className="text-lg font-semibold">Guarda-Roupas</h1>
            <p className="text-xs text-muted-foreground">{slotsUsed}/{currentSlots} outfits salvos</p>
          </div>
          {canUpgrade && (
            <button
              onClick={() => setShowUpgrade(!showUpgrade)}
              className={`h-8 px-3 rounded-lg flex items-center gap-1.5 text-xs font-medium transition-colors ${
                showUpgrade ? "bg-primary text-primary-foreground" : "bg-primary/10 text-primary hover:bg-primary/20"
              }`}
            >
              <Sparkles className="w-3.5 h-3.5" />
              Upgrade
            </button>
          )}
        </div>
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-hide">
        <div className="p-4 space-y-4">
          <div className="bg-gradient-to-br from-primary/10 to-primary/5 rounded-xl border border-primary/20 p-4 space-y-3">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <Shirt className="w-4 h-4 text-primary" />
                <span className="text-sm font-medium">Capacidade</span>
              </div>
              <span className="text-sm font-bold text-primary">{slotsUsed} / {currentSlots}</span>
            </div>
            <div className="w-full h-2.5 bg-muted/30 rounded-full overflow-hidden">
              <div
                className={`h-full transition-all duration-500 rounded-full ${
                  slotsFull ? "bg-red-500" : slotsUsed >= currentSlots * 0.8 ? "bg-yellow-500" : "bg-primary"
                }`}
                style={{ width: `${Math.min((slotsUsed / currentSlots) * 100, 100)}%` }}
              />
            </div>
            <div className="flex items-center justify-between text-[11px] text-muted-foreground">
              <span>{currentSlots - slotsUsed} slots disponíveis</span>
              <span>Máx: {maxSlots}</span>
            </div>
          </div>

          {showUpgrade && canUpgrade && (
            <div className="bg-muted/20 rounded-xl border border-border p-4 space-y-3">
              <h3 className="text-sm font-semibold">Expandir Slots</h3>

              <div className="flex items-center gap-3">
                <div className="flex items-center gap-2 flex-1">
                  <button
                    onClick={() => setUpgradeAmount(String(Math.max(1, (parseInt(upgradeAmount) || 1) - 1)))}
                    className="w-8 h-8 rounded-lg bg-muted/50 hover:bg-muted flex items-center justify-center text-sm font-bold"
                  >
                    -
                  </button>
                  <Input
                    type="number"
                    value={upgradeAmount}
                    onChange={(e) => {
                      const val = parseInt(e.target.value);
                      if (val > maxSlots - currentSlots) {
                        setUpgradeAmount(String(maxSlots - currentSlots));
                      } else {
                        setUpgradeAmount(e.target.value);
                      }
                    }}
                    className="w-16 h-8 text-center text-sm"
                    min={1}
                    max={maxSlots - currentSlots}
                  />
                  <button
                    onClick={() => setUpgradeAmount(String(Math.min(maxSlots - currentSlots, (parseInt(upgradeAmount) || 1) + 1)))}
                    className="w-8 h-8 rounded-lg bg-muted/50 hover:bg-muted flex items-center justify-center text-sm font-bold"
                  >
                    +
                  </button>
                </div>
                <div className="text-right">
                  <p className="text-lg font-bold text-primary">{formatPrice(upgradeTotal)}</p>
                  {coinsConfig.enabled && (
                    <p className="text-[10px] text-primary/60 flex items-center gap-0.5 justify-end">
                      <Diamond className="w-2.5 h-2.5" />
                      {formatPrice(upgradeTotal)}
                    </p>
                  )}
                </div>
              </div>

              <p className="text-[11px] text-muted-foreground">
                {formatPrice(pricePerSlot)} por slot • {currentSlots} → {currentSlots + (parseInt(upgradeAmount) || 1)} slots
              </p>

              {coinsConfig.enabled && (
                <div className="grid grid-cols-2 gap-2">
                  <button
                    onClick={() => setUpgradeMethod("money")}
                    className={`flex items-center justify-center gap-1.5 py-2 rounded-xl border-2 text-xs font-medium transition-colors ${
                      upgradeMethod === "money" ? "border-primary bg-primary/10 text-primary" : "border-border text-muted-foreground"
                    }`}
                  >
                    <DollarSign className="w-3.5 h-3.5" /> Dinheiro
                  </button>
                  <button
                    onClick={() => setUpgradeMethod("coins")}
                    className={`flex items-center justify-center gap-1.5 py-2 rounded-xl border-2 text-xs font-medium transition-colors ${
                      upgradeMethod === "coins" ? "border-primary bg-primary/10 text-primary" : "border-border text-muted-foreground"
                    }`}
                  >
                    <Diamond className="w-3.5 h-3.5" /> {coinsConfig.label}
                  </button>
                </div>
              )}

              <Button onClick={handleUpgrade} disabled={loading === "upgrade"} className="w-full h-10 rounded-xl font-semibold">
                <Sparkles className="w-4 h-4 mr-2" />
                Comprar Upgrade — {formatPrice(upgradeTotal)}
              </Button>
            </div>
          )}

          <div className="relative">
            <Input
              type="text"
              placeholder={slotsFull ? "Sem slots disponíveis" : "Nome do novo outfit..."}
              value={newName}
              onChange={(e) => setNewName(e.target.value)}
              onKeyDown={(e) => e.key === "Enter" && handleSave()}
              className="h-11 pr-20"
              maxLength={100}
              disabled={slotsFull}
            />
            <Button
              onClick={handleSave}
              disabled={loading === "save" || !newName.trim() || slotsFull}
              size="sm"
              className="absolute right-1.5 top-1.5 h-8 px-3 rounded-lg"
            >
              <Plus className="w-3.5 h-3.5 mr-1" />
              Salvar
            </Button>
          </div>

          <div className="space-y-2">
            <h2 className="text-xs font-semibold text-muted-foreground uppercase tracking-wide">
              Seus Outfits
            </h2>

            {outfits.length > 0 ? (
              outfits.map((outfit) => (
                <div key={outfit.id} className="bg-muted/20 rounded-xl overflow-hidden">
                  {editingId === outfit.id ? (
                    <div className="p-3 flex gap-2">
                      <Input
                        type="text"
                        value={editName}
                        onChange={(e) => setEditName(e.target.value)}
                        onKeyDown={(e) => e.key === "Enter" && handleRename(outfit.id)}
                        className="flex-1 h-9 text-sm"
                        maxLength={100}
                        autoFocus
                      />
                      <Button size="sm" className="h-9 px-3" onClick={() => handleRename(outfit.id)} disabled={loading === `rename-${outfit.id}`}>
                        <Check className="w-3.5 h-3.5" />
                      </Button>
                      <Button size="sm" variant="ghost" className="h-9 px-3" onClick={() => { setEditingId(null); setEditName(""); }}>
                        <X className="w-3.5 h-3.5" />
                      </Button>
                    </div>
                  ) : (
                    <>
                      <div className="px-4 pt-3 pb-2 flex items-center justify-between">
                        <div className="flex items-center gap-2.5">
                          <div className="w-9 h-9 rounded-lg bg-primary/10 flex items-center justify-center">
                            <Shirt className="w-4 h-4 text-primary" />
                          </div>
                          <div>
                            <p className="text-sm font-semibold leading-tight">{outfit.name}</p>
                            <p className="text-[10px] text-muted-foreground">{formatDate(outfit.created_at)}</p>
                          </div>
                        </div>
                        <Button
                          onClick={() => handleApply(outfit.id)}
                          disabled={loading === `apply-${outfit.id}`}
                          size="sm"
                          className="h-8 px-3 rounded-lg text-xs"
                        >
                          <Check className="w-3 h-3 mr-1" />
                          Vestir
                        </Button>
                      </div>
                      <div className="px-3 pb-3 flex gap-1.5">
                        <button
                          onClick={() => { setEditingId(outfit.id); setEditName(outfit.name); }}
                          className="flex-1 flex items-center justify-center gap-1 py-1.5 rounded-lg bg-muted/30 hover:bg-muted/50 transition-colors text-muted-foreground hover:text-foreground text-[10px]"
                        >
                          <Pencil className="w-3 h-3" /> Renomear
                        </button>
                        <button
                          onClick={() => handleUpdate(outfit.id)}
                          disabled={loading === `update-${outfit.id}`}
                          className="flex-1 flex items-center justify-center gap-1 py-1.5 rounded-lg bg-muted/30 hover:bg-muted/50 transition-colors text-muted-foreground hover:text-foreground text-[10px]"
                        >
                          <RefreshCw className="w-3 h-3" /> Atualizar
                        </button>
                        <button
                          onClick={() => handleDelete(outfit.id)}
                          disabled={loading === `delete-${outfit.id}`}
                          className={`flex-1 flex items-center justify-center gap-1 py-1.5 rounded-lg transition-colors text-[10px] ${
                            confirmDeleteId === outfit.id
                              ? "bg-red-500 text-white"
                              : "bg-red-500/10 hover:bg-red-500/20 text-red-500"
                          }`}
                        >
                          <Trash2 className="w-3 h-3" /> {confirmDeleteId === outfit.id ? "Confirmar" : "Deletar"}
                        </button>
                      </div>
                    </>
                  )}
                </div>
              ))
            ) : (
              <div className="flex flex-col items-center justify-center py-12 text-center">
                <div className="w-14 h-14 rounded-full bg-muted/30 flex items-center justify-center mb-3">
                  <Shirt className="w-6 h-6 text-muted-foreground" />
                </div>
                <h3 className="font-semibold text-sm mb-1">Nenhum outfit salvo</h3>
                <p className="text-xs text-muted-foreground max-w-[180px]">
                  Vista a roupa desejada e salve pelo campo acima
                </p>
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}

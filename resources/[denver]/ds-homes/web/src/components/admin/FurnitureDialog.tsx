import { useState, useEffect } from "react";
import { Dialog, DialogContent, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Button } from "@/components/ui/button";
import { trigger } from "@/utils/emit";
import { toast } from "sonner";

export interface FurnitureItem {
  id: number;
  name: string;
  prop: string;
  category: string;
  description: string;
  price: number;
  image: string;
  stock: number;
  currentStock: number;
  unlimited_stock: boolean;
  source: "config" | "custom";
  isOverridden: boolean;
}

interface Props {
  mode: "create" | "edit";
  open: boolean;
  item?: FurnitureItem;
  onClose: () => void;
  onSaved: () => void;
}

interface FormState {
  name: string;
  prop: string;
  category: string;
  description: string;
  price: string;
  image: string;
  stock: string;
  unlimited_stock: boolean;
}

const emptyForm: FormState = {
  name: "",
  prop: "",
  category: "",
  description: "",
  price: "0",
  image: "",
  stock: "0",
  unlimited_stock: false,
};

export function FurnitureDialog({ mode, open, item, onClose, onSaved }: Props) {
  const [form, setForm] = useState<FormState>(emptyForm);
  const [errors, setErrors] = useState<Partial<Record<keyof FormState, string>>>({});
  const [submitting, setSubmitting] = useState(false);

  useEffect(() => {
    if (!open) return;
    if (mode === "edit" && item) {
      setForm({
        name: item.name ?? "",
        prop: item.prop ?? "",
        category: item.category ?? "",
        description: item.description ?? "",
        price: String(item.price ?? 0),
        image: item.image ?? "",
        stock: String(item.stock ?? 0),
        unlimited_stock: !!item.unlimited_stock,
      });
    } else {
      setForm(emptyForm);
    }
    setErrors({});
  }, [open, mode, item]);

  const validate = (): boolean => {
    const e: Partial<Record<keyof FormState, string>> = {};
    if (!form.name.trim()) e.name = "Obrigatório";
    if (mode === "create") {
      if (!form.prop.trim()) e.prop = "Obrigatório";
      else if (!/^[A-Za-z0-9_]+$/.test(form.prop)) e.prop = "Somente letras, números e _";
    }
    if (!form.category.trim()) e.category = "Obrigatório";
    const priceN = Number(form.price);
    if (Number.isNaN(priceN) || priceN < 0 || priceN > 10000000) e.price = "0-10M";
    const stockN = Number(form.stock);
    if (Number.isNaN(stockN) || stockN < 0 || stockN > 999999) e.stock = "0-999999";
    if (form.image && !/^https?:\/\//.test(form.image)) e.image = "http(s)://";
    setErrors(e);
    return Object.keys(e).length === 0;
  };

  const handleSubmit = async () => {
    if (!validate()) return;
    setSubmitting(true);
    try {
      if (mode === "create") {
        const result = await trigger<{ success: boolean; id?: number; message?: string }>(
          "homes:admin:createFurnitureItem",
          {
            name: form.name.trim(),
            prop: form.prop.trim(),
            category: form.category.trim(),
            description: form.description.trim(),
            price: Number(form.price),
            image: form.image.trim(),
            stock: Number(form.stock),
            unlimited_stock: form.unlimited_stock,
          },
          { success: true, id: 99999 },
        );
        if (result?.success) {
          toast.success(result.message || "Item criado");
          onSaved();
          onClose();
        } else {
          toast.error(result?.message || "Erro ao criar");
        }
      } else if (item) {
        const result = await trigger<{ success: boolean; message?: string }>(
          "homes:admin:updateFurnitureItem",
          {
            furnitureId: item.id,
            fields: {
              name: form.name.trim(),
              category: form.category.trim(),
              description: form.description.trim(),
              price: Number(form.price),
              image: form.image.trim(),
              stock: Number(form.stock),
              unlimited_stock: form.unlimited_stock,
            },
          },
          { success: true },
        );
        if (result?.success) {
          toast.success(result.message || "Item atualizado");
          onSaved();
          onClose();
        } else {
          toast.error(result?.message || "Erro ao atualizar");
        }
      }
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <Dialog open={open} onOpenChange={(v) => !v && onClose()}>
      <DialogContent className="max-w-md">
        <DialogHeader>
          <DialogTitle>{mode === "create" ? "Novo item" : `Editar #${item?.id}`}</DialogTitle>
        </DialogHeader>

        <div className="space-y-3">
          <Field label="Nome" error={errors.name}>
            <input
              value={form.name}
              onChange={(e) => setForm({ ...form, name: e.target.value })}
              className="w-full h-9 px-3 bg-muted/30 rounded-lg text-sm outline-none border border-border focus:border-primary"
            />
          </Field>

          <Field label="Prop" error={errors.prop}>
            <input
              value={form.prop}
              disabled={mode === "edit"}
              onChange={(e) => setForm({ ...form, prop: e.target.value })}
              className="w-full h-9 px-3 bg-muted/30 rounded-lg text-sm outline-none border border-border focus:border-primary disabled:opacity-50"
            />
          </Field>

          <Field label="Categoria" error={errors.category}>
            <input
              value={form.category}
              onChange={(e) => setForm({ ...form, category: e.target.value })}
              className="w-full h-9 px-3 bg-muted/30 rounded-lg text-sm outline-none border border-border focus:border-primary"
            />
          </Field>

          <Field label="Descrição">
            <textarea
              value={form.description}
              onChange={(e) => setForm({ ...form, description: e.target.value })}
              rows={2}
              className="w-full px-3 py-2 bg-muted/30 rounded-lg text-sm outline-none border border-border focus:border-primary resize-none"
            />
          </Field>

          <div className="grid grid-cols-2 gap-3">
            <Field label="Preço" error={errors.price}>
              <input
                type="number"
                value={form.price}
                onChange={(e) => setForm({ ...form, price: e.target.value })}
                className="w-full h-9 px-3 bg-muted/30 rounded-lg text-sm outline-none border border-border focus:border-primary"
              />
            </Field>
            <Field label="Estoque" error={errors.stock}>
              <input
                type="number"
                value={form.stock}
                onChange={(e) => setForm({ ...form, stock: e.target.value })}
                className="w-full h-9 px-3 bg-muted/30 rounded-lg text-sm outline-none border border-border focus:border-primary"
              />
            </Field>
          </div>

          <Field label="Imagem (URL)" error={errors.image}>
            <input
              value={form.image}
              onChange={(e) => setForm({ ...form, image: e.target.value })}
              className="w-full h-9 px-3 bg-muted/30 rounded-lg text-sm outline-none border border-border focus:border-primary"
              placeholder="https://"
            />
            {form.image && /^https?:\/\//.test(form.image) && (
              <img
                src={form.image}
                alt="preview"
                className="mt-2 w-16 h-16 rounded-lg object-cover border border-border"
                onError={(e) => {
                  (e.currentTarget as HTMLImageElement).style.display = "none";
                }}
              />
            )}
          </Field>

          <label className="flex items-center gap-2 text-sm">
            <input
              type="checkbox"
              checked={form.unlimited_stock}
              onChange={(e) => setForm({ ...form, unlimited_stock: e.target.checked })}
              className="rounded"
            />
            <span>Estoque ilimitado</span>
          </label>
        </div>

        <div className="flex gap-2 justify-end pt-2">
          <Button variant="ghost" onClick={onClose} disabled={submitting}>
            Cancelar
          </Button>
          <Button onClick={handleSubmit} disabled={submitting}>
            {submitting ? "Salvando..." : "Salvar"}
          </Button>
        </div>
      </DialogContent>
    </Dialog>
  );
}

function Field({ label, error, children }: { label: string; error?: string; children: React.ReactNode }) {
  return (
    <div>
      <div className="flex items-center justify-between mb-1">
        <label className="text-xs text-muted-foreground">{label}</label>
        {error && <span className="text-xs text-red-500">{error}</span>}
      </div>
      {children}
    </div>
  );
}

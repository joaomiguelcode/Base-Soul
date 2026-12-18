import { useState, useEffect, useRef, useCallback } from "react";
import { Search, SlidersHorizontal, Store } from "lucide-react";
import { useNavigate } from "react-router-dom";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { fetchNui } from "@/utils/emit";
import { useLocale } from "../providers/LocaleProvider";

interface ShopFurniture {
  id: number;
  name: string;
  image: string;
  price: number;
  category: string;
  stock: number;
  unlimited_stock: boolean;
}

interface ShopResponse {
  items: ShopFurniture[];
  total: number;
  page: number;
  pages: number;
  limit: number;
}

type SortOption =
  | "name-asc"
  | "name-desc"
  | "price-asc"
  | "price-desc";

const ITEMS_PER_PAGE = 50;

export default function Shop() {
  const navigate = useNavigate();
  const { t } = useLocale();
  const [searchQuery, setSearchQuery] = useState("");
  const [category, setCategory] = useState<string>("");
  const [sortBy, setSortBy] = useState<SortOption>("name-asc");
  const [furniture, setFurniture] = useState<ShopFurniture[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [currentPage, setCurrentPage] = useState(1);
  const [totalPages, setTotalPages] = useState(0);
  const [total, setTotal] = useState(0);
  const observerTarget = useRef<HTMLDivElement>(null);

  const loadFurniture = useCallback(async (page: number, reset = false) => {
    setIsLoading(true);
    try {
      const response = await fetchNui<ShopResponse>("homes:getShopFurniture", {
        page,
        limit: ITEMS_PER_PAGE,
        category: category || undefined,
        search: searchQuery || undefined,
      });

      if (response && response.items) {
        setFurniture(prev => reset ? response.items : [...prev, ...response.items]);
        setCurrentPage(response.page);
        setTotalPages(response.pages);
        setTotal(response.total);
      }
    } catch (error) {
      console.error("Erro ao carregar móveis:", error);
    } finally {
      setIsLoading(false);
    }
  }, [category, searchQuery]);

  useEffect(() => {
    setCurrentPage(1);
    loadFurniture(1, true);
  }, [searchQuery, category]);

  useEffect(() => {
    const observer = new IntersectionObserver(
      (entries) => {
        if (entries[0].isIntersecting && currentPage < totalPages && !isLoading) {
          loadFurniture(currentPage + 1, false);
        }
      },
      { threshold: 0.1 }
    );

    const currentTarget = observerTarget.current;
    if (currentTarget) {
      observer.observe(currentTarget);
    }

    return () => {
      if (currentTarget) {
        observer.unobserve(currentTarget);
      }
    };
  }, [currentPage, totalPages, isLoading, loadFurniture]);

  const sortedFurniture = [...furniture].sort((a, b) => {
    switch (sortBy) {
      case "name-asc":
        return a.name.localeCompare(b.name);
      case "name-desc":
        return b.name.localeCompare(a.name);
      case "price-asc":
        return a.price - b.price;
      case "price-desc":
        return b.price - a.price;
      default:
        return 0;
    }
  });

  const formatPrice = (value: number): string => {
    if (value >= 1000000) {
      return `$${(value / 1000000).toFixed(1)}M`;
    } else if (value >= 1000) {
      return `$${(value / 1000).toFixed(0)}MIL`;
    }
    return `$${value}`;
  };

  if (isLoading && furniture.length === 0) {
    return (
      <div className="flex-1 flex items-center justify-center">
        <p>{t('ui_loading_shop')}</p>
      </div>
    );
  }

  return (
    <div className="flex-1 flex flex-col bg-background">
      <div className="px-5 pt-6 pb-4">
        <h1 className="text-[1.75rem] font-semibold tracking-tight mb-1">
          {t('ui_shop_title')}
        </h1>
        <p className="text-sm text-muted-foreground">
          {t('ui_shop_subtitle')}
        </p>
      </div>

      <div className="px-5 pb-4">
        <div className="relative">
          <Search className="absolute left-4 top-1/2 -translate-y-1/2 w-5 h-5 text-muted-foreground" />
          <input
            type="text"
            placeholder={t('ui_search_furniture')}
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="w-full h-12 pl-12 pr-4 bg-background border border-border rounded-full text-sm placeholder:text-muted-foreground focus:outline-none focus:ring-2 focus:ring-primary/20 transition-shadow"
          />
        </div>
      </div>

      <div className="px-5 pb-3 flex items-center justify-between">
        <p className="text-xs text-muted-foreground font-medium">
          {total}{" "}
          {total === 1 ? t('ui_item_singular') : t('ui_item_plural')}
        </p>
        <Select
          value={sortBy}
          onValueChange={(value) => setSortBy(value as SortOption)}
        >
          <SelectTrigger className="h-8 w-auto gap-2 text-xs font-medium border-none bg-transparent hover:bg-muted/50 transition-colors px-2">
            <SlidersHorizontal className="w-3.5 h-3.5" />
            <SelectValue />
          </SelectTrigger>
          <SelectContent align="end">
            <SelectItem value="name-asc">{t('ui_sort_az')}</SelectItem>
            <SelectItem value="name-desc">{t('ui_sort_za')}</SelectItem>
            <SelectItem value="price-asc">{t('ui_sort_price_asc')}</SelectItem>
            <SelectItem value="price-desc">{t('ui_sort_price_desc')}</SelectItem>
          </SelectContent>
        </Select>
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-hide px-5">
        {sortedFurniture.length > 0 ? (
          <>
            <div className="grid grid-cols-2 gap-x-4 gap-y-6 pb-6">
              {sortedFurniture.map((item) => (
              <button
                key={item.id}
                onClick={() => navigate(`/shop/${item.id}`)}
                className="group text-left"
              >
                <div className="relative aspect-square rounded-xl overflow-hidden bg-muted/30 mb-2">
                  <img
                    src={item.image}
                    alt={item.name}
                    className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300"
                  />
                  {!item.unlimited_stock && (
                    <div className="absolute top-2 right-2 bg-background/90 backdrop-blur-sm text-xs font-medium px-2 py-1 rounded-full">
                      {item.stock > 0 ? (
                        <span className="text-foreground">{item.stock} {t('ui_stock_unit')}</span>
                      ) : (
                        <span className="text-destructive">{t('ui_sold_out')}</span>
                      )}
                    </div>
                  )}
                </div>

                <div className="space-y-1">
                  <h3 className="font-semibold text-sm line-clamp-1 group-hover:text-primary transition-colors">
                    {item.name}
                  </h3>
                  <p className="text-xs text-muted-foreground">{item.category}</p>
                  <p className="text-base font-bold text-primary">{formatPrice(item.price)}</p>
                </div>
              </button>
              ))}
            </div>

            {currentPage < totalPages && (
              <div ref={observerTarget} className="grid grid-cols-2 gap-x-4 gap-y-6 pb-6">
                {Array.from({ length: 4 }).map((_, i) => (
                  <div key={`skeleton-${i}`} className="animate-pulse">
                    <div className="aspect-square rounded-xl bg-muted/30 mb-2" />
                    <div className="space-y-2">
                      <div className="h-4 bg-muted/30 rounded w-3/4" />
                      <div className="h-3 bg-muted/30 rounded w-1/2" />
                      <div className="h-5 bg-muted/30 rounded w-1/3" />
                    </div>
                  </div>
                ))}
              </div>
            )}
          </>
        ) : (
          <div className="flex flex-col items-center justify-center h-64 text-center">
            <div className="w-16 h-16 rounded-full bg-muted/30 flex items-center justify-center mb-3">
              <Store className="w-7 h-7 text-muted-foreground" />
            </div>
            <h3 className="font-semibold text-base mb-1">
              {t('ui_no_item_found')}
            </h3>
            <p className="text-sm text-muted-foreground max-w-[200px]">
              {t('ui_adjust_search')}
            </p>
          </div>
        )}
      </div>
    </div>
  );
}

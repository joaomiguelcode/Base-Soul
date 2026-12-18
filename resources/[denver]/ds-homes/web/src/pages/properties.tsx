import { useState, useCallback, useRef, useEffect, useMemo } from "react";
import { Search, SlidersHorizontal, Heart } from "lucide-react";
import PropertyCard from "@/components/PropertyCard";
import PropertyCardSkeleton from "@/components/PropertyCardSkeleton";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { fetchNui, emit } from "@/utils/emit";
import { isEnvBrowser } from "@/utils/misc";
import { useLocale } from "../providers/LocaleProvider";

interface Property {
  id: number;
  slogan: string;
  name: string;
  price: number;
  bedrooms: number;
  bathrooms: number;
  storage: number;
  image: string;
  type?: string;
  paymentMethods?: string;
}

interface PropertiesResponse {
  items: Property[];
  total: number;
  page: number;
  pages: number;
  limit: number;
}

type SortOption = "name-asc" | "name-desc" | "price-asc" | "price-desc";

const ITEMS_PER_PAGE = 50;

const MOCK_PROPERTIES: PropertiesResponse = {
  items: [
    {
      id: 1,
      slogan: "Mansão Vinewood Hills",
      name: "Vinewood Hills, Los Santos",
      price: 3500000,
      bedrooms: 5,
      bathrooms: 4,
      storage: 600,
      image: "https://cdn.discordapp.com/attachments/1242229775918174288/1433824778246029356/image.png?ex=690618e2&is=6904c762&hm=6cf8c4f179aab399a13d3d6838c8df64f198be8921fcbfc1e83a755d86506f1d&",
      type: "house",
      paymentMethods: "both",
    },
    {
      id: 2,
      slogan: "Apartamento Luxo Centro",
      name: "Downtown, Los Santos",
      price: 1200000,
      bedrooms: 2,
      bathrooms: 2,
      storage: 200,
      image: "https://cdn.discordapp.com/attachments/1242229775918174288/1433824778246029356/image.png?ex=690618e2&is=6904c762&hm=6cf8c4f179aab399a13d3d6838c8df64f198be8921fcbfc1e83a755d86506f1d&",
      type: "apartment",
      paymentMethods: "both",
    },
    {
      id: 3,
      slogan: "Casa Praia Del Perro",
      name: "Del Perro Beach, Los Santos",
      price: 2100000,
      bedrooms: 3,
      bathrooms: 2,
      storage: 350,
      image: "https://cdn.discordapp.com/attachments/1242229775918174288/1433824778246029356/image.png?ex=690618e2&is=6904c762&hm=6cf8c4f179aab399a13d3d6838c8df64f198be8921fcbfc1e83a755d86506f1d&",
      type: "house",
    },
    {
      id: 4,
      slogan: "Cobertura Eclipse Tower",
      name: "Eclipse Towers, Los Santos",
      price: 4800000,
      bedrooms: 4,
      bathrooms: 3,
      storage: 500,
      image: "https://cdn.discordapp.com/attachments/1242229775918174288/1433824778246029356/image.png?ex=690618e2&is=6904c762&hm=6cf8c4f179aab399a13d3d6838c8df64f198be8921fcbfc1e83a755d86506f1d&",
      type: "apartment",
      paymentMethods: "both",
    },
    {
      id: 5,
      slogan: "Casa Paleto Bay",
      name: "Paleto Bay, Blaine County",
      price: 450000,
      bedrooms: 2,
      bathrooms: 1,
      storage: 150,
      image: "https://cdn.discordapp.com/attachments/1242229775918174288/1433824778246029356/image.png?ex=690618e2&is=6904c762&hm=6cf8c4f179aab399a13d3d6838c8df64f198be8921fcbfc1e83a755d86506f1d&",
      type: "house",
    },
    {
      id: 6,
      slogan: "Mansão Richman Glen",
      name: "Richman Glen, Los Santos",
      price: 5200000,
      bedrooms: 6,
      bathrooms: 5,
      storage: 800,
      image: "https://cdn.discordapp.com/attachments/1242229775918174288/1433824778246029356/image.png?ex=690618e2&is=6904c762&hm=6cf8c4f179aab399a13d3d6838c8df64f198be8921fcbfc1e83a755d86506f1d&",
      type: "house",
    },
  ],
  total: 6,
  page: 1,
  pages: 1,
  limit: 50,
};

export default function Properties() {
  const { t } = useLocale();
  const [searchQuery, setSearchQuery] = useState("");
  const [sortBy, setSortBy] = useState<SortOption>("name-asc");
  const [properties, setProperties] = useState<Property[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [currentPage, setCurrentPage] = useState(1);
  const [totalPages, setTotalPages] = useState(0);
  const [total, setTotal] = useState(0);
  const observerTarget = useRef<HTMLDivElement>(null);
  const [favoritesOnly, setFavoritesOnly] = useState(false);

  const { data: favoritesData } = emit<{ favorites: string[] }>(
    "homes:getUserFavorites",
    undefined,
    { favorites: [] }
  );

  const loadProperties = useCallback(async (page: number, reset = false) => {
    setIsLoading(true);
    try {
      let response: PropertiesResponse;

      if (isEnvBrowser()) {
        response = MOCK_PROPERTIES;
      } else {
        response = await fetchNui<PropertiesResponse>("homes:getProperties", {
          page,
          limit: ITEMS_PER_PAGE,
          filters: {
            search: searchQuery || undefined,
          },
        });
      }

      if (response && response.items) {
        setProperties(prev => reset ? response.items : [...prev, ...response.items]);
        setCurrentPage(response.page);
        setTotalPages(response.pages);
        setTotal(response.total);
      }
    } catch (error) {
      console.error("Erro ao carregar propriedades:", error);
    } finally {
      setIsLoading(false);
    }
  }, [searchQuery]);

  useEffect(() => {
    setCurrentPage(1);
    loadProperties(1, true);
  }, [searchQuery]);

  useEffect(() => {
    const observer = new IntersectionObserver(
      (entries) => {
        if (entries[0].isIntersecting && currentPage < totalPages && !isLoading) {
          loadProperties(currentPage + 1, false);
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
  }, [currentPage, totalPages, isLoading, loadProperties]);

  const sortedProperties = useMemo(() => {
    let list = [...properties];
    if (favoritesOnly && favoritesData?.favorites) {
      const favs = favoritesData.favorites.map(f => f.toLowerCase());
      list = list.filter(p => favs.includes(p.name.toLowerCase()));
    }
    return list.sort((a, b) => {
      switch (sortBy) {
        case "name-asc":
          return a.slogan.localeCompare(b.slogan);
        case "name-desc":
          return b.slogan.localeCompare(a.slogan);
        case "price-asc":
          return a.price - b.price;
        case "price-desc":
          return b.price - a.price;
        default:
          return 0;
      }
    });
  }, [properties, sortBy, favoritesOnly, favoritesData]);

  if (isLoading && properties.length === 0) {
    return (
      <div className="flex-1 flex flex-col bg-background">
        <div className="px-5 pt-6 pb-5">
          <div className="h-8 bg-muted/30 rounded w-1/2 mb-2 animate-pulse" />
          <div className="h-4 bg-muted/30 rounded w-1/4 animate-pulse" />
        </div>

        <div className="px-5 pb-4">
          <div className="h-14 bg-muted/30 rounded-full animate-pulse" />
        </div>

        <div className="px-5 pb-3 flex items-center justify-between">
          <div className="h-4 bg-muted/30 rounded w-20 animate-pulse" />
          <div className="h-8 bg-muted/30 rounded w-16 animate-pulse" />
        </div>

        <div className="flex-1 overflow-y-auto scrollbar-hide px-5">
          <div className="grid grid-cols-2 gap-x-4 gap-y-6 pb-6">
            {Array.from({ length: 8 }).map((_, i) => (
              <PropertyCardSkeleton key={i} />
            ))}
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className="flex-1 flex flex-col bg-background">
      <div className="px-5 pt-6 pb-5">
        <h1 className="text-[1.75rem] font-semibold tracking-tight mb-1">{t('ui_properties_title')}</h1>
        <p className="text-sm text-muted-foreground">
          {total} {total === 1 ? t('ui_option_singular') : t('ui_option_plural')}
        </p>
      </div>

      <div className="px-5 pb-4">
        <div className="relative">
          <Search className="absolute left-4 top-1/2 -translate-y-1/2 w-5 h-5 text-muted-foreground" />
          <input
            type="text"
            placeholder={t('ui_search_destination')}
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="w-full h-14 pl-12 pr-4 bg-background border border-border rounded-full text-base placeholder:text-muted-foreground focus:outline-none focus:shadow-lg focus:shadow-black/5 transition-shadow"
          />
        </div>
      </div>

      <div className="px-5 pb-3 flex items-center justify-between">
        <p className="text-xs text-muted-foreground font-medium">
          {favoritesOnly ? `${sortedProperties.length} ${sortedProperties.length === 1 ? t('ui_property_singular') : t('ui_property_plural')}` : `${total} ${total === 1 ? t('ui_property_singular') : t('ui_property_plural')}`}
        </p>
        <div className="flex items-center gap-1">
          <button
            onClick={() => setFavoritesOnly(!favoritesOnly)}
            className={`h-8 w-8 rounded-lg flex items-center justify-center transition-colors ${
              favoritesOnly ? "bg-red-500/15 text-red-500" : "hover:bg-muted/50 text-muted-foreground"
            }`}
          >
            <Heart className={`w-3.5 h-3.5 ${favoritesOnly ? "fill-current" : ""}`} />
          </button>
        <Select value={sortBy} onValueChange={(value) => setSortBy(value as SortOption)}>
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
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-hide px-5">
        {sortedProperties.length > 0 ? (
          <>
            <div className="grid grid-cols-2 gap-x-4 gap-y-6 pb-6">
              {sortedProperties.map((property) => (
                <PropertyCard
                  key={property.id}
                  {...property}
                  isFavorite={favoritesData?.favorites?.some(f => f.toLowerCase() === property.name.toLowerCase()) ?? false}
                />
              ))}
            </div>

            {currentPage < totalPages && (
              <div ref={observerTarget} className="grid grid-cols-2 gap-x-4 gap-y-6 pb-6">
                {Array.from({ length: 4 }).map((_, i) => (
                  <PropertyCardSkeleton key={`skeleton-${i}`} />
                ))}
              </div>
            )}
          </>
        ) : (
          <div className="flex flex-col items-center justify-center h-64 text-center">
            <div className="w-16 h-16 rounded-full bg-muted/30 flex items-center justify-center mb-3">
              <Search className="w-7 h-7 text-muted-foreground" />
            </div>
            <h3 className="font-semibold text-base mb-1">{t('ui_no_property_found')}</h3>
            <p className="text-sm text-muted-foreground max-w-[200px]">
              {t('ui_adjust_search')}
            </p>
          </div>
        )}
      </div>
    </div>
  );
}

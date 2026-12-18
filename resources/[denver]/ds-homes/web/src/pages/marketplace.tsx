import { useState, useMemo } from "react";
import { Search, SlidersHorizontal, Package, Filter } from "lucide-react";
import FurnitureCard from "@/components/FurnitureCard";
import CreateListingDialog, {
  ListingData,
} from "@/components/dialogs/CreateListingDialog";
import ManageListingsDialog from "@/components/dialogs/ManageListingsDialog";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { toast } from "sonner";
import { emit, trigger } from "@/utils/emit";
import { useLocale } from "../providers/LocaleProvider";

interface FurnitureListing {
  id: number;
  name: string;
  image: string;
  price: number;
  seller: string;
  sellerId: number;
  sellerAvatar: string;
  postedDate: string;
  category: string;
  description: string;
}

interface MarketplaceData {
  currentUserId: number;
  listings: FurnitureListing[];
}

const MOCK_MARKETPLACE: MarketplaceData = {
  currentUserId: 1,
  listings: [
    {
      id: 1,
      name: "Sofá 3 Lugares Couro",
      image: "/public/background.png",
      price: 850,
      seller: "João Silva",
      sellerId: 1,
      sellerAvatar: "https://github.com/ruanjkz.png",
      postedDate: "Há 2 dias",
      category: "Sofá",
      description: "Sofá de couro legítimo, muito confortável",
    },
    {
      id: 2,
      name: "Mesa Jantar Madeira Maciça",
      image: "https://github.com/ruanjkz.png",
      price: 1200,
      seller: "Maria Santos",
      sellerId: 2,
      sellerAvatar: "https://github.com/ruanjkz.png",
      postedDate: "Há 1 dia",
      category: "Mesa",
      description: "Mesa de jantar para 6 pessoas",
    },
    {
      id: 3,
      name: "Estante Moderna",
      image: "/public/background.png",
      price: 450,
      seller: "Carlos Oliveira",
      sellerId: 3,
      sellerAvatar: "https://github.com/ruanjkz.png",
      postedDate: "Há 3 horas",
      category: "Estante",
      description: "Estante com 5 prateleiras",
    },
    {
      id: 4,
      name: "Cama King Size",
      image: "https://github.com/ruanjkz.png",
      price: 980,
      seller: "Ana Costa",
      sellerId: 4,
      sellerAvatar: "https://github.com/ruanjkz.png",
      postedDate: "Há 5 dias",
      category: "Cama",
      description: "Cama king size com cabeceira acolchoada",
    },
    {
      id: 5,
      name: "Conjunto 4 Cadeiras",
      image: "/public/background.png",
      price: 320,
      seller: "Pedro Lima",
      sellerId: 5,
      sellerAvatar: "https://github.com/ruanjkz.png",
      postedDate: "Há 1 semana",
      category: "Cadeira",
      description: "Cadeiras estofadas para sala de jantar",
    },
    {
      id: 6,
      name: "Luminária de Piso",
      image: "https://github.com/ruanjkz.png",
      price: 180,
      seller: "Juliana Rocha",
      sellerId: 6,
      sellerAvatar: "https://github.com/ruanjkz.png",
      postedDate: "Há 2 dias",
      category: "Iluminação",
      description: "Luminária moderna com luz ajustável",
    },
  ],
};

type SortOption =
  | "recent"
  | "name-asc"
  | "name-desc"
  | "price-asc"
  | "price-desc";

export default function Marketplace() {
  const { t } = useLocale();
  const [searchQuery, setSearchQuery] = useState("");
  const [sortBy, setSortBy] = useState<SortOption>("recent");

  const { data: marketplaceData, isLoading, refetch } = emit<MarketplaceData>(
    "homes:getMarketplace",
    undefined,
    MOCK_MARKETPLACE
  );

  const formatPrice = (value: number): string => {
    if (value >= 1000000) {
      return `$${(value / 1000000).toFixed(1)}M`;
    } else if (value >= 1000) {
      return `$${(value / 1000).toFixed(0)}MIL`;
    }
    return `$${value}`;
  };

  const currentUserId = marketplaceData?.currentUserId || 0;
  const listings = marketplaceData?.listings || [];
  const userListings = listings.filter((l) => l.sellerId === currentUserId);

  const filteredListings = useMemo(() => {
    let filtered = listings.filter((listing) => {
      const matchesSearch =
        listing.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
        listing.category.toLowerCase().includes(searchQuery.toLowerCase()) ||
        listing.seller.toLowerCase().includes(searchQuery.toLowerCase());

      return matchesSearch;
    });

    filtered.sort((a, b) => {
      switch (sortBy) {
        case "recent":
          return b.id - a.id;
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

    return filtered;
  }, [searchQuery, sortBy, listings]);

  if (isLoading || !marketplaceData) {
    return (
      <div className="flex-1 flex items-center justify-center">
        <p>{t('ui_loading_marketplace')}</p>
      </div>
    );
  }

  const handleCreateListing = (data: ListingData) => {
    trigger("homes:createListing", {
      furnitureProp: data.furnitureProp,
      price: data.price,
    });
    toast.success(t('ui_listing_published'));
    setTimeout(() => {
      refetch();
    }, 100);
  };

  const handleEditListing = (id: number, newPrice: number) => {
    trigger("homes:editListing", {
      listingId: id,
      newPrice,
    });
    toast.success(t('ui_price_updated'));
    setTimeout(() => {
      refetch();
    }, 100);
  };

  const handleDeleteListing = (id: number) => {
    trigger("homes:deleteListing", {
      listingId: id,
    });
    toast.error(t('ui_listing_cancelled'));
    setTimeout(() => {
      refetch();
    }, 100);
  };

  return (
    <div className="flex-1 flex flex-col bg-background">
      <div className="px-5 pt-6 pb-4">
        <h1 className="text-[1.75rem] font-semibold tracking-tight mb-1">
          {t('ui_marketplace_title')}
        </h1>
        <p className="text-sm text-muted-foreground">
          {t('ui_marketplace_subtitle')}
        </p>
      </div>

      <div className="px-5 pb-4 space-y-3">
        <CreateListingDialog onConfirm={handleCreateListing} />
        <ManageListingsDialog
          listings={userListings}
          onEdit={handleEditListing}
          onDelete={handleDeleteListing}
        />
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
          {filteredListings.length}{" "}
          {filteredListings.length === 1 ? t('ui_listing_singular') : t('ui_listing_plural')}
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
            <SelectItem value="recent">{t('ui_sort_recent')}</SelectItem>
            <SelectItem value="name-asc">{t('ui_sort_az')}</SelectItem>
            <SelectItem value="name-desc">{t('ui_sort_za')}</SelectItem>
            <SelectItem value="price-asc">{t('ui_sort_price_asc')}</SelectItem>
            <SelectItem value="price-desc">{t('ui_sort_price_desc')}</SelectItem>
          </SelectContent>
        </Select>
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-hide px-5">
        {filteredListings.length > 0 ? (
          <div className="grid grid-cols-2 gap-x-4 gap-y-6 pb-6">
            {filteredListings.map((listing) => (
              <FurnitureCard key={listing.id} {...listing} />
            ))}
          </div>
        ) : (
          <div className="flex flex-col items-center justify-center h-64 text-center">
            <div className="w-16 h-16 rounded-full bg-muted/30 flex items-center justify-center mb-3">
              <Package className="w-7 h-7 text-muted-foreground" />
            </div>
            <h3 className="font-semibold text-base mb-1">
              {t('ui_no_listing_found')}
            </h3>
            <p className="text-sm text-muted-foreground max-w-[200px]">
              {t('ui_adjust_search_filters')}
            </p>
          </div>
        )}
      </div>
    </div>
  );
}

import { User, Home, DollarSign, Wallet, Bell, Settings } from "lucide-react";
import { useState } from "react";
import UserPropertyCard from "@/components/UserPropertyCard";
import { emit, trigger } from "@/utils/emit";
import { Button } from "@/components/ui/button";
import { toast } from "sonner";
import { useNavigate } from "react-router-dom";
import { useLocale } from "../providers/LocaleProvider";

interface UserProperty {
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
  ownerId?: number;
  type?: string;
  intercomNumber?: number;
  hasGarage?: boolean;
  garagePrice?: number;
}

interface UserData {
  id: number;
  name: string;
  avatar: string;
  properties: UserProperty[];
  salesBalance: number;
}

export default function Profile() {
  const { t } = useLocale();
  const navigate = useNavigate();
  const { data: userData, isLoading, refetch } = emit<UserData>(
    "homes:getUserProfile",
    undefined,
    {
      id: 1337,
      name: "Esquacilas Garibaldo",
      avatar: "https://r2.fivemanage.com/zuNP8M3OTJiHHAE1o628U/9d164e4e074d11ce4de0a508914537a8.jpg",
      salesBalance: 0,
      properties: [
        {
          id: 1,
          slogan: "Mansão Praia",
          name: "Long Beach, California",
          price: 2800000,
          bedrooms: 4,
          bathrooms: 3,
          storage: 500,
          image: "https://cdn.discordapp.com/attachments/1242229775918174288/1433824778246029356/image.png?ex=690618e2&is=6904c762&hm=6cf8c4f179aab399a13d3d6838c8df64f198be8921fcbfc1e83a755d86506f1d&",
          purchaseDate: "15 Jan 2024",
          iptuValue: 5000,
          iptuExpiration: Math.floor(Date.now() / 1000) + (10 * 24 * 60 * 60),
          needsIptu: true,
        },
        // {
        //   id: 2,
        //   slogan: "Casa Moderna Downtown",
        //   name: "Los Angeles, California",
        //   price: 1500000,
        //   bedrooms: 3,
        //   bathrooms: 2,
        //   storage: 300,
        //   image: "https://github.com/ruanjkz.png",
        //   purchaseDate: "03 Mar 2024",
        //   iptuValue: 3000,
        //   iptuExpiration: Math.floor(Date.now() / 1000) - (2 * 24 * 60 * 60),
        //   needsIptu: true,
        // },
      ],
    }
  );

  const formatPrice = (value: number): string => {
    if (value >= 1000000) {
      return `$${(value / 1000000).toFixed(1)}M`;
    } else if (value >= 1000) {
      return `$${(value / 1000).toFixed(0)}MIL`;
    }
    return `$${value}`;
  };

  const handleWithdraw = async () => {
    const result = await trigger("homes:withdrawSalesBalance", undefined);

    if (result?.success) {
      toast.success(result.message || t('ui_balance_withdrawn'));
      refetch();
    } else {
      toast.error(result?.message || t('ui_error_withdraw'));
    }
  };

  if (isLoading || !userData) {
    return (
      <div className="flex-1 flex items-center justify-center">
        <p>{t('ui_loading_profile')}</p>
      </div>
    );
  }

  const properties = userData.properties;

  return (
    <div className="flex-1 flex flex-col bg-background">
      <div className="px-5 pt-6 pb-5">
        <div className="flex items-center gap-4 mb-6">
          <div className="w-12 h-12 rounded-full bg-gradient-to-br from-primary/20 to-primary/10 flex items-center justify-center">
            <User className="w-6 h-6 text-primary" />
          </div>
          <div className="flex-1">
            <h1 className="text-xl font-semibold tracking-tight mb-0.5">
              {userData.name}
            </h1>
            <p className="text-sm text-muted-foreground">ID: {userData.id}</p>
          </div>
          <div className="flex items-center gap-2">
            <button
              onClick={() => navigate("/notifications")}
              className="w-10 h-10 rounded-full bg-muted/30 flex items-center justify-center hover:bg-muted/50 transition-colors"
            >
              <Bell className="w-5 h-5 text-muted-foreground" />
            </button>
            <button
              onClick={() => navigate("/settings")}
              className="w-10 h-10 rounded-full bg-muted/30 flex items-center justify-center hover:bg-muted/50 transition-colors"
            >
              <Settings className="w-5 h-5 text-muted-foreground" />
            </button>
          </div>
        </div>

        <div className="grid grid-cols-2 gap-3">
          <div className="p-4 bg-muted/30 rounded-xl">
            <div className="flex items-center gap-2 mb-1">
              <Home className="w-4 h-4 text-primary" />
              <span className="text-xs font-medium text-muted-foreground">
                {t('ui_properties_label')}
              </span>
            </div>
            <p className="text-2xl font-semibold">{properties.length}</p>
          </div>
          <div className="p-4 bg-muted/30 rounded-xl">
            <div className="flex items-center gap-2 mb-1">
              <DollarSign className="w-4 h-4 text-primary" />
              <span className="text-xs font-medium text-muted-foreground">
                {t('ui_total_value')}
              </span>
            </div>
            <p className="text-2xl font-semibold">
              {formatPrice(properties.reduce((acc, p) => acc + p.price, 0))}
            </p>
          </div>
        </div>

        <div className="mt-4 p-4 bg-gradient-to-br from-primary/10 to-primary/5 rounded-xl border border-primary/20">
          <div className="flex items-center justify-between mb-3">
            <div className="flex items-center gap-2">
              <Wallet className="w-4 h-4 text-primary" />
              <span className="text-xs font-medium text-muted-foreground">
                {t('ui_sales_balance')}
              </span>
            </div>
          </div>
          <div className="flex items-end justify-between">
            <p className="text-2xl font-semibold text-primary">
              {formatPrice(userData.salesBalance || 0)}
            </p>
            <Button
              onClick={handleWithdraw}
              disabled={!userData.salesBalance || userData.salesBalance <= 0}
              size="sm"
              className="h-8 text-xs"
            >
              {t('ui_withdraw')}
            </Button>
          </div>
        </div>
      </div>

      <div className="h-2 bg-muted/30" />

      <div className="flex-1 overflow-y-auto scrollbar-hide px-5 py-5">
        <h2 className="text-base font-semibold mb-4">{t('ui_my_properties')}</h2>
        {properties.length > 0 ? (
          <div className="space-y-4 pb-4">
            {properties.map((property) => (
              <UserPropertyCard key={property.id} {...property} onUpdate={refetch} />
            ))}
          </div>
        ) : (
          <div className="flex flex-col items-center justify-center h-64 text-center">
            <div className="w-16 h-16 rounded-full bg-muted/30 flex items-center justify-center mb-3">
              <Home className="w-7 h-7 text-muted-foreground" />
            </div>
            <h3 className="font-semibold text-base mb-1">
              {t('ui_no_properties')}
            </h3>
            <p className="text-sm text-muted-foreground max-w-[200px]">
              {t('ui_no_properties_hint')}
            </p>
          </div>
        )}
      </div>
    </div>
  );
}

import { Home, User, ShoppingBag, Store, Package, Key } from "lucide-react";
import { useNavigate, useLocation } from "react-router-dom";
import { motion } from "framer-motion";
import { useLocale } from "../providers/LocaleProvider";

interface DockItem {
  id: string;
  icon: React.ElementType;
  label: string;
  path: string;
}

export default function IOSDock() {
  const navigate = useNavigate();
  const location = useLocation();
  const { t } = useLocale();

  const dockItems: DockItem[] = [
    { id: "home", icon: Home, label: t('nav_home'), path: "/" },
    { id: "shop", icon: Store, label: t('nav_shop'), path: "/shop" },
    { id: "marketplace", icon: ShoppingBag, label: t('nav_marketplace'), path: "/marketplace" },
    { id: "furniture", icon: Package, label: t('nav_inventory'), path: "/furniture-inventory" },
    { id: "rentals", icon: Key, label: t('nav_rentals'), path: "/rentals" },
    { id: "profile", icon: User, label: t('nav_profile'), path: "/profile" },
  ];

  const isActive = (path: string) => {
    if (path === "/" && location.pathname === "/") return true;
    if (path !== "/" && location.pathname.startsWith(path)) return true;
    return false;
  };

  return (
    <div className="absolute bottom-2 left-1/2 -translate-x-1/2 z-50 w-[calc(100%-1rem)]">
      <motion.div
        initial={{ y: 100, opacity: 0 }}
        animate={{ y: 0, opacity: 1 }}
        transition={{ type: "spring", stiffness: 260, damping: 20 }}
        className="backdrop-blur-2xl bg-background/60 border border-border/50 rounded-[1.75rem] px-3 py-2.5 shadow-2xl"
      >
        <div className="flex items-center justify-around gap-1">
          {dockItems.map((item) => {
            const Icon = item.icon;
            const active = isActive(item.path);

            return (
              <motion.button
                key={item.id}
                onClick={() => navigate(item.path)}
                whileHover={{ scale: 1.15, y: -4 }}
                whileTap={{ scale: 0.95 }}
                transition={{ type: "spring", stiffness: 400, damping: 17 }}
                className="relative flex flex-col items-center justify-center p-2.5 rounded-2xl group"
              >
                {active && (
                  <motion.div
                    layoutId="active-bg"
                    className="absolute inset-0 bg-primary/10 rounded-2xl"
                    transition={{ type: "spring", stiffness: 380, damping: 30 }}
                  />
                )}

                <div className="relative z-10">
                  <Icon
                    className={`w-6 h-6 transition-colors ${active
                        ? "text-primary"
                        : "text-muted-foreground group-hover:text-foreground"
                      }`}
                  />
                </div>

                <motion.span
                  initial={{ opacity: 0, y: 10 }}
                  whileHover={{ opacity: 1, y: -2 }}
                  className="absolute -bottom-8 text-[10px] font-medium text-foreground bg-background/90 backdrop-blur-sm px-2 py-1 rounded-md whitespace-nowrap opacity-0 group-hover:opacity-100 transition-opacity pointer-events-none"
                >
                  {item.label}
                </motion.span>

                {active && (
                  <motion.div
                    layoutId="active-dot"
                    className="absolute -bottom-1 w-1 h-1 bg-primary rounded-full"
                    transition={{ type: "spring", stiffness: 380, damping: 30 }}
                  />
                )}
              </motion.button>
            );
          })}
        </div>
      </motion.div>
    </div>
  );
}

import { Bell, Trash2, Check, AlertTriangle, Home, CreditCard, UserCheck, ChevronLeft } from "lucide-react";
import { Button } from "@/components/ui/button";
import { emit, trigger } from "@/utils/emit";
import { toast } from "sonner";
import { useNavigate } from "react-router-dom";
import { useLocale } from "../providers/LocaleProvider";
import { motion, AnimatePresence } from "framer-motion";
import { useQueryClient } from "@tanstack/react-query";

interface Notification {
  id: number;
  type: string;
  message: string;
  data?: string;
  read_at: number | null;
  created_at: number;
}

const typeIcons: Record<string, React.ElementType> = {
  sucesso: Check,
  negado: AlertTriangle,
  aviso: Bell,
  entry: UserCheck,
  robbery: AlertTriangle,
  iptu: CreditCard,
  rental: Home,
  financing: CreditCard,
};

const typeColors: Record<string, string> = {
  sucesso: "text-green-500 bg-green-500/10",
  negado: "text-red-500 bg-red-500/10",
  aviso: "text-yellow-500 bg-yellow-500/10",
  entry: "text-blue-500 bg-blue-500/10",
  robbery: "text-red-500 bg-red-500/10",
  iptu: "text-orange-500 bg-orange-500/10",
  rental: "text-primary bg-primary/10",
  financing: "text-purple-500 bg-purple-500/10",
};

export default function Notifications() {
  const { t } = useLocale();
  const navigate = useNavigate();
  const queryClient = useQueryClient();

  const { data: notifications, isLoading } = emit<Notification[]>(
    "homes:getNotifications",
    undefined,
    []
  );

  const formatTime = (timestamp: number): string => {
    const now = Math.floor(Date.now() / 1000);
    const diff = now - timestamp;

    if (diff < 60) return t("ui_time_just_now");
    if (diff < 3600) return t("ui_time_minutes_ago").replace("%d", String(Math.floor(diff / 60)));
    if (diff < 86400) return t("ui_time_hours_ago").replace("%d", String(Math.floor(diff / 3600)));
    return t("ui_time_days_ago").replace("%d", String(Math.floor(diff / 86400)));
  };

  const handleMarkRead = async (notificationId: number) => {
    const result = await trigger("homes:markNotificationRead", { notificationId });
    if (result) {
      queryClient.invalidateQueries({ queryKey: ["homes:getNotifications"] });
    }
  };

  const handleClearAll = async () => {
    const result = await trigger("homes:clearNotifications", {});
    if (result?.success) {
      toast.success(result.message);
      queryClient.invalidateQueries({ queryKey: ["homes:getNotifications"] });
    } else {
      toast.error(result?.message);
    }
  };

  if (isLoading) {
    return (
      <div className="flex-1 flex items-center justify-center">
        <p>{t("ui_loading_notifications")}</p>
      </div>
    );
  }

  const items = notifications || [];

  return (
    <div className="flex-1 flex flex-col bg-background">
      <div className="px-5 pt-6 pb-4">
        <div className="flex items-center gap-3 mb-1">
          <button
            onClick={() => navigate("/")}
            className="w-8 h-8 rounded-full bg-muted/50 flex items-center justify-center"
          >
            <ChevronLeft className="w-4 h-4" />
          </button>
          <div className="flex-1">
            <h1 className="text-xl font-semibold tracking-tight">{t("ui_notifications_title")}</h1>
            <p className="text-xs text-muted-foreground">{t("ui_notifications_subtitle")}</p>
          </div>
          {items.length > 0 && (
            <Button variant="ghost" size="sm" className="h-8 text-xs text-red-500" onClick={handleClearAll}>
              <Trash2 className="w-3.5 h-3.5 mr-1" />
              {t("ui_clear_all")}
            </Button>
          )}
        </div>
      </div>

      <div className="h-px bg-border" />

      <div className="flex-1 overflow-y-auto scrollbar-hide px-5 py-4">
        {items.length > 0 ? (
          <AnimatePresence>
            <div className="space-y-2.5">
              {items.map((notification, index) => {
                const Icon = typeIcons[notification.type] || Bell;
                const colorClass = typeColors[notification.type] || "text-muted-foreground bg-muted/30";
                const isRead = notification.read_at !== null;

                return (
                  <motion.div
                    key={notification.id}
                    initial={{ opacity: 0, y: 10 }}
                    animate={{ opacity: 1, y: 0 }}
                    exit={{ opacity: 0, x: -100 }}
                    transition={{ delay: index * 0.03 }}
                    onClick={() => !isRead && handleMarkRead(notification.id)}
                    className={`flex gap-3 p-3.5 rounded-xl transition-all cursor-pointer ${
                      isRead ? "bg-muted/10 opacity-60" : "bg-muted/20 hover:bg-muted/30"
                    }`}
                  >
                    <div className={`w-9 h-9 rounded-full flex items-center justify-center flex-shrink-0 ${colorClass}`}>
                      <Icon className="w-4 h-4" />
                    </div>
                    <div className="flex-1 min-w-0">
                      <p className={`text-sm leading-snug ${isRead ? "text-muted-foreground" : "font-medium"}`}>
                        {notification.message}
                      </p>
                      <span className="text-[10px] text-muted-foreground mt-1 block">
                        {formatTime(notification.created_at)}
                      </span>
                    </div>
                    {!isRead && <div className="w-2 h-2 bg-primary rounded-full flex-shrink-0 mt-2" />}
                  </motion.div>
                );
              })}
            </div>
          </AnimatePresence>
        ) : (
          <div className="flex flex-col items-center justify-center h-64 text-center">
            <div className="w-16 h-16 rounded-full bg-muted/30 flex items-center justify-center mb-3">
              <Bell className="w-7 h-7 text-muted-foreground" />
            </div>
            <h3 className="font-semibold text-base mb-1">{t("ui_no_notifications")}</h3>
            <p className="text-sm text-muted-foreground max-w-[200px]">{t("ui_no_notifications_hint")}</p>
          </div>
        )}
      </div>
    </div>
  );
}

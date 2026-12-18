import { useTheme } from "@/components/ui/theme-provider";
import { Bell, Moon, Globe, Lock, Info, ChevronRight } from "lucide-react";
import { useEffect, useState } from "react";
import { toast } from "sonner";
import { useLocale } from "../providers/LocaleProvider";

interface SettingItem {
  id: string;
  icon: React.ElementType;
  label: string;
  description?: string;
  type: "toggle" | "link";
  value?: boolean;
}

export default function Settings() {
  const { setTheme, theme } = useTheme();
  const { t } = useLocale();
  const [settings, setSettings] = useState<Record<string, boolean>>({
    notifications: true,
    darkMode: false,
  });

  useEffect(() => {
    setSettings({
      notifications: true,
      darkMode: theme === "dark",
    });
  }, [theme])

  const toggleSetting = (id: string) => {
    const newValue = !settings[id];

    setSettings((prev) => ({
      ...prev,
      [id]: newValue,
    }));

    if (id === "notifications") {
      if (newValue) {
        toast.success(t('ui_notifications_enabled'));
      } else {
        toast.info(t('ui_notifications_disabled'));
      }
    } else if (id === "darkMode") {
      if (newValue) {
        setTheme("dark");
        toast.success(t('ui_dark_mode_enabled'));
      } else {
        setTheme("light");
        toast.info(t('ui_dark_mode_disabled'));
      }
    }
  };

  const settingSections = [
    {
      title: t('ui_section_preferences'),
      items: [
        {
          id: "darkMode",
          icon: Moon,
          label: t('ui_dark_mode'),
          description: t('ui_dark_mode_desc'),
          type: "toggle" as const,
          value: settings.darkMode,
        },
      ],
    },
    {
      title: t('ui_section_about'),
      items: [
        {
          id: "about",
          icon: Info,
          label: t('ui_about_app'),
          description: t('ui_version'),
          type: "link" as const,
        },
      ],
    },
  ];

  return (
    <div className="flex-1 flex flex-col bg-background">
      <div className="px-5 pt-6 pb-5">
        <h1 className="text-[1.75rem] font-semibold tracking-tight mb-1">
          {t('ui_settings_title')}
        </h1>
        <p className="text-sm text-muted-foreground">
          {t('ui_settings_subtitle')}
        </p>
      </div>

      <div className="flex-1 overflow-y-auto scrollbar-hide">
        {settingSections.map((section, sectionIndex) => (
          <div key={section.title}>
            <div className="px-5 py-3">
              <h2 className="text-xs font-semibold uppercase tracking-wider text-muted-foreground">
                {section.title}
              </h2>
            </div>

            <div className="px-5 pb-2">
              <div className="bg-muted/30 rounded-2xl overflow-hidden">
                {section.items.map((item, index) => {
                  const Icon = item.icon;
                  const isLast = index === section.items.length - 1;

                  return (
                    <div key={item.id}>
                      <button
                        onClick={() => {
                          if (item.type === "toggle") {
                            toggleSetting(item.id);
                          }
                        }}
                        className="w-full flex items-center gap-3 p-4 hover:bg-muted/50 transition-colors"
                      >
                        <div className="w-8 h-8 rounded-full bg-primary/10 flex items-center justify-center flex-shrink-0">
                          <Icon className="w-4 h-4 text-primary" />
                        </div>

                        <div className="flex-1 text-left">
                          <div className="text-sm font-medium">
                            {item.label}
                          </div>
                          {item.description && (
                            <div className="text-xs text-muted-foreground">
                              {item.description}
                            </div>
                          )}
                        </div>

                        {item.type === "toggle" && (
                          <div
                            className={`relative w-12 h-7 rounded-full transition-colors ${item.value
                              ? "bg-primary"
                              : "bg-muted-foreground/20"
                              }`}
                          >
                            <div
                              className={`absolute top-1 w-5 h-5 rounded-full bg-white shadow-sm transition-transform ${item.value
                                ? "translate-x-6"
                                : "translate-x-1"
                                }`}
                            />
                          </div>
                        )}
                        {item.type === "link" && (
                          <ChevronRight className="w-5 h-5 text-muted-foreground" />
                        )}
                      </button>
                      {!isLast && (
                        <div className="h-px bg-border/50 ml-16" />
                      )}
                    </div>
                  );
                })}
              </div>
            </div>
          </div>
        ))}

        <div className="px-5 py-8 text-center">
          <p className="text-xs text-muted-foreground">
            {t('ui_copyright')}
          </p>
          <p className="text-xs text-muted-foreground mt-1">
            {t('ui_version')}
          </p>
        </div>
      </div>
    </div>
  );
}

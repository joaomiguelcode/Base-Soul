import { motion, AnimatePresence } from "framer-motion";
import { CheckCircle2, XCircle, Info, AlertCircle } from "lucide-react";
import { useEffect } from "react";

export type ToastType = "success" | "error" | "info" | "warning";

interface IOSToastProps {
  message: string;
  type: ToastType;
  isVisible: boolean;
  onClose: () => void;
  duration?: number;
}

const toastConfig = {
  success: {
    icon: CheckCircle2,
    bgColor: "bg-green-500/95",
    textColor: "text-white",
  },
  error: {
    icon: XCircle,
    bgColor: "bg-red-500/95",
    textColor: "text-white",
  },
  info: {
    icon: Info,
    bgColor: "bg-blue-500/95",
    textColor: "text-white",
  },
  warning: {
    icon: AlertCircle,
    bgColor: "bg-orange-500/95",
    textColor: "text-white",
  },
};

export function IOSToast({
  message,
  type,
  isVisible,
  onClose,
  duration = 3000,
}: IOSToastProps) {
  const config = toastConfig[type];
  const Icon = config.icon;

  useEffect(() => {
    if (isVisible) {
      const timer = setTimeout(() => {
        onClose();
      }, duration);

      return () => clearTimeout(timer);
    }
  }, [isVisible, duration, onClose]);

  return (
    <AnimatePresence>
      {isVisible && (
        <div className="absolute top-3 left-0 right-0 z-[100] flex justify-center px-4">
          <motion.div
            initial={{ opacity: 0, scale: 0.9, y: -10 }}
            animate={{ opacity: 1, scale: 1, y: 0 }}
            exit={{ opacity: 0, scale: 0.9, y: -10 }}
            transition={{
              type: "spring",
              stiffness: 500,
              damping: 30,
            }}
            className={`${config.bgColor} ${config.textColor} backdrop-blur-xl shadow-2xl rounded-2xl p-3 flex items-center gap-2.5`}
          >
            <Icon className="w-5 h-5 flex-shrink-0" />
            <p className="text-xs font-semibold">{message}</p>
          </motion.div>
        </div>
      )}
    </AnimatePresence>
  );
}

// Hook para usar toasts
import { useState, useCallback } from "react";

interface ToastState {
  message: string;
  type: ToastType;
  isVisible: boolean;
}

export function useIOSToast() {
  const [toast, setToast] = useState<ToastState>({
    message: "",
    type: "success",
    isVisible: false,
  });

  const showToast = useCallback(
    (message: string, type: ToastType = "success") => {
      setToast({
        message,
        type,
        isVisible: true,
      });
    },
    []
  );

  const hideToast = useCallback(() => {
    setToast((prev) => ({ ...prev, isVisible: false }));
  }, []);

  const ToastComponent = (
    <IOSToast
      message={toast.message}
      type={toast.type}
      isVisible={toast.isVisible}
      onClose={hideToast}
    />
  );

  return {
    showToast,
    hideToast,
    ToastComponent,
  };
}

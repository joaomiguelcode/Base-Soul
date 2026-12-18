import { AnimatePresence, MotionConfig, motion } from 'framer-motion';
import { X } from 'lucide-react';
import React, {
  createContext,
  useContext,
  useEffect,
  useId,
  useRef,
  useState,
  type ReactNode,
} from 'react';
import { createPortal } from 'react-dom';
import { useClickOutside } from '@/hooks/useClickOutside';

interface MorphingDialogContextType {
  isOpen: boolean;
  setIsOpen: (isOpen: boolean) => void;
  uniqueId: string;
  triggerRef: React.RefObject<HTMLDivElement>;
}

const MorphingDialogContext = createContext<
  MorphingDialogContextType | undefined
>(undefined);

function useMorphingDialog() {
  const context = useContext(MorphingDialogContext);
  if (!context) {
    throw new Error(
      'useMorphingDialog must be used within a MorphingDialogProvider'
    );
  }
  return context;
}

type MorphingDialogProviderProps = {
  children: ReactNode;
  transition?: {
    type: 'spring' | 'tween';
    bounce?: number;
    duration?: number;
  };
  containerId?: string;
};

function MorphingDialogProvider({
  children,
  transition,
}: MorphingDialogProviderProps) {
  const [isOpen, setIsOpen] = useState(false);
  const uniqueId = useId();
  const triggerRef = useRef<HTMLDivElement>(null);

  return (
    <MorphingDialogContext.Provider
      value={{ isOpen, setIsOpen, uniqueId, triggerRef }}
    >
      <MotionConfig transition={transition}>{children}</MotionConfig>
    </MorphingDialogContext.Provider>
  );
}

type MorphingDialogProps = {
  children: ReactNode;
  transition?: {
    type: 'spring' | 'tween';
    bounce?: number;
    duration?: number;
  };
  containerId?: string;
  closeOnClickOutside?: boolean;
};

function MorphingDialog({ children, transition, containerId, closeOnClickOutside = true }: MorphingDialogProps) {
  return (
    <MorphingDialogProvider transition={transition}>
      <MorphingDialogContainerIdContext.Provider value={containerId}>
        <CloseOnClickOutsideContext.Provider value={closeOnClickOutside}>
          {children}
        </CloseOnClickOutsideContext.Provider>
      </MorphingDialogContainerIdContext.Provider>
    </MorphingDialogProvider>
  );
}

const MorphingDialogContainerIdContext = createContext<string | undefined>(undefined);

function useContainerId() {
  return useContext(MorphingDialogContainerIdContext);
}

const CloseOnClickOutsideContext = createContext<boolean>(true);

function useCloseOnClickOutside() {
  return useContext(CloseOnClickOutsideContext);
}

type MorphingDialogTriggerProps = {
  children: ReactNode;
  className?: string;
};

function MorphingDialogTrigger({
  children,
  className,
}: MorphingDialogTriggerProps) {
  const { setIsOpen, uniqueId, triggerRef } = useMorphingDialog();

  const handleClick = () => {
    setIsOpen(true);
  };

  return (
    <motion.div
      ref={triggerRef}
      layoutId={`dialog-${uniqueId}`}
      className={className}
      onClick={handleClick}
      style={{ borderRadius: '12px' }}
    >
      {children}
    </motion.div>
  );
}

type MorphingDialogContentProps = {
  children: ReactNode;
  className?: string;
};

function MorphingDialogContent({
  children,
  className,
}: MorphingDialogContentProps) {
  const { isOpen, setIsOpen, uniqueId } = useMorphingDialog();
  const closeOnClickOutside = useCloseOnClickOutside();
  const containerRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const handleKeyDown = (event: KeyboardEvent) => {
      if (event.key === 'Escape') {
        setIsOpen(false);
      }
    };

    document.addEventListener('keydown', handleKeyDown);

    return () => {
      document.removeEventListener('keydown', handleKeyDown);
    };
  }, [setIsOpen]);

  useEffect(() => {
    if (isOpen) {
      document.body.style.overflow = 'hidden';
    } else {
      document.body.style.overflow = 'auto';
    }

    return () => {
      document.body.style.overflow = 'auto';
    };
  }, [isOpen]);

  const handleBackdropClick = (e: React.MouseEvent) => {
    if (closeOnClickOutside && e.target === e.currentTarget) {
      setIsOpen(false);
    }
  };

  const handleContentClick = (e: React.MouseEvent) => {
    e.stopPropagation();
  };

  return (
    <MorphingDialogContainer>
      <AnimatePresence initial={false} mode='sync'>
        {isOpen && (
          <>
            <motion.div
              initial={{ opacity: 0 }}
              animate={{ opacity: 1 }}
              exit={{ opacity: 0 }}
              className='absolute inset-0 z-50 bg-black/50 backdrop-blur-sm'
              onClick={handleBackdropClick}
            />
            <div
              className='absolute inset-0 z-50 flex items-center justify-center p-4'
              onClick={handleBackdropClick}
            >
              <motion.div
                ref={containerRef}
                layoutId={`dialog-${uniqueId}`}
                className={className}
                style={{ borderRadius: '24px', display: 'flex', flexDirection: 'column' }}
                role='dialog'
                aria-modal='true'
                onClick={handleContentClick}
              >
                {children}
              </motion.div>
            </div>
          </>
        )}
      </AnimatePresence>
    </MorphingDialogContainer>
  );
}

type MorphingDialogContainerProps = {
  children: ReactNode;
};

function MorphingDialogContainer({ children }: MorphingDialogContainerProps) {
  const containerId = useContainerId();
  const container = containerId
    ? document.getElementById(containerId)
    : document.body;

  if (!container) {
    console.warn(`Container with id "${containerId}" not found, falling back to document.body`);
    return createPortal(children, document.body);
  }

  return createPortal(children, container);
}

type MorphingDialogImageProps = {
  src: string;
  alt: string;
  className?: string;
};

function MorphingDialogImage({
  src,
  alt,
  className,
}: MorphingDialogImageProps) {
  const { uniqueId } = useMorphingDialog();

  return (
    <motion.img
      src={src}
      alt={alt}
      layoutId={`dialog-img-${uniqueId}`}
      className={className}
    />
  );
}

type MorphingDialogTitleProps = {
  children: ReactNode;
  className?: string;
};

function MorphingDialogTitle({
  children,
  className,
}: MorphingDialogTitleProps) {
  const { uniqueId } = useMorphingDialog();

  return (
    <motion.h2
      layoutId={`dialog-title-${uniqueId}`}
      className={className}
    >
      {children}
    </motion.h2>
  );
}

type MorphingDialogSubtitleProps = {
  children: ReactNode;
  className?: string;
};

function MorphingDialogSubtitle({
  children,
  className,
}: MorphingDialogSubtitleProps) {
  const { uniqueId } = useMorphingDialog();

  return (
    <motion.h3
      layoutId={`dialog-subtitle-${uniqueId}`}
      className={className}
    >
      {children}
    </motion.h3>
  );
}

type MorphingDialogDescriptionProps = {
  children: ReactNode;
  className?: string;
  disableLayoutAnimation?: boolean;
  variants?: {
    initial: { opacity: number; scale?: number; y?: number };
    animate: { opacity: number; scale?: number; y?: number };
    exit: { opacity: number; scale?: number; y?: number };
  };
};

function MorphingDialogDescription({
  children,
  className,
  disableLayoutAnimation,
  variants,
}: MorphingDialogDescriptionProps) {
  const { uniqueId } = useMorphingDialog();

  return (
    <motion.div
      layoutId={disableLayoutAnimation ? undefined : `dialog-description-${uniqueId}`}
      variants={variants}
      initial='initial'
      animate='animate'
      exit='exit'
      className={className}
    >
      {children}
    </motion.div>
  );
}

type MorphingDialogCloseProps = {
  className?: string;
  asChild?: boolean;
  children?: ReactNode;
  variants?: {
    initial: { opacity: number };
    animate: { opacity: number };
    exit: { opacity: number; transition?: { duration: number } };
  };
};

function MorphingDialogClose({ className, asChild, children, variants }: MorphingDialogCloseProps) {
  const { setIsOpen } = useMorphingDialog();

  const handleClose = () => {
    setIsOpen(false);
  };

  if (asChild && children) {
    return (
      <div onClick={handleClose}>
        {children}
      </div>
    );
  }

  return (
    <motion.button
      onClick={handleClose}
      type='button'
      aria-label='Close dialog'
      className={className}
      initial='initial'
      animate='animate'
      exit='exit'
      variants={variants}
    >
      <X className='h-5 w-5' />
    </motion.button>
  );
}

export {
  MorphingDialog,
  MorphingDialogTrigger,
  MorphingDialogContent,
  MorphingDialogImage,
  MorphingDialogTitle,
  MorphingDialogSubtitle,
  MorphingDialogDescription,
  MorphingDialogClose,
};

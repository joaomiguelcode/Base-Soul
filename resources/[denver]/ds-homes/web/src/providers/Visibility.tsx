import { useQueryClient } from '@tanstack/react-query';
import clsx from 'clsx';
import { AnimatePresence, motion } from 'framer-motion';
import type React from 'react';
import { type Context, createContext, useContext, useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { observe } from '../hooks/observe';
import { animations } from '../utils/animations';
import { trigger } from '../utils/emit';
import { isEnvBrowser } from '../utils/misc';

type VisibilityProviderValue = {};

const VisibilityContext = createContext<VisibilityProviderValue | null>(null);

export const VisibilityProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const inSmartphone = "android" in Object.fromEntries(new URLSearchParams(location.search).entries());
  const [visible, setVisible] = useState(isEnvBrowser() || inSmartphone);
  observe('open', (data: { route?: string }) => {
    if (data?.route) {
      navigate(data.route);
    } else {
      navigate('/');
    }
    setVisible(true);
  });

  observe('open:chest', (data) => {
    navigate('/chest');
    setVisible(true);
  });

  observe('open:wardrobe', () => {
    navigate('/wardrobe');
    setVisible(true);
  });

  observe('open:intercom', (data) => {
    navigate('/intercom', { state: { buildingName: data.buildingName } });
    setVisible(true);
  });

  observe('update', (data) => {
    queryClient.invalidateQueries({ queryKey: [data] });
  });

  observe('close', () => setVisible(false));

  useEffect(() => {
    if (!visible || inSmartphone) return;

    const keyHandler = (e: KeyboardEvent) => {
      if (e.key === 'Escape') {
        if (!isEnvBrowser()) {
          trigger('close');
          setVisible(false);
        } else setVisible(!visible);
      }
    };

    window.addEventListener('keydown', keyHandler);
    return () => window.removeEventListener('keydown', keyHandler);
  }, [visible]);

  return (
    <VisibilityContext.Provider value={{}}>
      {visible && (
        <div
          className={clsx('w-screen h-screen antialiased bg-cover flex items-center justify-center text-foreground', 'bg-no-repeat bg-center bg-cover')}
        >
          <AnimatePresence>
            {visible && (
              <motion.div className="" variants={animations.fadeIn} initial="initial" animate="animate" exit="exit">
                {children}
              </motion.div>
            )}
          </AnimatePresence>
        </div>
      )}
    </VisibilityContext.Provider>
  );
};

export const useVisibility = () =>
  useContext<VisibilityProviderValue>(VisibilityContext as Context<VisibilityProviderValue>);

import type React from 'react';
import { createContext, useContext, useEffect, useState, useCallback } from 'react';
import { trigger } from '@/utils/emit';
import { isEnvBrowser } from '@/utils/misc';
import ptLocale from '../../../locales/pt.json';

type LocaleData = Record<string, string>;

interface LocaleContextValue {
  t: (key: string, ...args: (string | number)[]) => string;
  locale: LocaleData;
}

const LocaleContext = createContext<LocaleContextValue>({
  t: (key) => key,
  locale: {},
});

export const LocaleProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [locale, setLocale] = useState<LocaleData>(isEnvBrowser() ? ptLocale : {});

  useEffect(() => {
    trigger<LocaleData>('homes:getLocale', {}, ptLocale).then((data) => {
      if (data && typeof data === 'object' && Object.keys(data).length > 0) {
        setLocale(data);
      }
    });
  }, []);

  const t = useCallback((key: string, ...args: (string | number)[]): string => {
    let str = locale[key] || key;
    if (args.length > 0) {
      args.forEach((arg) => {
        str = str.replace(/%[sd]/, String(arg));
      });
    }
    return str;
  }, [locale]);

  return (
    <LocaleContext.Provider value={{ t, locale }}>
      {children}
    </LocaleContext.Provider>
  );
};

export const useLocale = () => useContext(LocaleContext);

'use client';

import {
  createContext,
  useContext,
  useEffect,
  useMemo,
  useState,
  ReactNode,
} from 'react';
import { translations, LanguageCode, Translation } from '@/lib/translations';

const STORAGE_KEY = 'khetora-language';

type LanguageContextValue = {
  language: LanguageCode;
  setLanguage: (lang: LanguageCode) => void;
  t: Translation;
  isReady: boolean;
  showLanguageModal: boolean;
  closeLanguageModal: () => void;
};

const LanguageContext = createContext<LanguageContextValue | undefined>(undefined);

/** Maps each language to its script's font-wrapper class (see .lang-deva /
 * .lang-guru in globals.css), which point --font-display and --font-body
 * at the right loaded font pair for that script. */
export function fontClassFor(language: LanguageCode): string {
  return language === 'pa' ? 'lang-guru' : 'lang-deva';
}

export function LanguageProvider({ children }: { children: ReactNode }) {
  const [language, setLanguageState] = useState<LanguageCode>('en');
  const [isReady, setIsReady] = useState(false);
  const [showLanguageModal, setShowLanguageModal] = useState(false);

  useEffect(() => {
    // Reading persisted language from localStorage is a genuine external-system
    // sync (the store can't be read during SSR), not derived/avoidable state -
    // this is the documented exception to the set-state-in-effect rule.
    const stored = window.localStorage.getItem(STORAGE_KEY) as LanguageCode | null;
    if (stored && translations[stored]) {
      // eslint-disable-next-line react-hooks/set-state-in-effect
      setLanguageState(stored);
    } else {
      setShowLanguageModal(true);
    }
    setIsReady(true);
  }, []);

  const setLanguage = (lang: LanguageCode) => {
    setLanguageState(lang);
    window.localStorage.setItem(STORAGE_KEY, lang);
  };

  const closeLanguageModal = () => setShowLanguageModal(false);

  const value = useMemo(
    () => ({
      language,
      setLanguage,
      t: translations[language],
      isReady,
      showLanguageModal,
      closeLanguageModal,
    }),
    [language, isReady, showLanguageModal]
  );

  return <LanguageContext.Provider value={value}>{children}</LanguageContext.Provider>;
}

export function useLanguage() {
  const context = useContext(LanguageContext);
  if (!context) {
    throw new Error('useLanguage must be used within a LanguageProvider');
  }
  return context;
}
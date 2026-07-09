'use client';

import { useLanguage } from '@/context/LanguageContext';
import { LANGUAGE_LABELS, LanguageCode } from '@/lib/translations';
import { SproutIcon } from './icons';

const LANGUAGE_ORDER: LanguageCode[] = ['en', 'hi', 'pa', 'hry'];

export function LanguageModal() {
  const { showLanguageModal, setLanguage, closeLanguageModal, t } = useLanguage();

  if (!showLanguageModal) return null;

  const handleSelect = (lang: LanguageCode) => {
    setLanguage(lang);
    closeLanguageModal();
  };

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-ink/60 p-4 backdrop-blur-sm"
      role="dialog"
      aria-modal="true"
      aria-label="Choose your language"
    >
      <div className="w-full max-w-md bg-white p-6 shadow-2xl blob-3 sm:p-8">
        <div className="mb-5 flex justify-center text-paddy">
          <SproutIcon className="h-12 w-12" />
        </div>
        <h2 className="font-display text-center text-2xl font-extrabold text-ink">{t.languageModal.title}</h2>
        <p className="mt-2 text-center text-sm text-ink-soft">{t.languageModal.subtitle}</p>

        <div className="mt-6 grid grid-cols-1 gap-3 sm:grid-cols-2">
          {LANGUAGE_ORDER.map((code) => (
            <button
              key={code}
              onClick={() => handleSelect(code)}
              className="font-display rounded-2xl border-2 border-bg bg-bg px-5 py-5 text-lg font-bold text-ink transition hover:border-gold hover:bg-gold-light/40 active:scale-[0.98]"
            >
              {LANGUAGE_LABELS[code]}
            </button>
          ))}
        </div>
      </div>
    </div>
  );
}
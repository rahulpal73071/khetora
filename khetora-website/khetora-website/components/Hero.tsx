'use client';

import { useLanguage } from '@/context/LanguageContext';

export function Hero() {
  const { t } = useLanguage();

  return (
    <section id="top" className="px-4 py-8 sm:px-6 sm:py-12">
      <div className="mx-auto max-w-5xl">
        {/* Hero Image Card - whole image always shown, never cropped */}
        <div className="blob-3 overflow-hidden border border-gray-200 bg-white shadow-2xl">
          <img
            src="/images/hero/hero-vision.png"
            alt={t.hero.moto}
            className="block w-full h-auto"
            onError={(e) => {
              (e.target as HTMLImageElement).style.display = 'none';
            }}
          />
        </div>
      </div>
    </section>
  );
}
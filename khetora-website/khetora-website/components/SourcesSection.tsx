'use client';

import { useLanguage } from '@/context/LanguageContext';

export function SourcesSection() {
  const { t } = useLanguage();

  return (
    <section className="py-14 sm:py-20">
      <div className="blob-3 mx-auto max-w-4xl bg-white px-6 py-10 sm:px-10">
        <h2 className="font-display text-2xl font-extrabold text-ink">{t.sources.title}</h2>
        <p className="mt-2 text-sm text-ink-soft">{t.sources.intro}</p>

        <dl className="mt-8 divide-y divide-bg">
          {t.sources.items.map((item, i) => (
            <div key={i} className="grid grid-cols-1 gap-1 py-4 sm:grid-cols-[1.4fr_1fr] sm:gap-6">
              <dt className="text-sm text-ink">{item.label}</dt>
              <dd className="text-sm font-semibold text-canal">{item.source}</dd>
            </div>
          ))}
        </dl>
      </div>
    </section>
  );
}
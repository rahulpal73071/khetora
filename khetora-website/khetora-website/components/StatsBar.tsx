'use client';

import { useLanguage } from '@/context/LanguageContext';

export function StatsBar() {
  const { t } = useLanguage();

  return (
    <section className="border-y border-sprout-light bg-white">
      <div className="mx-auto grid max-w-6xl grid-cols-2 gap-6 px-4 py-10 sm:px-6 lg:grid-cols-4">
        {t.stats.map((stat, i) => (
          <div key={i} className="text-center lg:text-left">
            <p className="text-3xl font-extrabold text-paddy sm:text-4xl">{stat.value}</p>
            <p className="mt-1 text-sm font-medium text-ink-soft">{stat.label}</p>
          </div>
        ))}
      </div>
    </section>
  );
}

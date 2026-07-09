'use client';

import { useLanguage } from '@/context/LanguageContext';
import { ChatIcon, CloudSunIcon, UsersIcon, WheatIcon } from './icons';

const icons = [WheatIcon, ChatIcon, CloudSunIcon, UsersIcon];
const blobClasses = ['blob-1', 'blob-3', 'blob-5', 'blob-2'];

export function Phase1Section() {
  const { t } = useLanguage();

  return (
    <section id="roadmap" className="py-16 sm:py-24">
      <div className="mx-auto max-w-6xl px-4 sm:px-6">
        <div className="max-w-2xl">
          <p className="inline-flex items-center gap-2 rounded-pill bg-white px-4 py-1.5 text-sm font-bold text-paddy shadow-sm">
            {t.phase1.eyebrow}
          </p>
          <h2 className="font-display mt-4 text-3xl font-extrabold leading-tight text-ink sm:text-4xl">{t.phase1.title}</h2>
          <p className="mt-2 text-sm font-bold text-gold-dark">{t.phase1.subtitle}</p>
          <p className="mt-4 text-base leading-relaxed text-ink-soft">{t.phase1.description}</p>
        </div>

        <div className="mt-10 grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-4">
          {t.phase1.features.map((feature, i) => {
            const Icon = icons[i % icons.length];
            return (
              <div key={i} className={`${blobClasses[i % blobClasses.length]} bg-white p-7`}>
                <div className="blob-icon flex h-12 w-12 items-center justify-center bg-paddy text-white">
                  <Icon className="h-6 w-6" />
                </div>
                <h3 className="font-display mt-4 text-lg font-bold text-ink">{feature.title}</h3>
                <p className="mt-2 text-sm leading-relaxed text-ink-soft">{feature.description}</p>
              </div>
            );
          })}
        </div>
      </div>
    </section>
  );
}
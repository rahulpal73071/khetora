'use client';

import { useLanguage } from '@/context/LanguageContext';
import { ChatIcon, HandshakeIcon, MapPinIcon, RupeeIcon, ShieldIcon, TractorIcon } from './icons';

const icons = [ChatIcon, TractorIcon, MapPinIcon, RupeeIcon, ShieldIcon, HandshakeIcon];
const blobClasses = ['blob-2', 'blob-4', 'blob-6', 'blob-1', 'blob-3', 'blob-5'];

export function Phase2Section() {
  const { t } = useLanguage();

  return (
    <section className="py-16 sm:py-24">
      <div className="mx-auto max-w-6xl px-4 sm:px-6">
        <div className="max-w-2xl">
          <p className="inline-flex items-center gap-2 rounded-pill bg-white px-4 py-1.5 text-sm font-bold text-gold-dark shadow-sm">
            {t.phase2.eyebrow}
          </p>
          <h2 className="font-display mt-4 text-3xl font-extrabold leading-tight text-ink sm:text-4xl">{t.phase2.title}</h2>
          <p className="mt-4 text-base leading-relaxed text-ink-soft">{t.phase2.description}</p>
        </div>

        <div className="mt-10 grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-3">
          {t.phase2.points.map((point, i) => {
            const Icon = icons[i % icons.length];
            return (
              <div key={i} className={`${blobClasses[i % blobClasses.length]} bg-white p-7 shadow-sm`}>
                <div className="blob-icon flex h-12 w-12 items-center justify-center bg-gold-light text-gold-dark">
                  <Icon className="h-6 w-6" />
                </div>
                <h3 className="font-display mt-4 text-lg font-bold text-ink">{point.title}</h3>
                <p className="mt-2 text-sm leading-relaxed text-ink-soft">{point.description}</p>
              </div>
            );
          })}
        </div>
      </div>
    </section>
  );
}